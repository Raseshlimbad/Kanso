import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/app/app.dart';
import 'package:kanso/core/backup/backup_service.dart';
import 'package:kanso/core/theme/kanso_appearance.dart';
import 'package:kanso/core/theme/kanso_colors.dart';
import 'package:kanso/core/utils/date_key.dart';
import 'package:kanso/features/analytics/domain/analytics_summary.dart';
import 'package:kanso/features/analytics/presentation/analytics_controller.dart';
import 'package:kanso/features/analytics/presentation/analytics_screen.dart';
import 'package:kanso/features/habits/domain/habit.dart';
import 'package:kanso/features/habits/presentation/habit_icons.dart';
import 'package:kanso/features/habits/presentation/habits_controller.dart';
import 'package:kanso/features/ideas/domain/idea_card.dart';
import 'package:kanso/features/ideas/presentation/ideas_controller.dart';
import 'package:kanso/features/journal/domain/journal_entry.dart';
import 'package:kanso/features/journal/presentation/journal_controller.dart';
import 'package:kanso/features/journal/presentation/journal_screen.dart';
import 'package:kanso/features/settings/presentation/settings_controller.dart';
import 'package:kanso/features/settings/presentation/settings_screen.dart';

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
    'KansoApp navigates across Habits, Filter, Ideas, Journal templates, Analytics, and Settings themes/fonts/icons',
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

      // Open Filter & Sort bottom sheet on Habits
      await tester.tap(find.byTooltip('Filter & sort habits'));
      await tester.pumpAndSettle();
      expect(find.text('filter & sort.'), findsOneWidget);
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();

      // Navigate to Ideas
      await tester.tap(find.text('Ideas'));
      await tester.pumpAndSettle();
      expect(find.text('Kanso Pastel Widget'), findsOneWidget);
      expect(find.text('PINNED'), findsOneWidget);

      // Navigate to Journal and verify structured templates
      await tester.tap(find.text('Journal'));
      await tester.pumpAndSettle();
      expect(find.text('Day Snapshot'), findsOneWidget);
      await tester.tap(find.byTooltip('Journal templates'));
      await tester.pumpAndSettle();
      expect(find.text('new entry.'), findsOneWidget);
      await tester.tap(find.text('Check-in'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      final journalScroll =
          find
              .descendant(
                of: find.byType(JournalScreen),
                matching: find.byType(Scrollable),
              )
              .first;
      await tester.scrollUntilVisible(
        find.text('HOW DID TODAY FEEL?'),
        200,
        scrollable: journalScroll,
      );
      expect(find.text('HOW DID TODAY FEEL?'), findsOneWidget);

      // Navigate to Analytics
      await tester.tap(find.text('Analytics'));
      await tester.pumpAndSettle();
      expect(find.text('Monthly Analysis'), findsOneWidget);
      expect(find.text('Consistency'), findsOneWidget);
      expect(find.text('75%'), findsWidgets);

      final analyticsScroll =
          find
              .descendant(
                of: find.byType(AnalyticsScreen),
                matching: find.byType(Scrollable),
              )
              .first;
      await tester.scrollUntilVisible(
        find.text('Daily Consistency Trend'),
        200,
        scrollable: analyticsScroll,
      );
      expect(find.text('Daily Consistency Trend'), findsOneWidget);

      // Navigate to Settings from Analytics and verify Themes, 5 Offline Fonts & App Icons
      await tester.tap(
        find.descendant(
          of: find.byType(AnalyticsScreen),
          matching: find.byTooltip('Settings & backup'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Settings & Backup'), findsOneWidget);
      expect(find.text('Pure Monochrome'), findsOneWidget);
      expect(find.text('Auto (Device)'), findsOneWidget);

      await tester.tap(find.text('Pure Monochrome'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();

      final settingsScroll =
          find
              .descendant(
                of: find.byType(SettingsScreen),
                matching: find.byType(Scrollable),
              )
              .first;
      await tester.scrollUntilVisible(
        find.text('Kanso Geometric'),
        250,
        scrollable: settingsScroll,
      );
      expect(find.text('Kanso Geometric'), findsOneWidget);
      expect(find.text('Bricolage'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('APP ICON · LAUNCHER STYLE'),
        250,
        scrollable: settingsScroll,
      );
      expect(find.text('APP ICON · LAUNCHER STYLE'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Save Local Backup Snapshot'),
        250,
        scrollable: settingsScroll,
      );
      expect(find.text('Save Local Backup Snapshot'), findsOneWidget);
    },
  );

  test(
    'Pure Monochrome inversion, 5 unique fonts, 18 pastel colors, and 8 app icons are configured',
    () {
      expect(KansoPalette.monochromeLight.isMonochrome, isTrue);
      expect(KansoPalette.monochromeDark.isMonochrome, isTrue);
      expect(KansoPalette.monochromeLight.primary, const Color(0xFF000000));
      expect(KansoPalette.monochromeDark.primary, const Color(0xFFFFFFFF));
      expect(
        KansoPalette.monochromeLight.resolveAccent(KansoColors.matchaSage),
        const Color(0xFF000000),
      );
      expect(
        KansoPalette.monochromeDark.resolveAccent(KansoColors.matchaSage),
        const Color(0xFFFFFFFF),
      );
      expect(KansoFontStyle.values.length, 5);
      expect(KansoAppIcon.values.length, 8);
      expect(habitPastelHexOptions.length, 18);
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

  test('filterAndSortHabits filters by status/category and sorts by name', () {
    final now = DateTime(2026, 11, 28);
    final h1 = Habit(
      id: 'h1',
      name: 'Zazen',
      category: 'Mind',
      createdAt: now,
      updatedAt: now,
    );
    final h2 = Habit(
      id: 'h2',
      name: 'Alpha Walk',
      category: 'Health',
      createdAt: now,
      updatedAt: now,
    );
    final viewState = HabitsViewState(
      selectedDateKey: '2026-11-28',
      habits: [h1, h2],
      logsByHabit: {
        'h1': {
          '2026-11-28': HabitLog(
            id: 'l1',
            habitId: 'h1',
            logDate: '2026-11-28',
            value: 1,
            completed: true,
            updatedAt: now,
          ),
        },
      },
    );

    final sorted = filterAndSortHabits(
      viewState,
      '2026-11-28',
      const HabitFilterState(sortOrder: HabitSortOrder.nameAsc),
    );
    expect(sorted.map((h) => h.id).toList(), ['h2', 'h1']);

    final remaining = filterAndSortHabits(
      viewState,
      '2026-11-28',
      const HabitFilterState(status: HabitStatusFilter.remaining),
    );
    expect(remaining.map((h) => h.id).toList(), ['h2']);

    final byCategory = filterAndSortHabits(
      viewState,
      '2026-11-28',
      const HabitFilterState(category: 'Mind'),
    );
    expect(byCategory.map((h) => h.id).toList(), ['h1']);
  });
}
