import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/kanso_database.dart';
import '../domain/habit.dart';

class HabitRepository {
  HabitRepository(this._database, {Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final KansoDatabase _database;
  final Uuid _uuid;

  Database get _db => _database.raw;

  Future<List<Habit>> getHabits({bool includeArchived = false}) async {
    final rows = await _db.query(
      'habits',
      where: includeArchived ? null : 'is_archived = 0',
      orderBy: 'created_at ASC',
    );
    return rows.map(Habit.fromMap).toList();
  }

  Future<Habit?> getHabitById(String id) async {
    final rows = await _db.query(
      'habits',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Habit.fromMap(rows.first);
  }

  Future<Habit> createHabit({
    required String name,
    String description = '',
    String iconName = 'check_circle',
    String colorHex = '#A8D5BA',
    HabitParameterType parameterType = HabitParameterType.boolean,
    double targetValue = 1.0,
    String unit = '',
    List<int> frequencyDays = const [1, 2, 3, 4, 5, 6, 7],
    String category = 'Personal',
    HabitTimeOfDay timeOfDay = HabitTimeOfDay.anytime,
    int restDaysPerMonth = defaultRestDaysPerMonth,
    int? reminderMinute,
  }) async {
    final now = DateTime.now().toUtc();
    final habit = Habit(
      id: _uuid.v4(),
      name: name.trim(),
      description: description.trim(),
      iconName: iconName,
      colorHex: colorHex,
      parameterType: parameterType,
      targetValue: targetValue,
      unit: unit.trim(),
      frequencyDays: frequencyDays,
      category: category.trim().isEmpty ? 'Personal' : category.trim(),
      timeOfDay: timeOfDay,
      restDaysPerMonth: restDaysPerMonth,
      reminderMinute: reminderMinute,
      createdAt: now,
      updatedAt: now,
    );

    await _db.insert('habits', habit.toMap());
    return habit;
  }

  Future<Habit> updateHabit(Habit habit) async {
    final updated = habit.copyWith(updatedAt: DateTime.now().toUtc());
    await _db.update(
      'habits',
      updated.toMap(),
      where: 'id = ?',
      whereArgs: [updated.id],
    );
    return updated;
  }

  Future<void> setArchived(String id, {required bool archived}) async {
    await _db.update(
      'habits',
      {
        'is_archived': archived ? 1 : 0,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteHabit(String id) async {
    await _db.delete('habits', where: 'id = ?', whereArgs: [id]);
  }

  /// Atomically inserts or updates a habit log and optional note for [dateKey].
  Future<HabitLog> upsertLog({
    required String habitId,
    required String dateKey,
    required double value,
    bool? completed,
    String? note,
    bool isRest = false,
  }) async {
    final habit = await getHabitById(habitId);
    final isCompleted =
        completed ??
        (habit == null ? value > 0 : value >= habit.targetValue && value > 0);
    final now = DateTime.now().toUtc();
    final existing = await getLogForHabitOnDate(habitId, dateKey);

    final log = HabitLog(
      id: existing?.id ?? _uuid.v4(),
      habitId: habitId,
      logDate: dateKey,
      value: value,
      completed: isCompleted,
      note: note ?? existing?.note,
      updatedAt: now,
      isRest: isRest,
    );

    await _db.insert(
      'habit_logs',
      log.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return log;
  }

  Future<HabitLog?> getLogForHabitOnDate(String habitId, String dateKey) async {
    final rows = await _db.query(
      'habit_logs',
      where: 'habit_id = ? AND log_date = ?',
      whereArgs: [habitId, dateKey],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return HabitLog.fromMap(rows.first);
  }

  Future<List<HabitLog>> getLogsForHabit(
    String habitId, {
    String? startDate,
    String? endDate,
  }) async {
    final clauses = <String>['habit_id = ?'];
    final args = <Object?>[habitId];

    if (startDate != null) {
      clauses.add('log_date >= ?');
      args.add(startDate);
    }
    if (endDate != null) {
      clauses.add('log_date <= ?');
      args.add(endDate);
    }

    final rows = await _db.query(
      'habit_logs',
      where: clauses.join(' AND '),
      whereArgs: args,
      orderBy: 'log_date ASC',
    );
    return rows.map(HabitLog.fromMap).toList();
  }

  Future<List<HabitLog>> getLogsForDate(String dateKey) async {
    final rows = await _db.query(
      'habit_logs',
      where: 'log_date = ?',
      whereArgs: [dateKey],
    );
    return rows.map(HabitLog.fromMap).toList();
  }

  Future<List<HabitLog>> getLogsInRange(
    String startDate,
    String endDate,
  ) async {
    final rows = await _db.query(
      'habit_logs',
      where: 'log_date >= ? AND log_date <= ?',
      whereArgs: [startDate, endDate],
      orderBy: 'log_date ASC',
    );
    return rows.map(HabitLog.fromMap).toList();
  }
}
