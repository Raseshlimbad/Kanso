import 'package:sqflite/sqflite.dart';

import 'kanso_database.dart';

/// Encapsulates key-value reads and writes against the `app_preferences` table.
class PreferencesRepository {
  const PreferencesRepository(this._database);

  final KansoDatabase _database;

  Future<Map<String, String>> getAll() async {
    final rows = await _database.raw.query('app_preferences');
    return <String, String>{
      for (final row in rows)
        row['pref_key'] as String: row['pref_value'] as String,
    };
  }

  Future<void> setValue(String key, String value) async {
    await _database.raw.insert('app_preferences', {
      'pref_key': key,
      'pref_value': value,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }
}
