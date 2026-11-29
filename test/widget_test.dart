import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/app/app.dart';
import 'package:kanso/core/backup/backup_service.dart';
import 'package:kanso/core/utils/date_key.dart';
import 'package:kanso/features/analytics/domain/analytics_summary.dart';
import 'package:kanso/features/analytics/presentation/analytics_controller.dart';
import 'package:kanso/features/habits/domain/habit.dart';
import 'package:kanso/features/habits/presentation/habits_controller.dart';
import 'package:kanso/features/ideas/domain/idea_card.dart';
import 'package:kanso/features/ideas/presentation/ideas_controller.dart';
import 'package:kanso/features/journal/domain/journal_entry.dart';
import 'package:kanso/features/journal/presentation/journal_controller.dart';
import 'package:kanso/features/settings/presentation/settings_controller.dart';

class _FakeHabitsController extends HabitsController {
  @override
  Future<HabitsViewState> build() async {
    return HabitsViewState(
      selectedDateKey: DateKey.today(),
      habits: const [],
      logsByHabit: const {},
    );
  }
}

class _FakeIdeasController extends IdeasController {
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
    );
  }
}

class _FakeJournalController extends JournalController {
  @override
  Future<JournalViewState> build() async {
    final now = DateTime(2026, 11, 28);
    final habit = Habit(
      id: 'h1',
      name: 'Walking',
      parameterType: HabitParameterType.duration,
      targetValue: 60,
      unit: 'min',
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
}

class _FakeAnalyticsController extends AnalyticsController {
  @override
  Future<DateRangeAnalytics> build() async {
    final now = DateTime(2026, 11, 28);
    final habit = Habit(
      id: 'h1',
      name: 'Walking',
      parameterType: HabitParameterType.duration,
      targetValue: 60,
      unit: 'min',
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
    );
  }
}

class _FakeSettingsController extends SettingsController {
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

void main() {
  testWidgets(
    'KansoApp navigates across Habits, Ideas, Journal, Analytics, and Settings',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            habitsControllerProvider.overrideWith(_FakeHabitsController.new),
            ideasControllerProvider.overrideWith(_FakeIdeasController.new),
            journalControllerProvider.overrideWith(_FakeJournalController.new),
            analyticsControllerProvider.overrideWith(
              _FakeAnalyticsController.new,
            ),
            settingsControllerProvider.overrideWith(
              _FakeSettingsController.new,
            ),
          ],
          child: const KansoApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Habits'), findsWidgets);
      expect(find.text('Start your daily rhythm'), findsOneWidget);

      await tester.tap(find.text('Ideas'));
      await tester.pumpAndSettle();
      expect(find.text('Kanso Pastel Widget'), findsOneWidget);
      expect(find.text('PINNED'), findsOneWidget);

      await tester.tap(find.text('Journal'));
      await tester.pumpAndSettle();
      expect(find.text('Day Snapshot'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('HOW DID TODAY FEEL?'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('HOW DID TODAY FEEL?'), findsOneWidget);

      await tester.tap(find.text('Analytics'));
      await tester.pumpAndSettle();
      expect(find.text('Monthly Analysis'), findsOneWidget);
      expect(find.text('Consistency'), findsOneWidget);
      expect(find.text('75%'), findsWidgets);
      await tester.scrollUntilVisible(
        find.text('Daily Consistency Trend'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Daily Consistency Trend'), findsOneWidget);

      await tester.tap(find.byTooltip('Settings & backup').first);
      await tester.pumpAndSettle();
      expect(find.text('Settings & Backup'), findsOneWidget);
      expect(find.text('Save Local Backup Snapshot'), findsOneWidget);
    },
  );

  test(
    'computeHabitStreaks calculates current, best, and 30d rate accurately',
    () {
      final now = DateTime(2026, 11, 28);
      HabitLog makeLog(String date, {bool completed = true}) {
        return HabitLog(
          id: date,
          habitId: 'h1',
          logDate: date,
          value: completed ? 1 : 0,
          completed: completed,
          updatedAt: now,
        );
      }

      final logs = <String, HabitLog>{
        '2026-11-20': makeLog('2026-11-20'),
        '2026-11-21': makeLog('2026-11-21'),
        '2026-11-22': makeLog('2026-11-22'),
        '2026-11-23': makeLog('2026-11-23'),
        '2026-11-27': makeLog('2026-11-27'),
        '2026-11-28': makeLog('2026-11-28'),
      };

      final summary = computeHabitStreaks(logs, referenceDate: now);
      expect(summary.currentStreak, 2);
      expect(summary.bestStreak, 4);
      expect(summary.totalCompletions, 6);
      expect(summary.completionRate30d, closeTo(6 / 30, 0.001));
    },
  );
}
