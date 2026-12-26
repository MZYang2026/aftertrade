import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/pattern_assets.dart';
import '../../theme/tokens.dart';
import '../../utils/dates.dart';
import 'today_models.dart';
import '../../l10n/app_locale.dart';

/// 顶部日期 + 连续记录天数
class DayHeader extends StatelessWidget {
  const DayHeader({
    super.key,
    required this.date,
    required this.streakDays,
    this.onLongPressDate,
  });

  final DateTime date;
  final int streakDays;

  /// 演示用：长按日期切换今日三态
  final VoidCallback? onLongPressDate;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onLongPress: onLongPressDate,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(
                fullDateLabel(date),
                style: const TextStyle(
                  fontSize: 12.5,
                  color: Paper.ink2,
                  letterSpacing: .5,
                ),
              ),
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: Paper.pill,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            l10n('连续记录 {days} 天', {'days': streakDays}),
            style: const TextStyle(fontSize: 11, color: Paper.ink, height: 1.2),
          ),
        ),
      ],
    );
  }
}

/// 今日体感 5 格（点一下即选，再点清空）
class FeelBar extends StatelessWidget {
  const FeelBar({super.key, required this.selected, required this.onChanged});

  final FeelPattern? selected;
  final ValueChanged<FeelPattern> onChanged;

  @override
  Widget build(BuildContext context) {
    const values = FeelPattern.values;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n('今日体感'),
                style: TextStyle(
                  fontSize: 12,
                  color: Paper.ink2,
                  letterSpacing: 1,
                ),
              ),
            ),
            Text(
              l10n('点一下 · 不选也行'),
              style: TextStyle(fontSize: 11, color: Paper.ink3),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (var i = 0; i < values.length; i++) ...[
              if (i > 0) const SizedBox(width: 6),
              Expanded(
                child: _FeelButton(
                  feel: values[i],
                  selected: selected == values[i],
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onChanged(values[i]);
                  },
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _FeelButton extends StatefulWidget {
  const _FeelButton({
    required this.feel,
    required this.selected,
    required this.onTap,
  });

  final FeelPattern feel;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_FeelButton> createState() => _FeelButtonState();
}

class _FeelButtonState extends State<_FeelButton> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final selected = widget.selected;
    final feel = widget.feel;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _setPressed(true),
      onTapCancel: () => _setPressed(false),
      onTapUp: (_) {
        _setPressed(false);
        widget.onTap();
      },
      child: AnimatedScale(
        scale: _pressed ? .96 : 1,
        duration: const Duration(milliseconds: 90),
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          height: 68,
          decoration: BoxDecoration(
            color: selected ? Paper.cardFace : feel.tintBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? Paper.ink : Colors.transparent,
              width: 1.5,
            ),
            boxShadow: selected
                ? const [
                    BoxShadow(
                      color: Color(0x52241F1A),
                      blurRadius: 18,
                      offset: Offset(0, 10),
                      spreadRadius: -10,
                    ),
                  ]
                : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedScale(
                scale: selected ? 1.04 : 1,
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                child: Opacity(
                  opacity: selected ? 1 : .92,
                  child: PatternMedallion(asset: feel.asset, size: 36),
                ),
              ),
              const SizedBox(height: 4),
              Flexible(
                child: Text(
                  feel.label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: activeLocale.languageCode == 'en' ? 9.5 : 11,
                    letterSpacing: activeLocale.languageCode == 'en' ? 0 : 1,
                    height: 1.1,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: feel.tintFg,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 墨色大动作卡（盘中 = 手痒了 / 收盘后 = 复盘）
class DarkActionCard extends StatefulWidget {
  const DarkActionCard({
    super.key,
    this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.trailing,
    required this.onTap,
    this.titleSize = 30,
  });

  final String? eyebrow;
  final String title;
  final String subtitle;
  final Widget trailing;
  final VoidCallback onTap;
  final double titleSize;

  @override
  State<DarkActionCard> createState() => _DarkActionCardState();
}

class _DarkActionCardState extends State<DarkActionCard> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _setPressed(true),
      onTapCancel: () => _setPressed(false),
      onTapUp: (_) {
        _setPressed(false);
        widget.onTap();
      },
      child: AnimatedScale(
        scale: _pressed ? .985 : 1,
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeOut,
        child: Container(
          constraints: const BoxConstraints(minHeight: 128),
          padding: const EdgeInsets.fromLTRB(26, 18, 24, 18),
          decoration: BoxDecoration(
            color: Paper.dark,
            borderRadius: BorderRadius.circular(28),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (widget.eyebrow != null) ...[
                      Text(
                        widget.eyebrow!,
                        style: TextStyle(
                          fontSize: 11,
                          letterSpacing: 1.5,
                          color: Paper.paper.withValues(alpha: .55),
                        ),
                      ),
                      const SizedBox(height: 6),
                    ],
                    Text(
                      widget.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.serif(
                        widget.titleSize,
                        color: Paper.paper,
                        letterSpacing: 1,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      widget.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        letterSpacing: .5,
                        color: Paper.paper.withValues(alpha: .55),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              widget.trailing,
            ],
          ),
        ),
      ),
    );
  }
}

/// 大动作卡右侧的细圆环
class ActionRing extends StatelessWidget {
  const ActionRing({super.key, this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 74,
      height: 74,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: Paper.paper.withValues(alpha: .28),
          width: 1.5,
        ),
      ),
      alignment: Alignment.center,
      child: child,
    );
  }
}

/// 圆环里的琥珀小圆点（对应「今日情绪色」）
class RingDot extends StatelessWidget {
  const RingDot({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 16,
      height: 16,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Paper.amber,
      ),
    );
  }
}

/// 圆环里的箭头（复盘入口）
class RingArrow extends StatelessWidget {
  const RingArrow({super.key});

  @override
  Widget build(BuildContext context) {
    return Icon(
      Icons.arrow_forward_rounded,
      size: 22,
      color: Paper.paper.withValues(alpha: .9),
    );
  }
}

/// 描边小按钮（忍住了 / 随手记一句）
class GhostButton extends StatelessWidget {
  const GhostButton({
    super.key,
    required this.label,
    required this.onTap,
    this.dotColor,
  });

  final String label;
  final VoidCallback onTap;
  final Color? dotColor;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Paper.outline),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (dotColor != null) ...[
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: dotColor,
                ),
              ),
              const SizedBox(width: 8),
            ],
            Text(label, style: const TextStyle(fontSize: 13, color: Paper.ink)),
          ],
        ),
      ),
    );
  }
}

/// 今日时间线
class TimelineSection extends StatelessWidget {
  const TimelineSection({
    super.key,
    required this.notes,
    this.onSeeAll,
    this.onTapNote,
  });

  final List<TodayNote> notes;
  final VoidCallback? onSeeAll;

  /// 点某一条记录（下标）→ 打开「这一笔」详情（事后修改 / 补答 / 删除）
  final ValueChanged<int>? onTapNote;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n('今天 · {n} 条', {'n': notes.length}),
                style: const TextStyle(
                  fontSize: 12,
                  color: Paper.ink2,
                  letterSpacing: 1,
                ),
              ),
            ),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onSeeAll,
              child: Text(
                l10n('全部 ›'),
                style: TextStyle(fontSize: 11, color: Paper.ink3),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        if (notes.isEmpty)
          Padding(
            padding: EdgeInsets.symmetric(vertical: 22),
            child: Text(
              l10n('还没记 · 手痒了就点右下角的 ＋'),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: Paper.ink3,
                letterSpacing: .3,
              ),
            ),
          )
        else
          for (var i = 0; i < notes.length; i++)
            _TimelineTile(
              key: ValueKey('note-tile-$i'),
              note: notes[i],
              onTap: onTapNote == null ? null : () => onTapNote!(i),
            ),
      ],
    );
  }
}

class _TimelineTile extends StatelessWidget {
  const _TimelineTile({super.key, required this.note, this.onTap});

  final TodayNote note;

  /// 点一下打开「这一笔」详情；为空时整条不可点
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tile = Container(
      padding: const EdgeInsets.symmetric(vertical: 11),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Paper.hairline)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 38,
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                note.time,
                style: AppText.mono(11, color: Paper.ink3),
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 1),
                      child: NoteKindTag(kind: note.displayKind),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        note.displayText,
                        style: const TextStyle(
                          fontSize: 13.5,
                          height: 1.45,
                          color: Paper.ink,
                        ),
                      ),
                    ),
                  ],
                ),
                if (note.tags.isNotEmpty || note.ticker != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Wrap(
                      spacing: 5,
                      runSpacing: 5,
                      children: [
                        if (note.ticker != null)
                          TickerPill(label: note.ticker!),
                        for (final tag in note.tags) NoteTagPill(label: tag),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          if (onTap != null)
            const Padding(
              padding: EdgeInsets.only(left: 6, top: 2),
              child: Icon(
                Icons.chevron_right_rounded,
                size: 16,
                color: Paper.ink3,
              ),
            ),
        ],
      ),
    );
    if (onTap == null) return tile;
    return Semantics(
      button: true,
      label: l10n('查看这一笔 {time}', {'time': note.time}),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: tile,
      ),
    );
  }
}

class NoteKindTag extends StatelessWidget {
  const NoteKindTag({super.key, required this.kind});

  final NoteKind kind;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (kind) {
      NoteKind.urge => (const Color(0xFFF0D5D1), const Color(0xFFA5352C)),
      NoteKind.thought => (const Color(0xFFE9E2D3), const Color(0xFF6E6657)),
      NoteKind.did => (const Color(0xFFF1E1BE), const Color(0xFF7A5A18)),
      NoteKind.hold => (const Color(0xFFD6E6DA), const Color(0xFF3C7055)),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        kind.label,
        style: TextStyle(fontSize: 10.5, color: fg, letterSpacing: .5),
      ),
    );
  }
}

class NoteTagPill extends StatelessWidget {
  const NoteTagPill({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0x1F241F1A)),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 10.5, color: Paper.muted),
      ),
    );
  }
}

/// 时间线上的关联标的徽章：等宽字 + 淡绿底，和普通标签区分开。
/// 只是一条文字标记，不拉行情、不联网、不显示盈亏。
class TickerPill extends StatelessWidget {
  const TickerPill({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFFE7EDE8),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0x333C7055)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.show_chart_rounded,
            size: 10,
            color: Color(0xFF3C7055),
          ),
          const SizedBox(width: 3),
          Text(
            label,
            style: AppText.mono(10.5, color: const Color(0xFF3C7055)),
          ),
        ],
      ),
    );
  }
}

/// 底部三 Tab（今日 / 沉淀 / 我），带纸色渐隐
class TodayTabBar extends StatelessWidget {
  const TodayTabBar({super.key, required this.index, required this.onTap});

  final int index;
  final ValueChanged<int> onTap;

  static final labels = [l10n('今日'), l10n('沉淀'), l10n('我')];

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Paper.paper.withValues(alpha: 0),
            Paper.paper.withValues(alpha: .94),
            Paper.paper,
          ],
          stops: const [0, .45, .82],
        ),
      ),
      padding: EdgeInsets.only(
        top: 26,
        bottom: bottom > 0 ? bottom : 14,
        left: 34,
        right: 34,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          for (var i = 0; i < labels.length; i++)
            _TabItem(
              label: labels[i],
              active: i == index,
              onTap: () => onTap(i),
            ),
        ],
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  const _TabItem({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: 72,
        height: 36,
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11,
              letterSpacing: .5,
              fontWeight: active ? FontWeight.w600 : FontWeight.w400,
              color: active ? Paper.ink : Paper.ink3,
            ),
          ),
        ),
      ),
    );
  }
}

/// 右下角悬浮记录键
class TodayFab extends StatelessWidget {
  const TodayFab({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      height: 56,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Paper.ink,
        boxShadow: [
          BoxShadow(
            color: Color(0x80000000),
            blurRadius: 24,
            offset: Offset(0, 14),
            spreadRadius: -10,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: const Icon(Icons.add_rounded, size: 28, color: Paper.paper),
        ),
      ),
    );
  }
}

/// 胶囊主按钮（修改 / 分享）
class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.label,
    required this.onTap,
    this.filled = true,
  });

  final String label;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: Material(
        color: filled ? Paper.dark : Colors.transparent,
        shape: StadiumBorder(
          side: filled
              ? BorderSide.none
              : BorderSide(color: Paper.outlineStrong),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                letterSpacing: 2,
                fontWeight: FontWeight.w500,
                color: filled ? Paper.paper : Paper.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
