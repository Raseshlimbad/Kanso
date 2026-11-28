import '../../habits/domain/habit.dart';
import '../../ideas/domain/idea_card.dart';

class JournalEntry {
  const JournalEntry({
    required this.id,
    required this.entryDate,
    this.moodScore,
    this.title = '',
    this.bodyMarkdown = '',
    this.showHabitsSnapshot = true,
    this.showIdeasSnapshot = true,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;

  /// Canonical YYYY-MM-DD date string (unique per day).
  final String entryDate;

  /// Optional 1..5 mood score.
  final int? moodScore;
  final String title;
  final String bodyMarkdown;
  final bool showHabitsSnapshot;
  final bool showIdeasSnapshot;
  final DateTime createdAt;
  final DateTime updatedAt;

  JournalEntry copyWith({
    int? moodScore,
    bool clearMood = false,
    String? title,
    String? bodyMarkdown,
    bool? showHabitsSnapshot,
    bool? showIdeasSnapshot,
    DateTime? updatedAt,
  }) {
    return JournalEntry(
      id: id,
      entryDate: entryDate,
      moodScore: clearMood ? null : (moodScore ?? this.moodScore),
      title: title ?? this.title,
      bodyMarkdown: bodyMarkdown ?? this.bodyMarkdown,
      showHabitsSnapshot: showHabitsSnapshot ?? this.showHabitsSnapshot,
      showIdeasSnapshot: showIdeasSnapshot ?? this.showIdeasSnapshot,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'entry_date': entryDate,
      'mood_score': moodScore,
      'title': title,
      'body_markdown': bodyMarkdown,
      'show_habits_snapshot': showHabitsSnapshot ? 1 : 0,
      'show_ideas_snapshot': showIdeasSnapshot ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory JournalEntry.fromMap(Map<String, Object?> map) {
    return JournalEntry(
      id: map['id']! as String,
      entryDate: map['entry_date']! as String,
      moodScore: map['mood_score'] as int?,
      title: map['title'] as String? ?? '',
      bodyMarkdown: map['body_markdown'] as String? ?? '',
      showHabitsSnapshot: (map['show_habits_snapshot'] as int? ?? 1) == 1,
      showIdeasSnapshot: (map['show_ideas_snapshot'] as int? ?? 1) == 1,
      createdAt: DateTime.parse(map['created_at']! as String),
      updatedAt: DateTime.parse(map['updated_at']! as String),
    );
  }
}

class HabitDaySnapshotItem {
  const HabitDaySnapshotItem({required this.habit, this.log});

  final Habit habit;
  final HabitLog? log;

  bool get isCompleted => log?.completed ?? false;
  bool get hasNote => (log?.note?.trim().isNotEmpty) ?? false;
}

/// Complete auto-linked daily context surfaced inside the Daily Journal.
class DailyJournalSnapshot {
  const DailyJournalSnapshot({
    required this.dateKey,
    this.entry,
    required this.habits,
    required this.ideas,
  });

  final String dateKey;
  final JournalEntry? entry;
  final List<HabitDaySnapshotItem> habits;
  final List<IdeaCard> ideas;

  int get completedHabitCount => habits.where((h) => h.isCompleted).length;
}
