import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/kanso_colors.dart';
import '../../../../core/utils/date_key.dart';
import '../../domain/journal_entry.dart';
import 'journal_content.dart';

/// Bottom sheet listing recent journal entries; tapping one opens that day.
Future<void> showJournalHistorySheet(
  BuildContext context, {
  required List<JournalEntry> entries,
  required ValueChanged<String> onOpen,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    builder: (sheetContext) {
      final palette = sheetContext.kanso;
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: palette.borderHairline,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  'Journal History',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              const SizedBox(height: 8),
              if (entries.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    'No past journal entries yet.',
                    style: TextStyle(color: palette.textSecondary),
                  ),
                )
              else
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: entries.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final entry = entries[index];
                      final dateLabel = DateFormat(
                        'EEE, MMM d, yyyy',
                      ).format(DateKey.parse(entry.entryDate));
                      final mood =
                          entry.moodScore != null
                              ? journalMoodOptions.firstWhere(
                                (m) => m.score == entry.moodScore,
                                orElse: () => journalMoodOptions[2],
                              )
                              : null;
                      final iconColor = palette.resolveAccent(
                        mood?.color ?? KansoColors.softLavender,
                      );

                      return ListTile(
                        leading: Icon(
                          mood?.icon ?? Icons.book_outlined,
                          color: iconColor,
                        ),
                        title: Text(
                          entry.title.isNotEmpty ? entry.title : dateLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          entry.bodyMarkdown.isNotEmpty
                              ? '$dateLabel · ${entry.bodyMarkdown.replaceAll('\n', ' ')}'
                              : dateLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: palette.textSecondary,
                          ),
                        ),
                        onTap: () {
                          Navigator.of(sheetContext).pop();
                          onOpen(entry.entryDate);
                        },
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}
