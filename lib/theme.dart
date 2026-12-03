import 'package:flutter/material.dart';

/// Colours and text styles taken from the Figma prototype.
class AppColors {
  static const primary = Color(0xFF1F4D3A); // dark green ("All" chip)
  static const chip = Color(0xFFF1F3F2); // light grey chips
  static const border = Color(0xFFE4E7E5);
  static const textMuted = Color(0xFF6B7280);
  static const background = Colors.white;
}

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      surface: AppColors.background,
    ),
    scaffoldBackgroundColor: AppColors.background,
  );
  return base.copyWith(
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      foregroundColor: Colors.black87,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: AppColors.chip,
      selectedColor: AppColors.primary,
      side: BorderSide.none,
      shape: const StadiumBorder(),
      showCheckmark: false,
    ),
    textTheme: base.textTheme.copyWith(
      headlineSmall: base.textTheme.headlineSmall?.copyWith(
        fontWeight: FontWeight.w600,
      ),
      titleMedium: base.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}
