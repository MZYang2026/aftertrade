import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/pattern_assets.dart';
import '../../theme/tokens.dart';
import '../../utils/dates.dart';
import '../insights/calendar_view.dart';
import '../insights/insights_view.dart';
import '../insights/journal_stats.dart';
import '../insights/mood_wheel.dart';
import '../insights/report_view.dart';
import '../settings/decision_models.dart';
import 'card_wall.dart';
import 'note_detail_sheet.dart';
import 'review_detail_sheet.dart';
import 'today_models.dart';
import 'today_widgets.dart';
import '../../l10n/app_locale.dart';

/// 「沉淀」页的几种看记录方式：时间线（盘中 + 混排复盘）、日历（按情绪 / 体感上色）、
/// 情绪年轮（一年情绪心电）、洞察（本地计算的行为规律）、周月报（本地生成回顾卡）、
/// 卡片墙（只贴已封存的盘后卡）。
enum RecordsView {
  timeline('时间线'),
  calendar('日历'),
  wheel('年轮'),
  insights('洞察'),
  report('周月报'),
  wall('卡片墙');

  const RecordsView(this._labelZh);

  final String _labelZh;
  String get label => l10n(_labelZh);
}

/// 打开「全部记录」页（从今日页时间线右上「全部 ›」/ 底部「沉淀」进入）。
///
/// [days] 由调用方从本地库读出（按日期倒序）；[today] 用来标「今天」，
/// 并把今天的修改 / 删除交回 [onUpdate] / [onDelete] 同步今日页与盘后卡。
/// 「卡片墙」里每张历史卡按 [todayCardNo] 往前推编号，封面用 [loadCover] 读回。
Future<void> showAllRecordsPage(
  BuildContext context, {
  required List<DayNotes> days,
  required DateTime today,
  String todayCardNo = '0012',
  List<DecisionEntry> decisions = const [],
  Future<Uint8List?> Function(String path)? loadCover,
  RecordsView initialView = RecordsView.timeline,
  Future<void> Function(DateTime date, TodayNote before, TodayNote after)?
  onUpdate,
  Future<void> Function(DateTime date, TodayNote note)? onDelete,
  Future<bool> Function()? onManageTags,
  Future<List<DayNotes>> Function()? onReloadDays,
  Future<List<String>> Function()? onRecentTickers,
}) {
  return Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (_) => AllRecordsPage(
        days: days,
        today: today,
        todayCardNo: todayCardNo,
        decisions: decisions,
        loadCover: loadCover,
        initialView: initialView,
        onUpdate: onUpdate,
        onDelete: onDelete,
        onManageTags: onManageTags,
        onReloadDays: onReloadDays,
        onRecentTickers: onRecentTickers,
      ),
    ),
  );
}

/// 「真的下单了吗？」的筛选：默认全部，其余只看手痒记录的那个回答
enum _ActedFilter {
  all('全部'),
  no('没下单'),
  yes('下单了'),
  unanswered('还没答');

  const _ActedFilter(this._labelZh);

  final String _labelZh;
  String get label => l10n(_labelZh);
}

/// 按情绪筛选：盘中记录按 `note.mood`、复盘条目按 `review.mood` 匹配。
/// null 表示「不限情绪」，其余对应 5 档情绪。
class _MoodFilter {
  const _MoodFilter(this.label, this.mood);

  final String label;
  final MoodPattern? mood;

  static final all = _MoodFilter(l10n('全部情绪'), null);
  static final values = [
    all,
    _MoodFilter(l10n('冷静'), MoodPattern.calm),
    _MoodFilter(l10n('轻松'), MoodPattern.ease),
    _MoodFilter(l10n('平静'), MoodPattern.still),
    _MoodFilter(l10n('躁动'), MoodPattern.restless),
    _MoodFilter(l10n('上头'), MoodPattern.firedUp),
  ];
}

class AllRecordsPage extends StatefulWidget {
  const AllRecordsPage({
    super.key,
    required this.days,
    required this.today,
    this.todayCardNo = '0012',
    this.decisions = const [],
    this.loadCover,
    this.initialView = RecordsView.timeline,
    this.onUpdate,
    this.onDelete,
    this.onManageTags,
    this.onReloadDays,
    this.onRecentTickers,
  });

  /// 按日期倒序的每天记录
  final List<DayNotes> days;
  final DateTime today;

  /// 今天盘后卡的编号（卡片墙里历史卡按日期往前推）
  final String todayCardNo;

  /// 决策日志（跨资产洞察按资产类别归组用）；不传时跨资产卡显示空提示
  final List<DecisionEntry> decisions;

  /// 按封面相对路径读字节（卡片墙用）
  final Future<Uint8List?> Function(String path)? loadCover;

  /// 初始视图：默认时间线；卡片墙 / 走查可指定
  final RecordsView initialView;

  /// 改了一笔（补答 / 改答「真的下单了吗？」、改文字 / 情绪 / 标签 / 类型）
  final Future<void> Function(DateTime date, TodayNote before, TodayNote after)?
  onUpdate;

  /// 删了一笔（手痒后的回答在同一行上，随记录一起删掉）
  final Future<void> Function(DateTime date, TodayNote note)? onDelete;

  /// 打开「标签管理」页（由宿主注入本地库）；返回是否发生了增删改。
  /// 不传时头部不显示入口（单元测试 / 走查可省略）。
  final Future<bool> Function()? onManageTags;

  /// 标签改动后重新读全部记录（宿主用 controller.loadAllDays）
  final Future<List<DayNotes>> Function()? onReloadDays;

  /// 最近用过的标的（改关联时的候选）；不传则没有候选行
  final Future<List<String>> Function()? onRecentTickers;

  @override
  State<AllRecordsPage> createState() => _AllRecordsPageState();
}

class _AllRecordsPageState extends State<AllRecordsPage> {
  late List<DayNotes> _days = [
    for (final day in widget.days)
      DayNotes(
        date: day.date,
        notes: List.unmodifiable(day.notes),
        review: day.review,
        feel: day.feel,
      ),
  ];
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';
  _ActedFilter _filter = _ActedFilter.all;
  _MoodFilter _moodFilter = _MoodFilter.all;
  late RecordsView _view = widget.initialView;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------ 统计与筛选

  Iterable<TodayNote> get _allNotes => _days.expand((d) => d.notes);

  int get _noteCount => _allNotes.length;

  /// 时间线里的复盘条目：每个已复盘的日子一条（混排在当天盘中记录之后）
  int get _reviewCount => _days.where((d) => d.review != null).length;

  /// 卡片墙上要贴的日子（已复盘），按日期倒序
  List<DayNotes> get _reviewedDays => [
    for (final d in _days)
      if (d.review != null) d,
  ];

  /// 全部记录 = 盘中记录 + 复盘条目
  int get _totalCount => _noteCount + _reviewCount;

  int get _urgeCount => _allNotes.where((n) => n.kind == NoteKind.urge).length;

  int get _yesCount =>
      _allNotes.where((n) => n.kind == NoteKind.urge && n.acted == true).length;

  int get _noCount => _allNotes
      .where((n) => n.kind == NoteKind.urge && n.acted == false)
      .length;

  int get _unansweredCount =>
      _allNotes.where((n) => n.kind == NoteKind.urge && n.acted == null).length;

  bool get _isFiltering =>
      _filter != _ActedFilter.all ||
      _moodFilter != _MoodFilter.all ||
      _query.trim().isNotEmpty;

  int _countOf(_ActedFilter filter) => switch (filter) {
    _ActedFilter.all => _totalCount,
    _ActedFilter.no => _noCount,
    _ActedFilter.yes => _yesCount,
    _ActedFilter.unanswered => _unansweredCount,
  };

  bool _matchesFilter(TodayNote note) {
    if (_filter == _ActedFilter.all) return true;
    if (note.kind != NoteKind.urge) return false;
    return switch (_filter) {
      _ActedFilter.all => true,
      _ActedFilter.no => note.acted == false,
      _ActedFilter.yes => note.acted == true,
      _ActedFilter.unanswered => note.acted == null,
    };
  }

  /// 盘中记录按记录当时的情绪（没选情绪的记录只在「全部情绪」下出现）
  bool _matchesMood(TodayNote note) {
    final mood = _moodFilter.mood;
    return mood == null || note.mood == mood;
  }

  /// 复盘条目按当天复盘的情绪
  bool _matchesReviewMood(ReviewSummary review) {
    final mood = _moodFilter.mood;
    return mood == null || review.mood == mood;
  }

  /// 该情绪档位下会显示的条数（盘中记录 + 复盘条目）
  int _moodCount(_MoodFilter filter) {
    if (filter.mood == null) return _totalCount;
    final notes = _allNotes.where((n) => n.mood == filter.mood).length;
    final reviews = _days.where((d) => d.review?.mood == filter.mood).length;
    return notes + reviews;
  }

  bool _matchesQuery(TodayNote note) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return true;
    if (note.displayText.toLowerCase().contains(q)) return true;
    if (note.displayKind.label.toLowerCase().contains(q)) return true;
    if (note.ticker?.toLowerCase().contains(q) == true) return true;
    for (final tag in note.tags) {
      if (tag.toLowerCase().contains(q)) return true;
    }
    return false;
  }

  /// 复盘条目也能被搜到：搜复盘文字（一个词 / 一句话 / 第 2–5 问 / 情绪 / 纪律）
  bool _matchesReview(ReviewSummary review) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return true;
    final fields = <String>[
      l10n('复盘'),
      l10n('盘后卡'),
      review.mood.label,
      review.word,
      review.quote,
      review.didRight,
      review.didWrong,
      review.brokenRule,
      review.tomorrow,
      review.note,
      if (review.disciplineChoice != null) review.disciplineChoice!.label,
      if (review.disciplineChoice != null) review.disciplineChoice!.caption,
      if (review.score != null) l10n('{score} 分', {'score': review.score}),
    ];
    return fields.any((field) => field.toLowerCase().contains(q));
  }

  /// 当前筛选 + 搜索之后要显示的每天条目（空的天不显示）。
  ///
  /// 每天的条目 = 盘中记录（按时间）在前、复盘条目在后；
  /// 「没下单 / 下单了 / 还没答」只筛手痒记录，筛选时复盘条目不显示。
  List<_VisibleDay> _visibleDays() {
    final result = <_VisibleDay>[];
    for (final day in _days) {
      final entries = <_RecordEntry>[];
      for (var i = 0; i < day.notes.length; i++) {
        final note = day.notes[i];
        if (_matchesFilter(note) && _matchesMood(note) && _matchesQuery(note)) {
          entries.add(_NoteEntry(index: i, note: note));
        }
      }
      final review = day.review;
      if (review != null &&
          _filter == _ActedFilter.all &&
          _matchesReviewMood(review) &&
          _matchesReview(review)) {
        entries.add(_ReviewEntry(review));
      }
      if (entries.isNotEmpty) {
        result.add(_VisibleDay(date: day.date, entries: entries));
      }
    }
    return result;
  }

  void _pickFilter(_ActedFilter filter) {
    if (_filter == filter) return;
    HapticFeedback.selectionClick();
    setState(() => _filter = filter);
  }

  void _pickMood(_MoodFilter filter) {
    if (_moodFilter == filter) return;
    HapticFeedback.selectionClick();
    setState(() => _moodFilter = filter);
  }

  void _pickView(RecordsView view) {
    if (_view == view) return;
    HapticFeedback.selectionClick();
    FocusScope.of(context).unfocus();
    setState(() => _view = view);
  }

  void _clearQuery() {
    _searchCtrl.clear();
    setState(() => _query = '');
  }

  void _clearFilters() {
    HapticFeedback.selectionClick();
    _searchCtrl.clear();
    setState(() {
      _query = '';
      _filter = _ActedFilter.all;
      _moodFilter = _MoodFilter.all;
    });
  }

  // ------------------------------------------------------------ 改 / 删

  /// 当天改了 / 删了一笔之后，按最新记录核对复盘里的条数与「忍住了」次数
  ///（卡片墙上的卡、复盘条目的关键结果都跟着变）
  static DayNotes _dayWithNotes(DayNotes day, List<TodayNote> notes) {
    final next = List<TodayNote>.unmodifiable(notes);
    final review = day.review;
    return DayNotes(
      date: day.date,
      notes: next,
      review: review?.recount(
        records: next.length,
        held: next
            .where(
              (n) =>
                  n.kind == NoteKind.hold ||
                  (n.kind == NoteKind.urge && n.acted != true),
            )
            .length,
      ),
      feel: day.feel,
    );
  }

  Future<void> _openNote(DateTime day, int index, TodayNote before) async {
    HapticFeedback.selectionClick();
    final recent = await widget.onRecentTickers?.call() ?? const <String>[];
    if (!mounted) return;
    final result = await showNoteDetailSheet(
      context,
      note: before,
      recentTickers: recent,
    );
    if (result == null || !mounted) return;
    switch (result) {
      case NoteDetailSaved(:final note):
        setState(() {
          _days = [
            for (final d in _days)
              if (dateKey(d.date) == dateKey(day))
                _dayWithNotes(d, [...d.notes]..[index] = note)
              else
                d,
          ];
        });
        final onUpdate = widget.onUpdate;
        if (onUpdate != null) unawaited(onUpdate(day, before, note));
        _toast(l10n('已更新这一笔'));
      case NoteDetailDeleted():
        setState(() {
          _days = [
            for (final d in _days)
              if (dateKey(d.date) == dateKey(day))
                if (d.notes.length > 1 || d.review != null)
                  _dayWithNotes(d, [...d.notes]..removeAt(index))
                else
                  null
              else
                d,
          ].whereType<DayNotes>().toList(growable: false);
        });
        final onDelete = widget.onDelete;
        if (onDelete != null) unawaited(onDelete(day, before));
        _toast(l10n('删掉了这一笔'));
    }
  }

  /// 点复盘条目 → 打开「那天的复盘」只读详情
  Future<void> _openReview(DateTime day, ReviewSummary review) async {
    HapticFeedback.selectionClick();
    await showReviewDetailSheet(context, date: day, review: review);
  }

  /// 打开标签管理页；有增删改就重新读一遍全部记录，刷新时间线里的标签
  Future<void> _openTags() async {
    final onManageTags = widget.onManageTags;
    if (onManageTags == null) return;
    HapticFeedback.selectionClick();
    final changed = await onManageTags();
    if (!changed || !mounted) return;
    final days = await widget.onReloadDays?.call() ?? const <DayNotes>[];
    if (!mounted) return;
    setState(() {
      _days = [
        for (final day in days)
          DayNotes(
            date: day.date,
            notes: List.unmodifiable(day.notes),
            review: day.review,
            feel: day.feel,
          ),
      ];
    });
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message, textAlign: TextAlign.center),
          duration: const Duration(milliseconds: 1500),
          width: 300,
        ),
      );
  }

  // ------------------------------------------------------------ 界面

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    final visible = _visibleDays();
    final shown = visible.fold<int>(0, (sum, day) => sum + day.entries.length);

    return Scaffold(
      key: const ValueKey('all-records-page'),
      backgroundColor: Paper.paper,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeader(shown),
            _buildViewSwitch(),
            Expanded(child: _buildCurrentView(bottom, visible)),
          ],
        ),
      ),
    );
  }

  /// 按当前视图渲染：时间线 / 卡片墙 / 日历 / 情绪年轮 / 洞察 / 周月报。
  /// 后四者共用同一份 [JournalStats]（运行时从当前记录计算，不落库）。
  Widget _buildCurrentView(double bottom, List<_VisibleDay> visible) {
    switch (_view) {
      case RecordsView.wall:
        return CardWallView(
          key: const ValueKey('card-wall-view'),
          days: _days,
          today: widget.today,
          todayCardNo: widget.todayCardNo,
          loadCover: widget.loadCover,
        );
      case RecordsView.calendar:
      case RecordsView.wheel:
      case RecordsView.insights:
      case RecordsView.report:
        final stats = JournalStats(
          _days,
          today: widget.today,
          decisions: widget.decisions,
        );
        return switch (_view) {
          RecordsView.calendar => CalendarView(
            key: const ValueKey('calendar-view-host'),
            stats: stats,
            today: widget.today,
          ),
          RecordsView.wheel => MoodWheelView(
            key: const ValueKey('mood-wheel-view-host'),
            stats: stats,
            today: widget.today,
          ),
          RecordsView.insights => InsightsView(
            key: const ValueKey('insights-view-host'),
            stats: stats,
            today: widget.today,
          ),
          RecordsView.report => ReportView(
            key: const ValueKey('report-view-host'),
            stats: stats,
            today: widget.today,
          ),
          _ => const SizedBox.shrink(),
        };
      case RecordsView.timeline:
        return _buildTimeline(bottom, visible);
    }
  }

  /// 时间线视图：统计卡 + 搜索 + 筛选 + 按日分组（盘中记录 + 混排复盘）
  Widget _buildTimeline(double bottom, List<_VisibleDay> visible) {
    return ListView(
      key: const ValueKey('all-records-list'),
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      padding: EdgeInsets.fromLTRB(22, 8, 22, bottom + 36),
      children: [
        if (_urgeCount > 0) ...[_buildSummary(), const SizedBox(height: 14)],
        _buildSearch(),
        const SizedBox(height: 10),
        _buildFilters(),
        const SizedBox(height: 8),
        _buildMoodFilters(),
        const SizedBox(height: 14),
        if (visible.isEmpty)
          _buildEmpty()
        else ...[
          for (var i = 0; i < visible.length; i++) ...[
            if (i > 0) const SizedBox(height: 14),
            _buildDay(visible[i]),
          ],
          const SizedBox(height: 18),
          Text(
            l10n('点任意一条，可修改或补答「真的下单了吗？」'),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10.5,
              letterSpacing: .3,
              color: Paper.ink3,
            ),
          ),
        ],
      ],
    );
  }

  /// 顶部六视图切换：时间线 / 日历 / 年轮 / 洞察 / 周月报 / 卡片墙。
  /// 窄屏用一行六段（短标签），宽屏仍可读。
  Widget _buildViewSwitch() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Container(
        height: 38,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: const Color(0xFFEBE3D4),
          borderRadius: BorderRadius.circular(19),
        ),
        child: Row(
          children: [
            for (final view in RecordsView.values)
              Expanded(
                child: _ViewSegment(
                  key: ValueKey('all-view-${view.name}'),
                  label: view.label,
                  selected: _view == view,
                  onTap: () => _pickView(view),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(int shown) {
    final String subtitle;
    if (_view == RecordsView.wall) {
      final wall = _reviewedDays;
      final full = wall.where((d) => d.review!.isFull).length;
      final simple = wall.length - full;
      subtitle = [
        l10n('共 {n} 张', {'n': wall.length}),
        if (full > 0) l10n('完整 {n}', {'n': full}),
        if (simple > 0) l10n('简版 {n}', {'n': simple}),
      ].join(' · ');
    } else if (_view == RecordsView.calendar) {
      subtitle = l10n('按情绪 / 体感上色 · 点某天看详情');
    } else if (_view == RecordsView.wheel) {
      subtitle = l10n('一年的情绪心电 · 点一格看那天');
    } else if (_view == RecordsView.insights) {
      subtitle = l10n('全部本地计算 · 记得越多越清楚');
    } else if (_view == RecordsView.report) {
      subtitle = l10n('周报 / 月报 · 本地生成');
    } else {
      subtitle = _isFiltering
          ? l10n('筛出 {shown} 条 / 共 {total} 条', {'shown': shown, 'total': _totalCount})
          : l10n('共 {total} 条 · 按日期倒序', {'total': _totalCount});
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 22, 6),
      child: Row(
        children: [
          Semantics(
            button: true,
            label: l10n('返回今日'),
            child: GestureDetector(
              key: const ValueKey('all-back'),
              behavior: HitTestBehavior.opaque,
              onTap: () {
                HapticFeedback.selectionClick();
                Navigator.of(context).maybePop();
              },
              child: SizedBox(
                width: 42,
                height: 42,
                child: Center(
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFFEFE8DA),
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 15,
                      color: Paper.ink2,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n('全部记录'),
                  style: AppText.serif(21, letterSpacing: 1.5, height: 1.15),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  key: const ValueKey('all-subtitle'),
                  style: const TextStyle(
                    fontSize: 11,
                    letterSpacing: .5,
                    color: Paper.ink3,
                  ),
                ),
              ],
            ),
          ),
          if (widget.onManageTags != null)
            Semantics(
              button: true,
              label: l10n('标签管理'),
              child: GestureDetector(
                key: const ValueKey('all-manage-tags'),
                behavior: HitTestBehavior.opaque,
                onTap: _openTags,
                child: SizedBox(
                  width: 42,
                  height: 42,
                  child: Center(
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(0xFFEFE8DA),
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.sell_outlined,
                        size: 16,
                        color: Paper.ink2,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// 「手痒之后，真的下单了吗？」统计卡：没下单 / 下单了 / 还没答 + 比例条
  Widget _buildSummary() {
    final urge = _urgeCount;
    final yes = _yesCount;
    final no = _noCount;
    final unanswered = _unansweredCount;
    final ratio = (yes * 100 / urge).round();
    final segments = <({int flex, Color color})>[
      if (no > 0) (flex: no, color: const Color(0xFF7FAE9E)),
      if (yes > 0) (flex: yes, color: const Color(0xFFD6994B)),
      if (unanswered > 0) (flex: unanswered, color: const Color(0xFFDCD3C2)),
    ];

    return Container(
      key: const ValueKey('all-summary'),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 15),
      decoration: BoxDecoration(
        color: Paper.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Paper.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(
                  l10n('手痒之后，真的下单了吗？'),
                  style: TextStyle(
                    fontSize: 12,
                    letterSpacing: .5,
                    color: Paper.ink2,
                  ),
                ),
              ),
              Text(
                l10n('动手 {yes} / {urge} 次 · {ratio}%', {'yes': yes, 'urge': urge, 'ratio': ratio}),
                key: const ValueKey('all-summary-ratio'),
                style: AppText.mono(10.5, color: Paper.ink3),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _Stat(
                  key: const ValueKey('all-stat-no'),
                  count: no,
                  label: l10n('没下单'),
                  color: const Color(0xFF3C7055),
                ),
              ),
              Expanded(
                child: _Stat(
                  key: const ValueKey('all-stat-yes'),
                  count: yes,
                  label: l10n('下单了'),
                  color: const Color(0xFF9A6B2B),
                ),
              ),
              Expanded(
                child: _Stat(
                  key: const ValueKey('all-stat-unanswered'),
                  count: unanswered,
                  label: l10n('还没答'),
                  color: Paper.ink2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: SizedBox(
              height: 6,
              child: Row(
                children: [
                  for (var i = 0; i < segments.length; i++) ...[
                    if (i > 0) const SizedBox(width: 2),
                    Expanded(
                      flex: segments[i].flex,
                      child: Container(color: segments[i].color),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearch() {
    return Container(
      height: 44,
      padding: const EdgeInsets.only(left: 14, right: 6),
      decoration: BoxDecoration(
        color: Paper.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Paper.hairline),
      ),
      child: Row(
        children: [
          const Icon(Icons.search_rounded, size: 18, color: Paper.ink3),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              key: const ValueKey('all-search'),
              controller: _searchCtrl,
              onChanged: (value) => setState(() => _query = value),
              textInputAction: TextInputAction.search,
              style: const TextStyle(fontSize: 13.5, color: Paper.ink),
              decoration: InputDecoration(
                hintText: l10n('搜记录里的字、标签、标的'),
                hintStyle: TextStyle(fontSize: 13, color: Paper.ink3),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          if (_query.isNotEmpty)
            Semantics(
              button: true,
              label: l10n('清空搜索'),
              child: GestureDetector(
                key: const ValueKey('all-search-clear'),
                behavior: HitTestBehavior.opaque,
                onTap: _clearQuery,
                child: const SizedBox(
                  width: 36,
                  height: 36,
                  child: Center(
                    child: Icon(
                      Icons.cancel_rounded,
                      size: 17,
                      color: Paper.ink3,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final filter in _ActedFilter.values)
          _FilterChip(
            key: ValueKey('all-filter-${filter.name}'),
            label: filter.label,
            count: _countOf(filter),
            selected: _filter == filter,
            onTap: () => _pickFilter(filter),
          ),
      ],
    );
  }

  /// 按情绪筛选：全部 + 5 档情绪，chip 上带情绪色点和条数
  Widget _buildMoodFilters() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final filter in _MoodFilter.values)
          _MoodFilterChip(
            key: ValueKey('all-mood-${filter.mood?.name ?? 'all'}'),
            label: filter.label,
            count: _moodCount(filter),
            color: filter.mood?.color,
            selected: _moodFilter == filter,
            onTap: () => _pickMood(filter),
          ),
      ],
    );
  }

  Widget _buildEmpty() {
    final hasAny = _totalCount > 0;
    return Padding(
      padding: const EdgeInsets.only(top: 44, bottom: 20),
      child: Column(
        children: [
          Text(
            hasAny ? l10n('没有符合条件的记录') : l10n('还没有记录'),
            key: const ValueKey('all-empty'),
            style: AppText.serif(20, color: Paper.ink2, letterSpacing: 1),
          ),
          const SizedBox(height: 8),
          Text(
            hasAny ? l10n('换个关键词，或者把筛选清掉') : l10n('回今日页，手痒了就记一笔'),
            style: const TextStyle(
              fontSize: 12,
              letterSpacing: .3,
              color: Paper.ink3,
            ),
          ),
          if (hasAny)
            Semantics(
              button: true,
              label: l10n('清除搜索和筛选'),
              child: GestureDetector(
                key: const ValueKey('all-clear-filters'),
                behavior: HitTestBehavior.opaque,
                onTap: _clearFilters,
                child: Container(
                  constraints: const BoxConstraints(minHeight: 44),
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  alignment: Alignment.center,
                  child: Text(
                    l10n('清除搜索和筛选'),
                    style: TextStyle(
                      fontSize: 12.5,
                      decoration: TextDecoration.underline,
                      decorationColor: Paper.muted,
                      color: Paper.sub,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDay(_VisibleDay day) {
    final isToday = dateKey(day.date) == dateKey(widget.today);
    return Column(
      key: ValueKey('all-day-${dateKey(day.date)}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, right: 4, bottom: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                fullDateLabel(day.date),
                style: const TextStyle(
                  fontSize: 12,
                  letterSpacing: .8,
                  color: Paper.ink2,
                ),
              ),
              if (isToday) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Paper.pill,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    l10n('今天'),
                    style: TextStyle(
                      fontSize: 10,
                      height: 1.2,
                      color: Paper.ink2,
                    ),
                  ),
                ),
              ],
              const Spacer(),
              Text(
                l10n('{n} 条', {'n': day.entries.length}),
                style: const TextStyle(fontSize: 11, color: Paper.ink3),
              ),
            ],
          ),
        ),
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Container(
            decoration: BoxDecoration(
              color: Paper.card,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Paper.hairline),
            ),
            child: Column(
              children: [
                for (var i = 0; i < day.entries.length; i++)
                  switch (day.entries[i]) {
                    _NoteEntry(:final index, :final note) => _RecordTile(
                      key: ValueKey('all-note-${dateKey(day.date)}-$index'),
                      note: note,
                      first: i == 0,
                      onTap: () => _openNote(day.date, index, note),
                    ),
                    _ReviewEntry(:final review) => _ReviewTile(
                      key: ValueKey('all-review-${dateKey(day.date)}'),
                      date: day.date,
                      review: review,
                      first: i == 0,
                      onTap: () => _openReview(day.date, review),
                    ),
                  },
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// 筛选后当天要显示的一条：盘中记录或复盘条目
sealed class _RecordEntry {
  const _RecordEntry();
}

class _NoteEntry extends _RecordEntry {
  const _NoteEntry({required this.index, required this.note});

  /// 它在当天完整记录里的位置
  final int index;
  final TodayNote note;
}

class _ReviewEntry extends _RecordEntry {
  const _ReviewEntry(this.review);

  final ReviewSummary review;
}

class _VisibleDay {
  const _VisibleDay({required this.date, required this.entries});

  final DateTime date;
  final List<_RecordEntry> entries;
}

/// 顶部「时间线 / 卡片墙」切换的一段
class _ViewSegment extends StatelessWidget {
  const _ViewSegment({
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
      label: l10n('{label} 视图', {'label': label}),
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
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              height: 1.2,
              fontWeight: FontWeight.w600,
              letterSpacing: .2,
              color: selected ? Paper.paper : Paper.sub,
            ),
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    super.key,
    required this.count,
    required this.label,
    required this.color,
  });

  final int count;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$count', style: AppText.serif(26, color: color, height: 1.05)),
        const SizedBox(height: 3),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            letterSpacing: .5,
            color: Paper.muted,
          ),
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    super.key,
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: l10n('{label} {count} 条', {'label': label, 'count': count}),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOut,
          constraints: const BoxConstraints(minHeight: 34),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? Paper.ink : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? Paper.ink : const Color(0x21241F1A),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  height: 1.2,
                  fontWeight: FontWeight.w500,
                  color: selected ? Paper.paper : Paper.sub,
                ),
              ),
              const SizedBox(width: 5),
              Text(
                '$count',
                style: AppText.mono(
                  10.5,
                  color: selected
                      ? Paper.paper.withValues(alpha: .72)
                      : Paper.ink3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 按情绪筛选的一个 chip：情绪色点 + 名字 + 条数
class _MoodFilterChip extends StatelessWidget {
  const _MoodFilterChip({
    super.key,
    required this.label,
    required this.count,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final Color? color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: l10n('{label} {count} 条', {'label': label, 'count': count}),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOut,
          constraints: const BoxConstraints(minHeight: 34),
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? Paper.ink : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? Paper.ink : const Color(0x21241F1A),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Container(
                width: 8,
                height: 8,
                margin: const EdgeInsets.only(right: 6),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color ?? Paper.ink3,
                ),
              ),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  height: 1.2,
                  fontWeight: FontWeight.w500,
                  color: selected ? Paper.paper : Paper.sub,
                ),
              ),
              const SizedBox(width: 5),
              Text(
                '$count',
                style: AppText.mono(
                  10.5,
                  color: selected
                      ? Paper.paper.withValues(alpha: .72)
                      : Paper.ink3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 全部记录里的一笔：时间 + 类型徽章 + 正文 + 标签 +「真的下单了吗？」回答
class _RecordTile extends StatelessWidget {
  const _RecordTile({
    super.key,
    required this.note,
    required this.first,
    required this.onTap,
  });

  final TodayNote note;
  final bool first;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final String? answerLine = switch (note) {
      TodayNote(kind: NoteKind.urge, acted: true) => l10n('真的下单了吗？ · 下单了'),
      TodayNote(kind: NoteKind.urge, acted: false) => l10n('真的下单了吗？ · 没有，忍住了'),
      TodayNote(kind: NoteKind.urge, acted: null) => l10n('真的下单了吗？ · 还没答，点开补答'),
      _ => null,
    };
    final answerColor = switch (note.acted) {
      true => const Color(0xFF9A6B2B),
      false => const Color(0xFF3C7055),
      null => const Color(0xFF9A6B2B),
    };

    return Semantics(
      button: true,
      label: l10n('查看这一笔 {time}', {'time': note.time}),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
          decoration: BoxDecoration(
            border: first
                ? null
                : const Border(top: BorderSide(color: Paper.hairline)),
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
                            for (final tag in note.tags)
                              NoteTagPill(label: tag),
                          ],
                        ),
                      ),
                    if (answerLine != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Row(
                          children: [
                            Container(
                              width: 5,
                              height: 5,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: answerColor.withValues(alpha: .75),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                answerLine,
                                style: TextStyle(
                                  fontSize: 11,
                                  height: 1.3,
                                  letterSpacing: .2,
                                  color: answerColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(left: 4, top: 2),
                child: Icon(
                  Icons.chevron_right_rounded,
                  size: 16,
                  color: Paper.ink3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 全部记录里的一条复盘（混排在当天盘中记录之后）：
/// 情绪底色 + 复盘徽章（完整 / 简版）+ 一个词 / 一句话 + 关键结果
class _ReviewTile extends StatelessWidget {
  const _ReviewTile({
    super.key,
    required this.date,
    required this.review,
    required this.first,
    required this.onTap,
  });

  final DateTime date;
  final ReviewSummary review;

  /// 是不是当天第一条（第一条不加分隔线）
  final bool first;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final mood = review.mood;
    final discipline = review.disciplineChoice;
    final disciplineText =
        discipline?.label ??
        (review.discipline == '—' ? l10n('未答') : review.discipline);
    final meta = <String>[
      l10n('情绪 · {mood}', {'mood': mood.label}),
      l10n('纪律 · {text}', {'text': disciplineText}),
      l10n('{records} 笔 · 忍住了 {held} 次', {'records': review.records, 'held': review.held}),
      if (review.score != null) l10n('自评 {score}/10', {'score': review.score}),
    ];

    return Semantics(
      button: true,
      label: l10n('查看 {date} 复盘', {'date': monthDayLabel(date)}),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 13, 8, 13),
          decoration: BoxDecoration(
            color: mood.color.withValues(alpha: .07),
            border: first
                ? null
                : const Border(top: BorderSide(color: Paper.hairline)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 38,
                child: Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    l10n('收盘后'),
                    style: AppText.serif(
                      11,
                      color: mood.color,
                      height: 1.3,
                      letterSpacing: .5,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 1.5,
                          ),
                          decoration: BoxDecoration(
                            color: Paper.ink,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            l10n('复盘'),
                            style: TextStyle(
                              fontSize: 10.5,
                              height: 1.2,
                              letterSpacing: .5,
                              color: Paper.paper,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          review.isFull
                              ? l10n('完整复盘')
                              : l10n('简版复盘'),
                          style: const TextStyle(
                            fontSize: 10.5,
                            letterSpacing: .4,
                            color: Paper.ink3,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 7),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          review.word,
                          style: AppText.serif(
                            18,
                            height: 1.25,
                            letterSpacing: .5,
                          ),
                        ),
                        if (review.quote.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              review.quote,
                              style: const TextStyle(
                                fontSize: 13.5,
                                height: 1.45,
                                color: Paper.ink,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 7),
                    Text(
                      meta.join(' · '),
                      style: const TextStyle(
                        fontSize: 11,
                        height: 1.3,
                        letterSpacing: .2,
                        color: Paper.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(left: 4, top: 2),
                child: Icon(
                  Icons.chevron_right_rounded,
                  size: 16,
                  color: Paper.ink3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
