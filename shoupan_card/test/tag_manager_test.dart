import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:shoupan_card/data/app_database.dart';
import 'package:shoupan_card/data/journal_repository.dart';
import 'package:shoupan_card/features/today/all_records_page.dart';
import 'package:shoupan_card/features/today/tag_manager_page.dart';
import 'package:shoupan_card/features/today/today_models.dart';
import 'package:shoupan_card/theme/pattern_assets.dart';
import 'package:shoupan_card/theme/tokens.dart';

AppDatabase _memDb() => AppDatabase(NativeDatabase.memory());

Future<void> _pump(
  WidgetTester tester, {
  required Widget view,
  Size size = const Size(390, 900),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(theme: buildPaperTheme(), home: Scaffold(body: view)),
  );
  await tester.pumpAndSettle();
}

void main() {
  final date = DateTime(2026, 12, 22);

  group('标签目录 · 仓储 CRUD', () {
    test('内置预设一定在且不可删；记录里用过的标签统计用量', () async {
      final db = _memDb();
      addTearDown(db.close);
      final repo = JournalRepository(db);
      await repo.replaceNotes(date, [
        const TodayNote(
          time: '09:00',
          kind: NoteKind.urge,
          text: '追',
          tags: ['追高', '手快'],
        ),
        const TodayNote(
          time: '10:00',
          kind: NoteKind.hold,
          text: '忍',
          tags: ['手快'],
        ),
      ]);

      final catalog = await repo.loadTagCatalog();
      final byName = {for (final t in catalog) t.name: t};

      // 5 个内置预设都在
      for (final preset in ['追高', 'FOMO', '抄底', '割肉', '按计划']) {
        expect(byName.containsKey(preset), isTrue, reason: preset);
        expect(byName[preset]!.builtin, isTrue);
      }
      // 用量：追高 1 条、手快 2 条（手快是记录里冒出来的自定义标签）
      expect(byName['追高']!.usage, 1);
      expect(byName['手快']!.usage, 2);
      expect(byName['手快']!.builtin, isFalse);
      // 内置排前、自定义排后
      expect(catalog.first.builtin, isTrue);

      // 内置预设删不掉
      expect(await repo.deleteTag('追高'), 0);
      expect(
        (await repo.loadTagCatalog()).firstWhere((t) => t.name == '追高').usage,
        1,
      );
    });

    test('新增自定义标签：幂等、大小写不敏感，内置名不加', () async {
      final db = _memDb();
      addTearDown(db.close);
      final repo = JournalRepository(db);

      expect(await repo.addTag('打板'), isTrue);
      expect(await repo.addTag('打板'), isFalse); // 同名再来一次
      expect(await repo.addTag('打板'), isFalse);
      expect(await repo.addTag('  追高  '), isFalse); // 内置不加
      expect(await repo.addTag('   '), isFalse); // 空不加

      final catalog = await repo.loadTagCatalog();
      expect(catalog.where((t) => t.name == '打板'), hasLength(1));
    });

    test('改名：同步替换所有记录上的标签；删标签：从记录摘掉但不删记录', () async {
      final db = _memDb();
      addTearDown(db.close);
      final repo = JournalRepository(db);
      await repo.replaceNotes(date, [
        const TodayNote(
          time: '09:00',
          kind: NoteKind.urge,
          text: 'A',
          tags: ['手快', '追高'],
        ),
        const TodayNote(
          time: '10:00',
          kind: NoteKind.hold,
          text: 'B',
          tags: ['手快'],
        ),
      ]);
      await repo.addTag('手快');

      // 改名 手快 → 手滑：两条记录都同步；追高（内置）没动
      final renamed = await repo.renameTag('手快', '手滑');
      expect(renamed, 2);
      var notes = await repo.loadNotes(date);
      expect(notes[0].tags, ['手滑', '追高']);
      expect(notes[1].tags, ['手滑']);
      var catalog = await repo.loadTagCatalog();
      expect(catalog.any((t) => t.name == '手快'), isFalse);
      expect(catalog.firstWhere((t) => t.name == '手滑').usage, 2);

      // 内置改不了名
      expect(await repo.renameTag('追高', '追涨'), 0);

      // 删「手滑」：两条记录各摘掉它，但 A 上还有「追高」、文字都在
      final touched = await repo.deleteTag('手滑');
      expect(touched, 2);
      notes = await repo.loadNotes(date);
      expect(notes, hasLength(2));
      expect(notes[0].tags, ['追高']);
      expect(notes[1].tags, isEmpty);
      expect(notes[0].text, 'A');
      catalog = await repo.loadTagCatalog();
      expect(catalog.any((t) => t.name == '手滑'), isFalse);
    });
  });

  group('标签管理页', () {
    testWidgets('内置 / 自定义分组 + 用量，新增走弹窗并回传 changed', (tester) async {
      final db = _memDb();
      addTearDown(db.close);
      final repo = JournalRepository(db);
      await repo.replaceNotes(date, [
        const TodayNote(
          time: '09:00',
          kind: NoteKind.urge,
          text: '追',
          tags: ['追高', '手快'],
        ),
      ]);

      bool? changed;
      await _pump(
        tester,
        view: MaterialApp(
          theme: buildPaperTheme(),
          home: Scaffold(
            body: _ResultHost(
              child: TagManagerPage(repository: repo),
              onResult: (v) => changed = v,
            ),
          ),
        ),
      );

      expect(find.byKey(const ValueKey('tag-manager-page')), findsOneWidget);
      expect(find.byKey(const ValueKey('tagmgr-intro')), findsOneWidget);
      expect(find.text('内置标签'), findsOneWidget);
      expect(find.text('我的标签'), findsOneWidget);
      expect(find.byKey(const ValueKey('tagmgr-row-手快')), findsOneWidget);
      expect(find.text('1 条记录用过'), findsWidgets);
      // 内置行没有编辑 / 删除按钮
      expect(find.byKey(const ValueKey('tagmgr-delete-追高')), findsNothing);

      // 新增一个标签
      await tester.tap(find.byKey(const ValueKey('tagmgr-add')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('tagmgr-tag-input')),
        '打板',
      );
      await tester.tap(find.byKey(const ValueKey('tagmgr-tag-confirm')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('tagmgr-row-打板')), findsOneWidget);

      // 返回回传 changed = true
      await tester.tap(find.byKey(const ValueKey('tagmgr-back')));
      await tester.pumpAndSettle();
      expect(changed, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('删除确认：取消不删，确认后摘掉记录上的标签', (tester) async {
      final db = _memDb();
      addTearDown(db.close);
      final repo = JournalRepository(db);
      await repo.replaceNotes(date, [
        const TodayNote(
          time: '09:00',
          kind: NoteKind.urge,
          text: '追',
          tags: ['手快'],
        ),
      ]);

      await _pump(tester, view: TagManagerPage(repository: repo));
      await tester.tap(find.byKey(const ValueKey('tagmgr-delete-手快')));
      await tester.pumpAndSettle();
      expect(find.textContaining('会从 1 条记录上摘掉'), findsOneWidget);
      // 取消
      await tester.tap(find.byKey(const ValueKey('tagmgr-delete-cancel')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('tagmgr-row-手快')), findsOneWidget);
      expect((await repo.loadNotes(date)).single.tags, ['手快']);

      // 确认删除
      await tester.tap(find.byKey(const ValueKey('tagmgr-delete-手快')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('tagmgr-delete-confirm')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('tagmgr-row-手快')), findsNothing);
      expect((await repo.loadNotes(date)).single.tags, isEmpty);
      expect(tester.takeException(), isNull);
    });

    testWidgets('小屏 360×780 不溢出', (tester) async {
      final db = _memDb();
      addTearDown(db.close);
      final repo = JournalRepository(db);
      await repo.addTag('手快');
      await _pump(
        tester,
        view: TagManagerPage(repository: repo),
        size: const Size(360, 780),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('按情绪筛选（时间线）', () {
    final today = DateTime(2026, 12, 22);
    final days = [
      DayNotes(
        date: today,
        notes: [
          TodayNote(
            time: '09:00',
            kind: NoteKind.urge,
            text: '盘中躁动',
            mood: MoodPattern.restless,
          ),
          const TodayNote(
            time: '10:00',
            kind: NoteKind.hold,
            text: '盘中没选情绪',
          ),
        ],
      ),
      DayNotes(
        date: DateTime(2026, 12, 21),
        notes: const [],
        review: _review(MoodPattern.calm),
      ),
      DayNotes(
        date: DateTime(2026, 12, 20),
        notes: const [],
        review: _review(MoodPattern.firedUp),
      ),
    ];

    testWidgets('情绪 chip 行齐全；点某档只留匹配的盘中记录 + 复盘', (tester) async {
      await _pump(
        tester,
        view: AllRecordsPage(days: days, today: today),
      );

      // 6 个情绪 chip 都在
      for (final name in ['all', 'calm', 'ease', 'still', 'restless', 'firedUp']) {
        expect(
          find.byKey(ValueKey('all-mood-$name')),
          findsOneWidget,
          reason: name,
        );
      }

      // 默认全部：盘中两条 + 两条复盘（共 4 条）
      expect(find.byKey(const ValueKey('all-day-2026-12-22')), findsOneWidget);
      expect(find.text('盘中躁动'), findsOneWidget);
      expect(find.text('盘中没选情绪'), findsOneWidget);

      // 点「躁动」：只剩盘中的那条躁动记录，冷静/上头的复盘都不显示
      await tester.tap(find.byKey(const ValueKey('all-mood-restless')));
      await tester.pumpAndSettle();
      expect(find.text('盘中躁动'), findsOneWidget);
      expect(find.text('盘中没选情绪'), findsNothing);
      expect(find.text('共 4 条 · 按日期倒序'), findsNothing);
      expect(find.textContaining('筛出 1 条 / 共 4 条'), findsOneWidget);
      expect(find.byKey(const ValueKey('all-day-2026-12-21')), findsNothing);

      // 点「冷静」：只剩冷静那天的复盘（盘中躁动不显示）
      await tester.tap(find.byKey(const ValueKey('all-mood-calm')));
      await tester.pumpAndSettle();
      expect(find.text('盘中躁动'), findsNothing);
      expect(find.byKey(const ValueKey('all-day-2026-12-21')), findsOneWidget);
      expect(find.byKey(const ValueKey('all-day-2026-12-20')), findsNothing);

      // 清除筛选恢复全部
      await tester.tap(find.byKey(const ValueKey('all-search')));
      await tester.enterText(find.byKey(const ValueKey('all-search')), 'zzz-none');
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const ValueKey('all-clear-filters')));
      await tester.tap(find.byKey(const ValueKey('all-clear-filters')));
      await tester.pumpAndSettle();
      expect(find.text('盘中没选情绪'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}

ReviewSummary _review(MoodPattern mood) => ReviewSummary(
      mood: mood,
      word: '记',
      quote: '一句',
      records: 0,
      held: 0,
      discipline: '守',
    );

/// 捕获 Navigator.pop 结果的宿主：进 initState 后 push 目标页，pop 结果交给回调
class _ResultHost extends StatefulWidget {
  const _ResultHost({required this.child, required this.onResult});

  final Widget child;
  final ValueChanged<bool?> onResult;

  @override
  State<_ResultHost> createState() => _ResultHostState();
}

class _ResultHostState extends State<_ResultHost> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final result = await Navigator.of(context).push<bool>(
            MaterialPageRoute<bool>(builder: (_) => widget.child),
          );
      widget.onResult(result);
    });
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
