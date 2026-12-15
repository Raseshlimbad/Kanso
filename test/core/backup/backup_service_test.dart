import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/core/backup/backup_service.dart';
import 'package:kanso/core/database/kanso_database.dart';
import 'package:kanso/features/habits/data/habit_repository.dart';
import 'package:kanso/features/habits/domain/habit.dart';
import 'package:kanso/features/ideas/data/idea_repository.dart';
import 'package:kanso/features/journal/data/journal_repository.dart';

import '../../helpers/test_database.dart';

void main() {
  late KansoDatabase db;
  late BackupService backup;
  late HabitRepository habits;
  late IdeaRepository ideas;
  late JournalRepository journal;

  setUp(() async {
    db = await openTestDatabase();
    backup = BackupService(db);
    habits = HabitRepository(db);
    ideas = IdeaRepository(db);
    journal = JournalRepository(
      db,
      habitRepository: habits,
      ideaRepository: ideas,
    );
  });

  tearDown(() => db.close());

  Future<Map<String, List<Map<String, Object?>>>> dumpTables() async => {
    for (final t in ['habits', 'habit_logs', 'idea_cards', 'journal_entries'])
      t: await db.raw.query(t, orderBy: 'id'),
  };

  Future<void> seed() async {
    final read = await habits.createHabit(
      name: 'Read',
      parameterType: HabitParameterType.duration,
      targetValue: 30,
      unit: 'min',
      category: 'Growth',
    );
    await habits.upsertLog(
      habitId: read.id,
      dateKey: '2026-05-01',
      value: 42,
      note: 'Finished a chapter — "quotes" & émojis 🌱',
    );
    await ideas.createIdea(title: 'Garden', tags: const ['home', 'spring']);
    await journal.upsertEntry(
      dateKey: '2026-05-01',
      moodScore: 4,
      title: 'Line\nbreaks',
      bodyMarkdown: '# Heading\n- list',
    );
  }

  test('export → wipe → import (replace) gives back identical data', () async {
    await seed();
    final before = await dumpTables();
    final json = await backup.exportToJson();

    await backup.clearAllData();
    expect((await dumpTables()).values.every((rows) => rows.isEmpty), isTrue);

    final summary = await backup.importFromJson(json, replaceExisting: true);
    expect(summary.habitsCount, 1);
    expect(summary.habitLogsCount, 1);
    expect(summary.ideasCount, 1);
    expect(summary.journalsCount, 1);
    expect(await dumpTables(), before);
  });

  test('merge keeps data that is not in the backup', () async {
    await seed();
    final json = await backup.exportToJson();
    final habitId = (await habits.getHabits()).single.id;
    await habits.upsertLog(habitId: habitId, dateKey: '2026-05-02', value: 10);
    await ideas.createIdea(title: 'Newer idea');

    await backup.importFromJson(json, replaceExisting: false);

    final logDates =
        (await db.raw.query('habit_logs')).map((r) => r['log_date']).toSet();
    expect(logDates, {'2026-05-01', '2026-05-02'});
    expect(await db.raw.query('idea_cards'), hasLength(2));
  });

  test('inspect reads counts without changing anything', () async {
    await seed();
    final json = await backup.exportToJson();
    await backup.clearAllData();

    final summary = backup.inspectJson(json);
    expect(summary.schemaVersion, KansoDatabase.schemaVersion);
    expect(summary.habitsCount, 1);
    expect(await db.raw.query('habits'), isEmpty);
  });

  test('rejects text that is not a Kanso backup', () {
    expect(() => backup.inspectJson('not json'), throwsA(anything));
    expect(
      () => backup.inspectJson(
        jsonEncode({'app': 'Other', 'data': <String, Object?>{}}),
      ),
      throwsA(anything),
    );
  });
}
