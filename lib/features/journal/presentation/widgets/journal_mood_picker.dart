import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/kanso_colors.dart';
import 'journal_content.dart';

/// Row of five mood tiles. Tapping the selected mood again clears it.
class JournalMoodPicker extends StatelessWidget {
  const JournalMoodPicker({
    super.key,
    required this.selectedScore,
    required this.onChanged,
  });

  final int? selectedScore;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final mood in journalMoodOptions)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: _MoodTile(
                mood: mood,
                selected: selectedScore == mood.score,
                onTap:
                    () => onChanged(
                      selectedScore == mood.score ? null : mood.score,
                    ),
              ),
            ),
          ),
      ],
    );
  }
}

class _MoodTile extends StatelessWidget {
  const _MoodTile({
    required this.mood,
    required this.selected,
    required this.onTap,
  });

  final JournalMoodOption mood;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final accent = palette.resolveAccent(mood.color);
    final bg =
        selected
            ? (palette.isMonochrome
                ? palette.invertedSurface
                : accent.withValues(alpha: palette.isDark ? 0.22 : 0.14))
            : palette.bgCard;
    final fg =
        selected
            ? (palette.isMonochrome ? palette.onInvertedSurface : accent)
            : palette.textSecondary;

    return Semantics(
      button: true,
      selected: selected,
      label: 'Weather: ${mood.label}',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? accent : palette.borderHairline,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(mood.icon, size: 20, color: fg),
              const SizedBox(height: 4),
              Text(
                mood.label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
