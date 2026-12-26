import 'package:flutter/material.dart';

import '../features/today/note_detail_sheet.dart';
import '../features/today/today_controller.dart';
import '../features/today/today_models.dart';
import '../features/today/today_page.dart';
import '../theme/pattern_assets.dart';
import '../theme/tokens.dart';

/// 走查 / 截图入口（不参与正式打包）：
/// flutter run -t lib/preview/note_detail_preview.dart
/// flutter run -t lib/preview/note_detail_preview.dart --dart-define=SCREEN=delete
///
/// `SCREEN=sheet`（默认）在今日页时间线上循环打开「这一笔」详情（第一条手痒已答
/// 「没有，忍住了」）；`SCREEN=delete` 循环打开删除确认弹窗，方便在模拟器截帧。
void main() {
  const screen = String.fromEnvironment('SCREEN', defaultValue: 'sheet');
  runApp(NoteDetailPreviewApp(screen: screen));
}

class NoteDetailPreviewApp extends StatelessWidget {
  const NoteDetailPreviewApp({super.key, this.screen = 'sheet'});

  final String screen;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '盘后 · 这一笔走查',
      debugShowCheckedModeBanner: false,
      theme: buildPaperTheme(),
      home: _NoteDetailPreviewHost(screen: screen),
    );
  }
}

class _NoteDetailPreviewHost extends StatefulWidget {
  const _NoteDetailPreviewHost({required this.screen});

  final String screen;

  @override
  State<_NoteDetailPreviewHost> createState() => _NoteDetailPreviewHostState();
}

class _NoteDetailPreviewHostState extends State<_NoteDetailPreviewHost> {
  final TodayController _controller = TodayController(
    date: DateTime.now(),
    phase: TodayPhase.intraday,
    notes: const [
      TodayNote(
        time: '09:47',
        kind: NoteKind.urge,
        text: '想追一下，但没动',
        mood: MoodPattern.restless,
        tags: ['追高', 'FOMO'],
        acted: false,
      ),
      TodayNote(
        time: '10:52',
        kind: NoteKind.hold,
        text: '把软件关了，去倒了杯水',
        tags: ['按计划'],
      ),
      TodayNote(time: '13:31', kind: NoteKind.thought, text: '跌成这样，是不是该抄底？'),
    ],
  );
  bool _started = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => _loop());
  }

  Future<void> _loop() async {
    while (true) {
      if (!mounted) return;
      if (widget.screen == 'delete') {
        await confirmDeleteNote(context);
      } else {
        await showNoteDetailSheet(context, note: _controller.notes.first);
      }
      await Future<void>.delayed(const Duration(milliseconds: 900));
    }
  }

  @override
  Widget build(BuildContext context) {
    return TodayPage(
      controller: _controller,
      onQuickRecord: () {},
      onAddNote: (_) {},
      onTapNote: (_) {},
    );
  }
}
