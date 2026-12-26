import 'package:drift/native.dart';
import 'package:flutter/material.dart';

import '../data/app_database.dart';
import '../data/demo_seed.dart';
import '../data/journal_repository.dart';
import '../features/today/all_records_page.dart';
import '../features/today/quick_record_sheet.dart';
import '../features/today/speech_transcriber.dart';
import '../features/today/today_models.dart';
import '../theme/tokens.dart';

/// 走查 / 截图入口（不参与正式打包）：
/// flutter run -t lib/preview/speech_ticker_preview.dart --dart-define=SCREEN=voice
/// flutter run -t lib/preview/speech_ticker_preview.dart --dart-define=SCREEN=ticker
/// 语音注入 fake（长按 → 松手 → 填字），ticker 页读内存库里的演示数据。
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const screen = String.fromEnvironment('SCREEN', defaultValue: 'voice');
  final db = AppDatabase(NativeDatabase.memory());
  final repo = JournalRepository(db);
  final now = DateTime.now();
  final midnight = DateTime(now.year, now.month, now.day);
  final seed = buildDemoSeed(midnight);
  await repo.loadOrSeedDay(midnight, seed: seed.today, history: seed.history);
  final recent = await repo.loadRecentTickers();
  runApp(
    SpeechTickerPreviewApp(
      screen: screen,
      recent: recent,
      days: await repo.loadAllNotes(),
      today: midnight,
    ),
  );
}

class SpeechTickerPreviewApp extends StatelessWidget {
  const SpeechTickerPreviewApp({
    super.key,
    required this.screen,
    required this.recent,
    required this.days,
    required this.today,
  });

  final String screen;
  final List<String> recent;
  final List<DayNotes> days;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final Widget home = screen == 'ticker'
        ? AllRecordsPage(days: days, today: today)
        : _VoiceHost(recent: recent, today: today);

    return MaterialApp(
      title: '盘后 · 语音 / 标的走查',
      debugShowCheckedModeBanner: false,
      theme: buildPaperTheme(),
      home: home,
    );
  }
}

/// 真机走查：首帧后自动弹出「记一笔」底部弹层（和正式 App 一致）
class _VoiceHost extends StatefulWidget {
  const _VoiceHost({required this.recent, required this.today});

  final List<String> recent;
  final DateTime today;

  @override
  State<_VoiceHost> createState() => _VoiceHostState();
}

class _VoiceHostState extends State<_VoiceHost> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        backgroundColor: Colors.transparent,
        barrierColor: const Color(0x99241F1A),
        builder: (_) => QuickRecordSheet(
          initialKind: NoteKind.thought,
          now: DateTime(
            widget.today.year,
            widget.today.month,
            widget.today.day,
            14,
            30,
          ),
          transcriber: FakeSpeechTranscriber(result: '想追，但忍住了'),
          recentTickers: widget.recent,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) => const Scaffold(body: SizedBox.expand());
}
