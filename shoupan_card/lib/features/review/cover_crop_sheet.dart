import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/tokens.dart';
import 'cover_crop.dart';
import 'cover_image.dart';
import '../../l10n/app_locale.dart';

/// 打开「调整封面取景」弹层：拖动 / 双指缩放 / 滑杆缩放，框里就是卡片上的画面。
///
/// 点「用它当封面」返回新的 [CoverCrop]；关闭 / 下滑 / 返回键返回 null（保持原取景）。
Future<CoverCrop?> showCoverCropSheet(
  BuildContext context, {
  required Uint8List bytes,
  required CoverCrop initialCrop,
}) {
  return showModalBottomSheet<CoverCrop>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0x99241F1A),
    builder: (_) => CoverCropSheet(bytes: bytes, initialCrop: initialCrop),
  );
}

/// 封面取景弹层
class CoverCropSheet extends StatefulWidget {
  const CoverCropSheet({
    super.key,
    required this.bytes,
    this.initialCrop = CoverCrop.initial,
  });

  final Uint8List bytes;
  final CoverCrop initialCrop;

  @override
  State<CoverCropSheet> createState() => _CoverCropSheetState();
}

class _CoverCropSheetState extends State<CoverCropSheet> {
  ui.Image? _image;
  bool _failed = false;
  late CoverCrop _crop = widget.initialCrop;

  // 一次缩放手势起始时的状态（以两指 / 单指按下时的焦点为锚点）
  CoverCrop _startCrop = CoverCrop.initial;
  double _startZoom = 1;
  Offset _startFocal = Offset.zero;
  int _pointerCount = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final image = await decodeCoverImage(widget.bytes);
      if (!mounted) {
        image.dispose();
        return;
      }
      // 图片解码后才知道原图宽高比：把初始取景收进合法范围
      final aspect = image.width / image.height;
      setState(() {
        _image = image;
        _crop = widget.initialCrop.normalized(aspect);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _failed = true);
    }
  }

  @override
  void dispose() {
    _image?.dispose();
    super.dispose();
  }

  double get _aspect {
    final image = _image;
    if (image == null || image.height == 0) return 1;
    return image.width / image.height;
  }

  void _setZoom(double zoom) {
    if (_image == null) return;
    final next = _crop
        .copyWith(zoom: zoom.clamp(CoverCrop.minZoom, CoverCrop.maxZoom))
        .normalized(_aspect);
    if (next == _crop) return;
    setState(() => _crop = next);
  }

  void _reset() {
    if (_image == null) return;
    HapticFeedback.selectionClick();
    final next = CoverCrop.initial.normalized(_aspect);
    if (next != _crop) setState(() => _crop = next);
  }

  void _onScaleStart(ScaleStartDetails details) {
    _startCrop = _crop;
    _startZoom = _crop.safeZoom;
    _startFocal = details.localFocalPoint;
    _pointerCount = details.pointerCount;
  }

  void _onScaleUpdate(ScaleUpdateDetails details, Size frame) {
    if (_image == null || frame.isEmpty) return;
    // 加 / 减手指时焦点会跳一下：把锚点重新对准当前位置，避免画面瞬移
    if (details.pointerCount != _pointerCount) {
      _pointerCount = details.pointerCount;
      _startCrop = _crop;
      _startZoom = _crop.safeZoom;
      _startFocal = details.localFocalPoint;
      return;
    }

    final base = CoverCrop.baseFraction(_aspect);
    final zoom = (_startZoom * details.scale)
        .clamp(CoverCrop.minZoom, CoverCrop.maxZoom)
        .toDouble();
    final w0 = base.width / _startCrop.safeZoom;
    final h0 = base.height / _startCrop.safeZoom;
    final w1 = base.width / zoom;
    final h1 = base.height / zoom;

    // 手势开始时焦点下方的原图位置，更新后仍要落在当前焦点下方（拖动 = 移动取景窗）
    Offset rel(Offset focal, double w, double h) => Offset(
      (focal.dx - frame.width / 2) / frame.width * w,
      (focal.dy - frame.height / 2) / frame.height * h,
    );
    final before = rel(_startFocal, w0, h0);
    final after = rel(details.localFocalPoint, w1, h1);
    final next = CoverCrop(
      zoom: zoom,
      cx: _startCrop.cx + before.dx - after.dx,
      cy: _startCrop.cy + before.dy - after.dy,
    ).normalized(_aspect);
    if (next != _crop) setState(() => _crop = next);
  }

  void _done() {
    HapticFeedback.selectionClick();
    Navigator.of(context).pop(_crop.normalized(_aspect));
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return Container(
      decoration: const BoxDecoration(
        color: Paper.sheet,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        boxShadow: [
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 40,
            offset: Offset(0, -12),
          ),
        ],
      ),
      padding: EdgeInsets.fromLTRB(22, 10, 22, 18 + bottomInset),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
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
                  child: Text(
                    l10n('调整封面取景'),
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.2,
                      color: Paper.ink,
                    ),
                  ),
                ),
                Semantics(
                  button: true,
                  label: l10n('关闭取景调整'),
                  child: GestureDetector(
                    key: const ValueKey('cover-crop-close'),
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      Navigator.of(context).pop();
                    },
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(0xFFEDE6D8),
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        size: 17,
                        color: Paper.ink2,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              l10n('拖动画面移动取景，双指或滑杆缩放。\n框里看到的样子，就是贴到盘后卡右上角的样子。'),
              style: TextStyle(
                fontSize: 11.5,
                height: 1.55,
                color: Paper.muted,
              ),
            ),
            const SizedBox(height: 14),
            LayoutBuilder(
              builder: (context, constraints) {
                final screenH = MediaQuery.sizeOf(context).height;
                final maxW = math.min(constraints.maxWidth - 36, 300.0);
                final maxH = screenH * 0.43;
                var frameW = maxW;
                var frameH = frameW / kCoverAspect;
                if (frameH > maxH) {
                  frameH = maxH;
                  frameW = frameH * kCoverAspect;
                }
                return Center(child: _frame(Size(frameW, frameH)));
              },
            ),
            const SizedBox(height: 10),
            _zoomRow(),
            const SizedBox(height: 8),
            Row(
              children: [
                _SheetButton(
                  buttonKey: const ValueKey('cover-crop-reset'),
                  label: l10n('重置'),
                  filled: false,
                  onTap: _image == null ? null : _reset,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _SheetButton(
                    buttonKey: const ValueKey('cover-crop-done'),
                    label: l10n('用它当封面'),
                    filled: true,
                    onTap: _image == null ? null : _done,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _frame(Size frame) {
    final image = _image;
    final radius = BorderRadius.circular(18);
    final Widget content;
    if (image != null) {
      content = GestureDetector(
        key: const ValueKey('cover-crop-frame'),
        behavior: HitTestBehavior.opaque,
        onScaleStart: _onScaleStart,
        onScaleUpdate: (d) => _onScaleUpdate(d, frame),
        child: Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(
              size: frame,
              painter: CoverImagePainter(image: image, crop: _crop),
            ),
            // 取景框的细白边，提示这块 3:4 区域就是裁切结果
            IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: radius,
                  border: Border.all(color: const Color(0xCCFFFFFF), width: 2),
                ),
              ),
            ),
          ],
        ),
      );
    } else {
      content = Container(
        width: frame.width,
        height: frame.height,
        color: Paper.pill,
        alignment: Alignment.center,
        child: _failed
            ? Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  l10n('这张图没读出来，关掉后换一张试试'),
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: Paper.muted),
                ),
              )
            : const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Paper.ink2,
                ),
              ),
      );
    }

    return SizedBox(
      width: frame.width,
      height: frame.height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          color: Paper.pill,
          boxShadow: const [
            BoxShadow(
              color: Color(0x24201610),
              blurRadius: 18,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(borderRadius: radius, child: content),
      ),
    );
  }

  Widget _zoomRow() {
    final zoom = _crop.safeZoom;
    final ready = _image != null;
    return Row(
      children: [
        _ZoomButton(
          buttonKey: const ValueKey('cover-crop-zoom-out'),
          icon: Icons.remove_rounded,
          semanticLabel: l10n('缩小取景'),
          onTap: ready && zoom > CoverCrop.minZoom
              ? () {
                  HapticFeedback.selectionClick();
                  _setZoom(zoom - .25);
                }
              : null,
        ),
        Expanded(
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 3,
              activeTrackColor: Paper.ink,
              inactiveTrackColor: Paper.pill,
              thumbColor: Paper.ink,
              overlayColor: const Color(0x14241F1A),
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
            ),
            child: Slider(
              key: const ValueKey('cover-crop-slider'),
              value: zoom,
              min: CoverCrop.minZoom,
              max: CoverCrop.maxZoom,
              label: '${zoom.toStringAsFixed(1)}×',
              onChanged: ready ? _setZoom : null,
            ),
          ),
        ),
        _ZoomButton(
          buttonKey: const ValueKey('cover-crop-zoom-in'),
          icon: Icons.add_rounded,
          semanticLabel: l10n('放大取景'),
          onTap: ready && zoom < CoverCrop.maxZoom
              ? () {
                  HapticFeedback.selectionClick();
                  _setZoom(zoom + .25);
                }
              : null,
        ),
        SizedBox(
          width: 42,
          child: Text(
            '${zoom.toStringAsFixed(1)}×',
            textAlign: TextAlign.right,
            style: AppText.mono(11.5, color: Paper.ink2),
          ),
        ),
      ],
    );
  }
}

class _ZoomButton extends StatelessWidget {
  const _ZoomButton({
    required this.buttonKey,
    required this.icon,
    required this.semanticLabel,
    required this.onTap,
  });

  final Key buttonKey;
  final IconData icon;
  final String semanticLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticLabel,
      child: GestureDetector(
        key: buttonKey,
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: enabled ? Paper.card : Paper.pill,
            border: Border.all(color: Paper.hairline),
          ),
          child: Icon(icon, size: 18, color: enabled ? Paper.ink : Paper.ink3),
        ),
      ),
    );
  }
}

class _SheetButton extends StatelessWidget {
  const _SheetButton({
    required this.buttonKey,
    required this.label,
    required this.filled,
    required this.onTap,
  });

  final Key buttonKey;
  final String label;
  final bool filled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      child: GestureDetector(
        key: buttonKey,
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          height: 48,
          constraints: filled ? null : const BoxConstraints(minWidth: 88),
          padding: EdgeInsets.symmetric(horizontal: filled ? 16 : 20),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: filled
                ? (enabled ? Paper.dark : const Color(0xFFE7E0D2))
                : Colors.transparent,
            borderRadius: BorderRadius.circular(24),
            border: filled
                ? null
                : Border.all(color: Paper.outlineStrong, width: 1),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w500,
              letterSpacing: 1.5,
              color: filled
                  ? (enabled ? Paper.paper : const Color(0xFF9E9585))
                  : Paper.ink2,
            ),
          ),
        ),
      ),
    );
  }
}
