import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/kanso_tokens.dart';
import '../../domain/idea_card.dart';
import 'idea_ticket_tile.dart';

/// A column of idea tickets, constrained for wide windows.
class IdeaTicketsSliver extends StatelessWidget {
  const IdeaTicketsSliver({
    super.key,
    required this.cards,
    required this.numbers,
    required this.onTapCard,
    required this.onMoreCard,
  });

  final List<IdeaCard> cards;
  final Map<String, int> numbers;
  final ValueChanged<IdeaCard> onTapCard;
  final ValueChanged<IdeaCard> onMoreCard;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: KansoSpace.md),
      sliver: SliverList.separated(
        itemCount: cards.length,
        separatorBuilder: (_, _) => const SizedBox(height: KansoSpace.sm),
        itemBuilder: (context, i) {
          final card = cards[i];
          return IdeaTicketTile(
            key: ValueKey(card.id),
            card: card,
            number: numbers[card.id] ?? 0,
            onTap: () => onTapCard(card),
            onMore: () => onMoreCard(card),
          );
        },
      ),
    );
  }
}
