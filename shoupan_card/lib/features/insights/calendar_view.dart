import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/pattern_assets.dart';
import '../../theme/tokens.dart';
import '../../utils/dates.dart';
import '../today/today_models.dart';
import 'journal_stats.dart';
import '../../l10n/app_locale.dart';

/// 日历上色方式：按复盘情绪 / 按今日体感
enum CalendarTint {
  mood('按情绪'),
  feel('按体感');

  const CalendarTint(this._labelZh);
  final String _labelZh;
  String get label => l10n(_labelZh);
}

/// 打开「沉淀 → 日历」页（由宿主压栈 / 直接在沉淀页切换）。
Future<void> showCalendarPage(
  BuildContext context, {
  required JournalStats stats,
  required DateTime today,
}) {
  return Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (_) => CalendarView(stats: stats, today: today),
    ),
  );
}

/// 日历视图：月历网格，格子按当日情绪色 / 体感色填充，未记显示空心。
/// 可切月、回到本月、切换上色方式；点某天看那天的记录与复盘。
class CalendarView extends StatefulWidget {
  const CalendarView({
    super.key,
    required this.stats,
    required this.today,
    this.onTapDay,
  });

  final JournalStats stats;
  final DateTime today;

  /// 点某天；不传则内部弹出当天详情
  final ValueChanged<DateTime>? onTapDay;

  @override
  State<CalendarView> createState() => _CalendarViewState();
}

class _CalendarViewState extends State<CalendarView> {
  late DateTime _month = DateTime(widget.today.year, widget.today.month);
  CalendarTint _tint = CalendarTint.mood;

  void _shiftMonth(int delta) {
    HapticFeedback.selectionClick();
    setState(() {
      _month = DateTime(_month.year, _month.month + delta);
    });
  }

  void _backToThisMonth() {
    HapticFeedback.selectionClick();
    setState(() {
      _month = DateTime(widget.today.year, widget.today.month);
    });
  }

  void _pickTint(CalendarTint tint) {
    if (_tint == tint) return;
    HapticFeedback.selectionClick();
    setState(() => _tint = tint);
  }

  Future<void> _openDay(DateTime date) async {
    HapticFeedback.selectionClick();
    final onTap = widget.onTapDay;
    if (onTap != null) {
      onTap(date);
      return;
    }
    final day = widget.stats.dayOn(date);
    await showCalendarDaySheet(context, date: date, day: day, tint: _tint);
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    final cells = _monthCells(_month);
    final isThisMonth =
        _month.year == widget.today.year && _month.month == widget.today.month;

    return ListView(
      key: const ValueKey('calendar-view'),
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      padding: EdgeInsets.fromLTRB(22, 8, 22, bottom + 36),
      children: [
        _buildHeader(isThisMonth),
        const SizedBox(height: 12),
        _buildTintSwitch(),
        const SizedBox(height: 14),
        _buildWeekdayRow(),
        const SizedBox(height: 6),
        _buildGrid(cells),
        const SizedBox(height: 18),
        _buildLegend(),
        const SizedBox(height: 10),
        Text(
          l10n('点任意一天，看那天的记录与复盘'),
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

  Widget _buildHeader(bool isThisMonth) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                yearMonthLabel(_month),
                style: AppText.serif(22, letterSpacing: 1.2, height: 1.15),
              ),
              const SizedBox(height: 3),
              Text(
                l10n('{tint} · 有记录的日子填上颜色', {'tint': _tint.label}),
                style: const TextStyle(
                  fontSize: 11,
                  letterSpacing: .4,
                  color: Paper.ink3,
                ),
              ),
            ],
          ),
        ),
        if (!isThisMonth)
          Semantics(
            button: true,
            label: l10n('回到本月'),
            child: GestureDetector(
              key: const ValueKey('calendar-today'),
              behavior: HitTestBehavior.opaque,
              onTap: _backToThisMonth,
              child: Container(
                constraints: const BoxConstraints(minHeight: 34),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                alignment: Alignment.center,
                child: Text(
                  l10n('回到本月'),
                  style: TextStyle(fontSize: 11.5, color: Paper.sub),
                ),
              ),
            ),
          ),
        Semantics(
          button: true,
          label: l10n('上个月'),
          child: GestureDetector(
            key: const ValueKey('calendar-prev'),
            behavior: HitTestBehavior.opaque,
            onTap: () => _shiftMonth(-1),
            child: const SizedBox(
              width: 34,
              height: 34,
              child: Center(
                child: Icon(
                  Icons.chevron_left_rounded,
                  size: 20,
                  color: Paper.ink2,
                ),
              ),
            ),
          ),
        ),
        Semantics(
          button: true,
          label: l10n('下个月'),
          child: GestureDetector(
            key: const ValueKey('calendar-next'),
            behavior: HitTestBehavior.opaque,
            onTap: () => _shiftMonth(1),
            child: const SizedBox(
              width: 34,
              height: 34,
              child: Center(
                child: Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: Paper.ink2,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTintSwitch() {
    return Container(
      height: 38,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: const Color(0xFFEBE3D4),
        borderRadius: BorderRadius.circular(19),
      ),
      child: Row(
        children: [
          for (final tint in CalendarTint.values)
            Expanded(
              child: _TintSegment(
                key: ValueKey('calendar-tint-${tint.name}'),
                label: tint.label,
                selected: _tint == tint,
                onTap: () => _pickTint(tint),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildWeekdayRow() {
    final labels = [
      l10n('一'),
      l10n('二'),
      l10n('三'),
      l10n('四'),
      l10n('五'),
      l10n('六'),
      l10n('日'),
    ];
    return Row(
      children: [
        for (final label in labels)
          Expanded(
            child: Center(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  letterSpacing: 1,
                  color: Paper.ink3,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildGrid(List<DateTime?> cells) {
    return GridView.builder(
      key: const ValueKey('calendar-grid'),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        mainAxisSpacing: 6,
        crossAxisSpacing: 6,
      ),
      itemCount: cells.length,
      itemBuilder: (context, index) {
        final date = cells[index];
        if (date == null) return const SizedBox.shrink();
        return _DayCell(
          key: ValueKey('calendar-day-${dateKey(date)}'),
          date: date,
          isToday: dateKey(date) == dateKey(widget.today),
          tint: _tint,
          mood: widget.stats.moodOn(date),
          feel: widget.stats.feelOn(date),
          hasRecord: widget.stats.hasRecordOn(date),
          onTap: () => _openDay(date),
        );
      },
    );
  }

  Widget _buildLegend() {
    final isMood = _tint == CalendarTint.mood;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isMood ? l10n('情绪色阶') : l10n('体感色阶'),
          style: const TextStyle(
            fontSize: 11,
            letterSpacing: .6,
            color: Paper.ink2,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (final (label, color) in _legendItems(isMood))
              Expanded(
                child: Column(
                  children: [
                    Container(
                      height: 12,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      label,
                      style: const TextStyle(fontSize: 10, color: Paper.ink3),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }

  List<(String, Color)> _legendItems(bool isMood) {
    if (isMood) {
      return [for (final m in MoodPattern.values) (m.label, m.color)];
    }
    return [for (final f in FeelPattern.values) (f.label, f.color)];
  }

  /// 生成某月的日历格子：周一开头，补 null 到完整周
  static List<DateTime?> _monthCells(DateTime month) {
    final first = DateTime(month.year, month.month, 1);
    final lead = first.weekday - 1;
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final cells = <DateTime?>[
      for (var i = 0; i < lead; i++) null,
      for (var d = 1; d <= daysInMonth; d++)
        DateTime(month.year, month.month, d),
    ];
    while (cells.length % 7 != 0) {
      cells.add(null);
    }
    return cells;
  }
}

/// 日历里的一天：有记录按情绪 / 体感色填充，未记空心，今天加墨色外圈
class _DayCell extends StatelessWidget {
  const _DayCell({
    super.key,
    required this.date,
    required this.isToday,
    required this.tint,
    required this.mood,
    required this.feel,
    required this.hasRecord,
    required this.onTap,
  });

  final DateTime date;
  final bool isToday;
  final CalendarTint tint;
  final MoodPattern? mood;
  final FeelPattern? feel;
  final bool hasRecord;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = tint == CalendarTint.mood ? mood?.color : feel?.color;
    final filled = color != null;
    final fg = filled ? Colors.white : Paper.ink2;

    return Semantics(
      button: true,
      label: l10n('{date}{status}', {'date': monthDayLabel(date), 'status': hasRecord ? l10n('，有记录') : l10n('，未记录')}),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: filled
                ? color.withValues(alpha: .82)
                : hasRecord
                ? const Color(0xFFEDE6D8)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isToday
                  ? Paper.ink
                  : filled
                  ? Colors.transparent
                  : Paper.outline,
              width: isToday ? 1.6 : 1,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            '${date.day}',
            style: TextStyle(
              fontSize: 13,
              fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
              color: fg,
            ),
          ),
        ),
      ),
    );
  }
}

/// 日历里点某天弹出的详情：当天记录 + 复盘摘要
Future<void> showCalendarDaySheet(
  BuildContext context, {
  required DateTime date,
  required DayNotes? day,
  CalendarTint tint = CalendarTint.mood,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0x99241F1A),
    builder: (_) => _CalendarDaySheet(date: date, day: day, tint: tint),
  );
}

class _CalendarDaySheet extends StatelessWidget {
  const _CalendarDaySheet({
    required this.date,
    required this.day,
    required this.tint,
  });

  final DateTime date;
  final DayNotes? day;
  final CalendarTint tint;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    final notes = day?.notes ?? const <TodayNote>[];
    final review = day?.review;
    final mood =
        review?.mood ??
        (day?.notes.where((n) => n.mood != null).firstOrNull?.mood);
    final feel = day?.feel;

    return Container(
      key: const ValueKey('calendar-day-sheet'),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * .82,
      ),
      decoration: const BoxDecoration(
        color: Paper.sheet,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        boxShadow: [
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 40,
            offset: Offset(0, -12),
          ),
        ],
      ),
      padding: EdgeInsets.fromLTRB(22, 12, 22, bottom + 22),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFD8CFC0),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  fullDateLabel(date),
                  style: AppText.serif(19, letterSpacing: 1),
                ),
              ),
              Semantics(
                button: true,
                label: l10n('关闭'),
                child: GestureDetector(
                  key: const ValueKey('calendar-day-close'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFFEFE8DA),
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.close_rounded,
                      size: 16,
                      color: Paper.ink2,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (mood != null || feel != null)
            Row(
              children: [
                if (mood != null)
                  _Chip(label: l10n('情绪 · {mood}', {'mood': mood.label}), color: mood.color),
                if (feel != null) ...[
                  const SizedBox(width: 8),
                  _Chip(label: l10n('体感 · {feel}', {'feel': feel.label}), color: feel.color),
                ],
              ],
            ),
          const SizedBox(height: 12),
          Flexible(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (review != null) _buildReview(review),
                  if (notes.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      l10n('盘中记录'),
                      style: TextStyle(
                        fontSize: 11.5,
                        letterSpacing: .6,
                        color: Paper.ink3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    for (final note in notes) _buildNote(note),
                  ],
                  if (review == null && notes.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 30),
                      child: Text(
                        l10n('这天还没有记录'),
                        textAlign: TextAlign.center,
                        style: AppText.serif(16, color: Paper.ink3),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReview(ReviewSummary review) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: review.mood.color.withValues(alpha: .08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: review.mood.color.withValues(alpha: .2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Paper.ink,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  l10n('复盘'),
                  style: TextStyle(
                    fontSize: 10,
                    color: Paper.paper,
                    height: 1.2,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                review.isFull ? l10n('完整复盘') : l10n('简版复盘'),
                style: const TextStyle(fontSize: 10.5, color: Paper.ink3),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(review.word, style: AppText.serif(20, letterSpacing: .5)),
          if (review.quote.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              review.quote,
              style: const TextStyle(
                fontSize: 13,
                height: 1.5,
                color: Paper.ink,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildNote(TodayNote note) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 40,
            child: Text(note.time, style: AppText.mono(11, color: Paper.ink3)),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
            decoration: BoxDecoration(
              color: Paper.pill,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              note.displayKind.label,
              style: const TextStyle(fontSize: 10, color: Paper.sub),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              note.displayText,
              style: const TextStyle(
                fontSize: 12.5,
                height: 1.45,
                color: Paper.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .14),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: .3)),
      ),
      child: Text(label, style: TextStyle(fontSize: 11, color: color)),
    );
  }
}

class _TintSegment extends StatelessWidget {
  const _TintSegment({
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
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOut,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? Paper.ink : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              height: 1.2,
              fontWeight: FontWeight.w600,
              letterSpacing: .5,
              color: selected ? Paper.paper : Paper.sub,
            ),
          ),
        ),
      ),
    );
  }
}
