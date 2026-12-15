import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/kanso_colors.dart';

/// "Saving… / Editing / Saved" pill next to the Journal date.
class JournalSaveStatusPill extends StatelessWidget {
  const JournalSaveStatusPill({
    super.key,
    required this.isSaving,
    required this.hasUnsaved,
  });

  final bool isSaving;
  final bool hasUnsaved;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final label = isSaving ? 'Saving…' : (hasUnsaved ? 'Editing' : 'Saved');
    final color =
        isSaving || hasUnsaved
            ? palette.resolveAccent(KansoColors.buttercream)
            : palette.primary;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(fontSize: 12, color: color)),
      ],
    );
  }
}
