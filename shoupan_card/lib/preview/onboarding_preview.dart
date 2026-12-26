import 'package:flutter/material.dart';

import '../features/onboarding/onboarding_page.dart';
import '../features/settings/privacy_policy_page.dart';
import '../theme/tokens.dart';

/// 首启引导 / 隐私政策走查入口：
/// flutter run -t lib/preview/onboarding_preview.dart --dart-define=SCREEN=onboarding
/// flutter run -t lib/preview/onboarding_preview.dart --dart-define=SCREEN=mood
/// flutter run -t lib/preview/onboarding_preview.dart --dart-define=SCREEN=privacy
void main() {
  const screen = String.fromEnvironment('SCREEN', defaultValue: 'onboarding');
  final Widget home = switch (screen) {
    'mood' => const OnboardingPage(initialPage: 3),
    'privacy' => const PrivacyPolicyPage(),
    _ => const OnboardingPage(),
  };
  runApp(MaterialApp(theme: buildPaperTheme(), home: home));
}
