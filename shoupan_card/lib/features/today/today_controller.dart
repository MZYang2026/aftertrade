import 'package:flutter/foundation.dart';

import '../../theme/pattern_assets.dart';
import '../../data/journal_repository.dart';
import '../../utils/dates.dart';
import '../review/cover_store.dart';
import 'today_models.dart';
import '../../l10n/app_locale.dart';

/// 今日页状态。
///
/// 传入 [journal] 时每次状态变化都写入本地库（Drift 的 `day_log`）；
/// 不传则只留在内存（单元测试 / 走查用）。
class TodayController extends ChangeNotifier {
  TodayController({
    DateTime? date,
    TodayPhase phase = TodayPhase.intraday,
    FeelPattern? feel = FeelPattern.crash,
    List<TodayNote>? notes,
    ReviewSummary? review,
    this.streakDays = 12,
    this.cardNo = '0012',
    JournalRepository? journal,
    bool hasReview = false,
  }) : date = date ?? DateTime.now(),
       _phase = phase,
       _feel = feel,
       _notes = List.unmodifiable(notes ?? demoNotes),
       _review = review ?? demoReview,
       _hasReview = hasReview || review != null,
       _journal = journal;

  /// 冷启动用：从本地库读回来的 [day] 构造；[day] 为 null 表示当天还没有记录
  factory TodayController.fromDay({
    required DateTime date,
    DaySnapshot? day,
    JournalRepository? journal,
    int streakDays = 12,
    String cardNo = '0012',
  }) {
    final controller = TodayController(
      date: date,
      phase: day?.phase ?? TodayPhase.intraday,
      feel: day?.feel,
      notes: day?.notes ?? const [],
      review: day?.review,
      streakDays: streakDays,
      cardNo: cardNo,
      journal: journal,
    );
    // 库里没有 mood 时 review 只是占位（demoReview），不算已复盘
    controller._hasReview = day?.review != null;
    return controller;
  }

  final DateTime date;
  final int streakDays;
  final String cardNo;

  final JournalRepository? _journal;

  /// 本地库入口（标签管理等独立页需要直接读写）
  JournalRepository? get journal => _journal;

  TodayPhase _phase;
  FeelPattern? _feel;
  List<TodayNote> _notes;
  ReviewSummary _review;
  bool _hasReview;
  Uint8List? _coverBytes;
  Future<void> _pendingWrite = Future.value();

  /// 当前这份总结是否真的封存过（区别于没复盘时的占位 demoReview）
  bool get hasReview => _hasReview;

  /// 等待已排队的本地库写入完成（测试 / 核对落库结果用）
  Future<void> flush() => _pendingWrite;

  TodayPhase get phase => _phase;

  /// 当前盘后卡封面截图的字节（运行时从 [CoverStore] 读出 / 封存时写入；
  /// 数据库里只存 [ReviewSummary.coverPath]）
  Uint8List? get coverBytes => _coverBytes;

  /// 今日体感（可空：不选也行）
  FeelPattern? get feel => _feel;

  List<TodayNote> get notes => _notes;

  ReviewSummary get review => _review;

  /// 「忍住了」次数：记了「忍住」+ 记了「手痒」但没动手
  /// （「手痒」答了「下单了」的不算；没答的按没动手算）
  int get heldCount => _notes
      .where(
        (n) =>
            n.kind == NoteKind.hold ||
            (n.kind == NoteKind.urge && n.acted != true),
      )
      .length;

  void setPhase(TodayPhase phase) {
    if (_phase == phase) return;
    _phase = phase;
    notifyListeners();
    _persist();
  }

  /// 点一下选中，再点一下清空
  void toggleFeel(FeelPattern feel) {
    _feel = _feel == feel ? null : feel;
    notifyListeners();
    _persist();
  }

  /// 追加一条盘中记录（快速记录面板接入后用）
  void addNote(TodayNote note) {
    _notes = List.unmodifiable([..._notes, note]);
    _syncReviewCounts();
    notifyListeners();
    final journal = _journal;
    if (journal == null) return;
    _pendingWrite = _pendingWrite.then((_) async {
      try {
        await journal.addNote(date, note);
      } catch (error) {
        debugPrint('盘后：写入盘中记录失败（$error）');
      }
    });
  }

  /// 修改时间线里的一条记录（[index] 是它在 [notes] 里的位置）：
  /// 事后改文字 / 情绪 / 标签 / 类型，或补答、改答「真的下单了吗？」。
  ///
  /// 只更新库里对应的那一行；已复盘时卡上的条数与「忍住了」次数跟着变。
  void updateNote(int index, TodayNote note) {
    if (index < 0 || index >= _notes.length) return;
    final before = _notes[index];
    _notes = List.unmodifiable([..._notes]..[index] = note);
    _syncReviewCounts();
    notifyListeners();
    final journal = _journal;
    if (journal == null) return;
    _pendingWrite = _pendingWrite.then((_) async {
      try {
        await journal.updateNote(date, before, note);
      } catch (error) {
        debugPrint('盘后：修改盘中记录失败（$error）');
      }
    });
  }

  /// 删除时间线里的一条记录（[index] 是它在 [notes] 里的位置）。
  ///
  /// 手痒后「真的下单了吗？」的回答存在同一行记录上，随这一行一起删掉。
  void removeNote(int index) {
    if (index < 0 || index >= _notes.length) return;
    final removed = _notes[index];
    _notes = List.unmodifiable([..._notes]..removeAt(index));
    _syncReviewCounts();
    notifyListeners();
    final journal = _journal;
    if (journal == null) return;
    _pendingWrite = _pendingWrite.then((_) async {
      try {
        await journal.deleteNote(date, removed);
      } catch (error) {
        debugPrint('盘后：删除盘中记录失败（$error）');
      }
    });
  }

  /// 已复盘时，卡上的条数与「忍住了」次数跟着记录增删 / 补答实时同步
  ///（`day_log` 不存这两个数，冷启动读回时也按当天 `note` 重新统计）
  void _syncReviewCounts() {
    if (!_hasReview) return;
    final records = _notes.length;
    final held = heldCount;
    if (_review.records == records && _review.held == held) return;
    _review = _review.recount(records: records, held: held);
  }

  // ------------------------------------------------------------ 全部记录页

  /// 全部记录页 / 卡片墙：读出所有天的盘中记录与复盘（按日期倒序）；
  /// 没接本地库时只有今天这一组
  Future<List<DayNotes>> loadAllDays() async {
    await _pendingWrite;
    final journal = _journal;
    if (journal == null) {
      return [
        DayNotes(
          date: date,
          notes: _notes,
          review: _hasReview ? _review : null,
          feel: _feel,
        ),
      ];
    }
    return journal.loadAllNotes();
  }

  /// 录入面板候选标的：从本机已有记录里聚合，没有库时用今天内存里的记录。
  Future<List<String>> loadRecentTickers({int limit = 8}) async {
    final journal = _journal;
    if (journal == null) {
      final counts = <String, int>{};
      for (final note in _notes) {
        final ticker = note.ticker?.trim();
        if (ticker == null || ticker.isEmpty) continue;
        counts[ticker] = (counts[ticker] ?? 0) + 1;
      }
      final sorted = counts.keys.toList()
        ..sort((a, b) => counts[b]!.compareTo(counts[a]!));
      return sorted.take(limit).toList(growable: false);
    }
    await _pendingWrite;
    return journal.loadRecentTickers(limit: limit);
  }

  /// 标签管理改名 / 删除后，重新从库里读今天的记录刷新内存（标签可能被摘掉 / 改过）。
  /// 没有本地库时无需刷新（内存就是唯一数据源）。
  Future<void> reloadNotes() async {
    final journal = _journal;
    if (journal == null) return;
    await _pendingWrite;
    final notes = await journal.loadNotes(date);
    if (!identical(_notes, notes)) {
      _notes = List.unmodifiable(notes);
      notifyListeners();
    }
  }

  /// 全部记录页里改任意一天的一笔：
  /// 改的是今天 → 走 [updateNote]，今日页与盘后卡上的条数 / 忍住了同步；
  /// 改的是往日 → 直接落库（不动今天的内存状态）。
  Future<void> updateNoteOn(DateTime day, TodayNote before, TodayNote after) {
    if (dateKey(day) == dateKey(date)) {
      final index = _indexOfNote(before);
      if (index >= 0) updateNote(index, after);
      return Future.value();
    }
    final journal = _journal;
    if (journal == null) return Future.value();
    return _queueWrite(
      l10n('修改盘中记录失败'),
      () => journal.updateNote(day, before, after),
    );
  }

  /// 全部记录页里删任意一天的一笔：
  /// 删的是今天 → 走 [removeNote]（「真的下单了吗？」的回答随行一起删）；
  /// 删的是往日 → 直接落库。
  Future<void> removeNoteOn(DateTime day, TodayNote note) {
    if (dateKey(day) == dateKey(date)) {
      final index = _indexOfNote(note);
      if (index >= 0) removeNote(index);
      return Future.value();
    }
    final journal = _journal;
    if (journal == null) return Future.value();
    return _queueWrite(
      l10n('删除盘中记录失败'),
      () => journal.deleteNote(day, note),
    );
  }

  /// 按全部可见字段找记录（与仓储层定位一行的规则一致）
  int _indexOfNote(TodayNote target) {
    return _notes.indexWhere(
      (n) =>
          n.time == target.time &&
          n.kind == target.kind &&
          n.text == target.text &&
          n.mood == target.mood &&
          n.acted == target.acted &&
          n.ticker == target.ticker &&
          listEquals(n.tags, target.tags),
    );
  }

  /// 排进串行写库队列（失败只打日志，不打断交互）
  Future<void> _queueWrite(String label, Future<Object?> Function() action) {
    final next = _pendingWrite.then((_) async {
      try {
        await action();
      } catch (error) {
        debugPrint('盘后：$label（$error）');
      }
    });
    _pendingWrite = next;
    return next;
  }

  /// 复盘向导封存后回写总结，并进入「已复盘」态（首次与修改共用）。
  ///
  /// [coverBytes] 是封面在本机运行时用的字节（移除封面 / 没有封面时传 null）；
  /// 落盘与相对路径由调用方通过 [CoverStore] 处理。
  void completeReview(ReviewSummary summary, {Uint8List? coverBytes}) {
    _review = summary;
    _hasReview = true;
    _coverBytes = summary.coverPath == null ? null : coverBytes;
    _phase = TodayPhase.reviewed;
    notifyListeners();
    _persist();
  }

  /// 把当前状态写进 `day_log`（按顺序串行；失败只打日志，不打断交互）
  void _persist() {
    final journal = _journal;
    if (journal == null) return;
    _pendingWrite = _pendingWrite.then((_) async {
      try {
        await journal.saveDay(
          date,
          phase: _phase,
          feel: _feel,
          review: _hasReview ? _review : null,
        );
      } catch (error) {
        debugPrint('盘后：写入本地库失败（$error）');
      }
    });
  }

  /// 从本机文件仓库读回当前盘后卡的封面字节（冷启动 / 模拟从数据库恢复时用）；
  /// 文件已丢失时置空（卡片退回大情绪图案）。
  Future<void> restoreCover(CoverStore store) async {
    final path = _review.coverPath;
    if (path == null) {
      _coverBytes = null;
      return;
    }
    final bytes = await store.read(path);
    if (bytes == _coverBytes) return;
    _coverBytes = bytes;
    notifyListeners();
  }

  static final demoNotes = [
    TodayNote(
      time: '09:47',
      kind: NoteKind.urge,
      text: l10n('想追一下，但没动'),
      tags: [l10n('追高'), 'FOMO'],
      ticker: '601318',
    ),
    TodayNote(
      time: '10:52',
      kind: NoteKind.hold,
      text: l10n('把软件关了，去倒了杯水'),
      tags: [l10n('按计划')],
    ),
    TodayNote(
      time: '13:31',
      kind: NoteKind.thought,
      text: l10n('跌成这样，是不是该抄底？'),
      ticker: '000858',
    ),
  ];

  static final demoReview = ReviewSummary(
    mood: MoodPattern.restless,
    word: l10n('忍'),
    quote: l10n('又跌了。没割，也没加。'),
    records: 3,
    held: 2,
    discipline: l10n('守'),
  );
}
