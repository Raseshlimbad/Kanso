import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/kanso_colors.dart';
import '../../domain/analytics_summary.dart';
import 'consistency_ring.dart';

class AnalyticsHeroCard extends StatelessWidget {
  const AnalyticsHeroCard({
    super.key,
    required this.summary,
    required this.bestWeekdayName,
  });

  final DateRangeAnalytics summary;
  final String bestWeekdayName;

  @override
  Widget build(BuildContext context) {
    final moodText =
        summary.averageMoodScore == null
            ? '–'
            : '${summary.averageMoodScore!.toStringAsFixed(1)} / 5';

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            ConsistencyRing(rate: summary.overallCompletionRate),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                children: [
                  Row(
                    children: [
                      _KpiMiniTile(
                        label: 'Avg Weather',
                        value: moodText,
                        rawAccent: KansoColors.powderSky,
                      ),
                      const SizedBox(width: 8),
                      _KpiMiniTile(
                        label: 'Best Day',
                        value:
                            bestWeekdayName.length > 3
                                ? bestWeekdayName.substring(0, 3)
                                : bestWeekdayName,
                        rawAccent: KansoColors.buttercream,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _KpiMiniTile(
                        label: 'Journals',
                        value: '${summary.journalEntriesCount}',
                        rawAccent: KansoColors.softLavender,
                      ),
                      const SizedBox(width: 8),
                      _KpiMiniTile(
                        label: 'Ideas',
                        value: '${summary.ideasCapturedCount}',
                        rawAccent: KansoColors.warmPeach,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _KpiMiniTile extends StatelessWidget {
  const _KpiMiniTile({
    required this.label,
    required this.value,
    required this.rawAccent,
  });

  final String label;
  final String value;
  final Color rawAccent;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final accent = palette.resolveAccent(rawAccent);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: palette.bgSubtle,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: accent,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(fontSize: 12, color: palette.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
