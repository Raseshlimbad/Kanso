import '../../../core/utils/date_key.dart';
import '../../habits/data/habit_repository.dart';
import '../../habits/domain/habit.dart';
import '../../ideas/data/idea_repository.dart';
import '../../journal/data/journal_repository.dart';
import '../domain/analytics_summary.dart';

class AnalyticsRepository {
  AnalyticsRepository({
    required HabitRepository habitRepository,
    required IdeaRepository ideaRepository,
    required JournalRepository journalRepository,
  }) : _habitRepository = habitRepository,
       _ideaRepository = ideaRepository,
       _journalRepository = journalRepository;

  final HabitRepository _habitRepository;
  final IdeaRepository _ideaRepository;
  final JournalRepository _journalRepository;

  /// Smart Monthly Analysis for a given [year] and [month] (1..12).
  Future<DateRangeAnalytics> getMonthlyAnalytics({
    required int year,
    required int month,
  }) {
    final start = DateTime(year, month, 1);
    final end = DateTime(year, month + 1, 0);
    return getRangeAnalytics(start: start, end: end);
  }

  /// Custom Date-Range Analysis across any inclusive [start]..[end] window.
  Future<DateRangeAnalytics> getRangeAnalytics({
    required DateTime start,
    required DateTime end,
  }) async {
    final dateKeys = DateKey.rangeInclusive(start, end);
    final startKey = DateKey.fromDate(start);
    final endKey = DateKey.fromDate(end);

    if (dateKeys.isEmpty) {
      return DateRangeAnalytics(
        startDate: startKey,
        endDate: endKey,
        totalDays: 0,
        overallCompletionRate: 0.0,
        habitStats: const [],
        dailyCompletionRates: const {},
        averageMoodScore: null,
        journalEntriesCount: 0,
        ideasCapturedCount: 0,
        bestWeekday: null,
      );
    }

    final habits = await _habitRepository.getHabits();
    final logs = await _habitRepository.getLogsInRange(startKey, endKey);
    final ideas = await _ideaRepository.getIdeasInRange(startKey, endKey);
    final entries = await _journalRepository.getEntriesInRange(
      startKey,
      endKey,
    );

    final logsByHabit = <String, Map<String, HabitLog>>{};
    for (final log in logs) {
      logsByHabit.putIfAbsent(log.habitId, () => {})[log.logDate] = log;
    }

    final habitStats = <HabitRangeStats>[];
    var totalCompletedSlots = 0;
    final totalPossibleSlots = habits.length * dateKeys.length;

    for (final habit in habits) {
      final habitMap = logsByHabit[habit.id] ?? const <String, HabitLog>{};
      var completedDays = 0;
      var totalValue = 0.0;
      var loggedDays = 0;
      var notesCount = 0;
      var currentStreak = 0;
      var longestStreak = 0;

      for (final dayKey in dateKeys) {
        final log = habitMap[dayKey];
        if (log != null) {
          totalValue += log.value;
          if (log.value > 0) loggedDays++;
          if (log.note != null && log.note!.trim().isNotEmpty) {
            notesCount++;
          }
          if (log.completed) {
            completedDays++;
            currentStreak++;
            if (currentStreak > longestStreak) {
              longestStreak = currentStreak;
            }
          } else {
            currentStreak = 0;
          }
        } else {
          currentStreak = 0;
        }
      }

      totalCompletedSlots += completedDays;
      habitStats.add(
        HabitRangeStats(
          habit: habit,
          totalDaysInRange: dateKeys.length,
          completedDays: completedDays,
          totalLoggedValue: totalValue,
          averageLoggedValue: loggedDays == 0 ? 0.0 : totalValue / loggedDays,
          longestStreakInRange: longestStreak,
          notesCount: notesCount,
        ),
      );
    }

    final dailyCompletionRates = <String, double>{};
    final weekdaySums = <int, double>{};
    final weekdayCounts = <int, int>{};

    for (final dayKey in dateKeys) {
      var dayCompleted = 0;
      for (final habit in habits) {
        if (logsByHabit[habit.id]?[dayKey]?.completed ?? false) {
          dayCompleted++;
        }
      }
      final ratio = habits.isEmpty ? 0.0 : dayCompleted / habits.length;
      dailyCompletionRates[dayKey] = ratio;

      if (habits.isNotEmpty) {
        final weekday = DateKey.parse(dayKey).weekday;
        weekdaySums[weekday] = (weekdaySums[weekday] ?? 0.0) + ratio;
        weekdayCounts[weekday] = (weekdayCounts[weekday] ?? 0) + 1;
      }
    }

    int? bestWeekday;
    var bestWeekdayAvg = -1.0;
    for (final entry in weekdaySums.entries) {
      final count = weekdayCounts[entry.key] ?? 1;
      final avg = entry.value / count;
      if (avg > bestWeekdayAvg && avg > 0) {
        bestWeekdayAvg = avg;
        bestWeekday = entry.key;
      }
    }

    final moodScores =
        entries.map((e) => e.moodScore).whereType<int>().toList();
    final avgMood =
        moodScores.isEmpty
            ? null
            : moodScores.reduce((a, b) => a + b) / moodScores.length;

    return DateRangeAnalytics(
      startDate: startKey,
      endDate: endKey,
      totalDays: dateKeys.length,
      overallCompletionRate:
          totalPossibleSlots == 0
              ? 0.0
              : totalCompletedSlots / totalPossibleSlots,
      habitStats: habitStats,
      dailyCompletionRates: dailyCompletionRates,
      averageMoodScore: avgMood,
      journalEntriesCount: entries.length,
      ideasCapturedCount: ideas.length,
      bestWeekday: bestWeekday,
    );
  }
}
