enum HabitParameterType {
  boolean,
  count,
  duration,
  scale;

  String get label => switch (this) {
    HabitParameterType.boolean => 'Yes / No',
    HabitParameterType.count => 'Count',
    HabitParameterType.duration => 'Duration',
    HabitParameterType.scale => '1–5 Scale',
  };

  static HabitParameterType fromName(String raw) {
    return HabitParameterType.values.firstWhere(
      (e) => e.name == raw,
      orElse: () => HabitParameterType.boolean,
    );
  }
}

/// Curated life-area categories inspired by FocusPilot's category rings.
const List<String> habitCategoryPresets = [
  'Personal',
  'Health',
  'Focus',
  'Growth',
  'Mind',
];

class Habit {
  const Habit({
    required this.id,
    required this.name,
    this.description = '',
    this.iconName = 'check_circle',
    this.colorHex = '#A8D5BA',
    this.parameterType = HabitParameterType.boolean,
    this.targetValue = 1.0,
    this.unit = '',
    this.frequencyDays = const [1, 2, 3, 4, 5, 6, 7],
    this.category = 'Personal',
    this.isArchived = false,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final String description;
  final String iconName;
  final String colorHex;
  final HabitParameterType parameterType;
  final double targetValue;
  final String unit;
  final List<int> frequencyDays;
  final String category;
  final bool isArchived;
  final DateTime createdAt;
  final DateTime updatedAt;

  Habit copyWith({
    String? name,
    String? description,
    String? iconName,
    String? colorHex,
    HabitParameterType? parameterType,
    double? targetValue,
    String? unit,
    List<int>? frequencyDays,
    String? category,
    bool? isArchived,
    DateTime? updatedAt,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      iconName: iconName ?? this.iconName,
      colorHex: colorHex ?? this.colorHex,
      parameterType: parameterType ?? this.parameterType,
      targetValue: targetValue ?? this.targetValue,
      unit: unit ?? this.unit,
      frequencyDays: frequencyDays ?? this.frequencyDays,
      category: category ?? this.category,
      isArchived: isArchived ?? this.isArchived,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Computes a 0..4 heatmap intensity level for a given logged [value].
  int heatmapLevelFor(double value) {
    if (value <= 0) return 0;
    if (parameterType == HabitParameterType.boolean) return 4;
    final ratio = targetValue <= 0 ? 1.0 : value / targetValue;
    if (ratio >= 1.0) return 4;
    if (ratio >= 0.7) return 3;
    if (ratio >= 0.35) return 2;
    return 1;
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'icon_name': iconName,
      'color_hex': colorHex,
      'parameter_type': parameterType.name,
      'target_value': targetValue,
      'unit': unit,
      'frequency_days': frequencyDays.join(','),
      'category': category,
      'is_archived': isArchived ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory Habit.fromMap(Map<String, Object?> map) {
    final rawDays =
        (map['frequency_days'] as String? ?? '1,2,3,4,5,6,7')
            .split(',')
            .where((s) => s.trim().isNotEmpty)
            .map(int.parse)
            .toList();

    return Habit(
      id: map['id']! as String,
      name: map['name']! as String,
      description: map['description'] as String? ?? '',
      iconName: map['icon_name'] as String? ?? 'check_circle',
      colorHex: map['color_hex'] as String? ?? '#A8D5BA',
      parameterType: HabitParameterType.fromName(
        map['parameter_type'] as String? ?? 'boolean',
      ),
      targetValue: (map['target_value'] as num?)?.toDouble() ?? 1.0,
      unit: map['unit'] as String? ?? '',
      frequencyDays: rawDays,
      category:
          (map['category'] as String?)?.trim().isNotEmpty == true
              ? (map['category']! as String).trim()
              : 'Personal',
      isArchived: (map['is_archived'] as int? ?? 0) == 1,
      createdAt: DateTime.parse(map['created_at']! as String),
      updatedAt: DateTime.parse(map['updated_at']! as String),
    );
  }
}

class HabitLog {
  const HabitLog({
    required this.id,
    required this.habitId,
    required this.logDate,
    required this.value,
    required this.completed,
    this.note,
    required this.updatedAt,
  });

  final String id;
  final String habitId;

  /// Canonical YYYY-MM-DD date string.
  final String logDate;
  final double value;
  final bool completed;
  final String? note;
  final DateTime updatedAt;

  HabitLog copyWith({
    double? value,
    bool? completed,
    String? note,
    bool clearNote = false,
    DateTime? updatedAt,
  }) {
    return HabitLog(
      id: id,
      habitId: habitId,
      logDate: logDate,
      value: value ?? this.value,
      completed: completed ?? this.completed,
      note: clearNote ? null : (note ?? this.note),
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'habit_id': habitId,
      'log_date': logDate,
      'value': value,
      'completed': completed ? 1 : 0,
      'note': note,
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory HabitLog.fromMap(Map<String, Object?> map) {
    return HabitLog(
      id: map['id']! as String,
      habitId: map['habit_id']! as String,
      logDate: map['log_date']! as String,
      value: (map['value'] as num?)?.toDouble() ?? 0.0,
      completed: (map['completed'] as int? ?? 0) == 1,
      note: map['note'] as String?,
      updatedAt: DateTime.parse(map['updated_at']! as String),
    );
  }
}
