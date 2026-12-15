import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/core/ui/kanso_ui.dart';

import '../../helpers/pump_kanso_widget.dart';

void main() {
  testWidgets('KansoIconButton has a 48dp target, a label, and taps', (
    tester,
  ) async {
    var taps = 0;
    await pumpKansoWidget(
      tester,
      KansoIconButton(
        icon: Icons.tune_rounded,
        tooltip: 'Filter & sort habits',
        showBadge: true,
        onPressed: () => taps++,
      ),
    );

    final button = find.byType(KansoIconButton);
    expect(tester.getSize(button), const Size(48, 48));
    expect(find.byTooltip('Filter & sort habits'), findsOneWidget);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

    await tester.tap(button);
    expect(taps, 1);
  });
}
