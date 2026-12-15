import '../../habits/domain/habit.dart';

class HabitRangeStats {
  const HabitRangeStats({
    required this.habit,
    required this.totalDaysInRange,
    required this.completedDays,
    required this.totalLoggedValue,
    required this.averageLoggedValue,
    required this.longestStreakInRange,
    required this.notesCount,
  });

  final Habit habit;
  final int totalDaysInRange;
  final int completedDays;
  final double totalLoggedValue;
  final double averageLoggedValue;
  final int longestStreakInRange;
  final int notesCount;

  double get completionRate =>
      totalDaysInRange == 0 ? 0.0 : completedDays / totalDaysInRange;
}

/// Captures how a specific habit correlates with mood scores on days with
/// journal mood check-ins inside the selected range.
class HabitMoodInsight {
  const HabitMoodInsight({
    required this.habitName,
    required this.colorHex,
    required this.avgMoodWhenDone,
    required this.avgMoodWhenMissed,
    required this.sampleDays,
  });

  final String habitName;
  final String colorHex;
  final double avgMoodWhenDone;
  final double avgMoodWhenMissed;
  final int sampleDays;

  double get moodDelta => avgMoodWhenDone - avgMoodWhenMissed;
}

class DateRangeAnalytics {
  const DateRangeAnalytics({
    required this.startDate,
    required this.endDate,
    required this.totalDays,
    required this.overallCompletionRate,
    required this.habitStats,
    required this.dailyCompletionRates,
    required this.weekdayCompletionRates,
    required this.dailyMoodScores,
    required this.averageMoodScore,
    required this.journalEntriesCount,
    required this.ideasCapturedCount,
    required this.bestWeekday,
    this.topMoodInsight,
    this.ideaStageCounts = const {},
  });

  final String startDate;
  final String endDate;
  final int totalDays;
  final double overallCompletionRate;
  final List<HabitRangeStats> habitStats;

  /// Map of YYYY-MM-DD -> completion ratio (0.0 .. 1.0) across active habits.
  final Map<String, double> dailyCompletionRates;

  /// Map of ISO weekday (1 = Monday .. 7 = Sunday) -> average completion (0.0 .. 1.0).
  final Map<int, double> weekdayCompletionRates;

  /// Map of YYYY-MM-DD -> mood score (1..5) for days with mood logs.
  final Map<String, int> dailyMoodScores;

  final double? averageMoodScore;
  final int journalEntriesCount;
  final int ideasCapturedCount;

  /// ISO weekday (1 = Monday .. 7 = Sunday) with the highest average completion,
  /// or null when no logs exist in the range.
  final int? bestWeekday;

  final HabitMoodInsight? topMoodInsight;

  /// Ideas dumped in this window, counted by their stage today
  /// (`IdeaStage.name` -> count).
  final Map<String, int> ideaStageCounts;
}
