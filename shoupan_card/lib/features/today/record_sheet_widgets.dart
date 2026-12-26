import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/tokens.dart';
import 'today_models.dart';
import '../../l10n/app_locale.dart';

/// 内置标签（标签管理接入前先固定这几个）
abstract final class RecordTags {
  static final preset = [
    l10n('追高'),
    'FOMO',
    l10n('抄底'),
    l10n('割肉'),
    l10n('按计划'),
  ];
}

/// 快速记录（02 屏）与「这一笔」详情弹层共用的底部弹层骨架：
/// 纸色圆角 30 弹层、顶部把手 + 标题行（可带副标题）+ 关闭圆钮、
/// 键盘避让（`viewInsets` + 内部滚动）与底部安全区。
class RecordSheetShell extends StatelessWidget {
  const RecordSheetShell({
    super.key,
    required this.title,
    required this.closeKey,
    required this.onClose,
    required this.scrollKey,
    required this.children,
    this.subtitle,
  });

  final String title;

  /// 标题右侧的小字（如记录时间 HH:mm）
  final Widget? subtitle;

  final Key closeKey;
  final VoidCallback onClose;
  final Key scrollKey;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;

    return AnimatedPadding(
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: keyboard),
      child: Container(
        decoration: const BoxDecoration(
          color: Paper.sheet,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          boxShadow: [
            BoxShadow(
              color: Color(0x40000000),
              blurRadius: 40,
              offset: Offset(0, -20),
            ),
          ],
        ),
        padding: EdgeInsets.fromLTRB(22, 10, 22, 34 + bottomInset),
        child: SingleChildScrollView(
          key: scrollKey,
          physics: const ClampingScrollPhysics(),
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
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1,
                            color: Paper.ink,
                          ),
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(width: 10),
                          Flexible(child: subtitle!),
                        ],
                      ],
                    ),
                  ),
                  GestureDetector(
                    key: closeKey,
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      onClose();
                    },
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(0xFFEFE8DA),
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.close_rounded,
                        size: 17,
                        color: Paper.ink2,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

/// 弹层里的小节标题（右侧可带一句选填提示）
class RecordSectionLabel extends StatelessWidget {
  const RecordSectionLabel(this.text, {super.key, this.hint});

  final String text;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 11,
                letterSpacing: 1.5,
                color: Paper.ink3,
              ),
            ),
          ),
          if (hint != null)
            Text(
              hint!,
              style: const TextStyle(fontSize: 10.5, color: Paper.ink3),
            ),
        ],
      ),
    );
  }
}

/// 类型四选一（手痒 / 念头 / 做了 / 忍住）
class RecordKindChip extends StatelessWidget {
  const RecordKindChip({
    super.key,
    required this.kind,
    required this.selected,
    required this.onTap,
    this.keyPrefix = 'quick',
  });

  final NoteKind kind;
  final bool selected;
  final VoidCallback onTap;

  /// 测试 key 前缀：`$keyPrefix-type-${kind.name}`
  final String keyPrefix;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: l10n('记录类型 {kind}', {'kind': kind.label}),
      child: GestureDetector(
        key: ValueKey('$keyPrefix-type-${kind.name}'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? Paper.dark : Colors.transparent,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: selected ? Paper.dark : const Color(0x21241F1A),
            ),
          ),
          child: Text(
            kind.label,
            style: TextStyle(
              fontSize: 13,
              letterSpacing: 1.5,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              color: selected ? Paper.paper : Paper.sub,
            ),
          ),
        ),
      ),
    );
  }
}

/// 标签胶囊（预设 / 自定义 / ＋）
class RecordTagChip extends StatelessWidget {
  const RecordTagChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? Paper.paper : Paper.sub;
    final iconOnly = label.isEmpty && icon != null;
    return Semantics(
      button: true,
      selected: selected,
      label: iconOnly ? l10n('自定义标签') : label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOut,
          padding: EdgeInsets.symmetric(
            horizontal: iconOnly ? 10 : 11,
            vertical: 7,
          ),
          decoration: BoxDecoration(
            color: selected ? Paper.ink : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? Paper.ink : const Color(0x21241F1A),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 14, color: selected ? fg : Paper.ink3),
                if (!iconOnly) const SizedBox(width: 2),
              ],
              if (!iconOnly)
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.1,
                    fontWeight: FontWeight.w500,
                    color: selected || icon == null ? fg : Paper.ink3,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 弹层底部主按钮（墨色胶囊，按下微缩）
class RecordSheetCta extends StatefulWidget {
  const RecordSheetCta({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  State<RecordSheetCta> createState() => _RecordSheetCtaState();
}

class _RecordSheetCtaState extends State<RecordSheetCta> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _setPressed(true),
      onTapCancel: () => _setPressed(false),
      onTapUp: (_) {
        _setPressed(false);
        widget.onTap();
      },
      child: AnimatedScale(
        scale: _pressed ? .985 : 1,
        duration: const Duration(milliseconds: 90),
        curve: Curves.easeOut,
        child: Container(
          height: 52,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Paper.dark,
            borderRadius: BorderRadius.circular(26),
          ),
          child: Text(
            widget.label,
            style: const TextStyle(
              fontSize: 15,
              letterSpacing: 2,
              fontWeight: FontWeight.w500,
              color: Paper.paper,
            ),
          ),
        ),
      ),
    );
  }
}

/// 关联标的输入（选填）：一个输入框 + 最近用过的标的候选。
///
/// 只是一条文字标记，不拉行情、不联网、不显示盈亏。
/// key：`$keyPrefix-ticker-input` / `$keyPrefix-ticker-<name>` / `$keyPrefix-ticker-clear`。
class RecordTickerField extends StatelessWidget {
  const RecordTickerField({
    super.key,
    required this.controller,
    required this.recent,
    required this.keyPrefix,
    required this.onChanged,
  });

  final TextEditingController controller;
  final List<String> recent;
  final String keyPrefix;
  final VoidCallback onChanged;

  void _fill(String value) {
    HapticFeedback.selectionClick();
    controller.text = value;
    onChanged();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFFFFDF8),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0x1A241F1A)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  key: ValueKey('$keyPrefix-ticker-input'),
                  controller: controller,
                  maxLines: 1,
                  maxLength: 16,
                  textInputAction: TextInputAction.done,
                  onChanged: (_) => onChanged(),
                  style: const TextStyle(
                    fontSize: 14.5,
                    letterSpacing: .3,
                    color: Paper.ink,
                  ),
                  decoration: InputDecoration(
                    hintText: l10n('关联标的？如 600519 / BTC'),
                    hintStyle: TextStyle(
                      fontSize: 13.5,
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
              if (controller.text.isNotEmpty)
                GestureDetector(
                  key: ValueKey('$keyPrefix-ticker-clear'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _fill(''),
                  child: const Padding(
                    padding: EdgeInsets.all(6),
                    child: Icon(
                      Icons.cancel_rounded,
                      size: 17,
                      color: Paper.ink3,
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (recent.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [
              for (final ticker in recent)
                RecordTagChip(
                  key: ValueKey('$keyPrefix-ticker-$ticker'),
                  label: ticker,
                  selected: controller.text == ticker,
                  onTap: () => _fill(controller.text == ticker ? '' : ticker),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

/// 自定义标签输入弹窗（最多 6 字，空输入不添加）；返回去掉首尾空格的名字，取消返回 null。
///
/// 测试 key：`$keyPrefix-input` / `$keyPrefix-cancel` / `$keyPrefix-confirm`。
Future<String?> askCustomTagDialog(
  BuildContext context, {
  String keyPrefix = 'quick-tag',
}) {
  var text = '';
  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: Paper.card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      title: Text(
        l10n('自定义标签'),
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          letterSpacing: .5,
          color: Paper.ink,
        ),
      ),
      content: TextField(
        key: ValueKey('$keyPrefix-input'),
        autofocus: true,
        maxLength: 6,
        textInputAction: TextInputAction.done,
        style: const TextStyle(fontSize: 14, color: Paper.ink),
        decoration: InputDecoration(
          hintText: l10n('比如：手快'),
          hintStyle: TextStyle(fontSize: 13.5, color: Paper.ink3),
          counterText: '',
          enabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: Paper.outline),
          ),
          focusedBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: Paper.ink),
          ),
        ),
        onChanged: (value) => text = value,
        onSubmitted: (value) {
          final trimmed = value.trim();
          if (trimmed.isNotEmpty) Navigator.of(ctx).pop(trimmed);
        },
      ),
      actions: [
        TextButton(
          key: ValueKey('$keyPrefix-cancel'),
          onPressed: () => Navigator.of(ctx).pop(),
          child: Text(
            l10n('取消'),
            style: TextStyle(fontSize: 13.5, color: Paper.muted),
          ),
        ),
        TextButton(
          key: ValueKey('$keyPrefix-confirm'),
          onPressed: () {
            final trimmed = text.trim();
            if (trimmed.isEmpty) return;
            Navigator.of(ctx).pop(trimmed);
          },
          child: Text(
            l10n('添加'),
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: Paper.ink,
            ),
          ),
        ),
      ],
    ),
  );
}
