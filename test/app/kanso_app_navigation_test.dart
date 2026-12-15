import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/features/analytics/presentation/screens/analytics_screen.dart';
import 'package:kanso/features/journal/presentation/screens/journal_screen.dart';
import 'package:kanso/features/settings/presentation/screens/settings_page_screen.dart';

import '../helpers/pump_kanso_app.dart';

void main() {
  testWidgets(
    'KansoApp navigates across Habits, Filter, Ideas, Journal templates, Analytics, and Settings themes/fonts/icons',
    (tester) async {
      await pumpKansoApp(tester);

      expect(find.text('Today'), findsWidgets);
      expect(find.text('Start your daily rhythm'), findsOneWidget);

      // Open Filter & Sort bottom sheet on Habits
      await tester.tap(find.byTooltip('Filter & sort habits'));
      await tester.pumpAndSettle();
      expect(find.text('filter & sort.'), findsOneWidget);
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();

      // Navigate to Ideas
      await tester.tap(find.text('Ideas'));
      await tester.pumpAndSettle();
      expect(find.text('Kanso Pastel Widget'), findsOneWidget);
      expect(find.text('PINNED'), findsOneWidget);

      // Navigate to Journal and verify structured templates
      await tester.tap(find.text('Journal'));
      await tester.pumpAndSettle();
      expect(find.byType(JournalScreen), findsOneWidget);
      await tester.tap(find.byTooltip('More options'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Templates'));
      await tester.pumpAndSettle();
      expect(find.text('new entry.'), findsOneWidget);
      await tester.tap(find.text('Check-in'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      final journalScroll =
          find
              .descendant(
                of: find.byType(JournalScreen),
                matching: find.byType(Scrollable),
              )
              .first;
      await tester.scrollUntilVisible(
        find.text('WHAT WAS THE WEATHER INSIDE YOU?'),
        200,
        scrollable: journalScroll,
      );
      expect(find.text('WHAT WAS THE WEATHER INSIDE YOU?'), findsOneWidget);

      // Navigate to Analytics
      await tester.tap(find.text('Analytics'));
      await tester.pumpAndSettle();
      expect(find.text('Month'), findsOneWidget);
      expect(find.text('Consistency'), findsOneWidget);
      expect(find.text('75%'), findsWidgets);

      final analyticsScroll =
          find
              .descendant(
                of: find.byType(AnalyticsScreen),
                matching: find.byType(Scrollable),
              )
              .first;
      await tester.scrollUntilVisible(
        find.text('Daily Consistency Trend'),
        200,
        scrollable: analyticsScroll,
      );
      expect(find.text('Daily Consistency Trend'), findsOneWidget);

      // Navigate to Settings from Analytics and verify Themes, 5 Offline Fonts & App Icons
      await tester.tap(
        find.descendant(
          of: find.byType(AnalyticsScreen),
          matching: find.byTooltip('Settings & backup'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Settings & Backup'), findsOneWidget);
      await tester.tap(find.text('Appearance'));
      await tester.pumpAndSettle();
      expect(find.text('Pure Monochrome'), findsOneWidget);
      expect(find.text('Auto (Device)'), findsOneWidget);

      await tester.tap(find.text('Pure Monochrome'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();

      final settingsScroll =
          find
              .descendant(
                of: find.byType(SettingsPageScreen),
                matching: find.byType(Scrollable),
              )
              .first;
      await tester.scrollUntilVisible(
        find.text('Kanso Geometric'),
        250,
        scrollable: settingsScroll,
      );
      expect(find.text('Kanso Geometric'), findsOneWidget);
      expect(find.text('Bricolage'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('APP ICON'),
        250,
        scrollable: settingsScroll,
      );
      expect(find.text('APP ICON'), findsOneWidget);

      // Back to the main list, then into Data & backup.
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Data & backup'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Save Local Backup Snapshot'),
        250,
        scrollable:
            find
                .descendant(
                  of: find.byType(SettingsPageScreen),
                  matching: find.byType(Scrollable),
                )
                .first,
      );
      expect(find.text('Save Local Backup Snapshot'), findsOneWidget);
    },
  );

  testWidgets('phone dock fits all tab labels at 200% text', (tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpKansoApp(tester);
    // Any overflow is reported by the framework and fails the test.
  });
}
