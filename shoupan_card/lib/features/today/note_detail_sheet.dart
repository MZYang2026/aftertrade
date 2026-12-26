import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/pattern_assets.dart';
import '../../theme/tokens.dart';
import '../review/review_widgets.dart';
import 'record_sheet_widgets.dart';
import 'today_models.dart';
import '../../l10n/app_locale.dart';

/// 「这一笔」详情弹层交回的结果
sealed class NoteDetailResult {
  const NoteDetailResult();
}

/// 保存了修改（文字 / 情绪 / 标签 / 类型，或事后补答 / 修改「真的下单了吗？」）
class NoteDetailSaved extends NoteDetailResult {
  const NoteDetailSaved(this.note);

  final TodayNote note;
}

/// 删掉了这一笔（手痒后「真的下单了吗？」的回答存在同一行上，随记录一起删）
class NoteDetailDeleted extends NoteDetailResult {
  const NoteDetailDeleted();
}

/// 打开「这一笔」详情弹层：点时间线里的一条记录进入。
///
/// 返回 [NoteDetailSaved] 或 [NoteDetailDeleted]；点 × / 下滑关闭返回 null（不改不删）。
Future<NoteDetailResult?> showNoteDetailSheet(
  BuildContext context, {
  required TodayNote note,
  List<String> recentTickers = const [],
}) {
  return showModalBottomSheet<NoteDetailResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0x99241F1A),
    builder: (_) => NoteDetailSheet(
      note: note,
      recentTickers: recentTickers,
    ),
  );
}

/// 删除前的确认弹窗：说明「手痒的回答也会一起删掉」；确认返回 true
Future<bool> confirmDeleteNote(BuildContext context) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: Paper.card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      title: Text(
        l10n('删除这一笔？'),
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          letterSpacing: .5,
          color: Paper.ink,
        ),
      ),
      content: Text(
        l10n('删掉就找不回来了。手痒后「真的下单了吗？」的回答，也会跟着这条记录一起删掉。'),
        style: TextStyle(fontSize: 13, height: 1.55, color: Paper.muted),
      ),
      actions: [
        TextButton(
          key: const ValueKey('detail-delete-cancel'),
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(
            l10n('取消'),
            style: TextStyle(fontSize: 13.5, color: Paper.muted),
          ),
        ),
        TextButton(
          key: const ValueKey('detail-delete-confirm'),
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(
            l10n('删除'),
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: Color(0xFFA5352C),
            ),
          ),
        ),
      ],
    ),
  );
  return ok ?? false;
}

/// 「这一笔」详情弹层正文：类型 / 真的下单了吗？/ 此刻的情绪 / 一句话 / 标签，
/// 底部「保存修改」与「删除这一笔」。
class NoteDetailSheet extends StatefulWidget {
  const NoteDetailSheet({
    super.key,
    required this.note,
    this.recentTickers = const [],
  });

  final TodayNote note;

  /// 最近用过的标的（改关联时给候选）
  final List<String> recentTickers;

  @override
  State<NoteDetailSheet> createState() => _NoteDetailSheetState();
}

class _NoteDetailSheetState extends State<NoteDetailSheet> {
  late NoteKind _kind = widget.note.kind;

  /// 「真的下单了吗？」的回答（只有手痒记录才有；再点一下取消）
  late bool? _acted = widget.note.acted;
  late MoodPattern? _mood = widget.note.mood;
  late final TextEditingController _textCtrl =
      TextEditingController(text: widget.note.text);
  late final TextEditingController _tickerCtrl =
      TextEditingController(text: widget.note.ticker ?? '');
  late final Set<String> _selected = {...widget.note.tags};
  late final List<String> _customTags = [
    for (final tag in widget.note.tags)
      if (!RecordTags.preset.contains(tag)) tag,
  ];

  @override
  void dispose() {
    _textCtrl.dispose();
    _tickerCtrl.dispose();
    super.dispose();
  }

  void _pickKind(NoteKind kind) {
    if (_kind == kind) return;
    HapticFeedback.selectionClick();
    setState(() {
      _kind = kind;
      // 不是手痒就没有「真的下单了吗？」：改成念头 / 做了 / 忍住时把回答清掉
      if (kind != NoteKind.urge) _acted = null;
    });
  }

  void _toggleActed(bool value) {
    HapticFeedback.selectionClick();
    setState(() => _acted = _acted == value ? null : value);
  }

  void _toggleTag(String tag) {
    HapticFeedback.selectionClick();
    setState(() {
      if (!_selected.remove(tag)) _selected.add(tag);
    });
  }

  Future<void> _addCustomTag() async {
    final tag = await askCustomTagDialog(context, keyPrefix: 'detail-tag');
    if (tag == null || tag.isEmpty || !mounted) return;
    final clean = tag.length > 6 ? tag.substring(0, 6) : tag;
    HapticFeedback.selectionClick();
    setState(() {
      if (!RecordTags.preset.contains(clean) && !_customTags.contains(clean)) {
        _customTags.add(clean);
      }
      _selected.add(clean);
    });
  }

  List<String> _tagsInOrder() => [
        for (final tag in RecordTags.preset)
          if (_selected.contains(tag)) tag,
        for (final tag in _customTags)
          if (_selected.contains(tag)) tag,
      ];

  void _save() {
    FocusManager.instance.primaryFocus?.unfocus();
    HapticFeedback.mediumImpact();
    final ticker = _tickerCtrl.text.trim();
    final updated = TodayNote(
      time: widget.note.time,
      kind: _kind,
      text: _textCtrl.text.trim(),
      mood: _mood,
      tags: _tagsInOrder(),
      acted: _kind == NoteKind.urge ? _acted : null,
      ticker: ticker.isEmpty ? null : ticker,
    );
    Navigator.of(context).pop(NoteDetailSaved(updated));
  }

  Future<void> _delete() async {
    final ok = await confirmDeleteNote(context);
    if (!ok || !mounted) return;
    FocusManager.instance.primaryFocus?.unfocus();
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop(const NoteDetailDeleted());
  }

  @override
  Widget build(BuildContext context) {
    return RecordSheetShell(
      title: l10n('这一笔'),
      subtitle: Text(
        widget.note.time,
        style: AppText.mono(11.5, color: Paper.ink3),
      ),
      closeKey: const ValueKey('note-detail-close'),
      onClose: () => Navigator.of(context).pop(),
      scrollKey: const ValueKey('note-detail-sheet'),
      children: [
        Row(
          children: [
            for (var i = 0; i < NoteKind.values.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: RecordKindChip(
                  kind: NoteKind.values[i],
                  selected: _kind == NoteKind.values[i],
                  onTap: () => _pickKind(NoteKind.values[i]),
                  keyPrefix: 'detail',
                ),
              ),
            ],
          ],
        ),
        if (_kind == NoteKind.urge) ...[
          RecordSectionLabel(l10n('真的下单了吗？'), hint: l10n('选填 · 再点一下取消')),
          const SizedBox(height: 6),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _ActedCard(
                    key: const ValueKey('detail-acted-no'),
                    label: l10n('没有，忍住了'),
                    hint: l10n('只是手痒，没动手'),
                    background: const Color(0xFFDCE8E0),
                    foreground: const Color(0xFF3C7055),
                    selected: _acted == false,
                    onTap: () => _toggleActed(false),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _ActedCard(
                    key: const ValueKey('detail-acted-yes'),
                    label: l10n('下单了'),
                    hint: l10n('手痒没忍住，动手了'),
                    background: const Color(0xFFF1E1BE),
                    foreground: const Color(0xFF7A5A18),
                    selected: _acted == true,
                    onTap: () => _toggleActed(true),
                  ),
                ),
              ],
            ),
          ),
        ],
        RecordSectionLabel(l10n('此刻的情绪'), hint: l10n('选填 · 再点一下取消')),
        const SizedBox(height: 4),
        MoodSelector(
          selected: _mood,
          onSelected: (mood) {
            setState(() => _mood = _mood == mood ? null : mood);
          },
        ),
        RecordSectionLabel(l10n('一句话'), hint: l10n('选填')),
        const SizedBox(height: 4),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFFFFDF8),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0x1A241F1A)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: TextField(
            key: const ValueKey('detail-text'),
            controller: _textCtrl,
            maxLines: 1,
            maxLength: 60,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _save(),
            style: const TextStyle(
              fontSize: 14.5,
              letterSpacing: .3,
              color: Paper.ink,
            ),
            decoration: InputDecoration(
              hintText: l10n('没写也行 · 现在补一句'),
              hintStyle: TextStyle(
                fontSize: 14,
                color: Paper.ink3,
                letterSpacing: .2,
              ),
              border: InputBorder.none,
              isDense: true,
              counterText: '',
              contentPadding: EdgeInsets.symmetric(vertical: 13),
            ),
          ),
        ),
        RecordSectionLabel(l10n('关联标的'), hint: l10n('选填 · 不拉行情')),
        const SizedBox(height: 4),
        RecordTickerField(
          key: const ValueKey('detail-ticker-field'),
          controller: _tickerCtrl,
          recent: widget.recentTickers,
          keyPrefix: 'detail',
          onChanged: () => setState(() {}),
        ),
        RecordSectionLabel(l10n('贴个标签'), hint: l10n('选填 · 可多选')),
        const SizedBox(height: 4),
        Wrap(
          spacing: 7,
          runSpacing: 7,
          children: [
            for (final tag in RecordTags.preset)
              RecordTagChip(
                key: ValueKey('detail-tag-$tag'),
                label: tag,
                selected: _selected.contains(tag),
                onTap: () => _toggleTag(tag),
              ),
            for (final tag in _customTags)
              RecordTagChip(
                key: ValueKey('detail-tag-$tag'),
                label: tag,
                selected: _selected.contains(tag),
                onTap: () => _toggleTag(tag),
              ),
            RecordTagChip(
              key: const ValueKey('detail-tag-add'),
              label: '',
              icon: Icons.add_rounded,
              selected: false,
              onTap: _addCustomTag,
            ),
          ],
        ),
        const SizedBox(height: 20),
        RecordSheetCta(
          key: const ValueKey('detail-save'),
          label: l10n('保存修改'),
          onTap: _save,
        ),
        const SizedBox(height: 4),
        Semantics(
          button: true,
          label: l10n('删除这一笔'),
          child: GestureDetector(
            key: const ValueKey('detail-delete'),
            behavior: HitTestBehavior.opaque,
            onTap: _delete,
            child: Container(
              constraints: const BoxConstraints(minHeight: 44),
              alignment: Alignment.center,
              child: Text(
                l10n('删除这一笔'),
                style: TextStyle(
                  fontSize: 13,
                  letterSpacing: 1,
                  color: Color(0xFFA5352C),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// 「真的下单了吗？」的两个可选卡：没有，忍住了 / 下单了
class _ActedCard extends StatelessWidget {
  const _ActedCard({
    super.key,
    required this.label,
    required this.hint,
    required this.background,
    required this.foreground,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String hint;
  final Color background;
  final Color foreground;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: l10n('真的下单了吗 {label}', {'label': label}),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          constraints: const BoxConstraints(minHeight: 60),
          padding: const EdgeInsets.fromLTRB(12, 9, 10, 9),
          decoration: BoxDecoration(
            color: selected ? background : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected
                  ? foreground.withValues(alpha: .45)
                  : const Color(0x21241F1A),
              width: selected ? 1.2 : 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 13.5,
                        height: 1.3,
                        fontWeight: FontWeight.w600,
                        letterSpacing: .5,
                        color: selected ? foreground : Paper.sub,
                      ),
                    ),
                  ),
                  if (selected)
                    Icon(Icons.check_rounded, size: 15, color: foreground),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                hint,
                style: TextStyle(
                  fontSize: 10.5,
                  height: 1.3,
                  color: selected
                      ? foreground.withValues(alpha: .72)
                      : Paper.ink3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
