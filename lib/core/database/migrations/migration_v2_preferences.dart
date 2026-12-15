import 'package:sqflite/sqflite.dart';

/// Version 2: adds the `app_preferences` key/value table (theme, font,
/// app icon and other appearance settings).
Future<void> migrateToV2(Database db) => createPreferencesTable(db);

/// Shared with [createLatestSchema] so new installs get the same table.
Future<void> createPreferencesTable(Database db) async {
  await db.execute('''
    CREATE TABLE IF NOT EXISTS app_preferences (
      pref_key TEXT PRIMARY KEY,
      pref_value TEXT NOT NULL
    )
  ''');
}
