import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:shoupan_card/data/app_database.dart';
import 'package:shoupan_card/data/journal_repository.dart';
import 'package:shoupan_card/features/review/review_models.dart';
import 'package:shoupan_card/features/review/review_wizard_page.dart';
import 'package:shoupan_card/features/today/review_detail_sheet.dart';
import 'package:shoupan_card/features/today/today_models.dart';
import 'package:shoupan_card/theme/pattern_assets.dart';
import 'package:shoupan_card/theme/tokens.dart';

AppDatabase _memDb() => AppDatabase(NativeDatabase.memory());

/// 经 showReviewWizard 打开真实弹层，返回「封存后草稿」读取器
Future<ReviewDraft? Function()> _openWizard(
  WidgetTester tester, {
  FeelPattern? feel,
  ReviewDraft? initialDraft,
  int initialPage = 0,
  Size size = const Size(390, 844),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  ReviewDraft? result;
  await tester.pumpWidget(
    MaterialApp(
      theme: buildPaperTheme(),
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () async {
                result = await showReviewWizard(
                  context,
                  date: DateTime(2026, 12, 16),
                  feel: feel,
                  initialDraft: initialDraft,
                  initialPage: initialPage,
                );
              },
              child: const Text('打开向导'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('打开向导'));
  await tester.pumpAndSettle();
  return () => result;
}

Future<void> _next(WidgetTester tester) async {
  await tester.tap(find.text('下一步'));
  await tester.pumpAndSettle();
}

void main() {
  final date = DateTime(2026, 12, 16);
  const lossSummary = ReviewSummary(
    mood: MoodPattern.restless,
    word: '忍',
    quote: '不做了，先停一天。',
    records: 3,
    held: 2,
    discipline: '—',
    isFull: true,
    lostToday: true,
    lossInPlan: false,
    lossRule: '说好不补仓，又补了',
    lossTomorrow: '不做了，先停一天',
    note: '只记事实。',
  );

  group('「今天亏了吗」触发条件', () {
    testWidgets('体感为小跌 / 大跌才问，大涨 / 横盘 / 没选体感都不问',
        (tester) async {
      for (final feel in FeelPattern.values) {
        final read = await _openWizard(tester, feel: feel);
        final shouldAsk =
            feel == FeelPattern.dip || feel == FeelPattern.crash;
        expect(
          find.byKey(const ValueKey('review-loss-question')),
          shouldAsk ? findsOneWidget : findsNothing,
          reason: '体感 ${feel.label}',
        );
        // 退出当前向导，下一轮重新打开
        await tester.tap(find.byKey(const ValueKey('review-close')));
        await tester.pumpAndSettle();
        expect(read(), isNull);
      }
      // 没选体感也不问
      final read = await _openWizard(tester);
      expect(find.byKey(const ValueKey('review-loss-question')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('review-close')));
      await tester.pumpAndSettle();
      expect(read(), isNull);
    });

    testWidgets('开关可取消：点已选项回到未答，常规问法不受影响', (tester) async {
      final read = await _openWizard(tester, feel: FeelPattern.dip);
      await tester.tap(find.byKey(const ValueKey('review-loss-yes')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('review-loss-mode-tag')), findsOneWidget);
      // 点「没亏」→ 走常规
      await tester.tap(find.byKey(const ValueKey('review-loss-no')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('review-loss-mode-tag')), findsNothing);
      // 再点一次「没亏」→ 取消选择
      await tester.tap(find.byKey(const ValueKey('review-loss-no')));
      await tester.pumpAndSettle();
      expect(find.text('只决定复盘问什么 · 不记金额，也不算盈亏'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('review-close')));
      await tester.pumpAndSettle();
      expect(read(), isNull);
    });
  });

  group('亏钱日 3 问', () {
    testWidgets('选「亏了」→ 第 2–4 问切换 3 问，答案完整封存且不灌鸡汤',
        (tester) async {
      final read = await _openWizard(tester, feel: FeelPattern.crash);
      await tester.tap(find.text('躁动'));
      await tester.pump(const Duration(milliseconds: 220));
      await tester.tap(find.byKey(const ValueKey('review-loss-yes')));
      await tester.pumpAndSettle();
      expect(find.text('亏钱日 · 只收事实，不灌鸡汤'), findsOneWidget);
      expect(find.text('只决定复盘问什么 · 不记金额，也不算盈亏'), findsOneWidget);
      await _next(tester);

      // ① 计划内 / 计划外
      expect(find.text('复盘 · 第 2 问 / 共 5 问'), findsOneWidget);
      expect(find.text('这笔亏，\n在计划内\n还是计划外？'), findsOneWidget);
      expect(find.text('做对了什么？\n做错了什么？'), findsNothing);
      await tester.tap(find.byKey(const ValueKey('review-loss-plan-no')));
      await tester.pumpAndSettle();
      await _next(tester);

      // ② 违背了哪一条
      expect(find.text('复盘 · 第 3 问 / 共 5 问'), findsOneWidget);
      expect(find.text('我违背了\n哪一条？'), findsOneWidget);
      expect(find.text('按计划\n走了吗？'), findsNothing);
      await tester.enterText(
        find.byKey(const ValueKey('review-loss-rule')),
        '说好不补仓，又补了',
      );
      await tester.pump();
      await _next(tester);

      // ③ 明天还要做吗
      expect(find.text('复盘 · 第 4 问 / 共 5 问'), findsOneWidget);
      expect(find.text('明天\n还要做吗？'), findsOneWidget);
      expect(find.text('明天如果\n再来一次，\n我会……'), findsNothing);
      expect(find.text('今天：躁动 · 计划外'), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey('review-loss-tomorrow')),
        '不做了，先停一天',
      );
      await tester.pump();
      await _next(tester);

      // 第 5 问不变
      expect(find.text('复盘 · 第 5 问 / 共 5 问'), findsOneWidget);
      expect(find.text('最后，\n再留点什么？'), findsOneWidget);
      await tester.tap(find.text('封存今天'));
      await tester.pumpAndSettle();

      final draft = read();
      expect(draft, isNotNull);
      expect(draft!.isLossDay, isTrue);
      expect(draft.lostToday, isTrue);
      expect(draft.lossInPlan, isFalse);
      expect(draft.lossRule, '说好不补仓，又补了');
      expect(draft.lossTomorrow, '不做了，先停一天');
      expect(draft.isFull, isTrue);
      // 盘后卡一句话取「明天还要做吗」的事实，不写励志话
      expect(draft.resolvedQuote, '不做了，先停一天。');
      final summary = draft.toSummary(records: 3, held: 2);
      expect(summary.isLossDay, isTrue);
      expect(summary.lossInPlan, isFalse);
      expect(summary.lossRule, '说好不补仓，又补了');
      expect(summary.lossTomorrow, '不做了，先停一天');
    });

    testWidgets('选「没亏」→ 仍是常规 4 问，问句与开关状态一致', (tester) async {
      final read = await _openWizard(tester, feel: FeelPattern.dip);
      await tester.tap(find.text('躁动'));
      await tester.pump(const Duration(milliseconds: 220));
      await tester.tap(find.byKey(const ValueKey('review-loss-no')));
      await tester.pumpAndSettle();
      await _next(tester);
      expect(find.text('做对了什么？\n做错了什么？'), findsOneWidget);
      expect(find.text('这笔亏，\n在计划内\n还是计划外？'), findsNothing);
      await tester.tap(find.byKey(const ValueKey('review-close')));
      await tester.pumpAndSettle();
      expect(read(), isNull);
    });

    testWidgets('「修改」回填亏钱日答案，可改回「没亏」切回常规问法',
        (tester) async {
      final read = await _openWizard(
        tester,
        feel: FeelPattern.crash,
        initialDraft: lossSummary.toDraft(),
        initialPage: 3,
      );
      expect(find.text('复盘 · 第 4 问 / 共 5 问'), findsOneWidget);
      expect(find.text('明天\n还要做吗？'), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byKey(const ValueKey('review-loss-tomorrow')))
            .controller!
            .text,
        '不做了，先停一天',
      );
      await tester.tap(find.byKey(const ValueKey('review-close')));
      await tester.pumpAndSettle();
      expect(read(), isNull);

      // 改回「没亏」：第 2 问回到常规
      final read2 = await _openWizard(
        tester,
        feel: FeelPattern.crash,
        initialDraft: lossSummary.toDraft(),
      );
      await tester.tap(find.byKey(const ValueKey('review-loss-no')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('review-loss-mode-tag')), findsNothing);
      await _next(tester);
      expect(find.text('做对了什么？\n做错了什么？'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('review-close')));
      await tester.pumpAndSettle();
      expect(read2(), isNull);
    });

    testWidgets('小屏 360×780：亏钱日五问与开关都不溢出', (tester) async {
      final read = await _openWizard(
        tester,
        feel: FeelPattern.crash,
        initialDraft: lossSummary.toDraft(),
        size: const Size(360, 780),
      );
      for (var page = 0; page < ReviewWizardPage.questionCount - 1; page++) {
        await _next(tester);
      }
      expect(find.text('复盘 · 第 5 问 / 共 5 问'), findsOneWidget);
      expect(tester.takeException(), isNull, reason: '小屏溢出');
      await tester.tap(find.byKey(const ValueKey('review-close')));
      await tester.pumpAndSettle();
      expect(read(), isNull);
    });
  });

  group('详情 / 落库 / 迁移', () {
    testWidgets('复盘详情：亏钱日只显示 3 问答案，不混常规 2–4 问', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: buildPaperTheme(),
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () => showReviewDetailSheet(
                    context,
                    date: date,
                    review: lossSummary,
                  ),
                  child: const Text('打开详情'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('打开详情'));
      await tester.pumpAndSettle();

      final sheet = find.byKey(const ValueKey('review-detail-sheet'));
      expect(sheet, findsOneWidget);
      expect(
        find.descendant(of: sheet, matching: find.text('12 月 16 日 · 周三 · 亏钱日')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: sheet, matching: find.text('这笔亏在计划内还是计划外')),
        findsOneWidget,
      );
      expect(find.descendant(of: sheet, matching: find.text('在计划外')), findsOneWidget);
      expect(find.descendant(of: sheet, matching: find.text('我违背了哪一条')), findsOneWidget);
      expect(find.descendant(of: sheet, matching: find.text('说好不补仓，又补了')), findsOneWidget);
      expect(find.descendant(of: sheet, matching: find.text('明天还要做吗')), findsOneWidget);
      expect(find.descendant(of: sheet, matching: find.text('不做了，先停一天')), findsOneWidget);
      expect(find.descendant(of: sheet, matching: find.text('做对了什么')), findsNothing);
      expect(find.descendant(of: sheet, matching: find.text('今天按计划走了吗')), findsNothing);
    });

    test('仓储：亏钱日答案落库、读回、备份往返，且可改回「没亏」', () async {
      final db = _memDb();
      addTearDown(db.close);
      final repo = JournalRepository(db);

      await repo.saveDay(date, phase: TodayPhase.reviewed, review: lossSummary);
      final loaded = await repo.loadDay(date);
      expect(loaded, isNotNull);
      expect(loaded!.review, isNotNull);
      expect(loaded.review!.isLossDay, isTrue);
      expect(loaded.review!.lostToday, isTrue);
      expect(loaded.review!.lossInPlan, isFalse);
      expect(loaded.review!.lossRule, '说好不补仓，又补了');
      expect(loaded.review!.lossTomorrow, '不做了，先停一天');
      expect(loaded.review!.quote, '不做了，先停一天。');
      expect(loaded.review!.toDraft().lossInPlan, isFalse);

      final all = await repo.loadAllNotes();
      expect(all, hasLength(1));
      expect(all.single.review!.isLossDay, isTrue);

      // 备份包含 4 个新列，导入后读回一致
      final backup = await repo.exportJson();
      expect(backup, contains('lost_today'));
      expect(backup, contains('loss_in_plan'));
      expect(backup, contains('loss_rule'));
      expect(backup, contains('loss_tomorrow'));
      await repo.clearAll();
      expect(await repo.loadDay(date), isNull);
      await repo.importJson(backup);
      final restored = await repo.loadDay(date);
      expect(restored!.review!.lossRule, '说好不补仓，又补了');
      expect(restored.review!.lossInPlan, isFalse);

      // 修改：改回「没亏」，四列清空，常规答案写入
      await repo.saveDay(
        date,
        phase: TodayPhase.reviewed,
        review: const ReviewSummary(
          mood: MoodPattern.calm,
          word: '静',
          quote: '按计划走了。',
          records: 0,
          held: 0,
          discipline: '守',
          lostToday: false,
        ),
      );
      final changed = await repo.loadDay(date);
      expect(changed!.review!.isLossDay, isFalse);
      expect(changed.review!.lostToday, isFalse);
      expect(changed.review!.lossInPlan, isNull);
      expect(changed.review!.lossRule, isEmpty);
      expect(changed.review!.lossTomorrow, isEmpty);
    });

    test('迁移 v3 → v4：老库 day_log 自动补齐 4 列，旧复盘数据保留', () async {
      final raw = NativeDatabase.memory(setup: (db) {
        db.execute(
          "CREATE TABLE day_log (id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, date TEXT NOT NULL UNIQUE, phase INTEGER NOT NULL DEFAULT 0, feel INTEGER NULL, mood INTEGER NULL, word TEXT NOT NULL DEFAULT '', did_right TEXT NOT NULL DEFAULT '', did_wrong TEXT NOT NULL DEFAULT '', discipline INTEGER NULL, broken_rule TEXT NOT NULL DEFAULT '', tomorrow TEXT NOT NULL DEFAULT '', extra_text TEXT NOT NULL DEFAULT '', score INTEGER NULL, cover_photo TEXT NULL, cover_zoom REAL NOT NULL DEFAULT 1, cover_cx REAL NOT NULL DEFAULT 0.5, cover_cy REAL NOT NULL DEFAULT 0.5, is_full INTEGER NOT NULL DEFAULT 0, created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL)",
        );
        db.execute(
          "INSERT INTO day_log (date, phase, feel, mood, word, did_right, is_full, created_at, updated_at) VALUES ('2026-12-16', 2, 0, 3, '忍', '没割', 1, 0, 0)",
        );
        db.execute(
          "CREATE TABLE note (id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, date TEXT NOT NULL, time TEXT NOT NULL, kind TEXT NOT NULL, acted INTEGER NULL, mood INTEGER NULL, text TEXT NOT NULL, audio_path TEXT NULL, tag_ids TEXT NOT NULL DEFAULT '[]', ticker TEXT NULL, created_at INTEGER NOT NULL)",
        );
        db.execute(
          "CREATE TABLE position (id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, code TEXT NOT NULL, name TEXT NOT NULL, thesis TEXT NOT NULL DEFAULT '', plan_sell TEXT NOT NULL DEFAULT '', asset_class TEXT NOT NULL DEFAULT '股票', market TEXT NOT NULL DEFAULT '中国内地', status TEXT NOT NULL DEFAULT 'open', qty REAL NULL, cost REAL NULL, opened_at INTEGER NOT NULL, closed_at INTEGER NULL, close_note TEXT NULL)",
        );
        db.execute(
          "CREATE TABLE watch (id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, code TEXT NOT NULL, name TEXT NOT NULL, thesis TEXT NOT NULL DEFAULT '')",
        );
        db.execute(
          "CREATE TABLE tag (id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL, cat TEXT NOT NULL DEFAULT 'custom', color TEXT NULL, builtin INTEGER NOT NULL DEFAULT 0)",
        );
        db.execute(
          "CREATE TABLE app_meta (key TEXT NOT NULL PRIMARY KEY, value TEXT NOT NULL)",
        );
        db.execute('PRAGMA user_version = 3');
      });
      final db = AppDatabase(raw);
      addTearDown(db.close);
      final repo = JournalRepository(db);

      final loaded = await repo.loadDay(date);
      expect(loaded, isNotNull);
      expect(loaded!.review!.didRight, '没割');
      expect(loaded.review!.lostToday, isNull);
      expect(loaded.review!.isLossDay, isFalse);

      // 新列可写可读
      await repo.saveDay(date, phase: TodayPhase.reviewed, review: lossSummary);
      final after = await repo.loadDay(date);
      expect(after!.review!.isLossDay, isTrue);
      expect(after.review!.lossRule, '说好不补仓，又补了');
    });
  });
}
