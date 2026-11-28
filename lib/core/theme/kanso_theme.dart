import 'package:flutter/material.dart';

import 'kanso_colors.dart';

abstract final class KansoTheme {
  static ThemeData dark() {
    const colorScheme = ColorScheme.dark(
      primary: KansoColors.matchaSage,
      onPrimary: KansoColors.bgCanvas,
      secondary: KansoColors.softLavender,
      onSecondary: KansoColors.bgCanvas,
      tertiary: KansoColors.warmPeach,
      onTertiary: KansoColors.bgCanvas,
      surface: KansoColors.bgCard,
      onSurface: KansoColors.textPrimary,
      error: KansoColors.blushRose,
      onError: KansoColors.bgCanvas,
      outline: KansoColors.borderHairline,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: KansoColors.bgCanvas,
      appBarTheme: const AppBarTheme(
        backgroundColor: KansoColors.bgCanvas,
        foregroundColor: KansoColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: KansoColors.bgCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: KansoColors.borderHairline),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: KansoColors.bgCard,
        indicatorColor: KansoColors.matchaSage.withValues(alpha: 0.18),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            color:
                isSelected
                    ? KansoColors.textPrimary
                    : KansoColors.textSecondary,
          );
        }),
      ),
      dividerColor: KansoColors.borderHairline,
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          color: KansoColors.textPrimary,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.4,
        ),
        titleMedium: TextStyle(
          color: KansoColors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
        bodyMedium: TextStyle(color: KansoColors.textPrimary, height: 1.5),
        bodySmall: TextStyle(color: KansoColors.textSecondary),
      ),
    );
  }
}
