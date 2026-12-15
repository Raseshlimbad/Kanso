import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/features/journal/presentation/screens/journal_screen.dart';

import '../../../../helpers/pump_kanso_app.dart';

void main() {
  testWidgets('Journal tab opens and shows the Day Snapshot', (tester) async {
    await pumpKansoApp(tester);
    await openTab(tester, 'Journal');

    expect(find.byType(JournalScreen), findsOneWidget);
    expect(find.text('Day Snapshot'), findsOneWidget);
    expect(find.byTooltip('Journal templates'), findsOneWidget);
  });

  testWidgets('picking a template fills the entry title and body', (
    tester,
  ) async {
    // Tall window so the editor card is built without scrolling.
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pumpKansoApp(tester);
    await openTab(tester, 'Journal');

    await tester.tap(find.byTooltip('Journal templates'));
    await tester.pumpAndSettle();
    expect(find.text('new entry.'), findsOneWidget);

    await tester.tap(find.text('Check-in'));
    await tester.pumpAndSettle();

    expect(find.text('new entry.'), findsNothing);
    expect(find.widgetWithText(TextField, 'Check-in'), findsOneWidget);
    expect(find.textContaining('Energy & mood right now'), findsOneWidget);
  });

  testWidgets('history sheet says when there are no past entries', (
    tester,
  ) async {
    await pumpKansoApp(tester);
    await openTab(tester, 'Journal');

    await tester.tap(find.byTooltip('Journal history'));
    await tester.pumpAndSettle();
    expect(find.text('Journal History'), findsOneWidget);
    expect(find.text('No past journal entries yet.'), findsOneWidget);
  });
}
