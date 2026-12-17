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

  // PIN screen motion constants
  static const Duration pinScreenOpen = Duration(milliseconds: 450);
  static const Duration pinStagger = Duration(milliseconds: 60);
  static const Duration keyDown = Duration(milliseconds: 90);
  static const Duration keyUp = Duration(milliseconds: 160);
  static const Duration dotEnter = Duration(milliseconds: 220);
  static const Duration dotDelete = Duration(milliseconds: 120);
  static const Duration pinShake = Duration(milliseconds: 400);
  static const Duration pinClear = Duration(milliseconds: 150);
  static const Duration pinWrongHold = Duration(milliseconds: 600);
  static const Duration pinPulse = Duration(milliseconds: 250);
  static const Duration pinGlow = Duration(milliseconds: 700);
  static const Duration pinSuccessDelay = Duration(milliseconds: 500);
  static const Duration lockoutFade = Duration(milliseconds: 200);
  static const Duration roleToggle = Duration(milliseconds: 220);
  static const Duration langCrossFade = Duration(milliseconds: 200);

  static const Curve defaultCurve = Curves.easeOutCubic;
  static const Curve easeOut = Curves.easeOut;
  static const Curve easeInOut = Curves.easeInOut;
  static const Curve easeOutBack = Curves.easeOutBack;
  static const Curve easeInOutCubic = Curves.easeInOutCubic;

  /// Returns [Duration.zero] when the platform's reduce-motion setting is on.
  static Duration duration(BuildContext context, Duration base) {
    final disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return disableAnimations ? Duration.zero : base;
  }
}
