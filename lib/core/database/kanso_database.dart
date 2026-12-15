import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import 'migrations/kanso_migrations.dart';
import 'migrations/kanso_schema.dart';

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
  }) => openWith(factory: factory, path: inMemoryDatabasePath);

  /// Opens (creating or upgrading) the database at [path] with [factory].
  /// Used by tests to upgrade an old database file.
  static Future<KansoDatabase> openWith({
    required DatabaseFactory factory,
    required String path,
  }) async {
    final db = await factory.openDatabase(
      path,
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

  static Future<void> _onCreate(Database db, int version) =>
      createLatestSchema(db);

  static Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) =>
      runKansoMigrations(db, oldVersion, newVersion);

  Future<void> close() => _db.close();
}
