import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/kanso_appearance.dart';
import '../../../../core/theme/kanso_colors.dart';
import '../../../../core/theme/kanso_dyes.dart';
import '../../../../core/theme/kanso_tokens.dart';
import '../../../../core/ui/kanso_ui.dart';
import '../../domain/analytics_insights.dart';

/// The Kanso score: one number for the window, a nature line, and how it
/// moved since the window before.
class AnalyticsScoreCard extends StatelessWidget {
  const AnalyticsScoreCard({
    super.key,
    required this.score,
    this.previousScore,
    this.previousLabel,
  });

  final int score;
  final int? previousScore;
  final String? previousLabel;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final textTheme = Theme.of(context).textTheme;
    final seal = palette.resolveAccent(KansoDyes.vermilion);
    final change =
        previousScore == null || previousLabel == null
            ? null
            : kansoScoreChange(score, previousScore!, previousLabel!);
    final rising = previousScore != null && score >= previousScore!;
    final phrase = kansoScorePhrase(score);

    return Semantics(
      container: true,
      label: 'Kanso score $score. $phrase${change == null ? '' : ' $change.'}',
      excludeSemantics: true,
      child: KansoCard(
        child: Row(
          children: [
            Text(
              '$score',
              style: textTheme.displayMedium?.copyWith(
                fontFamily:
                    palette.isInk ? KansoTypography.inkDisplayFamily : null,
                color: seal,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: KansoSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'KANSO SCORE',
                    style: textTheme.labelSmall?.copyWith(
                      fontFamily: KansoTypography.inkMonoFamily,
                      color: palette.textSecondary,
                      letterSpacing: 0.6,
                    ),
                  ),
                  const SizedBox(height: KansoSpace.xxs),
                  Text(phrase, style: textTheme.titleMedium),
                  if (change != null) ...[
                    const SizedBox(height: KansoSpace.xxs),
                    Text(
                      change,
                      style: textTheme.bodySmall?.copyWith(
                        color:
                            rising
                                ? palette.resolveAccent(KansoDyes.teaGreen)
                                : palette.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
