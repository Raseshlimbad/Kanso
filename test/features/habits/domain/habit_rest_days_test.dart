import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/features/habits/domain/habit.dart';
import 'package:kanso/features/habits/domain/habit_streaks.dart';

HabitLog _log(String day, {bool done = true, bool rest = false}) => HabitLog(
  id: day,
  habitId: 'h',
  logDate: day,
  value: done ? 1 : 0,
  completed: done,
  isRest: rest,
  updatedAt: DateTime(2026),
);

void main() {
  final today = DateTime(2026, 6, 15);
  final habit = Habit(
    id: 'h',
    name: 'Walk',
    createdAt: DateTime(2026),
    updatedAt: DateTime(2026),
  );

  test('a rest day bridges the streak without adding to it', () {
    final logs = {
      for (final l in [
        _log('2026-06-12'),
        _log('2026-06-13', done: false, rest: true),
        _log('2026-06-14'),
        _log('2026-06-15'),
      ])
        l.logDate: l,
    };
    final s = computeHabitStreaks(logs, referenceDate: today);
    expect(s.currentStreak, 3);
    expect(s.bestStreak, 3);
  });

  test('a rest day today keeps yesterday\'s streak alive', () {
    final logs = {
      for (final l in [
        _log('2026-06-13'),
        _log('2026-06-14'),
        _log('2026-06-15', done: false, rest: true),
      ])
        l.logDate: l,
    };
    expect(computeHabitStreaks(logs, referenceDate: today).currentStreak, 2);
  });

  test('a missed day without rest still breaks the streak', () {
    final logs = {
      for (final l in [
        _log('2026-06-12'),
        _log('2026-06-14'),
        _log('2026-06-15'),
      ])
        l.logDate: l,
    };
    final s = computeHabitStreaks(logs, referenceDate: today);
    expect(s.currentStreak, 2);
    expect(s.bestStreak, 2);
  });

  test('rest days left counts only this month', () {
    final logs = {
      for (final l in [
        _log('2026-05-30', done: false, rest: true),
        _log('2026-06-03', done: false, rest: true),
      ])
        l.logDate: l,
    };
    expect(restDaysLeftInMonth(habit, logs, reference: today), 1);
    expect(
      restDaysLeftInMonth(
        habit.copyWith(restDaysPerMonth: 0),
        logs,
        reference: today,
      ),
      0,
    );
  });

  test('time of day maps hours to morning, day and night', () {
    expect(
      HabitTimeOfDay.current(DateTime(2026, 1, 1, 7)),
      HabitTimeOfDay.morning,
    );
    expect(
      HabitTimeOfDay.current(DateTime(2026, 1, 1, 13)),
      HabitTimeOfDay.day,
    );
    expect(
      HabitTimeOfDay.current(DateTime(2026, 1, 1, 21)),
      HabitTimeOfDay.night,
    );
    expect(HabitTimeOfDay.fromName('nonsense'), HabitTimeOfDay.anytime);
  });

  test('habits and logs keep the new fields through the database map', () {
    final h = habit.copyWith(
      timeOfDay: HabitTimeOfDay.night,
      restDaysPerMonth: 4,
    );
    final back = Habit.fromMap(h.toMap());
    expect(back.timeOfDay, HabitTimeOfDay.night);
    expect(back.restDaysPerMonth, 4);
    final log = _log('2026-06-01', done: false, rest: true);
    expect(HabitLog.fromMap(log.toMap()).isRest, isTrue);
  });
}
