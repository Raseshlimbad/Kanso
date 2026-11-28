import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/app/app.dart';
import 'package:kanso/core/utils/date_key.dart';
import 'package:kanso/features/habits/domain/habit.dart';
import 'package:kanso/features/habits/presentation/habits_controller.dart';
import 'package:kanso/features/ideas/domain/idea_card.dart';
import 'package:kanso/features/ideas/presentation/ideas_controller.dart';

class _FakeHabitsController extends HabitsController {
  @override
  Future<HabitsViewState> build() async {
    return HabitsViewState(
      selectedDateKey: DateKey.today(),
      habits: const [],
      logsByHabit: const {},
    );
  }
}

class _FakeIdeasController extends IdeasController {
  @override
  Future<IdeasViewState> build() async {
    final now = DateTime(2026, 11, 28);
    final pinned = IdeaCard(
      id: 'i1',
      title: 'Kanso Pastel Widget',
      content: 'Mini home screen heatmap',
      tags: const ['kanso', 'ui'],
      isPinned: true,
      createdDate: '2026-11-28',
      createdAt: now,
      updatedAt: now,
    );
    return IdeasViewState(
      allIdeas: [pinned],
      filteredIdeas: [pinned],
      allTags: const ['kanso', 'ui'],
      searchQuery: '',
      selectedTag: null,
    );
  }
}

void main() {
  testWidgets(
    'KansoApp renders 4-tab navigation shell and navigates to Ideas',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            habitsControllerProvider.overrideWith(_FakeHabitsController.new),
            ideasControllerProvider.overrideWith(_FakeIdeasController.new),
          ],
          child: const KansoApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Habits'), findsWidgets);
      expect(find.text('Ideas'), findsOneWidget);
      expect(find.text('Journal'), findsOneWidget);
      expect(find.text('Analytics'), findsOneWidget);
      expect(find.text('Start your daily rhythm'), findsOneWidget);

      await tester.tap(find.text('Ideas'));
      await tester.pumpAndSettle();

      expect(find.text('Kanso Pastel Widget'), findsOneWidget);
      expect(find.text('PINNED'), findsOneWidget);
    },
  );

  test(
    'computeHabitStreaks calculates current, best, and 30d rate accurately',
    () {
      final now = DateTime(2026, 11, 28);
      HabitLog makeLog(String date, {bool completed = true}) {
        return HabitLog(
          id: date,
          habitId: 'h1',
          logDate: date,
          value: completed ? 1 : 0,
          completed: completed,
          updatedAt: now,
        );
      }

      final logs = <String, HabitLog>{
        '2026-11-20': makeLog('2026-11-20'),
        '2026-11-21': makeLog('2026-11-21'),
        '2026-11-22': makeLog('2026-11-22'),
        '2026-11-23': makeLog('2026-11-23'),
        '2026-11-27': makeLog('2026-11-27'),
        '2026-11-28': makeLog('2026-11-28'),
      };

      final summary = computeHabitStreaks(logs, referenceDate: now);
      expect(summary.currentStreak, 2);
      expect(summary.bestStreak, 4);
      expect(summary.totalCompletions, 6);
      expect(summary.completionRate30d, closeTo(6 / 30, 0.001));
    },
  );
}
