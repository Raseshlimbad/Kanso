import 'package:sqflite/sqflite.dart';

/// Version 3: adds `habits.category` (existing habits become 'Personal').
Future<void> migrateToV3(Database db) async {
  await db.execute(
    "ALTER TABLE habits ADD COLUMN category TEXT NOT NULL DEFAULT 'Personal'",
  );
}
