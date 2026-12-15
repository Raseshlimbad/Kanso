/// One repeating local reminder, as sent to Android.
///
/// Pure Dart (no Flutter) so the reminder plan can be unit-tested.
class ReminderSpec {
  const ReminderSpec({
    required this.id,
    required this.title,
    required this.body,
    required this.minuteOfDay,
    required this.weekdays,
    this.skipDate,
  });

  /// Stable notification id. The same habit always gets the same id.
  final int id;
  final String title;
  final String body;

  /// Minutes after midnight in the phone's local time (7:30 is 450).
  final int minuteOfDay;

  /// Days it may ring, 1 = Monday … 7 = Sunday.
  final List<int> weekdays;

  /// A YYYY-MM-DD day to stay quiet on (the habit is already done).
  final String? skipDate;

  Map<String, Object?> toMap() => {
    'id': id,
    'title': title,
    'body': body,
    'minute': minuteOfDay,
    'weekdays': weekdays,
    'skipDate': skipDate,
  };

  @override
  bool operator ==(Object other) =>
      other is ReminderSpec &&
      other.id == id &&
      other.title == title &&
      other.body == body &&
      other.minuteOfDay == minuteOfDay &&
      other.skipDate == skipDate &&
      other.weekdays.join(',') == weekdays.join(',');

  @override
  int get hashCode =>
      Object.hash(id, title, body, minuteOfDay, skipDate, weekdays.join(','));
}

/// Id reserved for the weekly Thinking time reminder.
const int thinkingTimeReminderId = 1;

/// A stable, positive 31-bit id for [key] (FNV-1a). Never returns
/// [thinkingTimeReminderId] or 0.
int reminderIdFor(String key) {
  var hash = 0x811c9dc5;
  for (final unit in key.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  final id = hash & 0x7FFFFFFF;
  return id <= thinkingTimeReminderId ? id + 2 : id;
}

/// "07:30" for 450.
String formatReminderMinute(int minuteOfDay) {
  final h = (minuteOfDay ~/ 60).toString().padLeft(2, '0');
  final m = (minuteOfDay % 60).toString().padLeft(2, '0');
  return '$h:$m';
}
