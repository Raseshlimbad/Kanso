import 'dart:convert';
import 'dart:io';

import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../database/kanso_database.dart';

class BackupSummary {
  const BackupSummary({
    required this.schemaVersion,
    required this.exportedAt,
    required this.habitsCount,
    required this.habitLogsCount,
    required this.ideasCount,
    required this.journalsCount,
  });

  final int schemaVersion;
  final DateTime exportedAt;
  final int habitsCount;
  final int habitLogsCount;
  final int ideasCount;
  final int journalsCount;
}

class LocalBackupFile {
  const LocalBackupFile({
    required this.filePath,
    required this.fileName,
    required this.modifiedAt,
    required this.sizeBytes,
  });

  final String filePath;
  final String fileName;
  final DateTime modifiedAt;
  final int sizeBytes;
}

class DataOverviewCounts {
  const DataOverviewCounts({
    required this.activeHabits,
    required this.archivedHabits,
    required this.habitLogs,
    required this.ideas,
    required this.journals,
  });

  final int activeHabits;
  final int archivedHabits;
  final int habitLogs;
  final int ideas;
  final int journals;
}

/// Offline-first JSON backup & restore service for Kanso.
class BackupService {
  BackupService(this._database);

  static const int backupFormatVersion = 1;

  final KansoDatabase _database;

  Database get _db => _database.raw;

  Future<DataOverviewCounts> getDataOverview() async {
    final activeHabits =
        Sqflite.firstIntValue(
          await _db.rawQuery(
            'SELECT COUNT(*) FROM habits WHERE is_archived = 0',
          ),
        ) ??
        0;
    final archivedHabits =
        Sqflite.firstIntValue(
          await _db.rawQuery(
            'SELECT COUNT(*) FROM habits WHERE is_archived = 1',
          ),
        ) ??
        0;
    final habitLogs =
        Sqflite.firstIntValue(
          await _db.rawQuery('SELECT COUNT(*) FROM habit_logs'),
        ) ??
        0;
    final ideas =
        Sqflite.firstIntValue(
          await _db.rawQuery('SELECT COUNT(*) FROM idea_cards'),
        ) ??
        0;
    final journals =
        Sqflite.firstIntValue(
          await _db.rawQuery('SELECT COUNT(*) FROM journal_entries'),
        ) ??
        0;

    return DataOverviewCounts(
      activeHabits: activeHabits,
      archivedHabits: archivedHabits,
      habitLogs: habitLogs,
      ideas: ideas,
      journals: journals,
    );
  }

  /// Exports all Kanso tables as a pretty-printed, schema-versioned JSON string.
  Future<String> exportToJson() async {
    final habits = await _db.query('habits', orderBy: 'created_at ASC');
    final habitLogs = await _db.query('habit_logs', orderBy: 'log_date ASC');
    final ideaCards = await _db.query('idea_cards', orderBy: 'created_at ASC');
    final journalEntries = await _db.query(
      'journal_entries',
      orderBy: 'entry_date ASC',
    );

    final payload = <String, Object?>{
      'app': 'Kanso',
      'backup_format_version': backupFormatVersion,
      'schema_version': KansoDatabase.schemaVersion,
      'exported_at': DateTime.now().toUtc().toIso8601String(),
      'data': {
        'habits': habits,
        'habit_logs': habitLogs,
        'idea_cards': ideaCards,
        'journal_entries': journalEntries,
      },
    };

    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  /// Parses and validates a Kanso backup JSON string without modifying SQLite.
  BackupSummary inspectJson(String rawJson) {
    final decoded = _decodeAndValidate(rawJson);
    final data = decoded['data']! as Map<String, Object?>;
    final exportedAtRaw = decoded['exported_at'] as String?;

    return BackupSummary(
      schemaVersion: (decoded['schema_version'] as num?)?.toInt() ?? 1,
      exportedAt:
          exportedAtRaw != null
              ? (DateTime.tryParse(exportedAtRaw) ?? DateTime.now().toUtc())
              : DateTime.now().toUtc(),
      habitsCount: (data['habits']! as List<Object?>).length,
      habitLogsCount: (data['habit_logs']! as List<Object?>).length,
      ideasCount: (data['idea_cards']! as List<Object?>).length,
      journalsCount: (data['journal_entries']! as List<Object?>).length,
    );
  }

  /// Imports a validated Kanso backup JSON string inside an atomic transaction.
  ///
  /// When [replaceExisting] is `true`, clears all current tables before
  /// inserting backup rows. When `false`, merges rows without deleting current
  /// data (`ConflictAlgorithm.replace` on matching primary/unique keys).
  Future<BackupSummary> importFromJson(
    String rawJson, {
    required bool replaceExisting,
  }) async {
    final decoded = _decodeAndValidate(rawJson);
    final summary = inspectJson(rawJson);
    final data = decoded['data']! as Map<String, Object?>;

    final habits = _castRowList(data['habits']);
    final habitLogs = _castRowList(data['habit_logs']);
    final ideaCards = _castRowList(data['idea_cards']);
    final journalEntries = _castRowList(data['journal_entries']);

    await _db.transaction((txn) async {
      if (replaceExisting) {
        await txn.delete('habit_logs');
        await txn.delete('habits');
        await txn.delete('idea_cards');
        await txn.delete('journal_entries');
      }

      // Update-or-insert habits instead of REPLACE: REPLACE deletes the
      // old row first, and the ON DELETE CASCADE would then erase that
      // habit's logs that are not in the backup.
      for (final row in habits) {
        final updated = await txn.update(
          'habits',
          row,
          where: 'id = ?',
          whereArgs: [row['id']],
        );
        if (updated == 0) {
          await txn.insert('habits', row);
        }
      }
      for (final row in habitLogs) {
        await txn.insert(
          'habit_logs',
          row,
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      for (final row in ideaCards) {
        await txn.insert(
          'idea_cards',
          row,
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      for (final row in journalEntries) {
        await txn.insert(
          'journal_entries',
          row,
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });

    return summary;
  }

  /// Permanently wipes all user data from Kanso inside an atomic transaction.
  Future<void> clearAllData() async {
    await _db.transaction((txn) async {
      await txn.delete('habit_logs');
      await txn.delete('habits');
      await txn.delete('idea_cards');
      await txn.delete('journal_entries');
    });
  }

  Future<Directory> _backupsDirectory() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, 'kanso_backups'));
    if (!dir.existsSync()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  /// Saves a timestamped `.json` backup snapshot in the app's local backups dir.
  Future<LocalBackupFile> saveLocalBackupFile() async {
    final dir = await _backupsDirectory();
    final stamp = DateFormat('yyyy-MM-dd_HHmmss').format(DateTime.now());
    final fileName = 'kanso_backup_$stamp.json';
    final file = File(p.join(dir.path, fileName));
    final jsonText = await exportToJson();
    await file.writeAsString(jsonText);
    final stat = await file.stat();

    return LocalBackupFile(
      filePath: file.path,
      fileName: fileName,
      modifiedAt: stat.modified,
      sizeBytes: stat.size,
    );
  }

  /// Lists all locally saved `.json` backups sorted newest first.
  Future<List<LocalBackupFile>> listLocalBackupFiles() async {
    final dir = await _backupsDirectory();
    final entities = await dir.list().toList();
    final files = <LocalBackupFile>[];

    for (final entity in entities) {
      if (entity is File && entity.path.endsWith('.json')) {
        final stat = await entity.stat();
        files.add(
          LocalBackupFile(
            filePath: entity.path,
            fileName: p.basename(entity.path),
            modifiedAt: stat.modified,
            sizeBytes: stat.size,
          ),
        );
      }
    }

    files.sort((a, b) => b.modifiedAt.compareTo(a.modifiedAt));
    return files;
  }

  Future<String> readLocalBackupFile(String filePath) {
    return File(filePath).readAsString();
  }

  Future<void> deleteLocalBackupFile(String filePath) async {
    final file = File(filePath);
    if (file.existsSync()) {
      await file.delete();
    }
  }

  Map<String, Object?> _decodeAndValidate(String rawJson) {
    final dynamic parsed;
    try {
      parsed = jsonDecode(rawJson);
    } on FormatException {
      throw const FormatException('Invalid JSON format.');
    }

    if (parsed is! Map<String, dynamic>) {
      throw const FormatException('Backup root must be a JSON object.');
    }
    if (parsed['app'] != 'Kanso') {
      throw const FormatException(
        'This JSON does not look like a Kanso backup.',
      );
    }
    final data = parsed['data'];
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Backup is missing its data section.');
    }

    for (final key in const [
      'habits',
      'habit_logs',
      'idea_cards',
      'journal_entries',
    ]) {
      if (data[key] is! List) {
        throw FormatException('Backup is missing the "$key" list.');
      }
    }

    return parsed.cast<String, Object?>();
  }

  List<Map<String, Object?>> _castRowList(Object? raw) {
    final list = raw! as List<Object?>;
    return list
        .map((item) => (item! as Map<String, dynamic>).cast<String, Object?>())
        .toList();
  }
}
