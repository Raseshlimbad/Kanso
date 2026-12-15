import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/core/ui/kanso_ui.dart';

import '../../helpers/pump_kanso_widget.dart';

void main() {
  testWidgets('showKansoSheet scrolls tall content without overflowing', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pumpKansoWidget(
      tester,
      Builder(
        builder:
            (context) => TextButton(
              onPressed:
                  () => showKansoSheet<void>(
                    context: context,
                    title: 'quick actions.',
                    builder:
                        (_) => Column(
                          children: [
                            for (var i = 0; i < 30; i++)
                              SizedBox(height: 48, child: Text('Row $i')),
                          ],
                        ),
                  ),
              child: const Text('Open'),
            ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.text('quick actions.'), findsOneWidget);
    expect(find.text('Row 0'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final sheetHeight = tester.getSize(find.byType(KansoSheetBody)).height;
    expect(sheetHeight, lessThanOrEqualTo(600 * 0.85 + 0.5));

    await tester.scrollUntilVisible(
      find.text('Row 29'),
      200,
      scrollable:
          find
              .descendant(
                of: find.byType(KansoSheetBody),
                matching: find.byType(Scrollable),
              )
              .first,
    );
    expect(find.text('Row 29'), findsOneWidget);
  });
}
