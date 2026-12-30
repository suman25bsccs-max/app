import 'package:flutter/material.dart';

abstract final class AppColors {
  static const Color navyDark = Color(0xFF0A1628);
  static const Color navySurface = Color(0xFF112240);
  static const Color royalBlue = Color(0xFF1D4ED8);
  static const Color skyBlue = Color(0xFF0EA5E9);
  static const Color iceBackground = Color(0xFFF4F7FB);
  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color slateText = Color(0xFF0F172A);
  static const Color mutedSlate = Color(0xFF64748B);
  static const Color borderLight = Color(0xFFE2E8F0);
  static const Color emerald = Color(0xFF10B981);
  static const Color amber = Color(0xFFF59E0B);
  static const Color crimson = Color(0xFFEF4444);
}

abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
}

abstract final class AppRadii {
  static const double sm = 10;
  static const double md = 16;
  static const double lg = 20;
  static const double pill = 999;
}

abstract final class AppTheme {
  static ThemeData get lightTheme {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.royalBlue,
      onPrimary: AppColors.pureWhite,
      secondary: AppColors.skyBlue,
      onSecondary: AppColors.pureWhite,
      error: AppColors.crimson,
      onError: AppColors.pureWhite,
      surface: AppColors.pureWhite,
      onSurface: AppColors.slateText,
      outline: AppColors.borderLight,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.iceBackground,
    );
  }
}
