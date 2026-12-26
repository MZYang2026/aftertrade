import 'package:flutter/material.dart';

import '../../theme/pattern_assets.dart';
import '../../theme/tokens.dart';
import '../../l10n/app_locale.dart';

/// 首启引导（PRD §14.1）：3 屏一句话 + 一个动效，第 4 屏直接落到
/// 「今天，什么感觉？」选情绪，选完进今日页，不等用户"去记录"。
///
/// 返回第 4 屏选中的情绪；跳过 / 中途退出返回 null。
/// 选中情绪只暂存，不写 `day_log.mood`，不会提前把当天算作「已复盘」。
Future<MoodPattern?> showOnboarding(
  BuildContext context, {
  bool reduceMotion = false,
  int initialPage = 0,
}) {
  return Navigator.of(context).push<MoodPattern>(
    PageRouteBuilder<MoodPattern>(
      transitionDuration: const Duration(milliseconds: 320),
      reverseTransitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (_, _, _) =>
          OnboardingPage(reduceMotion: reduceMotion, initialPage: initialPage),
      transitionsBuilder: (_, animation, _, child) => FadeTransition(
        opacity: animation.drive(CurveTween(curve: Curves.easeOutCubic)),
        child: child,
      ),
    ),
  );
}

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({
    super.key,
    this.reduceMotion = false,
    this.initialPage = 0,
  });

  final bool reduceMotion;
  final int initialPage;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  static final _steps = [
    (
      title: l10n('手痒的时候，\n先记一笔。'),
      caption: l10n('不用写完整，也不用评判自己。\n三秒呼吸，问一句「真的下单了吗？」'),
      action: l10n('继续'),
    ),
    (
      title: l10n('收盘后，\n五分钟把今天合上。'),
      caption: l10n('几个问题，一张盘后卡。\n只记情绪和纪律，不记盈亏。'),
      action: l10n('继续'),
    ),
    (
      title: l10n('不记盈亏，\n只记自己。'),
      caption: l10n('没有行情、没有账号、没有上传。\n所有数据只留在这台设备上。'),
      action: l10n('选个感觉'),
    ),
  ];

  late final PageController _pager;
  late int _page;
  MoodPattern? _mood;

  @override
  void initState() {
    super.initState();
    _page = widget.initialPage;
    _pager = PageController(initialPage: widget.initialPage);
  }

  @override
  void dispose() {
    _pager.dispose();
    super.dispose();
  }

  void _goTo(int page) {
    _pager.animateToPage(
      page,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  void _next() {
    if (_page < 3) _goTo(_page + 1);
  }

  void _finish() {
    Navigator.of(context).pop(_mood);
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      key: const ValueKey('onboarding-page'),
      backgroundColor: Paper.paper,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 0),
              child: Row(
                children: [
                  Text(
                    l10n('盘后'),
                    style: AppText.serif(14, letterSpacing: 2),
                  ),
                  const Spacer(),
                  TextButton(
                    key: const ValueKey('onboarding-skip'),
                    onPressed: _page < 3 ? () => _goTo(3) : _finish,
                    child: Text(
                      _page < 3 ? l10n('跳过') : l10n('先看看'),
                      style: const TextStyle(fontSize: 12.5, color: Paper.ink3),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pager,
                onPageChanged: (i) => setState(() => _page = i),
                children: [
                  for (var i = 0; i < _steps.length; i++)
                    _IntroStep(
                      step: _steps[i],
                      index: i,
                      reduceMotion: widget.reduceMotion,
                      onNext: _next,
                    ),
                  _MoodStep(
                    selected: _mood,
                    reduceMotion: widget.reduceMotion,
                    onSelect: (mood) => setState(() => _mood = mood),
                    onEnter: _finish,
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(22, 4, 22, bottom + 22),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < 4; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: _page == i ? 18 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: _page == i ? Paper.ink : Paper.outlineStrong,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IntroStep extends StatelessWidget {
  const _IntroStep({
    required this.step,
    required this.index,
    required this.reduceMotion,
    required this.onNext,
  });

  final ({String title, String caption, String action}) step;
  final int index;
  final bool reduceMotion;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 16, 28, 12),
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: switch (index) {
                0 => _BreathOrb(reduceMotion: reduceMotion),
                1 => _SealCard(reduceMotion: reduceMotion),
                _ => _MoodRibbon(reduceMotion: reduceMotion),
              },
            ),
          ),
          const SizedBox(height: 18),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              step.title,
              style: AppText.serif(30, height: 1.38, letterSpacing: 1),
            ),
          ),
          const SizedBox(height: 14),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              step.caption,
              style: const TextStyle(
                fontSize: 13.5,
                height: 1.7,
                color: Paper.sub,
              ),
            ),
          ),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: FilledButton(
              key: const ValueKey('onboarding-next'),
              style: FilledButton.styleFrom(
                backgroundColor: Paper.ink,
                foregroundColor: Paper.paper,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onPressed: onNext,
              child: Text(
                step.action,
                style: const TextStyle(fontSize: 14.5, letterSpacing: 1),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MoodStep extends StatelessWidget {
  const _MoodStep({
    required this.selected,
    required this.reduceMotion,
    required this.onSelect,
    required this.onEnter,
  });

  final MoodPattern? selected;
  final bool reduceMotion;
  final ValueChanged<MoodPattern> onSelect;
  final VoidCallback onEnter;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        // 选中态 PatternMedallion 外圈多 12px（padding 4×2 + border 2×2），预留出来避免窄屏溢出
        final cell = (width - 56 - 4 * 10) / 5;
        final medallion = (cell - 12).clamp(32.0, 52.0);
        return Padding(
          padding: const EdgeInsets.fromLTRB(28, 16, 28, 12),
          child: Column(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      l10n('今天，什么感觉？'),
                      textAlign: TextAlign.center,
                      style: AppText.serif(30, height: 1.4, letterSpacing: 1),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n('选一个，收盘后复盘时会带着它'),
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: Paper.sub),
                    ),
                    const SizedBox(height: 36),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (final mood in MoodPattern.values) ...[
                          GestureDetector(
                            key: ValueKey('onboarding-mood-${mood.index}'),
                            behavior: HitTestBehavior.opaque,
                            onTap: () => onSelect(mood),
                            child: SizedBox(
                              width: cell,
                              child: Column(
                                children: [
                                  PatternMedallion(
                                    asset: mood.asset,
                                    size: medallion,
                                    selected: selected == mood,
                                  ),
                                  const SizedBox(height: 9),
                                  Text(
                                    mood.label,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: selected == mood
                                          ? Paper.ink
                                          : Paper.ink3,
                                      fontWeight: selected == mood
                                          ? FontWeight.w600
                                          : FontWeight.w400,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (mood != MoodPattern.values.last)
                            const SizedBox(width: 10),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton(
                  key: const ValueKey('onboarding-enter'),
                  style: FilledButton.styleFrom(
                    backgroundColor: selected == null ? Paper.pill : Paper.ink,
                    foregroundColor: selected == null
                        ? Paper.ink3
                        : Paper.paper,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: selected == null ? null : onEnter,
                  child: Text(
                    l10n('带着这个感觉进去'),
                    style: TextStyle(fontSize: 14.5, letterSpacing: 1),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// 第 1 屏：3 秒冷静呼吸的缓慢圆环
class _BreathOrb extends StatefulWidget {
  const _BreathOrb({required this.reduceMotion});

  final bool reduceMotion;

  @override
  State<_BreathOrb> createState() => _BreathOrbState();
}

class _BreathOrbState extends State<_BreathOrb>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  )..repeat(reverse: true);

  @override
  void initState() {
    super.initState();
    if (widget.reduceMotion) _ctrl.stop();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scale = widget.reduceMotion
        ? 1.0
        : _ctrl.drive(Tween(begin: .86, end: 1.06)).value;
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, _) => Transform.scale(
        scale: scale,
        child: Container(
          width: 176,
          height: 176,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Paper.card,
            border: Border.all(color: Paper.outline, width: 1.2),
          ),
          child: Center(
            child: Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Paper.amber.withValues(alpha: .22),
              ),
              child: Center(
                child: Text(
                  l10n('停一下'),
                  style: AppText.serif(15, letterSpacing: 2),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 第 2 屏：纸卡合拢、盖章
class _SealCard extends StatefulWidget {
  const _SealCard({required this.reduceMotion});

  final bool reduceMotion;

  @override
  State<_SealCard> createState() => _SealCardState();
}

class _SealCardState extends State<_SealCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  )..repeat(reverse: true);

  @override
  void initState() {
    super.initState();
    if (widget.reduceMotion) _ctrl.stop();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.reduceMotion ? 1.0 : _ctrl.value;
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, _) => Stack(
        alignment: Alignment.center,
        children: [
          Transform(
            transform: Matrix4.identity()
              ..setEntry(3, 2, .0015)
              ..rotateX((1 - t) * .25),
            alignment: Alignment.bottomCenter,
            child: Container(
              width: 146,
              height: 196,
              decoration: BoxDecoration(
                color: Paper.card,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Paper.outline),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x14241F1A),
                    blurRadius: 24,
                    offset: Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(width: 66, height: 1, color: Paper.outlineStrong),
                  const SizedBox(height: 14),
                  Text(
                    l10n('收盘'),
                    style: AppText.serif(19, letterSpacing: 4),
                  ),
                  const SizedBox(height: 10),
                  Container(width: 38, height: 1, color: Paper.outline),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 24,
            child: Opacity(
              opacity: t,
              child: Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Paper.ink.withValues(alpha: .88),
                ),
                child: Center(
                  child: Text(
                    l10n('封'),
                    style: AppText.serif(20, color: Paper.paper),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 第 3 屏：五档情绪色带轻轻浮动
class _MoodRibbon extends StatefulWidget {
  const _MoodRibbon({required this.reduceMotion});

  final bool reduceMotion;

  @override
  State<_MoodRibbon> createState() => _MoodRibbonState();
}

class _MoodRibbonState extends State<_MoodRibbon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  )..repeat(reverse: true);

  @override
  void initState() {
    super.initState();
    if (widget.reduceMotion) _ctrl.stop();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, _) => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < MoodPattern.values.length; i++) ...[
            Transform.translate(
              offset: Offset(
                widget.reduceMotion
                    ? 0
                    : (_ctrl.value - .5) * (i.isEven ? 14 : -14),
                0,
              ),
              child: Container(
                width: 168 + i * 6.0,
                height: 14,
                decoration: BoxDecoration(
                  color: MoodPattern.values[i].color,
                  borderRadius: BorderRadius.circular(7),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}
