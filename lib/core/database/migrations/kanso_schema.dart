import 'package:sqflite/sqflite.dart';

import 'migration_v2_preferences.dart';

/// Creates every table at the latest schema version, for a brand-new
/// install. When you add a migration, change this to match what the
/// upgraded database looks like (the migration test checks they agree).
Future<void> createLatestSchema(Database db) async {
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
      category TEXT NOT NULL DEFAULT 'Personal',
      time_of_day TEXT NOT NULL DEFAULT 'anytime',
      rest_days_per_month INTEGER NOT NULL DEFAULT 2,
      reminder_minute INTEGER,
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
      is_rest INTEGER NOT NULL DEFAULT 0,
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
      stage TEXT NOT NULL DEFAULT 'seed',
      headspace TEXT NOT NULL DEFAULT '',
      prompt_why TEXT NOT NULL DEFAULT '',
      prompt_next TEXT NOT NULL DEFAULT '',
      prompt_stop TEXT NOT NULL DEFAULT '',
      links_json TEXT NOT NULL DEFAULT '[]',
      outcome TEXT NOT NULL DEFAULT '',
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

  await createPreferencesTable(db);
}
