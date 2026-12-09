# opensource-hot-list · GitHub 冷门新项目日报

自动挖掘 **近期上线、增速快、且尚未被中文自媒体大范围传播** 的 GitHub 开源项目，覆盖三个方向：无人机（drone/UAV/FPV）、无人机关键技术（链路/协议/仿真/感知）、DIY/Maker。

每天 10:00（Asia/Shanghai）产出一份 HTML 日报 + Markdown 存档，已内置 B 站曝光核查。

## 口径

| 维度 | 规则 |
|---|---|
| 新 | `created` ≤ 180 天，排除已"出名"的老项目靠新 star 冒充 |
| 快 | 优先近 7 日真实涨星（`data/star_history.jsonl` 快照差分），首跑用 `stars/天数` 兜底 |
| 冷 | 项目本体在 B 站的**第三方**视频 ≤ 2 条且最高播放 < 1000；**作者自营视频不计入**，只记录播放量 |
| 实 | 排除 fork / 归档 / 破解搬运 / 纯 awesome 列表；`10 ≤ stars ≤ 5000` |

赛道热度（主题词检索到的视频量）只作背景说明，不作淘汰依据——避免把"赛道热但项目没人讲"的早期项目误杀。

## 目录结构

```
scripts/
  fetch_new_projects.ps1   # GitHub 搜索 + 筛选 + 打分（输出候选 JSON）
  check_bilibili.ps1       # B站 wbi 签名搜索，核查项目/主题词/别名曝光
  render_html.ps1          # 候选 JSON → 单页 HTML 日报
  fetch_github_hot.ps1     # 早期版本：老牌项目榜单（保留作对比）
data/
  brief-YYYY-MM-DD.json    # 当日结构化简报
  star_history.jsonl       # 每日 star 快照，用于计算真实增速
reports/
  YYYY-MM-DD.html          # 日报主视图
  YYYY-MM-DD-new-and-quiet.md   # Markdown 存档
```

## 运行

```powershell
# 1) 抓取候选（自动读 .github_token 或 $env:GITHUB_TOKEN）
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\fetch_new_projects.ps1 -OutFile reports\latest-new.json

# 2) B站曝光核查（串行，每次 6-8 个，遇 -412 风控等 3-5 分钟）
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\check_bilibili.ps1 -Items "owner/repo|主题词|别名1,别名2"

# 3) 生成 HTML
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\render_html.ps1 -DataFile data\brief-2026-12-09.json -OutFile reports\2026-12-09.html
```

## 配置 token

脚本按以下顺序取 GitHub token：`$env:GITHUB_TOKEN` → 仓库根目录 `.github_token` 文件。

推荐用 [Fine-grained PAT](https://github.com/settings/personal-access-tokens/new)，只给 `Public repositories (read-only)`，写入 `.github_token`（已在 `.gitignore` 中排除，勿提交）：

```powershell
Set-Content -Path .github_token -Value 'github_pat_xxx' -NoNewline
```

匿名搜索配额 10 次/分，带 token 为 30 次/分。

## 依赖

- Windows PowerShell 5.1（脚本保持纯 ASCII，中文文案放 JSON 的 `ui` 字段）
- 无第三方模块；GitHub REST API + B站 wbi 接口
- 定时执行依赖 DSH 的 schedule 工具（RRULE）
