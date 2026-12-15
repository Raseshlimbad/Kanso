import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/kanso_colors.dart';
import '../../domain/analytics_summary.dart';

class AnalyticsInsightBanner extends StatelessWidget {
  const AnalyticsInsightBanner({
    super.key,
    required this.summary,
    required this.bestWeekdayName,
  });

  final DateRangeAnalytics summary;
  final String? bestWeekdayName;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final accent = palette.resolveAccent(KansoColors.softLavender);
    final moodInsight = summary.topMoodInsight;
    final String message;

    if (moodInsight != null && moodInsight.moodDelta > 0.2) {
      message =
          'On days you complete ${moodInsight.habitName}, your average mood is '
          '${moodInsight.avgMoodWhenDone.toStringAsFixed(1)}/5 vs. '
          '${moodInsight.avgMoodWhenMissed.toStringAsFixed(1)}/5 when skipped.';
    } else if (bestWeekdayName != null) {
      final rate =
          ((summary.weekdayCompletionRates[summary.bestWeekday!] ?? 0) * 100)
              .round();
      message =
          'Your strongest rhythm is on $bestWeekdayName ($rate% average habit completion across ${summary.totalDays} days).';
    } else {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color:
            palette.isMonochrome
                ? palette.bgCard
                : accent.withValues(alpha: palette.isDark ? 0.12 : 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color:
              palette.isMonochrome
                  ? palette.borderHairline
                  : accent.withValues(alpha: 0.30),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.auto_awesome_rounded, size: 18, color: accent),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 13,
                height: 1.4,
                color: palette.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
