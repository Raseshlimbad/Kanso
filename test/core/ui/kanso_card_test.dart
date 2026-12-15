import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/core/ui/kanso_ui.dart';

import '../../helpers/pump_kanso_widget.dart';

void main() {
  testWidgets('KansoCard renders in every theme and reports taps', (
    tester,
  ) async {
    for (final (style, brightness) in kansoThemeCombos) {
      var taps = 0;
      await pumpKansoWidget(
        tester,
        KansoCard(onTap: () => taps++, child: const Text('Walking')),
        style: style,
        brightness: brightness,
      );
      await tester.tap(find.text('Walking'));
      expect(taps, 1, reason: '$style $brightness');
      expect(tester.takeException(), isNull);
    }
  });
}
