import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/core/database/kanso_database.dart';
import 'package:kanso/features/analytics/data/analytics_repository.dart';
import 'package:kanso/features/habits/data/habit_repository.dart';
import 'package:kanso/features/habits/domain/habit.dart';
import 'package:kanso/features/ideas/data/idea_repository.dart';
import 'package:kanso/features/journal/data/journal_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late KansoDatabase db;
  late HabitRepository habitRepo;
  late IdeaRepository ideaRepo;
  late JournalRepository journalRepo;
  late AnalyticsRepository analyticsRepo;

  setUpAll(() {
    sqfliteFfiInit();
  });

  setUp(() async {
    db = await KansoDatabase.openInMemory(factory: databaseFactoryFfi);
    habitRepo = HabitRepository(db);
    ideaRepo = IdeaRepository(db);
    journalRepo = JournalRepository(
      db,
      habitRepository: habitRepo,
      ideaRepository: ideaRepo,
    );
    analyticsRepo = AnalyticsRepository(
      habitRepository: habitRepo,
      ideaRepository: ideaRepo,
      journalRepository: journalRepo,
    );
  });

  tearDown(() async {
    await db.close();
  });

  test(
    'supports multi-parameter habits, heatmap levels, and per-day notes',
    () async {
      final reading = await habitRepo.createHabit(
        name: 'Deep Reading',
        parameterType: HabitParameterType.duration,
        targetValue: 30,
        unit: 'min',
        colorHex: '#A5D1F3',
      );

      expect(reading.heatmapLevelFor(0), 0);
      expect(reading.heatmapLevelFor(5), 1);
      expect(reading.heatmapLevelFor(15), 2);
      expect(reading.heatmapLevelFor(22), 3);
      expect(reading.heatmapLevelFor(30), 4);

      final partial = await habitRepo.upsertLog(
        habitId: reading.id,
        dateKey: '2026-11-28',
        value: 15,
        note: 'Read 15 min before lunch',
      );
      expect(partial.completed, isFalse);
      expect(partial.note, 'Read 15 min before lunch');

      final done = await habitRepo.upsertLog(
        habitId: reading.id,
        dateKey: '2026-11-28',
        value: 35,
      );
      expect(done.completed, isTrue);
      expect(done.note, 'Read 15 min before lunch');
    },
  );

  test(
    'auto-links daily habits, notes, and idea cards inside DailyJournalSnapshot',
    () async {
      final meditate = await habitRepo.createHabit(name: 'Morning Meditation');
      await habitRepo.upsertLog(
        habitId: meditate.id,
        dateKey: '2026-11-28',
        value: 1,
        note: 'Felt calm after 10 min breathing',
      );

      await ideaRepo.createIdea(
        title: 'Kanso widget idea',
        content: 'Mini pastel heatmap for home screen',
        tags: const ['kanso', 'ui'],
        createdDate: '2026-11-28',
      );

      await journalRepo.upsertEntry(
        dateKey: '2026-11-28',
        moodScore: 5,
        title: 'Focused Saturday',
        bodyMarkdown: 'Shipped Phase 1 cleanly.',
      );

      final snapshot = await journalRepo.getDailySnapshot('2026-11-28');
      expect(snapshot.entry?.moodScore, 5);
      expect(snapshot.completedHabitCount, 1);
      expect(snapshot.habits.first.hasNote, isTrue);
      expect(snapshot.ideas.length, 1);
      expect(snapshot.ideas.first.title, 'Kanso widget idea');
    },
  );

  test(
    'computes smart monthly and custom date-range analytics accurately',
    () async {
      final water = await habitRepo.createHabit(
        name: 'Hydration',
        parameterType: HabitParameterType.count,
        targetValue: 8,
        unit: 'glasses',
      );

      await habitRepo.upsertLog(
        habitId: water.id,
        dateKey: '2026-11-01',
        value: 8,
      );
      await habitRepo.upsertLog(
        habitId: water.id,
        dateKey: '2026-11-02',
        value: 10,
        note: 'Extra after workout',
      );
      await habitRepo.upsertLog(
        habitId: water.id,
        dateKey: '2026-11-03',
        value: 4,
      );

      await journalRepo.upsertEntry(dateKey: '2026-11-01', moodScore: 4);
      await journalRepo.upsertEntry(dateKey: '2026-11-02', moodScore: 5);
      await ideaRepo.createIdea(
        title: 'Analytics filter preset',
        createdDate: '2026-11-02',
      );

      final customRange = await analyticsRepo.getRangeAnalytics(
        start: DateTime(2026, 11, 1),
        end: DateTime(2026, 11, 4),
      );

      expect(customRange.totalDays, 4);
      expect(customRange.overallCompletionRate, closeTo(0.5, 0.001));
      expect(customRange.averageMoodScore, closeTo(4.5, 0.001));
      expect(customRange.journalEntriesCount, 2);
      expect(customRange.ideasCapturedCount, 1);

      final waterStats = customRange.habitStats.single;
      expect(waterStats.completedDays, 2);
      expect(waterStats.longestStreakInRange, 2);
      expect(waterStats.totalLoggedValue, 22);
      expect(waterStats.notesCount, 1);

      final monthly = await analyticsRepo.getMonthlyAnalytics(
        year: 2026,
        month: 11,
      );
      expect(monthly.totalDays, 30);
    },
  );
}
