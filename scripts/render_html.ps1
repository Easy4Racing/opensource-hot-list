param(
  [Parameter(Mandatory = $true)][string]$DataFile,
  [string]$OutFile = ''
)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Web
Add-Type -AssemblyName System.Web.Extensions

$full = (Resolve-Path $DataFile).Path
$ser = New-Object System.Web.Script.Serialization.JavaScriptSerializer
$ser.MaxJsonLength = 50000000
$d = $ser.DeserializeObject([System.IO.File]::ReadAllText($full))
$ui = $d['ui']

function E($s) { return [System.Web.HttpUtility]::HtmlEncode([string]$s) }
function N($v) {
  if ($null -eq $v) { return '0' }
  $n = [double]$v
  if ($n -ge 10000) { return ('{0:N1}w' -f ($n / 10000)) }
  return ('{0:N0}' -f $n)
}

$date = [string]$d['date']
$star = [char]0x2605
$sep = [char]0x00B7
$sb = New-Object System.Text.StringBuilder
[void]$sb.Append(@"
<!DOCTYPE html>
<html lang="zh-CN"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>$($ui['title_prefix']) $date</title>
<style>
:root{--bg:#0b0f14;--card:#121922;--card2:#0f151d;--line:#1e2a36;--txt:#e6edf3;--dim:#8b98a5;--acc:#3fb950;--warn:#d29922;--hot:#f0883e;--cold:#58a6ff}
*{box-sizing:border-box}
body{margin:0;background:var(--bg);color:var(--txt);font:15px/1.6 -apple-system,BlinkMacSystemFont,"Segoe UI","PingFang SC","Microsoft YaHei",sans-serif}
.wrap{max-width:1120px;margin:0 auto;padding:28px 20px 60px}
header{border-bottom:1px solid var(--line);padding-bottom:18px;margin-bottom:26px}
h1{font-size:24px;margin:0 0 8px}
.sub{color:var(--dim);font-size:13px}
.stats{display:flex;gap:10px;flex-wrap:wrap;margin-top:14px}
.stat{background:var(--card);border:1px solid var(--line);border-radius:8px;padding:8px 14px;font-size:13px}
.stat b{color:var(--acc);font-size:16px;margin-left:6px}
h2{font-size:17px;margin:34px 0 14px;padding-left:10px;border-left:3px solid var(--hot)}
.grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(330px,1fr));gap:14px}
.card{background:var(--card);border:1px solid var(--line);border-radius:10px;padding:16px;display:flex;flex-direction:column;gap:10px}
.card:hover{border-color:#2d4a63}
.name{font-weight:600;font-size:15px;color:var(--cold);text-decoration:none;word-break:break-all}
.name:hover{text-decoration:underline}
.meta{display:flex;flex-wrap:wrap;gap:6px;font-size:12px}
.tag{background:#1a2431;color:var(--dim);border-radius:4px;padding:2px 7px}
.tag.star{color:var(--warn);background:#2a2313}
.tag.fast{color:var(--acc);background:#12261a}
.desc{font-size:13.5px;color:#c9d4df}
.why{font-size:12.5px;color:var(--dim);border-top:1px dashed var(--line);padding-top:8px}
.why b{color:var(--hot);font-weight:600}
.exp{font-size:12px;color:var(--dim);display:flex;gap:8px;flex-wrap:wrap;align-items:center}
.pill{border-radius:20px;padding:2px 9px;border:1px solid var(--line)}
.pill.cold{color:var(--acc);border-color:#1f4d2b;background:#0f1f14}
.pill.warm{color:var(--warn);border-color:#4d3d1f;background:#1f1a0f}
table{width:100%;border-collapse:collapse;font-size:13px;margin-top:8px}
th,td{text-align:left;padding:9px 10px;border-bottom:1px solid var(--line);vertical-align:top}
th{color:var(--dim);font-weight:500;font-size:12px}
td a{color:var(--cold);text-decoration:none}
.notes{margin-top:30px;background:var(--card2);border:1px solid var(--line);border-radius:10px;padding:16px 20px;font-size:12.5px;color:var(--dim)}
.notes li{margin:4px 0}
footer{margin-top:36px;color:#4a5866;font-size:12px;text-align:center}
</style></head><body><div class="wrap">
<header>
<h1>$($ui['title_prefix']) $sep $date</h1>
<div class="sub">$([string]::Format([string]$ui['sub_template'], [string]$d['window_days']))</div>
<div class="stats">
<div class="stat">$($ui['stat_pool'])<b>$([string]$d['stats']['pool'])</b></div>
<div class="stat">$($ui['stat_selected'])<b>$([string]$d['stats']['selected'])</b></div>
<div class="stat">$($ui['stat_api'])<b>$([string]$d['stats']['api_calls'])</b></div>
<div class="stat">$($ui['stat_bili'])<b>$([string]$d['stats']['bili_queries'])</b></div>
</div>
</header>
"@)

foreach ($dir in $d['directions']) {
  [void]$sb.Append("<h2>" + (E $dir['title']) + "</h2><div class='grid'>")
  foreach ($it in $dir['items']) {
    $spd = [double]$it['spd']
    $fastCls = if ($spd -ge 15) { 'fast' } else { '' }
    $ex = $it['exposure']
    $nm = [int]$ex['name_hits']; $nmMax = [double]$ex['name_max']
    $cold = ($nm -le 2 -and $nmMax -lt 1000)
    $pillCls = if ($cold) { 'cold' } else { 'warm' }
    $pillTxt = if ($cold) { $ui['pill_cold'] } else { $ui['pill_warm'] }
    [void]$sb.Append(@"
<div class="card">
<a class="name" href="$(E $it['url'])" target="_blank" rel="noopener">$(E $it['name'])</a>
<div class="meta">
<span class="tag star">$star $(N $it['stars'])</span>
<span class="tag">$(E $it['lang']) $sep $(E $it['license'])</span>
<span class="tag">$(N $it['age'])d $sep $(N $spd)/d</span>
</div>
<div class="desc">$(E $it['desc'])</div>
<div class="exp"><span class="pill $pillCls">$(E $pillTxt)</span><span>$(E $ex['note'])</span></div>
<div class="why"><b>$(E $ui['why_label'])</b>$(E $it['why'])</div>
</div>
"@)
  }
  [void]$sb.Append("</div>")
}

[void]$sb.Append("<h2 style='border-left-color:#f85149'>" + (E $ui['excluded_title']) + "</h2><table><thead><tr><th>" + (E $ui['th_project']) + "</th><th>" + (E $ui['th_data']) + "</th><th>" + (E $ui['th_reason']) + "</th></tr></thead><tbody>")
foreach ($x in $d['excluded']) {
  [void]$sb.Append("<tr><td><a href='$(E $x['url'])' target='_blank'>$(E $x['name'])</a></td><td>$star $(N $x['stars']) / $(N $x['age'])d</td><td>$(E $x['reason'])</td></tr>")
}
[void]$sb.Append("</tbody></table>")

[void]$sb.Append("<div class='notes'><b>" + (E $ui['notes_title']) + "</b><ul>")
foreach ($n in $d['notes']) { [void]$sb.Append("<li>" + (E $n) + "</li>") }
[void]$sb.Append("</ul></div>")
[void]$sb.Append("<footer>$(E ([string]::Format([string]$ui['footer_template'], [string]$d['generated_at'])))</footer></div></body></html>")

if (-not $OutFile) { $OutFile = "reports\$date.html" }
$outFull = [System.IO.Path]::Combine((Get-Location).Path, $OutFile)
[System.IO.File]::WriteAllText($outFull, $sb.ToString(), (New-Object System.Text.UTF8Encoding($false)))
Write-Output ("wrote " + $outFull + "  (" + $sb.Length + " chars)")
