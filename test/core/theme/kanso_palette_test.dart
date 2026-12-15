import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/core/theme/kanso_appearance.dart';
import 'package:kanso/core/theme/kanso_colors.dart';
import 'package:kanso/features/habits/presentation/widgets/habit_icons.dart';

void main() {
  test(
    'Pure Monochrome inversion, 5 unique fonts, 18 pastel colors, and 8 app icons are configured',
    () {
      expect(KansoPalette.monochromeLight.isMonochrome, isTrue);
      expect(KansoPalette.monochromeDark.isMonochrome, isTrue);
      expect(KansoPalette.monochromeLight.primary, const Color(0xFF000000));
      expect(KansoPalette.monochromeDark.primary, const Color(0xFFFFFFFF));
      expect(
        KansoPalette.monochromeLight.resolveAccent(KansoColors.matchaSage),
        const Color(0xFF000000),
      );
      expect(
        KansoPalette.monochromeDark.resolveAccent(KansoColors.matchaSage),
        const Color(0xFFFFFFFF),
      );
      expect(KansoFontStyle.values.length, 5);
      expect(KansoAppIcon.values.length, 8);
      expect(habitPastelHexOptions.length, 18);
    },
  );
}
