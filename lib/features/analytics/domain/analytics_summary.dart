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

class DateRangeAnalytics {
  const DateRangeAnalytics({
    required this.startDate,
    required this.endDate,
    required this.totalDays,
    required this.overallCompletionRate,
    required this.habitStats,
    required this.dailyCompletionRates,
    required this.averageMoodScore,
    required this.journalEntriesCount,
    required this.ideasCapturedCount,
    required this.bestWeekday,
  });

  final String startDate;
  final String endDate;
  final int totalDays;
  final double overallCompletionRate;
  final List<HabitRangeStats> habitStats;

  /// Map of YYYY-MM-DD -> completion ratio (0.0 .. 1.0) across active habits.
  final Map<String, double> dailyCompletionRates;
  final double? averageMoodScore;
  final int journalEntriesCount;
  final int ideasCapturedCount;

  /// ISO weekday (1 = Monday .. 7 = Sunday) with the highest average completion,
  /// or null when no logs exist in the range.
  final int? bestWeekday;
}
