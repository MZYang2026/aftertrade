import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../features/review/review_models.dart';
import '../features/review/review_widgets.dart';
import '../features/review/review_wizard_page.dart';
import '../features/today/today_models.dart';
import '../theme/pattern_assets.dart';
import '../theme/tokens.dart';

/// 仅用于截图 / 设计走查的入口（不参与正式打包）：
/// flutter run -t lib/preview/wizard_preview.dart --dart-define=STEP=0
/// flutter run -t lib/preview/wizard_preview.dart --dart-define=STEP=1 --dart-define=LOSS=1
///
/// STEP = 0 / 1 / 2 / 3 / 4 分别落在复盘向导五问；STEP = stamp 单独看封存印章。
/// LOSS=1 走「今天亏了吗 → 亏了」的亏钱日 3 问模板；FEEL=flat 可看体感不跌时不问开关。
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const step = String.fromEnvironment('STEP', defaultValue: '0');
  const empty = bool.fromEnvironment('EMPTY');
  const loss =
      bool.fromEnvironment('LOSS') || String.fromEnvironment('LOSS') == '1';
  const feelName = String.fromEnvironment('FEEL', defaultValue: 'crash');
  final date = DateTime(2026, 12, 16);
  final feel = FeelPattern.values.firstWhere(
    (e) => e.name == feelName,
    orElse: () => FeelPattern.crash,
  );

  if (step == 'stamp') {
    runApp(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildPaperTheme(),
        home: Scaffold(
          backgroundColor: Paper.paper,
          body: Center(
            child: StampSeal(date: date, mood: MoodPattern.restless),
          ),
        ),
      ),
    );
    return;
  }

  final page = int.tryParse(step) ?? 0;
  final cover = page == 4 && !empty
      ? (await rootBundle.load(
          'assets/previews/demo_cover.png',
        )).buffer.asUint8List()
      : null;
  final drafts = <int, ReviewDraft>{
    if (loss) ...{
      0: const ReviewDraft(
        mood: MoodPattern.restless,
        word: '忍',
        lostToday: true,
      ),
      1: const ReviewDraft(
        mood: MoodPattern.restless,
        word: '忍',
        lostToday: true,
        lossInPlan: false,
      ),
      2: const ReviewDraft(
        mood: MoodPattern.restless,
        word: '忍',
        lostToday: true,
        lossInPlan: false,
        lossRule: '说好不补仓，又补了',
      ),
      3: const ReviewDraft(
        mood: MoodPattern.restless,
        word: '忍',
        lostToday: true,
        lossInPlan: false,
        lossRule: '说好不补仓，又补了',
        lossTomorrow: '不做了，先停一天',
      ),
      4: ReviewDraft(
        mood: MoodPattern.restless,
        word: '忍',
        lostToday: true,
        lossInPlan: false,
        lossRule: '说好不补仓，又补了',
        lossTomorrow: '不做了，先停一天',
        score: 6,
        note: '群里都在喊抄底。我把软件关了，去倒了杯水。',
        coverBytes: page == 4 && !empty ? cover : null,
      ),
    } else ...{
      0: const ReviewDraft(mood: MoodPattern.restless, word: '忍'),
      1: const ReviewDraft(
        mood: MoodPattern.restless,
        word: '忍',
        didRight: '没割，也没加',
      ),
      2: const ReviewDraft(
        mood: MoodPattern.restless,
        word: '忍',
        discipline: Discipline.broken,
        brokenRule: '说好不补仓，又补了',
      ),
      3: const ReviewDraft(
        mood: MoodPattern.restless,
        word: '忍',
        discipline: Discipline.kept,
        tomorrow: '先等十分钟，再决定',
      ),
      4: empty
          ? const ReviewDraft(
              mood: MoodPattern.restless,
              word: '忍',
              discipline: Discipline.kept,
              tomorrow: '先等十分钟，再决定',
            )
          : ReviewDraft(
              mood: MoodPattern.restless,
              word: '忍',
              discipline: Discipline.kept,
              tomorrow: '先等十分钟，再决定',
              score: 7,
              note: '群里都在喊抄底。我把软件关了，去倒了杯水。',
              coverBytes: cover,
            ),
    },
  };

  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildPaperTheme(),
      home: ReviewWizardPage(
        date: date,
        feel: feel,
        initialPage: page,
        initialDraft: drafts[page],
      ),
    ),
  );
}
