import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/core/database/kanso_database.dart';
import 'package:kanso/features/analytics/data/analytics_repository.dart';
import 'package:kanso/features/habits/data/habit_repository.dart';
import 'package:kanso/features/ideas/data/idea_repository.dart';
import 'package:kanso/features/journal/data/journal_repository.dart';

import '../../../helpers/test_database.dart';

void main() {
  late KansoDatabase db;
  late HabitRepository habits;
  late JournalRepository journal;
  late AnalyticsRepository analytics;

  setUp(() async {
    db = await openTestDatabase();
    habits = HabitRepository(db);
    final ideas = IdeaRepository(db);
    journal = JournalRepository(
      db,
      habitRepository: habits,
      ideaRepository: ideas,
    );
    analytics = AnalyticsRepository(
      habitRepository: habits,
      ideaRepository: ideas,
      journalRepository: journal,
    );
  });

  tearDown(() => db.close());

  Future<void> done(String habitId, String day) =>
      habits.upsertLog(habitId: habitId, dateKey: day, value: 1);

  test('February has 29 days in a leap year and 28 otherwise', () async {
    final leap = await analytics.getMonthlyAnalytics(year: 2024, month: 2);
    expect(leap.totalDays, 29);
    expect(leap.endDate, '2024-02-29');

    final normal = await analytics.getMonthlyAnalytics(year: 2026, month: 2);
    expect(normal.totalDays, 28);
    expect(normal.endDate, '2026-02-28');
  });

  test('December ends on the 31st (month 13 rolls over correctly)', () async {
    final dec = await analytics.getMonthlyAnalytics(year: 2026, month: 12);
    expect(dec.startDate, '2026-12-01');
    expect(dec.endDate, '2026-12-31');
  });

  test('an end date before the start gives an empty result', () async {
    final result = await analytics.getRangeAnalytics(
      start: DateTime(2026, 5, 10),
      end: DateTime(2026, 5, 9),
    );
    expect(result.totalDays, 0);
    expect(result.habitStats, isEmpty);
    expect(result.bestWeekday, isNull);
  });

  test('a habit with no logs shows 0% and no streak', () async {
    await habits.createHabit(name: 'Stretch');
    final result = await analytics.getRangeAnalytics(
      start: DateTime(2026, 5, 1),
      end: DateTime(2026, 5, 7),
    );
    final stat = result.habitStats.single;
    expect(stat.completedDays, 0);
    expect(stat.completionRate, 0);
    expect(stat.longestStreakInRange, 0);
    expect(result.overallCompletionRate, 0);
    expect(result.bestWeekday, isNull);
  });

  test('a partial range only counts logs inside it', () async {
    final walk = await habits.createHabit(name: 'Walk');
    for (final day in [
      '2026-04-30',
      '2026-05-01',
      '2026-05-02',
      '2026-05-05',
    ]) {
      await done(walk.id, day);
    }

    final result = await analytics.getRangeAnalytics(
      start: DateTime(2026, 5, 1),
      end: DateTime(2026, 5, 4),
    );
    final stat = result.habitStats.single;
    expect(result.totalDays, 4);
    expect(stat.completedDays, 2);
    expect(stat.longestStreakInRange, 2);
    expect(result.overallCompletionRate, 0.5);
    expect(result.dailyCompletionRates['2026-05-03'], 0);
  });

  test('best weekday is the day with the highest completion', () async {
    final walk = await habits.createHabit(name: 'Walk');
    // 2026-05-04 and 2026-05-11 are Mondays.
    await done(walk.id, '2026-05-04');
    await done(walk.id, '2026-05-11');
    await done(walk.id, '2026-05-06');

    final result = await analytics.getRangeAnalytics(
      start: DateTime(2026, 5, 4),
      end: DateTime(2026, 5, 17),
    );
    expect(result.bestWeekday, DateTime.monday);
    expect(result.weekdayCompletionRates[DateTime.monday], 1.0);
    expect(result.weekdayCompletionRates[DateTime.wednesday], 0.5);
  });

  test('mood insight compares days a habit was done vs missed', () async {
    final walk = await habits.createHabit(name: 'Walk');
    await done(walk.id, '2026-05-01');
    await journal.upsertEntry(dateKey: '2026-05-01', moodScore: 5);
    await journal.upsertEntry(dateKey: '2026-05-02', moodScore: 2);

    final result = await analytics.getRangeAnalytics(
      start: DateTime(2026, 5, 1),
      end: DateTime(2026, 5, 2),
    );
    expect(result.averageMoodScore, 3.5);
    final insight = result.topMoodInsight!;
    expect(insight.habitName, 'Walk');
    expect(insight.avgMoodWhenDone, 5);
    expect(insight.avgMoodWhenMissed, 2);
  });
}
