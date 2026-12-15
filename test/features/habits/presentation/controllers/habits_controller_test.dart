import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/features/habits/domain/habit.dart';
import 'package:kanso/features/habits/presentation/controllers/habits_controller.dart';

void main() {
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

  test('filterAndSortHabits filters by status/category and sorts by name', () {
    final now = DateTime(2026, 11, 28);
    final h1 = Habit(
      id: 'h1',
      name: 'Zazen',
      category: 'Mind',
      createdAt: now,
      updatedAt: now,
    );
    final h2 = Habit(
      id: 'h2',
      name: 'Alpha Walk',
      category: 'Health',
      createdAt: now,
      updatedAt: now,
    );
    final viewState = HabitsViewState(
      selectedDateKey: '2026-11-28',
      habits: [h1, h2],
      logsByHabit: {
        'h1': {
          '2026-11-28': HabitLog(
            id: 'l1',
            habitId: 'h1',
            logDate: '2026-11-28',
            value: 1,
            completed: true,
            updatedAt: now,
          ),
        },
      },
    );

    final sorted = filterAndSortHabits(
      viewState,
      '2026-11-28',
      const HabitFilterState(sortOrder: HabitSortOrder.nameAsc),
    );
    expect(sorted.map((h) => h.id).toList(), ['h2', 'h1']);

    final remaining = filterAndSortHabits(
      viewState,
      '2026-11-28',
      const HabitFilterState(status: HabitStatusFilter.remaining),
    );
    expect(remaining.map((h) => h.id).toList(), ['h2']);

    final byCategory = filterAndSortHabits(
      viewState,
      '2026-11-28',
      const HabitFilterState(category: 'Mind'),
    );
    expect(byCategory.map((h) => h.id).toList(), ['h1']);
  });
}
