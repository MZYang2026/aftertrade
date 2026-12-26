import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

/// 返回封面存放的根目录（默认 App 文档目录；测试 / 走查可注入临时目录）
typedef CoverDirectoryProvider = Future<Directory> Function();

/// 封面截图的本机文件仓库：写进 App 文档目录 `covers/`，
/// 数据层只保存相对路径（如 `covers/cover_xxx.jpg`），不保存相册原始路径。
///
/// 接 Drift 后直接把这个相对路径存进 `day_log.cover_photo` 列；
/// 读图走 [read]（带内存缓存，避免列表滚动时反复读盘）。
class CoverStore {
  CoverStore({CoverDirectoryProvider? directory})
    : _directory = directory ?? getApplicationDocumentsDirectory;

  static const String folder = 'covers';

  final CoverDirectoryProvider _directory;
  final Map<String, Uint8List> _cache = {};
  int _seq = 0;

  /// 写入封面字节，返回相对路径（相对于根目录，如 `covers/cover_173...jpg`）
  Future<String> save(Uint8List bytes) async {
    final root = await _directory();
    final dir = Directory('${root.path}/$folder');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    final stamp = DateTime.now().microsecondsSinceEpoch;
    final name = 'cover_${stamp}_${_seq++}.${_extensionFor(bytes)}';
    final relativePath = '$folder/$name';
    final file = File('${dir.path}/$name');
    await file.writeAsBytes(bytes, flush: true);
    _cache[relativePath] = bytes;
    return relativePath;
  }

  /// 同步取已缓存过的字节（用于 build 里避免闪烁）；没有缓存返回 null
  Uint8List? peek(String relativePath) => _cache[relativePath];

  /// 按相对路径读字节；文件不存在 / 读失败 / 路径非法返回 null
  Future<Uint8List?> read(String relativePath) async {
    final cached = _cache[relativePath];
    if (cached != null) return cached;
    final file = await _resolve(relativePath);
    if (file == null) return null;
    try {
      if (!await file.exists()) return null;
      final bytes = await file.readAsBytes();
      if (bytes.isEmpty) return null;
      _cache[relativePath] = bytes;
      return bytes;
    } on FileSystemException {
      return null;
    }
  }

  /// 删除一张封面（换图 / 移除封面 / 清空当天记录时调用）；不存在也不报错
  Future<void> delete(String relativePath) async {
    _cache.remove(relativePath);
    final file = await _resolve(relativePath);
    if (file == null) return;
    try {
      if (await file.exists()) await file.delete();
    } on FileSystemException {
      // 删除失败不影响主流程（残留文件下次可被清理）
    }
  }

  Future<File?> _resolve(String relativePath) async {
    // 只接受仓库内的相对路径，拒绝绝对路径与 `..`
    if (relativePath.isEmpty ||
        relativePath.contains('..') ||
        relativePath.startsWith('/') ||
        !relativePath.startsWith('$folder/')) {
      return null;
    }
    final root = await _directory();
    return File('${root.path}/$relativePath');
  }

  /// 按文件头判断扩展名（相册选出的多为 jpg；截图可能是 png）
  static String _extensionFor(Uint8List bytes) {
    if (bytes.length >= 4 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47) {
      return 'png';
    }
    if (bytes.length >= 3 &&
        bytes[0] == 0xFF &&
        bytes[1] == 0xD8 &&
        bytes[2] == 0xFF) {
      return 'jpg';
    }
    return 'img';
  }
}
