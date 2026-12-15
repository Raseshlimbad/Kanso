import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/app/app.dart';
import 'package:kanso/features/analytics/presentation/controllers/analytics_controller.dart';
import 'package:kanso/features/habits/presentation/controllers/habits_controller.dart';
import 'package:kanso/features/ideas/presentation/controllers/ideas_controller.dart';
import 'package:kanso/features/ideas/presentation/controllers/seed_of_the_day_controller.dart';
import 'package:kanso/features/journal/presentation/controllers/journal_controller.dart';
import 'package:kanso/features/settings/presentation/controllers/settings_controller.dart';

import 'fake_controllers.dart';

/// Overrides that swap every feature controller for its fake, so the app
/// shows fixed sample data and never touches a real database.
List<Override> fakeControllerOverrides() => [
  habitsControllerProvider.overrideWith(FakeHabitsController.new),
  ideasControllerProvider.overrideWith(FakeIdeasController.new),
  journalControllerProvider.overrideWith(FakeJournalController.new),
  analyticsControllerProvider.overrideWith(FakeAnalyticsController.new),
  settingsControllerProvider.overrideWith(FakeSettingsController.new),
  seedOfTheDayProvider.overrideWith((ref) async => null),
  previousAnalyticsProvider.overrideWith(fakePreviousAnalytics),
];

/// Starts the whole Kanso app inside a widget test and waits until it is idle.
///
/// Pass [overrides] to replace a fake with your own for a specific test; they
/// are applied after the defaults, so they win.
Future<void> pumpKansoApp(
  WidgetTester tester, {
  List<Override> overrides = const [],
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [...fakeControllerOverrides(), ...overrides],
      child: const KansoApp(),
    ),
  );
  await tester.pumpAndSettle();
}

/// Taps a bottom-navigation tab by its label and waits for the screen.
Future<void> openTab(WidgetTester tester, String label) async {
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}
