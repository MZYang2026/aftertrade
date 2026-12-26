import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../features/onboarding/onboarding_page.dart';
import '../features/review/review_models.dart';
import '../features/review/review_wizard_page.dart';
import '../features/settings/privacy_policy_page.dart';
import '../features/today/all_records_page.dart';
import '../features/today/quick_record_sheet.dart';
import '../features/today/today_controller.dart';
import '../features/today/today_models.dart';
import '../features/today/today_page.dart';
import '../l10n/app_locale.dart';
import '../main.dart';
import '../theme/pattern_assets.dart';
import '../theme/tokens.dart';

import 'insights_preview.dart';

/// App Store 截图专用入口（不参与正式打包）。
///
/// PRD §14.3 要 6 张：情绪选色 → 一句话记录 → 复盘四问 → 盘后卡 → 日历 / 年轮 →「免费 · 数据只在本机」。
/// 这里一次把 6 个场景都渲染出来，中英各跑一遍，配合 `scripts/make_appstore_shots.sh` 出图。
///
/// flutter run -t lib/preview/appstore_preview.dart --dart-define=SCREEN=mood   --dart-define=LANG=zh
/// flutter run -t lib/preview/appstore_preview.dart --dart-define=SCREEN=quick  --dart-define=LANG=zh
/// flutter run -t lib/preview/appstore_preview.dart --dart-define=SCREEN=wizard --dart-define=LANG=zh
/// flutter run -t lib/preview/appstore_preview.dart --dart-define=SCREEN=card   --dart-define=LANG=zh
/// flutter run -t lib/preview/appstore_preview.dart --dart-define=SCREEN=wheel  --dart-define=LANG=zh
/// flutter run -t lib/preview/appstore_preview.dart --dart-define=SCREEN=privacy --dart-define=LANG=zh
///
/// LANG=zh（默认）/ LANG=en。所有界面文案走全局 [l10n]，因此只要 [setActiveLocale]
/// 生效，英文界面立刻出来；Material 自带文案再靠 MaterialApp 的 locale 补上。
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const screen = String.fromEnvironment('SCREEN', defaultValue: 'mood');
  const lang = String.fromEnvironment('LANG', defaultValue: 'zh');
  final locale = lang == 'en' ? const Locale('en') : const Locale('zh');
  setActiveLocale(locale);

  final now = DateTime.now();
  final midnight = DateTime(now.year, now.month, now.day);

  final Widget home;
  switch (screen) {
    case 'quick':
      home = const _QuickRecordShot();
    case 'wizard':
      home = const _WizardShot();
    case 'card':
      home = _ReviewedCardShot(lang: lang);
    case 'wheel':
      // 走「沉淀」页里的年轮视图：带上六视图切换条，画面比单看年轮满
      final days = demoDaysForPreview(now);
      home = AllRecordsPage(
        days: days,
        today: midnight,
        decisions: demoDecisionsForPreview(now),
        initialView: RecordsView.wheel,
      );
    case 'privacy':
      home = const PrivacyPolicyPage();
    default:
      home = const OnboardingPage(initialPage: 3);
  }

  runApp(
    MaterialApp(
      title: l10n('盘后'),
      debugShowCheckedModeBanner: false,
      theme: buildPaperTheme(),
      locale: locale,
      supportedLocales: const [Locale('zh'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: home,
    ),
  );
}

/// 场景 2：盘中「记一笔」快速记录弹层（3 秒记一笔）。
class _QuickRecordShot extends StatefulWidget {
  const _QuickRecordShot();

  @override
  State<_QuickRecordShot> createState() => _QuickRecordShotState();
}

class _QuickRecordShotState extends State<_QuickRecordShot> {
  final TodayController _controller = TodayController(
    date: DateTime(2026, 12, 16),
    phase: TodayPhase.intraday,
  );
  var _opened = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Builder(
      builder: (context) {
        if (!_opened) {
          _opened = true;
          WidgetsBinding.instance.addPostFrameCallback((_) async {
            await showQuickRecordSheet(
              context,
              initialKind: NoteKind.urge,
              initialMood: MoodPattern.restless,
              now: DateTime(2026, 12, 16, 14, 37),
            );
          });
        }
        return TodayPage(controller: _controller, onLongPressDate: () {});
      },
    );
  }
}

/// 场景 3：复盘向导第 2 问（今天做对了什么）。
class _WizardShot extends StatelessWidget {
  const _WizardShot();

  @override
  Widget build(BuildContext context) {
    return ReviewWizardPage(
      date: DateTime(2026, 12, 16),
      feel: FeelPattern.crash,
      initialPage: 1,
      initialDraft: const ReviewDraft(
        mood: MoodPattern.restless,
        word: '忍',
        didRight: '没割，也没加',
      ),
    );
  }
}

/// 场景 4：已复盘态的今日页 —— 盘后卡 + 分享。
class _ReviewedCardShot extends StatefulWidget {
  const _ReviewedCardShot({required this.lang});

  final String lang;

  @override
  State<_ReviewedCardShot> createState() => _ReviewedCardShotState();
}

class _ReviewedCardShotState extends State<_ReviewedCardShot> {
  late final TodayController _controller;
  var _ready = false;

  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    final cover = (await rootBundle.load(
      'assets/previews/demo_cover.png',
    )).buffer.asUint8List();
    final controller = TodayController(
      date: DateTime(2026, 12, 16),
      phase: TodayPhase.reviewed,
    );
    // 英文版用英文样例内容：卡面上的大字 / 一句话 / 一段话属于「用户自己写的」，
    // 不跟界面语言走，App Store 英文截图里要读得通。
    final en = widget.lang == 'en';
    final draft = en
        ? const ReviewDraft(
            mood: MoodPattern.restless,
            word: 'Hold',
            didRight: "Didn't cut, didn't add",
            didWrong: 'Almost chased the breakout at open',
            discipline: Discipline.broken,
            brokenRule: 'Said no averaging down, then averaged down',
            tomorrow: 'Wait ten minutes before deciding',
            score: 7,
            note:
                'Everyone in the chat was calling the bottom. '
                'I closed the app and went to pour a glass of water.',
          )
        : const ReviewDraft(
            mood: MoodPattern.restless,
            word: '忍',
            didRight: '没割，也没加',
            didWrong: '上午又想追高',
            discipline: Discipline.broken,
            brokenRule: '说好不补仓，又补了',
            tomorrow: '先等十分钟，再决定',
            score: 7,
            note: '群里都在喊抄底。我把软件关了，去倒了杯水。',
          );
    controller.completeReview(
      draft.toSummary(records: 6, held: 2, coverPath: 'covers/preview.jpg'),
      coverBytes: cover,
    );
    if (!mounted) return;
    setState(() {
      _controller = controller;
      _ready = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return const Scaffold(backgroundColor: Paper.paper);
    }
    return ShoupanCardApp(
      controller: _controller,
      initialLanguage: widget.lang == 'en' ? AppLanguage.en : AppLanguage.zh,
    );
  }
}
