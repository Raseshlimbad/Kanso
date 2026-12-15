import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/kanso_colors.dart';
import '../../../../core/theme/kanso_tokens.dart';
import '../../../../core/ui/kanso_ui.dart';
import '../../../../core/utils/date_key.dart';
import '../../domain/habit.dart';
import 'habit_value_controls.dart';

/// Card for one day of a habit: the date, its logged value with quick
/// controls, and that day's note with an Add/Edit button.
class HabitSelectedDayCard extends StatelessWidget {
  const HabitSelectedDayCard({
    super.key,
    required this.habit,
    required this.dateKey,
    required this.log,
    required this.accent,
    required this.onToggleComplete,
    required this.onValueCommitted,
    required this.onEditNote,
  });

  final Habit habit;
  final String dateKey;
  final HabitLog? log;
  final Color accent;
  final Future<void> Function() onToggleComplete;
  final Future<void> Function(double value) onValueCommitted;
  final VoidCallback onEditNote;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final textTheme = Theme.of(context).textTheme;
    final note = log?.note?.trim() ?? '';
    final hasNote = note.isNotEmpty;
    final formattedDate = DateFormat(
      'EEE, MMM d, yyyy',
    ).format(DateKey.parse(dateKey));

    return KansoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(formattedDate, style: textTheme.titleMedium),
                    const SizedBox(height: KansoSpace.xxs),
                    Text(
                      _statusSubtitle(),
                      style: textTheme.bodySmall?.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              HabitValueControls(
                habit: habit,
                currentValue: log?.value ?? 0.0,
                isCompleted: log?.completed ?? false,
                accent: accent,
                onToggleComplete: onToggleComplete,
                onValueCommitted: onValueCommitted,
              ),
            ],
          ),
          const Divider(height: KansoSpace.lg),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: KansoSpace.sm),
                child: Icon(
                  Icons.notes_rounded,
                  size: KansoIconSize.sm,
                  color: palette.textSecondary,
                ),
              ),
              const SizedBox(width: KansoSpace.xs),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: KansoSpace.xs),
                  child: Text(
                    hasNote ? note : 'No note for this day yet.',
                    style: textTheme.bodyMedium?.copyWith(
                      color: hasNote ? palette.textPrimary : palette.textMuted,
                    ),
                  ),
                ),
              ),
              TextButton(
                onPressed: onEditNote,
                child: Text(hasNote ? 'Edit' : 'Add note'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _statusSubtitle() {
    if (habit.parameterType == HabitParameterType.boolean) {
      return (log?.completed ?? false) ? 'Completed' : 'Not logged yet';
    }
    final val = log?.value ?? 0.0;
    final suffix = habit.unit.isEmpty ? '' : ' ${habit.unit}';
    return '${_fmt(val)} of ${_fmt(habit.targetValue)}$suffix';
  }

  static String _fmt(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1);
}
