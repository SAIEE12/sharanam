import 'package:flutter/material.dart';
import 'colors.dart';

class AppSpacing {
  AppSpacing._();

  static const double screenPadding = 22.0;
  static const double gap = 16.0;
  static const double cardRadius = 24.0;
  static const double buttonHeight = 48.0;
  static const double minTapTarget = 44.0;
}

class AppTheme {
  AppTheme._();

  static ThemeData light() => _build(Brightness.light, AppColors.light);
  static ThemeData dark() => _build(Brightness.dark, AppColors.dark);

  static ThemeData _build(Brightness brightness, AppColors colors) {
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: colors.accent,
      onPrimary: colors.onAccent,
      secondary: colors.highlight,
      onSecondary: colors.onHighlight,
      error: Colors.red.shade700,
      onError: Colors.white,
      surface: colors.surface,
      onSurface: colors.text,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colors.background,
      fontFamily: 'NotoSansTelugu',
      extensions: [colors],
      appBarTheme: AppBarTheme(
        backgroundColor: colors.background,
        foregroundColor: colors.text,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      cardTheme: CardThemeData(
        color: colors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          side: BorderSide(color: colors.border, width: 1),
        ),
        margin: EdgeInsets.zero,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colors.accent,
          foregroundColor: colors.onAccent,
          minimumSize: const Size(AppSpacing.minTapTarget, AppSpacing.buttonHeight),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(
            fontFamily: 'NotoSansTelugu',
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.text,
          side: BorderSide(color: colors.border),
          minimumSize: const Size(AppSpacing.minTapTarget, AppSpacing.buttonHeight),
          shape: const StadiumBorder(),
        ),
      ),
      textTheme: TextTheme(
        headlineLarge: TextStyle(
          fontFamily: 'CormorantGaramond',
          fontWeight: FontWeight.w700,
          fontSize: 32,
          color: colors.text,
        ),
        headlineMedium: TextStyle(
          fontFamily: 'CormorantGaramond',
          fontWeight: FontWeight.w700,
          fontSize: 26,
          color: colors.text,
        ),
        titleLarge: TextStyle(
          fontFamily: 'CormorantGaramond',
          fontWeight: FontWeight.w700,
          fontSize: 22,
          color: colors.text,
        ),
        bodyLarge: TextStyle(
          fontFamily: 'NotoSansTelugu',
          fontSize: 16,
          color: colors.text,
        ),
        bodyMedium: TextStyle(
          fontFamily: 'NotoSansTelugu',
          fontSize: 14,
          color: colors.text,
        ),
        bodySmall: TextStyle(
          fontFamily: 'NotoSansTelugu',
          fontSize: 12,
          color: colors.muted,
        ),
      ),
    );
  }
}
