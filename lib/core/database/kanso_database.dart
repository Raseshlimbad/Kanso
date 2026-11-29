import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

/// Offline-first SQLite database for Kanso.
class KansoDatabase {
  KansoDatabase._(this._db);

  static const int schemaVersion = 3;
  static const String databaseFileName = 'kanso.db';

  final Database _db;

  Database get raw => _db;

  /// Opens the persistent on-device SQLite database.
  static Future<KansoDatabase> open() async {
    final docsDir = await getApplicationDocumentsDirectory();
    final dbPath = p.join(docsDir.path, databaseFileName);
    final db = await openDatabase(
      dbPath,
      version: schemaVersion,
      onConfigure: _onConfigure,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
    return KansoDatabase._(db);
  }

  /// Opens an isolated in-memory SQLite database (ideal for unit tests).
  static Future<KansoDatabase> openInMemory({
    required DatabaseFactory factory,
  }) async {
    final db = await factory.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: schemaVersion,
        onConfigure: _onConfigure,
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
      ),
    );
    return KansoDatabase._(db);
  }

  static Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  static Future<void> _onCreate(Database db, int version) async {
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
    await db.execute(
      'CREATE INDEX idx_habit_logs_date ON habit_logs (log_date)',
    );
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

    await _createPreferencesTable(db);
  }

  static Future<void> _onUpgrade(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      await _createPreferencesTable(db);
    }
    if (oldVersion < 3) {
      await db.execute(
        "ALTER TABLE habits ADD COLUMN category TEXT NOT NULL DEFAULT 'Personal'",
      );
    }
  }

  static Future<void> _createPreferencesTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS app_preferences (
        pref_key TEXT PRIMARY KEY,
        pref_value TEXT NOT NULL
      )
    ''');
  }

  Future<void> close() => _db.close();
}
