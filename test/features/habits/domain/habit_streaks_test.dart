import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/core/utils/date_key.dart';
import 'package:kanso/features/habits/domain/habit.dart';
import 'package:kanso/features/habits/domain/habit_streaks.dart';

/// Logs for [days] (YYYY-MM-DD), all completed unless listed in [missed].
Map<String, HabitLog> _logs(
  List<String> days, {
  List<String> missed = const [],
}) {
  return {
    for (final d in [...days, ...missed])
      d: HabitLog(
        id: d,
        habitId: 'h',
        logDate: d,
        value: missed.contains(d) ? 0 : 1,
        completed: !missed.contains(d),
        updatedAt: DateTime(2026),
      ),
  };
}

List<String> _run(DateTime from, int count) => [
  for (var i = 0; i < count; i++)
    DateKey.fromDate(DateTime(from.year, from.month, from.day + i)),
];

void main() {
  final today = DateTime(2026, 6, 15);

  test('no logs means zero everything', () {
    final s = computeHabitStreaks({}, referenceDate: today);
    expect(s.currentStreak, 0);
    expect(s.bestStreak, 0);
    expect(s.totalCompletions, 0);
    expect(s.completionRate30d, 0);
  });

  test('a streak ending today counts today', () {
    final s = computeHabitStreaks(
      _logs(_run(DateTime(2026, 6, 13), 3)),
      referenceDate: today,
    );
    expect(s.currentStreak, 3);
    expect(s.bestStreak, 3);
  });

  test('today not done yet keeps yesterday\'s streak alive', () {
    final s = computeHabitStreaks(
      _logs(_run(DateTime(2026, 6, 12), 3)),
      referenceDate: today,
    );
    expect(s.currentStreak, 3);
  });

  test('a missed day yesterday breaks the current streak', () {
    final s = computeHabitStreaks(
      _logs(_run(DateTime(2026, 6, 10), 4)),
      referenceDate: today,
    );
    expect(s.currentStreak, 0);
    expect(s.bestStreak, 4);
  });

  test('logged but not completed days do not count', () {
    final s = computeHabitStreaks(
      _logs(['2026-06-15'], missed: ['2026-06-14']),
      referenceDate: today,
    );
    expect(s.currentStreak, 1);
    expect(s.totalCompletions, 1);
  });

  test('best streak is the longest run, across month ends', () {
    final s = computeHabitStreaks(
      _logs([
        ..._run(DateTime(2026, 5, 29), 6),
        ..._run(DateTime(2026, 6, 14), 2),
      ]),
      referenceDate: today,
    );
    expect(s.bestStreak, 6);
    expect(s.currentStreak, 2);
    expect(s.totalCompletions, 8);
  });

  test('a streak runs through Feb 29 in a leap year', () {
    final s = computeHabitStreaks(
      _logs(_run(DateTime(2024, 2, 27), 4)),
      referenceDate: DateTime(2024, 3, 1),
    );
    expect(s.currentStreak, 4);
  });

  test('30-day rate only counts the last 30 days', () {
    final s = computeHabitStreaks(
      _logs([..._run(DateTime(2026, 5, 17), 30), '2026-01-01']),
      referenceDate: today,
    );
    expect(s.completionRate30d, 1.0);
    expect(s.totalCompletions, 31);
  });

  test('streaks survive daylight-saving switches', () {
    // March and November contain DST changes in many time zones.
    final march = computeHabitStreaks(
      _logs(_run(DateTime(2026, 3, 1), 31)),
      referenceDate: DateTime(2026, 3, 31),
    );
    expect(march.currentStreak, 31);
    expect(march.bestStreak, 31);

    final november = computeHabitStreaks(
      _logs(_run(DateTime(2026, 10, 20), 20)),
      referenceDate: DateTime(2026, 11, 8),
    );
    expect(november.currentStreak, 20);
    expect(november.bestStreak, 20);
  });
}
