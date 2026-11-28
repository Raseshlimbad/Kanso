import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/kanso_database.dart';
import '../../habits/data/habit_repository.dart';
import '../../habits/domain/habit.dart';
import '../../ideas/data/idea_repository.dart';
import '../domain/journal_entry.dart';

class JournalRepository {
  JournalRepository(
    this._database, {
    required HabitRepository habitRepository,
    required IdeaRepository ideaRepository,
    Uuid? uuid,
  }) : _habitRepository = habitRepository,
       _ideaRepository = ideaRepository,
       _uuid = uuid ?? const Uuid();

  final KansoDatabase _database;
  final HabitRepository _habitRepository;
  final IdeaRepository _ideaRepository;
  final Uuid _uuid;

  Database get _db => _database.raw;

  Future<JournalEntry?> getEntryForDate(String dateKey) async {
    final rows = await _db.query(
      'journal_entries',
      where: 'entry_date = ?',
      whereArgs: [dateKey],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return JournalEntry.fromMap(rows.first);
  }

  Future<List<JournalEntry>> getEntriesInRange(
    String startDate,
    String endDate,
  ) async {
    final rows = await _db.query(
      'journal_entries',
      where: 'entry_date >= ? AND entry_date <= ?',
      whereArgs: [startDate, endDate],
      orderBy: 'entry_date DESC',
    );
    return rows.map(JournalEntry.fromMap).toList();
  }

  Future<JournalEntry> upsertEntry({
    required String dateKey,
    int? moodScore,
    String? title,
    String? bodyMarkdown,
    bool? showHabitsSnapshot,
    bool? showIdeasSnapshot,
  }) async {
    final now = DateTime.now().toUtc();
    final existing = await getEntryForDate(dateKey);

    final entry = JournalEntry(
      id: existing?.id ?? _uuid.v4(),
      entryDate: dateKey,
      moodScore: moodScore ?? existing?.moodScore,
      title: title ?? existing?.title ?? '',
      bodyMarkdown: bodyMarkdown ?? existing?.bodyMarkdown ?? '',
      showHabitsSnapshot:
          showHabitsSnapshot ?? existing?.showHabitsSnapshot ?? true,
      showIdeasSnapshot:
          showIdeasSnapshot ?? existing?.showIdeasSnapshot ?? true,
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
    );

    await _db.insert(
      'journal_entries',
      entry.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return entry;
  }

  Future<void> deleteEntry(String dateKey) async {
    await _db.delete(
      'journal_entries',
      where: 'entry_date = ?',
      whereArgs: [dateKey],
    );
  }

  /// Automatically composes a day's habits, habit notes, idea cards, and
  /// journal entry into one unified [DailyJournalSnapshot].
  Future<DailyJournalSnapshot> getDailySnapshot(String dateKey) async {
    final entry = await getEntryForDate(dateKey);
    final habits = await _habitRepository.getHabits();
    final logs = await _habitRepository.getLogsForDate(dateKey);
    final ideas = await _ideaRepository.getIdeasByDate(dateKey);

    final logsByHabitId = <String, HabitLog>{
      for (final log in logs) log.habitId: log,
    };

    final habitItems =
        habits
            .map(
              (habit) => HabitDaySnapshotItem(
                habit: habit,
                log: logsByHabitId[habit.id],
              ),
            )
            .toList();

    return DailyJournalSnapshot(
      dateKey: dateKey,
      entry: entry,
      habits: habitItems,
      ideas: ideas,
    );
  }
}
