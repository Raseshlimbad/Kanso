import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/kanso_colors.dart';
import '../../../../core/utils/date_key.dart';
import '../../domain/habit.dart';

/// "NOTES" section on the Habit detail screen: the 10 most recent day
/// notes, newest first. Tapping one opens it for editing.
class HabitNotesFeed extends StatelessWidget {
  const HabitNotesFeed({
    super.key,
    required this.notedLogs,
    required this.onTapNote,
  });

  /// Logs that have a note, already sorted newest first.
  final List<HabitLog> notedLogs;
  final ValueChanged<HabitLog> onTapNote;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 10),
          child: Row(
            children: [
              Text('NOTES', style: Theme.of(context).textTheme.labelSmall),
              const SizedBox(width: 8),
              Text(
                '${notedLogs.length}',
                style: TextStyle(
                  fontSize: 12,
                  color: palette.textMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        for (final item in notedLogs.take(10))
          Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => onTapNote(item),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      habitRelativeNoteDate(item.logDate),
                      style: TextStyle(
                        fontSize: 11.5,
                        color: palette.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.note!,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// "Mon, Dec 15, 2026 · Yesterday" style label for a note's date.
String habitRelativeNoteDate(String dateKey) {
  final date = DateKey.parse(dateKey);
  final now = DateTime.now();
  // Compare as UTC calendar days so a daylight-saving change in between
  // cannot turn "Yesterday" into "Today".
  final diff =
      DateTime.utc(
        now.year,
        now.month,
        now.day,
      ).difference(DateTime.utc(date.year, date.month, date.day)).inDays;
  final formatted = DateFormat('EEE, MMM d, y').format(date);
  if (diff == 0) return '$formatted · Today';
  if (diff == 1) return '$formatted · Yesterday';
  return '$formatted · $diff days ago';
}
