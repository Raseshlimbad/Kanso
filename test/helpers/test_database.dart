import 'package:kanso/core/database/kanso_database.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Opens a fresh, empty in-memory Kanso database for a test.
///
/// Each call returns an isolated database, so tests never share data.
/// Remember to `await db.close()` in `tearDown`.
Future<KansoDatabase> openTestDatabase() {
  sqfliteFfiInit();
  return KansoDatabase.openInMemory(factory: databaseFactoryFfi);
}
