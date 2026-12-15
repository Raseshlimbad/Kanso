import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/features/habits/presentation/screens/habits_screen.dart';
import 'package:kanso/features/settings/presentation/screens/settings_page_screen.dart';
import 'package:kanso/features/settings/presentation/screens/settings_screen.dart';

import '../../../../helpers/pump_kanso_app.dart';

void main() {
  testWidgets(
    'Settings lists five sub-pages; Appearance shows all three styles',
    (tester) async {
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
      for (final title in [
        'Appearance',
        'Sound & feel',
        'Data & backup',
        'Archived habits',
        'About & privacy',
      ]) {
        expect(find.text(title), findsOneWidget);
      }

      await tester.tap(find.text('Appearance'));
      await tester.pumpAndSettle();
      expect(find.byType(SettingsPageScreen), findsOneWidget);
      expect(find.text('Kanso Pastel'), findsWidgets);
      expect(find.text('Pure Monochrome'), findsOneWidget);
      expect(find.text('Kanso Ink'), findsOneWidget);
    },
  );

  testWidgets('Sound & feel has both switches and a button per sound', (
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
    await tester.tap(find.text('Sound & feel'));
    await tester.pumpAndSettle();

    expect(find.text('Sounds'), findsOneWidget);
    expect(find.text('Vibration'), findsOneWidget);
    for (final label in ['Tap', 'Stamp', 'Paper', 'Bell']) {
      expect(find.text(label), findsOneWidget);
    }
    // Turning sounds off works without a phone attached (no crash).
    await tester.tap(find.text('Sounds'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bell'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
