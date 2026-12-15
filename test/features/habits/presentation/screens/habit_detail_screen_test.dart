import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/app/app.dart';
import 'package:kanso/core/router/app_router.dart';
import 'package:kanso/core/router/kanso_routes.dart';
import 'package:kanso/features/habits/presentation/controllers/habits_controller.dart';
import 'package:kanso/features/habits/presentation/screens/habit_detail_screen.dart';
import 'package:kanso/features/habits/presentation/widgets/habit_notes_feed.dart';
import 'package:kanso/features/habits/presentation/widgets/habit_stat_pills.dart';

import '../../../../helpers/fake_controllers.dart';
import '../../../../helpers/pump_kanso_app.dart';

void main() {
  testWidgets('detail screen shows stats, calendar card and notes feed', (
    tester,
  ) async {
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

    expect(find.byType(HabitDetailScreen), findsOneWidget);
    expect(find.text('Meditate'), findsWidgets);
    expect(find.byType(HabitStatPills), findsOneWidget);
    expect(find.text('1 days'), findsOneWidget);
    expect(find.byTooltip('Edit habit'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byType(HabitNotesFeed),
      300,
      scrollable:
          find
              .descendant(
                of: find.byType(HabitDetailScreen),
                matching: find.byType(Scrollable),
              )
              .first,
    );
    expect(find.text('NOTES'), findsOneWidget);
    expect(find.text('Ten calm minutes before work'), findsWidgets);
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
