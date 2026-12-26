import 'package:drift/native.dart';
import 'package:flutter/material.dart';

import '../data/app_database.dart';
import '../data/demo_seed.dart';
import '../data/journal_repository.dart';
import '../features/settings/decision_log_page.dart';
import '../features/settings/decision_models.dart';
import '../features/settings/settings_page.dart';
import '../features/today/today_models.dart';
import '../theme/tokens.dart';

/// 走查 / 截图入口（不参与正式打包）：
/// flutter run -t lib/preview/settings_preview.dart --dart-define=SCREEN=decisions
/// flutter run -t lib/preview/settings_preview.dart --dart-define=SCREEN=settings
/// 用内存库播演示数据 + 几条决策 / 关注，两个页面都读到真实数据。
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const screen = String.fromEnvironment('SCREEN', defaultValue: 'decisions');
  final db = AppDatabase(NativeDatabase.memory());
  final repo = JournalRepository(db);
  final now = DateTime.now();
  final midnight = DateTime(now.year, now.month, now.day);
  final seed = buildDemoSeed(midnight);
  await repo.loadOrSeedDay(midnight, seed: seed.today, history: seed.history);

  // 播几条决策日志（持有中 / 已了结各几笔，资产类别齐全）
  await repo.addDecision(
    DecisionEntry(
      code: '600519',
      name: '贵州茅台',
      thesis: '品牌护城河深，长期持有',
      planSell: '跌破 20 日线或估值到历史高位',
      assetClass: '股票',
      market: '中国内地',
      qty: 100,
      cost: 1600,
      openedAt: midnight.subtract(const Duration(days: 12)),
    ),
  );
  await repo.addDecision(
    DecisionEntry(
      code: 'BTC',
      name: '比特币',
      thesis: '小仓位试探，不当主仓',
      planSell: '到 12 万先减一半',
      assetClass: '加密资产',
      market: '全球',
      openedAt: midnight.subtract(const Duration(days: 5)),
    ),
  );
  final closed = await repo.addDecision(
    DecisionEntry(
      code: '000858',
      name: '五粮液',
      thesis: '估值便宜，左侧布局',
      planSell: '反弹 15% 走',
      assetClass: '股票',
      market: '中国内地',
      openedAt: midnight.subtract(const Duration(days: 30)),
    ),
  );
  await repo.setDecisionStatus(
    closed,
    DecisionStatus.closed,
    closedAt: midnight.subtract(const Duration(days: 3)),
    closeNote: '到目标位了，落袋为安。这笔拿得住，挺好。',
  );
  await repo.addWatch(
    const WatchEntry(code: 'AAPL', name: '苹果', thesis: '等回调再进'),
  );

  final days = await repo.loadAllNotes();
  final settings = await repo.loadSettings();
  runApp(
    SettingsPreviewApp(
      screen: screen,
      repo: repo,
      days: days,
      today: midnight,
      settings: settings,
    ),
  );
}

class SettingsPreviewApp extends StatelessWidget {
  const SettingsPreviewApp({
    super.key,
    required this.screen,
    required this.repo,
    required this.days,
    required this.today,
    required this.settings,
  });

  final String screen;
  final JournalRepository repo;
  final List<DayNotes> days;
  final DateTime today;
  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    final Widget home = screen == 'settings'
        ? SettingsPage(
            repository: repo,
            days: days,
            today: today,
            initialSettings: settings,
          )
        : DecisionLogPage(repository: repo);

    return MaterialApp(
      title: '盘后 · 决策日志 / 设置走查',
      debugShowCheckedModeBanner: false,
      theme: buildPaperTheme(),
      home: home,
    );
  }
}
