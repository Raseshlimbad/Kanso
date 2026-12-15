import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/kanso_colors.dart';
import '../../../../core/theme/kanso_tokens.dart';
import '../../domain/habit.dart';
import 'habit_icons.dart';

/// Habit icon tile, name and description at the top of the detail screen.
class HabitDetailHeader extends StatelessWidget {
  const HabitDetailHeader({
    super.key,
    required this.habit,
    required this.rawAccent,
    required this.accent,
  });

  final Habit habit;
  final Color rawAccent;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: KansoSpace.sm),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: palette.iconTileFill(rawAccent),
              borderRadius: BorderRadius.circular(KansoRadius.lg),
            ),
            child: Icon(habitIconFor(habit.iconName), color: accent, size: 26),
          ),
          const SizedBox(width: KansoSpace.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(habit.name, style: textTheme.headlineMedium),
                const SizedBox(height: 2),
                Text(
                  habit.description.isEmpty
                      ? habit.parameterType.label
                      : habit.description,
                  style: textTheme.bodyMedium?.copyWith(
                    color: palette.textSecondary,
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
