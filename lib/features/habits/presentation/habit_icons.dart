import 'package:flutter/material.dart';

import '../../../core/theme/kanso_colors.dart';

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

/// Curated Kanso Dark Pastel hex options.
const List<String> habitPastelHexOptions = [
  '#A8D5BA', // Matcha Sage
  '#C7B8EA', // Soft Lavender
  '#F6C6A5', // Warm Peach
  '#A5D1F3', // Powder Sky
  '#F2B5C4', // Blush Rose
  '#F4E1A1', // Buttercream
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
