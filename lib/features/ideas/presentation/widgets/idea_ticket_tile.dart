import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/kanso_appearance.dart';
import '../../../../core/theme/kanso_colors.dart';
import '../../../../core/theme/kanso_tokens.dart';
import '../../domain/idea_card.dart';
import '../../domain/idea_platform.dart';
import '../../domain/seed_of_the_day.dart';
import 'idea_stage_style.dart';

/// One idea as a printed ticket: number and time, title, first line,
/// "FROM where → TO where", stage holes and how long it has waited.
class IdeaTicketTile extends StatelessWidget {
  const IdeaTicketTile({
    super.key,
    required this.card,
    required this.number,
    required this.onTap,
    required this.onMore,
    this.now,
  });

  final IdeaCard card;
  final int number;
  final VoidCallback onTap;
  final VoidCallback onMore;

  /// Clock for tests; defaults to now.
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final textTheme = Theme.of(context).textTheme;
    final today = now ?? DateTime.now();
    final edge = palette.resolveAccent(card.stage.dye);
    final paper = palette.cardTint(card.stage.dye);
    final faded = card.stage == IdeaStage.letGo;
    final mono = textTheme.labelSmall?.copyWith(
      fontFamily: KansoTypography.inkMonoFamily,
      color: palette.textSecondary,
      letterSpacing: 0.6,
    );
    final created = card.createdAt.toLocal();
    final isToday = DateUtils.isSameDay(created, today);
    final when =
        isToday
            ? 'TODAY ${DateFormat('HH:mm').format(created)}'
            : DateFormat('d MMM HH:mm').format(created).toUpperCase();
    final waited = ideaAgeInDays(card, today);
    final firstLine = card.content.split('\n').first.trim();
    final from =
        card.headspace == IdeaHeadspace.none ? '…' : card.headspace.phrase;

    return Semantics(
      button: true,
      label:
          'Idea number $number, ${card.title}, stage ${card.stage.label}'
          '${card.isPinned ? ', pinned' : ''}',
      excludeSemantics: true,
      onLongPress: onMore,
      child: Opacity(
        opacity: faded ? 0.6 : 1,
        child: Material(
          color: paper,
          borderRadius: KansoRadius.mdAll,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            onLongPress: onMore,
            child: Container(
              decoration: BoxDecoration(
                border: Border(left: BorderSide(color: edge, width: 5)),
              ),
              padding: const EdgeInsets.fromLTRB(
                KansoSpace.sm,
                KansoSpace.xs,
                KansoSpace.xxs,
                KansoSpace.sm,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text('No. ${formatTicketNumber(number)}', style: mono),
                      const SizedBox(width: KansoSpace.xs),
                      Expanded(
                        child: Text(
                          when,
                          style: mono,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (card.isPinned)
                        Icon(
                          Icons.push_pin_rounded,
                          size: KansoIconSize.sm,
                          color: edge,
                        ),
                      _StageHoles(stage: card.stage, color: edge),
                      IconButton(
                        tooltip: 'Idea actions',
                        visualDensity: VisualDensity.compact,
                        iconSize: KansoIconSize.sm,
                        color: palette.textSecondary,
                        icon: const Icon(Icons.more_vert_rounded),
                        onPressed: onMore,
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: KansoSpace.xs),
                    child: Text(
                      card.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: (palette.isInk
                              ? textTheme.titleMedium?.copyWith(
                                fontFamily: KansoTypography.inkDisplayFamily,
                                fontWeight: FontWeight.w600,
                              )
                              : textTheme.titleMedium)
                          ?.copyWith(
                            decoration:
                                faded ? TextDecoration.lineThrough : null,
                          ),
                    ),
                  ),
                  if (firstLine.isNotEmpty && firstLine != card.title) ...[
                    const SizedBox(height: KansoSpace.xxs),
                    Padding(
                      padding: const EdgeInsets.only(right: KansoSpace.xs),
                      child: Text(
                        firstLine,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: palette.textSecondary,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: KansoSpace.xs),
                  Padding(
                    padding: const EdgeInsets.only(right: KansoSpace.xs),
                    child: Wrap(
                      spacing: KansoSpace.sm,
                      runSpacing: KansoSpace.xxs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          'FROM ${from.toUpperCase()}  →  '
                          'TO ${ideaDestination(card).toUpperCase()}',
                          style: mono,
                        ),
                        if (card.stage == IdeaStage.seed && waited >= 1)
                          Text(
                            'waiting $waited ${waited == 1 ? 'day' : 'days'}',
                            style: mono?.copyWith(
                              color:
                                  waited >= 5
                                      ? palette.seal
                                      : palette.textSecondary,
                              fontWeight: waited >= 5 ? FontWeight.w700 : null,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Three punch holes: one filled per stage reached.
class _StageHoles extends StatelessWidget {
  const _StageHoles({required this.stage, required this.color});

  final IdeaStage stage;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final reached = switch (stage) {
      IdeaStage.seed => 1,
      IdeaStage.sprout => 2,
      IdeaStage.bloom => 3,
      IdeaStage.letGo => 0,
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 3; i++)
          Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.only(left: 3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i < reached ? color : Colors.transparent,
              border: Border.all(color: color, width: 1.2),
            ),
          ),
      ],
    );
  }
}
