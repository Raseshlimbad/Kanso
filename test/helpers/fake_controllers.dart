import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kanso/core/backup/backup_service.dart';
import 'package:kanso/core/utils/date_key.dart';
import 'package:kanso/features/analytics/domain/analytics_summary.dart';
import 'package:kanso/features/analytics/presentation/controllers/analytics_controller.dart';
import 'package:kanso/features/habits/domain/habit.dart';
import 'package:kanso/features/habits/presentation/controllers/habits_controller.dart';
import 'package:kanso/features/ideas/domain/idea_card.dart';
import 'package:kanso/features/ideas/presentation/controllers/ideas_controller.dart';
import 'package:kanso/features/journal/domain/journal_entry.dart';
import 'package:kanso/features/journal/presentation/controllers/journal_controller.dart';
import 'package:kanso/features/settings/presentation/controllers/settings_controller.dart';

// Fake controllers that return fixed sample data, so widget tests run
// without a real database and always show the same content.

class FakeHabitsController extends HabitsController {
  @override
  Future<HabitsViewState> build() async {
    return HabitsViewState(
      selectedDateKey: DateKey.today(),
      habits: const [],
      logsByHabit: const {},
    );
  }
}

class FakeIdeasController extends IdeasController {
  @override
  Future<IdeasViewState> build() async {
    final now = DateTime(2026, 11, 28);
    final pinned = IdeaCard(
      id: 'i1',
      title: 'Kanso Pastel Widget',
      content: 'Mini home screen heatmap',
      tags: const ['kanso', 'ui'],
      isPinned: true,
      createdDate: '2026-11-28',
      createdAt: now,
      updatedAt: now,
    );
    return IdeasViewState(
      allIdeas: [pinned],
      filteredIdeas: [pinned],
      allTags: const ['kanso', 'ui'],
      searchQuery: '',
      selectedTag: null,
      stageFilter: ref.watch(ideaStageFilterProvider),
    );
  }
}

class FakeJournalController extends JournalController {
  @override
  Future<JournalViewState> build() async {
    final now = DateTime(2026, 11, 28);
    final habit = Habit(
      id: 'h1',
      name: 'Walking',
      parameterType: HabitParameterType.duration,
      targetValue: 60,
      unit: 'min',
      category: 'Health',
      createdAt: now,
      updatedAt: now,
    );
    final log = HabitLog(
      id: 'l1',
      habitId: 'h1',
      logDate: '2026-11-28',
      value: 45,
      completed: false,
      note: 'Walked 45 min at sunset',
      updatedAt: now,
    );
    final idea = IdeaCard(
      id: 'i1',
      title: 'Kanso Pastel Widget',
      content: 'Mini home screen heatmap',
      createdDate: '2026-11-28',
      createdAt: now,
      updatedAt: now,
    );

    return JournalViewState(
      selectedDateKey: '2026-11-28',
      snapshot: DailyJournalSnapshot(
        dateKey: '2026-11-28',
        habits: [HabitDaySnapshotItem(habit: habit, log: log)],
        ideas: [idea],
      ),
      recentEntries: const [],
    );
  }

  @override
  Future<void> saveEntry({
    required String dateKey,
    int? moodScore,
    String? title,
    String? bodyMarkdown,
    bool? showHabitsSnapshot,
    bool? showIdeasSnapshot,
  }) async {}
}

class FakeAnalyticsController extends AnalyticsController {
  @override
  Future<DateRangeAnalytics> build() async {
    final now = DateTime(2026, 11, 28);
    final habit = Habit(
      id: 'h1',
      name: 'Walking',
      parameterType: HabitParameterType.duration,
      targetValue: 60,
      unit: 'min',
      category: 'Health',
      createdAt: now,
      updatedAt: now,
    );
    return DateRangeAnalytics(
      startDate: '2026-11-01',
      endDate: '2026-11-30',
      totalDays: 30,
      overallCompletionRate: 0.75,
      habitStats: [
        HabitRangeStats(
          habit: habit,
          totalDaysInRange: 30,
          completedDays: 22,
          totalLoggedValue: 1320,
          averageLoggedValue: 60,
          longestStreakInRange: 9,
          notesCount: 4,
        ),
      ],
      dailyCompletionRates: const {'2026-11-01': 1.0, '2026-11-28': 0.75},
      weekdayCompletionRates: const {
        1: 0.60,
        2: 0.70,
        3: 0.74,
        4: 0.80,
        5: 0.72,
        6: 0.90,
        7: 0.65,
      },
      dailyMoodScores: const {'2026-11-28': 5},
      averageMoodScore: 4.5,
      journalEntriesCount: 12,
      ideasCapturedCount: 8,
      bestWeekday: 6,
      ideaStageCounts: const {'seed': 5, 'sprout': 2, 'bloom': 1},
    );
  }
}

/// The month before the fake analytics: 60% done, no weather (score 60).
Future<PreviousAnalytics> fakePreviousAnalytics(Ref ref) async {
  return const PreviousAnalytics(
    label: 'October',
    summary: DateRangeAnalytics(
      startDate: '2026-10-01',
      endDate: '2026-10-31',
      totalDays: 31,
      overallCompletionRate: 0.6,
      habitStats: [],
      dailyCompletionRates: {},
      weekdayCompletionRates: {},
      dailyMoodScores: {},
      averageMoodScore: null,
      journalEntriesCount: 0,
      ideasCapturedCount: 0,
      bestWeekday: null,
    ),
  );
}

class FakeSettingsController extends SettingsController {
  @override
  Future<SettingsViewState> build() async {
    return const SettingsViewState(
      overview: DataOverviewCounts(
        activeHabits: 3,
        archivedHabits: 0,
        habitLogs: 24,
        ideas: 7,
        journals: 10,
      ),
      archivedHabits: [],
      savedBackups: [],
    );
  }
}

/// Habits controller with one Yes/No habit ("Meditate") done today, with a
/// note, and one duration habit ("Reading"). Use it to test habit cards and
/// the detail screen.
class FakeHabitsWithDataController extends HabitsController {
  static final DateTime _now = DateTime(2026, 11, 28);

  static final Habit meditate = Habit(
    id: 'h-meditate',
    name: 'Meditate',
    category: 'Mind',
    createdAt: _now,
    updatedAt: _now,
  );

  static final Habit reading = Habit(
    id: 'h-reading',
    name: 'Reading',
    parameterType: HabitParameterType.duration,
    targetValue: 30,
    unit: 'min',
    category: 'Growth',
    createdAt: _now,
    updatedAt: _now,
  );

  @override
  Future<HabitsViewState> build() async {
    final today = DateKey.today();
    return HabitsViewState(
      selectedDateKey: today,
      habits: [meditate, reading],
      logsByHabit: {
        meditate.id: {
          today: HabitLog(
            id: 'l1',
            habitId: meditate.id,
            logDate: today,
            value: 1,
            completed: true,
            note: 'Ten calm minutes before work',
            updatedAt: _now,
          ),
        },
      },
    );
  }
}

/// Settings controller with one archived habit and one saved backup.
/// Records which actions were called so tests can check them.
class FakeSettingsWithDataController extends SettingsController {
  final List<String> unarchived = [];
  final List<String> deletedBackups = [];
  int resetCalls = 0;

  static final Habit archivedHabit = Habit(
    id: 'h-old',
    name: 'Cold showers',
    isArchived: true,
    createdAt: DateTime(2026, 11, 1),
    updatedAt: DateTime(2026, 11, 1),
  );

  @override
  Future<SettingsViewState> build() async {
    return SettingsViewState(
      overview: const DataOverviewCounts(
        activeHabits: 3,
        archivedHabits: 1,
        habitLogs: 24,
        ideas: 7,
        journals: 10,
      ),
      archivedHabits: [archivedHabit],
      savedBackups: [
        LocalBackupFile(
          filePath: '/tmp/kanso-backup-1.json',
          fileName: 'kanso-backup-1.json',
          modifiedAt: DateTime(2026, 12, 14, 9, 30),
          sizeBytes: 2048,
        ),
      ],
    );
  }

  @override
  Future<void> unarchiveHabit(String habitId) async => unarchived.add(habitId);

  @override
  Future<void> deleteLocalBackup(String filePath) async =>
      deletedBackups.add(filePath);

  @override
  Future<void> resetAllData() async => resetCalls++;
}
