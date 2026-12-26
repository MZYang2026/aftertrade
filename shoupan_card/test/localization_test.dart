import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shoupan_card/data/app_database.dart';
import 'package:shoupan_card/data/journal_repository.dart';
import 'package:shoupan_card/features/settings/decision_models.dart';
import 'package:shoupan_card/features/settings/settings_page.dart';
import 'package:shoupan_card/features/today/today_controller.dart';
import 'package:shoupan_card/l10n/app_locale.dart';
import 'package:shoupan_card/l10n/en_strings.dart';
import 'package:shoupan_card/main.dart';
import 'package:shoupan_card/utils/dates.dart';

final _han = RegExp(r'[\u4e00-\u9fff]');

void main() {
  tearDown(() => setActiveLocale(const Locale('zh')));

  group('本地化 · 词典与解析', () {
    test('AppLanguage 解析与存储值', () {
      expect(AppLanguage.fromStorage(null), AppLanguage.zh);
      expect(AppLanguage.fromStorage('bad'), AppLanguage.zh);
      expect(AppLanguage.fromStorage('zh'), AppLanguage.zh);
      expect(AppLanguage.fromStorage('en'), AppLanguage.en);
      expect(AppLanguage.fromStorage('system'), AppLanguage.system);
      expect(resolveAppLocale(AppLanguage.zh, const Locale('en')),
          const Locale('zh'));
      expect(resolveAppLocale(AppLanguage.en, const Locale('zh')),
          const Locale('en'));
      expect(resolveAppLocale(AppLanguage.system, const Locale('zh')),
          const Locale('zh'));
      expect(resolveAppLocale(AppLanguage.system, const Locale('en')),
          const Locale('en'));
    });

    test('lib 下所有 l10n 文案都有英文译文，且译文不含中文', () {
      final root = Directory('lib');
      final keys = <String>{};
      final literal = RegExp(r"\bl10n\(\s*'((?:\\.|[^'\\])*)'");
      for (final file in root.listSync(recursive: true).whereType<File>()) {
        if (file.path.endsWith('.dart') == false) continue;
        if (file.parent.path.endsWith('${Platform.pathSeparator}l10n')) continue;
        final content = file.readAsStringSync();
        for (final match in literal.allMatches(content)) {
          keys.add(jsonDecode('"${match.group(1)}"') as String);
        }
      }
      expect(keys.isNotEmpty, isTrue);
      final missing = keys.where((k) => !enStrings.containsKey(k)).toList();
      expect(missing, isEmpty, reason: '缺少英文译文: $missing');
      final chineseLeft = enStrings.entries
          .where((e) => _han.hasMatch(e.value))
          .map((e) => e.key)
          .toList();
      expect(chineseLeft, isEmpty, reason: '英文译文仍含中文: $chineseLeft');
    });

    test('translate 插值与语言回退', () {
      expect(translate('共 {total} 次手痒 · {act}% 真的动手',
          const Locale('en'), {'total': 3, 'act': 67}),
          '3 urges in total · 67% actually led to a trade');
      expect(translate('共 {total} 次手痒', const Locale('zh'), {'total': 3}),
          '共 3 次手痒');
      expect(translate('不存在的词条', const Locale('en')), '不存在的词条');
    });

    test('日期工具随语言切换', () {
      final d = DateTime(2026, 12, 24); // Thursday
      setActiveLocale(const Locale('zh'));
      expect(weekdayLabel(d), '周四');
      expect(monthDayLabel(d), '12 月 24 日');
      expect(fullDateLabel(d), '12 月 24 日 · 周四');
      expect(yearMonthLabel(d), '2026 年 12 月');
      setActiveLocale(const Locale('en'));
      expect(weekdayLabel(d), 'Thu');
      expect(monthDayLabel(d), 'Dec 24');
      expect(fullDateLabel(d), 'Dec 24 · Thu');
      expect(yearMonthLabel(d), 'Dec 2026');
    });

    test('语言设置落 app_meta 并读回', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = JournalRepository(db);
      expect((await repo.loadSettings()).appLanguage, AppLanguage.zh);
      await repo.saveSettings(
          const AppSettings().copyWith(language: 'en'));
      expect((await repo.loadSettings()).appLanguage, AppLanguage.en);
      await repo.saveSettings(
          const AppSettings().copyWith(language: 'system'));
      expect((await repo.loadSettings()).appLanguage, AppLanguage.system);
    });
  });

  group('本地化 · 英文界面', () {
    testWidgets('英文界面今日页与设置页关键文案', (tester) async {
      setActiveLocale(const Locale('en'));
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = JournalRepository(db);
      final controller = TodayController(
        journal: repo,
        date: DateTime(2026, 12, 24),
      );
      await tester.pumpWidget(ShoupanCardApp(
        controller: controller,
        journal: repo,
        initialLanguage: AppLanguage.en,
      ));
      await tester.pumpAndSettle();

      expect(find.text('Today'), findsWidgets);
      expect(find.text('Archive'), findsWidgets);
      expect(find.text('Me'), findsWidgets);
      expect(find.text('Feeling an urge?'), findsOneWidget);
      expect(find.text('Feeling an urge?'), findsOneWidget);
      expect(find.text('Write it down first, decide later'), findsOneWidget);
    });

    testWidgets('设置页语言切换触发回调并落库', (tester) async {
      setActiveLocale(const Locale('zh'));
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = JournalRepository(db);
      AppLanguage? changed;
      // 复刻宿主的 ValueNotifier + LocaleScope：切换语言时整棵子树重建
      final locale = ValueNotifier<Locale>(const Locale('zh'));
      addTearDown(locale.dispose);
      await tester.pumpWidget(ValueListenableBuilder<Locale>(
        valueListenable: locale,
        builder: (_, value, _) => LocaleScope(
          notifier: locale,
          child: MaterialApp(
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            supportedLocales: const [Locale('zh'), Locale('en')],
            locale: value,
            home: SettingsPage(
              repository: repo,
              days: const [],
              today: DateTime(2026, 12, 24),
              initialSettings: const AppSettings(),
              onLanguageChanged: (v) {
                changed = v;
                locale.value = resolveAppLocale(v, const Locale('zh'));
              },
            ),
          ),
        ),
      ));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('settings-language')),
        300,
      );
      expect(find.text('语言'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('settings-language')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('settings-language-en')));
      await tester.pumpAndSettle();
      expect(changed, AppLanguage.en);
      expect((await repo.loadSettings()).language, 'en');
      expect(find.text('Language'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('settings-language')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('settings-language-system')));
      await tester.pumpAndSettle();
      expect(changed, AppLanguage.system);
      expect((await repo.loadSettings()).language, 'system');
    });

    testWidgets('英文界面 360 窄屏不溢出', (tester) async {
      setActiveLocale(const Locale('en'));
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = JournalRepository(db);
      final controller = TodayController(
        journal: repo,
        date: DateTime(2026, 12, 24),
      );
      await tester.pumpWidget(ShoupanCardApp(
        controller: controller,
        journal: repo,
        initialLanguage: AppLanguage.en,
      ));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
