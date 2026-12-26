import '../../theme/pattern_assets.dart';
import '../../utils/dates.dart';
import '../settings/decision_models.dart';
import '../today/today_models.dart';

/// 周报 / 月报的统计周期
enum ReportPeriod { week, month }

/// 沉淀页派生指标的运行时计算（PRD §6：streak / 年轮 / 洞察 / 周报全部运行时算，不落库）。
///
/// 输入是「全部记录」页同一份 [DayNotes]（按日期倒序，含每天盘中记录、复盘、体感），
/// 纯 Dart、无 Flutter 依赖，便于单测。所有百分比用 0–1 的小数表示，展示层再乘 100。
class JournalStats {
  JournalStats(this.days, {required this.today, this.decisions = const []})
    : _byDate = {for (final d in days) dateKey(d.date): d};

  /// 全部天（按日期倒序）
  final List<DayNotes> days;

  /// 今天（算 streak / 默认周期用）
  final DateTime today;

  /// 决策日志（`position` 表）：跨资产洞察按资产类别归组用。
  /// 只用来归类与计数，不参与盈亏、行情等任何计算。
  final List<DecisionEntry> decisions;

  final Map<String, DayNotes> _byDate;

  DayNotes? dayOn(DateTime date) => _byDate[dateKey(date)];

  bool hasRecordOn(DateTime date) {
    final d = dayOn(date);
    return d != null && (d.notes.isNotEmpty || d.review != null);
  }

  /// 当天情绪：优先复盘情绪，没复盘时取盘中记录里第一个选了情绪的
  MoodPattern? moodOn(DateTime date) {
    final d = dayOn(date);
    if (d == null) return null;
    final review = d.review;
    if (review != null) return review.mood;
    for (final note in d.notes) {
      if (note.mood != null) return note.mood;
    }
    return null;
  }

  FeelPattern? feelOn(DateTime date) => dayOn(date)?.feel;

  /// 有记录或有复盘的天（streak 按这些天算，PRD §15.2 删掉交易日概念）
  List<DayNotes> get activeDays => [
    for (final d in days)
      if (d.notes.isNotEmpty || d.review != null) d,
  ];

  List<DayNotes> get reviewedDays => [
    for (final d in days)
      if (d.review != null) d,
  ];

  Iterable<TodayNote> get _allNotes => days.expand((d) => d.notes);

  // ------------------------------------------------------------ 分布

  /// 情绪分布（按复盘 mood 统计，冷静→上头顺序），无复盘的天不计
  List<({MoodPattern mood, int count})> get moodDistribution => [
    for (final mood in MoodPattern.values)
      (
        mood: mood,
        count: reviewedDays.where((d) => d.review!.mood == mood).length,
      ),
  ];

  /// 体感分布（按天统计，没选体感的天不计）
  List<({FeelPattern feel, int count})> get feelDistribution => [
    for (final feel in FeelPattern.values)
      (feel: feel, count: days.where((d) => d.feel == feel).length),
  ];

  // ------------------------------------------------------------ 手痒 · 纪律

  /// 「手痒之后，真的下单了吗？」：全部手痒记录里answered 的分布
  ({int total, int yes, int no, int unanswered, double actRate}) get urgeStats {
    final urges = _allNotes.where((n) => n.kind == NoteKind.urge).toList();
    final yes = urges.where((n) => n.acted == true).length;
    final no = urges.where((n) => n.acted == false).length;
    final unanswered = urges.where((n) => n.acted == null).length;
    final answered = yes + no;
    return (
      total: urges.length,
      yes: yes,
      no: no,
      unanswered: unanswered,
      // 动手比例只在「答了」的手痒里算，没答的不算分母
      actRate: answered == 0 ? 0 : yes / answered,
    );
  }

  /// 纪律率：完整复盘里第 3 问的选择（守 / 半 / 破）
  ({int kept, int half, int broken, int total, double keptRate})
  get disciplineStats {
    var kept = 0;
    var half = 0;
    var broken = 0;
    for (final d in reviewedDays) {
      final choice = d.review!.disciplineChoice;
      if (choice == null) continue;
      switch (choice) {
        case Discipline.kept:
          kept++;
        case Discipline.half:
          half++;
        case Discipline.broken:
          broken++;
      }
    }
    final total = kept + half + broken;
    return (
      kept: kept,
      half: half,
      broken: broken,
      total: total,
      keptRate: total == 0 ? 0 : kept / total,
    );
  }

  /// 「忍住了」总次数（hold + 手痒没动手），与今日页 heldCount 同口径
  int get heldTotal => _allNotes
      .where(
        (n) =>
            n.kind == NoteKind.hold ||
            (n.kind == NoteKind.urge && n.acted != true),
      )
      .length;

  // ------------------------------------------------------------ 连续天数

  /// 最长连续记录天数：从今天往前数，今天没记就从昨天起数（连续断在今天不算断）。
  int get streak {
    final active = {for (final d in activeDays) dateKey(d.date)};
    if (active.isEmpty) return 0;
    var cursor = DateTime(today.year, today.month, today.day);
    if (!active.contains(dateKey(cursor))) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var count = 0;
    while (active.contains(dateKey(cursor))) {
      count++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return count;
  }

  // ------------------------------------------------------------ 情绪 × 星期 / 时段

  /// 每个星期几的手痒次数与平均情绪强度（1–5），用于「你周几最莽」。
  /// 返回按周一→周日顺序，方便直接展示。
  List<({int weekday, int urge, int reviews, double avgIntensity})>
  get moodByWeekday {
    final map = <int, _WeekAgg>{};
    for (final d in days) {
      final agg = map.putIfAbsent(d.date.weekday, () => _WeekAgg());
      for (final n in d.notes) {
        agg.count++;
        if (n.kind == NoteKind.urge) agg.urge++;
      }
      final review = d.review;
      if (review != null) {
        agg.reviews++;
        agg.intensitySum += review.mood.index + 1;
      }
    }
    return [
      for (var w = 1; w <= 7; w++)
        (
          weekday: w,
          urge: map[w]?.urge ?? 0,
          reviews: map[w]?.reviews ?? 0,
          avgIntensity: map[w] == null || map[w]!.reviews == 0
              ? 0
              : map[w]!.intensitySum / map[w]!.reviews,
        ),
    ];
  }

  /// 手痒最高频的时段（按小时），降序；空文字 / 非法时间不计
  List<({int hour, int urge})> get urgeByHour {
    final map = <int, int>{};
    for (final n in _allNotes) {
      if (n.kind != NoteKind.urge) continue;
      final hour = int.tryParse(n.time.split(':').firstOrNull ?? '');
      if (hour == null || hour < 0 || hour > 23) continue;
      map[hour] = (map[hour] ?? 0) + 1;
    }
    final result = [
      for (final entry in map.entries) (hour: entry.key, urge: entry.value),
    ]..sort((a, b) => b.urge.compareTo(a.urge));
    return List.unmodifiable(result);
  }

  /// 最高频的标签词（情绪词 / 行为词混在一起，按出现次数降序）
  List<({String tag, int count})> topTags([int limit = 3]) {
    final map = <String, int>{};
    for (final n in _allNotes) {
      for (final tag in n.tags) {
        final key = tag.trim();
        if (key.isEmpty) continue;
        map[key] = (map[key] ?? 0) + 1;
      }
    }
    final result = [
      for (final entry in map.entries) (tag: entry.key, count: entry.value),
    ]..sort((a, b) => b.count.compareTo(a.count));
    return List.unmodifiable(result.take(limit));
  }

  // ------------------------------------------------------------ 体感 × 行为

  /// 不同体感下的行为：日均手痒次数、破戒率（手痒里真的下单的比例）、平均情绪强度
  List<
    ({FeelPattern feel, int days, int urge, int broken, double avgIntensity})
  >
  get feelBehavior {
    final map = <FeelPattern, _FeelAgg>{};
    for (final d in days) {
      final feel = d.feel;
      if (feel == null) continue;
      final agg = map.putIfAbsent(feel, () => _FeelAgg());
      agg.days++;
      for (final n in d.notes) {
        if (n.kind == NoteKind.urge) {
          agg.urge++;
          if (n.acted == true) agg.broken++;
        }
      }
      final review = d.review;
      if (review != null) agg.intensitySum += review.mood.index + 1;
    }
    return [
      for (final feel in FeelPattern.values)
        if (map.containsKey(feel))
          (
            feel: feel,
            days: map[feel]!.days,
            urge: map[feel]!.urge,
            broken: map[feel]!.broken,
            avgIntensity: map[feel]!.reviews == 0
                ? 0
                : map[feel]!.intensitySum / map[feel]!.reviews,
          ),
    ];
  }

  // ------------------------------------------------------------ 跨资产洞察

  /// 跨资产洞察：按决策日志里的资产类别分组，并把「关联标的」命中该类
  /// 决策代码（或名称）的盘中记录归到这一类，对比手痒率 / 动手率 / 情绪均值。
  ///
  /// 没有登记决策、或标的匹配不上的记录不参与对比（不瞎归类）；
  /// 只有决策、还没有关联记录的类别也会出现（手痒率显示为 —）。
  /// 按「关联记录数 + 决策数」降序，其次手痒次数降序、资产类别顺序升序。
  List<AssetInsight> get assetInsights {
    final byCode = <String, AssetClass>{};
    final byName = <String, AssetClass>{};
    final decisionCounts = <AssetClass, int>{};
    final openCounts = <AssetClass, int>{};
    final closedCounts = <AssetClass, int>{};
    for (final d in decisions) {
      final cls = AssetClass.fromName(d.assetClass);
      decisionCounts[cls] = (decisionCounts[cls] ?? 0) + 1;
      if (d.isClosed) {
        closedCounts[cls] = (closedCounts[cls] ?? 0) + 1;
      } else {
        openCounts[cls] = (openCounts[cls] ?? 0) + 1;
      }
      final code = d.code.trim().toLowerCase();
      if (code.isNotEmpty) byCode.putIfAbsent(code, () => cls);
      final name = d.name.trim().toLowerCase();
      if (name.isNotEmpty) byName.putIfAbsent(name, () => cls);
    }

    final agg = <AssetClass, _AssetAgg>{};
    for (final n in _allNotes) {
      final ticker = n.ticker?.trim().toLowerCase() ?? '';
      if (ticker.isEmpty) continue;
      final cls = byCode[ticker] ?? byName[ticker];
      if (cls == null) continue;
      final a = agg.putIfAbsent(cls, () => _AssetAgg());
      a.linkedNotes++;
      if (n.kind == NoteKind.urge) {
        a.urges++;
        if (n.acted != null) a.answered++;
        if (n.acted == true) a.acted++;
      }
      final mood = n.mood;
      if (mood != null) {
        a.moodSum += mood.index + 1;
        a.moodCount++;
      }
    }

    final result =
        <AssetInsight>[
          for (final cls in <AssetClass>{...decisionCounts.keys, ...agg.keys})
            AssetInsight(
              assetClass: cls,
              decisions: decisionCounts[cls] ?? 0,
              open: openCounts[cls] ?? 0,
              closed: closedCounts[cls] ?? 0,
              linkedNotes: agg[cls]?.linkedNotes ?? 0,
              urges: agg[cls]?.urges ?? 0,
              answered: agg[cls]?.answered ?? 0,
              acted: agg[cls]?.acted ?? 0,
              moodCount: agg[cls]?.moodCount ?? 0,
              avgMood: agg[cls] == null || agg[cls]!.moodCount == 0
                  ? 0
                  : agg[cls]!.moodSum / agg[cls]!.moodCount,
            ),
        ]..sort((a, b) {
          final byActivity = (b.linkedNotes + b.decisions).compareTo(
            a.linkedNotes + a.decisions,
          );
          if (byActivity != 0) return byActivity;
          final byUrge = b.urges.compareTo(a.urges);
          if (byUrge != 0) return byUrge;
          return a.assetClass.index.compareTo(b.assetClass.index);
        });
    return List.unmodifiable(result);
  }

  // ------------------------------------------------------------ 周 / 月报

  /// 取 [anchor] 所在周期的报告；[period] 周 = 周一~周日，月 = 1 号~月末。
  PeriodReport reportFor(DateTime anchor, ReportPeriod period) {
    final start = period == ReportPeriod.week
        ? _weekStart(anchor)
        : DateTime(anchor.year, anchor.month);
    final end = period == ReportPeriod.week
        ? start.add(const Duration(days: 6))
        : DateTime(anchor.year, anchor.month + 1, 0);
    final inRange = [
      for (final d in days)
        if (!d.date.isBefore(start) && !d.date.isAfter(end)) d,
    ];

    var recordDays = 0;
    var fullReviews = 0;
    var simpleReviews = 0;
    var keptDays = 0;
    var halfDays = 0;
    var brokenDays = 0;
    var held = 0;
    var urge = 0;
    var broken = 0;
    var notesCount = 0;
    var intensitySum = 0.0;
    var intensityCount = 0;
    final feelCounts = <FeelPattern, int>{};
    final moodCounts = <MoodPattern, int>{};

    for (final d in inRange) {
      if (d.notes.isNotEmpty || d.review != null) recordDays++;
      if (d.feel != null) {
        feelCounts[d.feel!] = (feelCounts[d.feel!] ?? 0) + 1;
      }
      final review = d.review;
      if (review != null) {
        if (review.isFull) {
          fullReviews++;
        } else {
          simpleReviews++;
        }
        moodCounts[review.mood] = (moodCounts[review.mood] ?? 0) + 1;
        intensitySum += review.mood.index + 1;
        intensityCount++;
        switch (review.disciplineChoice) {
          case Discipline.kept:
            keptDays++;
          case Discipline.half:
            halfDays++;
          case Discipline.broken:
            brokenDays++;
          case null:
            break;
        }
      }
      for (final n in d.notes) {
        notesCount++;
        if (n.kind == NoteKind.hold ||
            (n.kind == NoteKind.urge && n.acted != true)) {
          held++;
        }
        if (n.kind == NoteKind.urge) {
          urge++;
          if (n.acted == true) broken++;
        }
      }
    }

    return PeriodReport(
      start: start,
      end: end,
      period: period,
      recordDays: recordDays,
      fullReviews: fullReviews,
      simpleReviews: simpleReviews,
      keptDays: keptDays,
      halfDays: halfDays,
      brokenDays: brokenDays,
      held: held,
      urge: urge,
      broken: broken,
      notes: notesCount,
      feelCounts: feelCounts,
      moodCounts: moodCounts,
      avgIntensity: intensityCount == 0 ? 0 : intensitySum / intensityCount,
    );
  }

  static DateTime _weekStart(DateTime date) {
    final midday = DateTime(date.year, date.month, date.day, 12);
    return midday.subtract(Duration(days: midday.weekday - 1));
  }
}

/// 一周 / 一月的汇总（本地生成周月报卡片用）
class PeriodReport {
  const PeriodReport({
    required this.start,
    required this.end,
    required this.period,
    required this.recordDays,
    required this.fullReviews,
    required this.simpleReviews,
    required this.keptDays,
    required this.halfDays,
    required this.brokenDays,
    required this.held,
    required this.urge,
    required this.broken,
    required this.notes,
    required this.feelCounts,
    required this.moodCounts,
    required this.avgIntensity,
  });

  final DateTime start;
  final DateTime end;
  final ReportPeriod period;
  final int recordDays;
  final int fullReviews;
  final int simpleReviews;
  final int keptDays;
  final int halfDays;
  final int brokenDays;
  final int held;
  final int urge;
  final int broken;
  final int notes;
  final Map<FeelPattern, int> feelCounts;
  final Map<MoodPattern, int> moodCounts;
  final double avgIntensity;

  /// 手痒后真的下单的比例（0–1，只在答了的手痒里算）
  double get actRate => urge == 0 ? 0 : broken / urge;

  /// 有体感记录的天数（用于体感分布分母）
  int get feelTotal => feelCounts.values.fold(0, (sum, n) => sum + n);

  /// 周期里是否有任何数据
  bool get isEmpty => recordDays == 0 && notes == 0;
}

/// 跨资产洞察的一行：某个资产类别下的决策、关联记录与手痒 / 情绪。
///
/// 「关联记录」= 盘中记录的 `ticker` 命中该类某条决策的代码或名称；
/// 标的是自由文字，匹配不上就不归类，避免瞎算。
class AssetInsight {
  const AssetInsight({
    required this.assetClass,
    required this.decisions,
    required this.open,
    required this.closed,
    required this.linkedNotes,
    required this.urges,
    required this.answered,
    required this.acted,
    required this.moodCount,
    required this.avgMood,
  });

  final AssetClass assetClass;

  /// 该类决策笔数（持有中 + 已了结）
  final int decisions;
  final int open;
  final int closed;

  /// 标的命中该类决策的盘中记录数
  final int linkedNotes;

  /// 关联记录里的手痒次数
  final int urges;

  /// 手痒里答了「真的下单了吗？」的次数（动手率的分母，没答的不算）
  final int answered;

  /// 手痒里真的下单的次数
  final int acted;

  /// 带情绪的关联记录数
  final int moodCount;

  /// 关联记录的平均情绪强度（1 冷静 … 5 上头）；没有带情绪的为 0
  final double avgMood;

  /// 手痒占关联记录的比例（0–1）
  double get urgeRate => linkedNotes == 0 ? 0 : urges / linkedNotes;

  /// 手痒后真的下单的比例（0–1，只在答了的手痒里算）
  double get actRate => answered == 0 ? 0 : acted / answered;

  /// 有没有可对比的关联记录
  bool get hasLinkedNotes => linkedNotes > 0;
}

class _WeekAgg {
  int count = 0;
  int urge = 0;
  int reviews = 0;
  int intensitySum = 0;
}

class _AssetAgg {
  int linkedNotes = 0;
  int urges = 0;
  int answered = 0;
  int acted = 0;
  int moodCount = 0;
  int moodSum = 0;
}

class _FeelAgg {
  int days = 0;
  int urge = 0;
  int broken = 0;
  int reviews = 0;
  int intensitySum = 0;
}
