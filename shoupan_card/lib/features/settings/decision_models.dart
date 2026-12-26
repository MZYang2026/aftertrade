import 'package:flutter/material.dart';

import '../../l10n/app_locale.dart';

/// 资产类别（PRD §15.6，8 类）：每类一个独立色标，与情绪色系分开。
enum AssetClass {
  stock('股票', Color(0xFF7E92B6)),
  fund('基金 · ETF', Color(0xFF7FAE9E)),
  bond('债券 · 固收', Color(0xFFB5A992)),
  commodity('黄金 · 大宗', Color(0xFFD6994B)),
  forex('外汇', Color(0xFF9C8BB5)),
  crypto('加密资产', Color(0xFFC0553F)),
  derivative('衍生品', Color(0xFF8A6E5C)),
  other('其他', Color(0xFFA79D8F));

  const AssetClass(this.label, this.color);

  final String label;
  final Color color;

  /// 按存储名反查；认不出时归「其他」
  static AssetClass fromName(String? name) {
    for (final value in AssetClass.values) {
      if (value.label == name) return value;
    }
    return AssetClass.other;
  }

  static const List<String> names = [
    '股票',
    '基金 · ETF',
    '债券 · 固收',
    '黄金 · 大宗',
    '外汇',
    '加密资产',
    '衍生品',
    '其他',
  ];
}

/// 市场（PRD §15.6，5 个；全局也作为默认市场候选）
abstract final class Markets {
  static const List<String> all = ['中国内地', '中国香港', '美国', '其他海外', '全球'];

  /// 默认市场的提醒建议时间（PRD §15.2 第 4 条，只建议不强制）
  static String suggestedTime(String market) => switch (market) {
    '中国内地' => '15:05',
    '中国香港' => '16:15',
    '美国' => '22:30',
    '其他海外' => '16:00',
    '全球' => '21:00',
    _ => '15:00',
  };
}

/// 决策日志的一条（对应 `position` 表）
///
/// 只记「为什么买 / 打算怎么卖 / 状态 / 了结补一句」，不记盈亏、不拉行情。
/// 数量 / 成本是完全可选的备注，不参与任何计算。
class DecisionEntry {
  const DecisionEntry({
    this.id,
    required this.code,
    required this.name,
    this.thesis = '',
    this.planSell = '',
    this.assetClass = '股票',
    this.market = '中国内地',
    this.status = DecisionStatus.open,
    this.qty,
    this.cost,
    required this.openedAt,
    this.closedAt,
    this.closeNote,
  });

  final int? id;
  final String code;
  final String name;
  final String thesis;
  final String planSell;
  final String assetClass;
  final String market;
  final DecisionStatus status;
  final double? qty;
  final double? cost;
  final DateTime openedAt;
  final DateTime? closedAt;
  final String? closeNote;

  bool get isClosed => status == DecisionStatus.closed;

  DecisionEntry copyWith({
    String? code,
    String? name,
    String? thesis,
    String? planSell,
    String? assetClass,
    String? market,
    DecisionStatus? status,
    double? qty,
    bool clearQty = false,
    double? cost,
    bool clearCost = false,
    DateTime? closedAt,
    bool clearClosedAt = false,
    String? closeNote,
    bool clearCloseNote = false,
  }) {
    return DecisionEntry(
      id: id,
      code: code ?? this.code,
      name: name ?? this.name,
      thesis: thesis ?? this.thesis,
      planSell: planSell ?? this.planSell,
      assetClass: assetClass ?? this.assetClass,
      market: market ?? this.market,
      status: status ?? this.status,
      qty: clearQty ? null : (qty ?? this.qty),
      cost: clearCost ? null : (cost ?? this.cost),
      openedAt: openedAt,
      closedAt: clearClosedAt ? null : (closedAt ?? this.closedAt),
      closeNote: clearCloseNote ? null : (closeNote ?? this.closeNote),
    );
  }

  /// 了结：补一句「为什么卖、什么感觉」
  DecisionEntry close({required String note, required DateTime at}) {
    return copyWith(
      status: DecisionStatus.closed,
      closedAt: at,
      closeNote: note.trim().isEmpty ? null : note.trim(),
    );
  }

  /// 重新打开（了结后改主意）
  DecisionEntry reopen() => copyWith(
    status: DecisionStatus.open,
    clearClosedAt: true,
    clearCloseNote: true,
  );
}

enum DecisionStatus {
  open('持有中'),
  closed('已了结');

  const DecisionStatus(this.label);
  final String label;

  String get dbName => name;

  static DecisionStatus fromDb(String? value) =>
      value == 'closed' ? DecisionStatus.closed : DecisionStatus.open;
}

/// 关注池的一条（对应 `watch` 表）：代码 + 名称 + 一句话逻辑
class WatchEntry {
  const WatchEntry({
    this.id,
    required this.code,
    required this.name,
    this.thesis = '',
  });

  final int? id;
  final String code;
  final String name;
  final String thesis;

  WatchEntry copyWith({String? code, String? name, String? thesis}) =>
      WatchEntry(
        id: id,
        code: code ?? this.code,
        name: name ?? this.name,
        thesis: thesis ?? this.thesis,
      );
}

/// 设置项的分类（仅用于设置页分组展示）
enum SettingsSection {
  overview('概览'),
  record('记录'),
  privacy('隐私'),
  data('数据'),
  about('关于');

  const SettingsSection(this.label);
  final String label;
}

/// app_meta 里的设置键
abstract final class SettingsKeys {
  static const String reduceMotion = 'setting.reduce_motion';
  static const String closeReminder = 'setting.close_reminder';
  static const String closeReminderTime = 'setting.close_reminder_time';
  static const String nightReminder = 'setting.night_reminder';
  static const String colorScheme = 'setting.color_scheme';
  static const String defaultMarket = 'setting.default_market';
  static const String skipBreath = 'setting.skip_breath';
  static const String language = 'setting.language';
  static const String schemaVersion = 'meta.schema_version';

  /// 红涨绿跌（默认）与绿涨红跌
  static const String colorCn = 'cn';
  static const String colorUs = 'us';
}

/// 一组带默认值的设置，读库时按需取，缺键用默认。
class AppSettings {
  const AppSettings({
    this.reduceMotion = false,
    this.closeReminder = true,
    this.closeReminderTime = '15:00',
    this.nightReminder = false,
    this.colorScheme = SettingsKeys.colorCn,
    this.defaultMarket = '中国内地',
    this.skipBreath = false,
    this.language = 'zh',
  });

  final bool reduceMotion;
  final bool closeReminder;
  final String closeReminderTime;
  final bool nightReminder;
  final String colorScheme;
  final String defaultMarket;
  final bool skipBreath;

  /// 界面语言存储值：'zh' / 'en' / 'system'（默认简体中文）
  final String language;

  AppLanguage get appLanguage => AppLanguage.fromStorage(language);

  bool get redUpGreenDown => colorScheme == SettingsKeys.colorCn;

  AppSettings copyWith({
    bool? reduceMotion,
    bool? closeReminder,
    String? closeReminderTime,
    bool? nightReminder,
    String? colorScheme,
    String? defaultMarket,
    bool? skipBreath,
    String? language,
  }) {
    return AppSettings(
      reduceMotion: reduceMotion ?? this.reduceMotion,
      closeReminder: closeReminder ?? this.closeReminder,
      closeReminderTime: closeReminderTime ?? this.closeReminderTime,
      nightReminder: nightReminder ?? this.nightReminder,
      colorScheme: colorScheme ?? this.colorScheme,
      defaultMarket: defaultMarket ?? this.defaultMarket,
      skipBreath: skipBreath ?? this.skipBreath,
      language: language ?? this.language,
    );
  }
}
