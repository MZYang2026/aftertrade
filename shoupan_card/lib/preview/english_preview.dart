import 'package:drift/native.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter/material.dart';

import '../data/app_database.dart';
import '../data/demo_seed.dart';
import '../data/journal_repository.dart';
import '../features/insights/insights_view.dart';
import '../features/insights/journal_stats.dart';
import '../features/insights/report_view.dart';
import '../features/settings/decision_models.dart';
import '../features/settings/privacy_policy_page.dart';
import '../features/settings/settings_page.dart';
import '../features/today/all_records_page.dart';
import '../l10n/app_locale.dart';
import '../main.dart';
import '../theme/tokens.dart';

/// 英文界面走查 / 截图入口（不参与正式打包）：
/// flutter run -t lib/preview/english_preview.dart --dart-define=SCREEN=today
/// flutter run -t lib/preview/english_preview.dart --dart-define=SCREEN=settings
/// flutter run -t lib/preview/english_preview.dart --dart-define=SCREEN=records
/// flutter run -t lib/preview/english_preview.dart --dart-define=SCREEN=insights
/// flutter run -t lib/preview/english_preview.dart --dart-define=SCREEN=report
/// flutter run -t lib/preview/english_preview.dart --dart-define=SCREEN=privacy
///
/// 全部包在 LocaleScope(en) 里；设置页还能实时切回中文，验证即时生效。
/// today 直接跑真实 App 宿主（含底部三 Tab 与语言读写）。
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const screen = String.fromEnvironment('SCREEN', defaultValue: 'today');
  if (screen == 'today') {
    runApp(const ShoupanCardApp(initialLanguage: AppLanguage.en));
    return;
  }

  final db = AppDatabase(NativeDatabase.memory());
  final repo = JournalRepository(db);
  final now = DateTime.now();
  final midnight = DateTime(now.year, now.month, now.day);
  final seed = buildDemoSeed(midnight);
  await repo.loadOrSeedDay(midnight, seed: seed.today, history: seed.history);
  final days = await repo.loadAllNotes();
  final stats = JournalStats(days, today: midnight);

  final notifier = ValueNotifier<Locale>(const Locale('en'));
  setActiveLocale(const Locale('en'));
  runApp(
    ValueListenableBuilder<Locale>(
      valueListenable: notifier,
      builder: (_, locale, _) => LocaleScope(
        notifier: notifier,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          title: l10n('盘后'),
          locale: locale,
          supportedLocales: const [Locale('zh'), Locale('en')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: buildPaperTheme(),
          home: switch (screen) {
            'privacy' => const PrivacyPolicyPage(),
            'records' => AllRecordsPage(days: days, today: midnight),
            'insights' => InsightsView(stats: stats, today: midnight),
            'report' => ReportView(stats: stats, today: midnight),
            _ => SettingsPage(
              repository: repo,
              days: days,
              today: midnight,
              initialSettings: const AppSettings().copyWith(language: 'en'),
              onLanguageChanged: (pref) {
                notifier.value = resolveAppLocale(pref, const Locale('en'));
              },
            ),
          },
        ),
      ),
    ),
  );
}
