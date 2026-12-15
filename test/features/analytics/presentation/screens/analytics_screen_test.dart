import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/features/analytics/presentation/screens/analytics_screen.dart';

import '../../../../helpers/pump_kanso_app.dart';

void main() {
  testWidgets('Analytics tab opens and shows the monthly score', (
    tester,
  ) async {
    await pumpKansoApp(tester);
    await openTab(tester, 'Analytics');

    expect(find.byType(AnalyticsScreen), findsOneWidget);
    expect(find.text('Month'), findsOneWidget);
    expect(find.text('Consistency'), findsOneWidget);
    expect(find.text('75%'), findsWidgets);
  });

  testWidgets('shows the habit breakdown for the month', (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pumpKansoApp(tester);
    await openTab(tester, 'Analytics');

    expect(find.text('Daily Consistency Trend'), findsOneWidget);
    expect(find.text('Day-of-Week Rhythm'), findsOneWidget);
    expect(find.text('HABIT BREAKDOWN'), findsOneWidget);
    expect(find.text('Walking'), findsWidgets);

    // Each chart has a one-line text summary, and the score is announced.
    expect(find.textContaining('of habits done per day'), findsOneWidget);
    expect(find.textContaining('Strongest on'), findsOneWidget);
    expect(
      find.bySemanticsLabel(RegExp('Consistency score: 75%')),
      findsOneWidget,
    );
  });

  testWidgets('shows the Kanso score, sentences and ideas moved', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pumpKansoApp(tester);
    await openTab(tester, 'Analytics');

    expect(find.text('79'), findsOneWidget);
    expect(find.text('Steady, like a slow river.'), findsOneWidget);
    expect(find.text('+19 since October'), findsOneWidget);
    expect(
      find.text('Saturday is your strongest day at 90%. Monday dips to 60%.'),
      findsOneWidget,
    );
    expect(find.text('You wrote on 12 of 30 days.'), findsOneWidget);
    expect(find.text('Your ideas this month'), findsOneWidget);
    expect(find.text('5 seeds'), findsOneWidget);
    expect(find.text('1 bloom'), findsOneWidget);
  });

  testWidgets('Analytics fits a phone at 200% text', (tester) async {
    tester.view.physicalSize = const Size(390, 3200);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpKansoApp(tester);
    await openTab(tester, 'Analytics');
    await tester.tap(find.text('Custom range'));
    await tester.pumpAndSettle();
    // Any overflow is reported by the framework and fails the test.
  });

  testWidgets('Custom Range shows preset chips', (tester) async {
    await pumpKansoApp(tester);
    await openTab(tester, 'Analytics');

    await tester.tap(find.text('Custom range'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(ChoiceChip, '7D'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'YTD'), findsOneWidget);
  });
}
