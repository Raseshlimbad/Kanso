import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/kanso_colors.dart';
import '../../../../core/utils/date_key.dart';
import '../../../habits/presentation/widgets/habit_icons.dart';
import '../../domain/idea_card.dart';

class IdeaCardTile extends StatelessWidget {
  const IdeaCardTile({
    super.key,
    required this.card,
    required this.compact,
    required this.onTap,
    required this.onLongPress,
  });

  final IdeaCard card;
  final bool compact;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final rawAccent = parseHexColor(
      card.colorHex,
      fallback: KansoColors.warmPeach,
    );
    final accent = palette.resolveAccent(rawAccent);
    final shortDate = DateFormat(
      'MMM d',
    ).format(DateKey.parse(card.createdDate));

    return Material(
      color: palette.cardTint(rawAccent),
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color:
                  palette.isMonochrome
                      ? palette.borderHairline
                      : accent.withValues(alpha: palette.isDark ? 0.30 : 0.25),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(height: 3.5, color: accent),
              Expanded(
                flex: compact ? 1 : 0,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              card.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: palette.textPrimary,
                              ),
                            ),
                          ),
                          if (card.isPinned) ...[
                            const SizedBox(width: 4),
                            Icon(
                              Icons.push_pin_rounded,
                              size: 14,
                              color: accent,
                              semanticLabel: 'Pinned',
                            ),
                          ],
                          // Same menu as long-press, for people who don't
                          // know long-press exists.
                          IconButton(
                            tooltip: 'Idea actions',
                            visualDensity: VisualDensity.compact,
                            iconSize: 18,
                            color: palette.textSecondary,
                            icon: const Icon(Icons.more_vert_rounded),
                            onPressed: onLongPress,
                          ),
                        ],
                      ),
                      if (card.content.isNotEmpty &&
                          card.content != card.title) ...[
                        const SizedBox(height: 6),
                        Text(
                          card.content,
                          maxLines: compact ? 3 : 5,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.35,
                            color: palette.textSecondary,
                          ),
                        ),
                      ],
                      if (compact)
                        const Spacer()
                      else
                        const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child:
                                card.tags.isEmpty
                                    ? const SizedBox.shrink()
                                    : Text(
                                      card.tags
                                          .take(compact ? 2 : 4)
                                          .map((t) => '#$t')
                                          .join(' '),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: accent,
                                      ),
                                    ),
                          ),
                          Text(
                            shortDate,
                            style: TextStyle(
                              fontSize: 11,
                              color: palette.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
