import '../../theme/pattern_assets.dart';
import '../review/cover_crop.dart';
import '../../l10n/app_locale.dart';

/// 今日页三态
enum TodayPhase {
  /// 盘中：记录流 + 手痒大按钮
  intraday,

  /// 收盘后未复盘：复盘 CTA
  afterClose,

  /// 已复盘：今日盘后卡缩略图 + 修改 / 分享
  reviewed,
}

/// 盘中记录类型（必填只有类型本身，其他都能省）
enum NoteKind {
  urge('手痒', '手痒了，先记一笔'),
  thought('念头', '冒出一个念头'),
  did('做了', '记了一笔操作'),
  hold('忍住', '忍住了，没动手');

  const NoteKind(this._labelZh, this._fallbackZh);

  final String _labelZh;
  final String _fallbackZh;

  String get label => l10n(_labelZh);

  /// 没写文字时时间线上显示的兜底句（「没想好也能记」）
  String get fallbackText => l10n(_fallbackZh);
}

/// 一条盘中记录
class TodayNote {
  const TodayNote({
    required this.time,
    required this.kind,
    required this.text,
    this.mood,
    this.tags = const [],
    this.acted,
    this.ticker,
  });

  /// HH:mm
  final String time;
  final NoteKind kind;
  final String text;

  /// 记录当时的情绪（快速记录面板选填）
  final MoodPattern? mood;
  final List<String> tags;

  /// 「手痒」之后「真的下单了吗？」的回答：true 下单了 / false 没有（忍住了）/
  /// null 没答（跳过、返回，或不是手痒记录）。
  ///
  /// 只对 [NoteKind.urge] 有意义：`kind` 保留「冲动」，`acted` 记「行动」，
  /// 两个字段分开，才统计得了「手痒之后真的动手的比例」。
  final bool? acted;

  /// 关联标的（代码或名字，如 `600519` / `贵州茅台` / `BTC`），选填。
  /// 只是一条文字标记，不拉取行情、不联网、不显示盈亏。
  final String? ticker;

  /// 时间线徽章 / 统计里显示的「实际类型」：
  /// 手痒答了「没有」→ 显示「忍住」；答了「下单了」→ 显示「做了」；没答仍是「手痒」
  NoteKind get displayKind {
    if (kind != NoteKind.urge) return kind;
    return switch (acted) {
      true => NoteKind.did,
      false => NoteKind.hold,
      null => NoteKind.urge,
    };
  }

  /// 手痒且答了「下单了」= 真的动手了（统计「忍住了」时不计它）
  bool get actedOnUrge => kind == NoteKind.urge && acted == true;

  /// 时间线显示的文字：没写文字时按类型（含追问的回答）兜底
  String get displayText {
    if (text.trim().isNotEmpty) return text;
    if (kind == NoteKind.urge) {
      return switch (acted) {
        true => l10n('手痒没忍住，下单了'),
        false => l10n('手痒了，没下单'),
        null => kind.fallbackText,
      };
    }
    return kind.fallbackText;
  }

  /// 回答「真的下单了吗？」之后的新记录（其余字段不动）
  TodayNote withActed(bool? acted) => TodayNote(
    time: time,
    kind: kind,
    text: text,
    mood: mood,
    tags: tags,
    acted: acted,
    ticker: ticker,
  );
}

/// 「全部记录」页 / 卡片墙里的一天：日期 + 当天全部盘中记录（按时间升序）
/// + 当天复盘（已复盘时）+ 当天体感（卡片上拼在「周X · 体感」里）
///
/// 时间线里把两者混排：盘中记录按时间排，复盘条目放在当天最后
/// （复盘总是收盘后做的）。
class DayNotes {
  const DayNotes({
    required this.date,
    required this.notes,
    this.review,
    this.feel,
  });

  final DateTime date;
  final List<TodayNote> notes;

  /// 当天封存的复盘总结；还没复盘时为 null（只有盘中记录的日子为 null）
  final ReviewSummary? review;

  /// 当天体感（没选 / 没这一天的 day_log 行为 null）
  final FeelPattern? feel;

  /// 替换当天盘中记录（复盘 / 体感原样保留）
  DayNotes withNotes(List<TodayNote> next) =>
      DayNotes(date: date, notes: next, review: review, feel: feel);
}

/// 某一天的盘后卡编号：以今天卡号 [todayCardNo] 为基准按日期倒推
/// （今天 0012 → 昨天 0011、前天 0010；不早于 0001）
String cardNoForDay(DateTime date, DateTime today, String todayCardNo) {
  final base = int.tryParse(todayCardNo.trim());
  if (base == null) return todayCardNo;
  final todayUtc = DateTime.utc(today.year, today.month, today.day);
  final dayUtc = DateTime.utc(date.year, date.month, date.day);
  final diff = todayUtc.difference(dayUtc).inDays;
  final no = (base - diff).clamp(1, 9999);
  return no.toString().padLeft(todayCardNo.trim().length, '0');
}

/// 复盘第 3 问：今天按计划走了吗（三选一，可跳过）
enum Discipline {
  kept('守住了', '按计划执行', '守'),
  half('一半', '一半按计划，一半凭感觉', '半'),
  broken('破了', '没守住，破了规矩', '破');

  const Discipline(this._labelZh, this._captionZh, this._badgeZh);

  final String _labelZh;
  final String _captionZh;
  final String _badgeZh;

  String get label => l10n(_labelZh);

  /// 选项副文案
  String get caption => l10n(_captionZh);

  /// 盘后卡纪律格上的单字徽章
  String get badge => l10n(_badgeZh);
}

/// 复盘完成后封进盘后卡的总结
class ReviewSummary {
  const ReviewSummary({
    required this.mood,
    required this.word,
    required this.quote,
    required this.records,
    required this.held,
    required this.discipline,
    this.didRight = '',
    this.didWrong = '',
    this.brokenRule = '',
    this.tomorrow = '',
    this.disciplineChoice,
    this.isFull = true,
    this.score,
    this.note = '',
    this.coverPath,
    this.coverCrop = CoverCrop.initial,
    this.lostToday,
    this.lossInPlan,
    this.lossRule = '',
    this.lossTomorrow = '',
  });

  /// 当天情绪（决定卡面主题）
  final MoodPattern mood;

  /// 给今天的一个词
  final String word;

  /// 一句话总结
  final String quote;

  /// 盘中记录条数
  final int records;

  /// 忍住了的次数（含手痒后没动手）
  final int held;

  /// 纪律徽章：守 / 半 / 破 / —（未答）
  final String discipline;

  /// 第 2 问：做对了什么 / 做错了什么
  final String didRight;
  final String didWrong;

  /// 第 3 问：破了哪一条
  final String brokenRule;

  /// 第 4 问：明天如果再来一次，我会……
  final String tomorrow;

  /// 第 3 问的原始选择（「修改」时用于回填，演示数据可为空）
  final Discipline? disciplineChoice;

  /// 完整复盘 = 第 1 问之外还答了内容；只选了情绪 / 词为「简版复盘」
  final bool isFull;

  /// 第 5 问（选填）：给今天打了个分，1–10；为空表示没打分
  final int? score;

  /// 第 5 问（选填）：贴的一段话（最多 80 字）
  final String note;

  /// 第 5 问（选填）：盘后卡封面截图在 App 文档目录下的相对路径
  /// （如 `covers/cover_xxx.jpg`；接 Drift 后即 `day_log.cover_photo` 列）
  final String? coverPath;

  /// 第 5 问（选填）：封面的取景（缩放 / 中心），默认 3:4 居中
  final CoverCrop coverCrop;

  /// 「今天亏了吗」主观开关（true 亏了 / false 没亏 / null 没答或不适用），
  /// 只决定当时走哪套复盘问法，不记金额、不进统计与分享卡。
  final bool? lostToday;

  /// 亏钱日第 1 问：这笔亏在计划内还是计划外（true 计划内 / false 计划外）
  final bool? lossInPlan;

  /// 亏钱日第 2 问：我违背了哪一条
  final String lossRule;

  /// 亏钱日第 3 问：明天还要做吗
  final String lossTomorrow;

  /// 当天走的是「亏钱日 3 问」模板
  bool get isLossDay => lostToday == true;

  /// 盘中记录增删 / 补答「真的下单了吗？」之后，同步卡上的条数与「忍住了」次数
  /// （其余内容不动；封存后卡面也跟着变）
  ReviewSummary recount({required int records, required int held}) {
    return ReviewSummary(
      mood: mood,
      word: word,
      quote: quote,
      records: records,
      held: held,
      discipline: discipline,
      didRight: didRight,
      didWrong: didWrong,
      brokenRule: brokenRule,
      tomorrow: tomorrow,
      disciplineChoice: disciplineChoice,
      isFull: isFull,
      score: score,
      note: note,
      coverPath: coverPath,
      coverCrop: coverCrop,
      lostToday: lostToday,
      lossInPlan: lossInPlan,
      lossRule: lossRule,
      lossTomorrow: lossTomorrow,
    );
  }
}
