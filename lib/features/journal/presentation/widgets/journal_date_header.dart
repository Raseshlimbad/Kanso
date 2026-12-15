import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/kanso_colors.dart';
import '../../../../core/theme/kanso_tokens.dart';
import 'journal_save_status_pill.dart';

/// "Monday, Dec 15, 2026 ⌄" (tap to pick a date) with the save status pill.
class JournalDateHeader extends StatelessWidget {
  const JournalDateHeader({
    super.key,
    required this.label,
    required this.isSaving,
    required this.hasUnsaved,
    required this.onTap,
  });

  final String label;
  final bool isSaving;
  final bool hasUnsaved;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    return Row(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: InkWell(
              borderRadius: KansoRadius.smAll,
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    const SizedBox(width: KansoSpace.xxs),
                    Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: KansoIconSize.md,
                      color: palette.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: KansoSpace.xs),
        JournalSaveStatusPill(isSaving: isSaving, hasUnsaved: hasUnsaved),
      ],
    );
  }
}
