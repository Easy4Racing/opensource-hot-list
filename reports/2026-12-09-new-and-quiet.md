# GitHub 新项目速递 · 2026-12-09（v3 · 双路曝光核查）

> 口径：**上线 ≤180 天 · 增速优先 · 项目本体第三方 B站≤2 条且最高播放<1000 · 作者自营不计入**
> 曝光核查改为**双路**：① 仓库名直查 ② 主题词检索 + 别名回捞（补上「中文标题不带仓库名」的漏检）
> 自营判定：视频 UP 主 = 仓库作者 / owner 显示名 / 仓库主页挂作者 B站空间 → 该视频只记录播放量，不计入传播度
> 数据：GitHub REST API + B站 wbi 搜索接口；候选池 122 → 15 入选

## 一、无人机 / 飞控

### 1. [LeZed97/OpenG3](https://github.com/LeZed97/OpenG3) · 33★ · Rust · AGPL-3.0 · 上线 0.7 天
把 DJI Goggles 3 变成标准 USB 视频设备的 Rust 用户态实现，不碰官方固件。
- **增速**：47★/天（本期第一）
- **曝光**：名称 0 条；主题词「大疆 G3 模拟」17 条、最高 17,871 播放（`〖T.O.P.〗史上最低价格，"大疆眼镜"无损接入模拟方案`）→ **赛道很热、项目无人提及**
- **为什么值得关注**：需求侧已有一万八千人看过同类方案，供给侧这个仓库才上线一天——典型的「赛道热、项目空窗」

### 2. [mojavemesa-lgtm/fuck-visor](https://github.com/mojavemesa-lgtm/fuck-visor) · 31★ · C · 上线 1 天
同目标的硬改路线：给 V6 眼镜重接线 + 改固件，关掉大疆检测后输出模拟视频。
- **增速**：31★/天
- **曝光**：名称 0；同赛道 17 条（同上）→ 项目冷
- **为什么值得关注**：与 OpenG3 构成「软件派 vs 硬改派」，适合做二选一对比选题；名字带脏话，引用注意场合

### 3. [RetiaLLC/DroneSim](https://github.com/RetiaLLC/DroneSim) · 36★ · C · 上线 7.5 天
用一块 ESP32-C5 触摸板产生「类无人机」测试信号，当 FPV 图传/接收机调测的廉价信号源。
- **增速**：4.8★/天，仍在提交
- **曝光**：名称 0；主题「ESP32 无人机图传」19 条、最高 72,057（乐鑫 ESP-Drone 教程等）→ 赛道热、项目冷
- **为什么值得关注**：几十元硬件替代几千元信号源，是「测试仪器」类刚需

### 4. [agamrossen/VolAnti](https://github.com/agamrossen/VolAnti) · 492★ · C · 上线 94 天
用声学手段探测「无射频」光纤 FPV 无人机的开源方案。
- **增速**：5.2★/天，94 天 492★ 属稳步上升
- **曝光**：名称 9 条但**全是跑鞋品牌 VOLANTI 撞名**（最高 6.2 万），加「无人机」0 条；主题「光纤无人机」20 条最高 46.6 万（俄乌战场科普）→ **赛道极热、项目冷**
- **为什么值得关注**：反无人机里最难的静默目标方向，B站只有战场科普、没有技术方案

### 5. [colonelpanichacks/oui-spy-recon-app](https://github.com/colonelpanichacks/oui-spy-recon-app) · 71★ · HTML · MIT · 上线 14.6 天
OUI-SPY 硬件（Wi-Fi 设备侦测，可用于无人机探测）的配套 Web 应用，Kali 一键装。
- **增速**：4.9★/天
- **曝光**：名称 0；主题「WiFi 无人机探测」最高 62,205（UOM 登记、ESP32 WiFi 雷达）→ 相邻赛道热、项目冷
- **为什么值得关注**：硬件+软件一体的小生态，作者有反制工具开发连续性

## 二、无人机关键技术（链路 / 规避 / 重建 / 导航）

### 6. [gilankpam/kepyur](https://github.com/gilankpam/kepyur) · 96★ · C++ · GPL-2.0 · 上线 29.7 天
用 RTL8812 网卡做 SDR 接收，把模拟图传与 HDZero 接进 DJI Goggles 3 的桥接工具。
- **增速**：3.2★/天
- **曝光**：名称 1 条 399 播放（实测 Wi-Fi 适配器看 HDZero 视角）；主题「RTL8812 FPV」最高 135,889（7 元网卡焊接视频）→ 刚刚有人试，未扩散
- **为什么值得关注**：卡在 B站 FPV 圈最热的「链路改装」痛点上，且已有真实上手视频作背书

### 7. [Ammaar-Alam/goggles-bridge](https://github.com/Ammaar-Alam/goggles-bridge) · 160★ · Python · GPL-3.0 · 上线 32.2 天
把 **原厂** DJI Goggles 2 / Integra 变成通用 USB 显示器（Win/macOS 双端）。
- **增速**：5★/天
- **曝光**：名称 0；主题「大疆眼镜图传」最高 41.4 万 → 赛道热、项目冷
- **为什么值得关注**：OpenG3 只覆盖 Goggles 3，这个覆盖 Goggles 2/Integra 存量机型，两者互补

### 8. [amap-cvlab/ABot-Recon](https://github.com/amap-cvlab/ABot-Recon) · 1,496★ · Python · Apache-2.0 · 上线 103.7 天
从单目视频流做流式三维重建（高德 CV Lab）。
- **增速**：14.4★/天，稳定爬升
- **曝光**：名称 0；主题「流式三维重建」仅 2 条、最高 74 播放 → **连赛道都冷**
- **为什么值得关注**：大厂开源、Apache-2.0、文档友好，适合做二次开发底座；B站几乎零覆盖

### 9. [AndriiShramko/shramko-analog-fpv-link](https://github.com/AndriiShramko/shramko-analog-fpv-link) · 12★ · Python · AGPL-3.0 · 上线 3.4 天
让 DJI Goggles 3 接收 5.8G 模拟图传的另一个实现（早于 OpenG3 两周）。
- **增速**：3.5★/天（基数小）
- **曝光**：名称 0；主题「模拟图传 Goggles」19 条最高 34,917，均为通用教程 → 项目冷
- **为什么值得关注**：同赛道先行者，适合与 OpenG3 做技术路线对比

### 10. [walmfml88886666/go2-rule-based-inspection-navigation](https://github.com/walmfml88886666/go2-rule-based-inspection-navigation) · 69★ · Python · 上线 19.7 天
面向室内外四足巡检的规则式导航（ROS2/Nav2 风格）。
- **增速**：3.5★/天
- **曝光**：名称 0；主题「四足巡检导航」最高 22.9 万（宇树机器狗测评）→ 赛道热、项目冷
- **为什么值得关注**：机器狗巡检是 2026 落地最快的场景之一，规则式方案比端到端更容易复现

## 三、DIY / Maker

### 11. [LuwuDynamics/xgoduck_hardware](https://github.com/LuwuDynamics/xgoduck_hardware) · 2,138★ · 上线 75.7 天
开源机器鸭硬件 + LLM 语音群控（语音指挥一群机器鸭）。
- **增速**：28.2★/天
- **曝光**：名称 0；主题「机器鸭」14 条最高 **50.2 万**——但那是**英伟达黄仁勋的机器鸭**，与本项目无关；本项目只有 1 条 642 播放的语音群控演示 → 项目冷
- **为什么值得关注**：蹭到了「机器鸭」大话题的免费流量，但项目本体几乎没被讲；硬件+群控组合稀缺

### 12. [AFangTeam/PrintLab](https://github.com/AFangTeam/PrintLab) · 628★ · Python · 上线 28 天
面向 3D 打印的 Python 工具库（出图/切片周边工作流）。
- **增速**：22.4★/天
- **曝光**：名称 0（「PRINTLAB」2 条是 Blender 教程撞名）；主题「3D打印 开源」最高 51,726 → 赛道热、项目冷
- **为什么值得关注**：28 天 628★，中文作者、迭代快，3D 打印+代码交叉位

### 13. [DJMcNewgent/DabbleCAD](https://github.com/DJMcNewgent/DabbleCAD) · 193★ · JavaScript · Apache-2.0 · 上线 24 天
浏览器里的「随手涂鸦 → 参数化 CAD」，草图直接变可编辑模型。
- **增速**：8★/天，今日仍在提交
- **曝光**：名称 0；主题「涂鸦 CAD」最高 79.4 万全是沙雕动画/教程 → 只有泛话题，无同类项目
- **为什么值得关注**：CAD 是 maker 入口级工具，浏览器化 + 涂鸦交互是差异化点

### 14. [Kai-Jungsthoefel/SOMA](https://github.com/Kai-Jungsthoefel/SOMA) · 611★ · TypeScript · GPL-3.0 · 上线 59.3 天
浏览器内 CadQuery 式参数化建模（代码即模型）。
- **增速**：10.3★/天
- **曝光**：名称 0；主题「参数化建模」最高 28.7 万（CAD/CATIA 教程，非同类）→ 项目冷
- **为什么值得关注**：与 DabbleCAD 构成「代码派 vs 涂鸦派」对照，适合对比评测

### 15. [NavidArd/doso](https://github.com/NavidArd/doso) · 32★ · C++ · 上线 9.3 天
3D 打印的智能咖啡豆分装机（doser），给家用咖啡机做定量出豆。
- **增速**：3.4★/天
- **曝光**：名称 0；主题「咖啡 doser ESP32」最高 12,691（咖啡机改装）→ 项目冷
- **为什么值得关注**：极早期但场景清晰，咖啡机改装是 maker 圈长尾话题

## 四、被双路核查筛掉的（反例，供校准口径）

| 项目 | 数据 | 淘汰原因（双路核查发现） |
|---|---|---|
| [Robbyant/lingbot-map-v2](https://github.com/Robbyant/lingbot-map-v2) | 734★ / 12.7 天 / 57.8★/天 | 名称直查 **0 条**，但主题词回捞到 1 条 **1,267 播放**的解析视频（「拆解 LingBot-Map 2.0 的记忆重整机制与开源代码真相」）→ 刚过 1000 阈值，**降为观察** |
| [vjg28/diy-reachy-mini](https://github.com/vjg28/diy-reachy-mini) | 36★ / 9.5 天 | 回捞到 11 条 Reachy Mini 相关，含「reachy mini机器人复刻」**1,633 播放** → 品类已被讲 |
| [TRELLIS-Studio](https://github.com/TRELLIS-Studio/...) | 394★ / 34 天 | 别名「TRELLIS」回捞 2 条、最高 **27,250 播放** → 已传播 |
| [Twotoz/C5VRX](https://github.com/Twotoz/C5VRX) | 591★ / 100 天 | 名称直查 8 条，UP 主多为 GustavWalker（疑似作者，待确认）；第三方最高 **786** → 按现口径属冷，列「观察」 |
| [FlashCat-Jordan/Flashduck](https://github.com/FlashCat-Jordan/Flashduck) | 199★ / 39 天 | 两条均为**作者自营**（UP 闪猫侠机器人，owner 显示名 Shanmao_Jordan、主页 shanmaotech.cn）→ 不计入传播度；自营已触达 **7,355**，列「观察」 |
| [Nikus-tw/single-propeller-drone](https://github.com/Nikus-tw/single-propeller-drone) | 606★ / 59 天 | 中文配音搬运视频 + 微博 4,136 播放 → 已传播 |

## 五、这套口径怎么用（可复用）

1. **新**：`created` ≤180 天硬门槛，避免老项目靠新 star 冒充。
2. **快**：优先近 7 日快照真实涨星（`data/star_history.jsonl`），首跑用 `stars/天数` 兜底并注明。
3. **冷（双路）**：
   - 路线 A：仓库名直查 → 精确，但中文搬运常不带仓库名，会漏；
   - 路线 B：主题词检索 + 别名回捞（`lingbot`、`reachy mini`、`机器鸭` 这类中文/简称别名）→ 补漏，但会撞名/蹭到泛话题，需人工判读；
   - 判定仍按 **项目本体 ≤2 条且最高播放 <1000**；**赛道热度只作背景，不作淘汰依据**。
   - **自营剔除**：视频 UP 主 = 作者本人（显示名 / owner / 主页链接可判）→ 只记录播放量、不计入传播度；作者自己已在推，说明项目在动，但不代表「已被第三方大范围传播」。
4. **实**：排除 fork/归档/破解搬运/纯列表；`10 ≤ stars ≤ 5000`，小仓库允许「星少但增速快」的快车道。

**两个必须人工判的坑**：
- **撞名**：VolAnti ↔ 跑鞋 VOLANTI、PrintLab ↔ Blender 教程、SOMA、DabbleCAD 都是泛词 → 一定加限定词复核；
- **蹭话题**：xgoduck 的「机器鸭」50 万播放来自英伟达，不是本项目 → 看视频标题主体是谁。
