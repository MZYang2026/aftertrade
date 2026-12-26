import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/tokens.dart';
import '../../l10n/app_locale.dart';

/// 冷静呼吸的主色：情绪 5 档里的「冷静 · 雾蓝」
const _misBlue = Color(0xFF7E92B6);

/// 手痒记下后的「冷静 3 秒 + 真的下单了吗？」（PRD §2「手痒」的特殊处理）。
///
/// 推入一层全屏纸色页，分两步：
/// 1. 呼吸：圆环 3 秒走完一圈（前 1.5 秒吸气、后 1.5 秒呼气），可点「跳过呼吸」；
/// 2. 追问：「真的下单了吗？」→「没有，忍住了」/「下单了」/「先跳过」。
///
/// 返回回答：`true` 下单了 / `false` 没有（忍住了）/ `null` 先跳过或系统返回。
/// 由调用方把回答写进记录（[TodayNote.acted]）后再交给时间线。
Future<bool?> showCalmBreath(
  BuildContext context, {
  Duration duration = CalmBreathPage.total,
}) {
  return Navigator.of(context).push<bool>(
    PageRouteBuilder<bool>(
      opaque: true,
      transitionDuration: const Duration(milliseconds: 280),
      reverseTransitionDuration: const Duration(milliseconds: 240),
      pageBuilder: (_, _, _) => CalmBreathPage(duration: duration),
      transitionsBuilder: (_, animation, _, child) =>
          FadeTransition(opacity: animation, child: child),
    ),
  );
}

enum _CalmStep { breathe, ask }

/// 全屏「冷静呼吸 → 真的下单了吗？」页
class CalmBreathPage extends StatefulWidget {
  const CalmBreathPage({super.key, this.duration = total});

  /// 呼吸时长（吸 + 呼各一半）；测试可缩短
  final Duration duration;

  static const total = Duration(seconds: 3);

  @override
  State<CalmBreathPage> createState() => _CalmBreathPageState();
}

class _CalmBreathPageState extends State<CalmBreathPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  _CalmStep _step = _CalmStep.breathe;
  bool _done = false;
  bool _exhaleCued = false;

  @override
  void initState() {
    super.initState();
    _ctrl
      ..addListener(_onTick)
      ..addStatusListener(_onStatus);
    HapticFeedback.lightImpact();
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl
      ..removeListener(_onTick)
      ..removeStatusListener(_onStatus)
      ..dispose();
    super.dispose();
  }

  void _onTick() {
    // 吸气转呼气时给一个很轻的触感提示
    if (!_exhaleCued && _ctrl.value >= .5) {
      _exhaleCued = true;
      HapticFeedback.selectionClick();
    }
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) _toAsk();
  }

  /// 呼吸走完或跳过 → 进入追问「真的下单了吗？」
  void _toAsk() {
    if (!mounted || _done || _step == _CalmStep.ask) return;
    if (_ctrl.isAnimating) _ctrl.stop();
    HapticFeedback.selectionClick();
    setState(() => _step = _CalmStep.ask);
  }

  /// 交回回答并收起：true 下单了 / false 没有 / null 先跳过
  void _answer(bool? acted) {
    if (_done) return;
    _done = true;
    if (acted == null) {
      HapticFeedback.selectionClick();
    } else {
      HapticFeedback.mediumImpact();
    }
    Navigator.of(context).pop(acted);
  }

  /// 呼吸圆：吸气 0 → 1.5 秒由小到大，呼气 1.5 → 3 秒由大到小
  static double _breathScale(double t) {
    final half = t < .5 ? t * 2 : (1 - t) * 2;
    return .74 + .26 * Curves.easeInOutSine.transform(half.clamp(0.0, 1.0));
  }

  int get _secondsLeft {
    final totalMs = widget.duration.inMilliseconds;
    if (totalMs <= 0) return 1;
    final left = ((1 - _ctrl.value) * totalMs / 1000).ceil();
    return left < 1 ? 1 : left;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Paper.paper,
      body: Stack(
        children: [
          // 很淡的雾蓝光晕，把注意力收在圆环上
          const Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment(0, -.1),
                    radius: .92,
                    colors: [Color(0x297E92B6), Paper.paper],
                    stops: [0, .62],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 340),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              layoutBuilder: (currentChild, previousChildren) => Stack(
                alignment: Alignment.center,
                children: [...previousChildren, ?currentChild],
              ),
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, .025),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              ),
              child: _step == _CalmStep.breathe ? _buildBreathe() : _buildAsk(),
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------ 第一步：呼吸

  Widget _buildBreathe() {
    return CustomScrollView(
      key: const ValueKey('calm-breath-page'),
      physics: const ClampingScrollPhysics(),
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(32, 16, 32, 16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  l10n('手痒 · 先冷静 3 秒'),
                  style: TextStyle(
                    fontSize: 11,
                    letterSpacing: 1.8,
                    color: Paper.ink3,
                  ),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: 216,
                  height: 216,
                  child: AnimatedBuilder(
                    animation: _ctrl,
                    builder: (context, _) {
                      final t = _ctrl.value;
                      final inhale = t < .5;
                      return CustomPaint(
                        painter: _BreathRingPainter(
                          progress: t,
                          scale: _breathScale(t),
                        ),
                        child: Center(
                          child: Semantics(
                            liveRegion: true,
                            label: inhale ? l10n('吸气') : l10n('呼气'),
                            child: ExcludeSemantics(
                              child: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 220),
                                switchInCurve: Curves.easeOut,
                                switchOutCurve: Curves.easeIn,
                                child: Text(
                                  inhale ? l10n('吸气') : l10n('呼气'),
                                  key: ValueKey(
                                    inhale ? 'calm-in' : 'calm-out',
                                  ),
                                  style: AppText.serif(
                                    28,
                                    height: 1.1,
                                    letterSpacing: 3,
                                    color: Paper.ink,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  l10n('让冲动和行动，隔 3 秒'),
                  style: AppText.serif(19, height: 1.35, letterSpacing: 1),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n('已经记下了，不用马上决定要不要动手'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.5,
                    color: Paper.muted,
                  ),
                ),
                const SizedBox(height: 8),
                AnimatedBuilder(
                  animation: _ctrl,
                  builder: (context, _) => Text(
                    l10n('还剩 {n} 秒', {'n': _secondsLeft}),
                    key: const ValueKey('calm-countdown'),
                    style: const TextStyle(
                      fontSize: 11,
                      letterSpacing: .5,
                      color: Paper.ink3,
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                Semantics(
                  button: true,
                  label: l10n('跳过冷静呼吸'),
                  child: GestureDetector(
                    key: const ValueKey('calm-skip'),
                    behavior: HitTestBehavior.opaque,
                    onTap: _toAsk,
                    child: Container(
                      constraints: const BoxConstraints(
                        minWidth: 208,
                        minHeight: 44,
                      ),
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(horizontal: 22),
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: const Color(0x33241F1A)),
                      ),
                      child: Text(
                        l10n('跳过呼吸'),
                        style: TextStyle(
                          fontSize: 13,
                          letterSpacing: 1,
                          color: Paper.sub,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ------------------------------------------------------------ 第二步：追问

  Widget _buildAsk() {
    return CustomScrollView(
      key: const ValueKey('calm-ask-page'),
      physics: const ClampingScrollPhysics(),
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(28, 16, 28, 16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n('手痒 · 最后一句'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    letterSpacing: 1.8,
                    color: Paper.ink3,
                  ),
                ),
                const SizedBox(height: 18),
                Center(
                  child: Container(
                    width: 64,
                    height: 64,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _misBlue.withValues(alpha: .14),
                      border: Border.all(
                        color: _misBlue.withValues(alpha: .45),
                        width: 1.4,
                      ),
                    ),
                    child: Text(
                      '？',
                      style: AppText.serif(
                        24,
                        height: 1.2,
                        color: const Color(0xFF5F7397),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  l10n('真的下单了吗？'),
                  textAlign: TextAlign.center,
                  style: AppText.serif(28, height: 1.3, letterSpacing: 1.5),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n('冲动是冲动，行动是行动 · 如实选就好'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.5,
                    color: Paper.muted,
                  ),
                ),
                const SizedBox(height: 24),
                _AnswerCard(
                  key: const ValueKey('ask-no'),
                  label: l10n('没有，忍住了'),
                  hint: l10n('只是手痒，没动手'),
                  background: const Color(0xFFDCE8E0),
                  foreground: const Color(0xFF3C7055),
                  onTap: () => _answer(false),
                ),
                const SizedBox(height: 10),
                _AnswerCard(
                  key: const ValueKey('ask-yes'),
                  label: l10n('下单了'),
                  hint: l10n('手痒没忍住，动手了'),
                  background: const Color(0xFFF1E1BE),
                  foreground: const Color(0xFF7A5A18),
                  onTap: () => _answer(true),
                ),
                const SizedBox(height: 8),
                Semantics(
                  button: true,
                  label: l10n('先跳过，不回答'),
                  child: GestureDetector(
                    key: const ValueKey('ask-skip'),
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _answer(null),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 44),
                      alignment: Alignment.center,
                      child: Text(
                        l10n('先跳过'),
                        style: TextStyle(
                          fontSize: 12.5,
                          letterSpacing: 1,
                          color: Paper.ink3,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// 追问的两个大按钮：主文案 + 一句小注
class _AnswerCard extends StatefulWidget {
  const _AnswerCard({
    super.key,
    required this.label,
    required this.hint,
    required this.background,
    required this.foreground,
    required this.onTap,
  });

  final String label;
  final String hint;
  final Color background;
  final Color foreground;
  final VoidCallback onTap;

  @override
  State<_AnswerCard> createState() => _AnswerCardState();
}

class _AnswerCardState extends State<_AnswerCard> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: widget.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _setPressed(true),
        onTapCancel: () => _setPressed(false),
        onTapUp: (_) {
          _setPressed(false);
          widget.onTap();
        },
        child: AnimatedScale(
          scale: _pressed ? .985 : 1,
          duration: const Duration(milliseconds: 90),
          curve: Curves.easeOut,
          child: Container(
            constraints: const BoxConstraints(minHeight: 58),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 9),
            decoration: BoxDecoration(
              color: widget.background,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.label,
                  style: TextStyle(
                    fontSize: 15.5,
                    height: 1.3,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1,
                    color: widget.foreground,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  widget.hint,
                  style: TextStyle(
                    fontSize: 11.5,
                    height: 1.3,
                    color: widget.foreground.withValues(alpha: .72),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 呼吸圆环：底环 + 随呼吸胀缩的柔光圆 + 3 秒进度弧
class _BreathRingPainter extends CustomPainter {
  const _BreathRingPainter({required this.progress, required this.scale});

  /// 0 → 1（整个呼吸时长）
  final double progress;

  /// 呼吸圆的胀缩倍数（0.74 → 1.0）
  final double scale;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - 3;

    // 底环
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = const Color(0x1F241F1A),
    );

    // 随呼吸胀缩的柔光圆
    final breathRadius = radius * scale;
    canvas.drawCircle(
      center,
      breathRadius,
      Paint()..color = _misBlue.withValues(alpha: .16),
    );
    canvas.drawCircle(
      center,
      breathRadius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = _misBlue.withValues(alpha: .5),
    );

    // 3 秒进度弧（从 12 点顺时针走满一圈）
    if (progress > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * progress.clamp(0.0, 1.0),
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 3
          ..color = _misBlue,
      );
    }
  }

  @override
  bool shouldRepaint(_BreathRingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.scale != scale;
}
