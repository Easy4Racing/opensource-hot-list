# fetch_github_hot.ps1 - GitHub "recently hot" repo fetcher & ranker (anonymous Search API)
# Usage: powershell -NoProfile -ExecutionPolicy Bypass -File scripts\fetch_github_hot.ps1 -Days 14 -OutFile reports\latest.json
#
# Ranking rationale (GitHub has no star-growth API, so growth is inferred):
#   score = 2*log10(stars) + log10(1 + stars_per_day)
#   -> absolute popularity dominates, but a fast-growing young repo can overtake a slow legacy one.
# Output JSON: { meta, selected: { drone: [...], tech: [...], diy: [...] }, pool: {...} }
param(
    [int]$Days = 14,
    [int]$PerPage = 10,
    [int]$MinStars = 300,
    [int]$PerDirection = 5,
    [string]$OutFile = "reports\latest.json"
)

$ErrorActionPreference = 'Stop'
$now   = (Get-Date).ToUniversalTime()
$since = $now.AddDays(-$Days).ToString('yyyy-MM-dd')
$newSince = $now.AddDays(-180).ToString('yyyy-MM-dd')

# direction -> search qualifiers (ASCII only: PS 5.1 mis-reads BOM-less scripts as ANSI)
# drone = airframe / flight stack; tech = drone enabling technology (link, sim, perception); diy = maker builds
$dirs = [ordered]@{
    drone = @('drone', 'uav', 'quadcopter')
    tech  = @('mavlink', 'uav simulation', 'drone detection')
    diy   = @('topic:diy', 'topic:fpv', 'topic:maker')
}

$headers = @{
    'User-Agent' = 'dsh-github-hot-brief'
    'Accept'     = 'application/vnd.github+json'
}
# optional: a PAT raises the anonymous search quota from 10/min to 30/min
if ($env:GITHUB_TOKEN) { $headers['Authorization'] = "Bearer $env:GITHUB_TOKEN" }

# curated-list / docs noise, mostly polluting broad keyword queries
$listish = 'awesome|curated|list of|newsletter|resources|opportunities|conference|meetup|hiring|interview|bootcamp|apprenticeship|roadmap|cheatsheet|guide|book'

$seen    = @{}
$pool    = [ordered]@{}
$meta    = [ordered]@{ generated_at = (Get-Date).ToString('o'); window_since = $since; fresh_window = $newSince; requests = 0; errors = @() }

# anonymous Search API allows 10 req/min: on 403 wait until the reset instant, then retry
function Wait-ForRateLimit($err) {
    $wait = 62
    try {
        $resp = $err.Exception.Response
        if ($resp) {
            $reset = $resp.Headers['X-RateLimit-Reset']
            if ($reset) {
                $epoch = [int64]$reset
                $secs  = $epoch - [int64]([datetimeoffset]::UtcNow.ToUnixTimeSeconds())
                if ($secs -gt 0 -and $secs -le 120) { $wait = $secs + 2 }
            }
        }
    } catch { }
    Write-Host ("rate limited, sleeping {0}s" -f $wait)
    Start-Sleep -Seconds $wait
}

function Get-Repos([string]$query) {
    $enc = [uri]::EscapeDataString($query)
    $uri = "https://api.github.com/search/repositories?q=$enc&sort=stars&order=desc&per_page=$PerPage"
    for ($attempt = 1; $attempt -le 4; $attempt++) {
        try {
            $r = Invoke-RestMethod -Uri $uri -Headers $headers -TimeoutSec 30
            $script:meta.requests = $script:meta.requests + 1
            return $r
        }
        catch {
            $status = $null
            try { $status = [int]$_.Exception.Response.StatusCode } catch { }
            if ($status -eq 403 -or $status -eq 429) {
                if ($attempt -lt 4) { Wait-ForRateLimit $_ } else { $script:meta.errors += "$query : rate limited" }
            }
            else {
                if ($attempt -lt 4) { Start-Sleep -Seconds 5 } else { $script:meta.errors += "$query : $($_.Exception.Message)" }
            }
        }
    }
    return $null
}

foreach ($dir in $dirs.Keys) {
    $items = New-Object System.Collections.ArrayList
    foreach ($kw in $dirs[$dir]) {
        # the "created:" query is already a freshness filter; keyword queries are filtered by push date
        if ($kw -like 'created:*') { $q = $kw } else { $q = "$kw pushed:>=$since" }
        $data = Get-Repos $q
        if ($null -eq $data) { continue }

        foreach ($i in $data.items) {
            if ($i.fork -or $i.archived) { continue }
            if ($i.stargazers_count -lt $MinStars) { continue }
            if ($dir -eq 'tech' -and ($null -eq $i.language -or $i.language -eq 'HTML')) { continue }
            if (($i.description -match $listish) -or ($i.name -match $listish)) { continue }
            $key = $i.full_name.ToLower()
            if ($seen.ContainsKey("$dir|$key")) { continue }
            $seen["$dir|$key"] = $true

            $created = [datetime]$i.created_at
            $pushed  = [datetime]$i.pushed_at
            $ageDays = [math]::Max(1, ($now - $created).TotalDays)
            $spd     = $i.stargazers_count / $ageDays
            $score   = 2 * [math]::Log10([math]::Max(10, $i.stargazers_count)) + [math]::Log10(1 + $spd)

            $null = $items.Add([ordered]@{
                name            = $i.full_name
                url             = $i.html_url
                desc            = $i.description
                stars           = $i.stargazers_count
                language        = $i.language
                pushed          = $i.pushed_at
                created         = $i.created_at
                age_days        = [math]::Round($ageDays, 1)
                stars_per_day   = [math]::Round($spd, 2)
                days_since_push = [math]::Round([math]::Max(0, ($now - $pushed).TotalDays), 1)
                score           = [math]::Round($score, 3)
                rising          = ($ageDays -le 365)
                topics          = @($i.topics)
            })
        }
        Start-Sleep -Milliseconds 900
    }
    $pool[$dir] = @($items | Sort-Object -Property @{ Expression = { $_.score }; Descending = $true })
}

# global de-dup across directions (a repo shows up once), then cap per direction
$used     = @{}
$selected = [ordered]@{ drone = @(); tech = @(); diy = @() }
foreach ($dir in @('drone', 'tech', 'diy')) {
    $pick = New-Object System.Collections.ArrayList
    foreach ($item in $pool[$dir]) {
        if ($pick.Count -ge $PerDirection) { break }
        $k = $item.name.ToLower()
        if ($used.ContainsKey($k)) { continue }
        $used[$k] = $true
        $null = $pick.Add($item)
    }
    $selected[$dir] = @($pick)
}

$out = [ordered]@{ meta = $meta; selected = $selected; pool = $pool }

$json = $out | ConvertTo-Json -Depth 8
$full = [System.IO.Path]::GetFullPath((Join-Path (Get-Location) $OutFile))
$parent = [System.IO.Path]::GetDirectoryName($full)
if (-not (Test-Path $parent)) { New-Item -ItemType Directory -Path $parent -Force | Out-Null }
[System.IO.File]::WriteAllText($full, $json, (New-Object System.Text.UTF8Encoding($false)))

"requests=$($meta.requests) errors=$($meta.errors.Count)"
foreach ($dir in @('drone', 'tech', 'diy')) {
    "  $dir : pool=$(@($pool[$dir]).Count) selected=$(@($selected[$dir]).Count)"
}
"out=$full"
