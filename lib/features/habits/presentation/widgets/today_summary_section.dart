import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/kanso_colors.dart';
import '../../../../core/theme/kanso_tokens.dart';
import '../../../../core/ui/kanso_ui.dart';
import '../controllers/today_summary_controller.dart';

/// Collapsible "Summary" section below today's habits. The header shows
/// today's progress in one line; opening it reveals [child] (category
/// rings and Today's Read).
class TodaySummarySection extends ConsumerWidget {
  const TodaySummarySection({
    super.key,
    required this.completed,
    required this.total,
    required this.child,
  });

  final int completed;
  final int total;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.kanso;
    final expanded = ref.watch(todaySummaryExpandedProvider);
    final pct = total == 0 ? 0 : ((completed / total) * 100).round();
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          expanded: expanded,
          child: KansoCard(
            padding: const EdgeInsets.symmetric(
              horizontal: KansoSpace.md,
              vertical: KansoSpace.sm,
            ),
            onTap:
                () => ref.read(todaySummaryExpandedProvider.notifier).toggle(),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: KansoIconSize.minTapTarget,
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.insights_rounded,
                    size: KansoIconSize.md,
                    color: palette.textSecondary,
                  ),
                  const SizedBox(width: KansoSpace.sm),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Summary', style: textTheme.titleSmall),
                        Text(
                          '$completed of $total done · $pct%',
                          style: textTheme.bodySmall?.copyWith(
                            color: palette.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  AnimatedRotation(
                    turns: expanded ? 0.5 : 0,
                    duration: KansoMotion.of(context, KansoMotion.fast),
                    child: Icon(
                      Icons.expand_more_rounded,
                      color: palette.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        AnimatedSize(
          duration: KansoMotion.of(context, KansoMotion.medium),
          curve: KansoMotion.mediumCurve,
          alignment: Alignment.topCenter,
          child:
              expanded
                  ? Padding(
                    padding: const EdgeInsets.only(top: KansoSpace.sm),
                    child: child,
                  )
                  : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}
