import '../../../core/utils/date_key.dart';
import 'journal_entry.dart';

/// One day in the stamp book month grid.
class StampBookDay {
  const StampBookDay({
    required this.dateKey,
    required this.day,
    required this.isFuture,
    this.entry,
  });

  final String dateKey;

  /// Day of the month, 1..31.
  final int day;

  /// True for days after today (shown faint, not tappable).
  final bool isFuture;
  final JournalEntry? entry;

  /// A day earns a stamp when it has a weather or any written words.
  bool get isStamped => entry != null && journalEntryHasContent(entry!);

  int? get moodScore => entry?.moodScore;

  /// Short preview of the day's writing for the snippet card.
  String get snippet => entry == null ? '' : journalEntrySnippet(entry!);
}

/// A month of journal days, ready for the stamp book screen.
class StampBookMonth {
  const StampBookMonth({
    required this.year,
    required this.month,
    required this.leadingBlanks,
    required this.days,
    required this.daysSoFar,
  });

  final int year;
  final int month;

  /// Empty cells before day 1 so the grid starts on Monday.
  final int leadingBlanks;
  final List<StampBookDay> days;

  /// Days of this month up to today (all of them for a past month).
  final int daysSoFar;

  int get stamps => days.where((d) => d.isStamped).length;

  /// Most common weather score this month; ties go to the brighter one.
  int? get mostCommonMood {
    final counts = <int, int>{};
    for (final day in days) {
      final score = day.isStamped ? day.moodScore : null;
      if (score != null) counts[score] = (counts[score] ?? 0) + 1;
    }
    if (counts.isEmpty) return null;
    var best = counts.keys.first;
    counts.forEach((score, count) {
      final bestCount = counts[best]!;
      if (count > bestCount || (count == bestCount && score > best)) {
        best = score;
      }
    });
    return best;
  }

  /// Longest run of stamped days in a row inside this month.
  int get longestRun {
    var run = 0;
    var longest = 0;
    for (final day in days) {
      if (day.isStamped) {
        run++;
        if (run > longest) longest = run;
      } else {
        run = 0;
      }
    }
    return longest;
  }
}

/// Builds the stamp book for [year]/[month] from that month's [entries].
StampBookMonth buildStampBook({
  required int year,
  required int month,
  required List<JournalEntry> entries,
  required String todayKey,
}) {
  final first = DateTime(year, month, 1);
  final daysInMonth = DateTime(year, month + 1, 0).day;
  final byDate = {for (final e in entries) e.entryDate: e};
  final today = DateKey.parse(todayKey);

  final days = <StampBookDay>[];
  for (var d = 1; d <= daysInMonth; d++) {
    final key = DateKey.fromDate(DateTime(year, month, d));
    days.add(
      StampBookDay(
        dateKey: key,
        day: d,
        isFuture: key.compareTo(todayKey) > 0,
        entry: byDate[key],
      ),
    );
  }

  final int daysSoFar;
  if (today.year == year && today.month == month) {
    daysSoFar = today.day;
  } else if (first.isAfter(today)) {
    daysSoFar = 0;
  } else {
    daysSoFar = daysInMonth;
  }

  return StampBookMonth(
    year: year,
    month: month,
    leadingBlanks: first.weekday - 1,
    days: days,
    daysSoFar: daysSoFar,
  );
}

/// Whether [entry] holds a weather or any written words.
bool journalEntryHasContent(JournalEntry entry) =>
    entry.moodScore != null ||
    entry.title.trim().isNotEmpty ||
    entry.bodyMarkdown.trim().isNotEmpty;

/// Title, else the first non-empty line of the body, cut to [maxLength].
String journalEntrySnippet(JournalEntry entry, {int maxLength = 140}) {
  var text = entry.title.trim();
  if (text.isEmpty) {
    for (final line in entry.bodyMarkdown.split('\n')) {
      if (line.trim().isNotEmpty) {
        text = line.trim();
        break;
      }
    }
  }
  if (text.length <= maxLength) return text;
  return '${text.substring(0, maxLength - 1).trimRight()}…';
}
