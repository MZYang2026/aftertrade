import 'package:flutter/material.dart';

import '../data/demo_seed.dart';
import '../features/insights/calendar_view.dart';
import '../features/insights/insights_view.dart';
import '../features/insights/journal_stats.dart';
import '../features/insights/mood_wheel.dart';
import '../features/insights/report_view.dart';
import '../features/settings/decision_models.dart';
import '../features/today/all_records_page.dart';
import '../features/today/today_models.dart';
import '../theme/pattern_assets.dart';
import '../theme/tokens.dart';

/// 走查 / 截图入口（不参与正式打包）：
/// flutter run -t lib/preview/insights_preview.dart --dart-define=SCREEN=calendar
/// flutter run -t lib/preview/insights_preview.dart --dart-define=SCREEN=wheel
/// flutter run -t lib/preview/insights_preview.dart --dart-define=SCREEN=insights
/// flutter run -t lib/preview/insights_preview.dart --dart-define=SCREEN=asset
/// flutter run -t lib/preview/insights_preview.dart --dart-define=SCREEN=report
/// 不带 SCREEN 默认进「沉淀」六视图页，可手动切到任一视图。
/// 演示数据上另补了几条关联标的 / 情绪的记录与 4 条决策，跨资产洞察有得比。
void main() {
  const screen = String.fromEnvironment('SCREEN', defaultValue: 'all');
  runApp(InsightsPreviewApp(screen: screen));
}

class InsightsPreviewApp extends StatelessWidget {
  const InsightsPreviewApp({super.key, required this.screen});

  final String screen;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final midnight = DateTime(now.year, now.month, now.day);
    final days = demoDaysForPreview(now);
    final decisions = demoDecisionsForPreview(now);
    final stats = JournalStats(days, today: midnight, decisions: decisions);

    final Widget home;
    switch (screen) {
      case 'calendar':
        home = Scaffold(
          body: SafeArea(
            child: CalendarView(stats: stats, today: midnight),
          ),
        );
      case 'wheel':
        home = Scaffold(
          body: SafeArea(
            child: MoodWheelView(stats: stats, today: midnight),
          ),
        );
      case 'insights':
        home = Scaffold(
          body: SafeArea(
            child: InsightsView(stats: stats, today: midnight),
          ),
        );
      case 'asset':
        // 滚到「换个资产看自己」跨资产卡
        home = Scaffold(
          body: SafeArea(
            child: InsightsView(
              stats: stats,
              today: midnight,
              controller: ScrollController(initialScrollOffset: 430),
            ),
          ),
        );
      case 'report':
        home = Scaffold(
          body: SafeArea(
            child: ReportView(stats: stats, today: midnight),
          ),
        );
      default:
        home = AllRecordsPage(
          days: days,
          today: midnight,
          decisions: decisions,
        );
    }

    return MaterialApp(
      title: '盘后 · 沉淀走查',
      debugShowCheckedModeBanner: false,
      theme: buildPaperTheme(),
      home: home,
    );
  }
}

List<DayNotes> demoDaysForPreview(DateTime now) {
  final seed = buildDemoSeed(now);
  final base = [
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
  // 跨资产走查：在演示数据上补两条带标的 / 情绪的今天记录，
  // 给昨天股票记录补情绪、3 天前关联黄金 ETF、4 天前那笔追高记到 BTC。
  return [for (var i = 0; i < base.length; i++) _withCrossAsset(base[i], i)];
}

DayNotes _withCrossAsset(DayNotes day, int index) {
  switch (index) {
    case 0: // 今天
      return day.withNotes([
        ...day.notes,
        const TodayNote(
          time: '10:24',
          kind: NoteKind.urge,
          text: '大饼急拉，手痒想追',
          mood: MoodPattern.restless,
          tags: ['追高'],
          ticker: 'BTC',
          acted: true,
        ),
        const TodayNote(
          time: '11:05',
          kind: NoteKind.urge,
          text: '黄金突破，先记一笔',
          mood: MoodPattern.still,
          tags: ['按计划'],
          ticker: '518880',
          acted: false,
        ),
      ]);
    case 1: // 昨天：给 601318 的手痒补上当时的情绪
      return day.withNotes([
        for (final n in day.notes)
          if (n.ticker == '601318')
            TodayNote(
              time: n.time,
              kind: n.kind,
              text: n.text,
              mood: MoodPattern.restless,
              tags: n.tags,
              acted: n.acted,
              ticker: n.ticker,
            )
          else
            n,
      ]);
    case 3: // 3 天前：那条手痒关联黄金 ETF
      return day.withNotes([
        for (final n in day.notes)
          if (n.kind == NoteKind.urge && n.ticker == null)
            TodayNote(
              time: n.time,
              kind: n.kind,
              text: n.text,
              mood: MoodPattern.still,
              tags: n.tags,
              acted: n.acted,
              ticker: '518880',
            )
          else
            n,
      ]);
    case 4: // 4 天前：那笔没忍住的追高记到 BTC
      return day.withNotes([
        for (final n in day.notes)
          if (n.ticker == null)
            TodayNote(
              time: n.time,
              kind: n.kind,
              text: n.text,
              mood: n.mood,
              tags: n.tags,
              acted: n.acted,
              ticker: 'BTC',
            )
          else
            n,
      ]);
    default:
      return day;
  }
}

List<DecisionEntry> demoDecisionsForPreview(DateTime now) {
  final midnight = DateTime(now.year, now.month, now.day);
  return [
    DecisionEntry(
      code: '601318',
      name: '中国平安',
      thesis: '估值低，拿着等修复',
      planSell: '涨回成本线上方再减',
      assetClass: '股票',
      market: '中国内地',
      openedAt: midnight.subtract(const Duration(days: 20)),
    ),
    DecisionEntry(
      code: '000858',
      name: '五粮液',
      thesis: '左侧布局，分批买',
      planSell: '反弹 15% 走',
      assetClass: '股票',
      market: '中国内地',
      status: DecisionStatus.closed,
      openedAt: midnight.subtract(const Duration(days: 40)),
      closedAt: midnight.subtract(const Duration(days: 2)),
      closeNote: '到目标位，落袋为安',
    ),
    DecisionEntry(
      code: 'BTC',
      name: '比特币',
      thesis: '小仓位试探，不当主仓',
      planSell: '到 12 万先减一半',
      assetClass: '加密资产',
      market: '全球',
      openedAt: midnight.subtract(const Duration(days: 5)),
    ),
    DecisionEntry(
      code: '518880',
      name: '黄金ETF',
      thesis: '避险配置',
      planSell: '跌破均线走',
      assetClass: '黄金 · 大宗',
      market: '中国内地',
      openedAt: midnight.subtract(const Duration(days: 8)),
    ),
  ];
}
