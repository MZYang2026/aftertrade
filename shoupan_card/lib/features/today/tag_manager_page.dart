import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/journal_repository.dart';
import '../../data/tag_catalog.dart';
import '../../theme/tokens.dart';
import 'record_sheet_widgets.dart';
import '../../l10n/app_locale.dart';

/// 打开「标签管理」全屏页。返回是否发生了增删改（供调用方刷新记录）。
///
/// [repository] 必填：标签定义存 `tag` 表，用量实时从 `note` 统计。
/// [initialTags] 可注入首屏数据（走查 / 测试）；不传则从库里读。
Future<bool> showTagManagerPage(
  BuildContext context, {
  required JournalRepository repository,
  List<TagEntry>? initialTags,
}) async {
  final changed = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => TagManagerPage(
            repository: repository,
            initialTags: initialTags,
          ),
        ),
      );
  return changed ?? false;
}

/// 标签管理页：集中看内置 / 自定义标签、被多少条记录用、新增 / 改名 / 删除。
///
/// 内置预设不可改名 / 删除；删自定义标签只从记录上摘掉这个标签，不删记录。
class TagManagerPage extends StatefulWidget {
  const TagManagerPage({
    super.key,
    required this.repository,
    this.initialTags,
  });

  final JournalRepository repository;
  final List<TagEntry>? initialTags;

  @override
  State<TagManagerPage> createState() => _TagManagerPageState();
}

class _TagManagerPageState extends State<TagManagerPage> {
  late List<TagEntry> _tags;
  bool _loading = false;
  bool _changed = false;

  @override
  void initState() {
    super.initState();
    _tags = widget.initialTags ?? const [];
    if (widget.initialTags == null) _reload();
  }

  Future<void> _reload() async {
    setState(() => _loading = true);
    final tags = await widget.repository.loadTagCatalog();
    if (!mounted) return;
    setState(() {
      _tags = tags;
      _loading = false;
    });
  }

  List<TagEntry> get _builtin => [
        for (final t in _tags)
          if (t.builtin) t,
      ];

  List<TagEntry> get _custom => [
        for (final t in _tags)
          if (!t.builtin) t,
      ];

  int get _usedCount => _tags.where((t) => t.usage > 0).length;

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

  Future<void> _add() async {
    final name = await askCustomTagDialog(context, keyPrefix: 'tagmgr-tag');
    if (name == null || name.isEmpty || !mounted) return;
    final added = await widget.repository.addTag(name);
    if (!mounted) return;
    if (!added) {
      _toast(l10n('这个标签已经有了'));
      return;
    }
    HapticFeedback.mediumImpact();
    setState(() => _changed = true);
    await _reload();
    _toast(l10n('加了标签「{name}」', {'name': name}));
  }

  Future<void> _rename(TagEntry tag) async {
    final name = await askCustomTagDialog(
      context,
      keyPrefix: 'tagmgr-rename',
    );
    if (name == null || name.isEmpty || !mounted) return;
    final touched = await widget.repository.renameTag(tag.name, name);
    if (!mounted) return;
    HapticFeedback.mediumImpact();
    setState(() => _changed = true);
    await _reload();
    _toast(l10n('改成「{name}」· 同步了 {n} 条记录', {'name': name, 'n': touched}));
  }

  Future<void> _delete(TagEntry tag) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Paper.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Text(
          l10n('删掉标签「{name}」？', {'name': tag.name}),
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: .5,
            color: Paper.ink,
          ),
        ),
        content: Text(
          tag.usage > 0
              ? l10n('会从 {n} 条记录上摘掉这个标签，记录本身不会删。', {'n': tag.usage})
              : l10n('这个标签还没被用过，删掉没有影响。'),
          style: const TextStyle(fontSize: 13, height: 1.55, color: Paper.muted),
        ),
        actions: [
          TextButton(
            key: const ValueKey('tagmgr-delete-cancel'),
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              l10n('取消'),
              style: TextStyle(fontSize: 13.5, color: Paper.muted),
            ),
          ),
          TextButton(
            key: const ValueKey('tagmgr-delete-confirm'),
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
    if (ok != true || !mounted) return;
    final touched = await widget.repository.deleteTag(tag.name);
    if (!mounted) return;
    HapticFeedback.mediumImpact();
    setState(() => _changed = true);
    await _reload();
    _toast(l10n('删了标签 · 摘掉 {n} 条记录上的它', {'n': touched}));
  }

  void _close() {
    Navigator.of(context).pop(_changed);
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      key: const ValueKey('tag-manager-page'),
      backgroundColor: Paper.paper,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeader(),
            Expanded(
              child: ListView(
                key: const ValueKey('tag-manager-list'),
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                padding: EdgeInsets.fromLTRB(22, 8, 22, bottom + 28),
                children: [
                  _buildIntro(),
                  const SizedBox(height: 18),
                  _buildAddButton(),
                  const SizedBox(height: 22),
                  if (_loading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Center(
                        child: SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Paper.muted,
                          ),
                        ),
                      ),
                    )
                  else ...[
                    _buildSection(l10n('内置标签'), l10n('收在记录里，不能删'), _builtin, false),
                    const SizedBox(height: 20),
                    _buildSection(l10n('我的标签'), l10n('自己加的，可改名 / 删除'), _custom, true),
                  ],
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
              key: const ValueKey('tagmgr-back'),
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
                  l10n('标签'),
                  style: AppText.serif(21, letterSpacing: 1.5, height: 1.15),
                ),
                const SizedBox(height: 3),
                Text(
                  l10n('{n} 个标签 · {used} 个用过', {'n': _tags.length, 'used': _usedCount}),
                  key: const ValueKey('tagmgr-subtitle'),
                  style: const TextStyle(
                    fontSize: 11,
                    letterSpacing: .5,
                    color: Paper.ink3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIntro() {
    return Container(
      key: const ValueKey('tagmgr-intro'),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: Paper.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Paper.hairline),
      ),
      child: Text(
        l10n('标签是把散落的念头归堆用的。删标签只会把它从记录上摘掉，记录本身不会丢；改名会同步到所有用过的记录。'),
        style: TextStyle(
          fontSize: 12,
          height: 1.6,
          letterSpacing: .2,
          color: Paper.muted,
        ),
      ),
    );
  }

  Widget _buildAddButton() {
    return Semantics(
      button: true,
      label: l10n('新增标签'),
      child: GestureDetector(
        key: const ValueKey('tagmgr-add'),
        behavior: HitTestBehavior.opaque,
        onTap: _add,
        child: Container(
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Paper.ink,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add_rounded, size: 18, color: Paper.paper),
              SizedBox(width: 6),
              Text(
                l10n('新增标签'),
                style: TextStyle(
                  fontSize: 14,
                  letterSpacing: 2,
                  color: Paper.paper,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(String title, String hint, List<TagEntry> tags, bool editable) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                title,
                style: AppText.serif(15, letterSpacing: 1, color: Paper.ink2),
              ),
              const SizedBox(width: 8),
              Text(
                hint,
                style: const TextStyle(fontSize: 10.5, color: Paper.ink3),
              ),
            ],
          ),
        ),
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Container(
            decoration: BoxDecoration(
              color: Paper.card,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Paper.hairline),
            ),
            child: tags.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: Text(
                        editable ? l10n('还没有自己的标签 · 点上面加一个') : l10n('（空）'),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Paper.ink3,
                        ),
                      ),
                    ),
                  )
                : Column(
                    children: [
                      for (var i = 0; i < tags.length; i++)
                        _TagRow(
                          key: ValueKey(
                            'tagmgr-row-${tags[i].name}',
                          ),
                          tag: tags[i],
                          first: i == 0,
                          editable: editable,
                          onRename: () => _rename(tags[i]),
                          onDelete: () => _delete(tags[i]),
                        ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}

class _TagRow extends StatelessWidget {
  const _TagRow({
    super.key,
    required this.tag,
    required this.first,
    required this.editable,
    required this.onRename,
    required this.onDelete,
  });

  final TagEntry tag;
  final bool first;
  final bool editable;
  final VoidCallback onRename;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 11, 8, 11),
      decoration: BoxDecoration(
        border: first
            ? null
            : const Border(top: BorderSide(color: Paper.hairline)),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: tag.builtin ? Paper.ink2 : const Color(0xFF9A6B2B),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tag.name,
                  style: const TextStyle(
                    fontSize: 13.5,
                    height: 1.2,
                    color: Paper.ink,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  tag.usage > 0 ? l10n('{n} 条记录用过', {'n': tag.usage}) : l10n('还没用过'),
                  style: const TextStyle(fontSize: 10.5, color: Paper.ink3),
                ),
              ],
            ),
          ),
          if (editable) ...[
            Semantics(
              button: true,
              label: l10n('改名 {name}', {'name': tag.name}),
              child: GestureDetector(
                key: ValueKey('tagmgr-rename-${tag.name}'),
                behavior: HitTestBehavior.opaque,
                onTap: onRename,
                child: const SizedBox(
                  width: 40,
                  height: 40,
                  child: Center(
                    child: Icon(
                      Icons.edit_outlined,
                      size: 17,
                      color: Paper.ink3,
                    ),
                  ),
                ),
              ),
            ),
            Semantics(
              button: true,
              label: l10n('删除 {name}', {'name': tag.name}),
              child: GestureDetector(
                key: ValueKey('tagmgr-delete-${tag.name}'),
                behavior: HitTestBehavior.opaque,
                onTap: onDelete,
                child: const SizedBox(
                  width: 40,
                  height: 40,
                  child: Center(
                    child: Icon(
                      Icons.delete_outline,
                      size: 17,
                      color: Color(0xFFA5352C),
                    ),
                  ),
                ),
              ),
            ),
          ] else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: Paper.pill,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                l10n('内置'),
                style: TextStyle(fontSize: 10, color: Paper.ink3),
              ),
            ),
        ],
      ),
    );
  }
}
