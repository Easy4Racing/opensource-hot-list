import html
import json
import re
from datetime import datetime
from pathlib import Path
from zoneinfo import ZoneInfo

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "docs"
TZ = ZoneInfo("Asia/Shanghai")

DIRECTION_TITLES = {
    "drone": "无人机 / 飞控",
    "tech": "无人机关键技术（链路 / 规避 / 重建 / 导航）",
    "diy": "DIY / Maker",
}


def esc(value):
    return html.escape(str(value if value is not None else ""), quote=True)


def has_chinese(text):
    return bool(re.search(r"[\u4e00-\u9fff]", text or ""))


def chinese_summary(item):
    name = item.get("full_name") or "该项目"
    description = (item.get("desc") or "").strip()
    language = item.get("lang") or "未标注语言"
    age = item.get("age_days")
    speed = item.get("stars_per_day")

    if has_chinese(description):
        return description

    parts = []
    if description:
        english = re.sub(r"\s+", " ", description).strip()
        if len(english) > 180:
            english = english[:177].rstrip() + "..."
        parts.append(english)

    context = []
    if language:
        context.append(f"主要使用 {language}")
    if age is not None:
        try:
            context.append(f"上线约 {float(age):g} 天")
        except (TypeError, ValueError):
            pass
    if speed is not None:
        try:
            context.append(f"参考增速约 {float(speed):g} 星/天")
        except (TypeError, ValueError):
            pass

    if context:
        parts.append("项目信息：" + "、".join(context) + "。")

    if not parts:
        parts.append(f"来自 {name} 的开源项目；当前仓库信息有限，建议点击项目链接查看详细说明。")
    return " ".join(parts)


def format_number(value):
    try:
        number = float(value)
    except (TypeError, ValueError):
        return "0"
    if number >= 10000:
        return f"{number / 10000:.1f}w"
    if number.is_integer():
        return f"{int(number):,}"
    return f"{number:.1f}"


def archive_index(archive_dir, generated):
    reports = sorted(archive_dir.glob("????-??-??.html"), reverse=True)
    items = "".join(
        f'<li><a href="{esc(report.name)}">{esc(report.stem)} 日报</a></li>'
        for report in reports
    ) or "<li>暂无归档</li>"
    return f'''<!doctype html>
<html lang="zh-CN"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>GitHub 新项目日报归档</title>
<style>
:root{{--bg:#0b0f14;--card:#121922;--line:#1e2a36;--txt:#e6edf3;--dim:#8b98a5;--cold:#58a6ff}}
*{{box-sizing:border-box}} body{{margin:0;background:var(--bg);color:var(--txt);font:15px/1.7 -apple-system,BlinkMacSystemFont,"Segoe UI","PingFang SC","Microsoft YaHei",sans-serif}}
main{{max-width:760px;margin:auto;padding:38px 20px 60px}} a{{color:var(--cold);text-decoration:none}}a:hover{{text-decoration:underline}}
ul{{list-style:none;padding:0}}li{{margin:8px 0;padding:12px 14px;background:var(--card);border:1px solid var(--line);border-radius:8px}}
small{{color:var(--dim)}}
</style></head><body><main>
<h1>GitHub 新项目日报归档</h1><p><a href="../index.html">返回最新日报</a></p><ul>{items}</ul>
<small>更新于 {generated.strftime("%Y-%m-%d %H:%M")}（Asia/Shanghai）</small>
</main></body></html>'''


data_path = ROOT / "reports" / "latest-new.json"
with data_path.open(encoding="utf-8") as f:
    data = json.load(f)

generated = datetime.now(TZ)
date = generated.strftime("%Y-%m-%d")
meta = data.get("meta") or {}
selected = data.get("selected") or []

groups = {}
for item in selected:
    groups.setdefault(item.get("dir", "other"), []).append(item)

sections = []
for key, items in groups.items():
    title = DIRECTION_TITLES.get(key, str(key))
    cards = []
    for item in items:
        name = esc(item.get("full_name", "未知项目"))
        url = esc(item.get("url", "#"))
        stars = format_number(item.get("stars", 0))
        age = format_number(item.get("age_days", 0))
        speed = format_number(item.get("stars_per_day", 0))
        language = esc(item.get("lang") or "未标注语言")
        license_name = esc(item.get("license") or "未标注许可证")
        description = chinese_summary(item)

        topics = item.get("topics") or []
        topic_tags = "".join(f'<span class="tag">{esc(topic)}</span>' for topic in topics[:5])

        cards.append(f'''<article class="card">
<a class="name" href="{url}" target="_blank" rel="noopener noreferrer">{name}</a>
<div class="meta"><span class="tag star">★ {stars}</span><span class="tag">{language} · {license_name}</span><span class="tag">{age}d · {speed}/d</span></div>
<p class="desc">{esc(description)}</p>
<div class="topics">{topic_tags}</div>
</article>''')

    sections.append(f'<h2>{esc(title)}</h2><div class="grid">' + "".join(cards) + "</div>")

if not sections:
    sections.append('<div class="empty">本次没有找到符合筛选口径的项目。</div>')

pool = meta.get("pool_size", len(data.get("pool") or []))
requests = meta.get("requests", "—")

page = f'''<!doctype html>
<html lang="zh-CN"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<meta name="description" content="每日自动更新的 GitHub 新兴开源项目日报">
<title>GitHub 新项目速递 · {date}</title>
<style>
:root{{--bg:#0b0f14;--card:#121922;--card2:#0f151d;--line:#1e2a36;--txt:#e6edf3;--dim:#8b98a5;--acc:#3fb950;--warn:#d29922;--hot:#f0883e;--cold:#58a6ff}}
*{{box-sizing:border-box}}
body{{margin:0;background:var(--bg);color:var(--txt);font:15px/1.6 -apple-system,BlinkMacSystemFont,"Segoe UI","PingFang SC","Microsoft YaHei",sans-serif}}
.wrap{{max-width:1120px;margin:0 auto;padding:28px 20px 60px}}
header{{border-bottom:1px solid var(--line);padding-bottom:18px;margin-bottom:26px}}
h1{{font-size:24px;margin:0 0 8px}}.sub{{color:var(--dim);font-size:13px}}
.stats{{display:flex;gap:10px;flex-wrap:wrap;margin-top:14px}}
.stat{{background:var(--card);border:1px solid var(--line);border-radius:8px;padding:8px 14px;font-size:13px}}
.stat b{{color:var(--acc);font-size:16px;margin-left:6px}}
h2{{font-size:17px;margin:34px 0 14px;padding-left:10px;border-left:3px solid var(--hot)}}
.grid{{display:grid;grid-template-columns:repeat(auto-fill,minmax(330px,1fr));gap:14px}}
.card{{background:var(--card);border:1px solid var(--line);border-radius:10px;padding:16px;display:flex;flex-direction:column;gap:10px}}
.card:hover{{border-color:#2d4a63}}.name{{font-weight:600;font-size:15px;color:var(--cold);text-decoration:none;word-break:break-all}}
.name:hover{{text-decoration:underline}}.meta,.topics{{display:flex;flex-wrap:wrap;gap:6px;font-size:12px}}
.tag{{background:#1a2431;color:var(--dim);border-radius:4px;padding:2px 7px}}
.tag.star{{color:var(--warn);background:#2a2313}}.desc{{font-size:13.5px;color:#c9d4df;margin:0}}
.notes{{margin-top:30px;background:var(--card2);border:1px solid var(--line);border-radius:10px;padding:16px 20px;font-size:12.5px;color:var(--dim)}}
.notes b{{color:var(--txt)}}.empty{{background:var(--card);border:1px solid var(--line);border-radius:10px;padding:20px;color:var(--dim)}}
.links{{display:flex;gap:12px;margin-top:10px}}.links a{{color:var(--cold);text-decoration:none}}.links a:hover{{text-decoration:underline}}
footer{{margin-top:36px;color:#4a5866;font-size:12px;text-align:center}}
@media(max-width:480px){{.wrap{{padding:20px 14px 48px}}.grid{{grid-template-columns:1fr}}}}
</style></head><body><div class="wrap">
<header><h1>GitHub 新项目速递 · {date}</h1>
<div class="sub">口径：上线 ≤ 180 天 · 增速优先 · 活跃更新 · 自动筛选结果</div>
<div class="stats"><div class="stat">候选池<b>{esc(pool)}</b></div><div class="stat">入选<b>{len(selected)}</b></div><div class="stat">GitHub 调用<b>{esc(requests)}</b></div></div>
<div class="links"><a href="./reports/">查看历史日报</a><a href="https://github.com/Easy4Racing/opensource-hot-list/actions/workflows/daily-report.yml">查看自动化运行</a></div>
</header>
{"".join(sections)}
<div class="notes"><b>说明与口径</b><ul>
<li>项目描述优先使用中文仓库描述；没有中文描述时保留英文简介，并附上语言、上线天数和参考增速。</li>
<li>排名和筛选由 GitHub 活跃度、Star 增速及项目主题自动生成，仅供发现项目，不代表安全性或质量承诺。</li>
<li>点击项目名称可查看原始仓库；使用项目前请自行检查许可证、维护状态和代码安全。</li>
</ul></div>
<footer>生成于 {generated.strftime("%Y-%m-%d %H:%M")} · Asia/Shanghai · 数据源 GitHub API</footer>
</div></body></html>'''

OUT.mkdir(parents=True, exist_ok=True)
(OUT / "index.html").write_text(page, encoding="utf-8")

archive_dir = OUT / "reports"
archive_dir.mkdir(parents=True, exist_ok=True)
(archive_dir / f"{date}.html").write_text(page, encoding="utf-8")
(archive_dir / "index.html").write_text(archive_index(archive_dir, generated), encoding="utf-8")

print(f"Generated {OUT / 'index.html'}")
print(f"Generated {archive_dir / (date + '.html')}")
