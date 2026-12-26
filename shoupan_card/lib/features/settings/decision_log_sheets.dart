import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/tokens.dart';
import 'decision_models.dart';
import '../../l10n/app_locale.dart';

/// 决策编辑弹层的返回：保存 entry / 了结 / 重新打开 / 删除
class DecisionEditorResult {
  const DecisionEditorResult({
    this.entry,
    this.close = false,
    this.reopen = false,
    this.delete = false,
  });

  final DecisionEntry? entry;
  final bool close;
  final bool reopen;
  final bool delete;
}

/// 关注池编辑弹层的返回
class WatchEditorResult {
  const WatchEditorResult({this.entry, this.delete = false});
  final WatchEntry? entry;
  final bool delete;
}

/// 新增 / 编辑一条决策日志。返回 null = 取消；否则带 entry（保存）或操作标志。
Future<DecisionEditorResult?> showDecisionEditor(
  BuildContext context, {
  DecisionEntry? entry,
}) {
  final editing = entry != null;
  return showModalBottomSheet<DecisionEditorResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0x99241F1A),
    builder: (_) => _DecisionEditorSheet(entry: entry, editing: editing),
  );
}

class _DecisionEditorSheet extends StatefulWidget {
  const _DecisionEditorSheet({this.entry, required this.editing});

  final DecisionEntry? entry;
  final bool editing;

  @override
  State<_DecisionEditorSheet> createState() => _DecisionEditorSheetState();
}

class _DecisionEditorSheetState extends State<_DecisionEditorSheet> {
  late final TextEditingController _code;
  late final TextEditingController _name;
  late final TextEditingController _thesis;
  late final TextEditingController _plan;
  late final TextEditingController _qty;
  late final TextEditingController _cost;
  late String _asset;
  late String _market;

  @override
  void initState() {
    super.initState();
    final e = widget.entry;
    _code = TextEditingController(text: e?.code ?? '');
    _name = TextEditingController(text: e?.name ?? '');
    _thesis = TextEditingController(text: e?.thesis ?? '');
    _plan = TextEditingController(text: e?.planSell ?? '');
    _qty = TextEditingController(text: e?.qty == null ? '' : _fmtNum(e!.qty!));
    _cost = TextEditingController(
      text: e?.cost == null ? '' : _fmtNum(e!.cost!),
    );
    _asset = e?.assetClass ?? l10n('股票');
    _market = e?.market ?? l10n('中国内地');
  }

  static String _fmtNum(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString();

  @override
  void dispose() {
    _code.dispose();
    _name.dispose();
    _thesis.dispose();
    _plan.dispose();
    _qty.dispose();
    _cost.dispose();
    super.dispose();
  }

  bool get _valid => _code.text.trim().isNotEmpty;

  void _save() {
    if (!_valid) return;
    HapticFeedback.mediumImpact();
    final base =
        widget.entry ??
        DecisionEntry(code: '', name: '', openedAt: DateTime.now());
    final saved = base.copyWith(
      code: _code.text.trim(),
      name: _name.text.trim().isEmpty ? _code.text.trim() : _name.text.trim(),
      thesis: _thesis.text.trim(),
      planSell: _plan.text.trim(),
      assetClass: _asset,
      market: _market,
      qty: double.tryParse(_qty.text.trim()),
      clearQty: _qty.text.trim().isEmpty,
      cost: double.tryParse(_cost.text.trim()),
      clearCost: _cost.text.trim().isEmpty,
    );
    Navigator.of(context).pop(DecisionEditorResult(entry: saved));
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Container(
      decoration: const BoxDecoration(
        color: Paper.sheet,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        boxShadow: [
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 40,
            offset: Offset(0, -12),
          ),
        ],
      ),
      padding: EdgeInsets.fromLTRB(22, 10, 22, bottom + 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFD8CFC0),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.editing ? l10n('改这一笔决策') : l10n('记一笔决策'),
                    style: AppText.serif(19, letterSpacing: 1),
                  ),
                ),
                GestureDetector(
                  key: const ValueKey('decision-editor-close'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.of(context).pop(),
                  child: const Padding(
                    padding: EdgeInsets.all(8),
                    child: Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: Paper.ink2,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _field(
              key: const ValueKey('decision-editor-code'),
              controller: _code,
              label: l10n('代码 *'),
              hint: l10n('如 600519 / BTC'),
              mono: true,
            ),
            const SizedBox(height: 10),
            _field(
              key: const ValueKey('decision-editor-name'),
              controller: _name,
              label: l10n('名称'),
              hint: l10n('选填，如 贵州茅台'),
            ),
            const SizedBox(height: 12),
            _sectionLabel(l10n('资产类别')),
            const SizedBox(height: 8),
            Wrap(
              spacing: 7,
              runSpacing: 7,
              children: [
                for (final label in AssetClass.names)
                  _choiceChip(
                    key: ValueKey('decision-editor-asset-$label'),
                    label: label,
                    color: AssetClass.fromName(label).color,
                    selected: _asset == label,
                    onTap: () => setState(() => _asset = label),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            _sectionLabel(l10n('市场')),
            const SizedBox(height: 8),
            Wrap(
              spacing: 7,
              runSpacing: 7,
              children: [
                for (final label in Markets.all)
                  _choiceChip(
                    key: ValueKey('decision-editor-market-$label'),
                    label: label,
                    color: Paper.ink,
                    selected: _market == label,
                    onTap: () => setState(() => _market = label),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            _field(
              key: const ValueKey('decision-editor-thesis'),
              controller: _thesis,
              label: l10n('为什么买'),
              hint: l10n('一句话逻辑，选填'),
              maxLines: 2,
            ),
            const SizedBox(height: 10),
            _field(
              key: const ValueKey('decision-editor-plan'),
              controller: _plan,
              label: l10n('打算怎么卖'),
              hint: l10n('条件 / 止损位 / 目标位，选填'),
              maxLines: 2,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _field(
                    key: const ValueKey('decision-editor-qty'),
                    controller: _qty,
                    label: l10n('数量（选填）'),
                    hint: l10n('只作备注'),
                    numeric: true,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _field(
                    key: const ValueKey('decision-editor-cost'),
                    controller: _cost,
                    label: l10n('成本（选填）'),
                    hint: l10n('只作备注'),
                    numeric: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            if (widget.editing) ...[
              Row(
                children: [
                  if (!widget.entry!.isClosed)
                    Expanded(
                      child: _actionButton(
                        key: const ValueKey('decision-editor-close-action'),
                        label: l10n('了结'),
                        color: Paper.amber,
                        onTap: () => Navigator.of(
                          context,
                        ).pop(const DecisionEditorResult(close: true)),
                      ),
                    )
                  else
                    Expanded(
                      child: _actionButton(
                        key: const ValueKey('decision-editor-reopen'),
                        label: l10n('重新打开'),
                        color: Paper.green,
                        onTap: () => Navigator.of(
                          context,
                        ).pop(const DecisionEditorResult(reopen: true)),
                      ),
                    ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _actionButton(
                      key: const ValueKey('decision-editor-delete'),
                      label: l10n('删除'),
                      color: const Color(0xFFC0553F),
                      onTap: () => Navigator.of(
                        context,
                      ).pop(const DecisionEditorResult(delete: true)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
            SizedBox(
              height: 48,
              child: ElevatedButton(
                key: const ValueKey('decision-editor-save'),
                onPressed: _valid ? _save : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Paper.dark,
                  foregroundColor: Paper.paper,
                  disabledBackgroundColor: Paper.pill,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  l10n('保存'),
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String label) => Text(
    label,
    style: const TextStyle(fontSize: 11, color: Paper.ink3, letterSpacing: .5),
  );

  Widget _choiceChip({
    required Key key,
    required String label,
    required Color color,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      key: key,
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? color : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: selected ? color : Paper.outline),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            color: selected ? Paper.paper : Paper.sub,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }

  Widget _field({
    required Key key,
    required TextEditingController controller,
    required String label,
    required String hint,
    bool mono = false,
    bool numeric = false,
    int maxLines = 1,
  }) {
    return TextField(
      key: key,
      controller: controller,
      maxLines: maxLines,
      keyboardType: numeric
          ? const TextInputType.numberWithOptions(decimal: true)
          : TextInputType.text,
      inputFormatters: numeric
          ? [FilteringTextInputFormatter.allow(RegExp(r'[0-9.\-]'))]
          : null,
      style: mono
          ? AppText.mono(14, weight: FontWeight.w600)
          : const TextStyle(fontSize: 14, color: Paper.ink),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: const TextStyle(fontSize: 12, color: Paper.ink2),
        hintStyle: const TextStyle(fontSize: 12, color: Paper.ink3),
        filled: true,
        fillColor: Paper.cardFace,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _actionButton({
    required Key key,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      key: key,
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 42,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color.withValues(alpha: .14),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: .4)),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------ 关注池编辑

Future<WatchEditorResult?> showWatchEditor(
  BuildContext context, {
  WatchEntry? entry,
}) {
  final editing = entry != null;
  return showModalBottomSheet<WatchEditorResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0x99241F1A),
    builder: (_) => _WatchEditorSheet(entry: entry, editing: editing),
  );
}

class _WatchEditorSheet extends StatefulWidget {
  const _WatchEditorSheet({this.entry, required this.editing});
  final WatchEntry? entry;
  final bool editing;

  @override
  State<_WatchEditorSheet> createState() => _WatchEditorSheetState();
}

class _WatchEditorSheetState extends State<_WatchEditorSheet> {
  late final TextEditingController _code = TextEditingController(
    text: widget.entry?.code ?? '',
  );
  late final TextEditingController _name = TextEditingController(
    text: widget.entry?.name ?? '',
  );
  late final TextEditingController _thesis = TextEditingController(
    text: widget.entry?.thesis ?? '',
  );

  @override
  void dispose() {
    _code.dispose();
    _name.dispose();
    _thesis.dispose();
    super.dispose();
  }

  bool get _valid => _code.text.trim().isNotEmpty;

  void _save() {
    if (!_valid) return;
    HapticFeedback.mediumImpact();
    final base = widget.entry ?? const WatchEntry(code: '', name: '');
    Navigator.of(context).pop(
      WatchEditorResult(
        entry: base.copyWith(
          code: _code.text.trim(),
          name: _name.text.trim().isEmpty
              ? _code.text.trim()
              : _name.text.trim(),
          thesis: _thesis.text.trim(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Container(
      decoration: const BoxDecoration(
        color: Paper.sheet,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        boxShadow: [
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 40,
            offset: Offset(0, -12),
          ),
        ],
      ),
      padding: EdgeInsets.fromLTRB(22, 10, 22, bottom + 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFD8CFC0),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              widget.editing ? l10n('改这个关注') : l10n('加一个关注'),
              style: AppText.serif(19, letterSpacing: 1),
            ),
            const SizedBox(height: 16),
            _field(
              key: const ValueKey('decision-watch-editor-code'),
              controller: _code,
              label: l10n('代码 *'),
              hint: l10n('如 000858'),
              mono: true,
            ),
            const SizedBox(height: 10),
            _field(
              key: const ValueKey('decision-watch-editor-name'),
              controller: _name,
              label: l10n('名称'),
              hint: l10n('选填'),
            ),
            const SizedBox(height: 10),
            _field(
              key: const ValueKey('decision-watch-editor-thesis'),
              controller: _thesis,
              label: l10n('一句话逻辑'),
              hint: l10n('为什么关注它，选填'),
              maxLines: 2,
            ),
            const SizedBox(height: 18),
            if (widget.editing) ...[
              SizedBox(
                height: 42,
                child: _actionButton(
                  key: const ValueKey('decision-watch-editor-delete'),
                  label: l10n('从关注池移除'),
                  color: const Color(0xFFC0553F),
                  onTap: () => Navigator.of(
                    context,
                  ).pop(const WatchEditorResult(delete: true)),
                ),
              ),
              const SizedBox(height: 12),
            ],
            SizedBox(
              height: 48,
              child: ElevatedButton(
                key: const ValueKey('decision-watch-editor-save'),
                onPressed: _valid ? _save : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Paper.dark,
                  foregroundColor: Paper.paper,
                  disabledBackgroundColor: Paper.pill,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  l10n('保存'),
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field({
    required Key key,
    required TextEditingController controller,
    required String label,
    required String hint,
    bool mono = false,
    int maxLines = 1,
  }) {
    return TextField(
      key: key,
      controller: controller,
      maxLines: maxLines,
      style: mono
          ? AppText.mono(14, weight: FontWeight.w600)
          : const TextStyle(fontSize: 14, color: Paper.ink),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: const TextStyle(fontSize: 12, color: Paper.ink2),
        hintStyle: const TextStyle(fontSize: 12, color: Paper.ink3),
        filled: true,
        fillColor: Paper.cardFace,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _actionButton({
    required Key key,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      key: key,
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color.withValues(alpha: .14),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: .4)),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------ 了结 / 删除确认

/// 了结时补一句「为什么卖、什么感觉」。返回文字（可空串），取消返回 null。
Future<String?> askCloseDialog(
  BuildContext context, {
  required DecisionEntry entry,
}) {
  final controller = TextEditingController();
  return showDialog<String>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      key: const ValueKey('decision-close-dialog'),
      backgroundColor: Paper.sheet,
      title: Text(
        l10n('了结「{code}」', {'code': entry.code}),
        style: AppText.serif(17, letterSpacing: .5),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n('为什么卖、什么感觉？'),
            style: TextStyle(fontSize: 12, color: Paper.muted),
          ),
          const SizedBox(height: 10),
          TextField(
            key: const ValueKey('decision-close-note'),
            controller: controller,
            maxLines: 3,
            autofocus: true,
            style: const TextStyle(fontSize: 13, color: Paper.ink),
            decoration: InputDecoration(
              hintText: l10n('选填，一句话就好'),
              hintStyle: const TextStyle(fontSize: 12, color: Paper.ink3),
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
          key: const ValueKey('decision-close-cancel'),
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: Text(
            l10n('取消'),
            style: TextStyle(color: Paper.ink2),
          ),
        ),
        TextButton(
          key: const ValueKey('decision-close-confirm'),
          onPressed: () =>
              Navigator.of(dialogContext).pop(controller.text.trim()),
          child: Text(
            l10n('了结'),
            style: TextStyle(color: Paper.amber, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );
}

Future<bool?> confirmDecisionDelete(
  BuildContext context, {
  required DecisionEntry entry,
}) {
  return showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      key: const ValueKey('decision-delete-dialog'),
      backgroundColor: Paper.sheet,
      title: Text(l10n('删掉「{code}」？', {'code': entry.code}), style: AppText.serif(17)),
      content: Text(
        l10n('这条决策会从本机删除，删了就找不回来了。'),
        style: TextStyle(fontSize: 12.5, color: Paper.muted, height: 1.5),
      ),
      actions: [
        TextButton(
          key: const ValueKey('decision-delete-cancel'),
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(
            l10n('取消'),
            style: TextStyle(color: Paper.ink2),
          ),
        ),
        TextButton(
          key: const ValueKey('decision-delete-confirm'),
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(
            l10n('删除'),
            style: TextStyle(
              color: Color(0xFFC0553F),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
}

Future<bool?> confirmWatchDelete(
  BuildContext context, {
  required WatchEntry entry,
}) {
  return showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      key: const ValueKey('decision-watch-delete-dialog'),
      backgroundColor: Paper.sheet,
      title: Text(l10n('移除「{code}」？', {'code': entry.code}), style: AppText.serif(17)),
      content: Text(
        l10n('只从关注池移除，不删盘中记录。'),
        style: TextStyle(fontSize: 12.5, color: Paper.muted, height: 1.5),
      ),
      actions: [
        TextButton(
          key: const ValueKey('decision-watch-delete-cancel'),
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(
            l10n('取消'),
            style: TextStyle(color: Paper.ink2),
          ),
        ),
        TextButton(
          key: const ValueKey('decision-watch-delete-confirm'),
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(
            l10n('移除'),
            style: TextStyle(
              color: Color(0xFFC0553F),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
}
