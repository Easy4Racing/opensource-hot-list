param(
  [string[]]$Keywords = @(),
  [string[]]$Items = @(),
  [string]$OutFile = 'reports\bili-exposure.json'
)
$ErrorActionPreference = 'Continue'
if ($Keywords.Count -eq 1 -and $Keywords[0] -match ',') { $Keywords = $Keywords[0].Split(',') }
$Keywords = @($Keywords | ForEach-Object { $_.Trim() } | Where-Object { $_ })
if ($Items.Count -eq 1 -and $Items[0] -match ';') { $Items = $Items[0].Split(';') }
$Items = @($Items | ForEach-Object { $_.Trim() } | Where-Object { $_ })

[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$ua = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0 Safari/537.36'
$session = $null

try {
  $nav = Invoke-RestMethod -Uri 'https://api.bilibili.com/x/web-interface/nav' -Headers @{ 'User-Agent' = $ua; 'Referer' = 'https://www.bilibili.com/' } -SessionVariable session -TimeoutSec 30
} catch { Write-Output ('FATAL nav: ' + $_.Exception.Message); exit 1 }
if (-not $nav.data -or -not $nav.data.wbi_img) { Write-Output 'FATAL: no wbi keys'; exit 1 }
$imgKey = [regex]::Match($nav.data.wbi_img.img_url, '([a-z0-9]+)\.png').Groups[1].Value
$subKey = [regex]::Match($nav.data.wbi_img.sub_url, '([a-z0-9]+)\.png').Groups[1].Value
$tab = @(46,47,18,2,53,8,23,32,15,50,10,31,58,3,45,35,27,43,5,49,33,9,42,19,29,28,14,39,12,38,41,13,37,48,7,16,24,55,40,61,26,17,0,1,60,51,30,4,22,25,54,21,56,59,6,63,57,62,11,36,20,34,44,52)
$raw = $imgKey + $subKey
$mixin = ''
foreach ($i in $tab) { $mixin += $raw[$i] }
$mixin = $mixin.Substring(0, 32)

function Sign([hashtable]$p) {
  $p['wts'] = [int][double]::Parse(((Get-Date).ToUniversalTime() - ([datetime]'1970-01-01')).TotalSeconds)
  $q = ''
  foreach ($k in @($p.Keys | Sort-Object)) {
    if ($q -ne '') { $q += '&' }
    $q += ([uri]::EscapeDataString($k) + '=' + [uri]::EscapeDataString([string]$p[$k]))
  }
  $q = $q -replace '%20', '+'
  $md5 = [System.Security.Cryptography.MD5]::Create()
  $hash = $md5.ComputeHash([System.Text.Encoding]::UTF8.GetBytes($q + $mixin))
  $w = ($hash | ForEach-Object { $_.ToString('x2') }) -join ''
  return ($q + '&w_rid=' + $w)
}

function Search-Bili([string]$kw) {
  for ($attempt = 1; $attempt -le 4; $attempt++) {
    $qs = Sign @{ search_type = 'video'; keyword = $kw; page = 1 }
    $u = 'https://api.bilibili.com/x/web-interface/wbi/search/type?' + $qs
    try { $r = Invoke-RestMethod -Uri $u -Headers @{ 'User-Agent' = $ua; 'Referer' = 'https://search.bilibili.com/' } -WebSession $session -TimeoutSec 30 }
    catch { Start-Sleep -Seconds (2 * $attempt); continue }
    if ($r.code -ne 0) { Start-Sleep -Seconds (5 * $attempt); continue }
    if (-not $r.data -or -not $r.data.result) { return @() }
    return @($r.data.result)
  }
  throw ('bili blocked: ' + $kw)
}

function Clean([string]$s) { return ($s -replace '<[^>]+>', '') }

function Measure-Hits($items, [string[]]$tokens, [string]$mode = 'All') {
  $hit = @()
  foreach ($it in $items) {
    $t = Clean ([string]$it.title)
    $ok = $false
    if ($mode -eq 'Any') { foreach ($tk in $tokens) { if ($t -like ('*' + $tk + '*')) { $ok = $true; break } } }
    else { $ok = $true; foreach ($tk in $tokens) { if (-not ($t -like ('*' + $tk + '*'))) { $ok = $false; break } } }
    if ($ok) {
      $play = 0; [void][int]::TryParse([string]$it.play, [ref]$play)
      $pub = 0; [void][int]::TryParse([string]$it.pubdate, [ref]$pub)
      $hit += [pscustomobject]@{ t = $t; p = $play; a = [string]$it.author; d = $pub }
    }
  }
  $max = 0
  foreach ($h in $hit) { if ($h.p -gt $max) { $max = $h.p } }
  return [pscustomobject]@{
    matches = $hit.Count
    max_play = $max
    titles = @($hit | Sort-Object p -Descending | Select-Object -First 4 | ForEach-Object { ('{0} | {1} | {2}' -f $_.t, $_.p, $_.a) })
  }
}

$rows = @()
if ($Items.Count -gt 0) {
  foreach ($it in $Items) {
    $parts = $it.Split('|')
    $name = $parts[0].Trim()
    $topic = ''
    if ($parts.Count -gt 1) { $topic = $parts[1].Trim() }
    $aliases = @($name)
    if ($parts.Count -gt 2 -and $parts[2].Trim()) { $aliases = @($parts[2].Split(',') | ForEach-Object { $_.Trim() } | Where-Object { $_ }) }
    $row = @{ name = $name; topic = $topic; name_hits = 0; name_max = 0; name_titles = @(); theme_hits = 0; theme_max = 0; theme_titles = @(); mention_hits = 0; mention_max = 0; mention_titles = @() }
    try { $r1 = @(Search-Bili $name); $m1 = Measure-Hits $r1 @($name); $row.name_hits = $m1.matches; $row.name_max = $m1.max_play; $row.name_titles = $m1.titles }
    catch { $row.name_hits = -1 }
    Start-Sleep -Milliseconds 900
    if ($topic) {
      try {
        $r2 = @(Search-Bili $topic)
        $tk = @($topic -split '\s+' | Where-Object { $_.Length -ge 1 })
        $m2 = Measure-Hits $r2 $tk 'Any'
        $row.theme_hits = $m2.matches; $row.theme_max = $m2.max_play; $row.theme_titles = $m2.titles
        $m3 = Measure-Hits $r2 $aliases 'Any'
        $row.mention_hits = $m3.matches; $row.mention_max = $m3.max_play; $row.mention_titles = $m3.titles
      } catch { $row.theme_hits = -1 }
      Start-Sleep -Milliseconds 900
    }
    $rows += [pscustomobject]$row
  }
} else {
  foreach ($kw in $Keywords) {
    try {
      $r = @(Search-Bili $kw); $m = Measure-Hits $r @($kw)
      $rows += [pscustomobject]@{ keyword = $kw; matches = $m.matches; max_play = $m.max_play; titles = $m.titles }
    } catch { $rows += [pscustomobject]@{ keyword = $kw; matches = -1; max_play = 0; titles = @() } }
    Start-Sleep -Milliseconds 900
  }
}

$obj = @{ generated_at = (Get-Date).ToString('s'); mode = $(if ($Items.Count -gt 0) { 'items' } else { 'keywords' }); results = $rows }
$path = Join-Path (Split-Path -Parent $PSScriptRoot) $OutFile
[System.IO.File]::WriteAllText($path, (ConvertTo-Json -InputObject $obj -Depth 6), (New-Object System.Text.UTF8Encoding($false)))

foreach ($r in $rows) {
  if ($r.PSObject.Properties['name']) {
    Write-Output ('{0,-40} name={1,2}/{2,7} theme={3,2}/{4,7} mention={5,2}/{6,7}' -f $r.name, $r.name_hits, $r.name_max, $r.theme_hits, $r.theme_max, $r.mention_hits, $r.mention_max)
  } else {
    Write-Output ('{0,-40} hits={1,2} max={2,7}' -f $r.keyword, $r.matches, $r.max_play)
  }
}
