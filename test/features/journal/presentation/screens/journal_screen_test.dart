import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/features/journal/presentation/screens/journal_screen.dart';
import 'package:kanso/features/journal/presentation/widgets/journal_editor_card.dart';

import '../../../../helpers/pump_kanso_app.dart';

void main() {
  Future<void> openMenuItem(WidgetTester tester, String label) async {
    await tester.tap(find.byTooltip('More options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  testWidgets('Journal puts the editor first and Day Snapshot below', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpKansoApp(tester);
    await openTab(tester, 'Journal');

    expect(find.byType(JournalScreen), findsOneWidget);
    final editorY = tester.getTopLeft(find.byType(JournalEditorCard)).dy;
    final snapshotY = tester.getTopLeft(find.text('Day Snapshot')).dy;
    expect(editorY, lessThan(snapshotY));

    // Closed by default: chips are hidden until the header is tapped.
    expect(find.widgetWithText(FilterChip, 'Ideas'), findsNothing);
    await tester.tap(find.text('Day Snapshot'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(FilterChip, 'Ideas'), findsOneWidget);
  });

  testWidgets('weather options are labelled for TalkBack', (tester) async {
    await pumpKansoApp(tester);
    await openTab(tester, 'Journal');
    expect(find.bySemanticsLabel('Weather: Sunny'), findsOneWidget);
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

    await openMenuItem(tester, 'Templates');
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

    await openMenuItem(tester, 'Past entries');
    expect(find.text('Journal History'), findsOneWidget);
    expect(find.text('No past journal entries yet.'), findsOneWidget);
  });

  testWidgets('Journal fits a phone at 200% text with Snapshot open', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpKansoApp(tester);
    await openTab(tester, 'Journal');
    await tester.tap(find.text('Day Snapshot'));
    await tester.pumpAndSettle();
    // Any overflow is reported by the framework and fails the test.
  });
}
