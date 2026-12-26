import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../features/review/cover_crop.dart';
import '../features/review/cover_crop_sheet.dart';
import '../features/review/review_models.dart';
import '../features/share/card_share_page.dart';
import '../features/today/today_models.dart';
import '../theme/pattern_assets.dart';
import '../theme/tokens.dart';

/// 仅用于截图 / 设计走查的入口（不参与正式打包）：
/// flutter run -t lib/preview/cover_share_preview.dart --dart-define=SCREEN=crop
/// flutter run -t lib/preview/cover_share_preview.dart --dart-define=SCREEN=share
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const screen = String.fromEnvironment('SCREEN', defaultValue: 'crop');
  final bytes = (await rootBundle.load(
    'assets/previews/demo_cover.png',
  )).buffer.asUint8List();
  const crop = CoverCrop(zoom: 1.4, cx: .56, cy: .5);

  if (screen == 'share') {
    final draft = ReviewDraft(
      mood: MoodPattern.restless,
      word: '忍',
      didRight: '没割，也没加',
      didWrong: '上午又想追高',
      discipline: Discipline.broken,
      brokenRule: '说好不补仓，又补了',
      tomorrow: '先等十分钟，再决定',
      score: 7,
      note: '群里都在喊抄底。我把软件关了，去倒了杯水。',
      coverBytes: bytes,
      coverCrop: crop,
    );
    final summary = draft.toSummary(
      records: 3,
      held: 2,
      coverPath: 'covers/preview.jpg',
    );
    runApp(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildPaperTheme(),
        home: CardSharePage(
          date: DateTime(2026, 12, 16),
          review: summary,
          cardNo: '0012',
          feel: FeelPattern.crash,
          coverBytes: bytes,
        ),
      ),
    );
    return;
  }

  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildPaperTheme(),
      home: _CropPreview(bytes: bytes),
    ),
  );
}

class _CropPreview extends StatefulWidget {
  const _CropPreview({required this.bytes});

  final Uint8List bytes;

  @override
  State<_CropPreview> createState() => _CropPreviewState();
}

class _CropPreviewState extends State<_CropPreview> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      showCoverCropSheet(
        context,
        bytes: widget.bytes,
        initialCrop: const CoverCrop(zoom: 1.5, cx: .56, cy: .5),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Paper.paper,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 26, 22, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '最后，\n再留点什么？',
                style: TextStyle(fontSize: 42, height: 1.22, color: Paper.ink),
              ),
              const SizedBox(height: 10),
              const Text(
                '打个分 · 贴段话 · 放张截图当封面 —— 都选填，不填也能封存',
                style: TextStyle(fontSize: 12.5, color: Paper.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
