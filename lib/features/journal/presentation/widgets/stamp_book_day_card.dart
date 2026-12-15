import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/kanso_appearance.dart';
import '../../../../core/theme/kanso_colors.dart';
import '../../../../core/theme/kanso_tokens.dart';
import '../../../../core/ui/kanso_ui.dart';
import '../../../../core/utils/date_key.dart';
import '../../domain/stamp_book.dart';
import 'journal_content.dart';

/// The picked stamp book day: "MON 8 DEC · RAINY", a snippet of what was
/// written, and a button that opens that day in the journal.
class StampBookDayCard extends StatelessWidget {
  const StampBookDayCard({super.key, required this.day, required this.onOpen});

  final StampBookDay day;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final textTheme = Theme.of(context).textTheme;
    final weather = day.isStamped ? journalWeatherFor(day.moodScore) : null;
    final date =
        DateFormat(
          'EEE d MMM',
        ).format(DateKey.parse(day.dateKey)).toUpperCase();
    final heading =
        weather == null ? date : '$date · ${weather.label.toUpperCase()}';
    final snippet = day.snippet;

    return KansoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            heading,
            style: textTheme.labelSmall?.copyWith(
              fontFamily: KansoTypography.inkMonoFamily,
              color:
                  weather == null
                      ? palette.textSecondary
                      : palette.resolveAccent(weather.color),
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: KansoSpace.xxs),
          Text(
            day.isStamped
                ? (snippet.isEmpty ? 'Only the weather was noted.' : snippet)
                : 'Nothing written this day.',
            style: textTheme.bodyMedium?.copyWith(
              color: day.isStamped ? palette.textPrimary : palette.textMuted,
              height: 1.4,
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton.icon(
              onPressed: onOpen,
              icon: const Icon(Icons.arrow_forward_rounded),
              label: Text(day.isStamped ? 'Open this day' : 'Write this day'),
            ),
          ),
        ],
      ),
    );
  }
}
