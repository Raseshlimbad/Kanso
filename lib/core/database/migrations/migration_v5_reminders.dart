import 'package:sqflite/sqflite.dart';

/// Version 5 (Reminders): adds an optional daily reminder time to habits,
/// stored as minutes after midnight. Existing habits get no reminder.
Future<void> migrateToV5(Database db) async {
  await db.execute('ALTER TABLE habits ADD COLUMN reminder_minute INTEGER');
}
