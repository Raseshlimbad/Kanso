import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/kanso_colors.dart';
import '../../../../core/theme/kanso_tokens.dart';
import '../../../../core/ui/kanso_ui.dart';
import '../../../ideas/domain/idea_card.dart';
import '../../../ideas/presentation/widgets/idea_stage_style.dart';

/// Ideas dumped in this window and where they are now: seeds waiting,
/// sprouts growing, blooms done.
class AnalyticsIdeasMovedCard extends StatelessWidget {
  const AnalyticsIdeasMovedCard({
    super.key,
    required this.stageCounts,
    required this.title,
  });

  /// `IdeaStage.name` -> count.
  final Map<String, int> stageCounts;
  final String title;

  static const List<IdeaStage> _shown = [
    IdeaStage.seed,
    IdeaStage.sprout,
    IdeaStage.bloom,
  ];

  String _countLabel(IdeaStage stage) {
    final count = stageCounts[stage.name] ?? 0;
    final name = stage.label.toLowerCase();
    return '$count ${count == 1 ? name : '${name}s'}';
  }

  @override
  Widget build(BuildContext context) {
    final total = _shown.fold<int>(
      0,
      (sum, s) => sum + (stageCounts[s.name] ?? 0),
    );
    if (total == 0) return const SizedBox.shrink();
    final palette = context.kanso;
    final textTheme = Theme.of(context).textTheme;
    return SizedBox(
      width: double.infinity,
      child: KansoCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: textTheme.titleSmall),
            const SizedBox(height: KansoSpace.sm),
            Wrap(
              spacing: KansoSpace.xs,
              runSpacing: KansoSpace.xs,
              children: [
                for (final stage in _shown)
                  Semantics(
                    label: _countLabel(stage),
                    excludeSemantics: true,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: KansoSpace.sm,
                        vertical: KansoSpace.xs,
                      ),
                      decoration: BoxDecoration(
                        color: palette.cardTint(stage.dye),
                        borderRadius: KansoRadius.pillAll,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            stage.icon,
                            size: KansoIconSize.sm,
                            color: palette.resolveAccent(stage.dye),
                          ),
                          const SizedBox(width: KansoSpace.xxs),
                          Text(
                            _countLabel(stage),
                            style: textTheme.bodyMedium?.copyWith(
                              color: palette.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
