import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/journal_repository.dart';
import '../../theme/tokens.dart';
import '../../utils/dates.dart';
import 'decision_log_sheets.dart';
import 'decision_models.dart';
import '../../l10n/app_locale.dart';

/// 打开「决策日志」全屏页。返回是否有增删改（供调用方刷新）。
Future<bool> showDecisionLogPage(
  BuildContext context, {
  required JournalRepository repository,
  List<DecisionEntry>? initialDecisions,
  List<WatchEntry>? initialWatches,
  String? initialAssetFilter,
}) async {
  final changed = await Navigator.of(context).push<bool>(
    MaterialPageRoute(
      builder: (_) => DecisionLogPage(
        repository: repository,
        initialDecisions: initialDecisions,
        initialWatches: initialWatches,
        initialAssetFilter: initialAssetFilter,
      ),
    ),
  );
  return changed ?? false;
}

/// 决策日志：只记为什么买 / 打算怎么卖 / 状态 / 了结补一句，不做盈亏与行情。
/// 两个视图：决策（持有中 / 已了结）+ 关注池。
class DecisionLogPage extends StatefulWidget {
  const DecisionLogPage({
    super.key,
    required this.repository,
    this.initialDecisions,
    this.initialWatches,
    this.initialAssetFilter,
  });

  final JournalRepository repository;
  final List<DecisionEntry>? initialDecisions;
  final List<WatchEntry>? initialWatches;
  final String? initialAssetFilter;

  @override
  State<DecisionLogPage> createState() => _DecisionLogPageState();
}

enum _DecisionView { decisions, watch }

class _DecisionLogPageState extends State<DecisionLogPage> {
  late List<DecisionEntry> _decisions;
  late List<WatchEntry> _watches;
  late String _assetFilter;
  _DecisionView _view = _DecisionView.decisions;
  bool _loading = false;
  bool _changed = false;

  @override
  void initState() {
    super.initState();
    _decisions = widget.initialDecisions ?? const [];
    _watches = widget.initialWatches ?? const [];
    _assetFilter = widget.initialAssetFilter ?? l10n('全部');
    if (widget.initialDecisions == null || widget.initialWatches == null) {
      _reload();
    }
  }

  Future<void> _reload() async {
    setState(() => _loading = true);
    final decisions = await widget.repository.loadDecisions();
    final watches = await widget.repository.loadWatches();
    if (!mounted) return;
    setState(() {
      _decisions = decisions;
      _watches = watches;
      _loading = false;
    });
  }

  List<DecisionEntry> get _filtered {
    if (_assetFilter == l10n('全部')) return _decisions;
    return [
      for (final d in _decisions)
        if (d.assetClass == _assetFilter) d,
    ];
  }

  List<DecisionEntry> get _open => [
    for (final d in _filtered)
      if (!d.isClosed) d,
  ];

  List<DecisionEntry> get _closed => [
    for (final d in _filtered)
      if (d.isClosed) d,
  ];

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

  void _close() {
    Navigator.of(context).pop(_changed);
  }

  void _markChanged() {
    setState(() => _changed = true);
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      key: const ValueKey('decision-log-page'),
      backgroundColor: Paper.paper,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeader(),
            _buildViewSwitch(),
            Expanded(
              child: _loading
                  ? const Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Paper.muted,
                      ),
                    )
                  : _view == _DecisionView.watch
                  ? _buildWatchList(bottom)
                  : _buildDecisionList(bottom),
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
              key: const ValueKey('decision-back'),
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
                  l10n('决策日志'),
                  style: AppText.serif(21, letterSpacing: 1.5, height: 1.15),
                ),
                const SizedBox(height: 3),
                Text(
                  l10n('{open} 笔持有中 · {closed} 笔已了结', {'open': _open.length, 'closed': _closed.length}),
                  key: const ValueKey('decision-subtitle'),
                  style: const TextStyle(fontSize: 11, color: Paper.ink3),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildViewSwitch() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 4, 22, 6),
      child: Container(
        height: 38,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: const Color(0xFFEBE3D4),
          borderRadius: BorderRadius.circular(19),
        ),
        child: Row(
          children: [
            Expanded(
              child: _seg(
                key: const ValueKey('decision-view-decisions'),
                label: l10n('决策'),
                selected: _view == _DecisionView.decisions,
                onTap: () => setState(() => _view = _DecisionView.decisions),
              ),
            ),
            Expanded(
              child: _seg(
                key: const ValueKey('decision-view-watch'),
                label: l10n('关注池'),
                selected: _view == _DecisionView.watch,
                onTap: () => setState(() => _view = _DecisionView.watch),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _seg({
    required Key key,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      key: key,
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? Paper.dark : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            height: 1.2,
            fontWeight: FontWeight.w600,
            color: selected ? Paper.paper : Paper.sub,
          ),
        ),
      ),
    );
  }

  Widget _buildDecisionList(double bottom) {
    return ListView(
      key: const ValueKey('decision-list'),
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      padding: EdgeInsets.fromLTRB(22, 6, 22, bottom + 96),
      children: [
        _buildIntro(),
        const SizedBox(height: 16),
        _buildAssetChips(),
        const SizedBox(height: 18),
        _buildAddDecisionButton(),
        const SizedBox(height: 22),
        _buildDecisionSection(
          l10n('持有中'),
          _open,
          keyPrefix: 'decision-open',
        ),
        const SizedBox(height: 22),
        _buildDecisionSection(
          l10n('已了结'),
          _closed,
          keyPrefix: 'decision-closed',
        ),
      ],
    );
  }

  Widget _buildIntro() {
    return Text(
      l10n('只记为什么买、打算怎么卖、后来怎么想。\n不看行情、不算盈亏——这是决策的记录，不是账户。'),
      style: TextStyle(fontSize: 12, height: 1.6, color: Paper.muted),
    );
  }

  Widget _buildAssetChips() {
    final chips = <String>[l10n('全部'), ...AssetClass.names];
    return SizedBox(
      key: const ValueKey('decision-asset-chips'),
      height: 34,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: chips.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final label = chips[i];
          final selected = _assetFilter == label;
          final color = label == l10n('全部')
              ? Paper.ink
              : AssetClass.fromName(label).color;
          return GestureDetector(
            key: ValueKey('decision-asset-$i'),
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _assetFilter = label),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
              decoration: BoxDecoration(
                color: selected ? color : Colors.transparent,
                borderRadius: BorderRadius.circular(17),
                border: Border.all(
                  color: selected ? color : Paper.outline,
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selected ? Paper.paper : color,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                      color: selected ? Paper.paper : Paper.sub,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildAddDecisionButton() {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton.icon(
        key: const ValueKey('decision-add'),
        onPressed: _addDecision,
        icon: const Icon(Icons.add_rounded, size: 18),
        label: Text(l10n('记一笔决策')),
        style: ElevatedButton.styleFrom(
          backgroundColor: Paper.dark,
          foregroundColor: Paper.paper,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _buildDecisionSection(
    String title,
    List<DecisionEntry> entries, {
    required String keyPrefix,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              title,
              style: AppText.serif(15, color: Paper.ink, letterSpacing: 1),
            ),
            const SizedBox(width: 8),
            Text(
              '${entries.length}',
              style: const TextStyle(fontSize: 11, color: Paper.ink3),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (entries.isEmpty)
          Container(
            key: ValueKey('$keyPrefix-empty'),
            padding: const EdgeInsets.symmetric(vertical: 22),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border.all(color: Paper.outline),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              title == l10n('持有中')
                  ? l10n('还没有持有中的决策')
                  : l10n('还没有了结的决策'),
              style: const TextStyle(fontSize: 12, color: Paper.ink3),
            ),
          )
        else
          for (final entry in entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _DecisionCard(
                key: ValueKey('$keyPrefix-${entry.id ?? entry.code}'),
                entry: entry,
                onTap: () => _editDecision(entry),
              ),
            ),
      ],
    );
  }

  Widget _buildWatchList(double bottom) {
    return ListView(
      key: const ValueKey('decision-watch-list'),
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      padding: EdgeInsets.fromLTRB(22, 6, 22, bottom + 96),
      children: [
        Text(
          l10n('关注池：只存代码 + 一句话逻辑，盘中记录时可关联。\n不拉行情、不提醒涨跌。'),
          style: TextStyle(fontSize: 12, height: 1.6, color: Paper.muted),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton.icon(
            key: const ValueKey('decision-watch-add'),
            onPressed: _addWatch,
            icon: const Icon(Icons.add_rounded, size: 18),
            label: Text(l10n('加一个关注')),
            style: ElevatedButton.styleFrom(
              backgroundColor: Paper.dark,
              foregroundColor: Paper.paper,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              textStyle: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        const SizedBox(height: 22),
        if (_watches.isEmpty)
          Container(
            key: const ValueKey('decision-watch-empty'),
            padding: const EdgeInsets.symmetric(vertical: 26),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border.all(color: Paper.outline),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              l10n('关注池是空的'),
              style: TextStyle(fontSize: 12, color: Paper.ink3),
            ),
          )
        else
          for (final w in _watches)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _WatchCard(
                key: ValueKey('decision-watch-${w.id ?? w.code}'),
                entry: w,
                onTap: () => _editWatch(w),
              ),
            ),
      ],
    );
  }

  // ------------------------------------------------------------ 交互

  Future<void> _addDecision() async {
    final result = await showDecisionEditor(context);
    if (result == null || result.entry == null || !mounted) return;
    final entry = result.entry!;
    await widget.repository.addDecision(entry);
    HapticFeedback.mediumImpact();
    _markChanged();
    await _reload();
    _toast(l10n('记下了「{code}」的决策', {'code': entry.code}));
  }

  Future<void> _editDecision(DecisionEntry entry) async {
    final result = await showDecisionEditor(context, entry: entry);
    if (result == null || !mounted) return;
    if (result.close) {
      final note = await askCloseDialog(context, entry: entry);
      if (note == null || !mounted) return;
      await widget.repository.setDecisionStatus(
        entry.id!,
        DecisionStatus.closed,
        closedAt: DateTime.now(),
        closeNote: note,
      );
      _toast(l10n('已了结「{code}」', {'code': entry.code}));
    } else if (result.reopen) {
      await widget.repository.setDecisionStatus(entry.id!, DecisionStatus.open);
      _toast(l10n('重新打开「{code}」', {'code': entry.code}));
    } else if (result.delete) {
      final confirm = await confirmDecisionDelete(context, entry: entry);
      if (confirm != true || !mounted) return;
      await widget.repository.deleteDecision(entry.id!);
      _toast(l10n('删掉了「{code}」', {'code': entry.code}));
    } else if (result.entry != null) {
      await widget.repository.updateDecision(result.entry!);
      _toast(l10n('已更新「{code}」', {'code': entry.code}));
    } else {
      return;
    }
    HapticFeedback.mediumImpact();
    _markChanged();
    await _reload();
  }

  Future<void> _addWatch() async {
    final result = await showWatchEditor(context);
    if (result == null || result.entry == null || !mounted) return;
    final entry = result.entry!;
    await widget.repository.addWatch(entry);
    HapticFeedback.mediumImpact();
    _markChanged();
    await _reload();
    _toast(l10n('加了关注「{code}」', {'code': entry.code}));
  }

  Future<void> _editWatch(WatchEntry entry) async {
    final result = await showWatchEditor(context, entry: entry);
    if (result == null || !mounted) return;
    if (result.delete) {
      final confirm = await confirmWatchDelete(context, entry: entry);
      if (confirm != true || !mounted) return;
      await widget.repository.deleteWatch(entry.id!);
      _toast(l10n('从关注池移除「{code}」', {'code': entry.code}));
    } else if (result.entry != null) {
      await widget.repository.updateWatch(result.entry!);
      _toast(l10n('已更新「{code}」', {'code': entry.code}));
    } else {
      return;
    }
    HapticFeedback.mediumImpact();
    _markChanged();
    await _reload();
  }
}

// ------------------------------------------------------------ 卡片

class _DecisionCard extends StatelessWidget {
  const _DecisionCard({super.key, required this.entry, required this.onTap});

  final DecisionEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final asset = AssetClass.fromName(entry.assetClass);
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        decoration: BoxDecoration(
          color: Paper.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Paper.outline),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${entry.code} · ${entry.name}',
                    key: ValueKey('decision-card-title-${entry.id}'),
                    style: AppText.mono(14, weight: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: asset.color.withValues(alpha: .16),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    asset.label,
                    key: ValueKey('decision-card-asset-${entry.id}'),
                    style: TextStyle(
                      fontSize: 10,
                      color: asset.color,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _line(l10n('为什么买'), entry.thesis),
            const SizedBox(height: 4),
            _line(l10n('打算怎么卖'), entry.planSell),
            if (entry.isClosed && entry.closeNote != null) ...[
              const SizedBox(height: 4),
              _line(l10n('为什么卖 · 什么感觉'), entry.closeNote!),
            ],
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(
                  entry.isClosed
                      ? Icons.check_circle_outline_rounded
                      : Icons.radio_button_unchecked_rounded,
                  size: 13,
                  color: entry.isClosed ? Paper.muted : Paper.green,
                ),
                const SizedBox(width: 5),
                Text(
                  entry.isClosed ? l10n('已了结') : l10n('持有中'),
                  style: TextStyle(
                    fontSize: 10.5,
                    color: entry.isClosed ? Paper.muted : Paper.green,
                  ),
                ),
                const Spacer(),
                Text(
                  l10n('开于 {date}', {'date': dateKey(entry.openedAt)}),
                  style: const TextStyle(fontSize: 10, color: Paper.ink3),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _line(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 76,
          child: Text(
            label,
            style: const TextStyle(fontSize: 11, color: Paper.ink3),
          ),
        ),
        Expanded(
          child: Text(
            value.isEmpty ? '—' : value,
            style: const TextStyle(fontSize: 12, color: Paper.sub, height: 1.4),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _WatchCard extends StatelessWidget {
  const _WatchCard({super.key, required this.entry, required this.onTap});

  final WatchEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 13, 16, 13),
        decoration: BoxDecoration(
          color: Paper.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Paper.outline),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${entry.code} · ${entry.name}',
              style: AppText.mono(13.5, weight: FontWeight.w600),
            ),
            const SizedBox(height: 5),
            Text(
              entry.thesis.isEmpty ? l10n('还没写逻辑') : entry.thesis,
              style: const TextStyle(
                fontSize: 12,
                color: Paper.sub,
                height: 1.4,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

// 编辑弹层与结果类见 decision_log_sheets.dart
