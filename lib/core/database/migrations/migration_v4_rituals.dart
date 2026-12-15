import 'package:sqflite/sqflite.dart';

/// Version 4 (Kanso Ink): adds when in the day a habit belongs, its
/// monthly rest-day allowance, and rest-day marks on logs. Existing habits
/// become 'anytime' with 2 rest days a month; existing logs are not rest days.
Future<void> migrateToV4(Database db) async {
  await db.execute(
    "ALTER TABLE habits ADD COLUMN time_of_day TEXT NOT NULL DEFAULT 'anytime'",
  );
  await db.execute(
    'ALTER TABLE habits ADD COLUMN rest_days_per_month INTEGER NOT NULL DEFAULT 2',
  );
  await db.execute(
    'ALTER TABLE habit_logs ADD COLUMN is_rest INTEGER NOT NULL DEFAULT 0',
  );
}
