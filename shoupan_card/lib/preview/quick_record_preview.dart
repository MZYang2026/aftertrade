import 'package:flutter/material.dart';

import '../features/today/quick_record_sheet.dart';
import '../features/today/today_controller.dart';
import '../features/today/today_models.dart';
import '../features/today/today_page.dart';
import '../theme/pattern_assets.dart';
import '../theme/tokens.dart';

/// 走查入口：今日页（盘中）+ 自动打开「记一笔」快速记录弹层。
///
/// `flutter run -t lib/preview/quick_record_preview.dart`
void main() => runApp(const QuickRecordPreviewApp());

class QuickRecordPreviewApp extends StatelessWidget {
  const QuickRecordPreviewApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '盘后 · 快速记录走查',
      debugShowCheckedModeBanner: false,
      theme: buildPaperTheme(),
      home: const _QuickRecordPreviewHost(),
    );
  }
}

class _QuickRecordPreviewHost extends StatefulWidget {
  const _QuickRecordPreviewHost();

  @override
  State<_QuickRecordPreviewHost> createState() =>
      _QuickRecordPreviewHostState();
}

class _QuickRecordPreviewHostState extends State<_QuickRecordPreviewHost> {
  final TodayController _controller = TodayController(
    date: DateTime(2026, 12, 16),
    phase: TodayPhase.intraday,
  );
  var _opened = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Builder(
      builder: (context) {
        if (!_opened) {
          _opened = true;
          WidgetsBinding.instance.addPostFrameCallback((_) async {
            await showQuickRecordSheet(
              context,
              initialKind: NoteKind.urge,
              initialMood: MoodPattern.restless,
              now: DateTime(2026, 12, 16, 14, 37),
            );
          });
        }
        return TodayPage(controller: _controller, onLongPressDate: () {});
      },
    );
  }
}
