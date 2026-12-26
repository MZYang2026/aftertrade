import 'package:flutter/material.dart';

import '../data/demo_seed.dart';
import '../features/today/all_records_page.dart';
import '../features/today/card_wall.dart';
import '../features/today/review_detail_sheet.dart';
import '../features/today/today_models.dart';
import '../theme/tokens.dart';

/// 走查 / 截图入口（不参与正式打包）：
/// flutter run -t lib/preview/all_records_preview.dart
/// flutter run -t lib/preview/all_records_preview.dart --dart-define=SCREEN=scrolled
/// flutter run -t lib/preview/all_records_preview.dart --dart-define=SCREEN=review
/// flutter run -t lib/preview/all_records_preview.dart --dart-define=SCREEN=wall
/// flutter run -t lib/preview/all_records_preview.dart --dart-define=SCREEN=viewer
///
/// 用首启演示数据（今天盘中 + 过去 6 天已复盘，情绪 5 档都有）展示
/// 「全部记录」页：时间线混排复盘条目，「卡片墙」贴 6 张盘后卡。
/// `SCREEN=scrolled` 时间线初始就滚到复盘条目附近；`review` 循环打开昨天的
/// 复盘详情弹层；`wall` 直接落在「卡片墙」视图；`viewer` 循环打开昨天的
/// 盘后卡大图，方便在模拟器截帧。
void main() {
  const screen = String.fromEnvironment('SCREEN', defaultValue: 'list');
  runApp(AllRecordsPreviewApp(screen: screen));
}

class AllRecordsPreviewApp extends StatefulWidget {
  const AllRecordsPreviewApp({super.key, this.screen = 'list'});

  final String screen;

  @override
  State<AllRecordsPreviewApp> createState() => _AllRecordsPreviewAppState();
}

class _AllRecordsPreviewAppState extends State<AllRecordsPreviewApp> {
  final GlobalKey<NavigatorState> _navKey = GlobalKey<NavigatorState>();
  final ScrollController _scrollCtrl = ScrollController(
    initialScrollOffset: 520,
  );

  @override
  void initState() {
    super.initState();
    if (widget.screen == 'review' || widget.screen == 'viewer') {
      WidgetsBinding.instance.addPostFrameCallback((_) => _loopDetail());
    }
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _loopDetail() async {
    final now = DateTime.now();
    final midnight = DateTime(now.year, now.month, now.day);
    final days = _demoDays(now);
    final yesterday = days[1];
    final review = yesterday.review!;
    final cardNo = cardNoForDay(yesterday.date, midnight, '0012');
    while (mounted) {
      final context = _navKey.currentState?.overlay?.context;
      if (context != null && context.mounted) {
        if (widget.screen == 'viewer') {
          await showCardViewerPage(
            context,
            date: yesterday.date,
            review: review,
            cardNo: cardNo,
            feel: yesterday.feel,
          );
        } else {
          await showReviewDetailSheet(
            context,
            date: yesterday.date,
            review: review,
          );
        }
      }
      await Future<void>.delayed(const Duration(milliseconds: 900));
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final midnight = DateTime(now.year, now.month, now.day);
    final days = _demoDays(now);
    final page = AllRecordsPage(
      days: days,
      today: midnight,
      initialView: widget.screen == 'wall'
          ? RecordsView.wall
          : RecordsView.timeline,
    );
    return MaterialApp(
      title: '盘后 · 全部记录走查',
      debugShowCheckedModeBanner: false,
      theme: buildPaperTheme(),
      navigatorKey: _navKey,
      home: widget.screen == 'scrolled'
          ? PrimaryScrollController(controller: _scrollCtrl, child: page)
          : page,
    );
  }
}

/// 首启演示数据 → 「全部记录」页要的按天列表（今天在前，按日期倒序）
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
