import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/features/habits/domain/habit.dart';
import 'package:kanso/features/habits/domain/habit_day_summary.dart';

void main() {
  final at = DateTime(2026, 12, 1);
  Habit habit(String id, {List<int>? days, bool archived = false}) => Habit(
    id: id,
    name: id,
    parameterType: HabitParameterType.boolean,
    targetValue: 1,
    unit: '',
    category: 'Health',
    frequencyDays: days ?? const [1, 2, 3, 4, 5, 6, 7],
    isArchived: archived,
    createdAt: at,
    updatedAt: at,
  );
  HabitLog log(String habitId, {bool done = false, bool rest = false}) =>
      HabitLog(
        id: 'l$habitId',
        habitId: habitId,
        logDate: '2026-12-15',
        value: done ? 1 : 0,
        completed: done,
        isRest: rest,
        updatedAt: at,
      );

  test('counts rituals due and stamped today (Tuesday)', () {
    final summary = habitDaySummary(
      habits: [
        habit('walk'),
        habit('read'),
        habit('gym', days: const [1, 3, 5]), // not due on Tuesday
        habit('old', archived: true),
        habit('rest'),
      ],
      logsByHabit: {
        'walk': {'2026-12-15': log('walk', done: true)},
        'rest': {'2026-12-15': log('rest', rest: true)},
        'old': {'2026-12-15': log('old', done: true)},
      },
      today: DateTime(2026, 12, 15, 9),
    );
    expect(summary.stamped, 1);
    expect(summary.due, 2);
  });
}
