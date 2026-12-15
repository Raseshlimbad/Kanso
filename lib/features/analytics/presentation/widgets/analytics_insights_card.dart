import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/kanso_colors.dart';
import '../../../../core/theme/kanso_dyes.dart';
import '../../../../core/theme/kanso_tokens.dart';
import '../../../../core/ui/kanso_ui.dart';

/// What the numbers say, written as short plain sentences with a brush dot.
class AnalyticsInsightsCard extends StatelessWidget {
  const AnalyticsInsightsCard({super.key, required this.sentences});

  final List<String> sentences;

  static const List<Color> _dots = [
    KansoDyes.persimmon,
    KansoDyes.indigo,
    KansoDyes.teaGreen,
    KansoDyes.plum,
  ];

  @override
  Widget build(BuildContext context) {
    if (sentences.isEmpty) return const SizedBox.shrink();
    final palette = context.kanso;
    final textTheme = Theme.of(context).textTheme;
    return KansoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('What your days say', style: textTheme.titleSmall),
          for (var i = 0; i < sentences.length; i++)
            Padding(
              padding: const EdgeInsets.only(top: KansoSpace.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Container(
                      width: KansoSpace.xs,
                      height: KansoSpace.xs,
                      decoration: BoxDecoration(
                        color: palette.resolveAccent(_dots[i % _dots.length]),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  const SizedBox(width: KansoSpace.sm),
                  Expanded(
                    child: Text(
                      sentences[i],
                      style: textTheme.bodyMedium?.copyWith(
                        color: palette.textPrimary,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
