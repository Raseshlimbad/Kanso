import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/kanso_colors.dart';
import '../../../../core/theme/kanso_tokens.dart';
import '../../domain/idea_card.dart';
import 'idea_stage_style.dart';

/// Seed → Sprout → Bloom stations with a rail that fills as the ticket is
/// punched forward, plus the "Punch forward" button.
class IdeaStageRail extends StatelessWidget {
  const IdeaStageRail({super.key, required this.stage, required this.onPunch});

  final IdeaStage stage;

  /// Null when the ticket cannot move on (bloomed or let go).
  final VoidCallback? onPunch;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final textTheme = Theme.of(context).textTheme;
    const stations = [IdeaStage.seed, IdeaStage.sprout, IdeaStage.bloom];
    final reached = stations.indexOf(stage);
    final next = stage.next;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          label: 'Stage: ${stage.label}',
          excludeSemantics: true,
          child: Row(
            children: [
              for (var i = 0; i < stations.length; i++) ...[
                if (i > 0)
                  Expanded(
                    child: Container(
                      height: 3,
                      color:
                          i <= reached
                              ? palette.resolveAccent(stations[i].dye)
                              : palette.borderHairline,
                    ),
                  ),
                _Station(stage: stations[i], reached: i <= reached),
              ],
            ],
          ),
        ),
        const SizedBox(height: KansoSpace.xxs),
        Row(
          children: [
            for (var i = 0; i < stations.length; i++)
              Expanded(
                child: Text(
                  stations[i].label,
                  textAlign: switch (i) {
                    0 => TextAlign.start,
                    1 => TextAlign.center,
                    _ => TextAlign.end,
                  },
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelSmall?.copyWith(
                    color:
                        stations[i] == stage
                            ? palette.textPrimary
                            : palette.textMuted,
                    fontWeight: stations[i] == stage ? FontWeight.w700 : null,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: KansoSpace.sm),
        OutlinedButton.icon(
          onPressed: next == null ? null : onPunch,
          icon: Icon(next == null ? Icons.check_rounded : next.icon),
          label: Text(switch (stage) {
            IdeaStage.seed => 'Punch forward to Sprout',
            IdeaStage.sprout => 'Punch forward to Bloom',
            IdeaStage.bloom => 'Bloomed',
            IdeaStage.letGo => 'Let go',
          }),
        ),
      ],
    );
  }
}

class _Station extends StatelessWidget {
  const _Station({required this.stage, required this.reached});

  final IdeaStage stage;
  final bool reached;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final color = palette.resolveAccent(stage.dye);
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: reached ? color : palette.bgCard,
        border: Border.all(
          color: reached ? color : palette.borderHairline,
          width: 2,
        ),
      ),
      child: Icon(
        stage.icon,
        size: KansoIconSize.md,
        color: reached ? palette.inkOnAccent(color) : palette.textMuted,
      ),
    );
  }
}
