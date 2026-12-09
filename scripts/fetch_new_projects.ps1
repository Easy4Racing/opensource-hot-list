param(
  [int]$MaxAgeDays = 180,
  [int]$MinStars = 10,
  [int]$MaxStars = 5000,
  [int]$MaxPushedDays = 30,
  [int]$PerPage = 20,
  [int]$PerDirection = 5,
  [string]$OutFile = 'reports\latest-new.json'
)
$ErrorActionPreference = 'Continue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$Root = Split-Path -Parent $PSScriptRoot
$now = Get-Date
$today = $now.ToString('yyyy-MM-dd')
$createdSince = $now.ToUniversalTime().AddDays(-$MaxAgeDays).ToString('yyyy-MM-dd')
$pushedSince = $now.ToUniversalTime().AddDays(-$MaxPushedDays).ToString('yyyy-MM-dd')

$dirs = @(
  @{ name = 'drone'; queries = @('topic:drone', 'topic:uav', 'drone in:name,description') },
  @{ name = 'tech';  queries = @('topic:fpv', 'topic:mavlink', 'topic:slam', 'topic:lidar') },
  @{ name = 'diy';   queries = @('topic:diy', 'topic:maker', 'topic:3d-printing') }
)

$badDesc = 'crack|keygen|key generator|repack|pre-?activated|full version download|pirated|serial key|license key'
$badName = 'download|crack|keygen|repack|premium|pro-?crack|full-?version'
$listish = 'awesome|curated list|list of|newsletter|roadmap|cheatsheet|interview questions|bootcamp|apprenticeship|hiring|meetup|conference|reading list'
$pirated = 'game maker|game-maker|rpg maker|rpg-maker|photoshop|premiere pro|after effects|illustrator|office 20|autocad|matlab|ableton|fl studio|jetbrains|vmware|mathtype|originlab|typora'
$relevance = 'drone|uav|fpv|quadcopter|flight|mavlink|telemetry|slam|lidar|gnss|robot|arduino|esp32|esp8266|raspberry|3d[ -]?print|maker|diy|electronics|sensor|firmware|embedded|radio|antenna|autopilot|servo|stepper|cnc|soldering|pcb|cadquery|\bcad\b|\b3d\b|goggle|dji|receiver|transmitter|video|vision|dataset|odometry|mapping|navigation|autonomy|ros2?|point[ -]cloud'

$headers = @{ Accept = 'application/vnd.github+json'; 'User-Agent' = 'dsh-hot-list'; 'X-GitHub-Api-Version' = '2022-11-28' }
$ghToken = $env:GITHUB_TOKEN
if (-not $ghToken) {
  $tf = Join-Path (Split-Path -Parent $PSScriptRoot) '.github_token'
  if (Test-Path $tf) { $ghToken = ((Get-Content $tf -Raw) -replace '\s', '') }
  if ($ghToken) { Write-Output '[auth] using .github_token file' }
} else { Write-Output '[auth] using GITHUB_TOKEN env var' }
if ($ghToken) { $headers['Authorization'] = 'Bearer ' + $ghToken }

$stats = @{ requests = 0; waits = 0; errors = 0; dropped_quality = 0; dropped_dup = 0 }

function Wait-RateLimit([int]$resetEpoch) {
  $nowEpoch = [int](New-TimeSpan -Start (Get-Date '1970-01-01') -End (Get-Date).ToUniversalTime()).TotalSeconds
  $wait = $resetEpoch - $nowEpoch + 2
  if ($wait -lt 1) { $wait = 2 }
  if ($wait -gt 70) { $wait = 70 }
  Write-Host ('rate limited, wait {0}s' -f $wait)
  $stats.waits++
  Start-Sleep -Seconds $wait
}

function Get-Repos([string]$q, [int]$perPage) {
  for ($i = 0; $i -lt 5; $i++) {
    $url = 'https://api.github.com/search/repositories?q=' + [uri]::EscapeDataString($q) + '&sort=stars&order=desc&per_page=' + $perPage
    try {
      $resp = Invoke-WebRequest -Uri $url -Headers $headers -TimeoutSec 40 -UseBasicParsing
      $stats.requests++
      $json = $resp.Content | ConvertFrom-Json
      return $json.items
    } catch {
      $code = 0
      if ($_.Exception.Response) { $code = [int]$_.Exception.Response.StatusCode }
      if ($code -eq 403 -or $code -eq 429) {
        $reset = 0
        if ($_.Exception.Response.Headers['X-RateLimit-Reset']) { [int]::TryParse($_.Exception.Response.Headers['X-RateLimit-Reset'], [ref]$reset) | Out-Null }
        if ($reset -gt 0) { Wait-RateLimit $reset; continue }
        Start-Sleep -Seconds 20; continue
      }
      $stats.errors++
      Write-Host ('ERR {0} :: {1}' -f $q, $_.Exception.Message)
      Start-Sleep -Seconds 3
    }
  }
  return @()
}

function Test-Bad([object]$it) {
  if ($it.fork -or $it.archived -or $it.disabled) { return 'fork-or-archived' }
  if (-not $it.description) { return 'no-description' }
  $age = ((Get-Date) - [datetime]$it.created_at).TotalDays
  if ($age -gt $MaxAgeDays -or $age -lt 0) { return 'too-old' }
  if (([datetime]$it.pushed_at) -lt ((Get-Date).AddDays(-$MaxPushedDays))) { return 'stale' }
  if ($it.description -match $badDesc) { return 'crack-like' }
  if ($it.name -match $badName) { return 'crack-name' }
  if (($it.description -match $listish) -or ($it.name -match $listish)) { return 'list-like' }
  if (($it.full_name -match $pirated) -or ($it.description -match $pirated)) { return 'pirated-look' }
  $hay = ($it.name + ' ' + $it.description).ToLower()
  if ($hay -notmatch $relevance) { return 'off-topic' }
  return $null
}

function Get-Trending {
  $map = @{}
  foreach ($since in @('daily', 'weekly')) {
    $html = $null
    for ($try = 0; $try -lt 3 -and -not $html; $try++) {
      try { $html = (Invoke-WebRequest -Uri ('https://github.com/trending?since=' + $since) -UseBasicParsing -TimeoutSec 40).Content } catch { Start-Sleep -Seconds 2 }
    }
    if (-not $html) { continue }
    $m = [regex]::Matches($html, '(?s)<h2[^>]*>\s*<a[^>]*href="/([^"/]+)/([^"/]+)"')
    foreach ($x in $m) {
      $key = ($x.Groups[1].Value + '/' + $x.Groups[2].Value).ToLower()
      if (-not $map.ContainsKey($key)) { $map[$key] = @() }
      if ($map[$key] -notcontains $since) { $map[$key] += $since }
    }
  }
  return $map
}

function Get-History {
  $path = Join-Path $Root 'data\star_history.jsonl'
  $map = @{}
  if (-not (Test-Path $path)) { return $map }
  foreach ($line in (Get-Content $path)) {
    if (-not $line.Trim()) { continue }
    try { $o = $line | ConvertFrom-Json } catch { continue }
    $k = $o.repo.ToLower()
    if (-not $map.ContainsKey($k)) { $map[$k] = @() }
    $map[$k] += , @($o.date, [int]$o.stars)
  }
  return $map
}

function Add-History([object[]]$repos) {
  $path = Join-Path $Root 'data\star_history.jsonl'
  $dir = Split-Path -Parent $path
  if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
  $keep = @()
  if (Test-Path $path) {
    foreach ($line in (Get-Content $path)) {
      if (-not $line.Trim()) { continue }
      try { $o = $line | ConvertFrom-Json } catch { continue }
      if ($o.date -ne $today) { $keep += $line }
    }
  }
  foreach ($r in $repos) {
    $keep += ('{{"date":"{0}","repo":"{1}","stars":{2}}}' -f $today, $r.full_name, $r.stars)
  }
  if ($keep.Count -gt 0) { [System.IO.File]::WriteAllLines($path, $keep, (New-Object System.Text.UTF8Encoding($false))) }
}

$trending = Get-Trending
$history = Get-History
$seen = @{}
$pool = @()
$dropped = @()

foreach ($d in $dirs) {
  foreach ($kw in $d.queries) {
    $q = $kw + ' created:>=' + $createdSince + ' pushed:>=' + $pushedSince
    $items = Get-Repos $q $PerPage
    foreach ($it in $items) {
      $key = $it.full_name.ToLower()
      if ($seen.ContainsKey($key)) { $stats.dropped_dup++; continue }
      $why = Test-Bad $it
      if ($why) {
        $seen[$key] = 1
        $stats.dropped_quality++
        $dropped += [pscustomobject]@{ repo = $it.full_name; reason = $why; stars = $it.stargazers_count }
        continue
      }
      $seen[$key] = 1
      $age = [math]::Max(1.0, ((Get-Date) - [datetime]$it.created_at).TotalDays)
      $spd = [math]::Round($it.stargazers_count / $age, 1)
      $inBand = ($it.stargazers_count -le $MaxStars)
      $fastLane = ($spd -ge 10 -and $age -le 60)
      $onTrend0 = $trending.ContainsKey($key)
      if (-not $inBand -and -not $onTrend0) {
        $stats.dropped_quality++
        $dropped += [pscustomobject]@{ repo = $it.full_name; reason = 'too-famous'; stars = $it.stargazers_count }
        continue
      }
      if ($it.stargazers_count -lt $MinStars -and -not $fastLane -and -not $onTrend0) {
        $stats.dropped_quality++
        $dropped += [pscustomobject]@{ repo = $it.full_name; reason = 'star-band'; stars = $it.stargazers_count }
        continue
      }
      $dl7 = $null
      if ($history.ContainsKey($key)) {
        $cut = (Get-Date).AddDays(-7).ToString('yyyy-MM-dd')
        $prior = @($history[$key] | Where-Object { $_[0] -le $cut } | Sort-Object { $_[0] })
        if ($prior.Count -gt 0) { $dl7 = $it.stargazers_count - [int]$prior[$prior.Count - 1][1] }
      }
      $growth = if ($dl7 -ne $null) { [math]::Round($dl7 / 7.0, 1) } else { $spd }
      $onTrend = $trending.ContainsKey($key)
      $novelty = [math]::Max(0.0, 1.0 - ($age / $MaxAgeDays))
      $score = 3.0 * $novelty + 1.5 * [math]::Log10(1 + [math]::Max(0, $growth) * 7.0) + 0.6 * [math]::Log10(1 + $it.stargazers_count)
      if ($onTrend) { $score += 1.5 }
      $pool += [pscustomobject]@{
        dir = $d.name; full_name = $it.full_name; url = $it.html_url
        desc = $it.description; lang = $it.language; stars = $it.stargazers_count
        created = ([datetime]$it.created_at).ToString('yyyy-MM-dd')
        pushed = ([datetime]$it.pushed_at).ToString('yyyy-MM-dd')
        age_days = [int]$age; stars_per_day = $spd; delta_7d = $dl7
        on_trending = $onTrend; score = [math]::Round($score, 3)
        topics = @($it.topics); license = $(if ($it.license) { $it.license.spdx_id } else { $null })
      }
      Start-Sleep -Milliseconds 900
    }
  }
}

$selected = @()
foreach ($d in $dirs) {
  $rows = @($pool | Where-Object { $_.dir -eq $d.name } | Sort-Object score -Descending | Select-Object -First $PerDirection)
  $selected += $rows
}

Add-History $pool

$obj = [ordered]@{
  meta = [ordered]@{
    generated_at = (Get-Date).ToString('s')
    window_created_since = $createdSince
    window_pushed_since = $pushedSince
    max_age_days = $MaxAgeDays
    star_band = ('{0}-{1}' -f $MinStars, $MaxStars)
    requests = $stats.requests; waits = $stats.waits; errors = $stats.errors
    dropped_quality = $stats.dropped_quality; dropped_dup = $stats.dropped_dup
    trending_size = $trending.Count
    pool_size = $pool.Count
  }
  selected = $selected
  pool = $pool
  dropped = $dropped
}
$outPath = Join-Path $Root $OutFile
$dirOut = Split-Path -Parent $outPath
if (-not (Test-Path $dirOut)) { New-Item -ItemType Directory -Path $dirOut -Force | Out-Null }
$json = $obj | ConvertTo-Json -Depth 8
[System.IO.File]::WriteAllText($outPath, $json, (New-Object System.Text.UTF8Encoding($false)))

Write-Host ('--- meta ---')
$obj.meta.GetEnumerator() | ForEach-Object { Write-Host ('{0}: {1}' -f $_.Key, $_.Value) }
Write-Host '--- selected ---'
foreach ($r in $selected) {
  $t = ''; if ($r.on_trending) { $t = '[T]' }
  $d = $r.desc; if ($d -and $d.Length -gt 70) { $d = $d.Substring(0, 70) }
  Write-Host ('{0,-5} {1,5}d {2,5}* {3,6}/d {4,-5} {5,-34} {6}' -f $r.dir, $r.age_days, $r.stars, $r.stars_per_day, $t, $r.full_name, $d)
}
