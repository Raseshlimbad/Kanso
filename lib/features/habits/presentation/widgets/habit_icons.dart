import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/kanso_colors.dart';

/// Curated icon options for habits in Kanso.
const Map<String, IconData> habitIconCatalog = {
  'check_circle': Icons.check_circle_outline_rounded,
  'self_improvement': Icons.self_improvement_rounded,
  'menu_book': Icons.menu_book_rounded,
  'water_drop': Icons.water_drop_outlined,
  'fitness_center': Icons.fitness_center_rounded,
  'directions_run': Icons.directions_run_rounded,
  'code': Icons.code_rounded,
  'bedtime': Icons.bedtime_outlined,
  'psychology': Icons.psychology_outlined,
  'edit_note': Icons.edit_note_rounded,
  'restaurant': Icons.restaurant_outlined,
  'music_note': Icons.music_note_rounded,
};

IconData habitIconFor(String name) {
  return habitIconCatalog[name] ?? Icons.check_circle_outline_rounded;
}

/// 18 curated pastel hex options arranged cleanly in 3 rows of 6 swatches.
const List<String> habitPastelHexOptions = [
  // Row 1 — Botanicals & Sky
  '#A8D5BA', // Matcha Sage
  '#9FE2BF', // Mint Dew
  '#9AD8D3', // Seafoam
  '#A5D1F3', // Powder Sky
  '#B4C5F7', // Periwinkle
  '#C7B8EA', // Soft Lavender
  // Row 2 — Warm Sunset & Citrus
  '#F2B5C4', // Blush Rose
  '#F7C5D8', // Sakura Pink
  '#F5A9A9', // Coral Mist
  '#F6C6A5', // Warm Peach
  '#F8D5A3', // Apricot Cream
  '#F4E1A1', // Buttercream
  // Row 3 — Earth, Lilac & Stone
  '#CBE2A4', // Pistachio
  '#DEC0F1', // Pale Lilac
  '#D7B5C8', // Dusty Mauve
  '#E5B49D', // Terracotta Clay
  '#DFD3C3', // Sand Linen
  '#BFCAD6', // Mist Slate
];

/// Every colour the habit builder offers: Kanso Ink's 9 natural dyes
/// first, then the 18 pastels.
const List<String> habitColorHexOptions = [
  '#2E5AA7',
  '#5E8F32',
  '#E0702A',
  '#D99A1E',
  '#8A4FA0',
  '#D4688A',
  '#3E9C8F',
  '#C23B22',
  '#3B4A8C',
  ...habitPastelHexOptions,
];

Color parseHexColor(String hex, {Color fallback = KansoColors.matchaSage}) {
  final cleaned = hex.replaceFirst('#', '').trim();
  if (cleaned.length == 6) {
    final parsed = int.tryParse('FF$cleaned', radix: 16);
    if (parsed != null) return Color(parsed);
  } else if (cleaned.length == 8) {
    final parsed = int.tryParse(cleaned, radix: 16);
    if (parsed != null) return Color(parsed);
  }
  return fallback;
}
