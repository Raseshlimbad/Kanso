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
        weekdayCompletionRates: const {},
        dailyMoodScores: const {},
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

    habitStats.sort((a, b) => b.completionRate.compareTo(a.completionRate));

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

    final weekdayCompletionRates = <int, double>{};
    int? bestWeekday;
    var bestWeekdayAvg = -1.0;
    for (var weekday = 1; weekday <= 7; weekday++) {
      final count = weekdayCounts[weekday] ?? 0;
      final avg = count == 0 ? 0.0 : (weekdaySums[weekday] ?? 0.0) / count;
      weekdayCompletionRates[weekday] = avg;
      if (avg > bestWeekdayAvg && avg > 0) {
        bestWeekdayAvg = avg;
        bestWeekday = weekday;
      }
    }

    final dailyMoodScores = <String, int>{};
    for (final entry in entries) {
      if (entry.moodScore != null) {
        dailyMoodScores[entry.entryDate] = entry.moodScore!;
      }
    }

    final moodValues = dailyMoodScores.values.toList();
    final avgMood =
        moodValues.isEmpty
            ? null
            : moodValues.reduce((a, b) => a + b) / moodValues.length;

    // Find the habit with the strongest positive mood lift across mood-logged days.
    HabitMoodInsight? topMoodInsight;
    if (dailyMoodScores.length >= 2) {
      for (final habit in habits) {
        final doneMoods = <int>[];
        final missedMoods = <int>[];
        for (final entry in dailyMoodScores.entries) {
          final isDone = logsByHabit[habit.id]?[entry.key]?.completed ?? false;
          if (isDone) {
            doneMoods.add(entry.value);
          } else {
            missedMoods.add(entry.value);
          }
        }
        if (doneMoods.isNotEmpty && missedMoods.isNotEmpty) {
          final avgDone = doneMoods.reduce((a, b) => a + b) / doneMoods.length;
          final avgMissed =
              missedMoods.reduce((a, b) => a + b) / missedMoods.length;
          final candidate = HabitMoodInsight(
            habitName: habit.name,
            colorHex: habit.colorHex,
            avgMoodWhenDone: avgDone,
            avgMoodWhenMissed: avgMissed,
            sampleDays: doneMoods.length + missedMoods.length,
          );
          if (topMoodInsight == null ||
              candidate.moodDelta > topMoodInsight.moodDelta) {
            topMoodInsight = candidate;
          }
        }
      }
    }

    final ideaStageCounts = <String, int>{};
    for (final idea in ideas) {
      final stage = idea.stage.name;
      ideaStageCounts[stage] = (ideaStageCounts[stage] ?? 0) + 1;
    }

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
      weekdayCompletionRates: weekdayCompletionRates,
      dailyMoodScores: dailyMoodScores,
      averageMoodScore: avgMood,
      journalEntriesCount: entries.length,
      ideasCapturedCount: ideas.length,
      bestWeekday: bestWeekday,
      topMoodInsight: topMoodInsight,
      ideaStageCounts: ideaStageCounts,
    );
  }
}
