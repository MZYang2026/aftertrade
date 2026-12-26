import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:shoupan_card/data/app_database.dart';
import 'package:shoupan_card/data/journal_repository.dart';
import 'package:shoupan_card/features/onboarding/onboarding_gate.dart';
import 'package:shoupan_card/features/onboarding/onboarding_page.dart';
import 'package:shoupan_card/features/review/cover_store.dart';
import 'package:shoupan_card/features/review/review_prompter.dart';
import 'package:shoupan_card/features/settings/decision_models.dart';
import 'package:shoupan_card/features/settings/reminder_scheduler.dart';
import 'package:shoupan_card/features/today/today_controller.dart';
import 'package:shoupan_card/features/today/today_models.dart';
import 'package:shoupan_card/main.dart';
import 'package:shoupan_card/theme/pattern_assets.dart';
import 'package:shoupan_card/theme/tokens.dart';

AppDatabase _memDb() => AppDatabase(NativeDatabase.memory());

class _MemCoverStore extends CoverStore {
  _MemCoverStore() : super(directory: () async => Directory.systemTemp);

  @override
  Future<String> save(Uint8List bytes) async => 'covers/mem_test.png';
  @override
  Uint8List? peek(String relativePath) => null;
  @override
  Future<Uint8List?> read(String relativePath) async => null;
  @override
  Future<void> delete(String relativePath) async {}
}

void main() {
  final date = DateTime(2026, 12, 24);

  group('首启引导 · app_meta 闸门', () {
    test('首次显示一次，选中情绪暂存且只消费一次', () async {
      final db = _memDb();
      addTearDown(db.close);
      final repo = JournalRepository(db);
      final gate = MetaOnboardingGate(repo);

      expect(await gate.shouldShow(), isTrue);
      await gate.markDone(mood: MoodPattern.firedUp);
      expect(await gate.shouldShow(), isFalse);
      expect(await gate.consumePendingMood(), MoodPattern.firedUp);
      expect(await gate.consumePendingMood(), isNull);
    });

    test('空值 / 坏索引不抛错', () async {
      final db = _memDb();
      addTearDown(db.close);
      final repo = JournalRepository(db);
      final gate = MetaOnboardingGate(repo);

      await gate.markDone();
      expect(await gate.consumePendingMood(), isNull);
      await repo.writeMeta(MetaOnboardingGate.pendingMoodKey, '99');
      expect(await gate.consumePendingMood(), isNull);
      await repo.writeMeta(MetaOnboardingGate.pendingMoodKey, 'abc');
      expect(await gate.consumePendingMood(), isNull);
    });
  });

  group('首启引导 · 引导页交互', () {
    testWidgets('3 屏引导 + 第 4 屏选情绪，跳过直达第 4 屏', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      MoodPattern? result;
      await tester.pumpWidget(
        MaterialApp(
          theme: buildPaperTheme(),
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () async => result = await showOnboarding(
                    context,
                    reduceMotion: true,
                  ),
                  child: const Text('开始引导'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('开始引导'));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('onboarding-page')), findsOneWidget);
      expect(find.text('手痒的时候，\n先记一笔。'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('onboarding-next')));
      await tester.pumpAndSettle();
      expect(find.text('收盘后，\n五分钟把今天合上。'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('onboarding-next')));
      await tester.pumpAndSettle();
      expect(find.text('不记盈亏，\n只记自己。'), findsOneWidget);

      // 跳过 → 第 4 屏「今天，什么感觉？」
      await tester.tap(find.byKey(const ValueKey('onboarding-skip')));
      await tester.pumpAndSettle();
      expect(find.text('今天，什么感觉？'), findsOneWidget);
      // 没选情绪时进入按钮禁用；PageView 会保留相邻页，所以按 enabled 断言
      final enter = tester.widget<FilledButton>(
        find.byKey(const ValueKey('onboarding-enter')),
      );
      expect(enter.onPressed, isNull);
      expect(find.text('先看看'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('onboarding-mood-3')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('onboarding-enter')));
      await tester.pumpAndSettle();
      expect(result, MoodPattern.restless);
    });

    testWidgets('小屏 360×780 四屏都不溢出', (tester) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          theme: buildPaperTheme(),
          home: const OnboardingPage(reduceMotion: true),
        ),
      );
      await tester.pumpAndSettle();
      for (var i = 0; i < 4; i++) {
        expect(tester.takeException(), isNull, reason: '第 ${i + 1} 屏溢出');
        if (i < 3) {
          await tester.tap(find.byKey(const ValueKey('onboarding-next')));
          await tester.pumpAndSettle();
        }
      }
    });
  });

  group('首启引导 / 评分 / 提醒 · 宿主接入', () {
    Future<void> pumpHost(
      WidgetTester tester, {
      required JournalRepository repo,
      required FakeOnboardingGate gate,
      required FakeReviewPrompter prompter,
      required FakeReminderScheduler scheduler,
    }) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      final controller = TodayController.fromDay(
        date: date,
        day: null,
        journal: repo,
      );
      controller.setPhase(TodayPhase.afterClose);
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        ShoupanCardApp(
          controller: controller,
          journal: repo,
          coverStore: _MemCoverStore(),
          onboardingGate: gate,
          reviewPrompter: prompter,
          reminderScheduler: scheduler,
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> completeFullReview(WidgetTester tester) async {
      await tester.tap(find.text('复盘 · 5 分钟'));
      await tester.pumpAndSettle();
      // 第 1 问 → 第 2 问（若引导预选了情绪则可直接下一步）
      await tester.tap(find.text('下一步'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('review-did-right')),
        '没追高',
      );
      await tester.pump();
      for (var i = 0; i < 3; i++) {
        await tester.tap(find.text('下一步'));
        await tester.pumpAndSettle();
      }
      // 第 5 问封存
      await tester.tap(find.text('封存今天'));
      await tester.pumpAndSettle();
    }

    testWidgets('选情绪后预选到复盘第 1 问，完整复盘弹一次评分', (tester) async {
      final db = _memDb();
      addTearDown(db.close);
      final repo = JournalRepository(db);
      await repo.writeMeta(SettingsKeys.reduceMotion, '1');
      final gate = FakeOnboardingGate(show: true);
      final prompter = FakeReviewPrompter();
      final scheduler = FakeReminderScheduler();

      await pumpHost(
        tester,
        repo: repo,
        gate: gate,
        prompter: prompter,
        scheduler: scheduler,
      );
      expect(find.byKey(const ValueKey('onboarding-page')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('onboarding-skip')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('onboarding-mood-2')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('onboarding-enter')));
      await tester.pumpAndSettle();
      expect(gate.markedDone, isTrue);
      expect(gate.pendingMood, MoodPattern.still);
      expect(find.text('今天，什么感觉？'), findsNothing);

      // 提醒在引导结束后延迟 2 秒同步一次（默认收盘提醒 15:00）
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(scheduler.calls, 1);
      expect(scheduler.last?.closeReminder, isTrue);
      expect(scheduler.last?.closeReminderTime, '15:00');

      // 打开复盘向导：引导预选的情绪生效（第 1 问可直接下一步），且只消费一次
      await completeFullReview(tester);
      expect(gate.consumeCount, 1);
      expect(prompter.calls, 1);
      expect(await repo.readMeta('meta.review_prompted'), '1');
    });

    testWidgets('设置页改提醒同步本机通知，无面容锁开关且可看隐私政策', (tester) async {
      final db = _memDb();
      addTearDown(db.close);
      final repo = JournalRepository(db);
      await repo.writeMeta(SettingsKeys.reduceMotion, '1');
      final gate = FakeOnboardingGate(show: false);
      final prompter = FakeReviewPrompter();
      final scheduler = FakeReminderScheduler();

      await pumpHost(
        tester,
        repo: repo,
        gate: gate,
        prompter: prompter,
        scheduler: scheduler,
      );
      expect(find.byKey(const ValueKey('onboarding-page')), findsNothing);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(scheduler.calls, 1);

      await tester.tap(find.text('我'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('settings-page')), findsOneWidget);
      expect(find.byKey(const ValueKey('settings-face-lock')), findsNothing);

      await tester.ensureVisible(
        find.byKey(const ValueKey('settings-night-reminder')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('settings-night-reminder')));
      await tester.pumpAndSettle();
      expect(scheduler.calls, 2);
      expect(scheduler.last?.nightReminder, isTrue);
      expect((await repo.loadSettings()).nightReminder, isTrue);

      await tester.ensureVisible(
        find.byKey(const ValueKey('settings-privacy-policy')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('settings-privacy-policy')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('privacy-policy-page')), findsOneWidget);
      expect(find.textContaining('不收集、不上传'), findsWidgets);
      expect(find.textContaining('没有网络请求'), findsWidgets);
      await tester.tap(find.text('隐私政策').last);
      await tester.pumpAndSettle();
    });
  });
}
