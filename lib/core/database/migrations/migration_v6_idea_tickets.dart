import 'package:sqflite/sqflite.dart';

/// Version 6 (Idea tickets): ideas get a stage (seed, sprout, bloom, let
/// go), where your head was, Thinking time answers, links to other ideas
/// and an outcome. Existing ideas become seeds; pins are kept.
Future<void> migrateToV6(Database db) async {
  const columns = [
    "stage TEXT NOT NULL DEFAULT 'seed'",
    "headspace TEXT NOT NULL DEFAULT ''",
    "prompt_why TEXT NOT NULL DEFAULT ''",
    "prompt_next TEXT NOT NULL DEFAULT ''",
    "prompt_stop TEXT NOT NULL DEFAULT ''",
    "links_json TEXT NOT NULL DEFAULT '[]'",
    "outcome TEXT NOT NULL DEFAULT ''",
  ];
  for (final column in columns) {
    await db.execute('ALTER TABLE idea_cards ADD COLUMN $column');
  }
}
