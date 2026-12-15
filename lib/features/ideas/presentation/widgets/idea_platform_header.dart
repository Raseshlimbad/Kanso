import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/reminders/kanso_reminders.dart';
import '../../../../core/router/kanso_routes.dart';
import '../../../../core/theme/kanso_appearance.dart';
import '../../../../core/theme/kanso_colors.dart';
import '../../../../core/theme/kanso_tokens.dart';
import '../../domain/idea_card.dart';

const List<String> _shortDays = [
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

/// "3 WAITING · 2 GROWING · 1 BLOOMED" and the Thinking time banner.
class IdeaPlatformHeader extends ConsumerWidget {
  const IdeaPlatformHeader({super.key, required this.counts});

  final Map<IdeaStage, int> counts;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.kanso;
    final textTheme = Theme.of(context).textTheme;
    final thinking = ref.watch(thinkingTimeProvider);
    final waiting = counts[IdeaStage.seed] ?? 0;
    final growing = counts[IdeaStage.sprout] ?? 0;
    final open = waiting + growing;
    final mono = textTheme.labelSmall?.copyWith(
      fontFamily: KansoTypography.inkMonoFamily,
      color: palette.textSecondary,
      letterSpacing: 0.8,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '$waiting WAITING · $growing GROWING · '
          '${counts[IdeaStage.bloom] ?? 0} BLOOMED',
          style: mono,
        ),
        if (open > 0) ...[
          const SizedBox(height: KansoSpace.sm),
          Material(
            color: palette.invertedSurface,
            borderRadius: KansoRadius.mdAll,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => context.push(KansoRoutes.thinking),
              child: Padding(
                padding: const EdgeInsets.all(KansoSpace.sm),
                child: Row(
                  children: [
                    Icon(
                      Icons.self_improvement_rounded,
                      color: palette.onInvertedSurface,
                    ),
                    const SizedBox(width: KansoSpace.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            thinking.enabled
                                ? 'Thinking time · '
                                    '${_shortDays[thinking.weekday - 1]} '
                                    '${formatReminderMinute(thinking.minuteOfDay)}'
                                : 'Thinking time',
                            style: mono?.copyWith(
                              color: palette.onInvertedSurface,
                            ),
                          ),
                          Text(
                            '$open ${open == 1 ? 'ticket is' : 'tickets are'} '
                            'waiting. Start now?',
                            style: textTheme.bodyMedium?.copyWith(
                              color: palette.onInvertedSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      'Begin →',
                      style: textTheme.labelLarge?.copyWith(
                        color: palette.onInvertedSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
