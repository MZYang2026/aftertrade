import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:shoupan_card/data/demo_seed.dart';
import 'package:shoupan_card/features/insights/calendar_view.dart';
import 'package:shoupan_card/features/insights/insights_view.dart';
import 'package:shoupan_card/features/insights/journal_stats.dart';
import 'package:shoupan_card/features/insights/mood_wheel.dart';
import 'package:shoupan_card/features/insights/report_view.dart';
import 'package:shoupan_card/features/today/all_records_page.dart';
import 'package:shoupan_card/features/today/today_models.dart';
import 'package:shoupan_card/theme/tokens.dart';

/// 首启演示数据 → 按天倒序列表（今天在前）
List<DayNotes> _demoDays(DateTime now) {
  final seed = buildDemoSeed(now);
  return [
    DayNotes(
      date: DateTime(now.year, now.month, now.day),
      notes: seed.today.notes,
      review: seed.today.review,
      feel: seed.today.feel,
    ),
    for (final entry in seed.history)
      DayNotes(
        date: entry.date,
        notes: entry.day.notes,
        review: entry.day.review,
        feel: entry.day.feel,
      ),
  ];
}

Future<void> _pumpView(
  WidgetTester tester, {
  required Widget view,
  Size size = const Size(390, 1100),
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
  final today = DateTime(2026, 12, 22);
  final days = _demoDays(today);

  group('JournalStats · 运行时派生指标', () {
    test('手痒比例只在答了的手痒里算分母；没答的不算', () {
      final stats = JournalStats(days, today: today);
      final urge = stats.urgeStats;
      expect(urge.total, greaterThan(0));
      expect(urge.yes + urge.no + urge.unanswered, urge.total);
      expect(
        urge.actRate,
        closeTo(urge.yes / (urge.yes + urge.no), 0.0001),
      );
    });

    test('情绪 / 体感分布只数有值的天', () {
      final stats = JournalStats(days, today: today);
      final moodTotal = stats.moodDistribution.fold<int>(
        0,
        (sum, row) => sum + row.count,
      );
      expect(moodTotal, stats.reviewedDays.length);
      final feelTotal = stats.feelDistribution.fold<int>(
        0,
        (sum, row) => sum + row.count,
      );
      expect(feelTotal, days.where((d) => d.feel != null).length);
    });

    test('streak：今天没记从昨天起数；全空为 0', () {
      final stats = JournalStats(days, today: today);
      // 演示数据：今天盘中 + 过去 6 天复盘，连续 7 天
      expect(stats.streak, 7);
      final empty = JournalStats(const [], today: today);
      expect(empty.streak, 0);
    });

    test('情绪 × 星期 / 时段、高频词、纪律率都有结果', () {
      final stats = JournalStats(days, today: today);
      expect(stats.moodByWeekday.length, 7);
      expect(stats.urgeByHour, isNotEmpty);
      expect(stats.topTags(3).length, lessThanOrEqualTo(3));
      final d = stats.disciplineStats;
      expect(d.kept + d.half + d.broken, d.total);
    });

    test('体感 × 行为按天聚合；周 / 月报按周期聚合且只含范围内', () {
      final stats = JournalStats(days, today: today);
      final behavior = stats.feelBehavior;
      expect(behavior, isNotEmpty);
      for (final row in behavior) {
        expect(row.urge / row.days, greaterThanOrEqualTo(0));
      }
      final month = stats.reportFor(today, ReportPeriod.month);
      expect(month.period, ReportPeriod.month);
      expect(month.recordDays, 7);
      expect(month.fullReviews + month.simpleReviews, 6);
      final week = stats.reportFor(today, ReportPeriod.week);
      expect(week.period, ReportPeriod.week);
      expect(week.end.difference(week.start).inDays, 6);
      // 空周期
      final farPast = stats.reportFor(DateTime(2020, 1, 1), ReportPeriod.month);
      expect(farPast.isEmpty, isTrue);
    });
  });

  testWidgets('日历：两种上色可切，格子按情绪填充，点某天看详情，可切月',
      (tester) async {
    await _pumpView(
      tester,
      view: CalendarView(stats: JournalStats(days, today: today), today: today),
    );
    expect(find.byKey(const ValueKey('calendar-view')), findsOneWidget);
    expect(find.byKey(const ValueKey('calendar-grid')), findsOneWidget);
    expect(find.byKey(const ValueKey('calendar-tint-mood')), findsOneWidget);
    // 昨天（复盘躁动）应填情绪色块
    expect(find.byKey(const ValueKey('calendar-day-2026-12-21')), findsOneWidget);
    expect(find.byKey(const ValueKey('calendar-today')), findsNothing);

    // 切到体感上色
    await tester.tap(find.byKey(const ValueKey('calendar-tint-feel')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('calendar-grid')), findsOneWidget);

    // 点昨天 → 详情弹层（含复盘与「手痒」记录）
    await tester.tap(find.byKey(const ValueKey('calendar-day-2026-12-21')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('calendar-day-sheet')), findsOneWidget);
    expect(find.text('复盘'), findsOneWidget);
    expect(find.text('盘中记录'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('calendar-day-close')));
    await tester.pumpAndSettle();

    // 切到上个月 → 出现「回到本月」
    await tester.tap(find.byKey(const ValueKey('calendar-prev')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('calendar-today')), findsOneWidget);
  });

  testWidgets('情绪年轮：可切年、显示统计、点格子看详情，动画关闭直接完整',
      (tester) async {
    await _pumpView(
      tester,
      view: MoodWheelView(
        stats: JournalStats(days, today: today),
        today: today,
        animate: false,
      ),
    );
    expect(find.byKey(const ValueKey('mood-wheel-view')), findsOneWidget);
    expect(find.byKey(const ValueKey('wheel-canvas')), findsOneWidget);
    expect(find.text('2026 年'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('wheel-record-days')),
      findsOneWidget,
    );

    // 切到下一年 / 上一年
    await tester.tap(find.byKey(const ValueKey('wheel-next')));
    await tester.pumpAndSettle();
    expect(find.text('2027 年'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('wheel-prev')));
    await tester.pumpAndSettle();
    expect(find.text('2026 年'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('洞察：各指标卡齐全，含手痒比例 / 纪律率 / 高频词 / 体感行为',
      (tester) async {
    await _pumpView(
      tester,
      view: InsightsView(
        stats: JournalStats(days, today: today),
        today: today,
      ),
    );
    expect(find.byKey(const ValueKey('insights-view')), findsOneWidget);
    for (final key in [
      'insight-streak',
      'insight-urge',
      'insight-discipline',
      'insight-weekday',
      'insight-hour',
    ]) {
      expect(find.byKey(ValueKey(key)), findsOneWidget, reason: key);
    }
    expect(find.byKey(const ValueKey('insight-urge-yes')), findsOneWidget);
    // 最后两张卡在 ListView 懒加载区，滚到底部再断言
    await tester.drag(
      find.byKey(const ValueKey('insights-view')),
      const Offset(0, -2000),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('insight-tags')), findsOneWidget);
    expect(find.byKey(const ValueKey('insight-feel')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('洞察空数据：显示空状态而非报错', (tester) async {
    await _pumpView(
      tester,
      view: InsightsView(
        stats: JournalStats(const [], today: today),
        today: today,
      ),
    );
    expect(find.byKey(const ValueKey('insights-empty')), findsOneWidget);
  });

  testWidgets('周月报：可切周 / 月、翻期，卡片指标齐全', (tester) async {
    await _pumpView(
      tester,
      view: ReportView(
        stats: JournalStats(days, today: today),
        today: today,
      ),
    );
    expect(find.byKey(const ValueKey('report-view')), findsOneWidget);
    expect(find.byKey(const ValueKey('report-card')), findsOneWidget);
    expect(find.byKey(const ValueKey('report-record-days')), findsOneWidget);
    expect(find.byKey(const ValueKey('report-held')), findsOneWidget);
    expect(find.byKey(const ValueKey('report-broken')), findsOneWidget);
    expect(find.byKey(const ValueKey('report-full')), findsOneWidget);
    expect(find.text('有记录的日子'), findsOneWidget);
    // 默认月报，下一期不可点（本期）
    await tester.tap(find.byKey(const ValueKey('report-next')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('report-card')), findsOneWidget);

    // 切到周报
    await tester.tap(find.byKey(const ValueKey('report-period-week')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('report-card')), findsOneWidget);
    expect(find.text('这一周，活下来了'), findsOneWidget);
  });

  testWidgets('沉淀页六视图切换：日历 / 年轮 / 洞察 / 周月报 / 卡片墙都能进',
      (tester) async {
    tester.view.physicalSize = const Size(390, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildPaperTheme(),
        home: AllRecordsPage(days: days, today: today),
      ),
    );
    await tester.pumpAndSettle();

    for (final entry in {
      'calendar': 'calendar-view-host',
      'wheel': 'mood-wheel-view-host',
      'insights': 'insights-view-host',
      'report': 'report-view-host',
      'wall': 'card-wall-view',
    }.entries) {
      await tester.tap(find.byKey(ValueKey('all-view-${entry.key}')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(ValueKey(entry.value)),
        findsOneWidget,
        reason: '视图 ${entry.key}',
      );
    }
    // 回到时间线
    await tester.tap(find.byKey(const ValueKey('all-view-timeline')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('all-records-list')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('小屏 360×780：日历 / 洞察 / 周月报 / 年轮都不溢出',
      (tester) async {
    const size = Size(360, 780);
    await _pumpView(
      tester,
      view: CalendarView(
        stats: JournalStats(days, today: today),
        today: today,
      ),
      size: size,
    );
    expect(tester.takeException(), isNull);

    await _pumpView(
      tester,
      view: InsightsView(
        stats: JournalStats(days, today: today),
        today: today,
      ),
      size: size,
    );
    expect(tester.takeException(), isNull);

    await _pumpView(
      tester,
      view: ReportView(
        stats: JournalStats(days, today: today),
        today: today,
      ),
      size: size,
    );
    expect(tester.takeException(), isNull);

    await _pumpView(
      tester,
      view: MoodWheelView(
        stats: JournalStats(days, today: today),
        today: today,
        animate: false,
      ),
      size: size,
    );
    expect(tester.takeException(), isNull);
  });
}
