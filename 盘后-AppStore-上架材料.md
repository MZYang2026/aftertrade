# 盘后 · App Store 上架材料清单（v1.0）

> 对应 PRD §14.3 / §14.4 / §14.5 / §16.24。App 名称 2026-12-25 拍板为 **盘后 / AfterTrade**（原「收盘卡」）。
> 本文所有【】内为可直接粘贴到 App Store Connect 的成稿；`___` 为需要你补的占位（版权主体、开发者、备案号等）。

---

## 0. 一页速览

| 项 | 值 |
|---|---|
| App 名称（中文） | 盘后 |
| App 名称（英文） | AfterTrade |
| 副标题（中文，≤30 字符） | 交易情绪日记与复盘 |
| 副标题（英文，≤30 字符） | Trading Mood Journal |
| 主类别 | 效率（Productivity） |
| 年龄分级 | 4+ |
| 定价 | 免费（v1 无内购、无订阅、无广告） |
| 关键词（中） | 复盘,炒股日记,交易心理,管住手,追涨杀跌,情绪,自选,交易日志,纪律,股票日记,投资日志,ETF,手痒,情绪管理,仓位管理,盘后,复盘日记,交易纪律,投资情绪,情绪记录,基金日记,复盘模板 |
| 关键词（英） | journal,trading,mood,discipline,review,stocks,etf,investing,paper trading,impulse,stock journal |
| 隐私政策 URL | `https://mzyang2026.github.io/aftertrade/privacy.html`（已上线，HTTP 200） |
| 支持网址 / 营销网址 | 支持 `https://mzyang2026.github.io/aftertrade/support.html`；营销 `https://mzyang2026.github.io/aftertrade/product.html`（三页互链） |
| 版本号 | 1.0.0（build 1） |
| Bundle ID | `com.mingzheyang.aftertrade`（2026-12-27 定稿并已打包上传，ASC App ID 6852448983） |
| 支持设备 | iPhone only（9:16 竖版卡面与截图均按 iPhone 设计，未做 iPad 适配与测试） |
| 截图 | 6 张 × 2 语言 × 3 档尺寸 = 36 张，见 §3 |
| App 图标 | `盘后-App图标-1024.png`（用户提供的金色 logo，RGB 无 alpha；已同步 iOS 全尺寸） |

> ⚠️ **类别选择**：不要选「财务 / Finance」。Finance 类目在部分地区需要金融牌照相关的额外资质，
> 而本 App 不接行情、不荐股，用「效率」类目 + §5 的审核备注是最稳的过审路径。

---

## 1. App 名称、版本与基本信息（App Store Connect）

| 字段 | 填写 |
|---|---|
| 名称 | 盘后 / AfterTrade |
| 副标题 | 交易情绪日记与复盘 / Trading Mood Journal |
| 描述 | 见 §2 |
| What's New | 见 §2.4（首版写「首个版本」） |
| 关键词 | 见 §0 |
| 支持网址 | `https://mzyang2026.github.io/aftertrade/support.html`（`盘后-技术支持页面.html`；也可链到产品页） |
| 营销网址 | `https://mzyang2026.github.io/aftertrade/product.html`（`盘后-产品页面.html`，可空） |
| 隐私政策网址 | `https://mzyang2026.github.io/aftertrade/privacy.html` |
| 版权 | `© 2026 ___` |
| 分类 | 效率 / Productivity |
| 分级 | 4+ |
| 定价 | Free |
| App 加密 | 否（仅用系统标准加密，iCloud 备份由系统托管） |
| 包含广告 | 否 |
| 内购 | 无 |

### 1.1 本地化版本

建议同时提交 **zh-Hans 与 en-US 两个本地化版本**（App 本身已自带中英双语界面，见 PRD §16.23）：

- 「本地化信息」→ 新增 zh-Hans → 名称 / 副标题 / 描述 / 关键词 / What's New 全套中文；
- 新增 en-US → 全套英文（截图用 §3 的英文套）。
- 默认语言设为 **简体中文**（首发市场为中国大陆，PRD §16.23 已按此定）。

---

## 2. 描述文案（可直接粘贴）

### 2.1 中文描述

```
管不住手的时候，先记一笔。

盘后是一件纯本地的交易情绪日记：盘中随手记下「手痒了」，收盘后花 5 分钟答几个问题，
App 就给你一张竖版盘后卡——大字情绪、一句话总结、当天守住了几次纪律。
只记情绪和纪律，不记盈亏，不接行情。

■ 盘中 3 秒记一笔
想追高、想割肉、想补仓，手痒的念头冒出来时按一下「手痒了」。
3 秒冷静呼吸后，App 会追问一句「真的下单了吗？」——
冲动和行动分开记，你才看得清自己是哪一次没忍住。

■ 收盘后 5 分钟，5 个问题
今天的市场什么感觉？做对了什么？做错了什么？纪律守住了吗？明天还做吗？
答不上来就跳过，2 分钟也能封存。
如果体感是「今天亏了吗」，App 会换一套更硬的问题：计划内还是计划外？
违背了哪一条？明天还要做吗？—— 只收事实，不灌鸡汤。

■ 一张盘后卡，一张图就能发
大字情绪 + 一句话 + 当天的纪律格 + 编号，9:16 竖版。
存到相册，或直接丢给朋友。底部一行小字署名，可关。
卡面不出现盈亏数字，也不出现「亏了」标记。

■ 一年情绪，看得见
日历按情绪上色，情绪年轮把一年摊开，
洞察页告诉你：哪个时段最容易手痒、手痒之后真下单的比例是多少、
哪类资产最让你冲动、平均情绪如何。
周报月报一键出图，同样一张纸的质感。

■ 数据只在这台设备上
没有账号，没有登录，没有网络请求，没有第三方统计或广告 SDK。
所有记录都在本机 SQLite 里，你可以随时导出 JSON 备份，或一键清空全部数据。

■ 全都有
· 轻持仓 / 自选：标的、资产类别、市场，手填，不接券商
· 决策日志：写下你的逻辑和卖出计划，事后回看
· 按住说话记一笔：设备端离线语音转文字，音频不留存
· 日历 / 情绪年轮 / 洞察 / 周月报 / 卡片墙
· 中英双语界面，随时切换
· 收盘提醒 / 睡前回顾，可关

盘后不接入行情、不计算盈亏、不提供投资建议，也不推荐任何标的。
它只是一件帮你记下交易情绪与纪律的个人日记。

（v1 全部功能免费，无内购、无订阅、无广告。）
```

### 2.2 English Description

```
When the urge hits, write it down first.

AfterTrade is a purely local trading mood journal. Log an urge while the market is open,
spend five minutes answering a few questions after the close, and the app turns it into a
vertical "AfterTrade card" — one big word for your mood, one line for the day, and how many
times you actually held your rule. Mood and discipline only. No P&L, no market data.

■ Log an urge in 3 seconds
About to chase, cut, or average down? Tap "Urge". A 3-second breathing pause follows, then one
question: "Did you actually place the order?" Impulse and action are logged separately, so you
can finally see which ones you acted on.

■ 5 questions, 5 minutes
How did the market feel today? What did you do right? What did you do wrong?
Did you keep your rule? Will you do it again tomorrow?
Skip anything you cannot answer — sealing takes 2 minutes.
If the day went down, the app switches to three harder questions:
In plan or out of plan? Which rule did you break? Are you still doing it tomorrow?
Facts only, no motivational speeches.

■ One card a day, ready to share
Big mood word, one line, the day's discipline grid, and a card number — in 9:16.
Save it to Photos or hand it to a friend. A small signature line sits at the bottom, and you
can turn it off. No profit numbers, no "loss day" badge on the card face.

■ A year of moods, at a glance
A calendar coloured by mood, a mood wheel for the whole year, and an insights page that tells
you when you are most urge-prone, how often you actually went through, and which asset class
pushes your buttons hardest. Weekly and monthly reports export as images.

■ Your data never leaves your phone
No account, no sign-in, no network requests, no third-party analytics or ad SDKs.
Everything lives in a local SQLite database. Export a JSON backup any time, or wipe it all
in one tap.

■ Also included
· Light positions / watchlist: ticker, asset class, market — typed by hand, no broker links
· Decision log: write down your thesis and exit plan, review it later
· Hold to speak: on-device offline transcription, audio never kept
· Calendar / mood wheel / insights / weekly & monthly reports / card wall
· Chinese and English interfaces, switchable anytime
· Close reminder and bedtime review, both optional

AfterTrade has no market data, calculates no P&L, gives no investment advice, and recommends
no securities. It is simply a personal journal for your trading mood and discipline.

(All v1 features are free. No in-app purchases, no subscriptions, no ads.)
```

### 2.3 隐私声明（App Store Connect → App Privacy）

> 每一项都选 **「此 App 未收集数据 / Data Not Collected」**，共 8 项全部如此：

| 问题 | 答案 |
|---|---|
| 联系信息 | 未收集 |
| 健康与健身 | 未收集 |
| 金融信息 | 未收集 |
| 位置 | 未收集 |
| 敏感信息 | 未收集 |
| 通讯录 | 未收集 |
| 使用数据 | 未收集 |
| 标识符 | 未收集 |
| 追踪（Tracking） | **不追踪**（不用于跟踪、不与其他公司数据关联、不用于展示广告） |

同时勾选：
- 「App 的数据不会用于跟踪你」✔
- 「App 的数据不会用于与你无关的广告」✔
- 第三方 SDK：**无**

### 2.4 What's New

**中文（1.0.0 首发）**
```
第一个版本。
盘中随手记、收盘后 5 分钟复盘、一张竖版盘后卡。
数据全在本机，没有账号，没有广告，没有内购。
```

**English (1.0.0)**
```
First release.
Log urges during the session, review in five minutes after the close, keep one vertical
AfterTrade card a day. Everything stays on your device — no account, no ads, no purchases.
```

---

### 2.5 推广文本（Promotional Text，可选）

> App Store Connect 中「推广文本」是**可选字段**（上限 170 字符），可留空；显示在描述上方，且**上线后无需提交新版本即可修改**。若后台看到该栏为空，直接留空不影响提审；需要填的话用下面成稿（中英各一套，已核对字数）。

**中文（70 字符）**
```
管不住手的时候，先记一笔。盘中 3 秒记下冲动，收盘后 5 分钟复盘，生成一张竖版盘后卡。只记情绪和纪律，不记盈亏，不接行情，数据只在本机。
```

**English (160 characters)**
```
Log the urge before you act. 3 seconds during the session, 5 minutes after the close, one vertical card a day. Mood and discipline only, no P&L, on device only.
```

---

## 3. App Store 截图（6 张 × 中英 × 3 档尺寸 = 36 张）

出图脚本已就绪：`shoupan_card/scripts/capture_appstore_shots.sh` 采集原始屏（12 张），
`shoupan_card/scripts/compose_appstore_shots.py` 合成 App Store 尺寸成图，已全部产出：

| 目录 | 尺寸 | 张数 |
|---|---|---|
| `screenshots/appstore/` | 1290 × 2796（6.7"） | 12 |
| `screenshots/appstore/6.5/` | 1242 × 2688（6.5"） | 12 |
| `screenshots/appstore/6.9/` | 1320 × 2868（6.9"） | 12 |

复跑方式：`SIZE=1242x2688 OUT_DIR=../screenshots/appstore/6.5 python3 scripts/compose_appstore_shots.py`（在 `shoupan_card/` 下执行）。

### 3.1 中文套（6 张）

| # | 文件 | 屏内内容 | 顶部主标题 | 副标题 |
|---|---|---|---|---|
| 1 | `01-mood.png` | 引导第 4 屏 · 选情绪 | 今天，你是什么感觉？ | 先给自己一个词 |
| 2 | `02-quick.png` | 盘中 · 「记一笔」快速记录面板 | 手痒了，3 秒记一笔 | 冲动和行动，分开记 |
| 3 | `03-wizard.png` | 复盘向导第 2 问 | 收盘后，5 个问题 | 答不上来就跳过 |
| 4 | `04-card.png` | 今日页 · 已复盘，竖版盘后卡 | 一张盘后卡，记下今天的纪律 | 不记盈亏，不接行情 |
| 5 | `05-wheel.png` | 情绪年轮 | 一年情绪，看得见 | 手痒在什么时候最凶 |
| 6 | `06-privacy.png` | 隐私政策页 | 免费，数据只在本机 | 无账号 · 无网络 · 无 SDK |

### 3.2 英文套（6 张）

| # | 文件 | 顶部主标题 | 副标题 |
|---|---|---|---|
| 1 | `01-mood-en.png` | How does today feel? | Give it one word |
| 2 | `02-quick-en.png` | Log an urge in 3 seconds | Impulse and action, separately |
| 3 | `03-wizard-en.png` | 5 questions after the close | Skip anything you cannot answer |
| 4 | `04-card-en.png` | One card a day of discipline | No P&L, no market data |
| 5 | `05-wheel-en.png` | A year of moods, at a glance | When the urge hits hardest |
| 6 | `06-privacy-en.png` | Free, and it never leaves your phone | No account · No network · No SDK |

### 3.3 截图规范备注

- 尺寸：6.7" = 1290 × 2796；6.9" = 1320 × 2868；6.5" = 1242 × 2688。**三档都要传**（App Store Connect 各档独立上传）。
- 顶部文案区是设计的一部分（合成时绘制），不是系统 UI，别再在 Photoshop 里改。
- 画面内容取自 App 实机渲染，不做后期美化、不加假数据效果。

### 3.4 横屏截屏与产品页面标题素材（2026-12-28 补充）

| 目录 | 尺寸 | 张数 | 用途 |
|---|---|---|---|
| `screenshots/appstore/landscape-2556x1179/` | 2556 × 1179 | 12（中英各 6） | App 预览和截屏（横屏档） |
| `screenshots/appstore/creative-3840x1646/` | 3840 × 1646 | 2（中英各 1） | 标题和搜索结果（21:9 产品页面标题） |

- 复跑：在 `shoupan_card/` 下执行 `python3 scripts/compose_extra_assets.py`，自动校验尺寸与 RGB 无 alpha。
- **3840×1646 安全区**：Apple 官方 Art Safe Area 为 `1646×661 @ (x:1097, y:493)`，标题文案、小 logo 与盘后卡主体均收敛在安全区内；安全区外仅放渐变与氛围图形。PNG 无透明通道，不含价格 / URL / 版权符号 / Apple 荣誉标识。
- 横屏档沿用与竖屏档一致的 6 屏顺序、实机画面与纸感配色：`01-mood` / `02-quick` / `03-wizard` / `04-card` / `05-wheel` / `06-privacy`，英文版加 `-en` 后缀。

---

## 4. 对外网页（隐私政策 / 产品页 / 技术支持页）

三页均为**自包含单文件 HTML**（logo 与产品页截图已内嵌，无外部 CDN/字体依赖），中英双语、视觉同源、顶部导航互链。已通过 `shoupan_card/scripts/prepare_site.py` 生成英文路径副本放于 `docs/`，并托管在 GitHub Pages（仓库 `MZYang2026/aftertrade`，公开，`main` 分支 `/docs`）：

| 文件 | 线上网址 | App Store Connect 字段 |
|---|---|---|
| `docs/privacy.html`（源 `盘后-隐私政策.html`） | `https://mzyang2026.github.io/aftertrade/privacy.html` | 隐私政策网址 |
| `docs/product.html`（源 `盘后-产品页面.html`） | `https://mzyang2026.github.io/aftertrade/product.html` | 营销网址 / 支持网址 |
| `docs/support.html`（源 `盘后-技术支持页面.html`） | `https://mzyang2026.github.io/aftertrade/support.html` | 支持网址 |

占位符已替换：`___APP_STORE_URL___` → `https://apps.apple.com/app/id6852448983`，`___SUPPORT_EMAIL___` → `aurelight@163.com`。三页及首页均实测 HTTP 200，无残留占位符。
- App 内也可离线查看该页 —— 审核员即使断网也能看到。
- 备案（§8）通常也要求一份可访问的隐私政策，用同一个 URL 即可。

---

## 5. 审核备注（Review Notes）—— 直接粘贴

### 5.1 中文版

```
本 App 是一个纯本地的个人交易情绪日记工具，请审核员特别注意以下几点，以便快速判断合规性：

1. 无行情、无盈亏。App 不接入任何行情源，不与任何券商 / 交易所 / 行情供应商对接；
   App 内不存在股票价格、涨跌幅、盈亏金额、收益率、持仓市值的任何计算或展示。
2. 无投资建议。不推荐、不排行、不撮合任何证券，App 内没有可点击的金融产品或交易入口。
3. 无账号、无服务端、无网络请求。App 不含任何服务器端点，不含广告、归因、埋点或第三方分析 SDK。
4. 数据只在本机。用户录入的盘中记录、复盘答案、决策日志、标签，全部保存在设备本机的
   SQLite 数据库（App Documents 目录）。「我 › 设置 › 数据 › 清空全部数据」可一键删除。
5. 无内购、无订阅、无广告、无付费墙。v1 全部功能免费。
6. 仅申请三项系统权限：
   - 照片：用户主动选封面截图、或点「存到相册」时才访问；存图只写不读相册。
   - 麦克风与语音识别：按住话筒键说话时启用，强制设备端离线识别，音频不保存、不上传。
   - 通知：用户主动打开每日提醒后才安排本机通知，可随时关闭。
7. App 内提供完整隐私政策页：「我 › 设置 › 隐私政策」；另有可公开访问的网页版隐私政策。
8. App Store Connect 的 App Privacy 问卷全部选择「未收集数据」，且不追踪用户。

体验路径（无需登录、无需注册）：
首启 3 屏引导 → 第 4 屏直接选今天的情绪 → 今日页点「记一笔」→ 收盘后点「开始复盘」
→ 5 个问题（可跳过）→ 盖章封存 → 生成今天的竖版盘后卡 → 可存相册 / 系统分享。
系统设置里改「界面语言」可即时切到英文。

如需任何补充材料，可提供 TestFlight 构建或直接在审核备注中索取。
```

### 5.2 English

```
AfterTrade is a purely local personal journal for trading mood and discipline.
Please note the following to make the compliance review fast:

1. No market data, no P&L. The app integrates with no data feed, broker, exchange or market
   vendor. There is no computation or display of prices, percentage moves, profit/loss
   amounts, returns or position values anywhere in the app.
2. No investment advice. The app never recommends, ranks or matches securities, and contains
   no tappable financial product or trading entry point.
3. No account, no backend, no network requests. There are no endpoints, no ads, no attribution
   and no third-party analytics SDKs.
4. Data stays on device. Notes, review answers, decision log and tags are stored in a local
   SQLite database in the app's Documents directory. "Me › Settings › Data › Clear All Data"
   removes everything in one tap.
5. No in-app purchases, no subscriptions, no ads, no paywall. Every v1 feature is free.
6. Three system permissions only:
   - Photos: accessed only when the user picks a cover screenshot or taps "Save to Photos";
     saving writes only and never reads the library.
   - Microphone & Speech Recognition: active only while holding the mic button, forced to
     on-device offline recognition; audio is never saved or uploaded.
   - Notifications: scheduled only after the user enables a daily reminder; can be turned off.
7. A full privacy policy is available in-app under "Me › Settings › Privacy Policy", plus a
   public web version.
8. Every App Privacy question is answered "Data Not Collected", and the app does not track
   users.

Suggested path (no sign-up required): onboarding → pick today's mood → tap "Log it" during the
session → "Start review" after the close → 5 questions (any may be skipped) → seal → your
vertical AfterTrade card → save or share. Switch to English any time in "Me › Settings ›
Interface Language".

Happy to provide a TestFlight build on request.
```

---

## 6. 年龄分级问卷（4+ 的填法）

| 问题 | 答案 |
|---|---|
| 是否含暴力、恐怖、脏话、成人/暗示内容 | 否 |
| 是否含博彩（模拟赌博除外） | 否 |
| 是否含未经许可的现实暴力内容 | 否 |
| 是否含色情或裸体 | 否 |
| 是否含酒精、烟草、毒品 | 否 |
| 是否允许用户交流内容 | 否（无 UGC、无用户间通信） |
| 是否显示用户生成内容（无内容审核） | 否 |
| 是否有信息位置分级 | 否 |
| 是否含医疗服务 | 否 |
| 是否含赌博模拟 | 否 |
| 是否有「未经许可的第三方人物」 | 否 |

> 注意：分类为「效率」而非「财务」，年龄分级问题里不涉及博彩 / 金融产品。若审核员误判，
> 用 §5 的审核备注纠正。

---

## 7. TestFlight 测试说明（给内测 / 外测同学）

### 7.1 内测（最多 100 人，无需 Beta 审核，适合自测与同事）

1. Xcode → Product → Archive，勾选 **Any iOS Device (arm64)**；
2. Distribute App → App Store Connect → 上传构建 → 等待处理（通常 5–30 分钟）；
3. App Store Connect → TestFlight → iOS Builds → 选该构建 → 添加测试员邮箱；
4. 测试员在 TestFlight App 里安装。

命令行等价：

```bash
# 打包并上传（需 App Store Connect API Key，之前的 App Store 发布流程已复用同一套凭据）
flutter build ipa --release
xcrun altool --upload-app -f build/ios/ipa/panhou.ipa -t ios --apiKey <KeyID>.p8
```

### 7.2 外测（最多 10 000 人，需 Beta App Review，通常 1–3 天）

- TestFlight → 外测 → 创建测试组 → 填「测试信息 / What to Test」与「反馈邮箱」；
- 首次提交需完成 App 隐私问卷（照抄 §2.3 全选「未收集」）。

### 7.3 给测试员的说明模板

```
盘后（AfterTrade）是一个纯本地的交易情绪日记：盘中记手痒，收盘后答 5 个问题，
生成一张竖版盘后卡。数据只在这台设备上，没有账号，没有广告，没有内购。

请重点看：
1. 首启引导 4 屏，第 4 屏选情绪后直接进今日页；
2. 盘中点「手痒了」→ 3 秒呼吸 → 「真的下单了吗？」；
3. 收盘后点「开始复盘」→ 5 个问题（可跳过）→ 盖章封存 → 出盘后卡；
4. 「存到相册」与「分享给朋友」是否正常；
5. 「我 › 设置 › 界面语言」切到 English，界面是否整体即时切换；
6. 收盘提醒能否弹出（需在系统设置里允许通知）。

反馈问题请附：机型 / iOS 版本 / 复现步骤 / 截图。
```

---

## 8. APP 备案（工信部，纯本地 App 也要办）

**最容易漏、耗时最长的一项，先启动。** 参考路径：中国大陆上架的 App 需在工信部政务服务平台完成
ICP 备案 / APP 备案（各省通信管理局），由开发者账号主体提交。

需要准备的材料（一般清单，按属地要求略有差异）：

| # | 材料 | 说明 |
|---|---|---|
| 1 | 开发者主体证明 | 企业：营业执照；个人：身份证 + 实名认证 |
| 2 | APP 名称与包名 | 盘后 / `com.mingzheyang.aftertrade`（须与提审一致） |
| 3 | APP 功能说明 | 可直接引用本文 §2.1 描述 + §5.1 审核备注 |
| 4 | 隐私政策 URL | 同 §4 |
| 5 | 域名备案（ICP） | 若隐私政策页托管在自己的域名下，需先完成 ICP 备案；用 GitHub Pages / 对象存储可省这一步 |
| 6 | 网络接入服务商信息 | 纯本地 App 无服务器；审核时按「不涉及」说明 |
| 7 | 平台承诺书 / 负责人身份核验 | 属地通信管理局模板 |
| 8 | 安全评估说明 | 说明无账号体系、无用户数据外传；一般纯本地 App 不要求等保 |

**节奏建议**：备案周期通常 7–20 个工作日，**与 TestFlight 测试并行启动**；拿到备案号后填进
App Store Connect 的「App 备案信息」一栏，才能提交中国区审核。

> 详细表单以属地通信管理局最新要求为准，本文是材料清单与填写口径，不是法律意见。

---

## 9. 软著（建议，非强制）

- 名称建议与 App 一致：**《盘后交易情绪日记软件 V1.0》**（或企业习惯的「XX 软件著作权」）；
- 保护对象：App 源代码 + 说明书（说明书可用本文档 + App 截图拼装）；
- 用途：维权（Apple 下架申诉、商标异议）、后续安卓上架备案、部分地区补贴申报的常见材料；
- 周期：普通件约 30 个工作日，加急另计。

---

## 10. 提审前最终检查表

**代码 / 配置**

- [x] Bundle ID 定稿：`com.mingzheyang.aftertrade`（Xcode Runner / RunnerTests、ASC App 6852448983、分发 profile `AfterTrade App Store` 已同步）
- [ ] `CFBundleDisplayName` = 盘后 / AfterTrade（已改：zh-Hans.lproj + en.lproj + Info.plist）
- [ ] 版本号 1.0.0 (build 1)，`pubspec.yaml` 的 `version:` 与 Xcode `MARKETING_VERSION` / `CURRENT_PROJECT_VERSION` 一致
- [x] Release 签名证书 + Provisioning Profile：`Apple Distribution: mingzhe yang (M33U5CZPHL)` + `AfterTrade App Store`（`com.mingzheyang.aftertrade`，有效期至 2027-02-02）
- [ ] `flutter build ipa --release` 通过；`flutter analyze` 0 issue；`flutter test` 全绿
- [ ] `PrivacyInfo.xcprivacy` 已在 Runner Resources 里（已确认打进 App 包）
- [ ] iOS 权限文案中英两套完整（`zh-Hans.lproj/InfoPlist.strings` + `en.lproj/InfoPlist.strings`）
- [ ] 隐私政策页 App 内可打开（断网也可见）

**素材**

- [x] 6.5" / 6.7" / 6.9" 三档截图各 6 张（中文）—— 已产出，见 §3
- [x] 6.5" / 6.7" / 6.9" 三档截图各 6 张（英文）—— 已产出，见 §3
- [x] App 图标 1024×1024（RGB 无 alpha、无圆角）—— 已采用用户提供的金色 logo，见 `盘后-App图标-1024.png`；原图 `盘后-logo-原始.png`，生成脚本 `shoupan_card/scripts/generate_app_icon.py`，已同步 iOS AppIcon.appiconset 全部尺寸
- [ ] App 预览视频（可选，30 秒内）

**后台填写**

- [ ] 名称 / 副标题 / 描述 / 关键词 / What's New（中 + 英）；推广文本可选，可留空或用 §2.5 成稿
- [ ] App Privacy 问卷全选「未收集」
- [ ] 分类「效率」、分级 4+
- [x] 隐私政策 URL 已上线可访问（`https://mzyang2026.github.io/aftertrade/privacy.html`）；产品页下载链接与支持页邮箱已替换
- [ ] 审核备注已粘贴（§5）
- [ ] 联系方式（邮箱 + 电话）+ 演示账号：**本 App 无账号**，此项按「不需要」处理并注明
- [ ] App 备案号已拿到并填入
- [ ] 出口合规：未使用加密 → 声明为「否」；若 iCloud 备份走系统默认，按 Apple 指引回答

**发布**

- [ ] 版本 1.0.0 选择「手动发布」还是「通过审核后自动发布」（冲量期建议手动，与 TestFlight 同步节奏）
- [ ] 分阶段发布：先 5% 或 20%，观察崩溃率与首日留存再放开
- [ ] 提审后同步准备小红书 / 抖音冷启动内容（空仓第 N 天 / 大绿日手痒 3 次这类自嘲共鸣，不自夸收益）

---

## 11. 命名变更记录

| 日期 | 名称 | 说明 |
|---|---|---|
| 2026-12-16 | 候选：十五点 / 盘后 / 收盘卡 / 手痒 | PRD §11 挂起，等待 ASO 首词确认 |
| 2026-12-25 | **盘后 / After Hours** | 拍板。App 品牌名改「盘后」；App 内那张竖版卡片物件名改「盘后卡」；「收盘后」保留为时段名（收盘之后），与品牌区分。代码内已无「收盘卡」字样。 |
| 2026-12-26 | **盘后 / AfterTrade** | 英文名由 After Hours 改为 **AfterTrade**（中文名「盘后」不变）；同步采用用户提供的金色 logo 作为 App 图标。 |

> 改名影响：iOS 显示名、分享卡署名、隐私政策正文、备份文件名、英文词典、测试断言、PRD 与真机清单文案、中英双套产品页与技术支持页。
> 已全部同步（`flutter analyze` 0 issue，`flutter test` 132 项全过）。
> 2026-12-26 补：引导页顶部品牌位与 `english_preview.dart` 标题的「盘后卡」也修正为「盘后」；App 图标采用用户提供的金色 logo（原文件 `盘后-logo-原始.png`，处理脚本 `scripts/generate_app_icon.py`，1024 RGB 无 alpha）。
> 2026-12-27 补：Bundle ID 定稿为 `com.mingzheyang.aftertrade`（ASC App ID 6852448983）；设备范围收为 iPhone only（缺 iPad Pro 167×167 图标，且版式与截图均为 iPhone 竖版）；iOS 分发 profile `AfterTrade App Store` 已创建，1.0.0 (1) IPA 已上传 App Store Connect。
