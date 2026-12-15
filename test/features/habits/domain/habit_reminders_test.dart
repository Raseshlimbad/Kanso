import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/core/reminders/reminder_spec.dart';
import 'package:kanso/features/habits/domain/habit.dart';
import 'package:kanso/features/habits/domain/habit_reminders.dart';

Habit _habit(
  String id, {
  int? reminder,
  List<int> days = const [1, 2, 3, 4, 5, 6, 7],
  String why = '',
  bool archived = false,
}) {
  final now = DateTime.utc(2026, 12, 1);
  return Habit(
    id: id,
    name: 'Habit $id',
    description: why,
    frequencyDays: days,
    reminderMinute: reminder,
    timeOfDay: HabitTimeOfDay.morning,
    isArchived: archived,
    createdAt: now,
    updatedAt: now,
  );
}

HabitLog _log(String habitId, {bool done = false, bool rest = false}) {
  return HabitLog(
    id: 'log-$habitId',
    habitId: habitId,
    logDate: '2026-12-15',
    value: done ? 1 : 0,
    completed: done,
    isRest: rest,
    updatedAt: DateTime.utc(2026, 12, 15),
  );
}

void main() {
  const today = '2026-12-15';

  test('only habits with a reminder time get one', () {
    final specs = buildHabitReminders(
      habits: [_habit('a', reminder: 450), _habit('b')],
      logsByHabit: const {},
      todayKey: today,
    );
    expect(specs, hasLength(1));
    expect(specs.single.id, reminderIdFor('a'));
    expect(specs.single.minuteOfDay, 450);
    expect(specs.single.title, 'Habit a');
    expect(specs.single.skipDate, isNull);
  });

  test('a habit that is stamped or resting today stays quiet today', () {
    final specs = buildHabitReminders(
      habits: [
        _habit('done', reminder: 450),
        _habit('rest', reminder: 450),
        _habit('open', reminder: 450),
      ],
      logsByHabit: {
        'done': {today: _log('done', done: true)},
        'rest': {today: _log('rest', rest: true)},
        'open': {today: _log('open')},
      },
      todayKey: today,
    );
    expect(specs.map((s) => s.skipDate), [today, today, null]);
  });

  test('keeps the habit days and uses the why as the message', () {
    final spec =
        buildHabitReminders(
          habits: [
            _habit('a', reminder: 600, days: [1, 3, 5], why: 'Clear head'),
          ],
          logsByHabit: const {},
          todayKey: today,
        ).single;
    expect(spec.weekdays, [1, 3, 5]);
    expect(spec.body, 'Clear head');
  });

  test('archived habits never ring', () {
    expect(
      buildHabitReminders(
        habits: [_habit('a', reminder: 450, archived: true)],
        logsByHabit: const {},
        todayKey: today,
      ),
      isEmpty,
    );
  });

  test('reminder time survives a save and load', () {
    final habit = _habit('a', reminder: 1290);
    expect(Habit.fromMap(habit.toMap()).reminderMinute, 1290);
    expect(habit.copyWith(clearReminder: true).reminderMinute, isNull);
    expect(habit.copyWith(name: 'x').reminderMinute, 1290);
  });
}
