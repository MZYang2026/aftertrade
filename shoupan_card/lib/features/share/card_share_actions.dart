import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:gal/gal.dart';
import 'package:share_plus/share_plus.dart';
import '../../l10n/app_locale.dart';

/// 把 [boundaryKey] 包着的卡片渲染成 PNG 字节（默认 3 倍图，卡面 358×602 → 1074×1806）
typedef CardCapture = Future<Uint8List> Function(GlobalKey boundaryKey);

/// 存到系统相册（写入成功后返回）
typedef CardSaveToGallery =
    Future<void> Function(Uint8List png, {required String name});

/// 唤起系统分享面板；[origin] 是 iPad / Mac 上分享气泡的锚点矩形
typedef CardSystemShare =
    Future<void> Function(Uint8List png, {required String name, Rect? origin});

/// 把盘后卡导出成 PNG（通过 RepaintBoundary 离屏出图）
///
/// 导出的就是屏幕上那张卡（含封面取景、打分、一段话、署名），不是重新排版。
Future<Uint8List> captureCardPng(
  GlobalKey boundaryKey, {
  double pixelRatio = 3,
}) async {
  final renderObject = boundaryKey.currentContext?.findRenderObject();
  if (renderObject is! RenderRepaintBoundary) {
    throw StateError(l10n('盘后卡还没渲染好'));
  }
  final image = await renderObject.toImage(pixelRatio: pixelRatio);
  try {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    if (data == null) throw StateError(l10n('导出图片失败'));
    return data.buffer.asUint8List();
  } finally {
    image.dispose();
  }
}

/// 存到系统相册：只写不读（iOS 只需「添加照片」权限，不申请读相册）
///
/// 不指定相册名，避免额外申请完整相册访问权限；存进用户最近项目。
Future<void> saveCardToGallery(Uint8List png, {required String name}) {
  return Gal.putImageBytes(png, name: name);
}

/// 相册写入失败时给用户看的中文说明（盘后卡 / 周月报共用）
String galSaveErrorMessage(GalExceptionType type) => switch (type) {
  GalExceptionType.accessDenied => l10n(
    '没有相册写入权限。去 设置 › 盘后 › 照片 里允许「添加照片」再试。',
  ),
  GalExceptionType.notEnoughSpace => l10n('手机存储空间不够了，清理一下再存。'),
  GalExceptionType.notSupportedFormat => l10n('这张图存不进相册，换成「分享给朋友」试试。'),
  GalExceptionType.unexpected => l10n('没存进去，再试一次看看'),
};

/// 唤起系统分享面板，把 PNG 作为图片文件分享
Future<void> shareCardPng(
  Uint8List png, {
  required String name,
  Rect? origin,
}) async {
  final fileName = '$name.png';
  final file = XFile.fromData(png, mimeType: 'image/png', name: fileName);
  await SharePlus.instance.share(
    ShareParams(
      files: [file],
      fileNameOverrides: [fileName],
      sharePositionOrigin: origin,
    ),
  );
}

/// 分享页的三件事：出图 / 存相册 / 系统分享（测试与走查可整体或单项注入假实现）
class CardShareActions {
  const CardShareActions({
    this.capture = captureCardPng,
    this.saveToGallery = saveCardToGallery,
    this.share = shareCardPng,
  });

  final CardCapture capture;
  final CardSaveToGallery saveToGallery;
  final CardSystemShare share;
}
