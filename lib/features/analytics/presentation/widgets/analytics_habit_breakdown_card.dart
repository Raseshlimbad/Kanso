import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/kanso_colors.dart';
import '../../../habits/domain/habit.dart';
import '../../../habits/presentation/widgets/habit_icons.dart';
import '../../domain/analytics_summary.dart';

class AnalyticsHabitBreakdownCard extends StatelessWidget {
  const AnalyticsHabitBreakdownCard({super.key, required this.stat});

  final HabitRangeStats stat;

  String _fmt(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final habit = stat.habit;
    final accent = palette.resolveAccent(parseHexColor(habit.colorHex));
    final percent = (stat.completionRate * 100).round();
    final isNumeric = habit.parameterType != HabitParameterType.boolean;
    final unitSuffix = habit.unit.isEmpty ? '' : ' ${habit.unit}';

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(habitIconFor(habit.iconName), size: 18, color: accent),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    habit.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                Text(
                  '$percent%',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: accent,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: stat.completionRate.clamp(0.0, 1.0),
                minHeight: 7,
                backgroundColor: palette.bgSubtle,
                valueColor: AlwaysStoppedAnimation<Color>(accent),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 4,
              children: [
                Text(
                  '${stat.completedDays}/${stat.totalDaysInRange} days',
                  style: TextStyle(fontSize: 12, color: palette.textSecondary),
                ),
                Text(
                  'Best streak: ${stat.longestStreakInRange}d',
                  style: TextStyle(fontSize: 12, color: palette.textSecondary),
                ),
                if (isNumeric && stat.totalLoggedValue > 0)
                  Text(
                    'Total: ${_fmt(stat.totalLoggedValue)}$unitSuffix · Avg: ${_fmt(stat.averageLoggedValue)}$unitSuffix',
                    style: TextStyle(fontSize: 12, color: accent),
                  ),
                if (stat.notesCount > 0)
                  Text(
                    '${stat.notesCount} ${stat.notesCount == 1 ? 'note' : 'notes'}',
                    style: TextStyle(
                      fontSize: 12,
                      color: palette.textSecondary,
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
