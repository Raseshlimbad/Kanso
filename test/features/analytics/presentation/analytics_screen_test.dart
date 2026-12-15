import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/features/analytics/presentation/analytics_screen.dart';

import '../../../helpers/pump_kanso_app.dart';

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
}
