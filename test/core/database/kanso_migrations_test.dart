import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/core/database/kanso_database.dart';
import 'package:kanso/core/database/migrations/kanso_migrations.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// The very first Kanso schema (version 1): no `habits.category` and no
/// `app_preferences` table. Frozen here on purpose; never edit it.
Future<void> _createV1Schema(Database db) async {
  await db.execute('''
    CREATE TABLE habits (
      id TEXT PRIMARY KEY,
      name TEXT NOT NULL,
      description TEXT NOT NULL DEFAULT '',
      icon_name TEXT NOT NULL DEFAULT 'check_circle',
      color_hex TEXT NOT NULL DEFAULT '#A8D5BA',
      parameter_type TEXT NOT NULL DEFAULT 'boolean',
      target_value REAL NOT NULL DEFAULT 1.0,
      unit TEXT NOT NULL DEFAULT '',
      frequency_days TEXT NOT NULL DEFAULT '1,2,3,4,5,6,7',
      is_archived INTEGER NOT NULL DEFAULT 0,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL
    )
  ''');
  await db.execute('''
    CREATE TABLE habit_logs (
      id TEXT PRIMARY KEY,
      habit_id TEXT NOT NULL,
      log_date TEXT NOT NULL,
      value REAL NOT NULL DEFAULT 0.0,
      completed INTEGER NOT NULL DEFAULT 0,
      note TEXT,
      updated_at TEXT NOT NULL,
      FOREIGN KEY (habit_id) REFERENCES habits (id) ON DELETE CASCADE,
      UNIQUE (habit_id, log_date)
    )
  ''');
  await db.execute('CREATE INDEX idx_habit_logs_date ON habit_logs (log_date)');
  await db.execute(
    'CREATE INDEX idx_habit_logs_habit_date ON habit_logs (habit_id, log_date)',
  );
  await db.execute('''
    CREATE TABLE idea_cards (
      id TEXT PRIMARY KEY,
      title TEXT NOT NULL,
      content TEXT NOT NULL DEFAULT '',
      color_hex TEXT NOT NULL DEFAULT '#F6C6A5',
      tags_json TEXT NOT NULL DEFAULT '[]',
      is_pinned INTEGER NOT NULL DEFAULT 0,
      created_date TEXT NOT NULL,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL
    )
  ''');
  await db.execute(
    'CREATE INDEX idx_idea_cards_created_date ON idea_cards (created_date)',
  );
  await db.execute('''
    CREATE TABLE journal_entries (
      id TEXT PRIMARY KEY,
      entry_date TEXT NOT NULL UNIQUE,
      mood_score INTEGER,
      title TEXT NOT NULL DEFAULT '',
      body_markdown TEXT NOT NULL DEFAULT '',
      show_habits_snapshot INTEGER NOT NULL DEFAULT 1,
      show_ideas_snapshot INTEGER NOT NULL DEFAULT 1,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL
    )
  ''');
  await db.execute(
    'CREATE INDEX idx_journal_entries_date ON journal_entries (entry_date)',
  );
}

Future<void> _insertV1Data(Database db) async {
  const ts = '2025-06-01T08:00:00.000';
  await db.insert('habits', {
    'id': 'h1',
    'name': 'Walk',
    'created_at': ts,
    'updated_at': ts,
  });
  await db.insert('habit_logs', {
    'id': 'l1',
    'habit_id': 'h1',
    'log_date': '2025-06-01',
    'value': 1.0,
    'completed': 1,
    'note': 'Morning loop',
    'updated_at': ts,
  });
  await db.insert('idea_cards', {
    'id': 'i1',
    'title': 'Write more',
    'tags_json': '["life"]',
    'created_date': '2025-06-01',
    'created_at': ts,
    'updated_at': ts,
  });
  await db.insert('journal_entries', {
    'id': 'j1',
    'entry_date': '2025-06-01',
    'mood_score': 4,
    'body_markdown': 'A good day.',
    'created_at': ts,
    'updated_at': ts,
  });
}

/// Table name -> column descriptions, plus index names, for comparing
/// two databases' structure.
Future<Map<String, Object>> _describeSchema(Database db) async {
  final tables = await db.rawQuery(
    "SELECT name FROM sqlite_master WHERE type = 'table' "
    "AND name NOT LIKE 'sqlite_%' AND name != 'android_metadata' "
    'ORDER BY name',
  );
  final result = <String, Object>{};
  for (final row in tables) {
    final name = row['name']! as String;
    final cols = await db.rawQuery('PRAGMA table_info($name)');
    result[name] =
        cols
            .map(
              (c) =>
                  '${c['name']} ${c['type']} notnull=${c['notnull']} '
                  'default=${c['dflt_value']} pk=${c['pk']}',
            )
            .toList()
          ..sort();
  }
  final indexes = await db.rawQuery(
    "SELECT name FROM sqlite_master WHERE type = 'index' "
    "AND name NOT LIKE 'sqlite_%' ORDER BY name",
  );
  result['#indexes'] = indexes.map((r) => r['name']).toList();
  return result;
}

void main() {
  late Directory tempDir;

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('kanso_migration_');
  });

  tearDown(() async {
    await tempDir.delete(recursive: true);
  });

  Future<String> createOldDatabase(int version) async {
    final path = p.join(tempDir.path, 'kanso_v$version.db');
    final db = await databaseFactoryFfi.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: version,
        onCreate: (db, _) async {
          await _createV1Schema(db);
          await runKansoMigrations(db, 1, version);
        },
      ),
    );
    await _insertV1Data(db);
    await db.close();
    return path;
  }

  test('there is one migration step for every version after 1', () {
    expect(kansoMigrations.keys.toList()..sort(), [
      for (var v = 2; v <= KansoDatabase.schemaVersion; v++) v,
    ]);
  });

  for (var start = 1; start < KansoDatabase.schemaVersion; start++) {
    test('upgrading from version $start keeps every row', () async {
      final path = await createOldDatabase(start);

      final upgraded = await KansoDatabase.openWith(
        factory: databaseFactoryFfi,
        path: path,
      );
      addTearDown(upgraded.close);
      final db = upgraded.raw;

      expect(await db.getVersion(), KansoDatabase.schemaVersion);

      final habits = await db.query('habits');
      expect(habits, hasLength(1));
      expect(habits.single['name'], 'Walk');
      expect(habits.single['category'], 'Personal');
      expect(habits.single['time_of_day'], 'anytime');
      expect(habits.single['rest_days_per_month'], 2);
      expect(habits.single['reminder_minute'], isNull);

      final logs = await db.query('habit_logs');
      expect(logs.single['note'], 'Morning loop');
      expect(logs.single['is_rest'], 0);

      final ideas = await db.query('idea_cards');
      expect(ideas.single['title'], 'Write more');
      expect(ideas.single['stage'], 'seed');
      expect(ideas.single['links_json'], '[]');
      expect(ideas.single['outcome'], '');

      final journals = await db.query('journal_entries');
      expect(journals.single['body_markdown'], 'A good day.');

      // The preferences table exists and works after upgrading.
      await db.insert('app_preferences', {
        'pref_key': 'theme',
        'pref_value': 'pastel',
      });
      expect(await db.query('app_preferences'), hasLength(1));
    });
  }

  test('an upgraded database has the same structure as a new one', () async {
    final path = await createOldDatabase(1);
    final upgraded = await KansoDatabase.openWith(
      factory: databaseFactoryFfi,
      path: path,
    );
    addTearDown(upgraded.close);
    final fresh = await KansoDatabase.openInMemory(factory: databaseFactoryFfi);
    addTearDown(fresh.close);

    expect(
      await _describeSchema(upgraded.raw),
      await _describeSchema(fresh.raw),
    );
  });
}
