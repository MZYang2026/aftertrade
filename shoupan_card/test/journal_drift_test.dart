import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:shoupan_card/data/app_database.dart';
import 'package:shoupan_card/data/journal_repository.dart';
import 'package:shoupan_card/features/review/cover_crop.dart';
import 'package:shoupan_card/features/review/cover_image.dart';
import 'package:shoupan_card/features/review/cover_store.dart';
import 'package:shoupan_card/features/review/review_models.dart';
import 'package:shoupan_card/features/today/today_controller.dart';
import 'package:shoupan_card/features/today/today_models.dart';
import 'package:shoupan_card/main.dart';
import 'package:shoupan_card/theme/pattern_assets.dart';
import 'package:shoupan_card/utils/dates.dart';

/// 内存版封面仓库（测试用：不碰真实文件系统）
class _MemCoverStore extends CoverStore {
  _MemCoverStore() : super(directory: () async => Directory.systemTemp);

  final Map<String, Uint8List> files = {};

  @override
  Uint8List? peek(String relativePath) => files[relativePath];

  @override
  Future<Uint8List?> read(String relativePath) async => files[relativePath];

  @override
  Future<void> delete(String relativePath) async {
    files.remove(relativePath);
  }
}

AppDatabase _memDb() => AppDatabase(NativeDatabase.memory());

final _seed = DaySnapshot(
  phase: TodayPhase.intraday,
  feel: FeelPattern.crash,
  notes: TodayController.demoNotes,
);

void main() {
  final date = DateTime(2026, 12, 16);

  test('建库：PRD §6 的六张表都在，首次启动只播一次演示数据', () async {
    final db = _memDb();
    addTearDown(db.close);
    final repo = JournalRepository(db);

    // 空库：loadDay 为 null；loadOrSeedDay 写入演示数据
    expect(await repo.loadDay(date), isNull);
    final seeded = await repo.loadOrSeedDay(date, seed: _seed);
    expect(seeded, isNotNull);
    expect(seeded!.phase, TodayPhase.intraday);
    expect(seeded.feel, FeelPattern.crash);
    expect(seeded.notes, hasLength(3));
    expect(seeded.review, isNull);

    // 表名与 PRD 对齐
    final tables = await db
        .customSelect("SELECT name FROM sqlite_master WHERE type = 'table'")
        .map((r) => r.read<String>('name'))
        .get();
    expect(
      tables,
      containsAll(['day_log', 'note', 'position', 'watch', 'tag', 'app_meta']),
    );

    // day_log 只有一行，封面与复盘字段为空
    final rows = await db.select(db.dayLogs).get();
    expect(rows, hasLength(1));
    expect(rows.single.date, '2026-12-16');
    expect(rows.single.mood, isNull);
    expect(rows.single.coverPhoto, isNull);
    expect(rows.single.coverZoom, 1);
    expect(rows.single.coverCx, .5);
    expect(rows.single.coverCy, .5);

    // note 列写入：kind 用枚举名，标签存 JSON
    final noteRows = await db.select(db.notes).get();
    expect(noteRows, hasLength(3));
    expect(noteRows.first.kind, 'urge');
    expect(noteRows.first.content, '想追一下，但没动');
    expect(noteRows.first.tagIds, '["追高","FOMO"]');
    expect(noteRows.last.kind, 'thought');

    // 改成收盘后 + 清空体感；再次 loadOrSeedDay 不覆盖
    await repo.saveDay(date, phase: TodayPhase.afterClose);
    final again = await repo.loadOrSeedDay(
      date,
      seed: const DaySnapshot(
        phase: TodayPhase.reviewed,
        feel: FeelPattern.surge,
        notes: [],
      ),
    );
    expect(again!.phase, TodayPhase.afterClose);
    expect(again.feel, isNull);
    expect(again.notes, hasLength(3));

    // 库里有数据时，换一天不会被塞演示数据
    final tomorrow = date.add(const Duration(days: 1));
    expect(await repo.loadOrSeedDay(tomorrow, seed: _seed), isNull);
  });

  test('saveDay / loadDay：封面路径 + 取景三参数 + 第 5 问全部往返一致', () async {
    final db = _memDb();
    addTearDown(db.close);
    var now = DateTime(2026, 12, 16, 14, 0, 0);
    final repo = JournalRepository(db, clock: () => now);
    await repo.loadOrSeedDay(date, seed: _seed);

    final draft = ReviewDraft(
      mood: MoodPattern.firedUp,
      word: '忍',
      didRight: '没追高',
      didWrong: '手快补了一笔',
      discipline: Discipline.broken,
      brokenRule: '说好不补仓，又补了',
      tomorrow: '先等十分钟',
      score: 7,
      note: '群里都在喊抄底。我把软件关了，去倒了杯水。',
      coverBytes: Uint8List.fromList([1, 2, 3]),
      coverCrop: const CoverCrop(zoom: 1.75, cx: .3, cy: .7),
    );
    final summary = draft.toSummary(
      records: 3,
      held: 2,
      coverPath: 'covers/cover_1.jpg',
    );
    await repo.saveDay(
      date,
      phase: TodayPhase.reviewed,
      feel: FeelPattern.dip,
      review: summary,
    );

    // 原始行：三列取景 + 相对路径
    final row = (await db.select(db.dayLogs).get()).single;
    expect(row.phase, TodayPhase.reviewed.index);
    expect(row.feel, FeelPattern.dip.index);
    expect(row.mood, MoodPattern.firedUp.index);
    expect(row.discipline, Discipline.broken.index);
    expect(row.score, 7);
    expect(row.extraText, '群里都在喊抄底。我把软件关了，去倒了杯水。');
    expect(row.brokenRule, '说好不补仓，又补了');
    expect(row.coverPhoto, 'covers/cover_1.jpg');
    expect(row.coverZoom, 1.75);
    expect(row.coverCx, .3);
    expect(row.coverCy, .7);
    expect(row.isFull, isTrue);
    final createdAt = row.createdAt;

    // 新仓库实例（模拟冷启动）读回
    final loaded = await JournalRepository(db).loadDay(date);
    expect(loaded, isNotNull);
    expect(loaded!.phase, TodayPhase.reviewed);
    expect(loaded.feel, FeelPattern.dip);
    final r = loaded.review!;
    expect(r.mood, MoodPattern.firedUp);
    expect(r.word, '忍');
    expect(r.didRight, '没追高');
    expect(r.didWrong, '手快补了一笔');
    expect(r.discipline, '破');
    expect(r.disciplineChoice, Discipline.broken);
    expect(r.brokenRule, '说好不补仓，又补了');
    expect(r.tomorrow, '先等十分钟');
    expect(r.quote, '先等十分钟。');
    expect(r.score, 7);
    expect(r.note, '群里都在喊抄底。我把软件关了，去倒了杯水。');
    expect(r.coverPath, 'covers/cover_1.jpg');
    expect(r.coverCrop.zoom, 1.75);
    expect(r.coverCrop.cx, .3);
    expect(r.coverCrop.cy, .7);
    expect(r.isFull, isTrue);
    // 条数与「忍住了」由当天 note 实时统计
    expect(r.records, 3);
    expect(r.held, 2);
    // 草稿回填也带上封面路径与取景
    final back = r.toDraft();
    expect(back.coverPath, 'covers/cover_1.jpg');
    expect(back.coverCrop.zoom, 1.75);
    expect(back.score, 7);

    // 再次写入：同一天只更新、不新增；createdAt 不变、updatedAt 前进
    now = now.add(const Duration(minutes: 5));
    await repo.saveDay(date, phase: TodayPhase.afterClose);
    final rows = await db.select(db.dayLogs).get();
    expect(rows, hasLength(1));
    final cleared = rows.single;
    expect(cleared.createdAt, createdAt);
    expect(cleared.updatedAt.isAfter(createdAt), isTrue);
    expect(cleared.mood, isNull);
    expect(cleared.word, '');
    expect(cleared.coverPhoto, isNull);
    expect(cleared.coverZoom, 1);
    expect(cleared.coverCx, .5);
    expect(cleared.coverCy, .5);
    expect(cleared.score, isNull);
    expect(cleared.extraText, '');
    expect(cleared.isFull, isFalse);
    // 复盘清空后读回没有 review；盘中记录还在
    final empty = await repo.loadDay(date);
    expect(empty!.review, isNull);
    expect(empty.feel, isNull);
    expect(empty.notes, hasLength(3));
  });

  test('盘中记录：按时间排序读回、标签往返、追加与清封面', () async {
    final db = _memDb();
    addTearDown(db.close);
    var now = DateTime(2026, 12, 16, 9, 0);
    final repo = JournalRepository(db, clock: () => now);
    await repo.saveDay(date, phase: TodayPhase.intraday);
    await repo.replaceNotes(date, const [
      TodayNote(time: '10:52', kind: NoteKind.hold, text: '关了软件', tags: ['按计划']),
      TodayNote(time: '09:47', kind: NoteKind.urge, text: '想追', tags: ['追高', 'FOMO']),
    ]);

    // 读回按时间升序
    final sorted = await repo.loadNotes(date);
    expect(sorted.map((n) => n.time), ['09:47', '10:52']);
    expect(sorted.first.kind, NoteKind.urge);
    expect(sorted.first.tags, ['追高', 'FOMO']);
    expect(sorted.last.tags, ['按计划']);

    // 追加
    now = now.add(const Duration(hours: 1));
    await repo.addNote(
      date,
      const TodayNote(time: '13:31', kind: NoteKind.did, text: '卖了一半'),
    );
    final after = await repo.loadNotes(date);
    expect(after, hasLength(3));
    expect(after.last.kind, NoteKind.did);
    expect(after.last.tags, isEmpty);

    // 其他日期互不影响
    final other = date.add(const Duration(days: 1));
    expect(await repo.loadNotes(other), isEmpty);

    // replaceNotes 整体替换（先删后插，不会翻倍）
    await repo.replaceNotes(date, const [
      TodayNote(time: '09:47', kind: NoteKind.urge, text: '想追'),
    ]);
    expect(await repo.loadNotes(date), hasLength(1));
    expect((await db.select(db.notes).get()), hasLength(1));

    // 兼容 PRD 的 kind=note 写法
    await db.into(db.notes).insert(
          NotesCompanion.insert(
            date: '2026-12-16',
            time: '14:00',
            kind: 'note',
            content: '旧数据',
            createdAt: now,
          ),
        );
    final legacy = await repo.loadNotes(date);
    expect(legacy.last.kind, NoteKind.thought);

    // 清封面：路径置空、取景归零
    await repo.saveDay(
      date,
      phase: TodayPhase.reviewed,
      review: ReviewDraft(
        mood: MoodPattern.restless,
        coverBytes: Uint8List.fromList([1]),
        coverCrop: const CoverCrop(zoom: 2, cx: .2, cy: .8),
      ).toSummary(records: 2, held: 1, coverPath: 'covers/a.jpg'),
    );
    expect((await repo.loadDay(date))!.review!.coverPath, 'covers/a.jpg');
    await repo.clearCover(date);
    final cleared = (await repo.loadDay(date))!.review!;
    expect(cleared.coverPath, isNull);
    expect(cleared.coverCrop, CoverCrop.initial);
  });

  test('TodayController + Drift：体感 / 状态 / 封存 / 追加记录都落库，冷启动读回', () async {
    final db = _memDb();
    addTearDown(db.close);
    final repo = JournalRepository(db);
    final seeded = await repo.loadOrSeedDay(date, seed: _seed);
    final controller = TodayController.fromDay(
      date: date,
      day: seeded,
      journal: repo,
    );
    addTearDown(controller.dispose);
    expect(controller.hasReview, isFalse);

    // 体感：清掉大跌 → 选小涨
    controller.toggleFeel(FeelPattern.surge);
    controller.toggleFeel(FeelPattern.surge);
    controller.toggleFeel(FeelPattern.mildUp);
    controller.setPhase(TodayPhase.afterClose);
    await controller.flush();
    final phaseRow = (await repo.loadDay(date))!;
    expect(phaseRow.phase, TodayPhase.afterClose);
    expect(phaseRow.feel, FeelPattern.mildUp);
    expect(phaseRow.review, isNull);

    // 封存：带封面路径 + 取景 + 打分 + 一段话
    final summary = ReviewDraft(
      mood: MoodPattern.still,
      word: '熬',
      didRight: '没动',
      discipline: Discipline.kept,
      score: 8,
      note: '明天见',
      coverBytes: Uint8List.fromList([9, 9]),
      coverCrop: const CoverCrop(zoom: 1.25, cx: .6, cy: .4),
    ).toSummary(records: 3, held: 2, coverPath: 'covers/cover_9.jpg');
    controller.completeReview(summary, coverBytes: Uint8List.fromList([9, 9]));
    await controller.flush();
    expect(controller.hasReview, isTrue);

    // 模拟冷启动：新仓库 + 新控制器
    final day = await JournalRepository(db).loadDay(date);
    final cold = TodayController.fromDay(date: date, day: day, journal: repo);
    addTearDown(cold.dispose);
    expect(cold.phase, TodayPhase.reviewed);
    expect(cold.feel, FeelPattern.mildUp);
    expect(cold.hasReview, isTrue);
    expect(cold.review.mood, MoodPattern.still);
    expect(cold.review.word, '熬');
    expect(cold.review.score, 8);
    expect(cold.review.note, '明天见');
    expect(cold.review.coverPath, 'covers/cover_9.jpg');
    expect(cold.review.coverCrop.zoom, 1.25);
    expect(cold.review.coverCrop.cx, .6);
    expect(cold.review.coverCrop.cy, .4);
    expect(cold.review.records, 3);
    expect(cold.review.held, 2);
    // 字节不落库：冷启动先为空，由今日页宿主按路径从封面仓库读回
    expect(cold.coverBytes, isNull);

    // 追加一条记录：库里多一条，下次读回的 records 实时 +1
    cold.addNote(
      const TodayNote(time: '14:10', kind: NoteKind.did, text: '按计划卖了一半'),
    );
    await cold.flush();
    final reloaded = await JournalRepository(db).loadDay(date);
    expect(reloaded!.notes, hasLength(4));
    expect(reloaded.review!.records, 4);
    expect(reloaded.review!.held, 2);
  });

  test('未封存时切「已复盘」只存状态：mood 为空，不落占位总结', () async {
    final db = _memDb();
    addTearDown(db.close);
    final repo = JournalRepository(db);
    final controller = TodayController.fromDay(date: date, journal: repo);
    addTearDown(controller.dispose);

    controller.setPhase(TodayPhase.reviewed);
    await controller.flush();

    final row = (await db.select(db.dayLogs).get()).single;
    expect(row.phase, TodayPhase.reviewed.index);
    expect(row.mood, isNull);
    final day = await repo.loadDay(date);
    expect(day!.review, isNull);
    final cold = TodayController.fromDay(date: date, day: day, journal: repo);
    addTearDown(cold.dispose);
    expect(cold.hasReview, isFalse);
    expect(cold.phase, TodayPhase.reviewed);
  });

  testWidgets('冷启动从 Drift 读回：已复盘 + 封面路径 + 取景 → 自动贴回封面图',
      (WidgetTester tester) async {
    final db = _memDb();
    addTearDown(db.close);
    final repo = JournalRepository(db);
    final cover = File('assets/previews/demo_cover.png').readAsBytesSync();
    final store = _MemCoverStore()..files['covers/db_cover.jpg'] = cover;

    await tester.runAsync(() async {
      await repo.replaceNotes(date, TodayController.demoNotes);
      final summary = ReviewDraft(
        mood: MoodPattern.restless,
        word: '忍',
        discipline: Discipline.kept,
        score: 7,
        note: '群里都在喊抄底',
        tomorrow: '先等十分钟',
        coverBytes: Uint8List.fromList([1]),
        coverCrop: const CoverCrop(zoom: 1.5, cx: .4, cy: .6),
      ).toSummary(records: 3, held: 2, coverPath: 'covers/db_cover.jpg');
      await repo.saveDay(
        date,
        phase: TodayPhase.reviewed,
        feel: FeelPattern.crash,
        review: summary,
      );
    });

    final day = await tester.runAsync(() => repo.loadDay(date));
    final controller = TodayController.fromDay(
      date: date,
      day: day,
      journal: repo,
    );
    addTearDown(controller.dispose);
    expect(controller.review.coverPath, 'covers/db_cover.jpg');
    expect(controller.review.coverCrop, const CoverCrop(zoom: 1.5, cx: .4, cy: .6));
    expect(controller.coverBytes, isNull);

    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ShoupanCardApp(controller: controller, coverStore: store),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    // 宿主 initState 按相对路径从仓库读回字节并贴到卡上
    expect(controller.coverBytes, cover);
    expect(find.byType(CoverImageView), findsOneWidget);
    expect(find.text('忍'), findsOneWidget);
    expect(find.text('7/10'), findsOneWidget);
    expect(find.text('群里都在喊抄底'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });


  test('盘中记录：此刻的情绪 + 标签随 note 落库，空文字按类型兜底', () async {
    final db = _memDb();
    addTearDown(db.close);
    final repo = JournalRepository(db);
    await repo.saveDay(date, phase: TodayPhase.intraday);

    await repo.addNote(
      date,
      const TodayNote(time: '14:37', kind: NoteKind.urge, text: ''),
    );
    await repo.addNote(
      date,
      const TodayNote(
        time: '14:39',
        kind: NoteKind.thought,
        text: '有点想加仓',
        mood: MoodPattern.restless,
        tags: ['追高', 'FOMO', '手快'],
      ),
    );

    final rows = await db.select(db.notes).get();
    expect(rows, hasLength(2));
    expect(rows.first.mood, isNull);
    expect(rows.last.mood, MoodPattern.restless.index);
    expect(rows.last.tagIds, '["追高","FOMO","手快"]');
    expect(rows.last.content, '有点想加仓');

    final notes = await repo.loadNotes(date);
    expect(notes.first.text, '');
    expect(notes.first.mood, isNull);
    expect(notes.first.displayText, '手痒了，先记一笔');
    expect(notes.last.mood, MoodPattern.restless);
    expect(notes.last.tags, ['追高', 'FOMO', '手快']);
    expect(notes.last.displayText, '有点想加仓');

    // 冷启动读回：controller 的 held 统计与盘后复盘条数都把这笔算上
    final day = await repo.loadDay(date);
    expect(day!.notes, hasLength(2));
    final controller = TodayController.fromDay(
      date: date,
      day: day,
      journal: repo,
    );
    addTearDown(controller.dispose);
    expect(controller.notes.last.mood, MoodPattern.restless);
  });

  test('手痒的回答落库：acted 随 note 存取；答了「下单了」不算忍住了，没答 / 没下单仍算', () async {
    final db = _memDb();
    addTearDown(db.close);
    final repo = JournalRepository(db);
    await repo.saveDay(date, phase: TodayPhase.intraday);

    await repo.addNote(
      date,
      const TodayNote(
        time: '09:47',
        kind: NoteKind.urge,
        text: '想追',
        acted: true,
      ),
    );
    await repo.addNote(
      date,
      const TodayNote(
        time: '10:10',
        kind: NoteKind.urge,
        text: '没下手',
        acted: false,
      ),
    );
    await repo.addNote(
      date,
      const TodayNote(time: '10:30', kind: NoteKind.urge, text: '先跳过'),
    );

    final rows = await db.select(db.notes).get();
    expect(rows.map((r) => r.acted).toList(), [true, false, null]);

    final notes = await repo.loadNotes(date);
    expect(notes.map((n) => n.acted).toList(), [true, false, null]);
    expect(notes.first.displayKind, NoteKind.did);
    expect(notes.first.displayText, '想追');
    expect(notes[1].displayKind, NoteKind.hold);
    expect(notes[2].displayKind, NoteKind.urge);
    expect(notes[2].displayText, '先跳过');

    // 冷启动读回：controller 的 held 统计排除「下单了」的那条
    final day = await repo.loadDay(date);
    final controller = TodayController.fromDay(
      date: date,
      day: day,
      journal: repo,
    );
    addTearDown(controller.dispose);
    expect(controller.heldCount, 2);

    // 封存后 ReviewSummary.held 由当天记录实时统计，同样排除「下单了」
    await repo.saveDay(
      date,
      phase: TodayPhase.reviewed,
      review: const ReviewDraft(mood: MoodPattern.restless, word: '忍')
          .toSummary(records: 3, held: 0),
    );
    final reviewed = await repo.loadDay(date);
    expect(reviewed!.review!.records, 3);
    expect(reviewed.review!.held, 2);
  });

  test('迁移 v1 → v2：老库 note 表自动补 acted 列，老记录 acted 为空、照常读回', () async {
    final raw = NativeDatabase.memory(setup: (db) {
      db.execute('''
CREATE TABLE note (
  id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
  date TEXT NOT NULL,
  time TEXT NOT NULL,
  kind TEXT NOT NULL,
  mood INTEGER NULL,
  text TEXT NOT NULL,
  audio_path TEXT NULL,
  tag_ids TEXT NOT NULL DEFAULT '[]',
  ticker TEXT NULL,
  created_at INTEGER NOT NULL
)''');
      db.execute(
        "INSERT INTO note (date, time, kind, mood, text, audio_path, tag_ids, "
        "ticker, created_at) VALUES ('2026-12-20', '10:00', 'urge', NULL, "
        "'想追一下', NULL, '[]', NULL, 0)",
      );
      db.execute('PRAGMA user_version = 1');
    });
    final db = AppDatabase(raw);
    addTearDown(db.close);
    final repo = JournalRepository(db);

    // 升级后老记录照常读出：acted 为空 = 没答，仍显示「手痒」
    final notes = await repo.loadNotes(DateTime(2026, 12, 20));
    expect(notes, hasLength(1));
    expect(notes.first.kind, NoteKind.urge);
    expect(notes.first.text, '想追一下');
    expect(notes.first.acted, isNull);
    expect(notes.first.displayKind, NoteKind.urge);

    // 新列可写可读
    await repo.addNote(
      DateTime(2026, 12, 20),
      const TodayNote(time: '10:05', kind: NoteKind.urge, text: '', acted: true),
    );
    final after = await repo.loadNotes(DateTime(2026, 12, 20));
    expect(after, hasLength(2));
    expect(after.last.acted, isTrue);
    expect(after.last.displayText, '手痒没忍住，下单了');
  });

  test('updateNote / deleteNote：补答与改字只动这一行，删记录时回答一起删掉', () async {
    final db = _memDb();
    addTearDown(db.close);
    final repo = JournalRepository(db);
    await repo.saveDay(date, phase: TodayPhase.intraday);
    await repo.replaceNotes(date, const [
      TodayNote(time: '09:47', kind: NoteKind.urge, text: '想追', tags: ['追高']),
      TodayNote(
        time: '10:52',
        kind: NoteKind.hold,
        text: '关了软件',
        mood: MoodPattern.calm,
      ),
      TodayNote(time: '13:31', kind: NoteKind.thought, text: '是不是该抄底？'),
    ]);

    // 事后补答「没有，忍住了」+ 改字 / 改标签 / 加情绪
    final before = (await repo.loadNotes(date)).first;
    final after = TodayNote(
      time: before.time,
      kind: NoteKind.urge,
      text: '想追，忍住了',
      mood: MoodPattern.restless,
      tags: const ['追高', 'FOMO', '手快'],
      acted: false,
    );
    expect(await repo.updateNote(date, before, after), isTrue);
    final updated = await repo.loadNotes(date);
    expect(updated, hasLength(3));
    expect(updated.first.text, '想追，忍住了');
    expect(updated.first.acted, isFalse);
    expect(updated.first.displayKind, NoteKind.hold);
    expect(updated.first.mood, MoodPattern.restless);
    expect(updated.first.tags, ['追高', 'FOMO', '手快']);
    // 其他两条原样不动
    expect(updated[1].text, '关了软件');
    expect(updated[2].text, '是不是该抄底？');

    // 改答「下单了」：同一行更新，不新增
    expect(
      await repo.updateNote(date, updated.first, updated.first.withActed(true)),
      isTrue,
    );
    final rows = await db.select(db.notes).get();
    expect(rows, hasLength(3));
    final urgeRow = rows.firstWhere((r) => r.time == '09:47');
    expect(urgeRow.acted, isTrue);
    expect(urgeRow.content, '想追，忍住了');
    expect(urgeRow.mood, MoodPattern.restless.index);

    // 删掉这条手痒：整行没了，回答（acted）也一起没了，不留孤儿
    final current = (await repo.loadNotes(date)).first;
    expect(await repo.deleteNote(date, current), isTrue);
    final left = await repo.loadNotes(date);
    expect(left, hasLength(2));
    expect(left.any((n) => n.time == '09:47'), isFalse);
    final actedRows = await db
        .customSelect('SELECT COUNT(*) AS c FROM note WHERE acted IS NOT NULL')
        .getSingle();
    expect(actedRows.read<int>('c'), 0);

    // 已删过的再删 / 再改：不报错，命中 0 行
    expect(await repo.deleteNote(date, current), isFalse);
    expect(await repo.updateNote(date, current, current), isFalse);

    // 同一天里内容完全相同的两条：只删掉一条
    const dupNote = TodayNote(time: '14:00', kind: NoteKind.urge, text: '');
    await repo.addNote(date, dupNote);
    await repo.addNote(date, dupNote);
    final dup = await repo.loadNotes(date);
    expect(dup.where((n) => n.time == '14:00'), hasLength(2));
    expect(await repo.deleteNote(date, dupNote), isTrue);
    final afterDup = await repo.loadNotes(date);
    expect(afterDup.where((n) => n.time == '14:00'), hasLength(1));
    expect(afterDup, hasLength(3));

    // 老数据 kind = 'note'（读回映射为念头）也能删
    await db.into(db.notes).insert(
          NotesCompanion.insert(
            date: '2026-12-16',
            time: '15:00',
            kind: 'note',
            content: '旧数据',
            createdAt: DateTime(2026, 12, 16, 15),
          ),
        );
    final legacy = (await repo.loadNotes(date)).last;
    expect(legacy.kind, NoteKind.thought);
    expect(legacy.text, '旧数据');
    expect(await repo.deleteNote(date, legacy), isTrue);
    expect((await repo.loadNotes(date)).any((n) => n.time == '15:00'), isFalse);
  });

  test('控制器：修改 / 删除记录落库，已复盘的条数与「忍住了」同步，冷启动读回一致', () async {
    final db = _memDb();
    addTearDown(db.close);
    final repo = JournalRepository(db);
    final seeded = await repo.loadOrSeedDay(date, seed: _seed);
    final controller = TodayController.fromDay(
      date: date,
      day: seeded,
      journal: repo,
    );
    addTearDown(controller.dispose);

    // 先封存：3 条记录、忍住了 2 次
    controller.completeReview(
      const ReviewDraft(mood: MoodPattern.restless, word: '忍')
          .toSummary(records: 3, held: 2),
    );
    await controller.flush();
    expect(controller.review.records, 3);
    expect(controller.review.held, 2);

    // 补答第一条手痒「下单了」：不再算忍住了 → 1 次
    final first = controller.notes.first;
    controller.updateNote(0, first.withActed(true));
    expect(controller.review.held, 1);
    expect(controller.review.records, 3);
    await controller.flush();

    // 删掉最后一条念头：条数 3 → 2
    controller.removeNote(2);
    expect(controller.review.records, 2);
    expect(controller.notes, hasLength(2));
    await controller.flush();

    // 冷启动读回：记录少了、回答落库、卡上的两个数按记录重算一致
    final reloaded = await JournalRepository(db).loadDay(date);
    expect(reloaded!.notes, hasLength(2));
    expect(reloaded.notes.first.acted, isTrue);
    expect(reloaded.notes.first.displayKind, NoteKind.did);
    expect(reloaded.review!.records, 2);
    expect(reloaded.review!.held, 1);
    expect(reloaded.review!.word, '忍');
  });

  test('全部记录：loadAllNotes 按日期倒序分组、天内按时间升序，保留「真的下单了吗？」回答', () async {
    final db = _memDb();
    addTearDown(db.close);
    final repo = JournalRepository(db);

    final seeded = await repo.loadOrSeedDay(
      date,
      seed: _seed,
      history: [
        (
          date: DateTime(2026, 12, 15),
          day: const DaySnapshot(
            phase: TodayPhase.afterClose,
            notes: [
              // 故意乱序写入：读回要按时间升序
              TodayNote(
                time: '14:00',
                kind: NoteKind.urge,
                text: '下午又手痒',
                acted: true,
              ),
              TodayNote(
                time: '09:35',
                kind: NoteKind.urge,
                text: '早上手痒',
                acted: false,
              ),
            ],
          ),
        ),
        (
          date: DateTime(2026, 12, 14),
          day: const DaySnapshot(
            phase: TodayPhase.afterClose,
            notes: [
              TodayNote(time: '10:00', kind: NoteKind.thought, text: '只是在想'),
            ],
          ),
        ),
      ],
    );
    expect(seeded!.notes, hasLength(3));
    // 往日记录也一起写进了库，读回互不串天
    expect(await repo.loadNotes(DateTime(2026, 12, 15)), hasLength(2));
    expect(await repo.loadNotes(DateTime(2026, 12, 14)), hasLength(1));

    final days = await repo.loadAllNotes();
    expect(
      days.map((d) => dateKey(d.date)).toList(),
      ['2026-12-16', '2026-12-15', '2026-12-14'],
    );
    expect(
      days[0].notes.map((n) => n.time).toList(),
      ['09:47', '10:52', '13:31'],
    );
    expect(
      days[1].notes.map((n) => n.text).toList(),
      ['早上手痒', '下午又手痒'],
    );
    expect(days[1].notes.first.acted, isFalse);
    expect(days[1].notes.last.acted, isTrue);
    expect(days[2].notes.single.kind, NoteKind.thought);

    // 已有数据后再启动：不重复播演示数据、也不补往日记录
    final again = await repo.loadOrSeedDay(
      date,
      seed: _seed,
      history: [
        (
          date: DateTime(2026, 12, 10),
          day: const DaySnapshot(phase: TodayPhase.afterClose),
        ),
      ],
    );
    expect(again, isNotNull);
    final after = await repo.loadAllNotes();
    expect(after.map((d) => dateKey(d.date)).toList(), [
      '2026-12-16',
      '2026-12-15',
      '2026-12-14',
    ]);
    expect(after[1].notes, hasLength(2));
  });

  test('控制器：全部记录页改 / 删任意一天 —— 今天同步今日页与复盘卡，往日只写库不动今天', () async {
    final db = _memDb();
    addTearDown(db.close);
    final repo = JournalRepository(db);
    final seeded = await repo.loadOrSeedDay(
      date,
      seed: _seed,
      history: [
        (
          date: DateTime(2026, 12, 15),
          day: const DaySnapshot(
            phase: TodayPhase.afterClose,
            notes: [
              TodayNote(
                time: '10:00',
                kind: NoteKind.urge,
                text: '昨天手痒',
                acted: false,
              ),
              TodayNote(time: '11:00', kind: NoteKind.hold, text: '忍住了'),
            ],
          ),
        ),
      ],
    );
    final controller = TodayController.fromDay(
      date: date,
      day: seeded,
      journal: repo,
    );
    addTearDown(controller.dispose);

    // 先封存：今天 3 条、忍住了 2 次
    controller.completeReview(
      const ReviewDraft(mood: MoodPattern.restless, word: '忍')
          .toSummary(records: 3, held: 2),
    );
    await controller.flush();

    final days = await controller.loadAllDays();
    expect(days, hasLength(2));
    expect(days.first.notes, hasLength(3));
    final past = days.last;
    expect(dateKey(past.date), '2026-12-15');
    expect(past.notes.first.acted, isFalse);

    // 往日：补答「下单了」→ 只写数据库，今天的内存状态 / 复盘卡不动
    final pastAfter = TodayNote(
      time: '10:00',
      kind: NoteKind.urge,
      text: '昨天手痒',
      acted: true,
    );
    await controller.updateNoteOn(past.date, past.notes.first, pastAfter);
    expect(controller.notes, hasLength(3));
    expect(controller.notes.first.acted, isNull);
    expect(controller.review.held, 2);
    expect((await repo.loadNotes(past.date)).first.acted, isTrue);

    // 往日：删掉「忍住」那条 → 只影响昨天
    await controller.removeNoteOn(past.date, past.notes[1]);
    expect(
      (await repo.loadNotes(past.date)).map((n) => n.text).toList(),
      ['昨天手痒'],
    );
    expect(controller.notes, hasLength(3));

    // 今天：补答「下单了」→ 今日页与复盘卡的「忍住了」同步（2 → 1）
    final todayFirst = controller.notes.first;
    await controller.updateNoteOn(
      date,
      todayFirst,
      todayFirst.withActed(true),
    );
    expect(controller.notes.first.acted, isTrue);
    expect(controller.review.held, 1);
    expect(controller.review.records, 3);
    await controller.flush();

    // 今天：删掉最后一条念头 → 条数 3 → 2，落库
    await controller.removeNoteOn(date, controller.notes.last);
    expect(controller.notes, hasLength(2));
    expect(controller.review.records, 2);
    await controller.flush();

    // 冷启动读回：今天与往日的改动都在
    final reloaded = await repo.loadDay(date);
    expect(reloaded!.notes, hasLength(2));
    expect(reloaded.notes.first.acted, isTrue);
    expect(reloaded.review!.held, 1);
    expect(reloaded.review!.records, 2);
    expect(await repo.loadNotes(DateTime(2026, 12, 15)), hasLength(1));
  });

  testWidgets('全部记录：从今日页「全部 ›」进入，补答今天 / 改写往日都落库，返回今日页同步',
      (tester) async {
    final db = _memDb();
    addTearDown(db.close);
    final repo = JournalRepository(db);
    final seeded = await repo.loadOrSeedDay(
      date,
      seed: _seed,
      history: [
        (
          date: DateTime(2026, 12, 15),
          day: const DaySnapshot(
            phase: TodayPhase.afterClose,
            notes: [
              TodayNote(
                time: '10:00',
                kind: NoteKind.urge,
                text: '昨天手痒',
                acted: false,
              ),
            ],
          ),
        ),
      ],
    );
    final controller = TodayController.fromDay(
      date: date,
      day: seeded,
      journal: repo,
    );
    addTearDown(controller.dispose);
    tester.view.physicalSize = const Size(390, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ShoupanCardApp(controller: controller));
    await tester.pump();

    // 今日页时间线右上「全部 ›」→ 打开全部记录页
    await tester.tap(find.text('全部 ›'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('all-records-page')), findsOneWidget);
    expect(find.byKey(const ValueKey('all-day-2026-12-16')), findsOneWidget);
    expect(find.byKey(const ValueKey('all-day-2026-12-15')), findsOneWidget);
    expect(find.text('真的下单了吗？ · 没有，忍住了'), findsOneWidget);
    expect(find.text('手痒之后，真的下单了吗？'), findsOneWidget);
    expect(find.text('动手 0 / 2 次 · 0%'), findsOneWidget);

    // 往日那条：点开改答「下单了」→ 保存 → 库里往日记录变了，今天的不动
    await tester.tap(find.byKey(const ValueKey('all-note-2026-12-15-0')));
    await tester.pumpAndSettle();
    expect(find.text('这一笔'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('detail-acted-yes')));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.byKey(const ValueKey('detail-save')));
    await tester.pumpAndSettle();
    expect(find.text('已更新这一笔'), findsOneWidget);
    expect((await repo.loadNotes(DateTime(2026, 12, 15))).single.acted, isTrue);
    expect(controller.notes.first.acted, isNull);
    expect(find.text('动手 1 / 2 次 · 50%'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    // 今天第一条手痒：补答「下单了」→ 今日控制器 / 复盘计数同步并落库
    await tester.tap(find.byKey(const ValueKey('all-note-2026-12-16-0')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('detail-acted-yes')));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.byKey(const ValueKey('detail-save')));
    await tester.pumpAndSettle();
    expect(find.text('已更新这一笔'), findsOneWidget);
    expect(controller.notes.first.acted, isTrue);
    expect(controller.heldCount, 1);
    await controller.flush();
    expect((await repo.loadNotes(date)).first.acted, isTrue);
    expect(find.text('动手 2 / 2 次 · 100%'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    // 今天最后一条念头：点开删除 → 确认 → 今天少一条，库里也没了
    await tester.tap(find.byKey(const ValueKey('all-note-2026-12-16-2')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('detail-delete')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('detail-delete-confirm')));
    await tester.pumpAndSettle();
    expect(find.text('删掉了这一笔'), findsOneWidget);
    expect(controller.notes, hasLength(2));
    await controller.flush();
    expect(await repo.loadNotes(date), hasLength(2));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    // 左上返回 → 今日页时间线同步：2 条、第一条显示「做了」
    await tester.tap(find.byKey(const ValueKey('all-back')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('all-records-page')), findsNothing);
    expect(find.text('今天 · 2 条'), findsOneWidget);
    expect(find.text('跌成这样，是不是该抄底？'), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('note-tile-0')),
        matching: find.text('做了'),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  test('全部记录：loadAllNotes 合并复盘条目（完整 / 简版，含只有复盘的日子，条数按当天记录统计）', () async {
    final db = _memDb();
    addTearDown(db.close);
    final repo = JournalRepository(db);

    const fullReview = ReviewSummary(
      mood: MoodPattern.restless,
      word: '追',
      quote: '追完就后悔。',
      records: 99, // 读回时按当天记录重新统计，不信任落库时的数
      held: 99,
      discipline: '破',
      didRight: '先记了一笔',
      didWrong: '追高',
      brokenRule: '急拉不追',
      tomorrow: '先等 10 分钟',
      disciplineChoice: Discipline.broken,
      isFull: true,
      score: 5,
      note: '下次先记一笔。',
    );
    const simpleReview = ReviewSummary(
      mood: MoodPattern.still,
      word: '等',
      quote: '没动，也是一种动作。',
      records: 0,
      held: 0,
      discipline: '守',
      disciplineChoice: Discipline.kept,
      isFull: false,
    );

    await repo.loadOrSeedDay(
      date,
      seed: _seed,
      history: [
        (
          date: DateTime(2026, 12, 15),
          day: const DaySnapshot(
            phase: TodayPhase.reviewed,
            feel: FeelPattern.surge,
            notes: [
              TodayNote(
                time: '09:36',
                kind: NoteKind.urge,
                text: '想追',
                acted: false,
              ),
              TodayNote(
                time: '10:48',
                kind: NoteKind.urge,
                text: '追了',
                acted: true,
              ),
            ],
            review: fullReview,
          ),
        ),
        (
          date: DateTime(2026, 12, 14),
          day: const DaySnapshot(
            phase: TodayPhase.reviewed,
            review: simpleReview,
          ),
        ),
      ],
    );

    final days = await repo.loadAllNotes();
    expect(
      days.map((d) => dateKey(d.date)).toList(),
      ['2026-12-16', '2026-12-15', '2026-12-14'],
    );
    // 今天只有盘中记录、没复盘；体感随 day_log 一起读回（卡片墙拼在「周X · 体感」里）
    expect(days[0].review, isNull);
    expect(days[0].notes, hasLength(3));
    expect(days[0].feel, FeelPattern.crash);

    // 昨天：完整复盘与盘中记录一起回来，条数 / 忍住了按当天 2 条记录统计
    expect(days[1].feel, FeelPattern.surge);
    final full = days[1].review!;
    expect(full.mood, MoodPattern.restless);
    expect(full.word, '追');
    // 一句话不入库，读回按 第 4 问 → 做对了 → 做错了 的优先级重新生成
    expect(full.quote, '先等 10 分钟。');
    expect(full.didRight, '先记了一笔');
    expect(full.didWrong, '追高');
    expect(full.brokenRule, '急拉不追');
    expect(full.tomorrow, '先等 10 分钟');
    expect(full.disciplineChoice, Discipline.broken);
    expect(full.isFull, isTrue);
    expect(full.score, 5);
    expect(full.note, '下次先记一笔。');
    expect(full.records, 2);
    expect(full.held, 1);

    // 前天：只有复盘、没有盘中记录的日子也在；当天没选体感就是空
    expect(days[2].notes, isEmpty);
    expect(days[2].feel, isNull);
    final simple = days[2].review!;
    expect(simple.mood, MoodPattern.still);
    expect(simple.word, '等');
    expect(simple.quote, '按计划走了。');
    expect(simple.isFull, isFalse);
    expect(simple.disciplineChoice, Discipline.kept);
    expect(simple.records, 0);
  });

  test('控制器：没接本地库时 loadAllDays 也带上今天的复盘与体感', () async {
    final controller = TodayController(
      date: DateTime(2026, 12, 16),
      phase: TodayPhase.intraday,
      feel: FeelPattern.dip,
    );
    addTearDown(controller.dispose);
    final before = await controller.loadAllDays();
    expect(before.single.review, isNull);
    expect(before.single.feel, FeelPattern.dip);

    controller.completeReview(
      const ReviewSummary(
        mood: MoodPattern.calm,
        word: '稳',
        quote: '按计划走完一天。',
        records: 3,
        held: 2,
        discipline: '守',
        disciplineChoice: Discipline.kept,
      ),
    );
    final after = await controller.loadAllDays();
    expect(after.single.review, isNotNull);
    expect(after.single.review!.word, '稳');
    expect(after.single.review!.isFull, isTrue);
    expect(after.single.notes, hasLength(3));
    expect(after.single.feel, FeelPattern.dip);
  });

  testWidgets('今日页底部「沉淀」→ 全部记录 → 卡片墙：按库里复盘贴卡，封面按路径读回',
      (tester) async {
    final db = _memDb();
    addTearDown(db.close);
    final repo = JournalRepository(db);
    final coverStore = _MemCoverStore()
      ..files['covers/wall_cover.jpg'] =
          File('assets/previews/demo_cover.png').readAsBytesSync();
    final seeded = await repo.loadOrSeedDay(
      date,
      seed: _seed,
      history: [
        (
          date: DateTime(2026, 12, 15),
          day: const DaySnapshot(
            phase: TodayPhase.reviewed,
            feel: FeelPattern.surge,
            review: ReviewSummary(
              mood: MoodPattern.restless,
              word: '追',
              quote: '追完就后悔。',
              records: 3,
              held: 1,
              discipline: '破',
              disciplineChoice: Discipline.broken,
              isFull: true,
              score: 5,
              coverPath: 'covers/wall_cover.jpg',
            ),
          ),
        ),
      ],
    );
    final controller = TodayController.fromDay(
      date: date,
      day: seeded,
      journal: repo,
    );
    addTearDown(controller.dispose);
    tester.view.physicalSize = const Size(390, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ShoupanCardApp(controller: controller, coverStore: coverStore),
    );
    await tester.pump();

    // 底部「沉淀」Tab → 直接打开全部记录页（时间线：今天 3 条 + 往日复盘 1 条）
    await tester.tap(find.text('沉淀'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('all-records-page')), findsOneWidget);
    expect(find.text('共 4 条 · 按日期倒序'), findsOneWidget);

    // 切到卡片墙：只有 12-15 那张（今天还没复盘），编号 0011，封面从封面仓库读回
    await tester.tap(find.byKey(const ValueKey('all-view-wall')));
    await tester.pumpAndSettle();
    expect(find.text('共 1 张 · 完整 1'), findsOneWidget);
    final card = find.byKey(const ValueKey('wall-card-2026-12-15'));
    expect(card, findsOneWidget);
    expect(
      find.descendant(of: card, matching: find.text('No.0011')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card, matching: find.text('周二 · 大涨')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card, matching: find.byType(CoverImageView)),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('wall-card-2026-12-16')), findsNothing);

    // 点开看大图 → 返回卡片墙 → 返回今日页
    await tester.tap(card);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('card-viewer-page')), findsOneWidget);
    expect(find.text('12 月 15 日 · 周二'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('viewer-back')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('card-viewer-page')), findsNothing);
    expect(find.byKey(const ValueKey('card-wall-grid')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('all-back')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('all-records-page')), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
