import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../theme/tokens.dart';
import 'cover_crop.dart';

/// 按字节解码一张封面图（保留原始分辨率，image_picker 已把长边压到 1600 内）
Future<ui.Image> decodeCoverImage(Uint8List bytes) async {
  final codec = await ui.instantiateImageCodec(bytes);
  try {
    final frame = await codec.getNextFrame();
    return frame.image;
  } finally {
    codec.dispose();
  }
}

/// 按 [crop] 取景把 [image] 画进 [size]（3:4 框），多余的源图部分被裁掉
class CoverImagePainter extends CustomPainter {
  const CoverImagePainter({required this.image, required this.crop});

  final ui.Image image;
  final CoverCrop crop;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final src = crop.sourceRect(image.width, image.height);
    if (src.isEmpty) return;
    final paint = Paint()
      ..filterQuality = FilterQuality.medium
      ..isAntiAlias = true;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.drawImageRect(image, src, Offset.zero & size, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(CoverImagePainter oldDelegate) =>
      oldDelegate.image != image || oldDelegate.crop != crop;
}

/// 封面图（按字节 + 取景参数渲染），解码中 / 失败时显示占位底色
///
/// 卡片上的拍立得、第 5 问缩略图、裁切弹层里的预览都用同一套 [CoverImagePainter]，
/// 保证「调整取景时看到的」和「封存后贴到卡片上的」是同一块画面。
class CoverImageView extends StatefulWidget {
  const CoverImageView({
    super.key,
    required this.bytes,
    required this.width,
    required this.height,
    this.crop = CoverCrop.initial,
    this.borderRadius,
  });

  final Uint8List bytes;
  final double width;
  final double height;
  final CoverCrop crop;
  final BorderRadius? borderRadius;

  @override
  State<CoverImageView> createState() => _CoverImageViewState();
}

class _CoverImageViewState extends State<CoverImageView> {
  ui.Image? _image;
  bool _failed = false;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _resolve();
  }

  @override
  void didUpdateWidget(CoverImageView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.bytes, widget.bytes)) {
      _release();
      _resolve();
    }
  }

  @override
  void dispose() {
    _release();
    super.dispose();
  }

  void _release() {
    _image?.dispose();
    _image = null;
    _failed = false;
  }

  Future<void> _resolve() async {
    final generation = ++_generation;
    try {
      final image = await decodeCoverImage(widget.bytes);
      if (!mounted || generation != _generation) {
        image.dispose();
        return;
      }
      setState(() => _image = image);
    } catch (_) {
      if (!mounted || generation != _generation) return;
      setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final image = _image;
    final Widget content;
    if (image != null) {
      content = CustomPaint(
        size: Size(widget.width, widget.height),
        painter: CoverImagePainter(image: image, crop: widget.crop),
      );
    } else {
      content = Container(
        width: widget.width,
        height: widget.height,
        color: const Color(0xFFE9E2D3),
        alignment: Alignment.center,
        child: _failed
            ? Icon(
                Icons.broken_image_outlined,
                size: (widget.width * .24).clamp(14.0, 24.0),
                color: Paper.ink3,
              )
            : null,
      );
    }
    final radius = widget.borderRadius;
    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: radius == null
          ? ClipRect(child: content)
          : ClipRRect(borderRadius: radius, child: content),
    );
  }
}
