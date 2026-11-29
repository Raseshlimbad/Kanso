import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/kanso_providers.dart';
import '../../../core/utils/date_key.dart';
import '../domain/habit.dart';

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

class HabitsViewState {
  const HabitsViewState({
    required this.selectedDateKey,
    required this.habits,
    required this.logsByHabit,
  });

  final String selectedDateKey;
  final List<Habit> habits;

  /// Map of habitId -> (YYYY-MM-DD -> HabitLog).
  final Map<String, Map<String, HabitLog>> logsByHabit;

  HabitLog? logFor(String habitId, String dateKey) {
    return logsByHabit[habitId]?[dateKey];
  }

  int get completedOnSelectedDate {
    var count = 0;
    for (final habit in habits) {
      if (logFor(habit.id, selectedDateKey)?.completed ?? false) {
        count++;
      }
    }
    return count;
  }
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

  final totalCompletions = completedKeys.length;

  var currentStreak = 0;
  var cursor = normalizedToday;
  if (!completedKeys.contains(DateKey.fromDate(cursor))) {
    cursor = cursor.subtract(const Duration(days: 1));
  }
  while (completedKeys.contains(DateKey.fromDate(cursor))) {
    currentStreak++;
    cursor = cursor.subtract(const Duration(days: 1));
  }

  final sortedDates = completedKeys.map(DateKey.parse).toList()..sort();
  var bestStreak = 0;
  var run = 0;
  DateTime? previous;
  for (final date in sortedDates) {
    if (previous != null && date.difference(previous).inDays == 1) {
      run++;
    } else {
      run = 1;
    }
    if (run > bestStreak) bestStreak = run;
    previous = date;
  }

  final start30 = normalizedToday.subtract(const Duration(days: 29));
  final range30 = DateKey.rangeInclusive(start30, normalizedToday);
  final done30 = range30.where(completedKeys.contains).length;

  return HabitStreakSummary(
    currentStreak: currentStreak,
    bestStreak: bestStreak,
    totalCompletions: totalCompletions,
    completionRate30d: range30.isEmpty ? 0.0 : done30 / range30.length,
  );
}

final selectedHabitDateProvider = StateProvider<String>(
  (ref) => DateKey.today(),
);

final habitsControllerProvider =
    AsyncNotifierProvider<HabitsController, HabitsViewState>(
      HabitsController.new,
    );

class HabitsController extends AsyncNotifier<HabitsViewState> {
  @override
  Future<HabitsViewState> build() async {
    final selectedDate = ref.watch(selectedHabitDateProvider);
    return _load(selectedDate);
  }

  Future<HabitsViewState> _load(String selectedDate) async {
    final repo = ref.read(habitRepositoryProvider);
    final habits = await repo.getHabits();

    final today = DateTime.now();
    final end = DateKey.fromDate(DateTime(today.year, today.month + 1, 0));
    final logs = await repo.getLogsInRange('2020-01-01', end);

    final logsByHabit = <String, Map<String, HabitLog>>{};
    for (final log in logs) {
      logsByHabit.putIfAbsent(log.habitId, () => {})[log.logDate] = log;
    }

    return HabitsViewState(
      selectedDateKey: selectedDate,
      habits: habits,
      logsByHabit: logsByHabit,
    );
  }

  Future<void> refresh() async {
    final selectedDate = ref.read(selectedHabitDateProvider);
    state = AsyncValue.data(await _load(selectedDate));
  }

  Future<void> createHabit({
    required String name,
    String description = '',
    required String iconName,
    required String colorHex,
    required HabitParameterType parameterType,
    required double targetValue,
    required String unit,
    String category = 'Personal',
  }) async {
    final repo = ref.read(habitRepositoryProvider);
    await repo.createHabit(
      name: name,
      description: description,
      iconName: iconName,
      colorHex: colorHex,
      parameterType: parameterType,
      targetValue: targetValue,
      unit: unit,
      category: category,
    );
    await refresh();
  }

  Future<void> updateHabit(Habit habit) async {
    final repo = ref.read(habitRepositoryProvider);
    await repo.updateHabit(habit);
    await refresh();
  }

  Future<void> archiveHabit(String habitId) async {
    final repo = ref.read(habitRepositoryProvider);
    await repo.setArchived(habitId, archived: true);
    await refresh();
  }

  Future<void> deleteHabit(String habitId) async {
    final repo = ref.read(habitRepositoryProvider);
    await repo.deleteHabit(habitId);
    await refresh();
  }

  /// Single-tap register / unregister toggle for ANY habit parameter type.
  /// Marks complete at [habit.targetValue] when incomplete, or resets to 0.
  Future<void> toggleHabitCompletion(Habit habit, String dateKey) async {
    final repo = ref.read(habitRepositoryProvider);
    final current = state.valueOrNull?.logFor(habit.id, dateKey);
    final isCurrentlyDone = current?.completed ?? false;
    final nextValue = isCurrentlyDone ? 0.0 : habit.targetValue;
    await repo.upsertLog(
      habitId: habit.id,
      dateKey: dateKey,
      value: nextValue,
      completed: !isCurrentlyDone,
    );
    await refresh();
  }

  Future<void> logHabitValue({
    required Habit habit,
    required String dateKey,
    required double value,
  }) async {
    final repo = ref.read(habitRepositoryProvider);
    final clamped = value < 0 ? 0.0 : value;
    await repo.upsertLog(
      habitId: habit.id,
      dateKey: dateKey,
      value: clamped,
      completed: clamped >= habit.targetValue && clamped > 0,
    );
    await refresh();
  }

  Future<void> saveHabitNote({
    required Habit habit,
    required String dateKey,
    required String note,
  }) async {
    final repo = ref.read(habitRepositoryProvider);
    final existing = state.valueOrNull?.logFor(habit.id, dateKey);
    await repo.upsertLog(
      habitId: habit.id,
      dateKey: dateKey,
      value: existing?.value ?? 0.0,
      completed: existing?.completed ?? false,
      note: note.trim(),
    );
    await refresh();
  }
}
