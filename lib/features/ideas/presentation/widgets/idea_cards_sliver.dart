import 'package:material_ui/material_ui.dart';

import '../../domain/idea_card.dart';
import 'idea_card_tile.dart';

class IdeaSectionHeaderSliver extends StatelessWidget {
  const IdeaSectionHeaderSliver({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 12, 16, 6),
        child: Text(
          label.toUpperCase(),
          style: Theme.of(context).textTheme.labelSmall,
        ),
      ),
    );
  }
}

class IdeaCardsSliver extends StatelessWidget {
  const IdeaCardsSliver({
    super.key,
    required this.cards,
    required this.isGridView,
    required this.allTags,
    required this.onTapCard,
    required this.onLongPressCard,
  });

  final List<IdeaCard> cards;
  final bool isGridView;
  final List<String> allTags;
  final ValueChanged<IdeaCard> onTapCard;
  final ValueChanged<IdeaCard> onLongPressCard;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      sliver: SliverLayoutBuilder(
        builder: (context, constraints) {
          if (!isGridView) {
            return SliverList.separated(
              itemCount: cards.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final card = cards[index];
                return IdeaCardTile(
                  card: card,
                  compact: false,
                  onTap: () => onTapCard(card),
                  onLongPress: () => onLongPressCard(card),
                );
              },
            );
          }

          return SliverGrid.builder(
            itemCount: cards.length,
            gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 260,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              // Grows with the system text size so cards never clip.
              mainAxisExtent: MediaQuery.textScalerOf(
                context,
              ).scale(188).clamp(188, 420),
            ),
            itemBuilder: (context, index) {
              final card = cards[index];
              return IdeaCardTile(
                card: card,
                compact: true,
                onTap: () => onTapCard(card),
                onLongPress: () => onLongPressCard(card),
              );
            },
          );
        },
      ),
    );
  }
}
