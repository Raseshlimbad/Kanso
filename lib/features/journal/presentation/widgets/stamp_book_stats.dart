import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/kanso_colors.dart';
import '../../../../core/theme/kanso_tokens.dart';
import '../../../../core/ui/kanso_ui.dart';
import 'journal_content.dart';

/// Three month stats under the stamp book: stamps, the usual weather and
/// the longest run of days in a row.
class StampBookStats extends StatelessWidget {
  const StampBookStats({
    super.key,
    required this.stamps,
    required this.weather,
    required this.longestRun,
  });

  final int stamps;
  final JournalMoodOption? weather;
  final int longestRun;

  @override
  Widget build(BuildContext context) {
    final tiles = [
      _Stat(value: '$stamps', label: stamps == 1 ? 'stamp' : 'stamps'),
      _Stat(
        value: weather == null ? '–' : 'mostly',
        label:
            weather == null ? 'no weather yet' : weather!.label.toLowerCase(),
        icon: weather?.icon,
        iconColor: weather?.color,
      ),
      _Stat(value: '$longestRun', label: 'in a row'),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = MediaQuery.textScalerOf(context).scale(1);
        final narrow = constraints.maxWidth / scale < 300;
        if (narrow) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final tile in tiles) ...[
                tile,
                if (tile != tiles.last) const SizedBox(height: KansoSpace.xs),
              ],
            ],
          );
        }
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final tile in tiles) ...[
                Expanded(child: tile),
                if (tile != tiles.last) const SizedBox(width: KansoSpace.xs),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.value,
    required this.label,
    this.icon,
    this.iconColor,
  });

  final String value;
  final String label;
  final IconData? icon;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      container: true,
      label: '$value $label',
      excludeSemantics: true,
      child: KansoCard(
        padding: const EdgeInsets.all(KansoSpace.sm),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null)
              Icon(
                icon,
                color: palette.resolveAccent(iconColor ?? palette.primary),
                size: KansoIconSize.md,
              ),
            Text(
              value,
              textAlign: TextAlign.center,
              style: textTheme.titleLarge,
            ),
            Text(
              label,
              textAlign: TextAlign.center,
              style: textTheme.bodySmall?.copyWith(
                color: palette.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
