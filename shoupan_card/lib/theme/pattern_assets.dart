import 'package:flutter/widgets.dart';
import '../l10n/app_locale.dart';

/// 情绪 5 档（由低到高：冷静 → 上头）
///
/// 资源位于 `assets/images/patterns/emotion/`，
/// 已按 1.0x / 2.0x / 3.0x 提供三档分辨率（256 / 512 / 768），
/// Flutter 会按设备像素比自动选用。
enum MoodPattern {
  calm('冷静', Color(0xFF7E92B6)),
  ease('轻松', Color(0xFF7FAE9E)),
  still('平静', Color(0xFFB5A992)),
  restless('躁动', Color(0xFFD6994B)),
  firedUp('上头', Color(0xFFC0553F));

  const MoodPattern(this._labelZh, this.color);

  final String _labelZh;
  final Color color;

  String get label => l10n(_labelZh);

  /// 资源名 emotion_1.jpg … emotion_5.jpg
  String get asset => 'assets/images/patterns/emotion/emotion_${index + 1}.jpg';
}

/// 体感 5 档（由低到高：大跌 → 大涨），与 PRD 档位值一致
///
/// 默认「红涨绿跌」，颜色可随设置开关整体翻转。
enum FeelPattern {
  crash('大跌', Color(0xFF4F8766)),
  dip('小跌', Color(0xFF7FAE93)),
  flat('横盘', Color(0xFFB0A591)),
  mildUp('小涨', Color(0xFFD08C7F)),
  surge('大涨', Color(0xFFB93C32));

  const FeelPattern(this._labelZh, this.color);

  final String _labelZh;
  final Color color;

  String get label => l10n(_labelZh);

  /// 资源名 feel_1.jpg … feel_5.jpg（1 = 大跌，5 = 大涨）
  String get asset => 'assets/images/patterns/feel/feel_${index + 1}.jpg';
}

/// 圆形图案徽章：情绪选择环 / 体感格 / 日历图例 通用
///
/// [selected] 为 true 时在图案外圈加「纸色留白 + 墨色描边」双环，
/// 与高保真设计稿保持一致。
class PatternMedallion extends StatelessWidget {
  const PatternMedallion({
    super.key,
    required this.asset,
    this.size = 56,
    this.selected = false,
    this.ringColor = const Color(0xFF241F1A),
    this.paper = const Color(0xFFF4EFE6),
    this.opacity = 1,
  });

  final String asset;
  final double size;
  final bool selected;
  final Color ringColor;
  final Color paper;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    final image = ClipOval(
      child: Image.asset(
        asset,
        width: size,
        height: size,
        fit: BoxFit.cover,
        opacity: AlwaysStoppedAnimation(opacity),
        filterQuality: FilterQuality.medium,
        gaplessPlayback: true,
        errorBuilder: (context, error, stackTrace) => ColoredBox(
          color: const Color(0xFFE9E2D3),
          child: SizedBox(width: size, height: size),
        ),
      ),
    );

    if (!selected) {
      return Semantics(
        image: true,
        label: asset,
        child: SizedBox(width: size, height: size, child: image),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: paper,
        border: Border.all(color: ringColor, width: 2),
      ),
      child: image,
    );
  }
}
