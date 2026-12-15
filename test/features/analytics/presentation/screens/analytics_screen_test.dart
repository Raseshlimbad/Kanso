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
    expect(find.text('Monthly Analysis'), findsOneWidget);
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
  });

  testWidgets('Custom Range shows preset chips', (tester) async {
    await pumpKansoApp(tester);
    await openTab(tester, 'Analytics');

    await tester.tap(find.text('Custom Range'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(ChoiceChip, '7D'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'YTD'), findsOneWidget);
  });
}
