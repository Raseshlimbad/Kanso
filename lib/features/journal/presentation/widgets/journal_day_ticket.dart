import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/kanso_appearance.dart';
import '../../../../core/theme/kanso_colors.dart';
import '../../../../core/theme/kanso_dyes.dart';
import '../../../../core/theme/kanso_tokens.dart';
import '../../domain/journal_entry.dart';
import 'journal_content.dart';

/// The day as a small printed ticket: "TODAY'S TICKET · 15 DEC", how many
/// rituals were stamped and ideas dumped, the day's weather, and a way into
/// the stamp book.
class JournalDayTicket extends StatelessWidget {
  const JournalDayTicket({
    super.key,
    required this.snapshot,
    required this.isToday,
    required this.moodScore,
    required this.onOpenStampBook,
  });

  final DailyJournalSnapshot snapshot;
  final bool isToday;
  final int? moodScore;
  final VoidCallback onOpenStampBook;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final textTheme = Theme.of(context).textTheme;
    final weather = journalWeatherFor(moodScore);
    final edgeRaw = weather?.color ?? KansoDyes.vermilion;
    final edge = palette.resolveAccent(edgeRaw);
    final date =
        DateFormat(
          'd MMM',
        ).format(DateTime.parse(snapshot.dateKey)).toUpperCase();
    final ideas = snapshot.ideas.length;
    final summary =
        '${snapshot.completedHabitCount} / ${snapshot.habits.length} '
        'rituals stamped · $ideas ${ideas == 1 ? 'idea' : 'ideas'} dumped';

    return Semantics(
      container: true,
      label:
          '${isToday ? "Today's" : 'Day'} ticket, $date. $summary.'
          '${weather == null ? '' : ' Weather: ${weather.label}.'}',
      child: Material(
        color: palette.cardTint(edgeRaw),
        borderRadius: KansoRadius.mdAll,
        clipBehavior: Clip.antiAlias,
        child: Container(
          decoration: BoxDecoration(
            border: Border(left: BorderSide(color: edge, width: 5)),
          ),
          padding: const EdgeInsets.fromLTRB(
            KansoSpace.sm,
            KansoSpace.xs,
            KansoSpace.xxs,
            KansoSpace.xs,
          ),
          child: Row(
            children: [
              Expanded(
                child: ExcludeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "${isToday ? "TODAY'S TICKET" : 'DAY TICKET'} · $date",
                        style: textTheme.labelSmall?.copyWith(
                          fontFamily: KansoTypography.inkMonoFamily,
                          color: palette.textSecondary,
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(height: KansoSpace.xxs),
                      Text(
                        summary,
                        style: textTheme.bodyMedium?.copyWith(
                          color: palette.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (weather != null)
                Padding(
                  padding: const EdgeInsets.only(left: KansoSpace.xs),
                  child: ExcludeSemantics(
                    child: Icon(
                      weather.icon,
                      color: edge,
                      size: KansoIconSize.lg,
                    ),
                  ),
                ),
              IconButton(
                tooltip: 'Stamp book',
                icon: Icon(Icons.auto_stories_rounded, color: edge),
                onPressed: onOpenStampBook,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
