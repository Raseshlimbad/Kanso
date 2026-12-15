import '../../../core/reminders/reminder_spec.dart';
import 'habit.dart';

/// Builds one daily reminder per habit that has a reminder time.
///
/// A habit that is already done (or resting) on [todayKey] stays quiet
/// today and rings again on its next scheduled day.
List<ReminderSpec> buildHabitReminders({
  required List<Habit> habits,
  required Map<String, Map<String, HabitLog>> logsByHabit,
  required String todayKey,
}) {
  final specs = <ReminderSpec>[];
  for (final habit in habits) {
    final minute = habit.reminderMinute;
    if (habit.isArchived || minute == null) continue;
    final today = logsByHabit[habit.id]?[todayKey];
    final settled = (today?.completed ?? false) || (today?.isRest ?? false);
    specs.add(
      ReminderSpec(
        id: reminderIdFor(habit.id),
        title: habit.name,
        body: _bodyFor(habit),
        minuteOfDay: minute,
        weekdays:
            habit.frequencyDays.isEmpty
                ? const [1, 2, 3, 4, 5, 6, 7]
                : habit.frequencyDays,
        skipDate: settled ? todayKey : null,
      ),
    );
  }
  return specs;
}

String _bodyFor(Habit habit) {
  final why = habit.description.trim();
  if (why.isNotEmpty) return why;
  return switch (habit.timeOfDay) {
    HabitTimeOfDay.morning =>
      'Your morning ritual is waiting. Tap to stamp it.',
    HabitTimeOfDay.day => 'A small moment for this today. Tap to stamp it.',
    HabitTimeOfDay.night => 'Before the day closes. Tap to stamp it.',
    HabitTimeOfDay.anytime => 'Whenever it fits today. Tap to stamp it.',
  };
}
