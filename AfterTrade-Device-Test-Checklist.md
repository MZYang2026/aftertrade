# AfterTrade · Physical Device Test Checklist (v0.1)

> Purpose: Step-by-step acceptance testing on a physical iPhone, supplementing the iPhone 17 Simulator walkthroughs. Automated tests (129 passing) and simulator UI checks are not repeated here; this checklist focuses on **capabilities the simulator cannot validate** and real-device experience.
> Chinese original: `盘后-真机测试清单.md` · Related PRD: `PRD-盘后-v0.1.md` §16.21 / §16.22 / §16.23.
> Baseline: `flutter analyze` 0 issues · `flutter test` 129 passing · `xcodebuild -sdk iphonesimulator` BUILD SUCCEEDED.
> **Note on UI labels:** The app now ships a bilingual UI (PRD §16.23). Chinese labels are quoted verbatim with an English gloss; switch to English in Me → Settings → **界面语言** ("App Language") → English to see the English strings. Stored data values (moods, tags, tickers, asset classes, backup JSON keys) stay in Chinese by design.

---

## 0. Before You Start

| Item | Detail |
|---|---|
| Device | iPhone 14 Pro "Golden Snitch" (currently `unavailable`; connect via USB, unlock, tap **Trust This Computer**, and enable **Developer Mode**) |
| App | 盘后 · 交易情绪日记 (AfterTrade · Trading Mood Journal), bundle id `com.shoupan.shoupanCard` |
| System permissions | Microphone, Speech Recognition, Photos (Add Photos / read selected photo), Notifications |
| Recommended install | `flutter run --release` (the system review prompt may not appear in Debug builds; use Release / TestFlight for T06) |
| How to use | Check `- [ ]` as you go; log failures in the Issue Log with screenshots |

**Environment check** (run in `/Users/Zhuanz/WorkBuddy/2026-12-16-09-53-35/shoupan_card`):

```bash
xcrun devicectl list devices          # confirm device is available
flutter devices                       # confirm physical device UDID
flutter run --release                 # install and launch on device
```

**Two mandatory prerequisites:**
- [ ] Settings › General › VPN & Device Management › **Developer Mode**: enabled (required on iOS 16+ for first launch)
- [ ] If an older build is installed: **我** (Me) tab → Settings → **清空数据** (Clear Data), or delete and reinstall, so the checklist starts from first launch

**UI quick reference (so you can find every entry):**
- Bottom tabs: **今日** (Today) / **沉淀** (Archive) / **我** (Me)
- **Long-press the date at the top of the Today screen** to open the 3-phase switcher: **盘中** (Intraday) / **收盘后 · 未复盘** (After Close, Not Reviewed) / **已复盘** (Reviewed) — use this instead of waiting for 15:00
- Floating **＋** or **忍住了** ("Held Back") / **随手记一句** ("Quick Note") opens the **记一笔** (Record a Note) sheet; the mic button hints **按住说话，松手转成文字** ("Hold to speak, release to transcribe")
- After-close CTA **把今天想明白** ("Think Through Today") → 5-question review wizard (**下一步** "Next" / **跳过这一问** "Skip This Question" / **封存今天** "Seal Today")
- Reviewed card: **修改** (Edit) / **分享** (Share) → share page with **存到相册** (Save to Photos) / **分享给朋友** (Share with Friends)
- **沉淀** (Archive) tab → All Records page: Timeline / Calendar / Mood Wheel / Insights / Weekly & Monthly Report / Card Wall
- **我** (Me) tab → Settings: **决策日志** (Decision Log) / **标签管理** (Tag Manager) / **全部记录** (All Records) / **收盘提醒** (Close Reminder) / **睡前回顾** (Bedtime Review) / **提醒时间** (Reminder Time, default 15:00) / **跳过冷静呼吸** (Skip Calm Breathing) / **默认市场** (Default Market) / **减少动效** (Reduce Motion) / **隐私政策** (Privacy Policy) / **涨跌配色** (Up/Down Colors) / **导出备份** (Export Backup) / **导入备份** (Import Backup) / **清空数据** (Clear Data)

---

## 1. First-Launch 30-Second Activation (T01)

> Real-device reason: cold-start latency, permission prompt timing, real keyboard and gesture interruptions.

- [ ] **T01-1 Clean reinstall**: Delete the app → reinstall → first launch shows the 3-screen intro with no blank/frozen frames or crash; tap through to screen 4, **今天，什么感觉？** ("How do you feel today?")
- [ ] **T01-2 Permission pacing**: **No** system notification permission dialog during the intro; roughly 2 seconds after choosing a mood and entering Today, the notification prompt appears. The chosen mood is pre-selected in question 1 of the first review wizard (it must **not** mark the day as already reviewed)
- [ ] **T01-3 End-to-end timing**: Time from tapping the app icon to finishing "intro → pick mood → record a note → switch to After Close → seal review". Target: a first meaningful record within ≤ 30 seconds, with no crash or stacked permission dialogs
- [ ] **T01-4 Shown once**: Force-quit and relaunch — the intro does not appear again; the app opens directly to Today

Result: ______ s ｜ Interruption: □ Smooth □ Slightly intrusive □ Disruptive ｜ Issue ID ______

---

## 2. Hold to Speak · On-Device Speech Recognition (T02)

> Real-device reason: `SFSpeechRecognizer` on-device Chinese recognition requires real hardware, microphone authorization and offline speech packs; the simulator cannot validate it.
> Channel: `com.shoupan.speech`, `requiresOnDeviceRecognition = true`; audio never leaves the device.

- [ ] **T02-1 Offline Chinese pack**: Download the Simplified Chinese offline dictation pack in Settings; enable **Airplane Mode** to verify recognition still works offline
- [ ] **T02-2 First authorization**: Today → floating **＋** → **记一笔** → long-press the mic button; microphone and speech recognition permission dialogs appear with matching purpose text. Tap **Allow**
- [ ] **T02-3 Live recognition**: Say a short Chinese phrase (e.g. "追高了，忍住没买" — "Chased too high, held back from buying") and release; text populates the **一句话** (One Line) field with acceptable accuracy and no garbled output
- [ ] **T02-4 Denied path**: Settings → AfterTrade → turn off Microphone or Speech Recognition → long-press the mic again; a Chinese guidance message appears with no crash, and typing still works
- [ ] **T02-5 Edge gestures**: A short tap only shows a hint (no recording); sliding up to cancel, backgrounding, or locking the screen mid-recording leaves no stuck recording state or frozen UI

Result: Offline recognition □ Pass □ Fail ｜ Accuracy: □ Acceptable □ Needs work ｜ Issue ID ______

---

## 3. Photo Permissions & Image Export (T03)

> Real-device reason: `gal` "Add Photos" authorization on hardware, single-photo picker behavior, and actual writes to the Photos library.
> Permissions used: Add Photos only, plus single-photo read when choosing a cover; no full library access.

- [ ] **T03-1 Save card authorization**: Switch to **已复盘** (Reviewed) → **分享** (Share) → **存到相册** (Save to Photos); first-time "Add Photos" prompt appears → tap **Allow** → confirmation "已存到相册" ("Saved to Photos")
- [ ] **T03-2 Export integrity**: Open the native Photos app → latest image is the 3× PNG card (1074×1806), opaque paper background, no black corners, crisp Chinese text
- [ ] **T03-3 Denied path**: Settings → AfterTrade → Photos → set to **None** / disable Add Photos → tap **存到相册** again; Chinese guidance appears ("去 设置 › 盘后 › 照片 里允许『添加照片』再试") with no crash, and retry works once permission is restored
- [ ] **T03-4 Weekly/monthly report image**: **沉淀** → All Records → **周报 / 月报** (Weekly / Monthly) → **存到相册**; filename is `shoupan-report-month-YYYYMM` (monthly) or `shoupan-report-week-YYYYMMDD` (weekly, Monday's date), and the card includes the footer "盘后 · 交易情绪日记 / 不含盈亏 · 不构成建议" ("No P&L · Not investment advice")
- [ ] **T03-5 Cover selection & crop**: Start a new review → question 5 → choose a real photo from the library → **调整取景** (Adjust Crop): one-finger drag, two-finger pinch, `− / ＋`, then **用它当封面** (Use as Cover) → seal → the card's Polaroid matches the chosen crop; force-quit and relaunch, cover and crop persist

Result: □ All pass □ Exceptions ｜ Issue ID ______

---

## 4. System Share Sheet (T04)

> Real-device reason: `share_plus` must be verified against real iOS share extensions to confirm the PNG file is accepted by destination apps.

- [ ] **T04-1 Share card**: Reviewed card → **分享** → **分享给朋友** (Share with Friends); the system share sheet opens with a PNG thumbnail
- [ ] **T04-2 Destination apps**: Share to at least 2 of: **Notes**, **WeChat** (File Transfer), **Xiaohongshu / RED** (draft); the image renders completely, not blank
- [ ] **T04-3 Report share**: Weekly/monthly report → **分享给朋友**; works the same way. On iPad, the popover anchor sits near the button
- [ ] **T04-4 Cancel**: Dismiss the share sheet without selecting a target; app state is unchanged with no error toast

Result: Destinations verified ____________ ｜ Issue ID ______

---

## 5. Local Notifications (T05)

> Real-device reason: `UNUserNotificationCenter` calendar triggers must be checked on the Lock Screen, banner, and Notification Center; simulator behavior is unreliable.
> Channel: `com.shoupan.notifications`; copy: "收盘了 / 花五分钟，把今天合上吧。" ("Market's closed / Take five minutes to close out today.") and "睡前回顾 / 今天记下来了吗？一句话也算。" ("Bedtime review / Did you write today down? One line counts.")

- [ ] **T05-1 Consent & toggles**: **我** → Settings → enable **收盘提醒** (Close Reminder) → system notification permission appears → tap **Allow**; also enable **睡前回顾** (Bedtime Review, fixed at 21:30)
- [ ] **T05-2 Real trigger**: Tap **提醒时间** (Reminder Time) and set Close Reminder to **current time + 2 minutes**; lock the screen and wait → banner / Lock Screen / Notification Center shows "收盘了"; tapping it opens the app without a crash
- [ ] **T05-3 Denied path**: Settings → AfterTrade → Notifications → Off → change a reminder setting again; the app shows a Chinese notice and saves the setting normally without repeated prompts
- [ ] **T05-4 Off clears pending**: Turn off both **收盘提醒** and **睡前回顾**, wait past the originally scheduled time + 1 minute, and confirm **no** notification arrives (pending requests removed)
- [ ] **T05-5 Background/resume**: Background the app for ≥ 30 minutes and return; records stay intact and notifications do not pile up

Result: On time: □ Yes □ Off by ___ min ｜ Issue ID ______

---

## 6. App Store Review Prompt (T06)

> Real-device reason: `SKStoreReviewController` is throttled by Apple and may not display in Debug builds; verify with Release / TestFlight.
> Channel: `com.shoupan.review`; triggers once after a **complete** review generates a card (`meta.review_prompted`).

- [ ] **T06-1 Release build**: Install via `flutter run --release` or TestFlight; confirm the review prompt has not been triggered yet
- [ ] **T06-2 Complete review trigger**: Switch to **收盘后** → **把今天想明白** → pick a mood in Q1, answer at least one of Q2–Q4 (making `isFull = true`) → **封存今天**; observe whether the system review dialog appears (Apple may suppress it due to annual quota — that is expected)
- [ ] **T06-3 Only once**: Tap **修改** (Edit), seal again, and confirm no second review request
- [ ] **T06-4 Brief review does not trigger**: On another day, seal with Q1 only (brief review); no review prompt should appear

Result: □ Prompt shown □ Suppressed by Apple (normal) □ Abnormal repeat ｜ Issue ID ______

---

## 7. Persistence, Backup & Stability (T07)

> Real-device reason: on-device storage, background suspension/resume, iCloud backup, and backup round-trip.

- [ ] **T07-1 Cold start latency**: Cold-launch 3 times and measure time to interactive Today screen (target < 2 s); no frozen splash or crash
- [ ] **T07-2 Memory & scrolling**: Scroll Timeline / Mood Wheel / Card Wall in **沉淀** for ~1 minute each; seal one review card and export 2 images; no jank, crash, or background termination
- [ ] **T07-3 Background recovery**: Background the app mid-note or mid-review wizard and return; drafts and saved content are intact. A reviewed card with a cover photo restores its cover correctly
- [ ] **T07-4 Backup round-trip**: **我** → Settings → **导出备份** (Export Backup) → save JSON → **清空数据** (Clear Data) → **导入备份** (Import Backup) with that JSON → notes, reviews, decision log, tags, covers and the v4 loss-day fields are all restored
- [ ] **T07-5 iCloud backup**: Confirm the app Documents directory (SQLite + `covers/`) is included in iCloud backup; if a second device on the same Apple ID is available, restore and verify data integrity
- [ ] **T07-6 Malformed data tolerance**: Import an invalid JSON or empty file; a Chinese error is shown and existing data is untouched

Result: Cold starts ______ / ______ / ______ s ｜ Issue ID ______

---

## 8. Real-Device Gestures & Safe Areas (T08)

> Real-device reason: Dynamic Island / notch / Home Indicator / Dynamic Type / small screens are best judged on hardware.

- [ ] **T08-1 Safe areas**: Top date does not collide with the status bar or Dynamic Island; bottom **今日 / 沉淀 / 我** tab bar clears the Home Indicator; bottom sheets (Record a Note, report buttons) are not obscured by the Home bar
- [ ] **T08-2 Gestures**: Swipe back in the review wizard, swipe down to dismiss sheets, long-press date to switch phases, two-finger pinch in cover crop — none conflict with system back gestures
- [ ] **T08-3 Dynamic Type**: Settings → Display & Brightness → Text Size → maximum; check Today, review wizard, Settings and share pages for truncation or overflow
- [ ] **T08-4 Small screen / Dark Mode**: If available, test 360-wide layout on iPhone SE; toggle Dark Mode and check contrast on paper-colored cards (where applicable)

Result: □ All pass □ Exceptions ｜ Issue ID ______

---

## 9. Core Feature Regression on Device (T09)

> Already covered in simulator walkthroughs; do a quick pass on hardware focusing on real persistence and feel.

- [ ] **T09-1 Quick record**: Floating **＋** → choose type / mood / up to 60-character note / preset + custom tags / linked ticker → **记下来** (Save); appears in the timeline and persists
- [ ] **T09-2 "Did you actually place the order?"**: After an urge note, complete the calm-breathing and follow-up flow; with **跳过冷静呼吸** enabled in Settings, breathing is skipped but the follow-up question still appears
- [ ] **T09-3 Loss-day template**: Pick mood **小跌 / 大跌** ("Small Drop" / "Big Drop") → Q1 shows **今天亏了吗？** ("Did you lose money today?") → select **亏了** ("Yes") → Q2–Q4 switch to "In plan or out of plan / Which rule did you break / Do you still want to do it tomorrow?" → seal → **那天的复盘** ("That Day's Review") detail renders the loss-day template only; no "亏了" marker appears on the card or in statistics
- [ ] **T09-4 Decision log & watchlist**: **我** → **决策日志** → add a decision (asset class + market) → Open → Close → Reopen; add/remove a watchlist entry
- [ ] **T09-5 All Records, six views**: Switch Timeline / Calendar / Mood Wheel / Insights / Weekly & Monthly Report / Card Wall; mood filter and tag manager work
- [ ] **T09-6 Cross-asset insights**: Insights → **换个资产看自己** ("See Yourself Across Assets") shows urge rate / action rate / average mood per asset class; shows guidance empty state when no decisions exist
- [ ] **T09-7 Privacy policy & About**: Settings → **隐私政策** opens and matches the "no collection / no upload / no network requests" claim

Result: □ All pass □ Exceptions ｜ Issue ID ______

---

## 10. English UI & Language Switch (T10)

> Related PRD: §16.23. Me → Settings → **界面语言** ("App Language") offers Follow System / Simplified Chinese / English, default Simplified Chinese; switching takes effect immediately and persists in `app_meta.setting.app_language`.

- [ ] **T10-1 Instant switch**: Settings → App Language → English; the tabs 今日 / 沉淀 / 我 become Today / Archive / Me and the main copy ("Feeling an urge?", "Write it down first, decide later") turns English — no restart, no Chinese residue
- [ ] **T10-2 Switch back & Follow System**: English → Simplified Chinese → Follow System; with the OS set to English, Follow System yields English, and with 简体中文 it yields Chinese (verify via background → foreground or restart)
- [ ] **T10-3 Cold-start persistence**: after choosing English, force-quit and relaunch — still English, and notes / reviews / decision logs are intact
- [ ] **T10-4 English coverage of key screens**: in English, walk All Records (six views), the 5-question review wizard, loss-day template, Decision Log, cross-asset insights, weekly/monthly report export & share, Privacy Policy; no Chinese residue, no overflow (especially long English copy and small screens)
- [ ] **T10-5 System permission dialogs**: with the OS in English, first hold-to-speak / Save to Photos / pick cover shows the English `en.lproj/InfoPlist.strings` message; with the OS in Chinese it shows the Chinese one
- [ ] **T10-6 English notifications & speech**: in English, set Close Reminder to "current time +2 min" — the lock-screen banner should read "Market Close / Take five minutes to close out today."; hold-to-speak must use `en-US` on-device recognition (download the English offline pack first; when missing, show a clear failure message and never fall back to network)
- [ ] **T10-7 Data is language-independent**: log a note with ticker + tags in English, switch back to Chinese — content, filters and cross-asset grouping are identical; export JSON, switch language, import again — data and Chinese canonical keys are unchanged

Result: □ All pass □ Exceptions ｜ Issue ID ______

---

## 11. Release Criteria

All of the following must hold before moving to TestFlight / App Store submission:

1. Every checkbox in T01–T10 is ticked, with **no P0** issues (crash, data loss, stuck permission dialog, broken image export/share);
2. **P1** issues (low recognition accuracy, occasional animation jank, ambiguous copy) are logged and triaged for this release;
3. All four device-only capabilities — T02 on-device speech, T03 Photos write, T04 system share, T05 local notifications — pass on hardware;
4. T07-4 backup export → clear → import round-trip completes with no data loss;
5. T10 bilingual UI switch and English permission / notification / on-device speech copy pass on hardware.

---

## 12. Issue Log

| ID | Case | Device / iOS | Steps to Reproduce | Actual | Expected | Severity | Screenshot |
|---|---|---|---|---|---|---|---|
| P-01 | | | | | | P0/P1/P2 | |
| P-02 | | | | | | P0/P1/P2 | |
| P-03 | | | | | | P0/P1/P2 | |

---

## Appendix A: Native Channels & Permissions

| Capability | Channel / Implementation | Device-only permissions to check |
|---|---|---|
| Hold to speak | `com.shoupan.speech` (`SFSpeechRecognizer`, `requiresOnDeviceRecognition = true`, `language` arg: zh-CN / en-US) | Microphone, Speech Recognition |
| Review prompt | `com.shoupan.review` (`SKStoreReviewController`) | None (throttled by Apple) |
| Local reminders | `com.shoupan.notifications` (`UNUserNotificationCenter`, repeating calendar trigger; `language` arg selects copy) | Notifications |
| Save image / choose cover | `gal` + `image_picker` | Add Photos, read single selected photo |
| System share | `share_plus` | None |
| Privacy manifest | `ios/Runner/PrivacyInfo.xcprivacy` | No tracking, no data collected |
| App language | `lib/l10n/` + `setting.app_language` + `zh-Hans.lproj` / `en.lproj/InfoPlist.strings` | None (OS locale / permission dialog copy) |

## Appendix B: Useful Commands

```bash
cd /Users/Zhuanz/WorkBuddy/2026-12-16-09-53-35/shoupan_card
xcrun devicectl list devices                    # check physical device status
flutter devices                                 # get UDID
flutter run --release                           # install & run on device
flutter build ipa                               # build for TestFlight
flutter analyze --no-pub && flutter test --no-pub --concurrency=2   # regression check
```
