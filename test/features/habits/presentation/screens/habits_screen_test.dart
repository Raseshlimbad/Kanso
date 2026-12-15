import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/features/habits/presentation/controllers/habits_controller.dart';
import 'package:kanso/features/habits/presentation/screens/habits_screen.dart';
import 'package:kanso/features/habits/presentation/widgets/ink_habit_card.dart';
import 'package:kanso/features/ideas/domain/idea_card.dart';
import 'package:kanso/features/ideas/presentation/controllers/seed_of_the_day_controller.dart';
import 'package:kanso/core/ui/kanso_ui.dart';
import 'package:kanso/features/habits/presentation/widgets/todays_read_card.dart';

import '../../../../helpers/fake_controllers.dart';
import '../../../../helpers/pump_kanso_app.dart';

void main() {
  testWidgets('Habits is the start screen and shows the empty state', (
    tester,
  ) async {
    await pumpKansoApp(tester);

    expect(find.byType(HabitsScreen), findsOneWidget);
    expect(find.text('Start your daily rhythm'), findsOneWidget);
    expect(find.text('Create your first habit'), findsOneWidget);
    expect(find.byTooltip('Filter & sort habits'), findsOneWidget);
  });

  testWidgets('shows a card per habit, the summary card, and filters', (
    tester,
  ) async {
    // Tall window so both habit cards are on screen at once.
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pumpKansoApp(
      tester,
      overrides: [
        habitsControllerProvider.overrideWith(FakeHabitsWithDataController.new),
      ],
    );

    expect(find.byType(InkHabitCard), findsNWidgets(2));
    expect(find.text('Meditate'), findsOneWidget);
    expect(find.text('Reading'), findsOneWidget);
    // Summary (category rings + Today's Read) is closed by default and
    // sits below the habit list.
    expect(find.text('Summary'), findsOneWidget);
    expect(find.text('1 of 2 done · 50%'), findsOneWidget);
    expect(find.byType(TodaysReadCard), findsNothing);
    await tester.tap(find.text('Summary'));
    await tester.pumpAndSettle();
    expect(find.byType(TodaysReadCard), findsOneWidget);
    await tester.tap(find.text('Summary'));
    await tester.pumpAndSettle();
    expect(find.byType(TodaysReadCard), findsNothing);

    // Filter to "Remaining": only the habit not done today stays.
    await tester.tap(find.byTooltip('Filter & sort habits'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'Remaining'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();

    expect(find.byType(InkHabitCard), findsOneWidget);
    expect(find.text('Reading'), findsOneWidget);

    // Clearing the filter brings both back.
    await tester.tap(find.text('Clear all'));
    await tester.pumpAndSettle();
    expect(find.byType(InkHabitCard), findsNWidgets(2));
  });

  testWidgets('done habits show the seal and the day meter counts them', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pumpKansoApp(
      tester,
      overrides: [
        habitsControllerProvider.overrideWith(FakeHabitsWithDataController.new),
      ],
    );

    // Meditate is done today: one seal, and the meter reads 1 of 2.
    expect(find.byType(KansoSealStamp), findsOneWidget);
    expect(find.bySemanticsLabel('1 of 2 habits stamped'), findsOneWidget);
    expect(find.byTooltip('Stamp Reading done'), findsOneWidget);
    expect(find.text('0 / 30 min'), findsOneWidget);
  });

  testWidgets('a part of the day folds and opens from its header', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pumpKansoApp(
      tester,
      overrides: [
        habitsControllerProvider.overrideWith(FakeHabitsWithDataController.new),
      ],
    );

    final header = find.bySemanticsLabel(RegExp(r'^Anytime, 1 of 2 done'));
    expect(header, findsOneWidget);
    expect(find.byType(InkHabitCard), findsNWidgets(2));
    await tester.tap(header);
    await tester.pumpAndSettle();
    expect(find.byType(InkHabitCard), findsNothing);
    await tester.tap(header);
    await tester.pumpAndSettle();
    expect(find.byType(InkHabitCard), findsNWidgets(2));
  });

  testWidgets('seed of the day brings back an older idea', (tester) async {
    final old = DateTime(2026, 1, 2);
    await pumpKansoApp(
      tester,
      overrides: [
        seedOfTheDayProvider.overrideWith(
          (ref) async => IdeaCard(
            id: 'seed',
            title: 'Weekend market stall',
            createdDate: '2026-01-02',
            createdAt: old,
            updatedAt: old,
          ),
        ),
      ],
    );

    expect(find.text('Weekend market stall'), findsOneWidget);
    expect(find.textContaining('SEED OF THE DAY'), findsOneWidget);
  });

  testWidgets('Today fits a phone at 200% text with Summary open', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await pumpKansoApp(
      tester,
      overrides: [
        habitsControllerProvider.overrideWith(FakeHabitsWithDataController.new),
      ],
    );
    await tester.scrollUntilVisible(find.text('Summary'), 300);
    await tester.tap(find.text('Summary'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
