import 'package:sqflite/sqflite.dart';

import 'migration_v2_preferences.dart';
import 'migration_v3_habit_category.dart';
import 'migration_v4_rituals.dart';
import 'migration_v5_reminders.dart';
import 'migration_v6_idea_tickets.dart';

/// One upgrade step per schema version, keyed by the version it upgrades
/// *to*. To change the database:
/// 1. add `migration_vN_<what>.dart` with a `migrateToVN` function,
/// 2. add it here,
/// 3. bump `KansoDatabase.schemaVersion` to N,
/// 4. update `createLatestSchema` to match.
const Map<int, Future<void> Function(Database db)> kansoMigrations = {
  2: migrateToV2,
  3: migrateToV3,
  4: migrateToV4,
  5: migrateToV5,
  6: migrateToV6,
};

/// Runs every step after [oldVersion] up to and including [newVersion],
/// in order.
Future<void> runKansoMigrations(
  Database db,
  int oldVersion,
  int newVersion,
) async {
  for (var version = oldVersion + 1; version <= newVersion; version++) {
    final step = kansoMigrations[version];
    if (step == null) {
      throw StateError('No database migration to version $version');
    }
    await step(db);
  }
}
