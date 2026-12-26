import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../../data/journal_repository.dart';
import '../../features/insights/journal_stats.dart';
import '../../features/today/today_models.dart';
import '../../theme/tokens.dart';
import 'decision_models.dart';
import 'privacy_policy_page.dart';
import 'reminder_scheduler.dart';
import '../../l10n/app_locale.dart';

/// 打开「我 / 设置」全屏页。返回是否有设置改动（宿主据此刷新呼吸 / 配色等）。
Future<bool> showSettingsPage(
  BuildContext context, {
  required JournalRepository repository,
  required List<DayNotes> days,
  required DateTime today,
  required AppSettings settings,
  VoidCallback? onOpenTags,
  VoidCallback? onOpenDecisions,
  VoidCallback? onOpenRecords,
  ReminderScheduler? reminderScheduler,
  ValueChanged<AppLanguage>? onLanguageChanged,
}) async {
  final changed = await Navigator.of(context).push<bool>(
    MaterialPageRoute(
      builder: (_) => SettingsPage(
        repository: repository,
        days: days,
        today: today,
        initialSettings: settings,
        onOpenTags: onOpenTags,
        onOpenDecisions: onOpenDecisions,
        onOpenRecords: onOpenRecords,
        reminderScheduler: reminderScheduler,
        onLanguageChanged: onLanguageChanged,
      ),
    ),
  );
  return changed ?? false;
}

/// 我 / 设置：统计概览 + 入口 + 提醒 / 隐私 / 配色 / 数据 / 关于。
///
/// 所有设置项落 `app_meta`，运行时读回；改动通过 Navigator.pop 回传给宿主。
class SettingsPage extends StatefulWidget {
  const SettingsPage({
    super.key,
    required this.repository,
    required this.days,
    required this.today,
    required this.initialSettings,
    this.onOpenTags,
    this.onOpenDecisions,
    this.onOpenRecords,
    this.reminderScheduler,
    this.onLanguageChanged,
  });

  final JournalRepository repository;
  final List<DayNotes> days;
  final DateTime today;
  final AppSettings initialSettings;
  final VoidCallback? onOpenTags;
  final VoidCallback? onOpenDecisions;
  final VoidCallback? onOpenRecords;
  final ReminderScheduler? reminderScheduler;
  final ValueChanged<AppLanguage>? onLanguageChanged;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late AppSettings _settings;
  bool _changed = false;

  @override
  void initState() {
    super.initState();
    _settings = widget.initialSettings;
  }

  late final JournalStats _stats = JournalStats(
    widget.days,
    today: widget.today,
  );

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message, textAlign: TextAlign.center),
          duration: const Duration(milliseconds: 1500),
          width: 300,
        ),
      );
  }

  void _close() => Navigator.of(context).pop(_changed);

  Future<void> _update(AppSettings next) async {
    final reminderChanged =
        next.closeReminder != _settings.closeReminder ||
        next.closeReminderTime != _settings.closeReminderTime ||
        next.nightReminder != _settings.nightReminder ||
        next.language != _settings.language;
    final languageChanged = next.language != _settings.language;
    setState(() {
      _settings = next;
      _changed = true;
    });
    await widget.repository.saveSettings(next);
    if (languageChanged) {
      widget.onLanguageChanged?.call(next.appLanguage);
    }
    if (reminderChanged) {
      final scheduler = widget.reminderScheduler;
      if (scheduler != null) {
        final granted = await scheduler.sync(next);
        if (!granted && mounted) {
          _toast(l10n('通知未开启，提醒不会弹出；可在系统设置里打开'));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      key: const ValueKey('settings-page'),
      backgroundColor: Paper.paper,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeader(),
            Expanded(
              child: ListView(
                key: const ValueKey('settings-list'),
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                padding: EdgeInsets.fromLTRB(22, 8, 22, bottom + 28),
                children: [
                  _buildOverview(),
                  const SizedBox(height: 22),
                  _sectionTitle(l10n('界面语言')),
                  _buildLanguageSettings(),
                  const SizedBox(height: 22),
                  _sectionTitle(l10n('入口')),
                  _buildEntries(),
                  const SizedBox(height: 22),
                  _sectionTitle(l10n('记录')),
                  _buildRecordSettings(),
                  const SizedBox(height: 22),
                  _sectionTitle(l10n('隐私')),
                  _buildPrivacySettings(),
                  const SizedBox(height: 22),
                  _sectionTitle(l10n('数据')),
                  _buildDataSettings(),
                  const SizedBox(height: 22),
                  _sectionTitle(l10n('关于')),
                  _buildAbout(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 22, 6),
      child: Row(
        children: [
          Semantics(
            button: true,
            label: l10n('返回'),
            child: GestureDetector(
              key: const ValueKey('settings-back'),
              behavior: HitTestBehavior.opaque,
              onTap: _close,
              child: SizedBox(
                width: 42,
                height: 42,
                child: Center(
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFFEFE8DA),
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 15,
                      color: Paper.ink2,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n('我'),
                  style: AppText.serif(21, letterSpacing: 1.5, height: 1.15),
                ),
                const SizedBox(height: 3),
                Text(
                  l10n('数据只在这台设备上 · 无账号 · 无网络'),
                  style: TextStyle(fontSize: 11, color: Paper.ink3),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverview() {
    final totalRecords = _stats.days.fold<int>(
      0,
      (sum, d) => sum + d.notes.length,
    );
    final reviewed = _stats.reviewedDays.length;
    return Container(
      key: const ValueKey('settings-overview'),
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      decoration: BoxDecoration(
        color: Paper.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Paper.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n('这些日子，你都记下来了'),
            style: AppText.serif(15, letterSpacing: .5),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _stat('${_stats.activeDays.length}', l10n('记录天数')),
              _stat('$totalRecords', l10n('盘中笔记')),
              _stat('$reviewed', l10n('复盘天数')),
              _stat('${_stats.streak}', l10n('连续天数')),
            ],
          ),
          const SizedBox(height: 16),
          _moodBar(),
        ],
      ),
    );
  }

  Widget _stat(String value, String label) {
    return Expanded(
      child: Column(
        children: [
          Text(value, style: AppText.mono(22, weight: FontWeight.w600)),
          const SizedBox(height: 3),
          Text(label, style: const TextStyle(fontSize: 10, color: Paper.ink3)),
        ],
      ),
    );
  }

  Widget _moodBar() {
    final dist = _stats.moodDistribution;
    final total = dist.fold<int>(0, (s, e) => s + e.count);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n('情绪分布'), style: TextStyle(fontSize: 11, color: Paper.ink3)),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: SizedBox(
            height: 10,
            child: total == 0
                ? Container(color: Paper.pill)
                : Row(
                    children: [
                      for (final d in dist)
                        if (d.count > 0)
                          Expanded(
                            flex: d.count,
                            child: Container(color: d.mood.color),
                          ),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 7),
        Row(
          children: [
            for (final d in dist)
              Expanded(
                child: Column(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: d.mood.color,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      d.mood.label,
                      style: const TextStyle(fontSize: 9.5, color: Paper.ink3),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _sectionTitle(String title) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      title,
      style: const TextStyle(fontSize: 11, color: Paper.ink3, letterSpacing: 1),
    ),
  );

  Widget _buildEntries() {
    return Container(
      decoration: BoxDecoration(
        color: Paper.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Paper.outline),
      ),
      child: Column(
        children: [
          _entryTile(
            key: const ValueKey('settings-entry-decisions'),
            icon: Icons.account_balance_wallet_outlined,
            label: l10n('决策日志'),
            hint: l10n('为什么买 · 打算怎么卖'),
            onTap: widget.onOpenDecisions,
          ),
          _divider(),
          _entryTile(
            key: const ValueKey('settings-entry-tags'),
            icon: Icons.label_outline_rounded,
            label: l10n('标签管理'),
            hint: l10n('内置词库 · 自定义'),
            onTap: widget.onOpenTags,
          ),
          _divider(),
          _entryTile(
            key: const ValueKey('settings-entry-records'),
            icon: Icons.history_rounded,
            label: l10n('全部记录'),
            hint: l10n('时间线 · 日历 · 卡片墙'),
            onTap: widget.onOpenRecords,
          ),
        ],
      ),
    );
  }

  Widget _entryTile({
    required Key key,
    required IconData icon,
    required String label,
    required String hint,
    required VoidCallback? onTap,
  }) {
    return GestureDetector(
      key: key,
      behavior: HitTestBehavior.opaque,
      onTap: onTap ?? () => _toast(l10n('下次打开就能用')),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Icon(icon, size: 18, color: Paper.ink2),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(fontSize: 13.5, color: Paper.ink),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    hint,
                    style: const TextStyle(fontSize: 10.5, color: Paper.ink3),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: Paper.ink3,
            ),
          ],
        ),
      ),
    );
  }

  Widget _divider() => const Divider(height: 1, color: Paper.hairline);

  Widget _buildRecordSettings() {
    return Container(
      decoration: BoxDecoration(
        color: Paper.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Paper.outline),
      ),
      child: Column(
        children: [
          _switchTile(
            key: const ValueKey('settings-close-reminder'),
            label: l10n('收盘提醒'),
            hint: l10n('每天 {time} · 今天看完了吗', {
              'time': _settings.closeReminderTime,
            }),
            value: _settings.closeReminder,
            onChanged: (v) => _update(_settings.copyWith(closeReminder: v)),
          ),
          _divider(),
          _switchTile(
            key: const ValueKey('settings-night-reminder'),
            label: l10n('睡前回顾'),
            hint: l10n('晚上再想一遍今天'),
            value: _settings.nightReminder,
            onChanged: (v) => _update(_settings.copyWith(nightReminder: v)),
          ),
          _divider(),
          _switchTile(
            key: const ValueKey('settings-skip-breath'),
            label: l10n('跳过冷静呼吸'),
            hint: l10n('手痒后直接问「真的下单了吗？」'),
            value: _settings.skipBreath,
            onChanged: (v) => _update(_settings.copyWith(skipBreath: v)),
          ),
          _divider(),
          _entryTile(
            key: const ValueKey('settings-close-time'),
            icon: Icons.schedule_rounded,
            label: l10n('提醒时间'),
            hint: _settings.closeReminderTime,
            onTap: _pickCloseTime,
          ),
          _divider(),
          _entryTile(
            key: const ValueKey('settings-default-market'),
            icon: Icons.public_rounded,
            label: l10n('默认市场'),
            hint: l10n('{market} · 建议 {time}', {
              'market': l10n(_settings.defaultMarket),
              'time': Markets.suggestedTime(_settings.defaultMarket),
            }),
            onTap: _pickMarket,
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageSettings() {
    return Container(
      key: const ValueKey('settings-language-group'),
      decoration: BoxDecoration(
        color: Paper.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Paper.outline),
      ),
      child: Column(
        children: [
          _entryTile(
            key: const ValueKey('settings-language'),
            icon: Icons.language_outlined,
            label: l10n('语言'),
            hint: _languageHint(_settings.appLanguage),
            onTap: _pickLanguage,
          ),
        ],
      ),
    );
  }

  Widget _buildPrivacySettings() {
    return Container(
      decoration: BoxDecoration(
        color: Paper.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Paper.outline),
      ),
      child: Column(
        children: [
          _divider(),
          _switchTile(
            key: const ValueKey('settings-reduce-motion'),
            label: l10n('减少动效'),
            hint: l10n('关掉呼吸 / 盖章的动画'),
            value: _settings.reduceMotion,
            onChanged: (v) => _update(_settings.copyWith(reduceMotion: v)),
          ),
          _divider(),
          _entryTile(
            key: const ValueKey('settings-privacy-policy'),
            icon: Icons.privacy_tip_outlined,
            label: l10n('隐私政策'),
            hint: l10n('不收集 · 不上传 · 无网络请求'),
            onTap: () => showPrivacyPolicyPage(context),
          ),
        ],
      ),
    );
  }

  Widget _buildDataSettings() {
    return Container(
      decoration: BoxDecoration(
        color: Paper.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Paper.outline),
      ),
      child: Column(
        children: [
          _entryTile(
            key: const ValueKey('settings-color-scheme'),
            icon: Icons.palette_outlined,
            label: l10n('涨跌配色'),
            hint: _settings.redUpGreenDown
                ? l10n('红涨绿跌（A 股习惯）')
                : l10n('绿涨红跌（美股习惯）'),
            onTap: () => _update(
              _settings.copyWith(
                colorScheme: _settings.redUpGreenDown
                    ? SettingsKeys.colorUs
                    : SettingsKeys.colorCn,
              ),
            ),
          ),
          _divider(),
          _entryTile(
            key: const ValueKey('settings-export'),
            icon: Icons.ios_share_rounded,
            label: l10n('导出备份'),
            hint: l10n('把全部数据导出为 JSON'),
            onTap: _export,
          ),
          _divider(),
          _entryTile(
            key: const ValueKey('settings-import'),
            icon: Icons.file_upload_outlined,
            label: l10n('导入备份'),
            hint: l10n('从 JSON 恢复（会覆盖现有数据）'),
            onTap: _import,
          ),
          _divider(),
          _entryTile(
            key: const ValueKey('settings-clear'),
            icon: Icons.delete_forever_outlined,
            label: l10n('清空数据'),
            hint: l10n('删掉这台设备上的全部记录'),
            onTap: _clear,
          ),
        ],
      ),
    );
  }

  Widget _buildAbout() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: Paper.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Paper.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n('盘后 · 交易情绪日记'),
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: Paper.ink,
            ),
          ),
          SizedBox(height: 6),
          Text(
            l10n('不行情、不推荐、不联网、不上传。\n所有数据只留在这台设备上，由系统备份托管。\nv0.1 全部功能免费。'),
            style: TextStyle(fontSize: 11.5, color: Paper.muted, height: 1.6),
          ),
        ],
      ),
    );
  }

  Widget _switchTile({
    required Key key,
    required String label,
    required String hint,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return GestureDetector(
      key: key,
      behavior: HitTestBehavior.opaque,
      onTap: () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(fontSize: 13.5, color: Paper.ink),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    hint,
                    style: const TextStyle(fontSize: 10.5, color: Paper.ink3),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: 42,
              height: 26,
              child: Switch(
                key: ValueKey('${key.toString()}-switch'),
                value: value,
                onChanged: onChanged,
                activeThumbColor: Paper.paper,
                activeTrackColor: Paper.green,
                inactiveThumbColor: Paper.paper,
                inactiveTrackColor: Paper.pill,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------ 交互

  String _languageHint(AppLanguage pref) =>
      '${_languageLabel(pref)} · ${l10n('切换后立即生效')}';

  String _languageLabel(AppLanguage pref) => switch (pref) {
    AppLanguage.system => l10n('跟随系统 · Follow System'),
    AppLanguage.zh => l10n('简体中文'),
    AppLanguage.en => 'English',
  };

  Future<void> _pickLanguage() async {
    final picked = await showModalBottomSheet<AppLanguage>(
      context: context,
      backgroundColor: Paper.sheet,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 14, 22, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Paper.outline,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                l10n('界面语言'),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Paper.ink,
                ),
              ),
              const SizedBox(height: 12),
              for (final option in AppLanguage.values)
                ListTile(
                  key: ValueKey('settings-language-${option.storageValue}'),
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    _languageLabel(option),
                    style: const TextStyle(fontSize: 14, color: Paper.ink),
                  ),
                  trailing: _settings.appLanguage == option
                      ? const Icon(Icons.check_rounded, color: Paper.ink)
                      : null,
                  onTap: () {
                    Navigator.of(sheetContext).pop(option);
                    if (option != _settings.appLanguage) {
                      _update(
                        _settings.copyWith(language: option.storageValue),
                      );
                    }
                  },
                ),
            ],
          ),
        ),
      ),
    );
    if (picked != null && mounted) setState(() {});
  }

  Future<void> _pickCloseTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _parseTime(_settings.closeReminderTime),
    );
    if (picked == null || !mounted) return;
    final text =
        '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
    await _update(_settings.copyWith(closeReminderTime: text));
  }

  TimeOfDay _parseTime(String text) {
    final parts = text.split(':');
    if (parts.length == 2) {
      final h = int.tryParse(parts[0]);
      final m = int.tryParse(parts[1]);
      if (h != null && m != null) return TimeOfDay(hour: h, minute: m);
    }
    return const TimeOfDay(hour: 15, minute: 0);
  }

  Future<void> _pickMarket() async {
    final picked = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        key: const ValueKey('settings-market-dialog'),
        backgroundColor: Paper.sheet,
        title: Text(l10n('默认市场'), style: TextStyle(fontSize: 15)),
        children: [
          for (final market in Markets.all)
            SimpleDialogOption(
              key: ValueKey('settings-market-$market'),
              onPressed: () => Navigator.of(ctx).pop(market),
              child: Text(
                l10n('{market} · 建议 {time}', {
                  'market': l10n(market),
                  'time': Markets.suggestedTime(market),
                }),
                style: const TextStyle(fontSize: 13),
              ),
            ),
        ],
      ),
    );
    if (picked == null || !mounted) return;
    await _update(_settings.copyWith(defaultMarket: picked));
  }

  Future<void> _export() async {
    final json = await widget.repository.exportJson();
    if (!mounted) return;
    await SharePlus.instance.share(
      ShareParams(text: json, subject: l10n('盘后备份')),
    );
    _toast(l10n('已导出 · 选择保存或分享'));
  }

  Future<void> _import() async {
    final controller = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        key: const ValueKey('settings-import-dialog'),
        backgroundColor: Paper.sheet,
        title: Text(l10n('导入备份'), style: TextStyle(fontSize: 16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n('粘贴之前导出的 JSON。导入会先清空现有数据，先确认你留了备份。'),
              style: TextStyle(fontSize: 12, color: Paper.muted, height: 1.5),
            ),
            const SizedBox(height: 10),
            TextField(
              key: const ValueKey('settings-import-text'),
              controller: controller,
              maxLines: 5,
              style: const TextStyle(fontSize: 11, fontFamily: 'Menlo'),
              decoration: InputDecoration(
                hintText: l10n('在这里粘贴 JSON…'),
                filled: true,
                fillColor: Paper.cardFace,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            key: const ValueKey('settings-import-cancel'),
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n('取消'), style: TextStyle(color: Paper.ink2)),
          ),
          TextButton(
            key: const ValueKey('settings-import-confirm'),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              l10n('导入'),
              style: TextStyle(color: Paper.green, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
    if (ok != true || controller.text.trim().isEmpty) return;
    try {
      final count = await widget.repository.importJson(controller.text.trim());
      if (!mounted) return;
      _toast(l10n('导入了 {count} 行 · 请重启 App 看全部数据', {'count': count}));
    } on FormatException catch (e) {
      if (!mounted) return;
      _toast(l10n('导入失败：{message}', {'message': e.message}));
    }
  }

  Future<void> _clear() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        key: const ValueKey('settings-clear-dialog'),
        backgroundColor: Paper.sheet,
        title: Text(l10n('清空全部数据？'), style: TextStyle(fontSize: 16)),
        content: Text(
          l10n('会删掉这台设备上的全部记录、复盘、决策日志与设置，删了就找不回来。\n建议先导出备份。'),
          style: TextStyle(fontSize: 12.5, color: Paper.muted, height: 1.6),
        ),
        actions: [
          TextButton(
            key: const ValueKey('settings-clear-cancel'),
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n('取消'), style: TextStyle(color: Paper.ink2)),
          ),
          TextButton(
            key: const ValueKey('settings-clear-confirm'),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              l10n('清空'),
              style: TextStyle(
                color: Color(0xFFC0553F),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await widget.repository.clearAll();
    if (!mounted) return;
    _toast(l10n('已清空 · 请重启 App'));
  }
}
