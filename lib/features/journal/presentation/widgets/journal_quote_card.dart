import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/kanso_colors.dart';

/// Centered "Q U O T E" card at the bottom of the Journal.
class JournalQuoteCard extends StatelessWidget {
  const JournalQuoteCard({super.key, required this.quote});

  final ({String text, String author}) quote;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        child: Column(
          children: [
            Text('Q U O T E', style: Theme.of(context).textTheme.labelSmall),
            const SizedBox(height: 10),
            Text(
              quote.text,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(height: 1.45),
            ),
            const SizedBox(height: 8),
            Text(
              quote.author,
              style: TextStyle(fontSize: 12, color: palette.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
