import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:shoupan_card/data/app_database.dart';
import 'package:shoupan_card/data/journal_repository.dart';
import 'package:shoupan_card/features/settings/decision_log_page.dart';
import 'package:shoupan_card/features/settings/decision_models.dart';
import 'package:shoupan_card/features/settings/settings_page.dart';
import 'package:shoupan_card/features/today/today_models.dart';
import 'package:shoupan_card/theme/tokens.dart';

AppDatabase _memDb() => AppDatabase(NativeDatabase.memory());

Future<void> _pump(
  WidgetTester tester, {
  required Widget view,
  Size size = const Size(390, 844),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(theme: buildPaperTheme(), home: view),
  );
  await tester.pumpAndSettle();
}

void main() {
  final date = DateTime(2026, 12, 22);

  group('决策日志 · 仓储 CRUD', () {
    test('新增 / 读回 / 改 / 了结补一句 / 重开 / 删', () async {
      final db = _memDb();
      addTearDown(db.close);
      final repo = JournalRepository(db);

      final id = await repo.addDecision(DecisionEntry(
        code: '600519',
        name: '贵州茅台',
        thesis: '品牌护城河',
        planSell: '跌破 20 日线走',
        assetClass: '股票',
        market: '中国内地',
        openedAt: DateTime(2026, 12, 20),
      ));
      expect(id, greaterThan(0));

      var all = await repo.loadDecisions();
      expect(all, hasLength(1));
      expect(all.first.code, '600519');
      expect(all.first.thesis, '品牌护城河');
      expect(all.first.assetClass, '股票');
      expect(all.first.market, '中国内地');
      expect(all.first.status, DecisionStatus.open);
      expect(all.first.qty, isNull);

      // 改：带数量成本备注
      await repo.updateDecision(all.first.copyWith(qty: 100, cost: 1600));
      all = await repo.loadDecisions();
      expect(all.first.qty, 100);
      expect(all.first.cost, 1600);

      // 了结：补一句 + 状态 + 时间
      await repo.setDecisionStatus(
        id,
        DecisionStatus.closed,
        closedAt: DateTime(2026, 12, 22),
        closeNote: '到目标位了，落袋为安',
      );
      all = await repo.loadDecisions();
      expect(all.first.status, DecisionStatus.closed);
      expect(all.first.closeNote, '到目标位了，落袋为安');
      expect(all.first.closedAt, isNotNull);

      // 重开：清掉了结字段
      await repo.setDecisionStatus(id, DecisionStatus.open);
      all = await repo.loadDecisions();
      expect(all.first.status, DecisionStatus.open);
      expect(all.first.closeNote, isNull);
      expect(all.first.closedAt, isNull);

      await repo.deleteDecision(id);
      expect(await repo.loadDecisions(), isEmpty);
    });

    test('多笔按状态分组排序：持有中在前、组内开仓时间倒序', () async {
      final db = _memDb();
      addTearDown(db.close);
      final repo = JournalRepository(db);
      await repo.addDecision(DecisionEntry(
        code: '000858',
        name: '五粮液',
        openedAt: DateTime(2026, 12, 18),
      ));
      await repo.addDecision(DecisionEntry(
        code: 'AAPL',
        name: '苹果',
        market: '美国',
        openedAt: DateTime(2026, 12, 21),
      ));
      final closedId = await repo.addDecision(DecisionEntry(
        code: 'BTC',
        name: '比特币',
        assetClass: '加密资产',
        openedAt: DateTime(2026, 12, 15),
      ));
      await repo.setDecisionStatus(closedId, DecisionStatus.closed);

      final all = await repo.loadDecisions();
      expect(all.map((e) => e.code), ['AAPL', '000858', 'BTC']);
      expect(all.first.market, '美国');
      expect(all.last.assetClass, '加密资产');

      // 按资产类别过滤：页面用同样的字符串相等规则
      final crypto = all.where((e) => e.assetClass == '加密资产').toList();
      expect(crypto, hasLength(1));
      expect(crypto.first.code, 'BTC');
      final stocks = all.where((e) => e.assetClass == '股票').toList();
      expect(stocks, hasLength(2));
    });

    test('关注池 CRUD', () async {
      final db = _memDb();
      addTearDown(db.close);
      final repo = JournalRepository(db);
      final id = await repo.addWatch(const WatchEntry(
        code: '000858',
        name: '五粮液',
        thesis: '估值便宜',
      ));
      var watches = await repo.loadWatches();
      expect(watches, hasLength(1));
      expect(watches.first.thesis, '估值便宜');
      await repo.updateWatch(watches.first.copyWith(thesis: '等回调'));
      watches = await repo.loadWatches();
      expect(watches.first.thesis, '等回调');
      await repo.deleteWatch(id);
      expect(await repo.loadWatches(), isEmpty);
    });
  });

  group('设置 · app_meta 与备份', () {
    test('设置读写：缺键用默认，改后读回，跳过呼吸持久化', () async {
      final db = _memDb();
      addTearDown(db.close);
      final repo = JournalRepository(db);

      var settings = await repo.loadSettings();
      expect(settings.closeReminder, isTrue);
      expect(settings.closeReminderTime, '15:00');
      expect(settings.redUpGreenDown, isTrue);
      expect(settings.defaultMarket, '中国内地');
      expect(settings.skipBreath, isFalse);

      settings = settings.copyWith(
        closeReminder: false,
        closeReminderTime: '16:30',
        colorScheme: SettingsKeys.colorUs,
        defaultMarket: '美国',
        skipBreath: true,
      );
      await repo.saveSettings(settings);

      final reloaded = await repo.loadSettings();
      expect(reloaded.closeReminder, isFalse);
      expect(reloaded.closeReminderTime, '16:30');
      expect(reloaded.redUpGreenDown, isFalse);
      expect(reloaded.defaultMarket, '美国');
      expect(reloaded.skipBreath, isTrue);
    });

    test('导出 JSON → 清空 → 导入恢复：六张表行数回来', () async {
      final db = _memDb();
      addTearDown(db.close);
      final repo = JournalRepository(db);
      await repo.saveDay(date, phase: TodayPhase.intraday);
      await repo.replaceNotes(date, [
        const TodayNote(time: '09:00', kind: NoteKind.urge, text: '想追'),
      ]);
      await repo.addDecision(DecisionEntry(
        code: '600519',
        name: '茅台',
        openedAt: date,
      ));
      await repo.addWatch(const WatchEntry(code: '000858', name: '五粮液'));
      await repo.saveSettings(
        const AppSettings(skipBreath: true, defaultMarket: '美国'),
      );

      final json = await repo.exportJson();
      expect(json, contains('shoupan_card_backup'));
      expect(json, contains('600519'));

      await repo.clearAll();
      expect(await repo.loadDecisions(), isEmpty);
      expect(await repo.loadWatches(), isEmpty);
      expect(await repo.loadNotes(date), isEmpty);

      final count = await repo.importJson(json);
      expect(count, greaterThan(0));
      expect(await repo.loadDecisions(), hasLength(1));
      expect(await repo.loadWatches(), hasLength(1));
      expect(await repo.loadNotes(date), hasLength(1));
      final restored = await repo.loadSettings();
      expect(restored.skipBreath, isTrue);
      expect(restored.defaultMarket, '美国');
    });

    test('导入坏 JSON 抛 FormatException', () async {
      final db = _memDb();
      addTearDown(db.close);
      final repo = JournalRepository(db);
      expect(() => repo.importJson('not json'), throwsA(isA<FormatException>()));
    });
  });

  group('迁移 v2 → v3', () {
    test('老库 position 表自动补 asset_class / market 列，默认股票/中国内地', () async {
      final raw = NativeDatabase.memory(setup: (db) {
        db.execute('''
CREATE TABLE position (
  id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
  code TEXT NOT NULL,
  name TEXT NOT NULL,
  thesis TEXT NOT NULL DEFAULT '',
  plan_sell TEXT NOT NULL DEFAULT '',
  status TEXT NOT NULL DEFAULT 'open',
  qty REAL NULL,
  cost REAL NULL,
  opened_at INTEGER NOT NULL,
  closed_at INTEGER NULL,
  close_note TEXT NULL
)''');
        db.execute(
          "INSERT INTO position (code, name, opened_at) VALUES ('600519', '茅台', 0)",
        );
        // 其余表也建一下，避免仓储读到不存在的表
        db.execute(
          "CREATE TABLE day_log (id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, date TEXT NOT NULL UNIQUE, phase INTEGER NOT NULL DEFAULT 0, feel INTEGER NULL, mood INTEGER NULL, word TEXT NOT NULL DEFAULT '', did_right TEXT NOT NULL DEFAULT '', did_wrong TEXT NOT NULL DEFAULT '', discipline INTEGER NULL, broken_rule TEXT NOT NULL DEFAULT '', tomorrow TEXT NOT NULL DEFAULT '', extra_text TEXT NOT NULL DEFAULT '', score INTEGER NULL, cover_photo TEXT NULL, cover_zoom REAL NOT NULL DEFAULT 1, cover_cx REAL NOT NULL DEFAULT 0.5, cover_cy REAL NOT NULL DEFAULT 0.5, is_full INTEGER NOT NULL DEFAULT 0, created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL)",
        );
        db.execute(
          "CREATE TABLE note (id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, date TEXT NOT NULL, time TEXT NOT NULL, kind TEXT NOT NULL, acted INTEGER NULL, mood INTEGER NULL, text TEXT NOT NULL, audio_path TEXT NULL, tag_ids TEXT NOT NULL DEFAULT '[]', ticker TEXT NULL, created_at INTEGER NOT NULL)",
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
        db.execute('PRAGMA user_version = 2');
      });
      final db = AppDatabase(raw);
      addTearDown(db.close);
      final repo = JournalRepository(db);

      final all = await repo.loadDecisions();
      expect(all, hasLength(1));
      expect(all.first.assetClass, '股票');
      expect(all.first.market, '中国内地');
      // 新列可写可读
      await repo.addDecision(DecisionEntry(
        code: 'BTC',
        name: '比特币',
        assetClass: '加密资产',
        market: '全球',
        openedAt: DateTime(2026, 12, 22),
      ));
      final after = await repo.loadDecisions();
      expect(
        after.any((e) => e.assetClass == '加密资产' && e.market == '全球'),
        isTrue,
      );
    });
  });

  group('决策日志页 widget', () {
    testWidgets('两视图切换 + 资产筛选 + 分组标题齐全', (tester) async {
      final db = _memDb();
      addTearDown(db.close);
      final repo = JournalRepository(db);
      await repo.addDecision(DecisionEntry(
        code: '600519',
        name: '茅台',
        thesis: '品牌',
        openedAt: DateTime(2026, 12, 20),
      ));
      await repo.addDecision(DecisionEntry(
        code: 'BTC',
        name: '比特币',
        assetClass: '加密资产',
        openedAt: DateTime(2026, 12, 21),
      ));

      await _pump(
        tester,
        view: DecisionLogPage(repository: repo),
      );
      expect(find.byKey(const ValueKey('decision-log-page')), findsOneWidget);
      expect(find.byKey(const ValueKey('decision-asset-chips')), findsOneWidget);
      expect(find.textContaining('比特币'), findsOneWidget);
      expect(find.textContaining('茅台'), findsOneWidget);
      expect(find.byKey(const ValueKey('decision-view-watch')), findsOneWidget);
      // 分组标题（持有中 / 已了结）都在
      expect(find.text('持有中'), findsWidgets);
      expect(find.text('已了结'), findsOneWidget);

      // 资产筛选 chips 行可见（「全部」在首屏）
      expect(find.byKey(const ValueKey('decision-asset-0')), findsOneWidget);

      // 切关注池视图
      await tester.tap(find.byKey(const ValueKey('decision-view-watch')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('decision-watch-list')), findsOneWidget);
    });

    testWidgets('决策日志小屏 360×780 不溢出', (tester) async {
      final db = _memDb();
      addTearDown(db.close);
      final repo = JournalRepository(db);
      await _pump(
        tester,
        view: DecisionLogPage(repository: repo),
        size: const Size(360, 780),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('设置页 widget', () {
    testWidgets('统计概览 + 入口 + 各设置开关齐全', (tester) async {
      final db = _memDb();
      addTearDown(db.close);
      final repo = JournalRepository(db);
      await repo.saveDay(date, phase: TodayPhase.intraday);
      await repo.replaceNotes(date, [
        const TodayNote(time: '09:00', kind: NoteKind.urge, text: '想追'),
      ]);

      await _pump(
        tester,
        view: SettingsPage(
          repository: repo,
          days: [
            DayNotes(date: date, notes: [
              const TodayNote(time: '09:00', kind: NoteKind.urge, text: '想追'),
            ]),
          ],
          today: date,
          initialSettings: const AppSettings(),
        ),
      );
      expect(find.byKey(const ValueKey('settings-page')), findsOneWidget);
      expect(find.byKey(const ValueKey('settings-overview')), findsOneWidget);
      for (final key in [
        'settings-entry-decisions',
        'settings-entry-tags',
        'settings-entry-records',
        'settings-close-reminder',
        'settings-night-reminder',
        'settings-skip-breath',
        'settings-color-scheme',
        'settings-export',
        'settings-import',
        'settings-clear',
      ]) {
        // 列表项懒加载：逐个滚到可见再断言
        await tester.ensureVisible(find.byKey(ValueKey(key)));
        await tester.pumpAndSettle();
        expect(find.byKey(ValueKey(key)), findsOneWidget, reason: key);
      }

      // 点「跳过冷静呼吸」开关 → 立即落库
      await tester.ensureVisible(find.byKey(const ValueKey('settings-skip-breath')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('settings-skip-breath')));
      await tester.pumpAndSettle();
      final reloaded = await repo.loadSettings();
      expect(reloaded.skipBreath, isTrue);
    });

    testWidgets('默认市场弹窗可选，选后落库', (tester) async {
      final db = _memDb();
      addTearDown(db.close);
      final repo = JournalRepository(db);
      await _pump(
        tester,
        view: SettingsPage(
          repository: repo,
          days: const [],
          today: date,
          initialSettings: const AppSettings(),
        ),
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('settings-default-market')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('settings-default-market')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('settings-market-dialog')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('settings-market-美国')));
      await tester.pumpAndSettle();
      expect((await repo.loadSettings()).defaultMarket, '美国');
    });

    testWidgets('设置页小屏 360×780 不溢出', (tester) async {
      final db = _memDb();
      addTearDown(db.close);
      final repo = JournalRepository(db);
      await _pump(
        tester,
        view: SettingsPage(
          repository: repo,
          days: const [],
          today: date,
          initialSettings: const AppSettings(),
        ),
        size: const Size(360, 780),
      );
      expect(tester.takeException(), isNull);
    });
  });
}
