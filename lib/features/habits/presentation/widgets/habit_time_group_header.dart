import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/kanso_appearance.dart';
import '../../../../core/theme/kanso_colors.dart';
import '../../../../core/theme/kanso_tokens.dart';
import '../../domain/habit.dart';
import 'habit_time_style.dart';

/// Header of one part of the day on Today. Tap to fold or open it.
class HabitTimeGroupHeader extends StatelessWidget {
  const HabitTimeGroupHeader({
    super.key,
    required this.time,
    required this.done,
    required this.total,
    required this.isNow,
    required this.open,
    required this.onToggle,
  });

  final HabitTimeOfDay time;
  final int done;
  final int total;
  final bool isNow;
  final bool open;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final textTheme = Theme.of(context).textTheme;
    final dye = palette.resolveAccent(time.dye);
    final hint = isNow ? 'now' : time.hint;

    return Semantics(
      button: true,
      expanded: open,
      label: '${time.label}, $done of $total done',
      child: InkWell(
        borderRadius: KansoRadius.mdAll,
        onTap: onToggle,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: KansoIconSize.minTapTarget,
          ),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: dye.withValues(alpha: palette.isDark ? 0.22 : 0.16),
                  shape: BoxShape.circle,
                ),
                child: Icon(time.icon, size: KansoIconSize.md, color: dye),
              ),
              const SizedBox(width: KansoSpace.sm),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: time.label, style: textTheme.titleLarge),
                      TextSpan(
                        text: '  $hint',
                        style: textTheme.bodySmall?.copyWith(
                          color: isNow ? dye : palette.textSecondary,
                          fontWeight: isNow ? FontWeight.w700 : null,
                        ),
                      ),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: KansoSpace.xs),
              ExcludeSemantics(
                child: Text(
                  '$done / $total',
                  style: textTheme.bodySmall?.copyWith(
                    fontFamily: KansoTypography.inkMonoFamily,
                    color: palette.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: KansoSpace.xxs),
              Icon(
                open ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                color: palette.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
