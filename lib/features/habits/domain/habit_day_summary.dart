import 'habit.dart';

/// How many of today's rituals are stamped, for the home-screen widget.
({int stamped, int due}) habitDaySummary({
  required List<Habit> habits,
  required Map<String, Map<String, HabitLog>> logsByHabit,
  required DateTime today,
}) {
  final key =
      '${today.year.toString().padLeft(4, '0')}-'
      '${today.month.toString().padLeft(2, '0')}-'
      '${today.day.toString().padLeft(2, '0')}';
  var due = 0;
  var stamped = 0;
  for (final habit in habits) {
    if (habit.isArchived) continue;
    final days = habit.frequencyDays;
    if (days.isNotEmpty && !days.contains(today.weekday)) continue;
    final log = logsByHabit[habit.id]?[key];
    if (log?.isRest ?? false) continue;
    due++;
    if (log?.completed ?? false) stamped++;
  }
  return (stamped: stamped, due: due);
}
