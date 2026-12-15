import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/kanso_colors.dart';
import 'journal_content.dart';

/// Horizontal row of guided prompts; tapping one adds it to the entry.
class JournalPromptChips extends StatelessWidget {
  const JournalPromptChips({super.key, required this.onPick});

  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: journalGuidedPrompts.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final prompt = journalGuidedPrompts[index];
          return ActionChip(
            label: Text(prompt, style: const TextStyle(fontSize: 12)),
            backgroundColor: palette.bgCard,
            side: BorderSide(color: palette.borderHairline),
            onPressed: () => onPick(prompt),
          );
        },
      ),
    );
  }
}
