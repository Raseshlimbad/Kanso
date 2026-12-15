import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/core/ui/kanso_ui.dart';

import '../../helpers/pump_kanso_widget.dart';

void main() {
  testWidgets('KansoChip toggles, deletes, and keeps a 48dp target', (
    tester,
  ) async {
    bool? toggled;
    var deleted = false;
    await pumpKansoWidget(
      tester,
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          KansoChip(label: 'kanso', onSelected: (v) => toggled = v),
          KansoChip(label: 'Health', onDeleted: () => deleted = true),
        ],
      ),
    );

    await tester.tap(find.text('kanso'));
    expect(toggled, isTrue);
    await tester.tap(find.byIcon(Icons.cancel));
    expect(deleted, isTrue);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  });
}
