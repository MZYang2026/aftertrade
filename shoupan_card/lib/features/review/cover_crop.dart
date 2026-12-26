import 'dart:ui' show Rect;

/// 封面照片的取景参数（相对原图的归一化值，与卡片 / 相册尺寸无关）
///
/// - [zoom]：相对「3:4 居中铺满（cover）」的放大倍数，1 = 不放大，越大取景越紧；
/// - [cx] / [cy]：取景中心在原图中的归一化坐标（0–1），默认 (0.5, 0.5) 居中。
///
/// 可见区域 = 以 (cx, cy) 为中心、宽高为 `基准铺满尺寸 / zoom` 的 3:4 矩形，
/// 并把中心夹在合法范围内（不会露出原图之外的空白）。
/// 存入数据库时只需存这三个数（列：cover_zoom / cover_cx / cover_cy）。
class CoverCrop {
  const CoverCrop({this.zoom = 1, this.cx = .5, this.cy = .5});

  /// 默认取景：不放大、居中（等价于 3:4 居中裁切）
  static const CoverCrop initial = CoverCrop();

  static const double minZoom = 1;
  static const double maxZoom = 5;

  final double zoom;
  final double cx;
  final double cy;

  /// 居中「铺满」时裁切区域占原图的宽高比例（0–1）
  ///
  /// 例：原图 4:3（横图 1.333），框 3:4（0.75）→ 裁切宽 0.5625、高 1.0；
  /// 原图 3:4 竖图 → 裁切整张（宽 1、高 1）。
  static ({double width, double height}) baseFraction(double imageAspect) {
    if (imageAspect > kCoverAspect) {
      return (width: kCoverAspect / imageAspect, height: 1);
    }
    return (width: 1, height: imageAspect / kCoverAspect);
  }

  double get safeZoom => _clamp(zoom, minZoom, maxZoom);

  /// 可见区域占原图的比例（0–1 的矩形）
  Rect fractionRect(double imageAspect) {
    final base = baseFraction(imageAspect);
    final z = safeZoom;
    final w = _clamp(base.width / z, 0, 1);
    final h = _clamp(base.height / z, 0, 1);
    final left = _clamp(cx, w / 2, 1 - w / 2) - w / 2;
    final top = _clamp(cy, h / 2, 1 - h / 2) - h / 2;
    return Rect.fromLTWH(left, top, w, h);
  }

  /// 原图像素坐标里的取景矩形（画到卡片 / 导出图时使用）
  Rect sourceRect(int imageWidth, int imageHeight) {
    if (imageWidth <= 0 || imageHeight <= 0) return Rect.zero;
    final f = fractionRect(imageWidth / imageHeight);
    return Rect.fromLTRB(
      f.left * imageWidth,
      f.top * imageHeight,
      f.right * imageWidth,
      f.bottom * imageHeight,
    );
  }

  /// 把越界的缩放 / 中心收回到合法范围（横竖图都适用）
  CoverCrop normalized(double imageAspect) {
    final base = baseFraction(imageAspect);
    final z = safeZoom;
    final w = _clamp(base.width / z, 0, 1);
    final h = _clamp(base.height / z, 0, 1);
    return CoverCrop(
      zoom: z,
      cx: _clamp(cx, w / 2, 1 - w / 2),
      cy: _clamp(cy, h / 2, 1 - h / 2),
    );
  }

  CoverCrop copyWith({double? zoom, double? cx, double? cy}) {
    return CoverCrop(
      zoom: zoom ?? this.zoom,
      cx: cx ?? this.cx,
      cy: cy ?? this.cy,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CoverCrop &&
          other.zoom == zoom &&
          other.cx == cx &&
          other.cy == cy;

  @override
  int get hashCode => Object.hash(zoom, cx, cy);

  @override
  String toString() => 'CoverCrop(zoom: $zoom, cx: $cx, cy: $cy)';

  static double _clamp(double v, double lo, double hi) =>
      v < lo ? lo : (v > hi ? hi : v);
}

/// 封面框宽高比：3:4（裁切框 / 卡面拍立得照片 / 缩略图共用）
const double kCoverAspect = 3 / 4;
