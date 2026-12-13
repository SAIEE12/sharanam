import 'package:flutter/material.dart';

@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.background,
    required this.surface,
    required this.border,
    required this.text,
    required this.muted,
    required this.accent,
    required this.onAccent,
    required this.highlight,
    required this.onHighlight,
    required this.skeleton,
    required this.icon,
    required this.sun,
    required this.hill1,
    required this.hill2,
  });

  final Color background;
  final Color surface;
  final Color border;
  final Color text;
  final Color muted;
  final Color accent;
  final Color onAccent;
  final Color highlight;
  final Color onHighlight;
  final Color skeleton;
  final Color icon;
  final Color sun;
  final Color hill1;
  final Color hill2;

  static const light = AppColors(
    background: Color(0xFFFFF6E8),
    surface: Color(0xFFFFEBD0),
    border: Color(0xFFEFD2A8),
    text: Color(0xFF2B1308),
    muted: Color(0xFF7A5238),
    accent: Color(0xFFF4A340),
    onAccent: Color(0xFF2B1308),
    highlight: Color(0xFFF9D58A),
    onHighlight: Color(0xFF2B1308),
    skeleton: Color(0xFFF0DDBF),
    icon: Color(0xFFB5530C),
    sun: Color(0xFFF4A340),
    hill1: Color(0xFFF6CF93),
    hill2: Color(0xFFE9AE62),
  );

  static const dark = AppColors(
    background: Color(0xFF17100D),
    surface: Color(0xFF241913),
    border: Color(0xFF3D2B20),
    text: Color(0xFFF6E7D0),
    muted: Color(0xFFBFA88A),
    accent: Color(0xFFF2B35B),
    onAccent: Color(0xFF17100D),
    highlight: Color(0xFFF2B35B),
    onHighlight: Color(0xFF17100D),
    skeleton: Color(0xFF33241B),
    icon: Color(0xFFF2B35B),
    sun: Color(0xFFE58A2E),
    hill1: Color(0xFF3A2518),
    hill2: Color(0xFF2C1B12),
  );

  @override
  AppColors copyWith({
    Color? background,
    Color? surface,
    Color? border,
    Color? text,
    Color? muted,
    Color? accent,
    Color? onAccent,
    Color? highlight,
    Color? onHighlight,
    Color? skeleton,
    Color? icon,
    Color? sun,
    Color? hill1,
    Color? hill2,
  }) {
    return AppColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      border: border ?? this.border,
      text: text ?? this.text,
      muted: muted ?? this.muted,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      highlight: highlight ?? this.highlight,
      onHighlight: onHighlight ?? this.onHighlight,
      skeleton: skeleton ?? this.skeleton,
      icon: icon ?? this.icon,
      sun: sun ?? this.sun,
      hill1: hill1 ?? this.hill1,
      hill2: hill2 ?? this.hill2,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      border: Color.lerp(border, other.border, t)!,
      text: Color.lerp(text, other.text, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      highlight: Color.lerp(highlight, other.highlight, t)!,
      onHighlight: Color.lerp(onHighlight, other.onHighlight, t)!,
      skeleton: Color.lerp(skeleton, other.skeleton, t)!,
      icon: Color.lerp(icon, other.icon, t)!,
      sun: Color.lerp(sun, other.sun, t)!,
      hill1: Color.lerp(hill1, other.hill1, t)!,
      hill2: Color.lerp(hill2, other.hill2, t)!,
    );
  }
}

extension AppColorsX on BuildContext {
  AppColors get appColors =>
      Theme.of(this).extension<AppColors>() ?? AppColors.light;
}
