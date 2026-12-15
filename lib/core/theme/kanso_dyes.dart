import 'package:material_ui/material_ui.dart';

/// Kanso Ink's natural dyes: vivid, earthy colours for habits and for the
/// parts of the day. Pass them through `context.kanso.resolveAccent` so
/// they adapt to every theme (black or white in Pure Monochrome).
abstract final class KansoDyes {
  static const Color teaGreen = Color(0xFF5E8F32);
  static const Color persimmon = Color(0xFFE0702A);
  static const Color indigo = Color(0xFF2E5AA7);
  static const Color plum = Color(0xFF8A4FA0);
  static const Color gold = Color(0xFFD99A1E);
  static const Color nightBlue = Color(0xFF3B4A8C);
  static const Color blossom = Color(0xFFD4688A);
  static const Color celadon = Color(0xFF3E9C8F);
  static const Color vermilion = Color(0xFFC23B22);

  /// Grey-brown of a cloudy day (journal weather only).
  static const Color stone = Color(0xFF6E6A5E);

  /// Stored hex values offered in the habit builder, with their names.
  static const List<(String, String)> named = [
    ('#2E5AA7', 'Indigo'),
    ('#5E8F32', 'Tea green'),
    ('#E0702A', 'Persimmon'),
    ('#D99A1E', 'Gold'),
    ('#8A4FA0', 'Plum'),
    ('#D4688A', 'Blossom pink'),
    ('#3E9C8F', 'Celadon'),
    ('#C23B22', 'Vermilion'),
    ('#3B4A8C', 'Night blue'),
  ];
}
