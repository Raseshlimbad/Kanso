import '../../../core/utils/date_key.dart';
import 'habit.dart';

/// Streak numbers shown on habit cards and the habit detail screen.
class HabitStreakSummary {
  const HabitStreakSummary({
    required this.currentStreak,
    required this.bestStreak,
    required this.totalCompletions,
    required this.completionRate30d,
  });

  final int currentStreak;
  final int bestStreak;
  final int totalCompletions;
  final double completionRate30d;
}

/// Computes current streak, best streak, total completions, and 30-day rate.
HabitStreakSummary computeHabitStreaks(
  Map<String, HabitLog> logsByDate, {
  DateTime? referenceDate,
}) {
  final today = referenceDate ?? DateTime.now();
  final normalizedToday = DateTime(today.year, today.month, today.day);

  final completedKeys =
      logsByDate.entries
          .where((e) => e.value.completed)
          .map((e) => e.key)
          .toSet();

  final totalCompletions = completedKeys.length;

  var currentStreak = 0;
  var cursor = normalizedToday;
  if (!completedKeys.contains(DateKey.fromDate(cursor))) {
    cursor = DateKey.addDays(cursor, -1);
  }
  while (completedKeys.contains(DateKey.fromDate(cursor))) {
    currentStreak++;
    cursor = DateKey.addDays(cursor, -1);
  }

  final sortedDates = completedKeys.map(DateKey.parse).toList()..sort();
  var bestStreak = 0;
  var run = 0;
  DateTime? previous;
  for (final date in sortedDates) {
    if (previous != null && DateKey.addDays(previous, 1) == date) {
      run++;
    } else {
      run = 1;
    }
    if (run > bestStreak) bestStreak = run;
    previous = date;
  }

  final start30 = DateKey.addDays(normalizedToday, -29);
  final range30 = DateKey.rangeInclusive(start30, normalizedToday);
  final done30 = range30.where(completedKeys.contains).length;

  return HabitStreakSummary(
    currentStreak: currentStreak,
    bestStreak: bestStreak,
    totalCompletions: totalCompletions,
    completionRate30d: range30.isEmpty ? 0.0 : done30 / range30.length,
  );
}
