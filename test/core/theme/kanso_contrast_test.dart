import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/core/theme/kanso_colors.dart';
import 'package:material_ui/material_ui.dart';

/// WCAG contrast ratio between two opaque colors.
double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  const palettes = {
    'Kanso Pastel · Light': KansoPalette.pastelLight,
    'Kanso Pastel · Dark': KansoPalette.pastelDark,
    'Pure Monochrome · Light': KansoPalette.monochromeLight,
    'Pure Monochrome · Dark': KansoPalette.monochromeDark,
    'Kanso Ink · Paper': KansoPalette.inkLight,
    'Kanso Ink · Ink night': KansoPalette.inkDark,
  };

  // WCAG AA for normal-size text (DESIGN.md §6.6).
  const minimum = 4.5;

  palettes.forEach((name, p) {
    test('$name: every text ink is readable on every surface', () {
      for (final (inkName, ink) in [
        ('primary', p.textPrimary),
        ('secondary', p.textSecondary),
        ('muted', p.textMuted),
      ]) {
        for (final (surfaceName, surface) in [
          ('canvas', p.bgCanvas),
          ('card', p.bgCard),
          ('subtle', p.bgSubtle),
        ]) {
          expect(
            _contrast(ink, surface),
            greaterThanOrEqualTo(minimum),
            reason: '$inkName text on $surfaceName',
          );
        }
      }
    });
  });
}
