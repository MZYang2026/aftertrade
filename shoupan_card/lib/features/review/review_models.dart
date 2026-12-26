import 'dart:typed_data';

import '../../theme/pattern_assets.dart';
import '../today/today_models.dart';
import 'cover_crop.dart';
import '../../l10n/app_locale.dart';

/// 复盘向导的草稿：4 问 + 第 5 问（选填）里所有可编辑答案，
/// 完成后转成 [ReviewSummary] 封存。
///
/// 只有第 1 问的情绪是必选（没有情绪就决定不了卡面主题）；
/// 其余全部选填，任何一屏都能跳过。
class ReviewDraft {
  const ReviewDraft({
    this.mood,
    this.word = '',
    this.didRight = '',
    this.didWrong = '',
    this.discipline,
    this.brokenRule = '',
    this.tomorrow = '',
    this.score,
    this.note = '',
    this.coverBytes,
    this.coverPath,
    this.coverCrop = CoverCrop.initial,
    this.lostToday,
    this.lossInPlan,
    this.lossRule = '',
    this.lossTomorrow = '',
  });

  /// 第 1 问：今天什么感觉（5 档情绪）
  final MoodPattern? mood;

  /// 第 1 问：给今天一个词（内置 6 个单字 + 自定义，最多 4 个字）
  final String word;

  /// 第 2 问：做对了什么 / 做错了什么
  final String didRight;
  final String didWrong;

  /// 第 3 问：按计划走了吗
  final Discipline? discipline;

  /// 第 3 问（仅「破了」时）：破了哪一条
  final String brokenRule;

  /// 第 4 问：明天如果再来一次，我会……
  final String tomorrow;

  /// 第 5 问（选填）：给今天打个分，1–10；为空表示没打分
  final int? score;

  /// 第 5 问（选填）：贴一段话（最多 [noteMaxLength] 字）
  final String note;

  /// 第 5 问（选填）：相册里选的一张截图（内存字节），作为盘后卡的封面照片。
  ///
  /// 只在「选图 / 编辑取景 / 封存上传」过程中使用；封存后落盘，数据层只存
  /// [coverPath]（App 文档目录下的相对路径）。「修改」回填时由调用方从
  /// [CoverStore] 读出字节再填回来。
  final Uint8List? coverBytes;

  /// 已落盘的封面相对路径（如 `covers/cover_xxx.jpg`）；换了新图或移除封面时清空
  final String? coverPath;

  /// 第 5 问（选填）：封面的取景（缩放 / 中心），默认 3:4 居中
  final CoverCrop coverCrop;

  /// 第 1 问的附加开关「今天亏了吗」：true 亏了 / false 没亏 / null 没答或不适用。
  /// 只在今日体感为「小跌 / 大跌」时询问；纯主观，不记金额、不记收益率、
  /// 不参与任何统计与分享卡，只用来决定复盘第 2–4 问走哪套模板。
  final bool? lostToday;

  /// 亏钱日第 1 问：这笔亏在计划内还是计划外（true 计划内 / false 计划外）
  final bool? lossInPlan;

  /// 亏钱日第 2 问：我违背了哪一条
  final String lossRule;

  /// 亏钱日第 3 问：明天还要做吗
  final String lossTomorrow;

  /// 当前是否走「亏钱日 3 问」模板
  bool get isLossDay => lostToday == true;

  /// 第 1 问「给今天一个词」的内置预设（单字，与高保真 03 屏一致）
  static final wordPresets = [
    l10n('忍'),
    l10n('乱'),
    l10n('熬'),
    l10n('稳'),
    l10n('空'),
    l10n('慌'),
  ];

  /// 第 5 问：打分的范围与「贴一段话」的字数上限
  static const minScore = 1;
  static final maxScore = 10;
  static const int noteMaxLength = 80;

  /// 打分档位的一句话说明（没有打分时为空）
  static final scoreLabels = <int, String>{
    1: l10n('很糟'),
    2: l10n('很糟'),
    3: l10n('不太好'),
    4: l10n('不太好'),
    5: l10n('一般'),
    6: l10n('一般'),
    7: l10n('还行'),
    8: l10n('还行'),
    9: l10n('很好'),
    10: l10n('很好'),
  };

  /// 没有选词时，按情绪给一个单字兜底（盘后卡大字不会空着）
  static final _fallbackWords = <MoodPattern, String>{
    MoodPattern.calm: l10n('静'),
    MoodPattern.ease: l10n('松'),
    MoodPattern.still: l10n('平'),
    MoodPattern.restless: l10n('躁'),
    MoodPattern.firedUp: l10n('炸'),
  };

  static bool isCustomWord(String value) {
    final t = value.trim();
    return t.isNotEmpty && !wordPresets.contains(t);
  }

  static const _unset = Object();

  /// [score] / [coverBytes] / [coverPath] 可传 null 明确清空；不传则保持原值
  ReviewDraft copyWith({
    MoodPattern? mood,
    String? word,
    String? didRight,
    String? didWrong,
    Discipline? discipline,
    String? brokenRule,
    String? tomorrow,
    Object? score = _unset,
    String? note,
    Object? coverBytes = _unset,
    Object? coverPath = _unset,
    CoverCrop? coverCrop,
    Object? lostToday = _unset,
    Object? lossInPlan = _unset,
    String? lossRule,
    String? lossTomorrow,
  }) {
    return ReviewDraft(
      mood: mood ?? this.mood,
      word: word ?? this.word,
      didRight: didRight ?? this.didRight,
      didWrong: didWrong ?? this.didWrong,
      discipline: discipline ?? this.discipline,
      brokenRule: brokenRule ?? this.brokenRule,
      tomorrow: tomorrow ?? this.tomorrow,
      score: identical(score, _unset) ? this.score : score as int?,
      note: note ?? this.note,
      coverBytes: identical(coverBytes, _unset)
          ? this.coverBytes
          : coverBytes as Uint8List?,
      coverPath: identical(coverPath, _unset)
          ? this.coverPath
          : coverPath as String?,
      coverCrop: coverCrop ?? this.coverCrop,
      lostToday: identical(lostToday, _unset)
          ? this.lostToday
          : lostToday as bool?,
      lossInPlan: identical(lossInPlan, _unset)
          ? this.lossInPlan
          : lossInPlan as bool?,
      lossRule: lossRule ?? this.lossRule,
      lossTomorrow: lossTomorrow ?? this.lossTomorrow,
    );
  }

  /// 完整复盘：第 1 问之外还答了任何内容（含第 5 问的打分 / 一段话 / 截图）；
  /// 只选了情绪（和词）算「简版复盘」
  bool get isFull =>
      didRight.trim().isNotEmpty ||
      didWrong.trim().isNotEmpty ||
      discipline != null ||
      brokenRule.trim().isNotEmpty ||
      tomorrow.trim().isNotEmpty ||
      score != null ||
      note.trim().isNotEmpty ||
      coverBytes != null ||
      coverPath != null ||
      lossInPlan != null ||
      lossRule.trim().isNotEmpty ||
      lossTomorrow.trim().isNotEmpty;

  /// 当前是否挂着封面（新选的内存字节，或已落盘的相对路径）
  bool get hasCover => coverBytes != null || coverPath != null;

  /// 盘后卡大字：选过的词优先，否则用情绪兜底字
  String get resolvedWord {
    final t = word.trim();
    if (t.isNotEmpty) return t;
    return _fallbackWords[mood] ?? l10n('记');
  }

  /// 盘后卡上的「一句话」：亏钱日按「明天还要做吗 → 违背了哪一条」取事实，
  /// 常规按 第 4 问 → 做对了 → 做错了 取一句；都没有就给克制的兜底句（不写励志话）。
  String get resolvedQuote {
    final candidates = isLossDay
        ? [lossTomorrow, lossRule]
        : [tomorrow, didRight, didWrong];
    for (final candidate in candidates) {
      if (candidate.trim().isNotEmpty) return _sentence(candidate);
    }
    if (isLossDay) return l10n('这笔亏，记下来了。');
    return switch (discipline) {
      Discipline.kept => l10n('按计划走了。'),
      Discipline.half => l10n('一半按计划，一半凭感觉。'),
      Discipline.broken => l10n('破了规矩，记下来了。'),
      null => l10n('今天，记下来了。'),
    };
  }

  /// 转成封存总结；[coverPath] 由调用方在把 [coverBytes] 落盘后传入
  /// （不传时沿用草稿里已有的 [coverPath]，仅当封面上仍有字节时有效）
  ReviewSummary toSummary({
    required int records,
    required int held,
    String? coverPath,
  }) {
    final m = mood;
    assert(m != null, l10n('没有情绪无法生成盘后卡'));
    final resolvedCoverPath = coverBytes == null
        ? null
        : (coverPath ?? this.coverPath);
    return ReviewSummary(
      mood: m!,
      word: resolvedWord,
      quote: resolvedQuote,
      records: records,
      held: held,
      discipline: discipline?.badge ?? '—',
      didRight: didRight.trim(),
      didWrong: didWrong.trim(),
      brokenRule: brokenRule.trim(),
      tomorrow: tomorrow.trim(),
      disciplineChoice: discipline,
      isFull: isFull,
      score: score,
      note: note.trim(),
      coverPath: resolvedCoverPath,
      coverCrop: coverCrop,
      lostToday: lostToday,
      lossInPlan: lossInPlan,
      lossRule: lossRule.trim(),
      lossTomorrow: lossTomorrow.trim(),
    );
  }

  static String _sentence(String raw) {
    final t = raw.trim();
    if (t.isEmpty) return t;
    const ends = ['。', '！', '？', '…', '.', '!', '?'];
    return ends.any(t.endsWith) ? t : '$t。';
  }
}

/// 把已封存的总结还原成草稿（「修改」时回填向导）
extension ReviewSummaryDraft on ReviewSummary {
  ReviewDraft toDraft() {
    return ReviewDraft(
      mood: mood,
      word: word,
      didRight: didRight,
      didWrong: didWrong,
      discipline: disciplineChoice ?? _disciplineFromBadge(discipline),
      brokenRule: brokenRule,
      tomorrow: tomorrow,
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

  static Discipline? _disciplineFromBadge(String badge) {
    for (final d in Discipline.values) {
      if (d.badge == badge) return d;
    }
    return null;
  }
}
