import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

/// 选封面截图的函数签名：返回图片字节；用户取消返回 null。
///
/// 向导默认走 [pickCoverFromGallery]（系统相册）；测试 / 走查可注入假实现。
typedef CoverPicker = Future<Uint8List?> Function();

/// 默认实现：从系统相册选一张图，压到长边 1600 内再读成字节。
///
/// - `requestFullMetadata: false`：不申请完整相册元数据权限，
///   iOS 14+ 走 PHPicker，不需要弹相册授权就能选图。
/// - 用户取消返回 null。
Future<Uint8List?> pickCoverFromGallery() async {
  final picker = ImagePicker();
  final file = await picker.pickImage(
    source: ImageSource.gallery,
    maxWidth: 1600,
    maxHeight: 1600,
    imageQuality: 86,
    requestFullMetadata: false,
  );
  if (file == null) return null;
  final bytes = await file.readAsBytes();
  return bytes.isEmpty ? null : bytes;
}
