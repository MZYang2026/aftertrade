import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:shoupan_card/features/insights/insights_view.dart';
import 'package:shoupan_card/features/insights/journal_stats.dart';
import 'package:shoupan_card/features/insights/report_view.dart';
import 'package:shoupan_card/features/settings/decision_models.dart';
import 'package:shoupan_card/features/share/card_share_actions.dart';
import 'package:shoupan_card/features/today/all_records_page.dart';
import 'package:shoupan_card/features/today/today_models.dart';
import 'package:shoupan_card/theme/pattern_assets.dart';
import 'package:shoupan_card/theme/tokens.dart';

final today = DateTime(2026, 12, 22);

/// 一天 6 条：BTC 两条手痒（都答了：一次下单、一次没下）+ 一条念头、黄金 ETF 一条念头
/// （按名称命中）、未登记标的的手痒、无标的的「忍住」。
List<DayNotes> _crossAssetDays() => [
      DayNotes(
        date: today,
        notes: const [
          TodayNote(
            time: '09:40',
            kind: NoteKind.urge,
            text: '追',
            mood: MoodPattern.restless,
            ticker: 'btc',
            acted: true,
          ),
          TodayNote(
            time: '10:00',
            kind: NoteKind.urge,
            text: '再追',
            mood: MoodPattern.firedUp,
            ticker: 'BTC',
            acted: false,
          ),
          TodayNote(
            time: '10:30',
            kind: NoteKind.thought,
            text: '盯着盘面',
            ticker: 'BTC',
          ),
          TodayNote(
            time: '11:00',
            kind: NoteKind.thought,
            text: '黄金',
            mood: MoodPattern.still,
            ticker: '黄金ETF',
          ),
          TodayNote(
            time: '13:00',
            kind: NoteKind.urge,
            text: '没登记',
            ticker: 'XYZ',
            acted: true,
          ),
          TodayNote(time: '14:00', kind: NoteKind.hold, text: '无标的'),
        ],
        feel: FeelPattern.flat,
      ),
      DayNotes(
        date: DateTime(2026, 12, 21),
        notes: const [
          TodayNote(time: '10:00', kind: NoteKind.thought, text: '普通一天'),
        ],
        feel: FeelPattern.dip,
      ),
    ];

/// 三条决策：加密（持有中）、股票（没关联到任何记录）、黄金（已了结，按名称匹配）
List<DecisionEntry> _decisions() => [
      DecisionEntry(
        code: 'BTC',
        name: '比特币',
        assetClass: '加密资产',
        openedAt: today,
      ),
      DecisionEntry(
        code: '600519',
        name: '贵州茅台',
        assetClass: '股票',
        openedAt: today,
      ),
      DecisionEntry(
        code: '518880',
        name: '黄金ETF',
        assetClass: '黄金 · 大宗',
        status: DecisionStatus.closed,
        closedAt: today,
        openedAt: today,
      ),
    ];

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  Size size = const Size(390, 1400),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(theme: buildPaperTheme(), home: Scaffold(body: child)),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('跨资产洞察统计', () {
    test('按资产类别归组：只认决策代码 / 名称，没登记的不归类', () {
      final stats = JournalStats(
        _crossAssetDays(),
        today: today,
        decisions: _decisions(),
      );
      final rows = stats.assetInsights;
      expect(rows.length, 3);
      // 按「关联记录 + 决策数」降序：加密 3+1、黄金 1+1、股票 0+1
      expect(rows.map((r) => r.assetClass), [
        AssetClass.crypto,
        AssetClass.commodity,
        AssetClass.stock,
      ]);

      final crypto = rows[0];
      expect(crypto.decisions, 1);
      expect(crypto.open, 1);
      expect(crypto.closed, 0);
      expect(crypto.linkedNotes, 3); // btc 大小写不敏感 + BTC
      expect(crypto.urges, 2);
      expect(crypto.answered, 2);
      expect(crypto.acted, 1);
      expect(crypto.urgeRate, closeTo(2 / 3, .0001));
      expect(crypto.actRate, .5);
      expect(crypto.moodCount, 2);
      expect(crypto.avgMood, closeTo(4.5, .0001)); // 躁动 4 / 上头 5

      final commodity = rows[1];
      expect(commodity.linkedNotes, 1); // 标的写「黄金ETF」按名称命中
      expect(commodity.urges, 0);
      expect(commodity.urgeRate, 0);
      expect(commodity.actRate, 0);
      expect(commodity.closed, 1);
      expect(commodity.open, 0);
      expect(commodity.avgMood, closeTo(3, .0001)); // 平静 3
      expect(commodity.hasLinkedNotes, isTrue);

      final stock = rows[2];
      expect(stock.decisions, 1);
      expect(stock.linkedNotes, 0);
      expect(stock.hasLinkedNotes, isFalse);
      expect(stock.urgeRate, 0);
      expect(stock.actRate, 0);
    });

    test('没传决策 / 没有关联记录时跨资产列表为空', () {
      final none = JournalStats(_crossAssetDays(), today: today);
      expect(none.assetInsights, isEmpty);
      final unmatched = JournalStats(
        _crossAssetDays(),
        today: today,
        decisions: [
          DecisionEntry(code: '000001', name: '平安银行', openedAt: today),
        ],
      );
      // 只有决策、没有关联记录：类别仍出现，关联 / 手痒 / 情绪都为 0
      expect(unmatched.assetInsights, hasLength(1));
      expect(unmatched.assetInsights.single.linkedNotes, 0);
      expect(unmatched.assetInsights.single.avgMood, 0);
    });
  });

  testWidgets('洞察跨资产卡：三类资产对比 + 结论行；没决策给空提示', (tester) async {
    final stats = JournalStats(
      _crossAssetDays(),
      today: today,
      decisions: _decisions(),
    );
    await _pump(tester, InsightsView(stats: stats, today: today));
    expect(find.byKey(const ValueKey('insight-asset')), findsOneWidget);
    expect(find.byKey(const ValueKey('insight-asset-lead')), findsOneWidget);
    expect(find.byKey(const ValueKey('insight-asset-crypto')), findsOneWidget);
    expect(find.byKey(const ValueKey('insight-asset-commodity')), findsOneWidget);
    expect(find.byKey(const ValueKey('insight-asset-stock')), findsOneWidget);
    expect(find.textContaining('最手痒'), findsOneWidget);
    expect(find.textContaining('情绪最稳'), findsOneWidget);
    expect(find.textContaining('还没有关联到这类标的的记录'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await _pump(
      tester,
      InsightsView(
        stats: JournalStats(_crossAssetDays(), today: today),
        today: today,
      ),
    );
    expect(find.byKey(const ValueKey('insight-asset-empty')), findsOneWidget);
    expect(find.byKey(const ValueKey('insight-asset-crypto')), findsNothing);
  });

  testWidgets('全部记录页：洞察视图复用宿主传入的决策做跨资产对比', (tester) async {
    await _pump(
      tester,
      AllRecordsPage(
        days: _crossAssetDays(),
        today: today,
        decisions: _decisions(),
      ),
      size: const Size(390, 1500),
    );
    await tester.tap(find.byKey(const ValueKey('all-view-insights')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('insights-view-host')), findsOneWidget);
    expect(find.byKey(const ValueKey('insight-asset-crypto')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  group('周月报出图分享', () {
    CardShareActions fakeActions({
      required List<(Uint8List, String)> saved,
      required List<(Uint8List, String, Rect?)> shared,
      required void Function(GlobalKey) onCapture,
      bool Function()? failSave,
      bool failShare = false,
    }) {
      final png = Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 1, 2, 3, 4]);
      return CardShareActions(
        capture: (key) async {
          onCapture(key);
          return png;
        },
        saveToGallery: (bytes, {required name}) async {
          if (failSave?.call() ?? false) throw Exception('相册拒绝了');
          saved.add((bytes, name));
        },
        share: (bytes, {required name, origin}) async {
          if (failShare) throw Exception('分享面板打不开');
          shared.add((bytes, name, origin));
        },
      );
    }

    testWidgets('存相册 / 系统分享：月报按年月、周报按周一命名，导出边界是整张卡',
        (tester) async {
      final saved = <(Uint8List, String)>[];
      final shared = <(Uint8List, String, Rect?)>[];
      GlobalKey? capturedKey;
      final actions = fakeActions(
        saved: saved,
        shared: shared,
        onCapture: (key) => capturedKey = key,
      );
      await _pump(
        tester,
        ReportView(
          stats: JournalStats(_crossAssetDays(), today: today),
          today: today,
          actions: actions,
        ),
        size: const Size(390, 1200),
      );
      expect(find.byKey(const ValueKey('report-card-boundary')), findsOneWidget);
      expect(find.byKey(const ValueKey('report-share-save')), findsOneWidget);
      expect(find.byKey(const ValueKey('report-share-system')), findsOneWidget);
      expect(find.text('盘后 · 交易情绪日记'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('report-share-save')));
      await tester.pumpAndSettle();
      expect(saved, hasLength(1));
      expect(saved.single.$1, Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 1, 2, 3, 4]));
      expect(saved.single.$2, 'shoupan-report-month-202612');
      expect(find.text('已存到相册'), findsOneWidget);
      expect(capturedKey, isNotNull);
      final boundary = capturedKey!.currentContext!.findRenderObject();
      expect(boundary, isA<RenderRepaintBoundary>());
      expect(boundary!.paintBounds.size.width, 390);
      expect(boundary.paintBounds.size.height, greaterThan(400));

      // 切到周报：周一是 12 月 21 日，文件名按周一算；分享带 iPad 锚点矩形
      await tester.tap(find.byKey(const ValueKey('report-period-week')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('report-share-system')));
      await tester.pumpAndSettle();
      expect(shared, hasLength(1));
      expect(shared.single.$2, 'shoupan-report-week-20261221');
      expect(shared.single.$3, isNotNull);
      expect(shared.single.$3!.width, greaterThan(0));
      expect(shared.single.$3!.height, greaterThan(0));
      expect(find.text('已打开系统分享'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('存相册 / 系统分享失败有中文提示，可重试', (tester) async {
      final saved = <(Uint8List, String)>[];
      final shared = <(Uint8List, String, Rect?)>[];
      var failSave = true;
      var captures = 0;
      final actions = fakeActions(
        saved: saved,
        shared: shared,
        failSave: () => failSave,
        failShare: true,
        onCapture: (_) => captures++,
      );
      await _pump(
        tester,
        ReportView(
          stats: JournalStats(_crossAssetDays(), today: today),
          today: today,
          actions: actions,
        ),
        size: const Size(390, 1200),
      );

      await tester.tap(find.byKey(const ValueKey('report-share-save')));
      await tester.pumpAndSettle();
      expect(find.text('没存进去，再试一次看看'), findsOneWidget);
      expect(captures, 1);
      expect(saved, isEmpty);

      failSave = false;
      await tester.tap(find.byKey(const ValueKey('report-share-save')));
      await tester.pumpAndSettle();
      expect(find.text('已存到相册'), findsOneWidget);
      expect(captures, 2);
      expect(saved, hasLength(1));

      await tester.tap(find.byKey(const ValueKey('report-share-system')));
      await tester.pumpAndSettle();
      expect(find.text('没打开分享，再试一次看看'), findsOneWidget);
      expect(shared, isEmpty);
      expect(tester.takeException(), isNull);
    });

    testWidgets('RepaintBoundary 实际出图：3 倍 PNG，纸色不透明底', (tester) async {
      final saved = <(Uint8List, String)>[];
      final shared = <(Uint8List, String, Rect?)>[];
      GlobalKey? capturedKey;
      final actions = fakeActions(
        saved: saved,
        shared: shared,
        onCapture: (key) => capturedKey = key,
      );
      await _pump(
        tester,
        ReportView(
          stats: JournalStats(_crossAssetDays(), today: today),
          today: today,
          actions: actions,
        ),
        size: const Size(390, 1200),
      );
      await tester.tap(find.byKey(const ValueKey('report-share-save')));
      await tester.pumpAndSettle();
      expect(capturedKey, isNotNull);

      final bytes = await tester.runAsync(() => captureCardPng(capturedKey!));
      expect(bytes, isNotNull);
      expect(bytes!.sublist(0, 4), [0x89, 0x50, 0x4E, 0x47]);

      final size = await tester.runAsync(() async {
        final codec = await ui.instantiateImageCodec(bytes);
        final frame = await codec.getNextFrame();
        final result = Size(
          frame.image.width.toDouble(),
          frame.image.height.toDouble(),
        );
        frame.image.dispose();
        codec.dispose();
        return result;
      });
      expect(size!.width, 1170); // 390 × 3
      expect(size.height, greaterThan(800));
      expect(tester.takeException(), isNull);
    });
  });
}
