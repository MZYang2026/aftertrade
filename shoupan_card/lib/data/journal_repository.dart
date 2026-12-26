import 'dart:convert';

import 'package:drift/drift.dart';

import '../l10n/app_locale.dart';
import '../features/review/cover_crop.dart';
import '../features/review/review_models.dart';
import '../features/settings/decision_models.dart';
import '../features/today/today_models.dart';
import '../theme/pattern_assets.dart';
import '../utils/dates.dart';
import 'app_database.dart';
import 'tag_catalog.dart';

/// 某一天从本地库读出来的完整状态（今日页三态 + 盘中记录 + 盘后卡复盘）
class DaySnapshot {
  const DaySnapshot({
    required this.phase,
    this.feel,
    this.notes = const [],
    this.review,
  });

  final TodayPhase phase;

  /// 今日体感（为空 = 没选）
  final FeelPattern? feel;

  /// 当天盘中记录（按时间升序）
  final List<TodayNote> notes;

  /// 已封存的复盘总结；还没复盘过（`day_log.mood` 为空）时为 null
  final ReviewSummary? review;
}

/// 今日数据的本地库入口（Drift / SQLite，库文件 `shoupan_card.sqlite`）
///
/// - `day_log`：一天一行；复盘字段 + 封面相对路径 + 取景参数（cover_zoom / cx / cy）
/// - `note`：盘中记录一对多；条数与「忍住了」次数读回时实时统计，不落库
/// - 其余表（position / watch / tag / app_meta）按 PRD §6 先建好，供后续页面接入
class JournalRepository {
  JournalRepository(this.db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final AppDatabase db;
  final DateTime Function() _clock;

  // ------------------------------------------------------------ 读

  /// 读某一天的完整状态；当天还没有记录时返回 null
  Future<DaySnapshot?> loadDay(DateTime date) async {
    final key = dateKey(date);
    final row = await (db.select(
      db.dayLogs,
    )..where((t) => t.date.equals(key))).getSingleOrNull();
    if (row == null) return null;
    final notes = await loadNotes(date);
    return DaySnapshot(
      phase: _phaseFromDb(row.phase),
      feel: _feelFromDb(row.feel),
      notes: notes,
      review: _reviewFromRow(row, notes),
    );
  }

  /// 读某一天的盘中记录（按时间升序）
  Future<List<TodayNote>> loadNotes(DateTime date) async {
    final rows =
        await (db.select(db.notes)
              ..where((t) => t.date.equals(dateKey(date)))
              ..orderBy([
                (t) => OrderingTerm.asc(t.time),
                (t) => OrderingTerm.asc(t.id),
              ]))
            .get();
    return rows.map(_noteFromRow).toList(growable: false);
  }

  /// 读出全部天的盘中记录与复盘（「全部记录」页 / 卡片墙用）：按日期倒序，天内按时间升序。
  ///
  /// 复盘中 `records` / `held` 按当天记录实时统计；只有复盘、没有盘中记录的日子
  /// 也会出现在结果里（`notes` 为空）。当天的体感（`day_log.feel`）也一并带出。
  Future<List<DayNotes>> loadAllNotes() async {
    final rows =
        await (db.select(db.notes)..orderBy([
              (t) => OrderingTerm.desc(t.date),
              (t) => OrderingTerm.asc(t.time),
              (t) => OrderingTerm.asc(t.id),
            ]))
            .get();
    final grouped = <String, List<TodayNote>>{};
    for (final row in rows) {
      grouped.putIfAbsent(row.date, () => []).add(_noteFromRow(row));
    }
    final dayRows = await db.select(db.dayLogs).get();
    final reviews = <String, ReviewSummary>{};
    final feels = <String, FeelPattern>{};
    for (final row in dayRows) {
      final feel = _feelFromDb(row.feel);
      if (feel != null) feels[row.date] = feel;
      final review = _reviewFromRow(row, grouped[row.date] ?? const []);
      if (review != null) reviews[row.date] = review;
    }
    final keys = <String>{...grouped.keys, ...reviews.keys}.toList()
      ..sort((a, b) => b.compareTo(a));
    return [
      for (final key in keys)
        DayNotes(
          date: DateTime.tryParse(key) ?? _clock(),
          notes: List.unmodifiable(grouped[key] ?? const <TodayNote>[]),
          review: reviews[key],
          feel: feels[key],
        ),
    ];
  }

  /// 录入时给候选的最近标的：按用过次数降序、同次数按最近一条记录倒序。
  /// 只是本机已有记录里出现过的文字，不拉行情、不联网。
  Future<List<String>> loadRecentTickers({int limit = 8}) async {
    final rows =
        await (db.select(db.notes)
              ..where((t) => t.ticker.isNotNull())
              ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
            .get();
    final counts = <String, int>{};
    final lastSeen = <String, int>{};
    var index = 0;
    for (final row in rows) {
      final ticker = _cleanTicker(row.ticker);
      if (ticker != null) {
        counts[ticker] = (counts[ticker] ?? 0) + 1;
        lastSeen.putIfAbsent(ticker, () => index);
      }
      index++;
    }
    final sorted = counts.keys.toList()
      ..sort((a, b) {
        final byCount = counts[b]!.compareTo(counts[a]!);
        return byCount != 0 ? byCount : lastSeen[a]!.compareTo(lastSeen[b]!);
      });
    return sorted.take(limit).toList(growable: false);
  }

  TodayNote _noteFromRow(Note row) => TodayNote(
    time: row.time,
    kind: _kindFromDb(row.kind),
    text: row.content,
    mood: _moodFromDb(row.mood),
    tags: _decodeTags(row.tagIds),
    acted: row.acted,
    ticker: _cleanTicker(row.ticker),
  );

  /// 库里的空串 / 纯空格当没填；其余去掉首尾空格
  static String? _cleanTicker(String? raw) {
    final clean = raw?.trim() ?? '';
    return clean.isEmpty ? null : clean;
  }

  /// 首次启动（整个库还是空的）时写入演示数据并读回；之后只读不写。
  ///
  /// [history] 是给「全部记录」页演示用的往日记录，只在空库首启时一并写入。
  Future<DaySnapshot?> loadOrSeedDay(
    DateTime date, {
    required DaySnapshot seed,
    List<({DateTime date, DaySnapshot day})> history = const [],
  }) async {
    final existing = await loadDay(date);
    if (existing != null) return existing;
    if (await _hasAnyData()) return null;
    await saveDay(
      date,
      phase: seed.phase,
      feel: seed.feel,
      review: seed.review,
    );
    await replaceNotes(date, seed.notes);
    for (final entry in history) {
      await saveDay(
        entry.date,
        phase: entry.day.phase,
        feel: entry.day.feel,
        review: entry.day.review,
      );
      await replaceNotes(entry.date, entry.day.notes);
    }
    return loadDay(date);
  }

  // ------------------------------------------------------------ 写

  /// 写入（或更新）某一天的 `day_log` 一行。
  ///
  /// [review] 为 null 时清空复盘相关列（情绪为空 = 未复盘），并清掉封面路径 / 取景；
  /// 只改封面路径 / 取景时（review 非空）照常写入 `cover_photo` 与三列取景。
  Future<void> saveDay(
    DateTime date, {
    required TodayPhase phase,
    FeelPattern? feel,
    ReviewSummary? review,
  }) async {
    final key = dateKey(date);
    final now = _clock();
    final existing = await (db.select(
      db.dayLogs,
    )..where((t) => t.date.equals(key))).getSingleOrNull();
    final crop = review?.coverCrop ?? CoverCrop.initial;
    final companion = DayLogsCompanion.insert(
      date: key,
      phase: Value(phase.index),
      feel: Value(feel?.index),
      mood: Value(review?.mood.index),
      word: Value(review?.word ?? ''),
      didRight: Value(review?.didRight ?? ''),
      didWrong: Value(review?.didWrong ?? ''),
      discipline: Value(review?.disciplineChoice?.index),
      brokenRule: Value(review?.brokenRule ?? ''),
      tomorrow: Value(review?.tomorrow ?? ''),
      extraText: Value(review?.note ?? ''),
      score: Value(review?.score),
      coverPhoto: Value(review?.coverPath),
      coverZoom: Value(crop.zoom),
      coverCx: Value(crop.cx),
      coverCy: Value(crop.cy),
      isFull: Value(review?.isFull ?? false),
      lostToday: Value(
        review?.lostToday == null
            ? null
            : review!.lostToday!
            ? 1
            : 0,
      ),
      lossInPlan: Value(
        review?.lossInPlan == null
            ? null
            : review!.lossInPlan!
            ? 1
            : 0,
      ),
      lossRule: Value(review?.lossRule ?? ''),
      lossTomorrow: Value(review?.lossTomorrow ?? ''),
      createdAt: now,
      updatedAt: now,
    );
    if (existing == null) {
      await db.into(db.dayLogs).insert(companion);
    } else {
      // 按 date 唯一键更新（保留首次写入的 createdAt）
      await (db.update(db.dayLogs)..where((t) => t.id.equals(existing.id)))
          .write(companion.copyWith(createdAt: const Value.absent()));
    }
  }

  /// 用给定列表整体替换某天的盘中记录（首次写入演示数据 / 批量修正时用）
  Future<void> replaceNotes(DateTime date, List<TodayNote> notes) async {
    final key = dateKey(date);
    await db.transaction(() async {
      await (db.delete(db.notes)..where((t) => t.date.equals(key))).go();
      for (final note in notes) {
        await _insertNote(key, date, note);
      }
    });
  }

  /// 追加一条盘中记录（快速记录面板接入后用）
  Future<void> addNote(DateTime date, TodayNote note) async {
    await _insertNote(dateKey(date), date, note);
  }

  /// 把某天的一条记录改成 [after]（事后改文字 / 情绪 / 标签 / 类型，补答「真的下单了吗？」）。
  ///
  /// 按 [before] 定位这一行（日期 + 时间 + 类型 + 文字 + 情绪 + 回答 + 标签全部匹配；
  /// 同一天里内容完全相同的两条互换等价），只改其中一行（最早的）。返回是否命中。
  Future<bool> updateNote(
    DateTime date,
    TodayNote before,
    TodayNote after,
  ) async {
    final key = dateKey(date);
    return db.transaction(() async {
      final id = await _matchingNoteId(key, before);
      if (id == null) return false;
      final changed = await (db.update(db.notes)..where((t) => t.id.equals(id)))
          .write(
            NotesCompanion(
              time: Value(after.time),
              kind: Value(after.kind.name),
              acted: Value(after.acted),
              mood: Value(after.mood?.index),
              content: Value(after.text),
              tagIds: Value(jsonEncode(after.tags)),
              ticker: Value(_cleanTicker(after.ticker)),
            ),
          );
      return changed > 0;
    });
  }

  /// 删掉某天的一条记录（定位规则同 [updateNote]，只删一行）。
  ///
  /// 手痒后「真的下单了吗？」的回答（`acted`）就存在这一行上，随这一行一起删掉。
  Future<bool> deleteNote(DateTime date, TodayNote note) async {
    final key = dateKey(date);
    return db.transaction(() async {
      final id = await _matchingNoteId(key, note);
      if (id == null) return false;
      final removed = await (db.delete(
        db.notes,
      )..where((t) => t.id.equals(id))).go();
      return removed > 0;
    });
  }

  /// 找出匹配 [note] 的最早一行（按 id 升序取 1 条）
  Future<int?> _matchingNoteId(String key, TodayNote note) async {
    final row =
        await (db.select(db.notes)
              ..where((t) => _noteWhere(t, key, note))
              ..orderBy([(t) => OrderingTerm.asc(t.id)])
              ..limit(1))
            .getSingleOrNull();
    return row?.id;
  }

  /// 定位一条记录的 WHERE：全部可见字段都要对上
  Expression<bool> _noteWhere($NotesTable t, String key, TodayNote note) {
    // 兼容老数据里 kind = 'note' 的写法（读回时映射为「念头」）
    final kinds = note.kind == NoteKind.thought
        ? const ['thought', 'note']
        : [note.kind.name];
    final mood = note.mood;
    final acted = note.acted;
    final ticker = _cleanTicker(note.ticker);
    return t.date.equals(key) &
        t.time.equals(note.time) &
        t.kind.isIn(kinds) &
        t.content.equals(note.text) &
        (mood == null ? t.mood.isNull() : t.mood.equals(mood.index)) &
        (acted == null ? t.acted.isNull() : t.acted.equals(acted)) &
        (ticker == null ? t.ticker.isNull() : t.ticker.equals(ticker)) &
        t.tagIds.equals(jsonEncode(note.tags));
  }

  /// 读-改-写：清掉某天的封面（删路径并把取景归零）
  Future<void> clearCover(DateTime date) async {
    await (db.update(
      db.dayLogs,
    )..where((t) => t.date.equals(dateKey(date)))).write(
      DayLogsCompanion(
        coverPhoto: const Value(null),
        coverZoom: const Value(1),
        coverCx: const Value(.5),
        coverCy: const Value(.5),
        updatedAt: Value(_clock()),
      ),
    );
  }

  // ------------------------------------------------------------ 决策日志（position）

  /// 读全部决策日志：持有中在前、已了结在后；组内按开仓时间倒序。
  Future<List<DecisionEntry>> loadDecisions() async {
    final rows =
        await (db.select(db.positions)..orderBy([
              (t) => OrderingTerm.desc(t.openedAt),
              (t) => OrderingTerm.desc(t.id),
            ]))
            .get();
    // 持有中（open）在前、已了结（closed）在后，组内按开仓时间倒序
    final result = rows.map(_decisionFromRow).toList()
      ..sort((a, b) {
        final byStatus = a.status.index.compareTo(b.status.index);
        if (byStatus != 0) return byStatus;
        return b.openedAt.compareTo(a.openedAt);
      });
    return List.unmodifiable(result);
  }

  /// 新增一条决策日志，返回新行 id。
  Future<int> addDecision(DecisionEntry entry) async {
    return db
        .into(db.positions)
        .insert(
          PositionsCompanion.insert(
            code: entry.code.trim(),
            name: entry.name.trim(),
            thesis: Value(entry.thesis.trim()),
            planSell: Value(entry.planSell.trim()),
            assetClass: Value(entry.assetClass),
            market: Value(entry.market),
            status: Value(entry.status.dbName),
            qty: Value(entry.qty),
            cost: Value(entry.cost),
            openedAt: entry.openedAt,
          ),
        );
  }

  /// 按 id 更新一条决策日志（不碰 opened_at / status 之外的枚举字段由调用方给全）。
  Future<void> updateDecision(DecisionEntry entry) async {
    if (entry.id == null) return;
    await (db.update(db.positions)..where((t) => t.id.equals(entry.id!))).write(
      PositionsCompanion(
        code: Value(entry.code.trim()),
        name: Value(entry.name.trim()),
        thesis: Value(entry.thesis.trim()),
        planSell: Value(entry.planSell.trim()),
        assetClass: Value(entry.assetClass),
        market: Value(entry.market),
        status: Value(entry.status.dbName),
        qty: Value(entry.qty),
        cost: Value(entry.cost),
        closedAt: Value(entry.closedAt),
        closeNote: Value(entry.closeNote),
      ),
    );
  }

  /// 了结：写状态 + 了结时间 + 补一句；或重新打开（清空了结字段）。
  Future<void> setDecisionStatus(
    int id,
    DecisionStatus status, {
    DateTime? closedAt,
    String? closeNote,
  }) async {
    await (db.update(db.positions)..where((t) => t.id.equals(id))).write(
      PositionsCompanion(
        status: Value(status.dbName),
        closedAt: Value(status == DecisionStatus.closed ? closedAt : null),
        closeNote: Value(status == DecisionStatus.closed ? closeNote : null),
      ),
    );
  }

  Future<void> deleteDecision(int id) async {
    await (db.delete(db.positions)..where((t) => t.id.equals(id))).go();
  }

  DecisionEntry _decisionFromRow(Position row) => DecisionEntry(
    id: row.id,
    code: row.code,
    name: row.name,
    thesis: row.thesis,
    planSell: row.planSell,
    assetClass: row.assetClass,
    market: row.market,
    status: DecisionStatus.fromDb(row.status),
    qty: row.qty,
    cost: row.cost,
    openedAt: row.openedAt,
    closedAt: row.closedAt,
    closeNote: row.closeNote,
  );

  // ------------------------------------------------------------ 关注池（watch）

  Future<List<WatchEntry>> loadWatches() async {
    final rows = await (db.select(
      db.watches,
    )..orderBy([(t) => OrderingTerm.asc(t.id)])).get();
    return rows
        .map(
          (row) => WatchEntry(
            id: row.id,
            code: row.code,
            name: row.name,
            thesis: row.thesis,
          ),
        )
        .toList(growable: false);
  }

  Future<int> addWatch(WatchEntry entry) async {
    return db
        .into(db.watches)
        .insert(
          WatchesCompanion.insert(
            code: entry.code.trim(),
            name: entry.name.trim(),
            thesis: Value(entry.thesis.trim()),
          ),
        );
  }

  Future<void> updateWatch(WatchEntry entry) async {
    if (entry.id == null) return;
    await (db.update(db.watches)..where((t) => t.id.equals(entry.id!))).write(
      WatchesCompanion(
        code: Value(entry.code.trim()),
        name: Value(entry.name.trim()),
        thesis: Value(entry.thesis.trim()),
      ),
    );
  }

  Future<void> deleteWatch(int id) async {
    await (db.delete(db.watches)..where((t) => t.id.equals(id))).go();
  }

  // ------------------------------------------------------------ 设置（app_meta）

  /// 读一个键；不存在返回 null。
  Future<String?> readMeta(String key) async {
    final row = await (db.select(
      db.appMeta,
    )..where((t) => t.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  /// 写一个键（存在则覆盖）。
  Future<void> writeMeta(String key, String value) async {
    await db
        .into(db.appMeta)
        .insertOnConflictUpdate(
          AppMetaCompanion.insert(key: key, value: value),
        );
  }

  /// 一次性读回全部设置（缺键用默认）。
  Future<AppSettings> loadSettings() async {
    Future<bool> flag(String key, bool fallback) async {
      final raw = await readMeta(key);
      if (raw == null) return fallback;
      return raw == '1' || raw.toLowerCase() == 'true';
    }

    final closeTime = await readMeta(SettingsKeys.closeReminderTime);
    final color = await readMeta(SettingsKeys.colorScheme);
    final market = await readMeta(SettingsKeys.defaultMarket);
    final language = await readMeta(SettingsKeys.language);
    return AppSettings(
      reduceMotion: await flag(SettingsKeys.reduceMotion, false),
      closeReminder: await flag(SettingsKeys.closeReminder, true),
      closeReminderTime: _validTime(closeTime) ? closeTime! : '15:00',
      nightReminder: await flag(SettingsKeys.nightReminder, false),
      colorScheme: color == SettingsKeys.colorUs
          ? SettingsKeys.colorUs
          : SettingsKeys.colorCn,
      defaultMarket: Markets.all.contains(market) ? market! : '中国内地',
      skipBreath: await flag(SettingsKeys.skipBreath, false),
      language: AppLanguage.fromStorage(language).storageValue,
    );
  }

  /// 写回整组设置（逐键写，缺的写默认）。
  Future<void> saveSettings(AppSettings s) async {
    await db.transaction(() async {
      await writeMeta(SettingsKeys.reduceMotion, s.reduceMotion ? '1' : '0');
      await writeMeta(SettingsKeys.closeReminder, s.closeReminder ? '1' : '0');
      await writeMeta(SettingsKeys.closeReminderTime, s.closeReminderTime);
      await writeMeta(SettingsKeys.nightReminder, s.nightReminder ? '1' : '0');
      await writeMeta(SettingsKeys.colorScheme, s.colorScheme);
      await writeMeta(SettingsKeys.defaultMarket, s.defaultMarket);
      await writeMeta(SettingsKeys.skipBreath, s.skipBreath ? '1' : '0');
      await writeMeta(
        SettingsKeys.language,
        AppLanguage.fromStorage(s.language).storageValue,
      );
    });
  }

  static bool _validTime(String? value) {
    if (value == null) return false;
    final parts = value.split(':');
    if (parts.length != 2) return false;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    return h != null && h >= 0 && h < 24 && m != null && m >= 0 && m < 60;
  }

  // ------------------------------------------------------------ 备份 / 恢复

  /// 导出全部六张表为 JSON 字符串（附带 schema 版本与导出时间）。
  ///
  /// 用 SQL 原始行导出，值已经是 SQLite 里的存储形态（DateTime = 微秒整数、
  /// bool = 0/1），导入时原样写回，避免模型映射丢字段。封面文件不在库里，
  /// 需另外单独备份（App 文档目录 `covers/`）。
  static const _backupTables = [
    'day_log',
    'note',
    'position',
    'watch',
    'tag',
    'app_meta',
  ];

  Future<String> exportJson() async {
    final tables = <String, List<Map<String, dynamic>>>{};
    for (final name in _backupTables) {
      final rows = await db.customSelect('SELECT * FROM $name').get();
      tables[name] = [
        for (final row in rows) Map<String, dynamic>.from(row.data),
      ];
    }
    return jsonEncode({
      'format': 'shoupan_card_backup',
      'schemaVersion': db.schemaVersion,
      'exportedAt': _clock().toIso8601String(),
      'tables': tables,
    });
  }

  /// 从 [json] 恢复。返回导入的总行数；格式不对抛 [FormatException]。
  ///
  /// `replace = true`（默认）会先清空六张表再按行插入；false 则追加（可能撞主键）。
  /// 导入后封面路径若指向本机已不存在的图片，调用方需自行处理。
  Future<int> importJson(String json, {bool replace = true}) async {
    final decoded = jsonDecode(json);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('备份格式不对');
    }
    final tables = decoded['tables'];
    if (tables is! Map<String, dynamic>) {
      throw const FormatException('备份里没有数据表');
    }
    var total = 0;
    await db.transaction(() async {
      for (final name in _backupTables) {
        final rows = tables[name];
        if (rows is! List) continue;
        if (replace) {
          await db.customStatement('DELETE FROM $name');
        }
        for (final raw in rows) {
          if (raw is! Map) continue;
          final row = Map<String, dynamic>.from(raw);
          final keys = row.keys.toList();
          final cols = keys.join(', ');
          final marks = List.filled(keys.length, '?').join(', ');
          await db.customStatement(
            'INSERT INTO $name ($cols) VALUES ($marks)',
            [for (final k in keys) row[k]],
          );
          total++;
        }
      }
    });
    return total;
  }

  /// 清空全部本机数据（六张表）。封面文件由调用方另删。
  Future<void> clearAll() async {
    await db.transaction(() async {
      for (final name in _backupTables) {
        await db.customStatement('DELETE FROM $name');
      }
    });
  }

  // ------------------------------------------------------------ 标签目录

  /// 读标签目录：内置预设（即使没用过也在）+ `tag` 表里登记过的自定义标签
  /// + 只出现在记录里、还没登记的自定义标签；用量实时统计，不落库。
  ///
  /// 排序：内置优先 → 用量多优先 → 名字。大小写不敏感去重。
  Future<List<TagEntry>> loadTagCatalog() async {
    final rows = await db.select(db.tags).get();
    final catalog = <String, TagEntry>{};

    void put(String name, String cat, bool builtin) {
      final key = name.toLowerCase();
      final existing = catalog[key];
      if (existing == null ||
          (builtin && !existing.builtin) ||
          (existing.usage == 0 && builtin == existing.builtin)) {
        catalog[key] = TagEntry(
          name: name,
          cat: builtin ? builtinTagCat(name) : cat,
          builtin: builtin,
          usage: existing?.usage ?? 0,
        );
      }
    }

    // 内置预设一定在
    for (final name in presetTags) {
      put(name, 'action', true);
    }
    // tag 表里登记过的（含用户加的自定义）
    for (final row in rows) {
      put(row.name, row.cat, row.builtin);
    }

    // 扫所有记录的标签：累加用量，顺带收编「只在记录里出现」的自定义标签
    final noteRows = await db.select(db.notes).get();
    final usage = <String, int>{};
    for (final row in noteRows) {
      for (final tag in _decodeTags(row.tagIds)) {
        final key = tag.toLowerCase();
        usage[key] = (usage[key] ?? 0) + 1;
        if (!catalog.containsKey(key)) {
          put(tag, 'custom', false);
        }
      }
    }
    final result =
        catalog.values
            .map((e) => e.withUsage(usage[e.name.toLowerCase()] ?? 0))
            .toList()
          ..sort((a, b) {
            if (a.builtin != b.builtin) return a.builtin ? -1 : 1;
            final byUsage = b.usage.compareTo(a.usage);
            if (byUsage != 0) return byUsage;
            return a.name.compareTo(b.name);
          });
    return List.unmodifiable(result);
  }

  /// 登记一个自定义标签（幂等：同名大小写不敏感，已存在就不重复写）。
  /// 返回是否真的新增。内置预设不需要登记，直接返回 false。
  Future<bool> addTag(String name) async {
    final clean = name.trim();
    if (clean.isEmpty ||
        presetTags.any((t) => t.toLowerCase() == clean.toLowerCase())) {
      return false;
    }
    final rows = await db.select(db.tags).get();
    if (rows.any((r) => r.name.toLowerCase() == clean.toLowerCase())) {
      return false;
    }
    await db
        .into(db.tags)
        .insert(
          TagsCompanion.insert(
            name: clean,
            cat: const Value('custom'),
            builtin: const Value(false),
          ),
        );
    return true;
  }

  /// 重命名一个自定义标签：`tag` 表改名 + 所有记录的 `tag_ids` 同步替换。
  /// 内置预设不可改名（返回 false）。大小写不敏感定位；同名冲突也返回 false。
  /// 返回被改动的记录条数（0 表示只有目录变了或没命中）。
  Future<int> renameTag(String oldName, String newName) async {
    final clean = newName.trim();
    if (clean.isEmpty ||
        presetTags.any((t) => t.toLowerCase() == oldName.toLowerCase())) {
      return 0;
    }
    if (clean.toLowerCase() == oldName.toLowerCase()) return 0;
    final rows = await db.select(db.tags).get();
    if (rows.any((r) => r.name.toLowerCase() == clean.toLowerCase())) return 0;
    final matched = rows.where(
      (r) => r.name.toLowerCase() == oldName.toLowerCase(),
    );
    for (final row in matched) {
      await (db.update(db.tags)..where((t) => t.id.equals(row.id))).write(
        TagsCompanion(name: Value(clean)),
      );
    }
    // 即使 tag 表里没登记（标签只出现在记录里），也要同步记录里的名字
    return _rewriteNoteTags(
      (tags) => [
        for (final tag in tags)
          tag.toLowerCase() == oldName.toLowerCase() ? clean : tag,
      ],
    );
  }

  /// 删除一个自定义标签：`tag` 表删除 + 所有记录的 `tag_ids` 同步移除。
  /// 内置预设不可删（返回 false）。返回被改动的记录条数。
  Future<int> deleteTag(String name) async {
    if (presetTags.any((t) => t.toLowerCase() == name.toLowerCase())) return 0;
    final rows = await db.select(db.tags).get();
    for (final row in rows) {
      if (row.name.toLowerCase() == name.toLowerCase()) {
        await (db.delete(db.tags)..where((t) => t.id.equals(row.id))).go();
      }
    }
    return _rewriteNoteTags(
      (tags) => [
        for (final tag in tags)
          if (tag.toLowerCase() != name.toLowerCase()) tag,
      ],
    );
  }

  /// 遍历所有记录，按 row id 重写 `tag_ids`（不按内容定位，避免重名记录互相干扰）。
  /// 只写真正变化的行，返回改动行数。
  Future<int> _rewriteNoteTags(
    List<String> Function(List<String>) transform,
  ) async {
    final rows = await db.select(db.notes).get();
    var changed = 0;
    await db.transaction(() async {
      for (final row in rows) {
        final next = transform(_decodeTags(row.tagIds));
        final encoded = jsonEncode(next);
        if (encoded == row.tagIds) continue;
        await (db.update(db.notes)..where((t) => t.id.equals(row.id))).write(
          NotesCompanion(tagIds: Value(encoded)),
        );
        changed++;
      }
    });
    return changed;
  }

  // ------------------------------------------------------------ 映射

  Future<bool> _hasAnyData() async {
    final dayCount = await db.dayLogs.count().getSingle();
    if (dayCount > 0) return true;
    final noteCount = await db.notes.count().getSingle();
    return noteCount > 0;
  }

  Future<void> _insertNote(String key, DateTime date, TodayNote note) async {
    await db
        .into(db.notes)
        .insert(
          NotesCompanion.insert(
            date: key,
            time: note.time,
            kind: note.kind.name,
            acted: Value(note.acted),
            mood: Value(note.mood?.index),
            content: note.text,
            tagIds: Value(jsonEncode(note.tags)),
            ticker: Value(_cleanTicker(note.ticker)),
            createdAt: _noteTime(date, note.time) ?? _clock(),
          ),
        );
  }

  static DateTime? _noteTime(DateTime date, String time) {
    final parts = time.split(':');
    if (parts.length != 2) return null;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null) return null;
    return DateTime(date.year, date.month, date.day, h, m);
  }

  static TodayPhase _phaseFromDb(int index) {
    if (index < 0 || index >= TodayPhase.values.length) {
      return TodayPhase.intraday;
    }
    return TodayPhase.values[index];
  }

  static FeelPattern? _feelFromDb(int? index) {
    if (index == null || index < 0 || index >= FeelPattern.values.length) {
      return null;
    }
    return FeelPattern.values[index];
  }

  static MoodPattern? _moodFromDb(int? index) {
    if (index == null || index < 0 || index >= MoodPattern.values.length) {
      return null;
    }
    return MoodPattern.values[index];
  }

  static Discipline? _disciplineFromDb(int? index) {
    if (index == null || index < 0 || index >= Discipline.values.length) {
      return null;
    }
    return Discipline.values[index];
  }

  static NoteKind _kindFromDb(String kind) {
    for (final k in NoteKind.values) {
      if (k.name == kind) return k;
    }
    // 兼容 PRD 里的 kind=note 写法（对应「念头」）
    if (kind == 'note') return NoteKind.thought;
    return NoteKind.thought;
  }

  static List<String> _decodeTags(String raw) {
    if (raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded.whereType<String>().toList(growable: false);
      }
    } catch (_) {
      // 旧数据 / 脏数据：当作没有标签，不阻断当天读取
    }
    return const [];
  }

  /// 把 `day_log` 的一行还原成盘后卡总结；`records` / `held` 由当天记录实时统计
  ReviewSummary? _reviewFromRow(DayLog row, List<TodayNote> notes) {
    final mood = _moodFromDb(row.mood);
    if (mood == null) return null;
    final discipline = _disciplineFromDb(row.discipline);
    final held = notes
        .where(
          (n) =>
              n.kind == NoteKind.hold ||
              (n.kind == NoteKind.urge && n.acted != true),
        )
        .length;
    final draft = ReviewDraft(
      mood: mood,
      word: row.word,
      didRight: row.didRight,
      didWrong: row.didWrong,
      discipline: discipline,
      brokenRule: row.brokenRule,
      tomorrow: row.tomorrow,
      score: row.score,
      note: row.extraText,
      coverPath: row.coverPhoto,
      coverCrop: CoverCrop(
        zoom: row.coverZoom,
        cx: row.coverCx,
        cy: row.coverCy,
      ),
      lostToday: _boolFromDb(row.lostToday),
      lossInPlan: _boolFromDb(row.lossInPlan),
      lossRule: row.lossRule,
      lossTomorrow: row.lossTomorrow,
    );
    return ReviewSummary(
      mood: mood,
      word: draft.resolvedWord,
      quote: draft.resolvedQuote,
      records: notes.length,
      held: held,
      discipline: discipline?.badge ?? '—',
      didRight: row.didRight.trim(),
      didWrong: row.didWrong.trim(),
      brokenRule: row.brokenRule.trim(),
      tomorrow: row.tomorrow.trim(),
      disciplineChoice: discipline,
      isFull: row.isFull,
      score: row.score,
      note: row.extraText.trim(),
      coverPath: row.coverPhoto,
      coverCrop: draft.coverCrop,
      lostToday: draft.lostToday,
      lossInPlan: draft.lossInPlan,
      lossRule: row.lossRule.trim(),
      lossTomorrow: row.lossTomorrow.trim(),
    );
  }

  static bool? _boolFromDb(int? value) => value == null ? null : value != 0;
}
