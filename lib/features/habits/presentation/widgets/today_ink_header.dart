import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/kanso_appearance.dart';
import '../../../../core/theme/kanso_colors.dart';
import '../../../../core/theme/kanso_tokens.dart';
import '../../../../core/ui/kanso_ui.dart';
import '../../domain/nature_notes.dart';

/// Today's title block: the date, a brush-underlined heading, this week's
/// nature note, and the brush-circle day meter.
class TodayInkHeader extends StatelessWidget {
  const TodayInkHeader({
    super.key,
    required this.date,
    required this.isToday,
    required this.done,
    required this.total,
  });

  final DateTime date;
  final bool isToday;
  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final textTheme = Theme.of(context).textTheme;
    final note = natureNoteFor(date);
    final range =
        '${DateFormat('MMM d').format(note.start)}–'
        '${note.start.month == note.end.month ? DateFormat('d').format(note.end) : DateFormat('MMM d').format(note.end)}';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                DateFormat('EEE d MMM').format(date).toUpperCase(),
                style: textTheme.labelSmall?.copyWith(
                  fontFamily: KansoTypography.inkMonoFamily,
                ),
              ),
              const SizedBox(height: KansoSpace.xxs),
              Text(
                isToday ? 'Today' : DateFormat('EEEE').format(date),
                style: textTheme.displaySmall,
              ),
              const SizedBox(height: KansoSpace.xxs),
              KansoBrushSwash(color: palette.seal, width: 92),
              const SizedBox(height: KansoSpace.sm),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: 'Micro-season',
                      style: textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    TextSpan(text: ' · $range', style: textTheme.bodySmall),
                  ],
                ),
              ),
              Text(
                '${note.text}.',
                style: textTheme.bodySmall?.copyWith(
                  color: palette.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: KansoSpace.sm),
        KansoBrushCircle(
          progress: total == 0 ? 0 : done / total,
          color: palette.isMonochrome ? palette.primary : palette.textPrimary,
          trackColor: palette.borderHairline,
          size: 104,
          semanticsLabel: '$done of $total habits stamped',
          child: ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsets.all(KansoSpace.md),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '$done',
                            style: textTheme.headlineMedium,
                          ),
                          TextSpan(
                            text: '/$total',
                            style: textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                    Text('stamped', style: textTheme.bodySmall),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
