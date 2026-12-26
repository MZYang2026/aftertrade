// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $DayLogsTable extends DayLogs with TableInfo<$DayLogsTable, DayLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DayLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _phaseMeta = const VerificationMeta('phase');
  @override
  late final GeneratedColumn<int> phase = GeneratedColumn<int>(
    'phase',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _feelMeta = const VerificationMeta('feel');
  @override
  late final GeneratedColumn<int> feel = GeneratedColumn<int>(
    'feel',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _moodMeta = const VerificationMeta('mood');
  @override
  late final GeneratedColumn<int> mood = GeneratedColumn<int>(
    'mood',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _wordMeta = const VerificationMeta('word');
  @override
  late final GeneratedColumn<String> word = GeneratedColumn<String>(
    'word',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _didRightMeta = const VerificationMeta(
    'didRight',
  );
  @override
  late final GeneratedColumn<String> didRight = GeneratedColumn<String>(
    'did_right',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _didWrongMeta = const VerificationMeta(
    'didWrong',
  );
  @override
  late final GeneratedColumn<String> didWrong = GeneratedColumn<String>(
    'did_wrong',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _disciplineMeta = const VerificationMeta(
    'discipline',
  );
  @override
  late final GeneratedColumn<int> discipline = GeneratedColumn<int>(
    'discipline',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _brokenRuleMeta = const VerificationMeta(
    'brokenRule',
  );
  @override
  late final GeneratedColumn<String> brokenRule = GeneratedColumn<String>(
    'broken_rule',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _tomorrowMeta = const VerificationMeta(
    'tomorrow',
  );
  @override
  late final GeneratedColumn<String> tomorrow = GeneratedColumn<String>(
    'tomorrow',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _extraTextMeta = const VerificationMeta(
    'extraText',
  );
  @override
  late final GeneratedColumn<String> extraText = GeneratedColumn<String>(
    'extra_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _scoreMeta = const VerificationMeta('score');
  @override
  late final GeneratedColumn<int> score = GeneratedColumn<int>(
    'score',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _coverPhotoMeta = const VerificationMeta(
    'coverPhoto',
  );
  @override
  late final GeneratedColumn<String> coverPhoto = GeneratedColumn<String>(
    'cover_photo',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _coverZoomMeta = const VerificationMeta(
    'coverZoom',
  );
  @override
  late final GeneratedColumn<double> coverZoom = GeneratedColumn<double>(
    'cover_zoom',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _coverCxMeta = const VerificationMeta(
    'coverCx',
  );
  @override
  late final GeneratedColumn<double> coverCx = GeneratedColumn<double>(
    'cover_cx',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(.5),
  );
  static const VerificationMeta _coverCyMeta = const VerificationMeta(
    'coverCy',
  );
  @override
  late final GeneratedColumn<double> coverCy = GeneratedColumn<double>(
    'cover_cy',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(.5),
  );
  static const VerificationMeta _isFullMeta = const VerificationMeta('isFull');
  @override
  late final GeneratedColumn<bool> isFull = GeneratedColumn<bool>(
    'is_full',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_full" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _lostTodayMeta = const VerificationMeta(
    'lostToday',
  );
  @override
  late final GeneratedColumn<int> lostToday = GeneratedColumn<int>(
    'lost_today',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lossInPlanMeta = const VerificationMeta(
    'lossInPlan',
  );
  @override
  late final GeneratedColumn<int> lossInPlan = GeneratedColumn<int>(
    'loss_in_plan',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lossRuleMeta = const VerificationMeta(
    'lossRule',
  );
  @override
  late final GeneratedColumn<String> lossRule = GeneratedColumn<String>(
    'loss_rule',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _lossTomorrowMeta = const VerificationMeta(
    'lossTomorrow',
  );
  @override
  late final GeneratedColumn<String> lossTomorrow = GeneratedColumn<String>(
    'loss_tomorrow',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    date,
    phase,
    feel,
    mood,
    word,
    didRight,
    didWrong,
    discipline,
    brokenRule,
    tomorrow,
    extraText,
    score,
    coverPhoto,
    coverZoom,
    coverCx,
    coverCy,
    isFull,
    lostToday,
    lossInPlan,
    lossRule,
    lossTomorrow,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'day_log';
  @override
  VerificationContext validateIntegrity(
    Insertable<DayLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('phase')) {
      context.handle(
        _phaseMeta,
        phase.isAcceptableOrUnknown(data['phase']!, _phaseMeta),
      );
    }
    if (data.containsKey('feel')) {
      context.handle(
        _feelMeta,
        feel.isAcceptableOrUnknown(data['feel']!, _feelMeta),
      );
    }
    if (data.containsKey('mood')) {
      context.handle(
        _moodMeta,
        mood.isAcceptableOrUnknown(data['mood']!, _moodMeta),
      );
    }
    if (data.containsKey('word')) {
      context.handle(
        _wordMeta,
        word.isAcceptableOrUnknown(data['word']!, _wordMeta),
      );
    }
    if (data.containsKey('did_right')) {
      context.handle(
        _didRightMeta,
        didRight.isAcceptableOrUnknown(data['did_right']!, _didRightMeta),
      );
    }
    if (data.containsKey('did_wrong')) {
      context.handle(
        _didWrongMeta,
        didWrong.isAcceptableOrUnknown(data['did_wrong']!, _didWrongMeta),
      );
    }
    if (data.containsKey('discipline')) {
      context.handle(
        _disciplineMeta,
        discipline.isAcceptableOrUnknown(data['discipline']!, _disciplineMeta),
      );
    }
    if (data.containsKey('broken_rule')) {
      context.handle(
        _brokenRuleMeta,
        brokenRule.isAcceptableOrUnknown(data['broken_rule']!, _brokenRuleMeta),
      );
    }
    if (data.containsKey('tomorrow')) {
      context.handle(
        _tomorrowMeta,
        tomorrow.isAcceptableOrUnknown(data['tomorrow']!, _tomorrowMeta),
      );
    }
    if (data.containsKey('extra_text')) {
      context.handle(
        _extraTextMeta,
        extraText.isAcceptableOrUnknown(data['extra_text']!, _extraTextMeta),
      );
    }
    if (data.containsKey('score')) {
      context.handle(
        _scoreMeta,
        score.isAcceptableOrUnknown(data['score']!, _scoreMeta),
      );
    }
    if (data.containsKey('cover_photo')) {
      context.handle(
        _coverPhotoMeta,
        coverPhoto.isAcceptableOrUnknown(data['cover_photo']!, _coverPhotoMeta),
      );
    }
    if (data.containsKey('cover_zoom')) {
      context.handle(
        _coverZoomMeta,
        coverZoom.isAcceptableOrUnknown(data['cover_zoom']!, _coverZoomMeta),
      );
    }
    if (data.containsKey('cover_cx')) {
      context.handle(
        _coverCxMeta,
        coverCx.isAcceptableOrUnknown(data['cover_cx']!, _coverCxMeta),
      );
    }
    if (data.containsKey('cover_cy')) {
      context.handle(
        _coverCyMeta,
        coverCy.isAcceptableOrUnknown(data['cover_cy']!, _coverCyMeta),
      );
    }
    if (data.containsKey('is_full')) {
      context.handle(
        _isFullMeta,
        isFull.isAcceptableOrUnknown(data['is_full']!, _isFullMeta),
      );
    }
    if (data.containsKey('lost_today')) {
      context.handle(
        _lostTodayMeta,
        lostToday.isAcceptableOrUnknown(data['lost_today']!, _lostTodayMeta),
      );
    }
    if (data.containsKey('loss_in_plan')) {
      context.handle(
        _lossInPlanMeta,
        lossInPlan.isAcceptableOrUnknown(
          data['loss_in_plan']!,
          _lossInPlanMeta,
        ),
      );
    }
    if (data.containsKey('loss_rule')) {
      context.handle(
        _lossRuleMeta,
        lossRule.isAcceptableOrUnknown(data['loss_rule']!, _lossRuleMeta),
      );
    }
    if (data.containsKey('loss_tomorrow')) {
      context.handle(
        _lossTomorrowMeta,
        lossTomorrow.isAcceptableOrUnknown(
          data['loss_tomorrow']!,
          _lossTomorrowMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DayLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DayLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      phase: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}phase'],
      )!,
      feel: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}feel'],
      ),
      mood: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}mood'],
      ),
      word: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}word'],
      )!,
      didRight: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}did_right'],
      )!,
      didWrong: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}did_wrong'],
      )!,
      discipline: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}discipline'],
      ),
      brokenRule: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}broken_rule'],
      )!,
      tomorrow: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tomorrow'],
      )!,
      extraText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}extra_text'],
      )!,
      score: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}score'],
      ),
      coverPhoto: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cover_photo'],
      ),
      coverZoom: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cover_zoom'],
      )!,
      coverCx: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cover_cx'],
      )!,
      coverCy: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cover_cy'],
      )!,
      isFull: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_full'],
      )!,
      lostToday: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lost_today'],
      ),
      lossInPlan: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}loss_in_plan'],
      ),
      lossRule: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}loss_rule'],
      )!,
      lossTomorrow: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}loss_tomorrow'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $DayLogsTable createAlias(String alias) {
    return $DayLogsTable(attachedDatabase, alias);
  }
}

class DayLog extends DataClass implements Insertable<DayLog> {
  final int id;

  /// yyyy-MM-dd，一天只有一行
  final String date;

  /// 今日三态：0 盘中 / 1 收盘后 / 2 已复盘
  final int phase;

  /// 今日体感：0 大跌 … 4 大涨；为空 = 没选
  final int? feel;

  /// 当天情绪：0 冷静 … 4 上头；为空 = 还没复盘
  final int? mood;

  /// 给今天的一个词（已按情绪兜底后的最终词）
  final String word;
  final String didRight;
  final String didWrong;

  /// 纪律：0 守住了 / 1 一半 / 2 破了；为空 = 跳过
  final int? discipline;

  /// 第 3 问（破了时）：破了哪一条
  final String brokenRule;

  /// 第 4 问：明天如果再来一次，我会……
  final String tomorrow;

  /// 第 5 问：贴一段话（最多 80 字；PRD 的 `extra_text`）
  final String extraText;

  /// 第 5 问：给今天打个分（1–10）；为空 = 没打分
  final int? score;

  /// 第 5 问：收盘卡封面截图的相对路径（`covers/cover_xxx.jpg`）；为空 = 没封面
  final String? coverPhoto;

  /// 封面取景：放大倍数（1–5，默认 1）
  final double coverZoom;

  /// 封面取景：中心 x（0–1，默认 0.5）
  final double coverCx;

  /// 封面取景：中心 y（0–1，默认 0.5）
  final double coverCy;

  /// 完整复盘（第 1 问之外还答了内容）
  final bool isFull;

  /// 「今天亏了吗」：1 是 / 0 否 / 空 = 没答或不适用。
  /// 只是复盘模板路由用的主观开关（仅体感为小跌/大跌时询问），
  /// 不记金额 / 收益率 / 连亏，也不进任何统计与分享卡（schema v4 新增）。
  final int? lostToday;

  /// 亏钱日第 1 问：这笔亏在计划内还是计划外（1 计划内 / 0 计划外）
  final int? lossInPlan;

  /// 亏钱日第 2 问：违背了哪一条
  final String lossRule;

  /// 亏钱日第 3 问：明天还要做吗
  final String lossTomorrow;
  final DateTime createdAt;
  final DateTime updatedAt;
  const DayLog({
    required this.id,
    required this.date,
    required this.phase,
    this.feel,
    this.mood,
    required this.word,
    required this.didRight,
    required this.didWrong,
    this.discipline,
    required this.brokenRule,
    required this.tomorrow,
    required this.extraText,
    this.score,
    this.coverPhoto,
    required this.coverZoom,
    required this.coverCx,
    required this.coverCy,
    required this.isFull,
    this.lostToday,
    this.lossInPlan,
    required this.lossRule,
    required this.lossTomorrow,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['date'] = Variable<String>(date);
    map['phase'] = Variable<int>(phase);
    if (!nullToAbsent || feel != null) {
      map['feel'] = Variable<int>(feel);
    }
    if (!nullToAbsent || mood != null) {
      map['mood'] = Variable<int>(mood);
    }
    map['word'] = Variable<String>(word);
    map['did_right'] = Variable<String>(didRight);
    map['did_wrong'] = Variable<String>(didWrong);
    if (!nullToAbsent || discipline != null) {
      map['discipline'] = Variable<int>(discipline);
    }
    map['broken_rule'] = Variable<String>(brokenRule);
    map['tomorrow'] = Variable<String>(tomorrow);
    map['extra_text'] = Variable<String>(extraText);
    if (!nullToAbsent || score != null) {
      map['score'] = Variable<int>(score);
    }
    if (!nullToAbsent || coverPhoto != null) {
      map['cover_photo'] = Variable<String>(coverPhoto);
    }
    map['cover_zoom'] = Variable<double>(coverZoom);
    map['cover_cx'] = Variable<double>(coverCx);
    map['cover_cy'] = Variable<double>(coverCy);
    map['is_full'] = Variable<bool>(isFull);
    if (!nullToAbsent || lostToday != null) {
      map['lost_today'] = Variable<int>(lostToday);
    }
    if (!nullToAbsent || lossInPlan != null) {
      map['loss_in_plan'] = Variable<int>(lossInPlan);
    }
    map['loss_rule'] = Variable<String>(lossRule);
    map['loss_tomorrow'] = Variable<String>(lossTomorrow);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  DayLogsCompanion toCompanion(bool nullToAbsent) {
    return DayLogsCompanion(
      id: Value(id),
      date: Value(date),
      phase: Value(phase),
      feel: feel == null && nullToAbsent ? const Value.absent() : Value(feel),
      mood: mood == null && nullToAbsent ? const Value.absent() : Value(mood),
      word: Value(word),
      didRight: Value(didRight),
      didWrong: Value(didWrong),
      discipline: discipline == null && nullToAbsent
          ? const Value.absent()
          : Value(discipline),
      brokenRule: Value(brokenRule),
      tomorrow: Value(tomorrow),
      extraText: Value(extraText),
      score: score == null && nullToAbsent
          ? const Value.absent()
          : Value(score),
      coverPhoto: coverPhoto == null && nullToAbsent
          ? const Value.absent()
          : Value(coverPhoto),
      coverZoom: Value(coverZoom),
      coverCx: Value(coverCx),
      coverCy: Value(coverCy),
      isFull: Value(isFull),
      lostToday: lostToday == null && nullToAbsent
          ? const Value.absent()
          : Value(lostToday),
      lossInPlan: lossInPlan == null && nullToAbsent
          ? const Value.absent()
          : Value(lossInPlan),
      lossRule: Value(lossRule),
      lossTomorrow: Value(lossTomorrow),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory DayLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DayLog(
      id: serializer.fromJson<int>(json['id']),
      date: serializer.fromJson<String>(json['date']),
      phase: serializer.fromJson<int>(json['phase']),
      feel: serializer.fromJson<int?>(json['feel']),
      mood: serializer.fromJson<int?>(json['mood']),
      word: serializer.fromJson<String>(json['word']),
      didRight: serializer.fromJson<String>(json['didRight']),
      didWrong: serializer.fromJson<String>(json['didWrong']),
      discipline: serializer.fromJson<int?>(json['discipline']),
      brokenRule: serializer.fromJson<String>(json['brokenRule']),
      tomorrow: serializer.fromJson<String>(json['tomorrow']),
      extraText: serializer.fromJson<String>(json['extraText']),
      score: serializer.fromJson<int?>(json['score']),
      coverPhoto: serializer.fromJson<String?>(json['coverPhoto']),
      coverZoom: serializer.fromJson<double>(json['coverZoom']),
      coverCx: serializer.fromJson<double>(json['coverCx']),
      coverCy: serializer.fromJson<double>(json['coverCy']),
      isFull: serializer.fromJson<bool>(json['isFull']),
      lostToday: serializer.fromJson<int?>(json['lostToday']),
      lossInPlan: serializer.fromJson<int?>(json['lossInPlan']),
      lossRule: serializer.fromJson<String>(json['lossRule']),
      lossTomorrow: serializer.fromJson<String>(json['lossTomorrow']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'date': serializer.toJson<String>(date),
      'phase': serializer.toJson<int>(phase),
      'feel': serializer.toJson<int?>(feel),
      'mood': serializer.toJson<int?>(mood),
      'word': serializer.toJson<String>(word),
      'didRight': serializer.toJson<String>(didRight),
      'didWrong': serializer.toJson<String>(didWrong),
      'discipline': serializer.toJson<int?>(discipline),
      'brokenRule': serializer.toJson<String>(brokenRule),
      'tomorrow': serializer.toJson<String>(tomorrow),
      'extraText': serializer.toJson<String>(extraText),
      'score': serializer.toJson<int?>(score),
      'coverPhoto': serializer.toJson<String?>(coverPhoto),
      'coverZoom': serializer.toJson<double>(coverZoom),
      'coverCx': serializer.toJson<double>(coverCx),
      'coverCy': serializer.toJson<double>(coverCy),
      'isFull': serializer.toJson<bool>(isFull),
      'lostToday': serializer.toJson<int?>(lostToday),
      'lossInPlan': serializer.toJson<int?>(lossInPlan),
      'lossRule': serializer.toJson<String>(lossRule),
      'lossTomorrow': serializer.toJson<String>(lossTomorrow),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  DayLog copyWith({
    int? id,
    String? date,
    int? phase,
    Value<int?> feel = const Value.absent(),
    Value<int?> mood = const Value.absent(),
    String? word,
    String? didRight,
    String? didWrong,
    Value<int?> discipline = const Value.absent(),
    String? brokenRule,
    String? tomorrow,
    String? extraText,
    Value<int?> score = const Value.absent(),
    Value<String?> coverPhoto = const Value.absent(),
    double? coverZoom,
    double? coverCx,
    double? coverCy,
    bool? isFull,
    Value<int?> lostToday = const Value.absent(),
    Value<int?> lossInPlan = const Value.absent(),
    String? lossRule,
    String? lossTomorrow,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => DayLog(
    id: id ?? this.id,
    date: date ?? this.date,
    phase: phase ?? this.phase,
    feel: feel.present ? feel.value : this.feel,
    mood: mood.present ? mood.value : this.mood,
    word: word ?? this.word,
    didRight: didRight ?? this.didRight,
    didWrong: didWrong ?? this.didWrong,
    discipline: discipline.present ? discipline.value : this.discipline,
    brokenRule: brokenRule ?? this.brokenRule,
    tomorrow: tomorrow ?? this.tomorrow,
    extraText: extraText ?? this.extraText,
    score: score.present ? score.value : this.score,
    coverPhoto: coverPhoto.present ? coverPhoto.value : this.coverPhoto,
    coverZoom: coverZoom ?? this.coverZoom,
    coverCx: coverCx ?? this.coverCx,
    coverCy: coverCy ?? this.coverCy,
    isFull: isFull ?? this.isFull,
    lostToday: lostToday.present ? lostToday.value : this.lostToday,
    lossInPlan: lossInPlan.present ? lossInPlan.value : this.lossInPlan,
    lossRule: lossRule ?? this.lossRule,
    lossTomorrow: lossTomorrow ?? this.lossTomorrow,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  DayLog copyWithCompanion(DayLogsCompanion data) {
    return DayLog(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      phase: data.phase.present ? data.phase.value : this.phase,
      feel: data.feel.present ? data.feel.value : this.feel,
      mood: data.mood.present ? data.mood.value : this.mood,
      word: data.word.present ? data.word.value : this.word,
      didRight: data.didRight.present ? data.didRight.value : this.didRight,
      didWrong: data.didWrong.present ? data.didWrong.value : this.didWrong,
      discipline: data.discipline.present
          ? data.discipline.value
          : this.discipline,
      brokenRule: data.brokenRule.present
          ? data.brokenRule.value
          : this.brokenRule,
      tomorrow: data.tomorrow.present ? data.tomorrow.value : this.tomorrow,
      extraText: data.extraText.present ? data.extraText.value : this.extraText,
      score: data.score.present ? data.score.value : this.score,
      coverPhoto: data.coverPhoto.present
          ? data.coverPhoto.value
          : this.coverPhoto,
      coverZoom: data.coverZoom.present ? data.coverZoom.value : this.coverZoom,
      coverCx: data.coverCx.present ? data.coverCx.value : this.coverCx,
      coverCy: data.coverCy.present ? data.coverCy.value : this.coverCy,
      isFull: data.isFull.present ? data.isFull.value : this.isFull,
      lostToday: data.lostToday.present ? data.lostToday.value : this.lostToday,
      lossInPlan: data.lossInPlan.present
          ? data.lossInPlan.value
          : this.lossInPlan,
      lossRule: data.lossRule.present ? data.lossRule.value : this.lossRule,
      lossTomorrow: data.lossTomorrow.present
          ? data.lossTomorrow.value
          : this.lossTomorrow,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DayLog(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('phase: $phase, ')
          ..write('feel: $feel, ')
          ..write('mood: $mood, ')
          ..write('word: $word, ')
          ..write('didRight: $didRight, ')
          ..write('didWrong: $didWrong, ')
          ..write('discipline: $discipline, ')
          ..write('brokenRule: $brokenRule, ')
          ..write('tomorrow: $tomorrow, ')
          ..write('extraText: $extraText, ')
          ..write('score: $score, ')
          ..write('coverPhoto: $coverPhoto, ')
          ..write('coverZoom: $coverZoom, ')
          ..write('coverCx: $coverCx, ')
          ..write('coverCy: $coverCy, ')
          ..write('isFull: $isFull, ')
          ..write('lostToday: $lostToday, ')
          ..write('lossInPlan: $lossInPlan, ')
          ..write('lossRule: $lossRule, ')
          ..write('lossTomorrow: $lossTomorrow, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    date,
    phase,
    feel,
    mood,
    word,
    didRight,
    didWrong,
    discipline,
    brokenRule,
    tomorrow,
    extraText,
    score,
    coverPhoto,
    coverZoom,
    coverCx,
    coverCy,
    isFull,
    lostToday,
    lossInPlan,
    lossRule,
    lossTomorrow,
    createdAt,
    updatedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DayLog &&
          other.id == this.id &&
          other.date == this.date &&
          other.phase == this.phase &&
          other.feel == this.feel &&
          other.mood == this.mood &&
          other.word == this.word &&
          other.didRight == this.didRight &&
          other.didWrong == this.didWrong &&
          other.discipline == this.discipline &&
          other.brokenRule == this.brokenRule &&
          other.tomorrow == this.tomorrow &&
          other.extraText == this.extraText &&
          other.score == this.score &&
          other.coverPhoto == this.coverPhoto &&
          other.coverZoom == this.coverZoom &&
          other.coverCx == this.coverCx &&
          other.coverCy == this.coverCy &&
          other.isFull == this.isFull &&
          other.lostToday == this.lostToday &&
          other.lossInPlan == this.lossInPlan &&
          other.lossRule == this.lossRule &&
          other.lossTomorrow == this.lossTomorrow &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class DayLogsCompanion extends UpdateCompanion<DayLog> {
  final Value<int> id;
  final Value<String> date;
  final Value<int> phase;
  final Value<int?> feel;
  final Value<int?> mood;
  final Value<String> word;
  final Value<String> didRight;
  final Value<String> didWrong;
  final Value<int?> discipline;
  final Value<String> brokenRule;
  final Value<String> tomorrow;
  final Value<String> extraText;
  final Value<int?> score;
  final Value<String?> coverPhoto;
  final Value<double> coverZoom;
  final Value<double> coverCx;
  final Value<double> coverCy;
  final Value<bool> isFull;
  final Value<int?> lostToday;
  final Value<int?> lossInPlan;
  final Value<String> lossRule;
  final Value<String> lossTomorrow;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const DayLogsCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.phase = const Value.absent(),
    this.feel = const Value.absent(),
    this.mood = const Value.absent(),
    this.word = const Value.absent(),
    this.didRight = const Value.absent(),
    this.didWrong = const Value.absent(),
    this.discipline = const Value.absent(),
    this.brokenRule = const Value.absent(),
    this.tomorrow = const Value.absent(),
    this.extraText = const Value.absent(),
    this.score = const Value.absent(),
    this.coverPhoto = const Value.absent(),
    this.coverZoom = const Value.absent(),
    this.coverCx = const Value.absent(),
    this.coverCy = const Value.absent(),
    this.isFull = const Value.absent(),
    this.lostToday = const Value.absent(),
    this.lossInPlan = const Value.absent(),
    this.lossRule = const Value.absent(),
    this.lossTomorrow = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  DayLogsCompanion.insert({
    this.id = const Value.absent(),
    required String date,
    this.phase = const Value.absent(),
    this.feel = const Value.absent(),
    this.mood = const Value.absent(),
    this.word = const Value.absent(),
    this.didRight = const Value.absent(),
    this.didWrong = const Value.absent(),
    this.discipline = const Value.absent(),
    this.brokenRule = const Value.absent(),
    this.tomorrow = const Value.absent(),
    this.extraText = const Value.absent(),
    this.score = const Value.absent(),
    this.coverPhoto = const Value.absent(),
    this.coverZoom = const Value.absent(),
    this.coverCx = const Value.absent(),
    this.coverCy = const Value.absent(),
    this.isFull = const Value.absent(),
    this.lostToday = const Value.absent(),
    this.lossInPlan = const Value.absent(),
    this.lossRule = const Value.absent(),
    this.lossTomorrow = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : date = Value(date),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<DayLog> custom({
    Expression<int>? id,
    Expression<String>? date,
    Expression<int>? phase,
    Expression<int>? feel,
    Expression<int>? mood,
    Expression<String>? word,
    Expression<String>? didRight,
    Expression<String>? didWrong,
    Expression<int>? discipline,
    Expression<String>? brokenRule,
    Expression<String>? tomorrow,
    Expression<String>? extraText,
    Expression<int>? score,
    Expression<String>? coverPhoto,
    Expression<double>? coverZoom,
    Expression<double>? coverCx,
    Expression<double>? coverCy,
    Expression<bool>? isFull,
    Expression<int>? lostToday,
    Expression<int>? lossInPlan,
    Expression<String>? lossRule,
    Expression<String>? lossTomorrow,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (phase != null) 'phase': phase,
      if (feel != null) 'feel': feel,
      if (mood != null) 'mood': mood,
      if (word != null) 'word': word,
      if (didRight != null) 'did_right': didRight,
      if (didWrong != null) 'did_wrong': didWrong,
      if (discipline != null) 'discipline': discipline,
      if (brokenRule != null) 'broken_rule': brokenRule,
      if (tomorrow != null) 'tomorrow': tomorrow,
      if (extraText != null) 'extra_text': extraText,
      if (score != null) 'score': score,
      if (coverPhoto != null) 'cover_photo': coverPhoto,
      if (coverZoom != null) 'cover_zoom': coverZoom,
      if (coverCx != null) 'cover_cx': coverCx,
      if (coverCy != null) 'cover_cy': coverCy,
      if (isFull != null) 'is_full': isFull,
      if (lostToday != null) 'lost_today': lostToday,
      if (lossInPlan != null) 'loss_in_plan': lossInPlan,
      if (lossRule != null) 'loss_rule': lossRule,
      if (lossTomorrow != null) 'loss_tomorrow': lossTomorrow,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  DayLogsCompanion copyWith({
    Value<int>? id,
    Value<String>? date,
    Value<int>? phase,
    Value<int?>? feel,
    Value<int?>? mood,
    Value<String>? word,
    Value<String>? didRight,
    Value<String>? didWrong,
    Value<int?>? discipline,
    Value<String>? brokenRule,
    Value<String>? tomorrow,
    Value<String>? extraText,
    Value<int?>? score,
    Value<String?>? coverPhoto,
    Value<double>? coverZoom,
    Value<double>? coverCx,
    Value<double>? coverCy,
    Value<bool>? isFull,
    Value<int?>? lostToday,
    Value<int?>? lossInPlan,
    Value<String>? lossRule,
    Value<String>? lossTomorrow,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return DayLogsCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      phase: phase ?? this.phase,
      feel: feel ?? this.feel,
      mood: mood ?? this.mood,
      word: word ?? this.word,
      didRight: didRight ?? this.didRight,
      didWrong: didWrong ?? this.didWrong,
      discipline: discipline ?? this.discipline,
      brokenRule: brokenRule ?? this.brokenRule,
      tomorrow: tomorrow ?? this.tomorrow,
      extraText: extraText ?? this.extraText,
      score: score ?? this.score,
      coverPhoto: coverPhoto ?? this.coverPhoto,
      coverZoom: coverZoom ?? this.coverZoom,
      coverCx: coverCx ?? this.coverCx,
      coverCy: coverCy ?? this.coverCy,
      isFull: isFull ?? this.isFull,
      lostToday: lostToday ?? this.lostToday,
      lossInPlan: lossInPlan ?? this.lossInPlan,
      lossRule: lossRule ?? this.lossRule,
      lossTomorrow: lossTomorrow ?? this.lossTomorrow,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (phase.present) {
      map['phase'] = Variable<int>(phase.value);
    }
    if (feel.present) {
      map['feel'] = Variable<int>(feel.value);
    }
    if (mood.present) {
      map['mood'] = Variable<int>(mood.value);
    }
    if (word.present) {
      map['word'] = Variable<String>(word.value);
    }
    if (didRight.present) {
      map['did_right'] = Variable<String>(didRight.value);
    }
    if (didWrong.present) {
      map['did_wrong'] = Variable<String>(didWrong.value);
    }
    if (discipline.present) {
      map['discipline'] = Variable<int>(discipline.value);
    }
    if (brokenRule.present) {
      map['broken_rule'] = Variable<String>(brokenRule.value);
    }
    if (tomorrow.present) {
      map['tomorrow'] = Variable<String>(tomorrow.value);
    }
    if (extraText.present) {
      map['extra_text'] = Variable<String>(extraText.value);
    }
    if (score.present) {
      map['score'] = Variable<int>(score.value);
    }
    if (coverPhoto.present) {
      map['cover_photo'] = Variable<String>(coverPhoto.value);
    }
    if (coverZoom.present) {
      map['cover_zoom'] = Variable<double>(coverZoom.value);
    }
    if (coverCx.present) {
      map['cover_cx'] = Variable<double>(coverCx.value);
    }
    if (coverCy.present) {
      map['cover_cy'] = Variable<double>(coverCy.value);
    }
    if (isFull.present) {
      map['is_full'] = Variable<bool>(isFull.value);
    }
    if (lostToday.present) {
      map['lost_today'] = Variable<int>(lostToday.value);
    }
    if (lossInPlan.present) {
      map['loss_in_plan'] = Variable<int>(lossInPlan.value);
    }
    if (lossRule.present) {
      map['loss_rule'] = Variable<String>(lossRule.value);
    }
    if (lossTomorrow.present) {
      map['loss_tomorrow'] = Variable<String>(lossTomorrow.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DayLogsCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('phase: $phase, ')
          ..write('feel: $feel, ')
          ..write('mood: $mood, ')
          ..write('word: $word, ')
          ..write('didRight: $didRight, ')
          ..write('didWrong: $didWrong, ')
          ..write('discipline: $discipline, ')
          ..write('brokenRule: $brokenRule, ')
          ..write('tomorrow: $tomorrow, ')
          ..write('extraText: $extraText, ')
          ..write('score: $score, ')
          ..write('coverPhoto: $coverPhoto, ')
          ..write('coverZoom: $coverZoom, ')
          ..write('coverCx: $coverCx, ')
          ..write('coverCy: $coverCy, ')
          ..write('isFull: $isFull, ')
          ..write('lostToday: $lostToday, ')
          ..write('lossInPlan: $lossInPlan, ')
          ..write('lossRule: $lossRule, ')
          ..write('lossTomorrow: $lossTomorrow, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $NotesTable extends Notes with TableInfo<$NotesTable, Note> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NotesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timeMeta = const VerificationMeta('time');
  @override
  late final GeneratedColumn<String> time = GeneratedColumn<String>(
    'time',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actedMeta = const VerificationMeta('acted');
  @override
  late final GeneratedColumn<bool> acted = GeneratedColumn<bool>(
    'acted',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("acted" IN (0, 1))',
    ),
  );
  static const VerificationMeta _moodMeta = const VerificationMeta('mood');
  @override
  late final GeneratedColumn<int> mood = GeneratedColumn<int>(
    'mood',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _audioPathMeta = const VerificationMeta(
    'audioPath',
  );
  @override
  late final GeneratedColumn<String> audioPath = GeneratedColumn<String>(
    'audio_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tagIdsMeta = const VerificationMeta('tagIds');
  @override
  late final GeneratedColumn<String> tagIds = GeneratedColumn<String>(
    'tag_ids',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _tickerMeta = const VerificationMeta('ticker');
  @override
  late final GeneratedColumn<String> ticker = GeneratedColumn<String>(
    'ticker',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    date,
    time,
    kind,
    acted,
    mood,
    content,
    audioPath,
    tagIds,
    ticker,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'note';
  @override
  VerificationContext validateIntegrity(
    Insertable<Note> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('time')) {
      context.handle(
        _timeMeta,
        time.isAcceptableOrUnknown(data['time']!, _timeMeta),
      );
    } else if (isInserting) {
      context.missing(_timeMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('acted')) {
      context.handle(
        _actedMeta,
        acted.isAcceptableOrUnknown(data['acted']!, _actedMeta),
      );
    }
    if (data.containsKey('mood')) {
      context.handle(
        _moodMeta,
        mood.isAcceptableOrUnknown(data['mood']!, _moodMeta),
      );
    }
    if (data.containsKey('text')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['text']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('audio_path')) {
      context.handle(
        _audioPathMeta,
        audioPath.isAcceptableOrUnknown(data['audio_path']!, _audioPathMeta),
      );
    }
    if (data.containsKey('tag_ids')) {
      context.handle(
        _tagIdsMeta,
        tagIds.isAcceptableOrUnknown(data['tag_ids']!, _tagIdsMeta),
      );
    }
    if (data.containsKey('ticker')) {
      context.handle(
        _tickerMeta,
        ticker.isAcceptableOrUnknown(data['ticker']!, _tickerMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Note map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Note(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      time: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      acted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}acted'],
      ),
      mood: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}mood'],
      ),
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text'],
      )!,
      audioPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_path'],
      ),
      tagIds: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tag_ids'],
      )!,
      ticker: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ticker'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $NotesTable createAlias(String alias) {
    return $NotesTable(attachedDatabase, alias);
  }
}

class Note extends DataClass implements Insertable<Note> {
  final int id;

  /// yyyy-MM-dd
  final String date;

  /// HH:mm
  final String time;

  /// urge 手痒 / thought 念头 / did 做了 / hold 忍住
  final String kind;

  /// 手痒之后的追问「真的下单了吗？」：1 下单了 / 0 没有（忍住了）/ 空 = 没答。
  /// 与 [kind] 分开存：`kind = urge` 保留「冲动」，`acted` 记「行动」（schema v2 新增）
  final bool? acted;

  /// 记录当时的情绪（0–4）；为空 = 没选
  final int? mood;

  /// 记录正文（SQL 列名仍为 `text`；Dart 端叫 content 避开 Drift 的 `Table.text`）
  final String content;

  /// 语音文件相对路径（后续接录音）
  final String? audioPath;

  /// 标签（JSON 数组；当前存标签名，接 `tag` 表后换成标签 id）
  final String tagIds;

  /// 关联标的（如 600519 / BTC），可空
  final String? ticker;
  final DateTime createdAt;
  const Note({
    required this.id,
    required this.date,
    required this.time,
    required this.kind,
    this.acted,
    this.mood,
    required this.content,
    this.audioPath,
    required this.tagIds,
    this.ticker,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['date'] = Variable<String>(date);
    map['time'] = Variable<String>(time);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || acted != null) {
      map['acted'] = Variable<bool>(acted);
    }
    if (!nullToAbsent || mood != null) {
      map['mood'] = Variable<int>(mood);
    }
    map['text'] = Variable<String>(content);
    if (!nullToAbsent || audioPath != null) {
      map['audio_path'] = Variable<String>(audioPath);
    }
    map['tag_ids'] = Variable<String>(tagIds);
    if (!nullToAbsent || ticker != null) {
      map['ticker'] = Variable<String>(ticker);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  NotesCompanion toCompanion(bool nullToAbsent) {
    return NotesCompanion(
      id: Value(id),
      date: Value(date),
      time: Value(time),
      kind: Value(kind),
      acted: acted == null && nullToAbsent
          ? const Value.absent()
          : Value(acted),
      mood: mood == null && nullToAbsent ? const Value.absent() : Value(mood),
      content: Value(content),
      audioPath: audioPath == null && nullToAbsent
          ? const Value.absent()
          : Value(audioPath),
      tagIds: Value(tagIds),
      ticker: ticker == null && nullToAbsent
          ? const Value.absent()
          : Value(ticker),
      createdAt: Value(createdAt),
    );
  }

  factory Note.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Note(
      id: serializer.fromJson<int>(json['id']),
      date: serializer.fromJson<String>(json['date']),
      time: serializer.fromJson<String>(json['time']),
      kind: serializer.fromJson<String>(json['kind']),
      acted: serializer.fromJson<bool?>(json['acted']),
      mood: serializer.fromJson<int?>(json['mood']),
      content: serializer.fromJson<String>(json['content']),
      audioPath: serializer.fromJson<String?>(json['audioPath']),
      tagIds: serializer.fromJson<String>(json['tagIds']),
      ticker: serializer.fromJson<String?>(json['ticker']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'date': serializer.toJson<String>(date),
      'time': serializer.toJson<String>(time),
      'kind': serializer.toJson<String>(kind),
      'acted': serializer.toJson<bool?>(acted),
      'mood': serializer.toJson<int?>(mood),
      'content': serializer.toJson<String>(content),
      'audioPath': serializer.toJson<String?>(audioPath),
      'tagIds': serializer.toJson<String>(tagIds),
      'ticker': serializer.toJson<String?>(ticker),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Note copyWith({
    int? id,
    String? date,
    String? time,
    String? kind,
    Value<bool?> acted = const Value.absent(),
    Value<int?> mood = const Value.absent(),
    String? content,
    Value<String?> audioPath = const Value.absent(),
    String? tagIds,
    Value<String?> ticker = const Value.absent(),
    DateTime? createdAt,
  }) => Note(
    id: id ?? this.id,
    date: date ?? this.date,
    time: time ?? this.time,
    kind: kind ?? this.kind,
    acted: acted.present ? acted.value : this.acted,
    mood: mood.present ? mood.value : this.mood,
    content: content ?? this.content,
    audioPath: audioPath.present ? audioPath.value : this.audioPath,
    tagIds: tagIds ?? this.tagIds,
    ticker: ticker.present ? ticker.value : this.ticker,
    createdAt: createdAt ?? this.createdAt,
  );
  Note copyWithCompanion(NotesCompanion data) {
    return Note(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      time: data.time.present ? data.time.value : this.time,
      kind: data.kind.present ? data.kind.value : this.kind,
      acted: data.acted.present ? data.acted.value : this.acted,
      mood: data.mood.present ? data.mood.value : this.mood,
      content: data.content.present ? data.content.value : this.content,
      audioPath: data.audioPath.present ? data.audioPath.value : this.audioPath,
      tagIds: data.tagIds.present ? data.tagIds.value : this.tagIds,
      ticker: data.ticker.present ? data.ticker.value : this.ticker,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Note(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('time: $time, ')
          ..write('kind: $kind, ')
          ..write('acted: $acted, ')
          ..write('mood: $mood, ')
          ..write('content: $content, ')
          ..write('audioPath: $audioPath, ')
          ..write('tagIds: $tagIds, ')
          ..write('ticker: $ticker, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    date,
    time,
    kind,
    acted,
    mood,
    content,
    audioPath,
    tagIds,
    ticker,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Note &&
          other.id == this.id &&
          other.date == this.date &&
          other.time == this.time &&
          other.kind == this.kind &&
          other.acted == this.acted &&
          other.mood == this.mood &&
          other.content == this.content &&
          other.audioPath == this.audioPath &&
          other.tagIds == this.tagIds &&
          other.ticker == this.ticker &&
          other.createdAt == this.createdAt);
}

class NotesCompanion extends UpdateCompanion<Note> {
  final Value<int> id;
  final Value<String> date;
  final Value<String> time;
  final Value<String> kind;
  final Value<bool?> acted;
  final Value<int?> mood;
  final Value<String> content;
  final Value<String?> audioPath;
  final Value<String> tagIds;
  final Value<String?> ticker;
  final Value<DateTime> createdAt;
  const NotesCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.time = const Value.absent(),
    this.kind = const Value.absent(),
    this.acted = const Value.absent(),
    this.mood = const Value.absent(),
    this.content = const Value.absent(),
    this.audioPath = const Value.absent(),
    this.tagIds = const Value.absent(),
    this.ticker = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  NotesCompanion.insert({
    this.id = const Value.absent(),
    required String date,
    required String time,
    required String kind,
    this.acted = const Value.absent(),
    this.mood = const Value.absent(),
    required String content,
    this.audioPath = const Value.absent(),
    this.tagIds = const Value.absent(),
    this.ticker = const Value.absent(),
    required DateTime createdAt,
  }) : date = Value(date),
       time = Value(time),
       kind = Value(kind),
       content = Value(content),
       createdAt = Value(createdAt);
  static Insertable<Note> custom({
    Expression<int>? id,
    Expression<String>? date,
    Expression<String>? time,
    Expression<String>? kind,
    Expression<bool>? acted,
    Expression<int>? mood,
    Expression<String>? content,
    Expression<String>? audioPath,
    Expression<String>? tagIds,
    Expression<String>? ticker,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (time != null) 'time': time,
      if (kind != null) 'kind': kind,
      if (acted != null) 'acted': acted,
      if (mood != null) 'mood': mood,
      if (content != null) 'text': content,
      if (audioPath != null) 'audio_path': audioPath,
      if (tagIds != null) 'tag_ids': tagIds,
      if (ticker != null) 'ticker': ticker,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  NotesCompanion copyWith({
    Value<int>? id,
    Value<String>? date,
    Value<String>? time,
    Value<String>? kind,
    Value<bool?>? acted,
    Value<int?>? mood,
    Value<String>? content,
    Value<String?>? audioPath,
    Value<String>? tagIds,
    Value<String?>? ticker,
    Value<DateTime>? createdAt,
  }) {
    return NotesCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      time: time ?? this.time,
      kind: kind ?? this.kind,
      acted: acted ?? this.acted,
      mood: mood ?? this.mood,
      content: content ?? this.content,
      audioPath: audioPath ?? this.audioPath,
      tagIds: tagIds ?? this.tagIds,
      ticker: ticker ?? this.ticker,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (time.present) {
      map['time'] = Variable<String>(time.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (acted.present) {
      map['acted'] = Variable<bool>(acted.value);
    }
    if (mood.present) {
      map['mood'] = Variable<int>(mood.value);
    }
    if (content.present) {
      map['text'] = Variable<String>(content.value);
    }
    if (audioPath.present) {
      map['audio_path'] = Variable<String>(audioPath.value);
    }
    if (tagIds.present) {
      map['tag_ids'] = Variable<String>(tagIds.value);
    }
    if (ticker.present) {
      map['ticker'] = Variable<String>(ticker.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NotesCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('time: $time, ')
          ..write('kind: $kind, ')
          ..write('acted: $acted, ')
          ..write('mood: $mood, ')
          ..write('content: $content, ')
          ..write('audioPath: $audioPath, ')
          ..write('tagIds: $tagIds, ')
          ..write('ticker: $ticker, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $PositionsTable extends Positions
    with TableInfo<$PositionsTable, Position> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PositionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _thesisMeta = const VerificationMeta('thesis');
  @override
  late final GeneratedColumn<String> thesis = GeneratedColumn<String>(
    'thesis',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _planSellMeta = const VerificationMeta(
    'planSell',
  );
  @override
  late final GeneratedColumn<String> planSell = GeneratedColumn<String>(
    'plan_sell',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _assetClassMeta = const VerificationMeta(
    'assetClass',
  );
  @override
  late final GeneratedColumn<String> assetClass = GeneratedColumn<String>(
    'asset_class',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('股票'),
  );
  static const VerificationMeta _marketMeta = const VerificationMeta('market');
  @override
  late final GeneratedColumn<String> market = GeneratedColumn<String>(
    'market',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('中国内地'),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('open'),
  );
  static const VerificationMeta _qtyMeta = const VerificationMeta('qty');
  @override
  late final GeneratedColumn<double> qty = GeneratedColumn<double>(
    'qty',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _costMeta = const VerificationMeta('cost');
  @override
  late final GeneratedColumn<double> cost = GeneratedColumn<double>(
    'cost',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _openedAtMeta = const VerificationMeta(
    'openedAt',
  );
  @override
  late final GeneratedColumn<DateTime> openedAt = GeneratedColumn<DateTime>(
    'opened_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _closedAtMeta = const VerificationMeta(
    'closedAt',
  );
  @override
  late final GeneratedColumn<DateTime> closedAt = GeneratedColumn<DateTime>(
    'closed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _closeNoteMeta = const VerificationMeta(
    'closeNote',
  );
  @override
  late final GeneratedColumn<String> closeNote = GeneratedColumn<String>(
    'close_note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    code,
    name,
    thesis,
    planSell,
    assetClass,
    market,
    status,
    qty,
    cost,
    openedAt,
    closedAt,
    closeNote,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'position';
  @override
  VerificationContext validateIntegrity(
    Insertable<Position> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('thesis')) {
      context.handle(
        _thesisMeta,
        thesis.isAcceptableOrUnknown(data['thesis']!, _thesisMeta),
      );
    }
    if (data.containsKey('plan_sell')) {
      context.handle(
        _planSellMeta,
        planSell.isAcceptableOrUnknown(data['plan_sell']!, _planSellMeta),
      );
    }
    if (data.containsKey('asset_class')) {
      context.handle(
        _assetClassMeta,
        assetClass.isAcceptableOrUnknown(data['asset_class']!, _assetClassMeta),
      );
    }
    if (data.containsKey('market')) {
      context.handle(
        _marketMeta,
        market.isAcceptableOrUnknown(data['market']!, _marketMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('qty')) {
      context.handle(
        _qtyMeta,
        qty.isAcceptableOrUnknown(data['qty']!, _qtyMeta),
      );
    }
    if (data.containsKey('cost')) {
      context.handle(
        _costMeta,
        cost.isAcceptableOrUnknown(data['cost']!, _costMeta),
      );
    }
    if (data.containsKey('opened_at')) {
      context.handle(
        _openedAtMeta,
        openedAt.isAcceptableOrUnknown(data['opened_at']!, _openedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_openedAtMeta);
    }
    if (data.containsKey('closed_at')) {
      context.handle(
        _closedAtMeta,
        closedAt.isAcceptableOrUnknown(data['closed_at']!, _closedAtMeta),
      );
    }
    if (data.containsKey('close_note')) {
      context.handle(
        _closeNoteMeta,
        closeNote.isAcceptableOrUnknown(data['close_note']!, _closeNoteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Position map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Position(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      thesis: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}thesis'],
      )!,
      planSell: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plan_sell'],
      )!,
      assetClass: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}asset_class'],
      )!,
      market: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}market'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      qty: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}qty'],
      ),
      cost: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cost'],
      ),
      openedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}opened_at'],
      )!,
      closedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}closed_at'],
      ),
      closeNote: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}close_note'],
      ),
    );
  }

  @override
  $PositionsTable createAlias(String alias) {
    return $PositionsTable(attachedDatabase, alias);
  }
}

class Position extends DataClass implements Insertable<Position> {
  final int id;
  final String code;
  final String name;
  final String thesis;
  final String planSell;

  /// 资产类别（股票 / 基金·ETF / 债券·固收 / 黄金·大宗 / 外汇 / 加密资产 / 衍生品 / 其他）
  /// 与独立色标见 PRD §15.6；schema v3 新增
  final String assetClass;

  /// 市场（中国内地 / 中国香港 / 美国 / 其他海外 / 全球），schema v3 新增
  final String market;

  /// open 持有中 / closed 已了结
  final String status;
  final double? qty;
  final double? cost;
  final DateTime openedAt;
  final DateTime? closedAt;
  final String? closeNote;
  const Position({
    required this.id,
    required this.code,
    required this.name,
    required this.thesis,
    required this.planSell,
    required this.assetClass,
    required this.market,
    required this.status,
    this.qty,
    this.cost,
    required this.openedAt,
    this.closedAt,
    this.closeNote,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['code'] = Variable<String>(code);
    map['name'] = Variable<String>(name);
    map['thesis'] = Variable<String>(thesis);
    map['plan_sell'] = Variable<String>(planSell);
    map['asset_class'] = Variable<String>(assetClass);
    map['market'] = Variable<String>(market);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || qty != null) {
      map['qty'] = Variable<double>(qty);
    }
    if (!nullToAbsent || cost != null) {
      map['cost'] = Variable<double>(cost);
    }
    map['opened_at'] = Variable<DateTime>(openedAt);
    if (!nullToAbsent || closedAt != null) {
      map['closed_at'] = Variable<DateTime>(closedAt);
    }
    if (!nullToAbsent || closeNote != null) {
      map['close_note'] = Variable<String>(closeNote);
    }
    return map;
  }

  PositionsCompanion toCompanion(bool nullToAbsent) {
    return PositionsCompanion(
      id: Value(id),
      code: Value(code),
      name: Value(name),
      thesis: Value(thesis),
      planSell: Value(planSell),
      assetClass: Value(assetClass),
      market: Value(market),
      status: Value(status),
      qty: qty == null && nullToAbsent ? const Value.absent() : Value(qty),
      cost: cost == null && nullToAbsent ? const Value.absent() : Value(cost),
      openedAt: Value(openedAt),
      closedAt: closedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(closedAt),
      closeNote: closeNote == null && nullToAbsent
          ? const Value.absent()
          : Value(closeNote),
    );
  }

  factory Position.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Position(
      id: serializer.fromJson<int>(json['id']),
      code: serializer.fromJson<String>(json['code']),
      name: serializer.fromJson<String>(json['name']),
      thesis: serializer.fromJson<String>(json['thesis']),
      planSell: serializer.fromJson<String>(json['planSell']),
      assetClass: serializer.fromJson<String>(json['assetClass']),
      market: serializer.fromJson<String>(json['market']),
      status: serializer.fromJson<String>(json['status']),
      qty: serializer.fromJson<double?>(json['qty']),
      cost: serializer.fromJson<double?>(json['cost']),
      openedAt: serializer.fromJson<DateTime>(json['openedAt']),
      closedAt: serializer.fromJson<DateTime?>(json['closedAt']),
      closeNote: serializer.fromJson<String?>(json['closeNote']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'code': serializer.toJson<String>(code),
      'name': serializer.toJson<String>(name),
      'thesis': serializer.toJson<String>(thesis),
      'planSell': serializer.toJson<String>(planSell),
      'assetClass': serializer.toJson<String>(assetClass),
      'market': serializer.toJson<String>(market),
      'status': serializer.toJson<String>(status),
      'qty': serializer.toJson<double?>(qty),
      'cost': serializer.toJson<double?>(cost),
      'openedAt': serializer.toJson<DateTime>(openedAt),
      'closedAt': serializer.toJson<DateTime?>(closedAt),
      'closeNote': serializer.toJson<String?>(closeNote),
    };
  }

  Position copyWith({
    int? id,
    String? code,
    String? name,
    String? thesis,
    String? planSell,
    String? assetClass,
    String? market,
    String? status,
    Value<double?> qty = const Value.absent(),
    Value<double?> cost = const Value.absent(),
    DateTime? openedAt,
    Value<DateTime?> closedAt = const Value.absent(),
    Value<String?> closeNote = const Value.absent(),
  }) => Position(
    id: id ?? this.id,
    code: code ?? this.code,
    name: name ?? this.name,
    thesis: thesis ?? this.thesis,
    planSell: planSell ?? this.planSell,
    assetClass: assetClass ?? this.assetClass,
    market: market ?? this.market,
    status: status ?? this.status,
    qty: qty.present ? qty.value : this.qty,
    cost: cost.present ? cost.value : this.cost,
    openedAt: openedAt ?? this.openedAt,
    closedAt: closedAt.present ? closedAt.value : this.closedAt,
    closeNote: closeNote.present ? closeNote.value : this.closeNote,
  );
  Position copyWithCompanion(PositionsCompanion data) {
    return Position(
      id: data.id.present ? data.id.value : this.id,
      code: data.code.present ? data.code.value : this.code,
      name: data.name.present ? data.name.value : this.name,
      thesis: data.thesis.present ? data.thesis.value : this.thesis,
      planSell: data.planSell.present ? data.planSell.value : this.planSell,
      assetClass: data.assetClass.present
          ? data.assetClass.value
          : this.assetClass,
      market: data.market.present ? data.market.value : this.market,
      status: data.status.present ? data.status.value : this.status,
      qty: data.qty.present ? data.qty.value : this.qty,
      cost: data.cost.present ? data.cost.value : this.cost,
      openedAt: data.openedAt.present ? data.openedAt.value : this.openedAt,
      closedAt: data.closedAt.present ? data.closedAt.value : this.closedAt,
      closeNote: data.closeNote.present ? data.closeNote.value : this.closeNote,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Position(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('thesis: $thesis, ')
          ..write('planSell: $planSell, ')
          ..write('assetClass: $assetClass, ')
          ..write('market: $market, ')
          ..write('status: $status, ')
          ..write('qty: $qty, ')
          ..write('cost: $cost, ')
          ..write('openedAt: $openedAt, ')
          ..write('closedAt: $closedAt, ')
          ..write('closeNote: $closeNote')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    code,
    name,
    thesis,
    planSell,
    assetClass,
    market,
    status,
    qty,
    cost,
    openedAt,
    closedAt,
    closeNote,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Position &&
          other.id == this.id &&
          other.code == this.code &&
          other.name == this.name &&
          other.thesis == this.thesis &&
          other.planSell == this.planSell &&
          other.assetClass == this.assetClass &&
          other.market == this.market &&
          other.status == this.status &&
          other.qty == this.qty &&
          other.cost == this.cost &&
          other.openedAt == this.openedAt &&
          other.closedAt == this.closedAt &&
          other.closeNote == this.closeNote);
}

class PositionsCompanion extends UpdateCompanion<Position> {
  final Value<int> id;
  final Value<String> code;
  final Value<String> name;
  final Value<String> thesis;
  final Value<String> planSell;
  final Value<String> assetClass;
  final Value<String> market;
  final Value<String> status;
  final Value<double?> qty;
  final Value<double?> cost;
  final Value<DateTime> openedAt;
  final Value<DateTime?> closedAt;
  final Value<String?> closeNote;
  const PositionsCompanion({
    this.id = const Value.absent(),
    this.code = const Value.absent(),
    this.name = const Value.absent(),
    this.thesis = const Value.absent(),
    this.planSell = const Value.absent(),
    this.assetClass = const Value.absent(),
    this.market = const Value.absent(),
    this.status = const Value.absent(),
    this.qty = const Value.absent(),
    this.cost = const Value.absent(),
    this.openedAt = const Value.absent(),
    this.closedAt = const Value.absent(),
    this.closeNote = const Value.absent(),
  });
  PositionsCompanion.insert({
    this.id = const Value.absent(),
    required String code,
    required String name,
    this.thesis = const Value.absent(),
    this.planSell = const Value.absent(),
    this.assetClass = const Value.absent(),
    this.market = const Value.absent(),
    this.status = const Value.absent(),
    this.qty = const Value.absent(),
    this.cost = const Value.absent(),
    required DateTime openedAt,
    this.closedAt = const Value.absent(),
    this.closeNote = const Value.absent(),
  }) : code = Value(code),
       name = Value(name),
       openedAt = Value(openedAt);
  static Insertable<Position> custom({
    Expression<int>? id,
    Expression<String>? code,
    Expression<String>? name,
    Expression<String>? thesis,
    Expression<String>? planSell,
    Expression<String>? assetClass,
    Expression<String>? market,
    Expression<String>? status,
    Expression<double>? qty,
    Expression<double>? cost,
    Expression<DateTime>? openedAt,
    Expression<DateTime>? closedAt,
    Expression<String>? closeNote,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (code != null) 'code': code,
      if (name != null) 'name': name,
      if (thesis != null) 'thesis': thesis,
      if (planSell != null) 'plan_sell': planSell,
      if (assetClass != null) 'asset_class': assetClass,
      if (market != null) 'market': market,
      if (status != null) 'status': status,
      if (qty != null) 'qty': qty,
      if (cost != null) 'cost': cost,
      if (openedAt != null) 'opened_at': openedAt,
      if (closedAt != null) 'closed_at': closedAt,
      if (closeNote != null) 'close_note': closeNote,
    });
  }

  PositionsCompanion copyWith({
    Value<int>? id,
    Value<String>? code,
    Value<String>? name,
    Value<String>? thesis,
    Value<String>? planSell,
    Value<String>? assetClass,
    Value<String>? market,
    Value<String>? status,
    Value<double?>? qty,
    Value<double?>? cost,
    Value<DateTime>? openedAt,
    Value<DateTime?>? closedAt,
    Value<String?>? closeNote,
  }) {
    return PositionsCompanion(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      thesis: thesis ?? this.thesis,
      planSell: planSell ?? this.planSell,
      assetClass: assetClass ?? this.assetClass,
      market: market ?? this.market,
      status: status ?? this.status,
      qty: qty ?? this.qty,
      cost: cost ?? this.cost,
      openedAt: openedAt ?? this.openedAt,
      closedAt: closedAt ?? this.closedAt,
      closeNote: closeNote ?? this.closeNote,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (thesis.present) {
      map['thesis'] = Variable<String>(thesis.value);
    }
    if (planSell.present) {
      map['plan_sell'] = Variable<String>(planSell.value);
    }
    if (assetClass.present) {
      map['asset_class'] = Variable<String>(assetClass.value);
    }
    if (market.present) {
      map['market'] = Variable<String>(market.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (qty.present) {
      map['qty'] = Variable<double>(qty.value);
    }
    if (cost.present) {
      map['cost'] = Variable<double>(cost.value);
    }
    if (openedAt.present) {
      map['opened_at'] = Variable<DateTime>(openedAt.value);
    }
    if (closedAt.present) {
      map['closed_at'] = Variable<DateTime>(closedAt.value);
    }
    if (closeNote.present) {
      map['close_note'] = Variable<String>(closeNote.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PositionsCompanion(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('thesis: $thesis, ')
          ..write('planSell: $planSell, ')
          ..write('assetClass: $assetClass, ')
          ..write('market: $market, ')
          ..write('status: $status, ')
          ..write('qty: $qty, ')
          ..write('cost: $cost, ')
          ..write('openedAt: $openedAt, ')
          ..write('closedAt: $closedAt, ')
          ..write('closeNote: $closeNote')
          ..write(')'))
        .toString();
  }
}

class $WatchesTable extends Watches with TableInfo<$WatchesTable, Watch> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WatchesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _thesisMeta = const VerificationMeta('thesis');
  @override
  late final GeneratedColumn<String> thesis = GeneratedColumn<String>(
    'thesis',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [id, code, name, thesis];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'watch';
  @override
  VerificationContext validateIntegrity(
    Insertable<Watch> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('thesis')) {
      context.handle(
        _thesisMeta,
        thesis.isAcceptableOrUnknown(data['thesis']!, _thesisMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Watch map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Watch(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      thesis: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}thesis'],
      )!,
    );
  }

  @override
  $WatchesTable createAlias(String alias) {
    return $WatchesTable(attachedDatabase, alias);
  }
}

class Watch extends DataClass implements Insertable<Watch> {
  final int id;
  final String code;
  final String name;
  final String thesis;
  const Watch({
    required this.id,
    required this.code,
    required this.name,
    required this.thesis,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['code'] = Variable<String>(code);
    map['name'] = Variable<String>(name);
    map['thesis'] = Variable<String>(thesis);
    return map;
  }

  WatchesCompanion toCompanion(bool nullToAbsent) {
    return WatchesCompanion(
      id: Value(id),
      code: Value(code),
      name: Value(name),
      thesis: Value(thesis),
    );
  }

  factory Watch.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Watch(
      id: serializer.fromJson<int>(json['id']),
      code: serializer.fromJson<String>(json['code']),
      name: serializer.fromJson<String>(json['name']),
      thesis: serializer.fromJson<String>(json['thesis']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'code': serializer.toJson<String>(code),
      'name': serializer.toJson<String>(name),
      'thesis': serializer.toJson<String>(thesis),
    };
  }

  Watch copyWith({int? id, String? code, String? name, String? thesis}) =>
      Watch(
        id: id ?? this.id,
        code: code ?? this.code,
        name: name ?? this.name,
        thesis: thesis ?? this.thesis,
      );
  Watch copyWithCompanion(WatchesCompanion data) {
    return Watch(
      id: data.id.present ? data.id.value : this.id,
      code: data.code.present ? data.code.value : this.code,
      name: data.name.present ? data.name.value : this.name,
      thesis: data.thesis.present ? data.thesis.value : this.thesis,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Watch(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('thesis: $thesis')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, code, name, thesis);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Watch &&
          other.id == this.id &&
          other.code == this.code &&
          other.name == this.name &&
          other.thesis == this.thesis);
}

class WatchesCompanion extends UpdateCompanion<Watch> {
  final Value<int> id;
  final Value<String> code;
  final Value<String> name;
  final Value<String> thesis;
  const WatchesCompanion({
    this.id = const Value.absent(),
    this.code = const Value.absent(),
    this.name = const Value.absent(),
    this.thesis = const Value.absent(),
  });
  WatchesCompanion.insert({
    this.id = const Value.absent(),
    required String code,
    required String name,
    this.thesis = const Value.absent(),
  }) : code = Value(code),
       name = Value(name);
  static Insertable<Watch> custom({
    Expression<int>? id,
    Expression<String>? code,
    Expression<String>? name,
    Expression<String>? thesis,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (code != null) 'code': code,
      if (name != null) 'name': name,
      if (thesis != null) 'thesis': thesis,
    });
  }

  WatchesCompanion copyWith({
    Value<int>? id,
    Value<String>? code,
    Value<String>? name,
    Value<String>? thesis,
  }) {
    return WatchesCompanion(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      thesis: thesis ?? this.thesis,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (thesis.present) {
      map['thesis'] = Variable<String>(thesis.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WatchesCompanion(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('thesis: $thesis')
          ..write(')'))
        .toString();
  }
}

class $TagsTable extends Tags with TableInfo<$TagsTable, Tag> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TagsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _catMeta = const VerificationMeta('cat');
  @override
  late final GeneratedColumn<String> cat = GeneratedColumn<String>(
    'cat',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('custom'),
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<String> color = GeneratedColumn<String>(
    'color',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _builtinMeta = const VerificationMeta(
    'builtin',
  );
  @override
  late final GeneratedColumn<bool> builtin = GeneratedColumn<bool>(
    'builtin',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("builtin" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, cat, color, builtin];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tag';
  @override
  VerificationContext validateIntegrity(
    Insertable<Tag> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('cat')) {
      context.handle(
        _catMeta,
        cat.isAcceptableOrUnknown(data['cat']!, _catMeta),
      );
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    }
    if (data.containsKey('builtin')) {
      context.handle(
        _builtinMeta,
        builtin.isAcceptableOrUnknown(data['builtin']!, _builtinMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Tag map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Tag(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      cat: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cat'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color'],
      ),
      builtin: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}builtin'],
      )!,
    );
  }

  @override
  $TagsTable createAlias(String alias) {
    return $TagsTable(attachedDatabase, alias);
  }
}

class Tag extends DataClass implements Insertable<Tag> {
  final int id;
  final String name;

  /// emotion 情绪 / action 动作 / custom 自定义
  final String cat;
  final String? color;
  final bool builtin;
  const Tag({
    required this.id,
    required this.name,
    required this.cat,
    this.color,
    required this.builtin,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['cat'] = Variable<String>(cat);
    if (!nullToAbsent || color != null) {
      map['color'] = Variable<String>(color);
    }
    map['builtin'] = Variable<bool>(builtin);
    return map;
  }

  TagsCompanion toCompanion(bool nullToAbsent) {
    return TagsCompanion(
      id: Value(id),
      name: Value(name),
      cat: Value(cat),
      color: color == null && nullToAbsent
          ? const Value.absent()
          : Value(color),
      builtin: Value(builtin),
    );
  }

  factory Tag.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Tag(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      cat: serializer.fromJson<String>(json['cat']),
      color: serializer.fromJson<String?>(json['color']),
      builtin: serializer.fromJson<bool>(json['builtin']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'cat': serializer.toJson<String>(cat),
      'color': serializer.toJson<String?>(color),
      'builtin': serializer.toJson<bool>(builtin),
    };
  }

  Tag copyWith({
    int? id,
    String? name,
    String? cat,
    Value<String?> color = const Value.absent(),
    bool? builtin,
  }) => Tag(
    id: id ?? this.id,
    name: name ?? this.name,
    cat: cat ?? this.cat,
    color: color.present ? color.value : this.color,
    builtin: builtin ?? this.builtin,
  );
  Tag copyWithCompanion(TagsCompanion data) {
    return Tag(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      cat: data.cat.present ? data.cat.value : this.cat,
      color: data.color.present ? data.color.value : this.color,
      builtin: data.builtin.present ? data.builtin.value : this.builtin,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Tag(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('cat: $cat, ')
          ..write('color: $color, ')
          ..write('builtin: $builtin')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, cat, color, builtin);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Tag &&
          other.id == this.id &&
          other.name == this.name &&
          other.cat == this.cat &&
          other.color == this.color &&
          other.builtin == this.builtin);
}

class TagsCompanion extends UpdateCompanion<Tag> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> cat;
  final Value<String?> color;
  final Value<bool> builtin;
  const TagsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.cat = const Value.absent(),
    this.color = const Value.absent(),
    this.builtin = const Value.absent(),
  });
  TagsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.cat = const Value.absent(),
    this.color = const Value.absent(),
    this.builtin = const Value.absent(),
  }) : name = Value(name);
  static Insertable<Tag> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? cat,
    Expression<String>? color,
    Expression<bool>? builtin,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (cat != null) 'cat': cat,
      if (color != null) 'color': color,
      if (builtin != null) 'builtin': builtin,
    });
  }

  TagsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? cat,
    Value<String?>? color,
    Value<bool>? builtin,
  }) {
    return TagsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      cat: cat ?? this.cat,
      color: color ?? this.color,
      builtin: builtin ?? this.builtin,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (cat.present) {
      map['cat'] = Variable<String>(cat.value);
    }
    if (color.present) {
      map['color'] = Variable<String>(color.value);
    }
    if (builtin.present) {
      map['builtin'] = Variable<bool>(builtin.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TagsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('cat: $cat, ')
          ..write('color: $color, ')
          ..write('builtin: $builtin')
          ..write(')'))
        .toString();
  }
}

class $AppMetaTable extends AppMeta with TableInfo<$AppMetaTable, AppMetaData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppMetaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_meta';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppMetaData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppMetaData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppMetaData(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $AppMetaTable createAlias(String alias) {
    return $AppMetaTable(attachedDatabase, alias);
  }
}

class AppMetaData extends DataClass implements Insertable<AppMetaData> {
  final String key;
  final String value;
  const AppMetaData({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  AppMetaCompanion toCompanion(bool nullToAbsent) {
    return AppMetaCompanion(key: Value(key), value: Value(value));
  }

  factory AppMetaData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppMetaData(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  AppMetaData copyWith({String? key, String? value}) =>
      AppMetaData(key: key ?? this.key, value: value ?? this.value);
  AppMetaData copyWithCompanion(AppMetaCompanion data) {
    return AppMetaData(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppMetaData(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppMetaData &&
          other.key == this.key &&
          other.value == this.value);
}

class AppMetaCompanion extends UpdateCompanion<AppMetaData> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const AppMetaCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppMetaCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<AppMetaData> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppMetaCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return AppMetaCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppMetaCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $DayLogsTable dayLogs = $DayLogsTable(this);
  late final $NotesTable notes = $NotesTable(this);
  late final $PositionsTable positions = $PositionsTable(this);
  late final $WatchesTable watches = $WatchesTable(this);
  late final $TagsTable tags = $TagsTable(this);
  late final $AppMetaTable appMeta = $AppMetaTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    dayLogs,
    notes,
    positions,
    watches,
    tags,
    appMeta,
  ];
}

typedef $$DayLogsTableCreateCompanionBuilder =
    DayLogsCompanion Function({
      Value<int> id,
      required String date,
      Value<int> phase,
      Value<int?> feel,
      Value<int?> mood,
      Value<String> word,
      Value<String> didRight,
      Value<String> didWrong,
      Value<int?> discipline,
      Value<String> brokenRule,
      Value<String> tomorrow,
      Value<String> extraText,
      Value<int?> score,
      Value<String?> coverPhoto,
      Value<double> coverZoom,
      Value<double> coverCx,
      Value<double> coverCy,
      Value<bool> isFull,
      Value<int?> lostToday,
      Value<int?> lossInPlan,
      Value<String> lossRule,
      Value<String> lossTomorrow,
      required DateTime createdAt,
      required DateTime updatedAt,
    });
typedef $$DayLogsTableUpdateCompanionBuilder =
    DayLogsCompanion Function({
      Value<int> id,
      Value<String> date,
      Value<int> phase,
      Value<int?> feel,
      Value<int?> mood,
      Value<String> word,
      Value<String> didRight,
      Value<String> didWrong,
      Value<int?> discipline,
      Value<String> brokenRule,
      Value<String> tomorrow,
      Value<String> extraText,
      Value<int?> score,
      Value<String?> coverPhoto,
      Value<double> coverZoom,
      Value<double> coverCx,
      Value<double> coverCy,
      Value<bool> isFull,
      Value<int?> lostToday,
      Value<int?> lossInPlan,
      Value<String> lossRule,
      Value<String> lossTomorrow,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

class $$DayLogsTableFilterComposer
    extends Composer<_$AppDatabase, $DayLogsTable> {
  $$DayLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get phase => $composableBuilder(
    column: $table.phase,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get feel => $composableBuilder(
    column: $table.feel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get mood => $composableBuilder(
    column: $table.mood,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get word => $composableBuilder(
    column: $table.word,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get didRight => $composableBuilder(
    column: $table.didRight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get didWrong => $composableBuilder(
    column: $table.didWrong,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get discipline => $composableBuilder(
    column: $table.discipline,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get brokenRule => $composableBuilder(
    column: $table.brokenRule,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tomorrow => $composableBuilder(
    column: $table.tomorrow,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get extraText => $composableBuilder(
    column: $table.extraText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get coverPhoto => $composableBuilder(
    column: $table.coverPhoto,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get coverZoom => $composableBuilder(
    column: $table.coverZoom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get coverCx => $composableBuilder(
    column: $table.coverCx,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get coverCy => $composableBuilder(
    column: $table.coverCy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFull => $composableBuilder(
    column: $table.isFull,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lostToday => $composableBuilder(
    column: $table.lostToday,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lossInPlan => $composableBuilder(
    column: $table.lossInPlan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lossRule => $composableBuilder(
    column: $table.lossRule,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lossTomorrow => $composableBuilder(
    column: $table.lossTomorrow,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DayLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $DayLogsTable> {
  $$DayLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get phase => $composableBuilder(
    column: $table.phase,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get feel => $composableBuilder(
    column: $table.feel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get mood => $composableBuilder(
    column: $table.mood,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get word => $composableBuilder(
    column: $table.word,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get didRight => $composableBuilder(
    column: $table.didRight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get didWrong => $composableBuilder(
    column: $table.didWrong,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get discipline => $composableBuilder(
    column: $table.discipline,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get brokenRule => $composableBuilder(
    column: $table.brokenRule,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tomorrow => $composableBuilder(
    column: $table.tomorrow,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get extraText => $composableBuilder(
    column: $table.extraText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get coverPhoto => $composableBuilder(
    column: $table.coverPhoto,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get coverZoom => $composableBuilder(
    column: $table.coverZoom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get coverCx => $composableBuilder(
    column: $table.coverCx,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get coverCy => $composableBuilder(
    column: $table.coverCy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFull => $composableBuilder(
    column: $table.isFull,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lostToday => $composableBuilder(
    column: $table.lostToday,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lossInPlan => $composableBuilder(
    column: $table.lossInPlan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lossRule => $composableBuilder(
    column: $table.lossRule,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lossTomorrow => $composableBuilder(
    column: $table.lossTomorrow,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DayLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DayLogsTable> {
  $$DayLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get phase =>
      $composableBuilder(column: $table.phase, builder: (column) => column);

  GeneratedColumn<int> get feel =>
      $composableBuilder(column: $table.feel, builder: (column) => column);

  GeneratedColumn<int> get mood =>
      $composableBuilder(column: $table.mood, builder: (column) => column);

  GeneratedColumn<String> get word =>
      $composableBuilder(column: $table.word, builder: (column) => column);

  GeneratedColumn<String> get didRight =>
      $composableBuilder(column: $table.didRight, builder: (column) => column);

  GeneratedColumn<String> get didWrong =>
      $composableBuilder(column: $table.didWrong, builder: (column) => column);

  GeneratedColumn<int> get discipline => $composableBuilder(
    column: $table.discipline,
    builder: (column) => column,
  );

  GeneratedColumn<String> get brokenRule => $composableBuilder(
    column: $table.brokenRule,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tomorrow =>
      $composableBuilder(column: $table.tomorrow, builder: (column) => column);

  GeneratedColumn<String> get extraText =>
      $composableBuilder(column: $table.extraText, builder: (column) => column);

  GeneratedColumn<int> get score =>
      $composableBuilder(column: $table.score, builder: (column) => column);

  GeneratedColumn<String> get coverPhoto => $composableBuilder(
    column: $table.coverPhoto,
    builder: (column) => column,
  );

  GeneratedColumn<double> get coverZoom =>
      $composableBuilder(column: $table.coverZoom, builder: (column) => column);

  GeneratedColumn<double> get coverCx =>
      $composableBuilder(column: $table.coverCx, builder: (column) => column);

  GeneratedColumn<double> get coverCy =>
      $composableBuilder(column: $table.coverCy, builder: (column) => column);

  GeneratedColumn<bool> get isFull =>
      $composableBuilder(column: $table.isFull, builder: (column) => column);

  GeneratedColumn<int> get lostToday =>
      $composableBuilder(column: $table.lostToday, builder: (column) => column);

  GeneratedColumn<int> get lossInPlan => $composableBuilder(
    column: $table.lossInPlan,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lossRule =>
      $composableBuilder(column: $table.lossRule, builder: (column) => column);

  GeneratedColumn<String> get lossTomorrow => $composableBuilder(
    column: $table.lossTomorrow,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$DayLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DayLogsTable,
          DayLog,
          $$DayLogsTableFilterComposer,
          $$DayLogsTableOrderingComposer,
          $$DayLogsTableAnnotationComposer,
          $$DayLogsTableCreateCompanionBuilder,
          $$DayLogsTableUpdateCompanionBuilder,
          (DayLog, BaseReferences<_$AppDatabase, $DayLogsTable, DayLog>),
          DayLog,
          PrefetchHooks Function()
        > {
  $$DayLogsTableTableManager(_$AppDatabase db, $DayLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DayLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DayLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DayLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<int> phase = const Value.absent(),
                Value<int?> feel = const Value.absent(),
                Value<int?> mood = const Value.absent(),
                Value<String> word = const Value.absent(),
                Value<String> didRight = const Value.absent(),
                Value<String> didWrong = const Value.absent(),
                Value<int?> discipline = const Value.absent(),
                Value<String> brokenRule = const Value.absent(),
                Value<String> tomorrow = const Value.absent(),
                Value<String> extraText = const Value.absent(),
                Value<int?> score = const Value.absent(),
                Value<String?> coverPhoto = const Value.absent(),
                Value<double> coverZoom = const Value.absent(),
                Value<double> coverCx = const Value.absent(),
                Value<double> coverCy = const Value.absent(),
                Value<bool> isFull = const Value.absent(),
                Value<int?> lostToday = const Value.absent(),
                Value<int?> lossInPlan = const Value.absent(),
                Value<String> lossRule = const Value.absent(),
                Value<String> lossTomorrow = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => DayLogsCompanion(
                id: id,
                date: date,
                phase: phase,
                feel: feel,
                mood: mood,
                word: word,
                didRight: didRight,
                didWrong: didWrong,
                discipline: discipline,
                brokenRule: brokenRule,
                tomorrow: tomorrow,
                extraText: extraText,
                score: score,
                coverPhoto: coverPhoto,
                coverZoom: coverZoom,
                coverCx: coverCx,
                coverCy: coverCy,
                isFull: isFull,
                lostToday: lostToday,
                lossInPlan: lossInPlan,
                lossRule: lossRule,
                lossTomorrow: lossTomorrow,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String date,
                Value<int> phase = const Value.absent(),
                Value<int?> feel = const Value.absent(),
                Value<int?> mood = const Value.absent(),
                Value<String> word = const Value.absent(),
                Value<String> didRight = const Value.absent(),
                Value<String> didWrong = const Value.absent(),
                Value<int?> discipline = const Value.absent(),
                Value<String> brokenRule = const Value.absent(),
                Value<String> tomorrow = const Value.absent(),
                Value<String> extraText = const Value.absent(),
                Value<int?> score = const Value.absent(),
                Value<String?> coverPhoto = const Value.absent(),
                Value<double> coverZoom = const Value.absent(),
                Value<double> coverCx = const Value.absent(),
                Value<double> coverCy = const Value.absent(),
                Value<bool> isFull = const Value.absent(),
                Value<int?> lostToday = const Value.absent(),
                Value<int?> lossInPlan = const Value.absent(),
                Value<String> lossRule = const Value.absent(),
                Value<String> lossTomorrow = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => DayLogsCompanion.insert(
                id: id,
                date: date,
                phase: phase,
                feel: feel,
                mood: mood,
                word: word,
                didRight: didRight,
                didWrong: didWrong,
                discipline: discipline,
                brokenRule: brokenRule,
                tomorrow: tomorrow,
                extraText: extraText,
                score: score,
                coverPhoto: coverPhoto,
                coverZoom: coverZoom,
                coverCx: coverCx,
                coverCy: coverCy,
                isFull: isFull,
                lostToday: lostToday,
                lossInPlan: lossInPlan,
                lossRule: lossRule,
                lossTomorrow: lossTomorrow,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DayLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DayLogsTable,
      DayLog,
      $$DayLogsTableFilterComposer,
      $$DayLogsTableOrderingComposer,
      $$DayLogsTableAnnotationComposer,
      $$DayLogsTableCreateCompanionBuilder,
      $$DayLogsTableUpdateCompanionBuilder,
      (DayLog, BaseReferences<_$AppDatabase, $DayLogsTable, DayLog>),
      DayLog,
      PrefetchHooks Function()
    >;
typedef $$NotesTableCreateCompanionBuilder =
    NotesCompanion Function({
      Value<int> id,
      required String date,
      required String time,
      required String kind,
      Value<bool?> acted,
      Value<int?> mood,
      required String content,
      Value<String?> audioPath,
      Value<String> tagIds,
      Value<String?> ticker,
      required DateTime createdAt,
    });
typedef $$NotesTableUpdateCompanionBuilder =
    NotesCompanion Function({
      Value<int> id,
      Value<String> date,
      Value<String> time,
      Value<String> kind,
      Value<bool?> acted,
      Value<int?> mood,
      Value<String> content,
      Value<String?> audioPath,
      Value<String> tagIds,
      Value<String?> ticker,
      Value<DateTime> createdAt,
    });

class $$NotesTableFilterComposer extends Composer<_$AppDatabase, $NotesTable> {
  $$NotesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get time => $composableBuilder(
    column: $table.time,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get acted => $composableBuilder(
    column: $table.acted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get mood => $composableBuilder(
    column: $table.mood,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audioPath => $composableBuilder(
    column: $table.audioPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tagIds => $composableBuilder(
    column: $table.tagIds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ticker => $composableBuilder(
    column: $table.ticker,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$NotesTableOrderingComposer
    extends Composer<_$AppDatabase, $NotesTable> {
  $$NotesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get time => $composableBuilder(
    column: $table.time,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get acted => $composableBuilder(
    column: $table.acted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get mood => $composableBuilder(
    column: $table.mood,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audioPath => $composableBuilder(
    column: $table.audioPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tagIds => $composableBuilder(
    column: $table.tagIds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ticker => $composableBuilder(
    column: $table.ticker,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NotesTableAnnotationComposer
    extends Composer<_$AppDatabase, $NotesTable> {
  $$NotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get time =>
      $composableBuilder(column: $table.time, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<bool> get acted =>
      $composableBuilder(column: $table.acted, builder: (column) => column);

  GeneratedColumn<int> get mood =>
      $composableBuilder(column: $table.mood, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<String> get audioPath =>
      $composableBuilder(column: $table.audioPath, builder: (column) => column);

  GeneratedColumn<String> get tagIds =>
      $composableBuilder(column: $table.tagIds, builder: (column) => column);

  GeneratedColumn<String> get ticker =>
      $composableBuilder(column: $table.ticker, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$NotesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NotesTable,
          Note,
          $$NotesTableFilterComposer,
          $$NotesTableOrderingComposer,
          $$NotesTableAnnotationComposer,
          $$NotesTableCreateCompanionBuilder,
          $$NotesTableUpdateCompanionBuilder,
          (Note, BaseReferences<_$AppDatabase, $NotesTable, Note>),
          Note,
          PrefetchHooks Function()
        > {
  $$NotesTableTableManager(_$AppDatabase db, $NotesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<String> time = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<bool?> acted = const Value.absent(),
                Value<int?> mood = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<String?> audioPath = const Value.absent(),
                Value<String> tagIds = const Value.absent(),
                Value<String?> ticker = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => NotesCompanion(
                id: id,
                date: date,
                time: time,
                kind: kind,
                acted: acted,
                mood: mood,
                content: content,
                audioPath: audioPath,
                tagIds: tagIds,
                ticker: ticker,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String date,
                required String time,
                required String kind,
                Value<bool?> acted = const Value.absent(),
                Value<int?> mood = const Value.absent(),
                required String content,
                Value<String?> audioPath = const Value.absent(),
                Value<String> tagIds = const Value.absent(),
                Value<String?> ticker = const Value.absent(),
                required DateTime createdAt,
              }) => NotesCompanion.insert(
                id: id,
                date: date,
                time: time,
                kind: kind,
                acted: acted,
                mood: mood,
                content: content,
                audioPath: audioPath,
                tagIds: tagIds,
                ticker: ticker,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$NotesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NotesTable,
      Note,
      $$NotesTableFilterComposer,
      $$NotesTableOrderingComposer,
      $$NotesTableAnnotationComposer,
      $$NotesTableCreateCompanionBuilder,
      $$NotesTableUpdateCompanionBuilder,
      (Note, BaseReferences<_$AppDatabase, $NotesTable, Note>),
      Note,
      PrefetchHooks Function()
    >;
typedef $$PositionsTableCreateCompanionBuilder =
    PositionsCompanion Function({
      Value<int> id,
      required String code,
      required String name,
      Value<String> thesis,
      Value<String> planSell,
      Value<String> assetClass,
      Value<String> market,
      Value<String> status,
      Value<double?> qty,
      Value<double?> cost,
      required DateTime openedAt,
      Value<DateTime?> closedAt,
      Value<String?> closeNote,
    });
typedef $$PositionsTableUpdateCompanionBuilder =
    PositionsCompanion Function({
      Value<int> id,
      Value<String> code,
      Value<String> name,
      Value<String> thesis,
      Value<String> planSell,
      Value<String> assetClass,
      Value<String> market,
      Value<String> status,
      Value<double?> qty,
      Value<double?> cost,
      Value<DateTime> openedAt,
      Value<DateTime?> closedAt,
      Value<String?> closeNote,
    });

class $$PositionsTableFilterComposer
    extends Composer<_$AppDatabase, $PositionsTable> {
  $$PositionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get thesis => $composableBuilder(
    column: $table.thesis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get planSell => $composableBuilder(
    column: $table.planSell,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get assetClass => $composableBuilder(
    column: $table.assetClass,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get market => $composableBuilder(
    column: $table.market,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get qty => $composableBuilder(
    column: $table.qty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get cost => $composableBuilder(
    column: $table.cost,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get openedAt => $composableBuilder(
    column: $table.openedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get closedAt => $composableBuilder(
    column: $table.closedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get closeNote => $composableBuilder(
    column: $table.closeNote,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PositionsTableOrderingComposer
    extends Composer<_$AppDatabase, $PositionsTable> {
  $$PositionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get thesis => $composableBuilder(
    column: $table.thesis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get planSell => $composableBuilder(
    column: $table.planSell,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get assetClass => $composableBuilder(
    column: $table.assetClass,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get market => $composableBuilder(
    column: $table.market,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get qty => $composableBuilder(
    column: $table.qty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get cost => $composableBuilder(
    column: $table.cost,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get openedAt => $composableBuilder(
    column: $table.openedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get closedAt => $composableBuilder(
    column: $table.closedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get closeNote => $composableBuilder(
    column: $table.closeNote,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PositionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PositionsTable> {
  $$PositionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get thesis =>
      $composableBuilder(column: $table.thesis, builder: (column) => column);

  GeneratedColumn<String> get planSell =>
      $composableBuilder(column: $table.planSell, builder: (column) => column);

  GeneratedColumn<String> get assetClass => $composableBuilder(
    column: $table.assetClass,
    builder: (column) => column,
  );

  GeneratedColumn<String> get market =>
      $composableBuilder(column: $table.market, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<double> get qty =>
      $composableBuilder(column: $table.qty, builder: (column) => column);

  GeneratedColumn<double> get cost =>
      $composableBuilder(column: $table.cost, builder: (column) => column);

  GeneratedColumn<DateTime> get openedAt =>
      $composableBuilder(column: $table.openedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get closedAt =>
      $composableBuilder(column: $table.closedAt, builder: (column) => column);

  GeneratedColumn<String> get closeNote =>
      $composableBuilder(column: $table.closeNote, builder: (column) => column);
}

class $$PositionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PositionsTable,
          Position,
          $$PositionsTableFilterComposer,
          $$PositionsTableOrderingComposer,
          $$PositionsTableAnnotationComposer,
          $$PositionsTableCreateCompanionBuilder,
          $$PositionsTableUpdateCompanionBuilder,
          (Position, BaseReferences<_$AppDatabase, $PositionsTable, Position>),
          Position,
          PrefetchHooks Function()
        > {
  $$PositionsTableTableManager(_$AppDatabase db, $PositionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PositionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PositionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PositionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> thesis = const Value.absent(),
                Value<String> planSell = const Value.absent(),
                Value<String> assetClass = const Value.absent(),
                Value<String> market = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<double?> qty = const Value.absent(),
                Value<double?> cost = const Value.absent(),
                Value<DateTime> openedAt = const Value.absent(),
                Value<DateTime?> closedAt = const Value.absent(),
                Value<String?> closeNote = const Value.absent(),
              }) => PositionsCompanion(
                id: id,
                code: code,
                name: name,
                thesis: thesis,
                planSell: planSell,
                assetClass: assetClass,
                market: market,
                status: status,
                qty: qty,
                cost: cost,
                openedAt: openedAt,
                closedAt: closedAt,
                closeNote: closeNote,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String code,
                required String name,
                Value<String> thesis = const Value.absent(),
                Value<String> planSell = const Value.absent(),
                Value<String> assetClass = const Value.absent(),
                Value<String> market = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<double?> qty = const Value.absent(),
                Value<double?> cost = const Value.absent(),
                required DateTime openedAt,
                Value<DateTime?> closedAt = const Value.absent(),
                Value<String?> closeNote = const Value.absent(),
              }) => PositionsCompanion.insert(
                id: id,
                code: code,
                name: name,
                thesis: thesis,
                planSell: planSell,
                assetClass: assetClass,
                market: market,
                status: status,
                qty: qty,
                cost: cost,
                openedAt: openedAt,
                closedAt: closedAt,
                closeNote: closeNote,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PositionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PositionsTable,
      Position,
      $$PositionsTableFilterComposer,
      $$PositionsTableOrderingComposer,
      $$PositionsTableAnnotationComposer,
      $$PositionsTableCreateCompanionBuilder,
      $$PositionsTableUpdateCompanionBuilder,
      (Position, BaseReferences<_$AppDatabase, $PositionsTable, Position>),
      Position,
      PrefetchHooks Function()
    >;
typedef $$WatchesTableCreateCompanionBuilder =
    WatchesCompanion Function({
      Value<int> id,
      required String code,
      required String name,
      Value<String> thesis,
    });
typedef $$WatchesTableUpdateCompanionBuilder =
    WatchesCompanion Function({
      Value<int> id,
      Value<String> code,
      Value<String> name,
      Value<String> thesis,
    });

class $$WatchesTableFilterComposer
    extends Composer<_$AppDatabase, $WatchesTable> {
  $$WatchesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get thesis => $composableBuilder(
    column: $table.thesis,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WatchesTableOrderingComposer
    extends Composer<_$AppDatabase, $WatchesTable> {
  $$WatchesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get thesis => $composableBuilder(
    column: $table.thesis,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WatchesTableAnnotationComposer
    extends Composer<_$AppDatabase, $WatchesTable> {
  $$WatchesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get thesis =>
      $composableBuilder(column: $table.thesis, builder: (column) => column);
}

class $$WatchesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WatchesTable,
          Watch,
          $$WatchesTableFilterComposer,
          $$WatchesTableOrderingComposer,
          $$WatchesTableAnnotationComposer,
          $$WatchesTableCreateCompanionBuilder,
          $$WatchesTableUpdateCompanionBuilder,
          (Watch, BaseReferences<_$AppDatabase, $WatchesTable, Watch>),
          Watch,
          PrefetchHooks Function()
        > {
  $$WatchesTableTableManager(_$AppDatabase db, $WatchesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WatchesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WatchesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WatchesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> thesis = const Value.absent(),
              }) => WatchesCompanion(
                id: id,
                code: code,
                name: name,
                thesis: thesis,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String code,
                required String name,
                Value<String> thesis = const Value.absent(),
              }) => WatchesCompanion.insert(
                id: id,
                code: code,
                name: name,
                thesis: thesis,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WatchesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WatchesTable,
      Watch,
      $$WatchesTableFilterComposer,
      $$WatchesTableOrderingComposer,
      $$WatchesTableAnnotationComposer,
      $$WatchesTableCreateCompanionBuilder,
      $$WatchesTableUpdateCompanionBuilder,
      (Watch, BaseReferences<_$AppDatabase, $WatchesTable, Watch>),
      Watch,
      PrefetchHooks Function()
    >;
typedef $$TagsTableCreateCompanionBuilder =
    TagsCompanion Function({
      Value<int> id,
      required String name,
      Value<String> cat,
      Value<String?> color,
      Value<bool> builtin,
    });
typedef $$TagsTableUpdateCompanionBuilder =
    TagsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> cat,
      Value<String?> color,
      Value<bool> builtin,
    });

class $$TagsTableFilterComposer extends Composer<_$AppDatabase, $TagsTable> {
  $$TagsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cat => $composableBuilder(
    column: $table.cat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get builtin => $composableBuilder(
    column: $table.builtin,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TagsTableOrderingComposer extends Composer<_$AppDatabase, $TagsTable> {
  $$TagsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cat => $composableBuilder(
    column: $table.cat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get builtin => $composableBuilder(
    column: $table.builtin,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TagsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TagsTable> {
  $$TagsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get cat =>
      $composableBuilder(column: $table.cat, builder: (column) => column);

  GeneratedColumn<String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<bool> get builtin =>
      $composableBuilder(column: $table.builtin, builder: (column) => column);
}

class $$TagsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TagsTable,
          Tag,
          $$TagsTableFilterComposer,
          $$TagsTableOrderingComposer,
          $$TagsTableAnnotationComposer,
          $$TagsTableCreateCompanionBuilder,
          $$TagsTableUpdateCompanionBuilder,
          (Tag, BaseReferences<_$AppDatabase, $TagsTable, Tag>),
          Tag,
          PrefetchHooks Function()
        > {
  $$TagsTableTableManager(_$AppDatabase db, $TagsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TagsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TagsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TagsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> cat = const Value.absent(),
                Value<String?> color = const Value.absent(),
                Value<bool> builtin = const Value.absent(),
              }) => TagsCompanion(
                id: id,
                name: name,
                cat: cat,
                color: color,
                builtin: builtin,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<String> cat = const Value.absent(),
                Value<String?> color = const Value.absent(),
                Value<bool> builtin = const Value.absent(),
              }) => TagsCompanion.insert(
                id: id,
                name: name,
                cat: cat,
                color: color,
                builtin: builtin,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TagsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TagsTable,
      Tag,
      $$TagsTableFilterComposer,
      $$TagsTableOrderingComposer,
      $$TagsTableAnnotationComposer,
      $$TagsTableCreateCompanionBuilder,
      $$TagsTableUpdateCompanionBuilder,
      (Tag, BaseReferences<_$AppDatabase, $TagsTable, Tag>),
      Tag,
      PrefetchHooks Function()
    >;
typedef $$AppMetaTableCreateCompanionBuilder =
    AppMetaCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$AppMetaTableUpdateCompanionBuilder =
    AppMetaCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$AppMetaTableFilterComposer
    extends Composer<_$AppDatabase, $AppMetaTable> {
  $$AppMetaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppMetaTableOrderingComposer
    extends Composer<_$AppDatabase, $AppMetaTable> {
  $$AppMetaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppMetaTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppMetaTable> {
  $$AppMetaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$AppMetaTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppMetaTable,
          AppMetaData,
          $$AppMetaTableFilterComposer,
          $$AppMetaTableOrderingComposer,
          $$AppMetaTableAnnotationComposer,
          $$AppMetaTableCreateCompanionBuilder,
          $$AppMetaTableUpdateCompanionBuilder,
          (
            AppMetaData,
            BaseReferences<_$AppDatabase, $AppMetaTable, AppMetaData>,
          ),
          AppMetaData,
          PrefetchHooks Function()
        > {
  $$AppMetaTableTableManager(_$AppDatabase db, $AppMetaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppMetaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppMetaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppMetaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppMetaCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) =>
                  AppMetaCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppMetaTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppMetaTable,
      AppMetaData,
      $$AppMetaTableFilterComposer,
      $$AppMetaTableOrderingComposer,
      $$AppMetaTableAnnotationComposer,
      $$AppMetaTableCreateCompanionBuilder,
      $$AppMetaTableUpdateCompanionBuilder,
      (AppMetaData, BaseReferences<_$AppDatabase, $AppMetaTable, AppMetaData>),
      AppMetaData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$DayLogsTableTableManager get dayLogs =>
      $$DayLogsTableTableManager(_db, _db.dayLogs);
  $$NotesTableTableManager get notes =>
      $$NotesTableTableManager(_db, _db.notes);
  $$PositionsTableTableManager get positions =>
      $$PositionsTableTableManager(_db, _db.positions);
  $$WatchesTableTableManager get watches =>
      $$WatchesTableTableManager(_db, _db.watches);
  $$TagsTableTableManager get tags => $$TagsTableTableManager(_db, _db.tags);
  $$AppMetaTableTableManager get appMeta =>
      $$AppMetaTableTableManager(_db, _db.appMeta);
}
