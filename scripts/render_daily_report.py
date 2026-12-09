import html
import json
from datetime import datetime
from pathlib import Path
from zoneinfo import ZoneInfo

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "docs"
TZ = ZoneInfo("Asia/Shanghai")

def esc(value):
    return html.escape(str(value if value is not None else ""), quote=True)

data_path = ROOT / "reports" / "latest-new.json"
with data_path.open(encoding="utf-8") as f:
    data = json.load(f)

generated = datetime.now(TZ)
date = generated.strftime("%Y-%m-%d")
meta = data.get("meta") or {}
selected = data.get("selected") or []

titles = {
    "drone": "无人机 / 飞控",
    "tech": "无人机关键技术",
    "diy": "DIY / Maker",
}
groups = {}
for item in selected:
    groups.setdefault(item.get("dir", "其他"), []).append(item)

sections = []
for key, items in groups.items():
    title = titles.get(key, key)
    cards = []
    for item in items:
        name = esc(item.get("full_name", "未知项目"))
        url = esc(item.get("url", "#"))
        description = esc(item.get("desc") or "暂无项目简介")
        language = esc(item.get("lang") or "未标注语言")
        license_name = esc(item.get("license") or "未标注许可证")
        stars = esc(item.get("stars", 0))
        age = esc(item.get("age_days", "—"))
        speed = esc(item.get("stars_per_day", "—"))
        cards.append(
            f'<article class="card"><a href="{url}" target="_blank" rel="noopener">'
            f'{name}</a><p>{description}</p>'
            f'<small>★ {stars} · {language} · {license_name} · '
            f'上线 {age} 天 · 约 {speed} 星/天</small></article>'
        )
    sections.append(
        f"<section><h2>{esc(title)}</h2><div class=\"grid\">"
        + "".join(cards)
        + "</div></section>"
    )

page = f"""<!doctype html>
<html lang="zh-CN">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>GitHub 新项目速递 · {date}</title>
<style>
body{{margin:0;background:#0b0f14;color:#e6edf3;font:15px/1.7 system-ui,sans-serif}}
main{{max-width:1100px;margin:auto;padding:28px 20px 60px}}
h1{{font-size:30px}}h2{{border-left:3px solid #79c0ff;padding-left:10px}}
.sub,small{{color:#9aa8b6}}.grid{{display:grid;grid-template-columns:repeat(auto-fit,minmax(280px,1fr));gap:14px}}
.card{{background:#121922;border:1px solid #253242;border-radius:10px;padding:16px}}
a{{color:#79c0ff;text-decoration:none;overflow-wrap:anywhere}}a:hover{{text-decoration:underline}}
footer{{margin-top:32px;color:#9aa8b6;font-size:12px}}
</style>
</head>
<body><main>
<h1>GitHub 新项目速递</h1>
<p class="sub">{date} · 候选池 {esc(meta.get("pool_size", "—"))} · 入选 {len(selected)} 个项目</p>
{''.join(sections) if sections else '<p>本次没有找到符合条件的项目。</p>'}
<footer>生成时间：{generated.strftime("%Y-%m-%d %H:%M")}（北京时间）</footer>
</main></body></html>
"""

OUT.mkdir(parents=True, exist_ok=True)
(OUT / "index.html").write_text(page, encoding="utf-8")

archive_dir = OUT / "reports"
archive_dir.mkdir(parents=True, exist_ok=True)
(archive_dir / f"{date}.html").write_text(page, encoding="utf-8")
(archive_dir / "index.html").write_text(
    "<!doctype html><html lang=\"zh-CN\"><meta charset=\"utf-8\">"
    "<title>日报归档</title><body><h1>日报归档</h1><ul>"
    + "".join(
        f'<li><a href="{html.escape(p.name)}">{html.escape(p.stem)}</a></li>'
        for p in sorted(archive_dir.glob("????-??-??.html"), reverse=True)
    )
    + "</ul><p><a href=\"../index.html\">返回最新日报</a></p></body></html>",
    encoding="utf-8",
)
print(f"Generated {OUT / 'index.html'}")
