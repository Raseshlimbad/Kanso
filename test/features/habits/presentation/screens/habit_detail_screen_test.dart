import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/app/app.dart';
import 'package:kanso/core/router/app_router.dart';
import 'package:kanso/core/router/kanso_routes.dart';
import 'package:kanso/features/habits/presentation/controllers/habits_controller.dart';
import 'package:kanso/features/habits/presentation/screens/habit_detail_screen.dart';
import 'package:kanso/features/habits/presentation/widgets/habit_calendar_view.dart';
import 'package:kanso/features/habits/presentation/widgets/habit_notes_feed.dart';
import 'package:kanso/features/habits/presentation/widgets/habit_selected_day_card.dart';
import 'package:kanso/features/habits/presentation/widgets/habit_stat_pills.dart';

import '../../../../helpers/fake_controllers.dart';
import '../../../../helpers/pump_kanso_app.dart';

void main() {
  Future<void> openMeditate(WidgetTester tester) async {
    await pumpKansoApp(
      tester,
      overrides: [
        habitsControllerProvider.overrideWith(FakeHabitsWithDataController.new),
      ],
    );
    final router = ProviderScope.containerOf(
      tester.element(find.byType(KansoApp)),
    ).read(appRouterProvider);
    router.go(
      KansoRoutes.habitDetail(FakeHabitsWithDataController.meditate.id),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('detail screen has Overview, Calendar and Notes tabs', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await openMeditate(tester);

    expect(find.byType(HabitDetailScreen), findsOneWidget);
    expect(find.text('Meditate'), findsWidgets);

    // Overview: today's card, streak pills and heatmap.
    expect(find.byType(HabitSelectedDayCard), findsOneWidget);
    expect(find.byType(HabitStatPills), findsOneWidget);
    expect(find.text('1 days'), findsOneWidget);

    // Calendar tab.
    await tester.tap(find.text('Calendar'));
    await tester.pumpAndSettle();
    expect(find.byType(HabitMonthlyCalendar), findsOneWidget);

    // Notes tab shows the count and the feed.
    await tester.tap(find.text('Notes (1)'));
    await tester.pumpAndSettle();
    expect(find.byType(HabitNotesFeed), findsOneWidget);
    expect(find.text('Ten calm minutes before work'), findsWidgets);
  });

  testWidgets('edit, archive and delete live in the ⋮ menu', (tester) async {
    await openMeditate(tester);
    expect(find.byTooltip('Edit habit'), findsNothing);

    await tester.tap(find.byTooltip('More options'));
    await tester.pumpAndSettle();
    expect(find.text('Edit habit'), findsOneWidget);
    expect(find.text('Archive habit'), findsOneWidget);
    expect(find.text('Delete habit'), findsOneWidget);

    await tester.tap(find.text('Delete habit'));
    await tester.pumpAndSettle();
    expect(find.text('Delete habit?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.byType(HabitDetailScreen), findsOneWidget);
  });

  testWidgets('detail screen fits a phone at 200% text', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await openMeditate(tester);
    // At 200% text the header is tall: scroll it away to reach the tabs.
    await tester.drag(find.byType(NestedScrollView), const Offset(0, -600));
    await tester.pumpAndSettle();
    for (final tab in ['Calendar', 'Notes (1)', 'Overview']) {
      await tester.tap(find.text(tab));
      await tester.pumpAndSettle();
    }
    // Any overflow is reported by the framework and fails the test.
  });

  testWidgets('unknown habit id shows "Habit not found"', (tester) async {
    await pumpKansoApp(tester);
    final router = ProviderScope.containerOf(
      tester.element(find.byType(KansoApp)),
    ).read(appRouterProvider);
    router.go(KansoRoutes.habitDetail('missing'));
    await tester.pumpAndSettle();
    expect(find.text('Habit not found'), findsOneWidget);
  });
}
