import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../features/review/review_models.dart';
import '../features/today/today_controller.dart';
import '../features/today/today_models.dart';
import '../main.dart';
import '../theme/pattern_assets.dart';

/// 仅用于截图 / 设计走查的入口（不参与正式打包）：
/// flutter run -t lib/preview/phase_preview.dart --dart-define=PHASE=afterClose
/// 追加 --dart-define=SOURCE=wizard 可用复盘向导的示例答案替换演示盘后卡
/// （含第 5 问的打分 / 一段话 / 封面截图）。
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const phaseName = String.fromEnvironment('PHASE', defaultValue: 'intraday');
  const source = String.fromEnvironment('SOURCE', defaultValue: 'demo');
  final phase = TodayPhase.values.firstWhere(
    (p) => p.name == phaseName,
    orElse: () => TodayPhase.intraday,
  );
  final controller = TodayController(
    date: DateTime(2026, 12, 16),
    phase: phase,
  );
  if (source == 'wizard' || source == 'worst') {
    final cover = (await rootBundle.load(
      'assets/previews/demo_cover.png',
    )).buffer.asUint8List();
    // worst：全是上限的极限组合（4 字词 + 24 字一句话 + 80 字一段话 + 10 分 + 封面）
    final worst = source == 'worst';
    final draft = ReviewDraft(
      mood: MoodPattern.restless,
      word: worst ? '麻了麻了' : '麻了',
      didRight: '没割，也没加',
      didWrong: '上午又想追高',
      discipline: Discipline.broken,
      brokenRule: '说好不补仓，又补了',
      tomorrow: worst ? '先等十分钟，再决定要不要动手，不急着这一刻' : '先等十分钟，再决定',
      score: worst ? 10 : 7,
      note: worst
          ? '群里都在喊抄底。${'别在情绪里做决定，先等一等再说。' * 4}'
          : '群里都在喊抄底。我把软件关了，去倒了杯水。',
      coverBytes: cover,
    );
    controller.completeReview(
      draft.toSummary(
        records: controller.notes.length,
        held: controller.heldCount,
        coverPath: 'covers/preview.jpg',
      ),
      coverBytes: cover,
    );
  }
  runApp(ShoupanCardApp(controller: controller));
}
