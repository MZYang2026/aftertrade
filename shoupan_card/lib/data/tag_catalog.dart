import '../features/today/record_sheet_widgets.dart';

/// 内置预设标签（快速记录 / 详情弹层共用的那一组）
List<String> get presetTags => RecordTags.preset;

/// 标签目录里的一条：名字 + 分类 + 是否内置 + 被多少条记录使用。
///
/// 标签正文仍以名字存于 `note.tag_ids`（JSON 数组），`tag` 表只存「定义」
///（分类 / 颜色 / 是否内置）；用量在读取时实时统计，不落库。
class TagEntry {
  const TagEntry({
    required this.name,
    required this.cat,
    required this.builtin,
    required this.usage,
  });

  final String name;
  final String cat; // 'emotion' / 'action' / 'custom'
  final bool builtin;
  final int usage;

  bool get isPreset => builtin || RecordTags.preset.contains(name);

  TagEntry withUsage(int usage) =>
      TagEntry(name: name, cat: cat, builtin: builtin, usage: usage);
}

/// 内置预设标签的分类：都是行为类。
String builtinTagCat(String name) =>
    RecordTags.preset.contains(name) ? 'action' : 'custom';
