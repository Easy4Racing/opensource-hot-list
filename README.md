# opensource-hot-list · GitHub 冷门新项目日报

自动发现近期上线、仍在活跃更新的 GitHub 开源项目，重点关注无人机 / FPV、无人机相关技术，以及 DIY / Maker 项目。每日生成可在线阅读的 HTML 日报，并按日期保存历史报告。

## 在线查看

- **最新日报：** <https://easy4racing.github.io/opensource-hot-list/>
- **历史日报列表：** <https://easy4racing.github.io/opensource-hot-list/reports/>
- **自动化运行记录：** <https://github.com/Easy4Racing/opensource-hot-list/actions/workflows/daily-report.yml>

历史归档页会列出已生成的日期。点击日期即可查看当天报告；也可以直接打开日期链接，例如：<https://easy4racing.github.io/opensource-hot-list/reports/2026-12-09.html>。每天新报告生成后会自动加入归档列表。

## 每日自动更新

项目使用 GitHub Actions 在线运行，不需要在个人电脑安装依赖或保持电脑开机。

- **计划时间：** 每天北京时间上午 9:00（`01:00 UTC`）。GitHub Actions 可能因调度负载略有延迟。
- **手动更新：** 打开上方的 Actions 运行记录，选择 **Daily open-source report → Run workflow**。
- **发布内容：** 最新 HTML、按日期归档，以及抓取数据会提交回仓库；GitHub Pages 从 `main` 分支的 `/docs` 目录发布网页。
- **权限：** 工作流需要 `contents: write`。如自动提交失败，请在仓库 **Settings → Actions → General → Workflow permissions** 中允许工作流读写仓库内容。

## 项目筛选口径

| 维度 | 当前规则 |
|---|---|
| 新 | 优先发现创建时间在最近 180 天内的仓库 |
| 活跃 | 搜索近期有更新的项目；当前抓取窗口为最近 30 天 |
| 相关 | 围绕无人机 / UAV / FPV、相关技术和 Maker 主题检索，并根据描述过滤无关项目 |
| 质量 | 排除 fork、归档仓库、明显的破解搬运项目和纯列表类项目 |
| 增长 | 结合创建时间、Stars、近 7 日快照差分和 GitHub Trending 信息打分；首次观察到的仓库使用 Stars/创建天数作为参考 |
| B站参考 | 对入选项目执行仓库名检索（尽力而为，可能受 B站限流影响）。检索结果可能有同名误报或遗漏，不能代替人工判断，也不保证每天都能成功查询 |

筛选和打分是自动化的发现工具，结果不代表项目安全性、质量或实际适用性。请查看项目原仓库、许可证和维护状态后再使用。

## 仓库结构

```text
.github/workflows/daily-report.yml  # 每日定时和手动触发的 GitHub Actions 工作流
scripts/
  fetch_new_projects.ps1            # 搜索 GitHub 仓库、筛选和打分，并更新 Stars 历史
  check_bilibili.ps1                # 对入选仓库进行 B站同名检索
  render_daily_report.py            # 生成最新网页和日期归档
  render_html.ps1                   # 旧版 brief JSON HTML 渲染器
  fetch_github_hot.ps1              # 早期 GitHub 热门列表脚本
reports/
  latest-new.json                   # 最近一次抓取的候选数据
  bili-exposure.json                # 最近一次 B站检索数据（如查询成功）
data/
  star_history.jsonl                # 每日 Stars 快照，用于估算增长
  brief-YYYY-MM-DD.json             # 旧版日报数据格式
  YYYY-MM-DD.html                   # 已有的旧版报告

docs/
  index.html                        # GitHub Pages 最新日报
  reports/index.html                # 日期归档目录
  reports/YYYY-MM-DD.html           # 按日期保存的在线报告
```

## 手动运行脚本

在线定时任务是推荐方式。若需要在 Windows 本地调试抓取，可在仓库根目录执行：

```powershell
# 抓取并筛选 GitHub 项目，写入 reports/latest-new.json
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\fetch_new_projects.ps1 -OutFile reports\latest-new.json

# 对入选项目进行 B站同名检索
$data = Get-Content reports\latest-new.json -Raw | ConvertFrom-Json
$items = @($data.selected | ForEach-Object { $_.full_name })
if ($items.Count -gt 0) {
  powershell -NoProfile -ExecutionPolicy Bypass -File scripts\check_bilibili.ps1 -Items $items -OutFile reports\bili-exposure.json
}

# 生成网页和历史归档（需要 Python 3.9+）
python scripts\render_daily_report.py --input reports\latest-new.json --bilibili reports\bili-exposure.json --output-dir docs
```

然后可在浏览器打开 `docs/index.html` 查看最新报告，或打开 `docs/reports/index.html` 查看本地生成的归档列表。手动执行会修改本地文件；要更新在线网页，请通过 GitHub Actions 手动运行，或将生成的更新提交到默认分支。

## GitHub Token

GitHub Actions 使用 GitHub 自动提供的 `github.token`，无需保存个人访问令牌。脚本在本地运行时可设置 `GITHUB_TOKEN` 环境变量；也支持仓库根目录的 `.github_token` 文件，但此文件不得提交到仓库。匿名 GitHub 搜索的配额较低，遇到限流时可在本地配置有公开仓库只读权限的 Fine-grained PAT。

## 依赖

- GitHub Actions：Ubuntu runner、PowerShell、Python 3.12（工作流会配置）
- 本地调试：Windows PowerShell 5.1 或 PowerShell 7；Python 3.9 或更新版本
- 数据来源：GitHub REST API、GitHub Trending 页面、B站公开搜索接口
