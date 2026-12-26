import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/pattern_assets.dart';
import '../../theme/tokens.dart';
import '../../utils/dates.dart';
import '../today/today_models.dart';
import 'cover_crop.dart';
import 'cover_image.dart';
import 'review_models.dart';
import '../../l10n/app_locale.dart';

/// 情绪 5 档选择（第 1 问）：图案圆 + 选中「纸色留白 + 墨色」双环
///
/// 环占用 6px 透明留白，选中只浮现圆环、不推动 5 个选项的位置；
/// 宽度按屏宽自适应（360 小屏缩到 ~51px，390 起为 56px）。
class MoodSelector extends StatelessWidget {
  const MoodSelector({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final MoodPattern? selected;
  final ValueChanged<MoodPattern> onSelected;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = ((constraints.maxWidth / 5) - 13).clamp(44.0, 56.0);
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final mood in MoodPattern.values)
              _MoodOption(
                mood: mood,
                size: size,
                selected: selected == mood,
                onTap: () {
                  HapticFeedback.selectionClick();
                  onSelected(mood);
                },
              ),
          ],
        );
      },
    );
  }
}

class _MoodOption extends StatelessWidget {
  const _MoodOption({
    required this.mood,
    required this.size,
    required this.selected,
    required this.onTap,
  });

  final MoodPattern mood;
  final double size;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: l10n('情绪 {mood}', {'mood': mood.label}),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: size + 12,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedScale(
                scale: selected ? 1.04 : 1,
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutBack,
                child: SizedBox(
                  width: size + 12,
                  height: size + 12,
                  child: Center(
                    child: selected
                        ? PatternMedallion(
                            asset: mood.asset,
                            size: size,
                            selected: true,
                          )
                        : Padding(
                            padding: const EdgeInsets.all(6),
                            child: PatternMedallion(
                              asset: mood.asset,
                              size: size,
                              opacity: .9,
                            ),
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 180),
                style: TextStyle(
                  fontSize: 11.5,
                  height: 1.2,
                  letterSpacing: .5,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  color: selected ? Paper.ink : Paper.muted,
                ),
                child: Text(mood.label),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 第 1 问回显今日体感（只读：体感在今日页顶部那条上改）
class FeelEcho extends StatelessWidget {
  const FeelEcho({super.key, required this.feel});

  final FeelPattern feel;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Paper.line),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n('今日体感'),
              style: TextStyle(
                fontSize: 11.5,
                color: Paper.muted,
                letterSpacing: .5,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              feel.label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: feel.tintFg,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              l10n('· 回今日页可改'),
              style: TextStyle(fontSize: 10.5, color: Paper.ink3),
            ),
          ],
        ),
      ),
    );
  }
}

/// 第 1 问「给今天一个词」：6 个单字预设 + 自定义（最多 4 字）
class WordPicker extends StatefulWidget {
  const WordPicker({super.key, required this.word, required this.onChanged});

  final String word;
  final ValueChanged<String> onChanged;

  @override
  State<WordPicker> createState() => _WordPickerState();
}

class _WordPickerState extends State<WordPicker> {
  late bool _customOpen = ReviewDraft.isCustomWord(widget.word);
  late final TextEditingController _ctrl = TextEditingController(
    text: ReviewDraft.isCustomWord(widget.word) ? widget.word.trim() : '',
  );
  final FocusNode _focus = FocusNode();

  @override
  void dispose() {
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _tapPreset(String preset) {
    HapticFeedback.selectionClick();
    _focus.unfocus();
    final next = widget.word.trim() == preset ? '' : preset;
    setState(() => _customOpen = false);
    widget.onChanged(next);
  }

  void _tapCustom() {
    HapticFeedback.selectionClick();
    if (_customOpen) {
      _focus.unfocus();
      final clearing = ReviewDraft.isCustomWord(widget.word);
      setState(() => _customOpen = false);
      if (clearing) {
        _ctrl.clear();
        widget.onChanged('');
      }
      return;
    }
    setState(() => _customOpen = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _customOpen) _focus.requestFocus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final current = widget.word.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final preset in ReviewDraft.wordPresets)
              WordChip(
                label: preset,
                selected: current == preset,
                onTap: () => _tapPreset(preset),
              ),
            WordChip(
              label: '＋',
              selected: _customOpen,
              addStyle: true,
              semanticLabel: l10n('自定义一个词'),
              onTap: _tapCustom,
            ),
          ],
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topLeft,
          child: _customOpen
              ? Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Container(
                    height: 46,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: Paper.card,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: Paper.outline),
                    ),
                    child: Center(
                      child: TextField(
                        key: const ValueKey('review-word-custom'),
                        controller: _ctrl,
                        focusNode: _focus,
                        maxLength: 4,
                        textInputAction: TextInputAction.done,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Paper.ink,
                          height: 1.3,
                        ),
                        decoration: InputDecoration(
                          isCollapsed: true,
                          border: InputBorder.none,
                          hintText: l10n('自定义一个词（最多 4 个字）'),
                          hintStyle: TextStyle(fontSize: 13, color: Paper.ink3),
                        ),
                        buildCounter:
                            (
                              context, {
                              required currentLength,
                              required isFocused,
                              maxLength,
                            }) => null,
                        onChanged: (v) {
                          setState(() {});
                          widget.onChanged(v.trim());
                        },
                        onSubmitted: (_) => _focus.unfocus(),
                      ),
                    ),
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}

/// 「给今天一个词」的胶囊 chip
class WordChip extends StatelessWidget {
  const WordChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.addStyle = false,
    this.semanticLabel,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  /// 自定义「＋」样式：更细的描边、更浅的字
  final bool addStyle;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final on = selected && !addStyle;
    return Semantics(
      button: true,
      selected: selected,
      label: semanticLabel ?? l10n('词 {label}', {'label': label}),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          height: 36,
          constraints: const BoxConstraints(minWidth: 40),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: on
                ? Paper.ink
                : addStyle && selected
                ? Paper.pill
                : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: on
                  ? Paper.ink
                  : addStyle
                  ? Paper.outline
                  : Paper.outlineStrong,
            ),
          ),
          child: Center(
            widthFactor: 1,
            child: Text(
              label,
              style: TextStyle(
                fontSize: addStyle ? 15 : 13,
                height: 1.1,
                fontWeight: on ? FontWeight.w600 : FontWeight.w500,
                color: on
                    ? Paper.paper
                    : addStyle
                    ? Paper.ink2
                    : Paper.sub,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 圆角回答框（第 2 问两行 / 第 3 问「破了哪一条」）
///
/// 获得焦点时描边变墨色，counter 隐藏，按 [maxLength] 限字。
class AnswerCard extends StatefulWidget {
  const AnswerCard({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    required this.onChanged,
    required this.maxLength,
    this.fieldKey,
    this.caption,
    this.dotColor,
    this.textInputAction,
  });

  final String label;
  final String? caption;
  final Color? dotColor;
  final String hint;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final int maxLength;
  final Key? fieldKey;
  final TextInputAction? textInputAction;

  @override
  State<AnswerCard> createState() => _AnswerCardState();
}

class _AnswerCardState extends State<AnswerCard> {
  late final FocusNode _focus = FocusNode()..addListener(_onFocus);

  void _onFocus() => setState(() {});

  @override
  void dispose() {
    _focus
      ..removeListener(_onFocus)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final focused = _focus.hasFocus;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      padding: const EdgeInsets.fromLTRB(15, 13, 15, 14),
      decoration: BoxDecoration(
        color: Paper.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: focused ? Paper.ink : Paper.hairline,
          width: focused ? 1.4 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (widget.dotColor != null) ...[
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.dotColor,
                  ),
                ),
                const SizedBox(width: 7),
              ],
              Expanded(
                child: Text(
                  widget.label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: .8,
                    color: Paper.ink,
                    height: 1.2,
                  ),
                ),
              ),
              if (widget.caption != null)
                Text(
                  widget.caption!,
                  style: const TextStyle(fontSize: 10.5, color: Paper.ink3),
                ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            key: widget.fieldKey,
            controller: widget.controller,
            focusNode: _focus,
            maxLength: widget.maxLength,
            textInputAction: widget.textInputAction ?? TextInputAction.done,
            style: const TextStyle(
              fontSize: 14.5,
              color: Paper.ink,
              height: 1.45,
            ),
            decoration: InputDecoration(
              isCollapsed: true,
              border: InputBorder.none,
              hintText: widget.hint,
              hintStyle: const TextStyle(fontSize: 13.5, color: Paper.ink3),
            ),
            buildCounter:
                (
                  context, {
                  required currentLength,
                  required isFocused,
                  maxLength,
                }) => null,
            onChanged: widget.onChanged,
            onEditingComplete: () {
              if (widget.textInputAction == TextInputAction.next) {
                _focus.nextFocus();
              } else {
                _focus.unfocus();
              }
            },
          ),
        ],
      ),
    );
  }
}

/// 第 3 问「按计划走了吗」：守住了 / 一半 / 破了，三张大卡片单选
class DisciplineSelector extends StatelessWidget {
  const DisciplineSelector({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final Discipline? selected;
  final ValueChanged<Discipline> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < Discipline.values.length; i++)
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : 10),
            child: _DisciplineCard(
              discipline: Discipline.values[i],
              selected: selected == Discipline.values[i],
              onTap: () {
                HapticFeedback.selectionClick();
                onChanged(Discipline.values[i]);
              },
            ),
          ),
      ],
    );
  }
}

class _DisciplineCard extends StatelessWidget {
  const _DisciplineCard({
    required this.discipline,
    required this.selected,
    required this.onTap,
  });

  final Discipline discipline;
  final bool selected;
  final VoidCallback onTap;

  IconData get _icon => switch (discipline) {
    Discipline.kept => Icons.check_rounded,
    Discipline.half => Icons.remove_rounded,
    Discipline.broken => Icons.close_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final on = selected;
    return Semantics(
      button: true,
      selected: on,
      label: discipline.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
          decoration: BoxDecoration(
            color: on ? Paper.dark : Paper.card,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: on ? Paper.dark : Paper.hairline,
              width: 1.2,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: on ? Paper.paper.withValues(alpha: .12) : Paper.pill,
                ),
                child: Icon(
                  _icon,
                  size: 16,
                  color: on ? Paper.paper : Paper.ink2,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      discipline.label,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                        height: 1.2,
                        color: on ? Paper.paper : Paper.ink,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      discipline.caption,
                      style: TextStyle(
                        fontSize: 11,
                        height: 1.25,
                        color: on
                            ? Paper.paper.withValues(alpha: .58)
                            : Paper.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: on ? Paper.amber : Colors.transparent,
                  border: Border.all(
                    color: on ? Paper.amber : Paper.outlineStrong,
                    width: 1.2,
                  ),
                ),
                child: on
                    ? const Icon(
                        Icons.check_rounded,
                        size: 13,
                        color: Paper.dark,
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 第 4 问顶部的「今天已选」回显：情绪图案小圆 + 一行字
class ReviewRecap extends StatelessWidget {
  const ReviewRecap({super.key, required this.draft});

  final ReviewDraft draft;

  @override
  Widget build(BuildContext context) {
    final mood = draft.mood;
    final parts = <String>[
      if (draft.word.trim().isNotEmpty) draft.word.trim(),
      if (draft.isLossDay && draft.lossInPlan != null)
        draft.lossInPlan! ? l10n('计划内') : l10n('计划外'),
      if (!draft.isLossDay && draft.discipline != null) draft.discipline!.label,
    ];
    return Row(
      children: [
        if (mood != null) ...[
          PatternMedallion(asset: mood.asset, size: 26),
          const SizedBox(width: 8),
        ],
        Expanded(
          child: Text(
            mood == null
                ? l10n('回第 1 问选个感觉')
                : [l10n('今天：{mood}', {'mood': mood.label}), ...parts].join(' · '),
            style: TextStyle(
              fontSize: 11.5,
              height: 1.3,
              letterSpacing: .5,
              color: mood == null ? Paper.ink3 : Paper.ink2,
            ),
          ),
        ),
      ],
    );
  }
}

/// 向导底部主按钮（52 高药丸；未选情绪的第 1 问为禁用态）
class WizardCta extends StatefulWidget {
  const WizardCta({
    super.key,
    required this.label,
    required this.onTap,
    this.enabled = true,
  });

  final String label;
  final bool enabled;
  final VoidCallback onTap;

  @override
  State<WizardCta> createState() => _WizardCtaState();
}

class _WizardCtaState extends State<WizardCta> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.enabled;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: enabled ? (_) => _setPressed(true) : null,
      onTapCancel: () => _setPressed(false),
      onTapUp: enabled
          ? (_) {
              _setPressed(false);
              widget.onTap();
            }
          : null,
      child: AnimatedScale(
        scale: _pressed ? .985 : 1,
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 52,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: enabled ? Paper.dark : const Color(0xFFE7E0D2),
            borderRadius: BorderRadius.circular(26),
          ),
          child: Text(
            widget.label,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              letterSpacing: 2,
              color: enabled ? Paper.paper : Color(0xFF9E9585),
            ),
          ),
        ),
      ),
    );
  }
}

/// 封存印章（圆章 + 当天情绪底色，旋转盖下）
class StampSeal extends StatelessWidget {
  const StampSeal({
    super.key,
    required this.date,
    required this.mood,
    this.size = 180,
  });

  final DateTime date;
  final MoodPattern mood;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * .035),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: mood.color.withValues(alpha: .16),
        border: Border.all(color: Paper.ink, width: size * .018),
      ),
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: Paper.ink.withValues(alpha: .5),
            width: size * .006,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              l10n('封存'),
              style: AppText.serif(
                size * .25,
                letterSpacing: size * .045,
                height: 1.15,
              ),
            ),
            SizedBox(height: size * .035),
            Container(
              width: size * .34,
              height: 1,
              color: Paper.ink.withValues(alpha: .35),
            ),
            SizedBox(height: size * .04),
            Text(
              '${shortDate(date)} · ${mood.label}',
              style: TextStyle(
                fontSize: size * .062,
                letterSpacing: 2,
                color: Paper.ink2,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 盖章封存动效：纸色蒙层合上 → 印章从大到小盖落 → 「正在生成盘后卡」
///
/// 全程由一个 900ms 的 AnimationController 驱动（无延迟 Timer），
/// 结束（completed）时回调 [onCompleted]，由页面负责 pop 回传草稿。
class StampOverlay extends StatefulWidget {
  const StampOverlay({
    super.key,
    required this.date,
    required this.mood,
    required this.onCompleted,
  });

  final DateTime date;
  final MoodPattern mood;
  final VoidCallback onCompleted;

  @override
  State<StampOverlay> createState() => _StampOverlayState();
}

class _StampOverlayState extends State<StampOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  bool _impactFired = false;

  @override
  void initState() {
    super.initState();
    _controller
      ..addListener(_onTick)
      ..addStatusListener(_onStatus)
      ..forward();
  }

  void _onTick() {
    if (_impactFired || _controller.value < .16) return;
    _impactFired = true;
    HapticFeedback.heavyImpact();
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) widget.onCompleted();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double _elapsed(double begin, double end, {Curve curve = Curves.easeOut}) {
    return Interval(begin, end, curve: curve).transform(_controller.value);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final backdrop = _elapsed(0, .45) * .94;
        final sealOpacity = _elapsed(0, .16);
        final scale = 1.7 - .7 * _elapsed(0, .45, curve: Curves.easeOutCubic);
        final angle = -.5 + .34 * _elapsed(0, .5, curve: Curves.easeOutCubic);
        final caption = _elapsed(.42, 1, curve: Curves.easeOut);
        return Container(
          color: Paper.paper.withValues(alpha: backdrop),
          alignment: Alignment.center,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Opacity(
                opacity: sealOpacity,
                child: Transform.rotate(
                  angle: angle,
                  child: Transform.scale(
                    scale: scale,
                    child: StampSeal(date: widget.date, mood: widget.mood),
                  ),
                ),
              ),
              const SizedBox(height: 30),
              Opacity(
                opacity: caption,
                child: Text(
                  l10n('正在生成今天的盘后卡'),
                  style: TextStyle(
                    fontSize: 12,
                    letterSpacing: 2,
                    color: Paper.ink2,
                  ),
                ),
              ),
              const SizedBox(height: 15),
            ],
          ),
        );
      },
    );
  }
}

// ------------------------------------------------------------ 第 5 问（选填）

const TextStyle _sectionLabel = TextStyle(
  fontSize: 12,
  fontWeight: FontWeight.w600,
  letterSpacing: .8,
  color: Paper.ink,
  height: 1.2,
);

/// 第 5 问：给今天打个分（1–10，选填）
///
/// 10 格刻度条 + 大号宋体数字；点一格选中，再点同一格取消。
/// 填入的刻度用当天情绪色，与卡面主题呼应。
class ScorePicker extends StatelessWidget {
  const ScorePicker({
    super.key,
    required this.score,
    required this.onChanged,
    this.accent = Paper.ink,
  });

  final int? score;
  final ValueChanged<int?> onChanged;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final current = score;
    final descriptor = current == null
        ? l10n('还没打分')
        : ReviewDraft.scoreLabels[current] ?? '';
    final filled = current ?? 0;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      decoration: BoxDecoration(
        color: Paper.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Paper.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(l10n('给今天打个分'), style: _sectionLabel),
              const Spacer(),
              Text(
                current == null
                    ? l10n('选填 · 1–10')
                    : l10n('再点一下取消'),
                style: const TextStyle(fontSize: 10.5, color: Paper.ink3),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              SizedBox(
                height: 52,
                child: Text(
                  current?.toString() ?? '—',
                  style: AppText.serif(
                    46,
                    height: 1,
                    color: current == null ? Paper.outlineStrong : Paper.ink,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  '/ 10',
                  style: AppText.mono(12, color: Paper.ink3, letterSpacing: .5),
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  child: Text(
                    descriptor,
                    key: ValueKey(current),
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.2,
                      letterSpacing: 1,
                      fontWeight: current == null
                          ? FontWeight.w400
                          : FontWeight.w500,
                      color: current == null ? Paper.ink3 : Paper.ink2,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              for (var i = ReviewDraft.minScore; i <= ReviewDraft.maxScore; i++)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: current == i,
                    label: l10n('打 {i} 分', {'i': i}),
                    child: GestureDetector(
                      key: ValueKey('review-score-$i'),
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        onChanged(current == i ? null : i);
                      },
                      child: SizedBox(
                        height: 32,
                        child: Center(
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            curve: Curves.easeOut,
                            height: i <= filled ? 24 : 16,
                            margin: const EdgeInsets.symmetric(horizontal: 2),
                            decoration: BoxDecoration(
                              color: i <= filled
                                  ? accent.withValues(
                                      alpha: i == current ? 1 : .5,
                                    )
                                  : Paper.pill,
                              borderRadius: BorderRadius.circular(5),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// 第 5 问：「贴一段话」（多行，选填，最多 80 字；带「粘贴」键）
class NoteCard extends StatefulWidget {
  const NoteCard({
    super.key,
    required this.controller,
    required this.onChanged,
    this.maxLength = ReviewDraft.noteMaxLength,
    this.fieldKey,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final int maxLength;
  final Key? fieldKey;

  @override
  State<NoteCard> createState() => _NoteCardState();
}

class _NoteCardState extends State<NoteCard> {
  late final FocusNode _focus = FocusNode()..addListener(_onFocus);
  String? _hint;

  void _onFocus() => setState(() {});

  @override
  void dispose() {
    _focus
      ..removeListener(_onFocus)
      ..dispose();
    super.dispose();
  }

  Future<void> _paste() async {
    HapticFeedback.selectionClick();
    String? raw;
    try {
      final data = await Clipboard.getData(Clipboard.kTextPlain);
      raw = data?.text;
    } catch (_) {
      raw = null;
    }
    if (!mounted) return;
    final text = (raw ?? '').replaceAll(RegExp(r'\s+'), ' ').trim();
    if (text.isEmpty) {
      setState(() => _hint = l10n('剪贴板里没有文字'));
      return;
    }
    final clipped = text.length > widget.maxLength
        ? text.substring(0, widget.maxLength)
        : text;
    widget.controller.value = TextEditingValue(
      text: clipped,
      selection: TextSelection.collapsed(offset: clipped.length),
    );
    setState(() => _hint = null);
    widget.onChanged(clipped);
  }

  @override
  Widget build(BuildContext context) {
    final focused = _focus.hasFocus;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      padding: const EdgeInsets.fromLTRB(15, 12, 15, 11),
      decoration: BoxDecoration(
        color: Paper.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: focused ? Paper.ink : Paper.hairline,
          width: focused ? 1.4 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(l10n('贴一段话'), style: _sectionLabel),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _hint ?? l10n('选填 · 最多 {n} 字', {'n': widget.maxLength}),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.5,
                    color: _hint != null ? const Color(0xFFC0553F) : Paper.ink3,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Semantics(
                button: true,
                label: l10n('粘贴剪贴板里的文字'),
                child: GestureDetector(
                  key: const ValueKey('review-note-paste'),
                  behavior: HitTestBehavior.opaque,
                  onTap: _paste,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Paper.pill,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.content_paste_rounded,
                          size: 12,
                          color: Paper.ink2,
                        ),
                        SizedBox(width: 4),
                        Text(
                          l10n('粘贴'),
                          style: TextStyle(
                            fontSize: 11,
                            height: 1.1,
                            fontWeight: FontWeight.w500,
                            color: Paper.ink2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            key: widget.fieldKey ?? const ValueKey('review-note'),
            controller: widget.controller,
            focusNode: _focus,
            minLines: 2,
            maxLines: 4,
            maxLength: widget.maxLength,
            style: const TextStyle(
              fontSize: 14.5,
              color: Paper.ink,
              height: 1.55,
            ),
            decoration: InputDecoration(
              isCollapsed: true,
              border: InputBorder.none,
              hintText: l10n('比如：今天看到的一段话、群里的一句提醒、留给自己的备注'),
              hintStyle: TextStyle(fontSize: 13.5, color: Paper.ink3),
            ),
            buildCounter:
                (
                  context, {
                  required currentLength,
                  required isFocused,
                  maxLength,
                }) => null,
            onChanged: (v) {
              if (_hint != null) setState(() => _hint = null);
              widget.onChanged(v);
            },
          ),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              '${widget.controller.text.length} / ${widget.maxLength}',
              style: AppText.mono(10.5, color: Paper.ink3),
            ),
          ),
        ],
      ),
    );
  }
}

/// 第 5 问：「放一张截图当封面」（选填）
///
/// 空态是虚线框（点一下打开相册）；有图后变成缩略图 + 「换一张 / 调整取景 / 移除」。
/// 缩略图与卡面用同一套取景（[CoverImageView] + [crop]）。
/// 选图失败（无权限、读不出来）时显示 [error]，不阻断流程。
class CoverPickerTile extends StatelessWidget {
  const CoverPickerTile({
    super.key,
    required this.cover,
    required this.onPick,
    required this.onRemove,
    this.crop = CoverCrop.initial,
    this.onAdjustCrop,
    this.picking = false,
    this.error,
  });

  final Uint8List? cover;
  final CoverCrop crop;

  /// 「调整取景」：打开裁切弹层（拖动 / 缩放）
  final VoidCallback? onAdjustCrop;
  final VoidCallback onPick;
  final VoidCallback onRemove;
  final bool picking;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final bytes = cover;
    if (bytes == null) return _empty(context);
    return Container(
      key: const ValueKey('review-cover-preview'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Paper.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Paper.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CoverImageView(
                bytes: bytes,
                crop: crop,
                width: 60,
                height: 80,
                borderRadius: BorderRadius.circular(12),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.check_circle_rounded,
                          size: 14,
                          color: Paper.green,
                        ),
                        SizedBox(width: 6),
                        Text(
                          l10n('封面已放好'),
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            letterSpacing: .5,
                            color: Paper.ink,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n('封存后会贴在盘后卡右上角，\n可以先调整取景，不想留了随时移除'),
                      style: TextStyle(
                        fontSize: 11.5,
                        color: Paper.muted,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        _MiniButton(
                          buttonKey: const ValueKey('review-cover-repick'),
                          label: l10n('换一张'),
                          onTap: picking ? null : onPick,
                        ),
                        if (onAdjustCrop != null)
                          _MiniButton(
                            buttonKey: const ValueKey('review-cover-crop'),
                            label: l10n('调整取景'),
                            icon: Icons.crop_rounded,
                            onTap: picking ? null : onAdjustCrop,
                          ),
                        _MiniButton(
                          buttonKey: const ValueKey('review-cover-remove'),
                          label: l10n('移除'),
                          onTap: onRemove,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                error!,
                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFFC0553F),
                  height: 1.4,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _empty(BuildContext context) {
    return Semantics(
      button: true,
      label: l10n('从相册选一张截图当封面'),
      child: GestureDetector(
        key: const ValueKey('review-cover-pick'),
        behavior: HitTestBehavior.opaque,
        onTap: picking ? null : onPick,
        child: CustomPaint(
          painter: _DashedRRectPainter(
            radius: 20,
            color: error != null
                ? const Color(0x99C0553F)
                : Paper.outlineStrong,
          ),
          child: SizedBox(
            height: 96,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Paper.pill,
                    ),
                    child: picking
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Paper.ink2,
                            ),
                          )
                        : const Icon(
                            Icons.add_photo_alternate_outlined,
                            size: 22,
                            color: Paper.ink2,
                          ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          picking
                              ? l10n('正在打开相册…')
                              : l10n('放一张截图当封面'),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            letterSpacing: .5,
                            color: Paper.ink,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          error ?? l10n('从相册选 · 贴在盘后卡右上角 · 不放也行'),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            height: 1.35,
                            color: error != null
                                ? const Color(0xFFC0553F)
                                : Paper.ink3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniButton extends StatelessWidget {
  const _MiniButton({
    required this.buttonKey,
    required this.label,
    required this.onTap,
    this.icon,
  });

  final Key buttonKey;
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    final color = enabled ? Paper.ink : Paper.ink3;
    return GestureDetector(
      key: buttonKey,
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Paper.outlineStrong),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 12, color: color),
              const SizedBox(width: 3),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                height: 1.1,
                fontWeight: FontWeight.w500,
                letterSpacing: .5,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 圆角虚线框（「放一张截图当封面」的空态）
class _DashedRRectPainter extends CustomPainter {
  const _DashedRRectPainter({required this.radius, required this.color});

  final double radius;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)),
      );
    const dash = 5.0;
    const gap = 4.0;
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = (distance + dash).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedRRectPainter oldDelegate) =>
      oldDelegate.radius != radius || oldDelegate.color != color;
}

/// 第 1 问的附加开关「今天亏了吗？」：只在体感为小跌 / 大跌时出现。
///
/// 纯主观二选一，不作盈亏记录；再点一次已选项可取消。
class LossToggle extends StatelessWidget {
  const LossToggle({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final bool? selected;
  final ValueChanged<bool?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n('今天亏了吗？'),
          key: ValueKey('review-loss-question'),
          style: TextStyle(fontSize: 11, color: Paper.ink3, letterSpacing: 1.5),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _LossChip(
                label: l10n('亏了'),
                key: const ValueKey('review-loss-yes'),
                selected: selected == true,
                onTap: () {
                  HapticFeedback.selectionClick();
                  onChanged(selected == true ? null : true);
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _LossChip(
                label: l10n('没亏'),
                key: const ValueKey('review-loss-no'),
                selected: selected == false,
                onTap: () {
                  HapticFeedback.selectionClick();
                  onChanged(selected == false ? null : false);
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
        Text(
          l10n('只决定复盘问什么 · 不记金额，也不算盈亏'),
          style: TextStyle(fontSize: 10.5, color: Paper.ink3, height: 1.4),
        ),
      ],
    );
  }
}

class _LossChip extends StatelessWidget {
  const _LossChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(vertical: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? Paper.dark : Paper.card,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? Paper.dark : Paper.hairline,
              width: 1.2,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              letterSpacing: 1,
              color: selected ? Paper.paper : Paper.ink,
            ),
          ),
        ),
      ),
    );
  }
}

/// 亏钱日第 1 问：这笔亏在计划内还是计划外（两张卡片单选，可再点取消）
class LossInPlanSelector extends StatelessWidget {
  const LossInPlanSelector({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final bool? selected;
  final ValueChanged<bool?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _LossPlanCard(
          label: l10n('在计划内'),
          caption: l10n('事先有预案，按预案发生'),
          key: const ValueKey('review-loss-plan-yes'),
          selected: selected == true,
          onTap: () {
            HapticFeedback.selectionClick();
            onChanged(selected == true ? null : true);
          },
        ),
        const SizedBox(height: 10),
        _LossPlanCard(
          label: l10n('在计划外'),
          caption: l10n('事先没预案，或没按预案来'),
          key: const ValueKey('review-loss-plan-no'),
          selected: selected == false,
          onTap: () {
            HapticFeedback.selectionClick();
            onChanged(selected == false ? null : false);
          },
        ),
      ],
    );
  }
}

class _LossPlanCard extends StatelessWidget {
  const _LossPlanCard({
    super.key,
    required this.label,
    required this.caption,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String caption;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
          decoration: BoxDecoration(
            color: selected ? Paper.dark : Paper.card,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? Paper.dark : Paper.hairline,
              width: 1.2,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                        height: 1.2,
                        color: selected ? Paper.paper : Paper.ink,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      caption,
                      style: TextStyle(
                        fontSize: 11,
                        height: 1.25,
                        color: selected
                            ? Paper.paper.withValues(alpha: .58)
                            : Paper.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? Paper.amber : Colors.transparent,
                  border: Border.all(
                    color: selected ? Paper.amber : Paper.outlineStrong,
                    width: 1.2,
                  ),
                ),
                child: selected
                    ? const Icon(
                        Icons.check_rounded,
                        size: 13,
                        color: Paper.dark,
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
