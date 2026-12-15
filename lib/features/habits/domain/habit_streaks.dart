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
  // Rest days bridge a streak: they don't add to it and don't break it.
  final restKeys =
      logsByDate.entries
          .where((e) => e.value.isRest && !e.value.completed)
          .map((e) => e.key)
          .toSet();

  final totalCompletions = completedKeys.length;

  var currentStreak = 0;
  var cursor = normalizedToday;
  final todayKey = DateKey.fromDate(cursor);
  if (!completedKeys.contains(todayKey) && !restKeys.contains(todayKey)) {
    cursor = DateKey.addDays(cursor, -1);
  }
  while (true) {
    final key = DateKey.fromDate(cursor);
    if (completedKeys.contains(key)) {
      currentStreak++;
    } else if (!restKeys.contains(key)) {
      break;
    }
    cursor = DateKey.addDays(cursor, -1);
  }

  final sortedDates = completedKeys.map(DateKey.parse).toList()..sort();
  var bestStreak = 0;
  var run = 0;
  DateTime? previous;
  for (final date in sortedDates) {
    if (previous != null && _onlyRestBetween(previous, date, restKeys)) {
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

/// True when every day strictly between [from] and [to] is a rest day
/// (also true when [to] is the day after [from]).
bool _onlyRestBetween(DateTime from, DateTime to, Set<String> restKeys) {
  var day = DateKey.addDays(from, 1);
  while (day.isBefore(to)) {
    if (!restKeys.contains(DateKey.fromDate(day))) return false;
    day = DateKey.addDays(day, 1);
  }
  return day == to;
}

/// Rest days [habit] may still take in the month of [reference].
int restDaysLeftInMonth(
  Habit habit,
  Map<String, HabitLog> logsByDate, {
  DateTime? reference,
}) {
  final now = reference ?? DateTime.now();
  final prefix =
      '${now.year.toString().padLeft(4, '0')}-'
      '${now.month.toString().padLeft(2, '0')}-';
  final used =
      logsByDate.entries
          .where((e) => e.key.startsWith(prefix) && e.value.isRest)
          .length;
  final left = habit.restDaysPerMonth - used;
  return left < 0 ? 0 : left;
}
