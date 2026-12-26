import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/pattern_assets.dart';
import '../../theme/tokens.dart';
import 'calendar_view.dart';
import 'journal_stats.dart';
import '../../l10n/app_locale.dart';

/// 「情绪年轮」视图：把一年的每一天排成同心环（每周一段楔形、7 层对应周一到周日），
/// 格子底色 = 当天情绪色，外圈细边 = 体感色，未记录 = 淡灰；生成时逐格点亮。
/// 可切年份，点任意一格看那天的记录与复盘。
class MoodWheelView extends StatefulWidget {
  const MoodWheelView({
    super.key,
    required this.stats,
    required this.today,
    this.animate = true,
  });

  final JournalStats stats;
  final DateTime today;

  /// 是否播放逐格点亮（走查 / 测试可关，直接显示完整年轮）
  final bool animate;

  @override
  State<MoodWheelView> createState() => _MoodWheelViewState();
}

class _MoodWheelViewState extends State<MoodWheelView>
    with SingleTickerProviderStateMixin {
  late int _year = widget.today.year;
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    if (widget.animate) {
      _controller.forward();
    } else {
      _controller.value = 1;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _replay() {
    HapticFeedback.selectionClick();
    _controller.forward(from: 0);
  }

  void _shiftYear(int delta) {
    HapticFeedback.selectionClick();
    setState(() => _year += delta);
    if (widget.animate) {
      _controller.forward(from: 0);
    } else {
      _controller.value = 1;
    }
  }

  int get _daysInYear =>
      DateTime(_year, 12, 31).difference(DateTime(_year, 1, 1)).inDays + 1;

  int get _firstWeekdayOffset => DateTime(_year, 1, 1).weekday - 1;

  int get _weekCount {
    final slots = _firstWeekdayOffset + _daysInYear;
    return (slots / 7).ceil();
  }

  /// 该年的统计（记录天数 / 情绪均值 / 各情绪计数）
  ({int recordDays, double avgIntensity, Map<MoodPattern, int> moodCounts})
  get _yearStats {
    var recordDays = 0;
    var sum = 0.0;
    var count = 0;
    final moodCounts = <MoodPattern, int>{};
    for (final d in widget.stats.days) {
      if (d.date.year != _year) continue;
      if (d.notes.isNotEmpty || d.review != null) recordDays++;
      final review = d.review;
      if (review != null) {
        sum += review.mood.index + 1;
        count++;
        moodCounts[review.mood] = (moodCounts[review.mood] ?? 0) + 1;
      }
    }
    return (
      recordDays: recordDays,
      avgIntensity: count == 0 ? 0 : sum / count,
      moodCounts: moodCounts,
    );
  }

  Future<void> _openDay(DateTime date) async {
    HapticFeedback.selectionClick();
    await showCalendarDaySheet(
      context,
      date: date,
      day: widget.stats.dayOn(date),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    final s = _yearStats;

    return ListView(
      key: const ValueKey('mood-wheel-view'),
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      padding: EdgeInsets.fromLTRB(22, 8, 22, bottom + 36),
      children: [
        _buildHeader(),
        const SizedBox(height: 12),
        _buildWheel(),
        const SizedBox(height: 14),
        _buildSummary(s),
        const SizedBox(height: 16),
        _buildLegend(),
        const SizedBox(height: 8),
        Text(
          l10n('底色是情绪，外圈细边是体感 · 点一格看那天'),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 10.5,
            letterSpacing: .3,
            color: Paper.ink3,
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Semantics(
          button: true,
          label: l10n('上一年'),
          child: GestureDetector(
            key: const ValueKey('wheel-prev'),
            behavior: HitTestBehavior.opaque,
            onTap: () => _shiftYear(-1),
            child: const SizedBox(
              width: 36,
              height: 36,
              child: Center(
                child: Icon(
                  Icons.chevron_left_rounded,
                  size: 22,
                  color: Paper.ink2,
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: Column(
            children: [
              Text(
                l10n('{year} 年', {'year': _year}),
                key: const ValueKey('wheel-year'),
                style: AppText.serif(22, letterSpacing: 2, height: 1.15),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 2),
              Text(
                l10n('情绪年轮'),
                style: const TextStyle(
                  fontSize: 11,
                  letterSpacing: 2,
                  color: Paper.ink3,
                ),
              ),
            ],
          ),
        ),
        Semantics(
          button: true,
          label: l10n('下一年'),
          child: GestureDetector(
            key: const ValueKey('wheel-next'),
            behavior: HitTestBehavior.opaque,
            onTap: () => _shiftYear(1),
            child: const SizedBox(
              width: 36,
              height: 36,
              child: Center(
                child: Icon(
                  Icons.chevron_right_rounded,
                  size: 22,
                  color: Paper.ink2,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWheel() {
    return Center(
      child: Stack(
        alignment: Alignment.center,
        children: [
          Semantics(
            button: true,
            label: l10n('{year} 年情绪年轮', {'year': _year}),
            child: GestureDetector(
              key: const ValueKey('wheel-canvas'),
              behavior: HitTestBehavior.opaque,
              onTapDown: (details) {
                final date = _hitTest(details.localPosition);
                if (date != null) _openDay(date);
              },
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  return CustomPaint(
                    key: const ValueKey('wheel-painter'),
                    size: const Size.square(300),
                    painter: _WheelPainter(
                      stats: widget.stats,
                      year: _year,
                      progress: _controller.value,
                      firstWeekdayOffset: _firstWeekdayOffset,
                      weekCount: _weekCount,
                    ),
                  );
                },
              ),
            ),
          ),
          IgnorePointer(
            child: SizedBox(
              width: 104,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('$_year', style: AppText.serif(24, letterSpacing: 1)),
                  const SizedBox(height: 2),
                  Text(
                    l10n('记了 {days} 天', {'days': _yearStats.recordDays}),
                    style: const TextStyle(fontSize: 11, color: Paper.ink2),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummary(
    ({int recordDays, double avgIntensity, Map<MoodPattern, int> moodCounts}) s,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _Pill(
          key: const ValueKey('wheel-record-days'),
          label: l10n('记录 {days} 天', {'days': s.recordDays}),
          color: Paper.ink,
        ),
        const SizedBox(width: 8),
        _Pill(
          key: const ValueKey('wheel-avg-mood'),
          label: s.avgIntensity == 0
              ? l10n('情绪均值 —')
              : l10n('情绪均值 {avg}', {'avg': s.avgIntensity.toStringAsFixed(1)}),
          color: Paper.ink2,
        ),
        const SizedBox(width: 8),
        Semantics(
          button: true,
          label: l10n('重新生成年轮'),
          child: GestureDetector(
            key: const ValueKey('wheel-replay'),
            behavior: HitTestBehavior.opaque,
            onTap: _replay,
            child: Container(
              constraints: const BoxConstraints(minHeight: 32),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: Paper.card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Paper.outline),
              ),
              alignment: Alignment.center,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.replay_rounded, size: 13, color: Paper.sub),
                  SizedBox(width: 4),
                  Text(
                    l10n('重播'),
                    style: TextStyle(fontSize: 11.5, color: Paper.sub),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLegend() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n('情绪色阶'),
          style: TextStyle(fontSize: 11, letterSpacing: .6, color: Paper.ink2),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (final m in MoodPattern.values)
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: m.color,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        m.label,
                        style: const TextStyle(
                          fontSize: 9.5,
                          color: Paper.ink3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }

  /// 点击位置 → 日期：极坐标反算（角度 = 第几周，半径 = 周几）
  DateTime? _hitTest(Offset local) {
    const center = 150.0;
    const innerR = 58.0;
    const outerR = 140.0;
    const ringWidth = (outerR - innerR) / 7;

    final dx = local.dx - center;
    final dy = local.dy - center;
    final r = math.sqrt(dx * dx + dy * dy);
    if (r < innerR - 2 || r > outerR + 2) return null;

    final weekdayIndex = ((r - innerR) / ringWidth).floor().clamp(0, 6);
    var angle = math.atan2(dy, dx) + math.pi / 2;
    if (angle < 0) angle += 2 * math.pi;
    final sector = 2 * math.pi / _weekCount;
    final weekIndex = (angle / sector).floor().clamp(0, _weekCount - 1);

    final dayOfYear = weekIndex * 7 + weekdayIndex - _firstWeekdayOffset + 1;
    if (dayOfYear < 1 || dayOfYear > _daysInYear) return null;
    return DateTime(_year, 1, dayOfYear);
  }
}

/// 年轮画笔：每周一段楔形，7 层同心环对应周一到周日
class _WheelPainter extends CustomPainter {
  _WheelPainter({
    required this.stats,
    required this.year,
    required this.progress,
    required this.firstWeekdayOffset,
    required this.weekCount,
  });

  final JournalStats stats;
  final int year;
  final double progress;
  final int firstWeekdayOffset;
  final int weekCount;

  static const center = 150.0;
  static const innerR = 58.0;
  static const outerR = 140.0;
  static const ringWidth = (outerR - innerR) / 7;

  @override
  void paint(Canvas canvas, Size size) {
    final daysInYear =
        DateTime(year, 12, 31).difference(DateTime(year, 1, 1)).inDays + 1;
    final sector = 2 * math.pi / weekCount;
    final gap = sector * 0.12;
    final litCount = (daysInYear * progress).round();

    for (var day = 1; day <= daysInYear && day <= litCount; day++) {
      final date = DateTime(year, 1, day);
      final slot = (day - 1) + firstWeekdayOffset;
      final weekIndex = slot ~/ 7;
      final weekdayIndex = slot % 7;
      final startAngle = -math.pi / 2 + weekIndex * sector + gap / 2;
      final sweep = sector - gap;
      final r = innerR + weekdayIndex * ringWidth + ringWidth / 2;

      final mood = stats.moodOn(date);
      final feel = stats.feelOn(date);
      final hasRecord = stats.hasRecordOn(date);

      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = ringWidth * 0.82
        ..color = mood != null
            ? mood.color
            : hasRecord
            ? const Color(0xFFDCD3C2)
            : const Color(0xFFEDE6D8);
      canvas.drawArc(
        Rect.fromCircle(center: const Offset(center, center), radius: r),
        startAngle,
        sweep,
        false,
        paint,
      );

      // 外圈细边 = 体感色
      if (feel != null) {
        final edge = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = feel.color;
        canvas.drawArc(
          Rect.fromCircle(
            center: const Offset(center, center),
            radius: r + ringWidth * 0.5,
          ),
          startAngle,
          sweep,
          false,
          edge,
        );
      }
    }

    // 中心纸色圆，盖住内环毛边
    canvas.drawCircle(
      const Offset(center, center),
      innerR - 4,
      Paint()..color = Paper.paper,
    );
  }

  @override
  bool shouldRepaint(covariant _WheelPainter old) =>
      old.progress != progress || old.year != year || old.stats != stats;
}

class _Pill extends StatelessWidget {
  const _Pill({super.key, required this.label, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 32),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: .22)),
      ),
      alignment: Alignment.center,
      child: Text(label, style: TextStyle(fontSize: 11.5, color: color)),
    );
  }
}
