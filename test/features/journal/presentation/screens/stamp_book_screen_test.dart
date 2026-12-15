import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/core/router/kanso_routes.dart';
import 'package:kanso/features/journal/domain/journal_entry.dart';
import 'package:kanso/features/journal/domain/stamp_book.dart';
import 'package:kanso/features/journal/presentation/controllers/stamp_book_controller.dart';
import 'package:kanso/features/journal/presentation/screens/stamp_book_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/pump_kanso_app.dart';

StampBookMonth _book() {
  final at = DateTime(2026, 12, 1);
  JournalEntry entry(String date, int? mood, String body) => JournalEntry(
    id: date,
    entryDate: date,
    moodScore: mood,
    bodyMarkdown: body,
    createdAt: at,
    updatedAt: at,
  );
  return buildStampBook(
    year: 2026,
    month: 12,
    entries: [
      entry('2026-12-01', 4, 'Sunny walk by the river.'),
      entry('2026-12-02', 4, 'Good focus.'),
      entry('2026-12-08', 2, 'Rain and a slow start.'),
    ],
    todayKey: '2026-12-15',
  );
}

Future<void> _openStampBook(WidgetTester tester) async {
  await pumpKansoApp(
    tester,
    overrides: [stampBookProvider.overrideWith((ref) async => _book())],
  );
  await openTab(tester, 'Journal');
  await tester.tap(find.byTooltip('Stamp book'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('day ticket opens the stamp book with month stats', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pumpKansoApp(
      tester,
      overrides: [stampBookProvider.overrideWith((ref) async => _book())],
    );
    await openTab(tester, 'Journal');
    expect(find.textContaining('TICKET · 28 NOV'), findsOneWidget);
    expect(find.text('0 / 1 rituals stamped · 1 idea dumped'), findsOneWidget);

    await tester.tap(find.byTooltip('Stamp book'));
    await tester.pumpAndSettle();
    expect(find.byType(StampBookScreen), findsOneWidget);
    expect(find.text('stamps'), findsOneWidget);
    expect(find.text('sunny'), findsOneWidget);
    expect(find.text('in a row'), findsOneWidget);
  });

  testWidgets('tapping a stamped day shows its snippet', (tester) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _openStampBook(tester);

    await tester.tap(find.bySemanticsLabel(RegExp(r'^Day 8, Rainy')));
    await tester.pumpAndSettle();
    expect(find.text('TUE 8 DEC · RAINY'), findsOneWidget);
    expect(find.text('Rain and a slow start.'), findsOneWidget);
    expect(find.text('Open this day'), findsOneWidget);

    await tester.tap(find.text('Open this day'));
    await tester.pumpAndSettle();
    expect(find.byType(StampBookScreen), findsNothing);
  });

  testWidgets('stamp book fits a phone at 200% text', (tester) async {
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _openStampBook(tester);
    await tester.tap(find.bySemanticsLabel(RegExp(r'^Day 1, Sunny')));
    await tester.pumpAndSettle();
    // Any overflow is reported by the framework and fails the test.
  });

  test('stamp book route sits under the journal tab', () {
    expect(KansoRoutes.stampBook, '/journal/stamps');
  });
}
