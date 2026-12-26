import 'package:drift/native.dart';
import 'package:flutter/material.dart';

import '../data/app_database.dart';
import '../data/demo_seed.dart';
import '../data/journal_repository.dart';
import '../features/today/all_records_page.dart';
import '../features/today/tag_manager_page.dart';
import '../features/today/today_models.dart';
import '../theme/tokens.dart';

/// 走查 / 截图入口（不参与正式打包）：
/// flutter run -t lib/preview/tag_manager_preview.dart --dart-define=SCREEN=tags
/// flutter run -t lib/preview/tag_manager_preview.dart --dart-define=SCREEN=mood
/// 用内存库播一份演示数据，标签管理页 / 时间线都读到真实数据。
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const screen = String.fromEnvironment('SCREEN', defaultValue: 'tags');
  final db = AppDatabase(NativeDatabase.memory());
  final repo = JournalRepository(db);
  final now = DateTime.now();
  final midnight = DateTime(now.year, now.month, now.day);
  final seed = buildDemoSeed(midnight);
  await repo.loadOrSeedDay(midnight, seed: seed.today, history: seed.history);
  runApp(TagManagerPreviewApp(screen: screen, repo: repo, today: midnight));
}

class TagManagerPreviewApp extends StatelessWidget {
  const TagManagerPreviewApp({
    super.key,
    required this.screen,
    required this.repo,
    required this.today,
  });

  final String screen;
  final JournalRepository repo;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final Widget home = screen == 'mood'
        ? FutureBuilder<List<DayNotes>>(
            future: repo.loadAllNotes(),
            builder: (context, snap) {
              if (!snap.hasData) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }
              return AllRecordsPage(days: snap.data!, today: today);
            },
          )
        : TagManagerPage(repository: repo);

    return MaterialApp(
      title: '盘后 · 标签 / 情绪走查',
      debugShowCheckedModeBanner: false,
      theme: buildPaperTheme(),
      home: home,
    );
  }
}
