import 'package:flutter/material.dart';

/// Design tokens of the Mon Budget mockups.
abstract final class AppColors {
  /// Page background: almost white.
  static const background = Color(0xFFF9FAFC);

  /// Soft grey fill of fields, keys and tabs (on white or on the background).
  static const fill = Color(0xFFF1F3F7);
  static const surface = Color(0xFFFFFFFF);
  static const navy = Color(0xFF1B3358);
  static const teal = Color(0xFF1F7A8C);
  static const ink = Color(0xFF0F1B2D);
  static const slate = Color(0xFF3B4A5E);
  static const muted = Color(0xFF5B6B80);
  static const border = Color(0xFFE1E6EE);
  static const divider = Color(0xFFE6EAF0);
  static const hairline = Color(0xFFEEF2F6);
  static const track = Color(0xFFE8EDF3);
  static const segmentBg = Color(0xFFE6EBF2);

  static const positive = Color(0xFF0F7B5F);
  static const positiveBg = Color(0xFFDDF2EC);
  static const negative = Color(0xFFB42318);
  static const negativeBg = Color(0xFFFCE5DE);
  static const tealSoft = Color(0xFFE3F1EE);
  static const tealInk = Color(0xFF13424C);

  static const ok = Color(0xFF2A9D8F);
  static const okText = Color(0xFF0B6B57);
  static const warn70 = Color(0xFFE8A33D);
  static const warn70Text = Color(0xFF8A4B08);
  static const warn90 = Color(0xFFE07A2E);
  static const warn90Text = Color(0xFF8A3B08);
  static const over = Color(0xFFD64532);
  static const fixed = Color(0xFF8FA3BF);

  static const alertBg = Color(0xFFFFF4E5);
  static const alertIconBg = Color(0xFFFFE2B8);
  static const alertIcon = Color(0xFF9A4A06);
  static const alertText = Color(0xFF6A4A1F);
  static const badge = Color(0xFFD9480F);

  static const heroMuted = Color(0xFFC4D0E0);
  static const heroBar = Color(0xFF7FD1C7);
  static const avatarBg = Color(0xFFDCE8F0);
  static const chartIdle = Color(0xFFC9D5E3);
}

ThemeData buildAppTheme() {
  final base = ThemeData(
    useMaterial3: true,
    fontFamily: 'PlusJakartaSans',
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: ColorScheme.fromSeed(seedColor: AppColors.navy, primary: AppColors.navy, secondary: AppColors.teal, surface: AppColors.surface),
    splashFactory: InkSparkle.splashFactory,
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(bodyColor: AppColors.ink, displayColor: AppColors.ink),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: AppColors.navy,
      behavior: SnackBarBehavior.floating,
      contentTextStyle: TextStyle(fontFamily: 'PlusJakartaSans', fontWeight: FontWeight.w600, color: Colors.white),
    ),
  );
}

/// Text style helper with tabular figures for amounts.
TextStyle ts(double size, {FontWeight weight = FontWeight.w400, Color color = AppColors.ink, double? height, double letterSpacing = 0, bool tabular = false}) {
  return TextStyle(
    fontFamily: 'PlusJakartaSans',
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: height,
    letterSpacing: letterSpacing,
    fontFeatures: tabular ? const [FontFeature.tabularFigures()] : null,
  );
}
