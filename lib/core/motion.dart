import 'package:flutter/material.dart';

class AppMotion {
  AppMotion._();

  static const Duration screenTransition = Duration(milliseconds: 300);
  static const Duration wordHighlightGlide = Duration(milliseconds: 350);
  static const Duration autoScroll = Duration(milliseconds: 300);
  static const Duration ringFill = Duration(milliseconds: 1400);
  static const Duration cardRise = Duration(milliseconds: 800);
  static const Duration sunBreathe = Duration(seconds: 5);
  static const Duration flameFlicker = Duration(seconds: 3);

  static const Curve defaultCurve = Curves.easeOutCubic;

  /// Returns [Duration.zero] when the platform's reduce-motion setting is on.
  static Duration duration(BuildContext context, Duration base) {
    final disableAnimations = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return disableAnimations ? Duration.zero : base;
  }
}
