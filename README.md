# 盘后 · AfterTrade

交易情绪日记与复盘 App（iOS 优先，Flutter 实现）。纯本地、无账号、无后端、不接行情、不算盈亏、不上传数据。

- 中文名：**盘后**；英文名：**AfterTrade**
- 卡片物件名：盘后卡 / AfterTrade Card
- 一句话：收盘后花五分钟，记下情绪、动作与纪律，生成一张只给自己看的盘后卡。

## 目录

| 路径 | 说明 |
|---|---|
| `shoupan_card/` | Flutter 工程源码（iOS） |
| `PRD-盘后-v0.1.md` | 产品需求文档与全部决策记录 |
| `盘后-AppStore-上架材料.md` | App Store Connect 成稿、ASO、审核备注、TestFlight 与备案清单 |
| `盘后-真机测试清单.md` / `AfterTrade-Device-Test-Checklist.md` | 中英真机测试清单 T01–T10 |
| `盘后-隐私政策.html` | 对外隐私政策页（中英双语） |
| `盘后-产品页面.html` | 对外产品介绍页（中英双语） |
| `盘后-技术支持页面.html` | 对外技术支持页（中英双语 FAQ） |
| `盘后-高保真-v0.1.html` | 高保真界面设计板 |
| `盘后-App图标-1024.png` | App Store 1024 图标（源自 `盘后-logo-原始.png`） |
| `screenshots/` | 界面走查截图与 App Store 三档成图（6.5" / 6.7" / 6.9" × 中英） |
| `assets/patterns/` | 情绪纹理素材 |

## 本地运行

```bash
cd shoupan_card
flutter pub get
cd ios && pod install && cd ..
flutter run
```

iOS 构建需使用 workspace：

```bash
cd shoupan_card/ios
xcodebuild -workspace Runner.xcworkspace -sdk iphonesimulator \
  -configuration Debug -scheme Runner \
  -destination 'generic/platform=iOS Simulator' build
```

## 测试

```bash
cd shoupan_card
flutter analyze
flutter test
```

## 对外网页

`盘后-产品页面.html`、`盘后-技术支持页面.html`、`盘后-隐私政策.html` 为自包含单文件（无外部 CDN），可同目录直接静态托管。上线前需替换：

- `___APP_STORE_URL___`（产品页下载按钮）
- `___SUPPORT_EMAIL___`（技术支持页反馈邮箱）
