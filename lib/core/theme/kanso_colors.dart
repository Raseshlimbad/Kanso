import 'package:flutter/material.dart';

/// Original "Kanso Dark Pastel" color tokens.
/// Calm sumi-ink dark foundation paired with soft pastel accents.
abstract final class KansoColors {
  // Surfaces & Ink
  static const Color bgCanvas = Color(0xFF0D0E11);
  static const Color bgCard = Color(0xFF15171C);
  static const Color bgSubtle = Color(0xFF1D2027);
  static const Color borderHairline = Color(0xFF282C35);

  // Typography
  static const Color textPrimary = Color(0xFFF2EFE9);
  static const Color textSecondary = Color(0xFF9A9FA8);
  static const Color textMuted = Color(0xFF5E6470);

  // Pastel Accent System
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

  /// Returns a shaded pastel tile color for heatmap levels 0..4.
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
