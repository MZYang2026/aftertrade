import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:shoupan_card/data/app_database.dart';
import 'package:shoupan_card/data/journal_repository.dart';
import 'package:shoupan_card/features/today/all_records_page.dart';
import 'package:shoupan_card/features/today/note_detail_sheet.dart';
import 'package:shoupan_card/features/today/quick_record_sheet.dart';
import 'package:shoupan_card/features/today/speech_transcriber.dart';
import 'package:shoupan_card/features/today/today_models.dart';
import 'package:shoupan_card/theme/tokens.dart';

AppDatabase _memDb() => AppDatabase(NativeDatabase.memory());

/// 带 Navigator 的宿主：让弹层能 pop 并把结果交回测试
class _SheetHost<T> extends StatefulWidget {
  const _SheetHost({required this.sheet, required this.onResult});

  final Widget sheet;
  final ValueChanged<T?> onResult;

  @override
  State<_SheetHost<T>> createState() => _SheetHostState<T>();
}

class _SheetHostState<T> extends State<_SheetHost<T>> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: buildPaperTheme(),
      home: Scaffold(
        body: Center(
          child: Builder(
            builder: (ctx) => ElevatedButton(
              key: const ValueKey('open-sheet'),
              onPressed: () async {
                final result = await showModalBottomSheet<T>(
                  context: ctx,
                  isScrollControlled: true,
                  useSafeArea: true,
                  backgroundColor: Colors.transparent,
                  builder: (_) => widget.sheet,
                );
                widget.onResult(result);
              },
              child: const Text('打开'),
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> _pumpSheet<T>(
  WidgetTester tester, {
  required Widget sheet,
  ValueChanged<T?>? onResult,
  Size size = const Size(390, 900),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    _SheetHost<T>(sheet: sheet, onResult: onResult ?? (_) {}),
  );
  await tester.tap(find.byKey(const ValueKey('open-sheet')));
  await tester.pumpAndSettle();
}

/// 长按麦克风 → 松手（startGesture 能精确控制长按开始/结束）
Future<void> _holdMic(WidgetTester tester) async {
  final mic = find.byKey(const ValueKey('quick-mic'));
  final gesture = await tester.startGesture(tester.getCenter(mic));
  await tester.pump(const Duration(milliseconds: 600));
  await tester.pumpAndSettle();
  await gesture.up();
  await tester.pumpAndSettle();
}

void main() {
  final date = DateTime(2026, 12, 22);

  group('语音转文字 · 抽象层', () {
    test('假实现记录 start/stop/cancel；错误原样抛出', () async {
      final fake = FakeSpeechTranscriber(result: '想追但忍住了');
      expect(fake.listening, isFalse);
      await fake.start();
      expect(fake.listening, isTrue);
      expect(await fake.stop(), '想追但忍住了');
      expect(fake.listening, isFalse);
      expect(fake.startCount, 1);
      expect(fake.stopCount, 1);
      await fake.cancel();
      expect(fake.cancelCount, 1);

      final denied = FakeSpeechTranscriber(error: const SpeechException('没给权限'));
      await expectLater(denied.start(), throwsA(isA<SpeechException>()));
      expect(denied.listening, isFalse);
    });
  });

  group('ticker · 仓储', () {
    test('读写、改关联后仍能定位同一行、删除', () async {
      final db = _memDb();
      addTearDown(db.close);
      final repo = JournalRepository(db);

      const before = TodayNote(
        time: '09:00',
        kind: NoteKind.did,
        text: '追了一笔',
        ticker: '600519',
      );
      await repo.addNote(date, before);
      var notes = await repo.loadNotes(date);
      expect(notes.single.ticker, '600519');

      // 只改 ticker：定位条件里 ticker 要对上「修改前」的那一行
      const after = TodayNote(
        time: '09:00',
        kind: NoteKind.did,
        text: '追了一笔',
        ticker: '000858',
      );
      expect(await repo.updateNote(date, before, after), isTrue);
      notes = await repo.loadNotes(date);
      expect(notes, hasLength(1));
      expect(notes.single.ticker, '000858');

      // 清空 ticker：库里存 NULL，读回是 null
      const cleared = TodayNote(
        time: '09:00',
        kind: NoteKind.did,
        text: '追了一笔',
      );
      expect(await repo.updateNote(date, after, cleared), isTrue);
      expect((await repo.loadNotes(date)).single.ticker, isNull);

      expect(await repo.deleteNote(date, cleared), isTrue);
      expect(await repo.loadNotes(date), isEmpty);
    });

    test('最近标的：按用过次数降序、同次数按最近；空串不算', () async {
      final db = _memDb();
      addTearDown(db.close);
      final repo = JournalRepository(db);
      await repo.replaceNotes(date, [
        const TodayNote(
          time: '09:00',
          kind: NoteKind.did,
          text: 'A',
          ticker: '600519',
        ),
        const TodayNote(
          time: '10:00',
          kind: NoteKind.did,
          text: 'B',
          ticker: '000858',
        ),
        const TodayNote(
          time: '11:00',
          kind: NoteKind.did,
          text: 'C',
          ticker: '  600519  ',
        ),
        const TodayNote(
          time: '12:00',
          kind: NoteKind.did,
          text: 'D',
          ticker: '   ',
        ),
      ]);
      final recent = await repo.loadRecentTickers();
      expect(recent, ['600519', '000858']);
      expect((await repo.loadNotes(date))[2].ticker, '600519');
      expect((await repo.loadNotes(date))[3].ticker, isNull);
    });
  });

  group('快速记录 · 按住说话 + 关联标的', () {
    testWidgets('长按说话 → 松手填字 → 连同 ticker 一起提交', (tester) async {
      final fake = FakeSpeechTranscriber(result: '忍住了，没追');
      TodayNote? saved;
      await _pumpSheet<TodayNote>(
        tester,
        sheet: QuickRecordSheet(
          initialKind: NoteKind.thought,
          now: DateTime(2026, 12, 22, 14, 30),
          transcriber: fake,
          recentTickers: const ['600519', '000858'],
        ),
        onResult: (note) => saved = note,
      );

      expect(find.byKey(const ValueKey('quick-ticker-input')), findsOneWidget);
      expect(find.byKey(const ValueKey('quick-ticker-600519')), findsOneWidget);

      // 短按给提示；长按开始听；松手把识别文字填进输入框
      final mic = find.byKey(const ValueKey('quick-mic'));
      await tester.tap(mic);
      await tester.pump();
      expect(find.text('按住说话，松手转成文字'), findsOneWidget);

      await _holdMic(tester);
      expect(fake.startCount, 1);
      expect(fake.stopCount, 1);
      expect(find.text('忍住了，没追'), findsOneWidget);

      // 点候选标的填进输入框
      await tester.tap(find.byKey(const ValueKey('quick-ticker-600519')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('quick-ticker-input')),
        findsOneWidget,
      );
      expect(
        tester.widget<TextField>(find.byKey(const ValueKey('quick-ticker-input')))
            .controller!
            .text,
        '600519',
      );

      await tester.tap(find.byKey(const ValueKey('quick-submit')));
      await tester.pumpAndSettle();
      expect(saved, isNotNull);
      expect(saved!.text, '忍住了，没追');
      expect(saved!.ticker, '600519');
      expect(saved!.kind, NoteKind.thought);
      expect(tester.takeException(), isNull);
    });

    testWidgets('设备不支持时给出提示，不写入文字', (tester) async {
      final fake = FakeSpeechTranscriber(
        error: const SpeechException('这台设备不支持端侧识别'),
      );
      await _pumpSheet<TodayNote>(
        tester,
        sheet: QuickRecordSheet(
          initialKind: NoteKind.thought,
          transcriber: fake,
        ),
      );
      await _holdMic(tester);
      expect(find.text('这台设备不支持端侧识别'), findsOneWidget);
      expect(fake.stopCount, 0);
      expect(tester.takeException(), isNull);
    });

    testWidgets('小屏 360×780：ticker 候选行不溢出', (tester) async {
      await _pumpSheet<TodayNote>(
        tester,
        sheet: QuickRecordSheet(
          initialKind: NoteKind.thought,
          transcriber: FakeSpeechTranscriber(result: ''),
          recentTickers: const ['600519', '000858', 'BTC', 'AAPL'],
        ),
        size: const Size(360, 780),
      );
      expect(find.byKey(const ValueKey('quick-ticker-input')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('这一笔 · 改关联标的', () {
    testWidgets('点候选改 ticker → 保存带走新值；清空按钮去掉关联', (tester) async {
      NoteDetailResult? saved;
      const note = TodayNote(
        time: '09:36',
        kind: NoteKind.thought,
        text: '想追',
        ticker: '600519',
      );
      await _pumpSheet<NoteDetailResult>(
        tester,
        sheet: NoteDetailSheet(
          note: note,
          recentTickers: const ['600519', '000858'],
        ),
        onResult: (result) => saved = result,
      );
      expect(
        tester.widget<TextField>(find.byKey(const ValueKey('detail-ticker-input')))
            .controller!
            .text,
        '600519',
      );

      await tester.tap(find.byKey(const ValueKey('detail-ticker-000858')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('detail-save')));
      await tester.pumpAndSettle();
      expect(saved, isA<NoteDetailSaved>());
      expect((saved! as NoteDetailSaved).note.ticker, '000858');
      expect(tester.takeException(), isNull);
    });
  });

  group('全部记录 · 标的搜索', () {
    testWidgets('搜代码能筛出带该标的的记录，并显示标的徽章', (tester) async {
      tester.view.physicalSize = const Size(390, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: buildPaperTheme(),
          home: AllRecordsPage(
            days: [
              DayNotes(
                date: date,
                notes: [
                  const TodayNote(
                    time: '09:00',
                    kind: NoteKind.did,
                    text: '追了一笔',
                    ticker: '600519',
                  ),
                  const TodayNote(
                    time: '10:00',
                    kind: NoteKind.hold,
                    text: '忍住了',
                  ),
                ],
              ),
            ],
            today: date,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('600519'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('all-search')),
        '600519',
      );
      await tester.pumpAndSettle();
      expect(find.text('追了一笔'), findsOneWidget);
      expect(find.text('忍住了'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });
}
