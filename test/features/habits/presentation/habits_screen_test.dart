import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/features/habits/presentation/habits_screen.dart';

import '../../../helpers/pump_kanso_app.dart';

void main() {
  testWidgets('Habits is the start screen and shows the empty state', (
    tester,
  ) async {
    await pumpKansoApp(tester);

    expect(find.byType(HabitsScreen), findsOneWidget);
    expect(find.text('Start your daily rhythm'), findsOneWidget);
    expect(find.byTooltip('Filter & sort habits'), findsOneWidget);
  });
}
