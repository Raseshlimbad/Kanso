import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/kanso_colors.dart';
import '../../../../core/theme/kanso_tokens.dart';
import '../../domain/idea_card.dart';
import 'idea_stage_style.dart';

/// Waiting · Growing · Bloomed · All, with counts. A null stage is All.
class IdeaPlatformTabs extends StatelessWidget {
  const IdeaPlatformTabs({
    super.key,
    required this.selected,
    required this.counts,
    required this.onSelect,
  });

  final IdeaStage? selected;
  final Map<IdeaStage, int> counts;
  final ValueChanged<IdeaStage?> onSelect;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final textTheme = Theme.of(context).textTheme;
    final allCount = counts.entries
        .where((e) => e.key != IdeaStage.letGo)
        .fold<int>(0, (sum, e) => sum + e.value);
    final tabs = <(IdeaStage?, String, int)>[
      for (final s in [IdeaStage.seed, IdeaStage.sprout, IdeaStage.bloom])
        (s, s.platformLabel, counts[s] ?? 0),
      (null, 'All', allCount),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final (stage, label, count) in tabs)
            Semantics(
              selected: stage == selected,
              button: true,
              child: InkWell(
                borderRadius: KansoRadius.smAll,
                onTap: () => onSelect(stage),
                child: Container(
                  constraints: const BoxConstraints(
                    minHeight: KansoIconSize.minTapTarget,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: KansoSpace.sm,
                  ),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        width: 2,
                        color:
                            stage == selected
                                ? (stage == null
                                    ? palette.textPrimary
                                    : palette.resolveAccent(stage.dye))
                                : Colors.transparent,
                      ),
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '$label $count',
                    style: textTheme.labelLarge?.copyWith(
                      fontWeight:
                          stage == selected ? FontWeight.w700 : FontWeight.w500,
                      color:
                          stage == selected
                              ? palette.textPrimary
                              : palette.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
