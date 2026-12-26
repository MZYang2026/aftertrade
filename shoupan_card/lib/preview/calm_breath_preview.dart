import 'package:flutter/material.dart';

import '../features/today/calm_breath.dart';
import '../theme/tokens.dart';

/// 走查 / 截图入口（不参与正式打包）：
/// flutter run -t lib/preview/calm_breath_preview.dart
///
/// 先走 3 秒呼吸页（吸气 / 呼气），走完自动切到「真的下单了吗？」追问页并停在那里
/// （没人点回答），方便在模拟器上分别截到呼吸和追问两屏。
void main() => runApp(const CalmBreathPreviewApp());

class CalmBreathPreviewApp extends StatelessWidget {
  const CalmBreathPreviewApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '盘后 · 冷静呼吸走查',
      debugShowCheckedModeBanner: false,
      theme: buildPaperTheme(),
      home: const _CalmBreathPreviewHost(),
    );
  }
}

class _CalmBreathPreviewHost extends StatefulWidget {
  const _CalmBreathPreviewHost();

  @override
  State<_CalmBreathPreviewHost> createState() => _CalmBreathPreviewHostState();
}

class _CalmBreathPreviewHostState extends State<_CalmBreathPreviewHost> {
  bool _started = false;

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
      await showCalmBreath(context);
      await Future<void>.delayed(const Duration(milliseconds: 900));
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(backgroundColor: Paper.paper);
  }
}
