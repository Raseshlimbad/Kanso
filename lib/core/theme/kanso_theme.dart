import 'package:material_ui/material_ui.dart';

import 'kanso_appearance.dart';
import 'kanso_colors.dart';

abstract final class KansoTheme {
  static ThemeData build({
    required KansoThemeStyle style,
    required Brightness brightness,
    required KansoFontStyle fontStyle,
  }) {
    final isDark = brightness == Brightness.dark;
    final palette = switch ((style, isDark)) {
      (KansoThemeStyle.pastel, false) => KansoPalette.pastelLight,
      (KansoThemeStyle.pastel, true) => KansoPalette.pastelDark,
      (KansoThemeStyle.monochrome, false) => KansoPalette.monochromeLight,
      (KansoThemeStyle.monochrome, true) => KansoPalette.monochromeDark,
      (KansoThemeStyle.ink, false) => KansoPalette.inkLight,
      (KansoThemeStyle.ink, true) => KansoPalette.inkDark,
    };

    final colorScheme =
        isDark
            ? ColorScheme.dark(
              primary: palette.primary,
              onPrimary: palette.onPrimary,
              secondary: palette.secondary,
              onSecondary: palette.onPrimary,
              tertiary: palette.tertiary,
              onTertiary: palette.onPrimary,
              surface: palette.bgCard,
              onSurface: palette.textPrimary,
              error: palette.danger,
              onError: palette.onPrimary,
              outline: palette.borderHairline,
            )
            : ColorScheme.light(
              primary: palette.primary,
              onPrimary: palette.onPrimary,
              secondary: palette.secondary,
              onSecondary: palette.onPrimary,
              tertiary: palette.tertiary,
              onTertiary: palette.onPrimary,
              surface: palette.bgCard,
              onSurface: palette.textPrimary,
              error: palette.danger,
              onError: palette.onPrimary,
              outline: palette.borderHairline,
            );

    final baseTextTheme = TextTheme(
      displaySmall: TextStyle(
        color: palette.textPrimary,
        fontSize: 30,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.8,
        height: 1.12,
      ),
      headlineMedium: TextStyle(
        color: palette.textPrimary,
        fontSize: 23,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.45,
      ),
      titleLarge: TextStyle(
        color: palette.textPrimary,
        fontSize: 18,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.25,
      ),
      titleMedium: TextStyle(
        color: palette.textPrimary,
        fontSize: 15.5,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.15,
      ),
      bodyLarge: TextStyle(
        color: palette.textPrimary,
        fontSize: 15,
        height: 1.55,
      ),
      bodyMedium: TextStyle(
        color: palette.textPrimary,
        fontSize: 14,
        height: 1.5,
      ),
      bodySmall: TextStyle(
        color: palette.textSecondary,
        fontSize: 12.5,
        height: 1.4,
      ),
      labelSmall: TextStyle(
        color: palette.textSecondary,
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.2,
      ),
    );

    final fontTheme = KansoTypography.applyToTextTheme(
      fontStyle,
      baseTextTheme,
    );
    final textTheme = palette.isInk ? _inkHeadings(fontTheme) : fontTheme;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: fontStyle.fontFamily,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: palette.bgCanvas,
      extensions: [palette],
      appBarTheme: AppBarTheme(
        backgroundColor: palette.bgCanvas,
        foregroundColor: palette.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: palette.bgCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: palette.borderHairline, width: 1),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: palette.bgCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: palette.borderHairline),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: palette.bgCard,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: palette.borderHairline,
        thickness: 1,
      ),
      dividerColor: palette.borderHairline,
      snackBarTheme: SnackBarThemeData(
        backgroundColor: palette.invertedSurface,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: palette.onInvertedSurface,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      textTheme: textTheme,
    );
  }

  /// Kanso Ink keeps the chosen font for reading text and sets large
  /// headings in the brush-like serif.
  static TextTheme _inkHeadings(TextTheme t) {
    TextStyle? serif(TextStyle? s, {FontWeight weight = FontWeight.w800}) =>
        s?.copyWith(
          fontFamily: KansoTypography.inkDisplayFamily,
          fontWeight: weight,
          letterSpacing: -0.2,
        );
    return t.copyWith(
      displaySmall: serif(t.displaySmall)?.copyWith(fontSize: 34, height: 1.1),
      headlineMedium: serif(t.headlineMedium),
      titleLarge: serif(t.titleLarge, weight: FontWeight.w600),
    );
  }

  /// Convenience dark theme default.
  static ThemeData dark() => build(
    style: KansoThemeStyle.pastel,
    brightness: Brightness.dark,
    fontStyle: KansoFontStyle.outfit,
  );
}
