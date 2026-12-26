import 'package:flutter/material.dart';

import 'en_strings.dart';

/// App 界面语言选项（PRD §16.23）：数据值保持中文原文，只翻译展示文案。
///
/// 默认 [AppLanguage.zh]（v0.1 中文首发，保证老用户与既有数据零变化）；
/// 选 [AppLanguage.system] 时跟随系统：zh* → 简体中文，其余 → English。
enum AppLanguage {
  system('system'),
  zh('zh'),
  en('en');

  const AppLanguage(this.storageValue);

  final String storageValue;

  static AppLanguage fromStorage(String? value) => switch (value) {
    'system' => AppLanguage.system,
    'en' => AppLanguage.en,
    _ => AppLanguage.zh,
  };

  String get displayName => switch (this) {
    AppLanguage.system => '跟随系统 · Follow System',
    AppLanguage.zh => '简体中文',
    AppLanguage.en => 'English',
  };
}

/// 把语言偏好解析成实际生效的 [Locale]；只支持 zh / en 两种界面语言。
Locale resolveAppLocale(AppLanguage preference, Locale platformLocale) {
  return switch (preference) {
    AppLanguage.zh => const Locale('zh'),
    AppLanguage.en => const Locale('en'),
    AppLanguage.system =>
      platformLocale.languageCode == 'zh'
          ? const Locale('zh')
          : const Locale('en'),
  };
}

Locale _activeLocale = const Locale('zh');

/// 供无 [BuildContext] 的纯 Dart 工具（日期格式化等）读取当前界面语言。
Locale get activeLocale => _activeLocale;

/// 同步当前界面语言；由 [LocaleScope] 构建与语言切换时调用。
void setActiveLocale(Locale locale) => _activeLocale = locale;

/// 当前生效语言的作用域；切换时整棵子树重建，所有 [l10n] 调用立即刷新。
class LocaleScope extends InheritedNotifier<ValueNotifier<Locale>> {
  LocaleScope({
    super.key,
    required ValueNotifier<Locale> notifier,
    required super.child,
  }) : super(notifier: notifier) {
    _activeLocale = notifier.value;
  }

  static Locale localeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<LocaleScope>()!
      .notifier!
      .value;
}

/// 词典查询：英文命中 [enStrings] 即返回译文，否则回退中文原文。
/// [args] 用 `{name}` 占位符替换，供含动态数值的文案使用。
String translate(
  String zh, [
  Locale? locale,
  Map<String, Object?> args = const {},
]) {
  final effective = locale ?? _activeLocale;
  var text = effective.languageCode == 'en' ? (enStrings[zh] ?? zh) : zh;
  if (args.isNotEmpty) {
    for (final entry in args.entries) {
      text = text.replaceAll('{${entry.key}}', '${entry.value}');
    }
  }
  return text;
}

/// 便捷入口：按当前生效语言翻译，无需 BuildContext（纯 Dart 工具亦可用）。
String l10n(String zh, [Map<String, Object?> args = const {}]) =>
    translate(zh, null, args);

extension L10nBuildContext on BuildContext {
  /// 界面语言
  Locale get appLocale => LocaleScope.localeOf(this);

  /// 把中文原文翻译成当前界面语言；词典缺失时回退原文，绝不抛异常。
  String tr(String zh, [Map<String, Object?> args = const {}]) =>
      translate(zh, appLocale, args);
}
