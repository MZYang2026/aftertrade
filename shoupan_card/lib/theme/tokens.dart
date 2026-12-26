import 'package:flutter/material.dart';

import 'pattern_assets.dart';

/// 纸感日间主题色板（与高保真设计板一致）
abstract final class Paper {
  static const paper = Color(0xFFF4EFE6);
  static const card = Color(0xFFFCF9F3);
  static const cardFace = Color(0xFFFAF6EE);
  static const cardPaper = Color(0xFFF2EADB);
  static const sheet = Color(0xFFFAF6EF);

  static const ink = Color(0xFF241F1A);
  static const ink2 = Color(0xFF7B7267);
  static const ink3 = Color(0xFFA79D8F);
  static const muted = Color(0xFF8A8173);
  static const sub = Color(0xFF5F574C);

  static const dark = Color(0xFF211D18);
  static const pill = Color(0xFFEDE6D8);
  static const amber = Color(0xFFD6994B);
  static const green = Color(0xFF4F8766);

  /// rgba(36,31,26,.10)
  static const line = Color(0x1A241F1A);

  /// rgba(36,31,26,.08)
  static const hairline = Color(0x14241F1A);

  /// rgba(36,31,26,.14)
  static const outline = Color(0x24241F1A);

  /// rgba(36,31,26,.35)
  static const outlineStrong = Color(0x59241F1A);
}

/// 字体：标题宋体（随包内置思源宋体）、数字等宽、正文系统苹方
abstract final class AppText {
  /// 见 pubspec 的 fonts 声明；iOS 系统不保证自带宋体，所以随包携带
  static const serifFamily = 'ShoupanSerif';
  static const monoFamily = 'Menlo';

  static TextStyle serif(
    double size, {
    Color color = Paper.ink,
    FontWeight weight = FontWeight.w600,
    double? height,
    double? letterSpacing,
    List<Shadow>? shadows,
  }) {
    return TextStyle(
      fontFamily: serifFamily,
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
      shadows: shadows,
    );
  }

  static TextStyle mono(
    double size, {
    Color color = Paper.ink,
    FontWeight weight = FontWeight.w400,
    double? height,
    double? letterSpacing,
  }) {
    return TextStyle(
      fontFamily: monoFamily,
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }
}

/// 体感 5 档的浅色底 / 标签色（未选中态）
extension FeelTint on FeelPattern {
  Color get tintBg => switch (this) {
    FeelPattern.crash => const Color(0xFFCFE0D5),
    FeelPattern.dip => const Color(0xFFDCE8E0),
    FeelPattern.flat => const Color(0xFFECE7DC),
    FeelPattern.mildUp => const Color(0xFFF6E3DE),
    FeelPattern.surge => const Color(0xFFF2DAD4),
  };

  Color get tintFg => switch (this) {
    FeelPattern.crash => const Color(0xFF3C7055),
    FeelPattern.dip => const Color(0xFF4E8069),
    FeelPattern.flat => const Color(0xFF8B8272),
    FeelPattern.mildUp => const Color(0xFFB26F63),
    FeelPattern.surge => const Color(0xFFA5352C),
  };
}

/// 全局主题
ThemeData buildPaperTheme() {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: Paper.paper,
    colorScheme: ColorScheme.fromSeed(
      seedColor: Paper.ink,
      surface: Paper.paper,
      brightness: Brightness.light,
    ),
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    snackBarTheme: SnackBarThemeData(
      backgroundColor: Paper.dark,
      contentTextStyle: const TextStyle(fontSize: 12.5, color: Paper.paper),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 0,
      insetPadding: const EdgeInsets.fromLTRB(40, 0, 40, 24),
    ),
  );
}
