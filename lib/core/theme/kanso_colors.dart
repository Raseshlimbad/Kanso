import 'package:material_ui/material_ui.dart';

/// Base pastel hex tokens preserved for habit & idea storage compatibility,
/// paired with [KansoPalette] (`context.kanso`) for full Light, Dark, and
/// Pure Monochrome inversion.
abstract final class KansoColors {
  // Legacy / default dark constants (retained for static fallback references)
  static const Color bgCanvas = Color(0xFF0D0E11);
  static const Color bgCard = Color(0xFF15171C);
  static const Color bgSubtle = Color(0xFF1D2027);
  static const Color borderHairline = Color(0xFF282C35);

  static const Color textPrimary = Color(0xFFF2EFE9);
  static const Color textSecondary = Color(0xFF9A9FA8);
  static const Color textMuted = Color(0xFF838995);

  // Pastel Accent System (canonical stored hex values)
  static const Color matchaSage = Color(0xFFA8D5BA);
  static const Color softLavender = Color(0xFFC7B8EA);
  static const Color warmPeach = Color(0xFFF6C6A5);
  static const Color powderSky = Color(0xFFA5D1F3);
  static const Color blushRose = Color(0xFFF2B5C4);
  static const Color buttercream = Color(0xFFF4E1A1);

  static const List<Color> habitPastels = [
    matchaSage,
    softLavender,
    warmPeach,
    powderSky,
    blushRose,
    buttercream,
  ];

  /// Legacy static helper (prefer `context.kanso.heatmapTile` in widgets).
  static Color heatmapTile(Color basePastel, int level) {
    return switch (level.clamp(0, 4)) {
      0 => bgSubtle,
      1 => basePastel.withValues(alpha: 0.22),
      2 => basePastel.withValues(alpha: 0.48),
      3 => basePastel.withValues(alpha: 0.74),
      _ => basePastel,
    };
  }
}

/// Semantic, theme-aware palette supporting:
/// - Kanso Pastel (Light & Dark)
/// - Pure Monochrome (Light & Inverted OLED Dark)
/// - Kanso Ink (Paper light & Ink night dark)
@immutable
class KansoPalette extends ThemeExtension<KansoPalette> {
  const KansoPalette({
    required this.isDark,
    required this.isMonochrome,
    this.isInk = false,
    required this.bgCanvas,
    required this.bgCard,
    required this.bgSubtle,
    required this.bgElevated,
    required this.borderHairline,
    required this.cardShadow,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.primary,
    required this.onPrimary,
    required this.secondary,
    required this.tertiary,
    required this.danger,
    required this.invertedSurface,
    required this.onInvertedSurface,
    Color? seal,
  }) : _seal = seal;

  final bool isDark;
  final bool isMonochrome;

  /// True for the Kanso Ink world (Paper light / Ink night dark).
  final bool isInk;

  final Color? _seal;

  /// The "done" stamp colour: seal red in Kanso Ink, the primary colour
  /// everywhere else.
  Color get seal => _seal ?? primary;

  final Color bgCanvas;
  final Color bgCard;
  final Color bgSubtle;
  final Color bgElevated;
  final Color borderHairline;
  final Color cardShadow;

  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;

  final Color primary;
  final Color onPrimary;
  final Color secondary;
  final Color tertiary;
  final Color danger;

  /// Editorial high-contrast inverted card surface (pure black on light,
  /// pure white on dark).
  final Color invertedSurface;
  final Color onInvertedSurface;

  /// Kanso Pastel — Airy Light (Tactile clean off-white canvas).
  static const KansoPalette pastelLight = KansoPalette(
    isDark: false,
    isMonochrome: false,
    bgCanvas: Color(0xFFF6F6F4),
    bgCard: Color(0xFFFFFFFF),
    bgSubtle: Color(0xFFEFEFEA),
    bgElevated: Color(0xFFFFFFFF),
    borderHairline: Color(0xFFE6E6E0),
    cardShadow: Color(0x0D000000),
    textPrimary: Color(0xFF121316),
    textSecondary: Color(0xFF636872),
    textMuted: Color(0xFF666B74),
    primary: Color(0xFF3E8E63),
    onPrimary: Color(0xFFFFFFFF),
    secondary: Color(0xFF6E59C9),
    tertiary: Color(0xFFD6783F),
    danger: Color(0xFFD94F67),
    invertedSurface: Color(0xFF141518),
    onInvertedSurface: Color(0xFFFFFFFF),
  );

  /// Kanso Pastel — Signature Refined Dark Pastel.
  static const KansoPalette pastelDark = KansoPalette(
    isDark: true,
    isMonochrome: false,
    bgCanvas: Color(0xFF0D0E11),
    bgCard: Color(0xFF15171C),
    bgSubtle: Color(0xFF1D2027),
    bgElevated: Color(0xFF1A1D24),
    borderHairline: Color(0xFF282C35),
    cardShadow: Color(0x40000000),
    textPrimary: Color(0xFFF2EFE9),
    textSecondary: Color(0xFF9A9FA8),
    textMuted: Color(0xFF838995),
    primary: KansoColors.matchaSage,
    onPrimary: Color(0xFF0D0E11),
    secondary: KansoColors.softLavender,
    tertiary: KansoColors.warmPeach,
    danger: KansoColors.blushRose,
    invertedSurface: Color(0xFFF2EFE9),
    onInvertedSurface: Color(0xFF0D0E11),
  );

  /// Pure Monochrome — Pure Black on Crisp White.
  static const KansoPalette monochromeLight = KansoPalette(
    isDark: false,
    isMonochrome: true,
    bgCanvas: Color(0xFFF5F5F5),
    bgCard: Color(0xFFFFFFFF),
    bgSubtle: Color(0xFFEBEBEB),
    bgElevated: Color(0xFFFFFFFF),
    borderHairline: Color(0xFFDFDFDF),
    cardShadow: Color(0x0A000000),
    textPrimary: Color(0xFF000000),
    textSecondary: Color(0xFF595959),
    textMuted: Color(0xFF696969),
    primary: Color(0xFF000000),
    onPrimary: Color(0xFFFFFFFF),
    secondary: Color(0xFF262626),
    tertiary: Color(0xFF404040),
    danger: Color(0xFF000000),
    invertedSurface: Color(0xFF000000),
    onInvertedSurface: Color(0xFFFFFFFF),
  );

  /// Pure Monochrome — Pure White on OLED Black (exact inversion).
  static const KansoPalette monochromeDark = KansoPalette(
    isDark: true,
    isMonochrome: true,
    bgCanvas: Color(0xFF000000),
    bgCard: Color(0xFF0E0E0E),
    bgSubtle: Color(0xFF1A1A1A),
    bgElevated: Color(0xFF141414),
    borderHairline: Color(0xFF2A2A2A),
    cardShadow: Color(0x55000000),
    textPrimary: Color(0xFFFFFFFF),
    textSecondary: Color(0xFFA3A3A3),
    textMuted: Color(0xFF848484),
    primary: Color(0xFFFFFFFF),
    onPrimary: Color(0xFF000000),
    secondary: Color(0xFFD9D9D9),
    tertiary: Color(0xFFB8B8B8),
    danger: Color(0xFFFFFFFF),
    invertedSurface: Color(0xFFFFFFFF),
    onInvertedSurface: Color(0xFF000000),
  );

  /// Kanso Ink — Paper (warm paper, black ink, one red seal).
  static const KansoPalette inkLight = KansoPalette(
    isDark: false,
    isMonochrome: false,
    isInk: true,
    bgCanvas: Color(0xFFF2EDE3),
    bgCard: Color(0xFFFBF8F2),
    bgSubtle: Color(0xFFE9E2D4),
    bgElevated: Color(0xFFFBF8F2),
    borderHairline: Color(0xFFDDD4C3),
    cardShadow: Color(0x0F3B2A14),
    textPrimary: Color(0xFF1B1A17),
    textSecondary: Color(0xFF57503F),
    textMuted: Color(0xFF615A4A),
    primary: Color(0xFFC23B22),
    onPrimary: Color(0xFFFFFFFF),
    secondary: Color(0xFF2E5AA7),
    tertiary: Color(0xFFB85A1C),
    danger: Color(0xFFB3261E),
    invertedSurface: Color(0xFF1B1A17),
    onInvertedSurface: Color(0xFFF2EDE3),
    seal: Color(0xFFC23B22),
  );

  /// Kanso Ink — Ink night (ink on black lacquer, glowing seal).
  static const KansoPalette inkDark = KansoPalette(
    isDark: true,
    isMonochrome: false,
    isInk: true,
    bgCanvas: Color(0xFF15130F),
    bgCard: Color(0xFF1F1C17),
    bgSubtle: Color(0xFF2A261F),
    bgElevated: Color(0xFF24211B),
    borderHairline: Color(0xFF3A342A),
    cardShadow: Color(0x40000000),
    textPrimary: Color(0xFFF2EDE3),
    textSecondary: Color(0xFFB5AC9C),
    textMuted: Color(0xFFA0978A),
    primary: Color(0xFFE0553A),
    onPrimary: Color(0xFF15130F),
    secondary: Color(0xFF8AA8E6),
    tertiary: Color(0xFFF08A50),
    danger: Color(0xFFF07A6A),
    invertedSurface: Color(0xFFF2EDE3),
    onInvertedSurface: Color(0xFF1B1A17),
    seal: Color(0xFFE0553A),
  );

  /// Adapts any stored pastel accent color to the active visual world:
  /// - Pure Monochrome: pure black (light) or pure white (dark)
  /// - Kanso Pastel Light: crisp, deeper readable tone on white
  /// - Kanso Pastel Dark: original luminous pastel
  Color resolveAccent(Color rawPastel) {
    if (isMonochrome) return primary;
    if (isInk && isDark) {
      // Ink night: lift deep dyes so they glow on black lacquer.
      final hsl = HSLColor.fromColor(rawPastel);
      return hsl.withLightness(hsl.lightness.clamp(0.58, 0.74)).toColor();
    }
    if (isDark) return rawPastel;

    // Calibrate light-mode pastels so icons, dots, and text stay crisp on white.
    final hsl = HSLColor.fromColor(rawPastel);
    final saturation = (hsl.saturation + 0.18).clamp(0.45, 0.86);
    final lightness = (hsl.lightness - 0.30).clamp(0.36, 0.50);
    return hsl.withSaturation(saturation).withLightness(lightness).toColor();
  }

  /// Clean airy pastel wash for cards in Light Pastel mode; clean
  /// card surface in Dark and Pure Monochrome modes.
  Color cardTint(Color rawPastel) {
    if (isInk) {
      final accent = resolveAccent(rawPastel);
      return Color.alphaBlend(
        accent.withValues(alpha: isDark ? 0.10 : 0.09),
        bgCard,
      );
    }
    if (isMonochrome || isDark) return bgCard;
    final accent = resolveAccent(rawPastel);
    return Color.alphaBlend(accent.withValues(alpha: 0.065), bgCard);
  }

  /// Soft badge fill for rounded-square icon tiles.
  Color iconTileFill(Color rawPastel) {
    if (isMonochrome) return bgSubtle;
    final accent = resolveAccent(rawPastel);
    return accent.withValues(alpha: isDark ? 0.16 : 0.15);
  }

  /// High-contrast text/icon ink guaranteed readable on top of [resolvedAccent].
  Color inkOnAccent(Color resolvedAccent) {
    if (isMonochrome) return onPrimary;
    return resolvedAccent.computeLuminance() > 0.45
        ? const Color(0xFF111214)
        : const Color(0xFFFFFFFF);
  }

  /// Returns a theme-calibrated heatmap tile color for levels 0..4.
  Color heatmapTile(Color rawPastel, int level) {
    final clamped = level.clamp(0, 4);
    if (clamped == 0) {
      if (isMonochrome) return bgSubtle;
      if (!isDark) {
        final accent = resolveAccent(rawPastel);
        return Color.alphaBlend(accent.withValues(alpha: 0.10), bgCard);
      }
      return bgSubtle;
    }

    final accent = resolveAccent(rawPastel);
    if (isMonochrome) {
      return switch (clamped) {
        1 => accent.withValues(alpha: isDark ? 0.22 : 0.16),
        2 => accent.withValues(alpha: isDark ? 0.44 : 0.38),
        3 => accent.withValues(alpha: isDark ? 0.72 : 0.68),
        _ => accent,
      };
    }

    return switch (clamped) {
      1 => accent.withValues(alpha: isDark ? 0.24 : 0.26),
      2 => accent.withValues(alpha: isDark ? 0.48 : 0.50),
      3 => accent.withValues(alpha: isDark ? 0.74 : 0.76),
      _ => accent,
    };
  }

  @override
  KansoPalette copyWith({
    bool? isDark,
    bool? isMonochrome,
    bool? isInk,
    Color? bgCanvas,
    Color? bgCard,
    Color? bgSubtle,
    Color? bgElevated,
    Color? borderHairline,
    Color? cardShadow,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? primary,
    Color? onPrimary,
    Color? secondary,
    Color? tertiary,
    Color? danger,
    Color? invertedSurface,
    Color? onInvertedSurface,
    Color? seal,
  }) {
    return KansoPalette(
      isDark: isDark ?? this.isDark,
      isMonochrome: isMonochrome ?? this.isMonochrome,
      isInk: isInk ?? this.isInk,
      bgCanvas: bgCanvas ?? this.bgCanvas,
      bgCard: bgCard ?? this.bgCard,
      bgSubtle: bgSubtle ?? this.bgSubtle,
      bgElevated: bgElevated ?? this.bgElevated,
      borderHairline: borderHairline ?? this.borderHairline,
      cardShadow: cardShadow ?? this.cardShadow,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      secondary: secondary ?? this.secondary,
      tertiary: tertiary ?? this.tertiary,
      danger: danger ?? this.danger,
      invertedSurface: invertedSurface ?? this.invertedSurface,
      onInvertedSurface: onInvertedSurface ?? this.onInvertedSurface,
      seal: seal ?? _seal,
    );
  }

  @override
  KansoPalette lerp(ThemeExtension<KansoPalette>? other, double t) {
    if (other is! KansoPalette) return this;
    return KansoPalette(
      isDark: t < 0.5 ? isDark : other.isDark,
      isMonochrome: t < 0.5 ? isMonochrome : other.isMonochrome,
      isInk: t < 0.5 ? isInk : other.isInk,
      bgCanvas: Color.lerp(bgCanvas, other.bgCanvas, t)!,
      bgCard: Color.lerp(bgCard, other.bgCard, t)!,
      bgSubtle: Color.lerp(bgSubtle, other.bgSubtle, t)!,
      bgElevated: Color.lerp(bgElevated, other.bgElevated, t)!,
      borderHairline: Color.lerp(borderHairline, other.borderHairline, t)!,
      cardShadow: Color.lerp(cardShadow, other.cardShadow, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      tertiary: Color.lerp(tertiary, other.tertiary, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      invertedSurface: Color.lerp(invertedSurface, other.invertedSurface, t)!,
      onInvertedSurface:
          Color.lerp(onInvertedSurface, other.onInvertedSurface, t)!,
      seal: Color.lerp(seal, other.seal, t),
    );
  }
}

extension KansoPaletteContext on BuildContext {
  KansoPalette get kanso =>
      Theme.of(this).extension<KansoPalette>() ?? KansoPalette.pastelDark;
}
