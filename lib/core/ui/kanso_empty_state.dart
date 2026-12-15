import 'package:material_ui/material_ui.dart';

import '../theme/kanso_colors.dart';
import '../theme/kanso_tokens.dart';

/// Friendly "nothing here yet" message: icon, title, one-line hint and an
/// optional primary action.
class KansoEmptyState extends StatelessWidget {
  const KansoEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.eyebrow,
    this.actionLabel,
    this.actionIcon = Icons.add_rounded,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String? message;

  /// Small label above the title, e.g. the selected date.
  final String? eyebrow;
  final String? actionLabel;
  final IconData actionIcon;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(KansoSpace.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                color: palette.invertedSurface,
                borderRadius: KansoRadius.xlAll,
              ),
              child: Icon(icon, size: 32, color: palette.onInvertedSurface),
            ),
            const SizedBox(height: KansoSpace.md),
            if (eyebrow != null) ...[
              Text(eyebrow!.toUpperCase(), style: textTheme.labelSmall),
              const SizedBox(height: KansoSpace.xxs),
            ],
            Semantics(
              header: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: textTheme.titleLarge,
              ),
            ),
            if (message != null) ...[
              const SizedBox(height: KansoSpace.xs),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: TextStyle(color: palette.textSecondary),
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: KansoSpace.lg),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: palette.primary,
                  foregroundColor: palette.onPrimary,
                  minimumSize: const Size(0, KansoIconSize.minTapTarget),
                  padding: const EdgeInsets.symmetric(
                    horizontal: KansoSpace.lg,
                  ),
                  shape: const RoundedRectangleBorder(
                    borderRadius: KansoRadius.pillAll,
                  ),
                ),
                onPressed: onAction,
                icon: Icon(actionIcon),
                label: Text(
                  actionLabel!,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
