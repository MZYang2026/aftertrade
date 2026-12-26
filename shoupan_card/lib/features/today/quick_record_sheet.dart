import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/pattern_assets.dart';
import '../../theme/tokens.dart';
import '../../utils/dates.dart';
import '../review/review_widgets.dart';
import 'calm_breath.dart';
import 'record_sheet_widgets.dart';
import 'speech_transcriber.dart';
import 'today_models.dart';
import '../../l10n/app_locale.dart';

/// 打开「快速记录」底部弹层（高保真 02 屏）。
///
/// 返回记下的一条 [TodayNote]；点 × / 下滑关闭返回 null。
/// 类型默认是 [initialKind]（不传为「手痒」），情绪 / 文字 / 标签都选填，
/// 什么额外都没填也能直接「记下来」。
///
/// 记的是「手痒」时，弹层收起后先进入「冷静 3 秒 + 真的下单了吗？」
/// （[showCalmBreath]，可跳过）：呼吸 3 秒 → 回答「没有，忍住了 / 下单了 / 先跳过」，
/// 回答写进 [TodayNote.acted] 后才把这条记录交回调用方写入时间线。
Future<TodayNote?> showQuickRecordSheet(
  BuildContext context, {
  NoteKind initialKind = NoteKind.urge,
  MoodPattern? initialMood,
  DateTime? now,
  Duration breathDuration = CalmBreathPage.total,
  bool skipBreath = false,
  SpeechTranscriber? transcriber,
  List<String> recentTickers = const [],
}) async {
  final note = await showModalBottomSheet<TodayNote>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0x99241F1A),
    builder: (_) => QuickRecordSheet(
      initialKind: initialKind,
      initialMood: initialMood,
      now: now,
      transcriber: transcriber,
      recentTickers: recentTickers,
    ),
  );
  if (note == null || !context.mounted) return note;
  if (note.kind == NoteKind.urge) {
    // 设置「跳过冷静呼吸」时把呼吸段压成 0（仍保留「真的下单了吗？」追问）
    final acted = await showCalmBreath(
      context,
      duration: skipBreath ? Duration.zero : breathDuration,
    );
    return note.withActed(acted);
  }
  return note;
}

/// 快速记录弹层正文：类型 / 此刻的情绪 / 一句话 / 标签，四步都有默认
class QuickRecordSheet extends StatefulWidget {
  const QuickRecordSheet({
    super.key,
    this.initialKind = NoteKind.urge,
    this.initialMood,
    this.now,
    this.transcriber,
    this.recentTickers = const [],
  });

  final NoteKind initialKind;
  final MoodPattern? initialMood;

  /// 固定记录时间（测试 / 走查用）；不传取当前时间
  final DateTime? now;

  /// 端侧语音转文字；不传用 iOS 原生 channel（测试注入 fake）
  final SpeechTranscriber? transcriber;

  /// 最近用过的标的（录入时给候选）
  final List<String> recentTickers;

  /// 默认内置标签（标签管理接入前先固定这几个）
  static final presetTags = RecordTags.preset;

  static final _hint = l10n('没想好也能记 · 之后可以再改');
  static final _voiceHint = l10n('按住说话，松手转成文字');
  static final _listeningHint = l10n('正在听…松手转成文字');

  @override
  State<QuickRecordSheet> createState() => _QuickRecordSheetState();
}

class _QuickRecordSheetState extends State<QuickRecordSheet> {
  late NoteKind _kind = widget.initialKind;
  late MoodPattern? _mood = widget.initialMood;
  final TextEditingController _textCtrl = TextEditingController();
  final TextEditingController _tickerCtrl = TextEditingController();
  final Set<String> _selected = <String>{};
  final List<String> _customTags = <String>[];
  String _hint = QuickRecordSheet._hint;
  bool _listening = false;

  late final SpeechTranscriber _speech =
      widget.transcriber ?? MethodChannelSpeechTranscriber();

  @override
  void dispose() {
    if (_listening) _speech.cancel();
    _textCtrl.dispose();
    _tickerCtrl.dispose();
    super.dispose();
  }

  void _pickKind(NoteKind kind) {
    if (_kind == kind) return;
    HapticFeedback.selectionClick();
    setState(() => _kind = kind);
  }

  void _toggleTag(String tag) {
    HapticFeedback.selectionClick();
    setState(() {
      if (!_selected.remove(tag)) _selected.add(tag);
    });
  }

  /// 短按给个提示；真正的录音走长按（onLongPressStart / onLongPressEnd）。
  void _onMic() {
    HapticFeedback.selectionClick();
    setState(() => _hint = QuickRecordSheet._voiceHint);
  }

  Future<void> _startListening() async {
    if (_listening) return;
    HapticFeedback.mediumImpact();
    try {
      await _speech.start();
      if (!mounted) return;
      setState(() {
        _listening = true;
        _hint = QuickRecordSheet._listeningHint;
      });
    } on SpeechException catch (error) {
      if (!mounted) return;
      setState(() => _hint = error.message);
    }
  }

  Future<void> _stopListening() async {
    if (!_listening) return;
    HapticFeedback.selectionClick();
    setState(() {
      _listening = false;
      _hint = QuickRecordSheet._hint;
    });
    try {
      final text = await _speech.stop();
      if (!mounted) return;
      if (text == null || text.isEmpty) {
        setState(() => _hint = l10n('没听清，再按一次试试'));
        return;
      }
      final existing = _textCtrl.text.trim();
      _textCtrl.text = existing.isEmpty ? text : '$existing$text';
      setState(() {});
    } on SpeechException catch (error) {
      if (!mounted) return;
      setState(() => _hint = error.message);
    }
  }

  Future<void> _addCustomTag() async {
    final tag = await askCustomTagDialog(context);
    if (tag == null || tag.isEmpty || !mounted) return;
    final clean = tag.length > 6 ? tag.substring(0, 6) : tag;
    HapticFeedback.selectionClick();
    setState(() {
      if (!QuickRecordSheet.presetTags.contains(clean) &&
          !_customTags.contains(clean)) {
        _customTags.add(clean);
      }
      _selected.add(clean);
    });
  }

  List<String> _tagsInOrder() => [
    for (final tag in QuickRecordSheet.presetTags)
      if (_selected.contains(tag)) tag,
    for (final tag in _customTags)
      if (_selected.contains(tag)) tag,
  ];

  void _submit() {
    if (_listening) _speech.cancel();
    FocusManager.instance.primaryFocus?.unfocus();
    HapticFeedback.mediumImpact();
    final ticker = _tickerCtrl.text.trim();
    final note = TodayNote(
      time: clockLabel(widget.now ?? DateTime.now()),
      kind: _kind,
      text: _textCtrl.text.trim(),
      mood: _mood,
      tags: _tagsInOrder(),
      ticker: ticker.isEmpty ? null : ticker,
    );
    Navigator.of(context).pop(note);
  }

  @override
  Widget build(BuildContext context) {
    return RecordSheetShell(
      title: l10n('记一笔'),
      closeKey: const ValueKey('quick-record-close'),
      onClose: () => Navigator.of(context).pop(),
      scrollKey: const ValueKey('quick-record-sheet'),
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
                ),
              ),
            ],
          ],
        ),
        RecordSectionLabel(
          l10n('此刻的情绪'),
          hint: l10n('选填 · 再点一下取消'),
        ),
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
          padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  key: const ValueKey('quick-text'),
                  controller: _textCtrl,
                  maxLines: 1,
                  maxLength: 60,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _submit(),
                  onChanged: (_) {
                    if (_hint != QuickRecordSheet._hint) {
                      setState(() => _hint = QuickRecordSheet._hint);
                    }
                  },
                  style: const TextStyle(
                    fontSize: 14.5,
                    letterSpacing: .3,
                    color: Paper.ink,
                  ),
                  decoration: InputDecoration(
                    hintText: l10n('又跌了，要不要割？'),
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
              const SizedBox(width: 6),
              GestureDetector(
                key: const ValueKey('quick-mic'),
                behavior: HitTestBehavior.opaque,
                onTap: _onMic,
                onLongPressStart: (_) => _startListening(),
                onLongPressEnd: (_) => _stopListening(),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _listening ? const Color(0xFFA5352C) : Paper.dark,
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    _listening
                        ? Icons.graphic_eq_rounded
                        : Icons.mic_none_rounded,
                    size: 18,
                    color: Paper.paper,
                  ),
                ),
              ),
            ],
          ),
        ),
        RecordSectionLabel(
          l10n('关联标的'),
          hint: l10n('选填 · 不拉行情'),
        ),
        const SizedBox(height: 4),
        RecordTickerField(
          key: const ValueKey('quick-ticker-field'),
          controller: _tickerCtrl,
          recent: widget.recentTickers,
          keyPrefix: 'quick',
          onChanged: () => setState(() {}),
        ),
        RecordSectionLabel(
          l10n('贴个标签'),
          hint: l10n('选填 · 可多选'),
        ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 7,
          runSpacing: 7,
          children: [
            for (final tag in QuickRecordSheet.presetTags)
              RecordTagChip(
                key: ValueKey('quick-tag-$tag'),
                label: tag,
                selected: _selected.contains(tag),
                onTap: () => _toggleTag(tag),
              ),
            for (final tag in _customTags)
              RecordTagChip(
                key: ValueKey('quick-tag-$tag'),
                label: tag,
                selected: _selected.contains(tag),
                onTap: () => _toggleTag(tag),
              ),
            RecordTagChip(
              key: const ValueKey('quick-tag-add'),
              label: '',
              icon: Icons.add_rounded,
              selected: false,
              onTap: _addCustomTag,
            ),
          ],
        ),
        const SizedBox(height: 20),
        RecordSheetCta(
          key: const ValueKey('quick-submit'),
          label: l10n('记下来'),
          onTap: _submit,
        ),
        const SizedBox(height: 10),
        Text(
          _hint,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 11,
            letterSpacing: .3,
            color: Paper.ink3,
          ),
        ),
      ],
    );
  }
}
