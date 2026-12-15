import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/features/habits/presentation/screens/habits_screen.dart';
import 'package:kanso/features/settings/presentation/screens/settings_screen.dart';

import '../../../../helpers/pump_kanso_app.dart';

void main() {
  testWidgets('Settings opens from Habits and shows both theme styles', (
    tester,
  ) async {
    await pumpKansoApp(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(HabitsScreen),
        matching: find.byTooltip('Settings & backup'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(find.text('Settings & Backup'), findsOneWidget);
    expect(find.text('Kanso Pastel'), findsWidgets);
    expect(find.text('Pure Monochrome'), findsOneWidget);
  });
}
