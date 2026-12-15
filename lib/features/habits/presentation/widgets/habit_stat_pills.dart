import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/kanso_colors.dart';
import '../controllers/habits_controller.dart';

/// Compact streak / best / 30-day rate / total pills on the Habit detail
/// screen.
class HabitStatPills extends StatelessWidget {
  const HabitStatPills({
    super.key,
    required this.stats,
    required this.rawAccent,
    required this.accent,
  });

  final HabitStreakSummary stats;
  final Color rawAccent;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _MetaPill(
          icon: Icons.local_fire_department_outlined,
          label: '${stats.currentStreak} days',
          rawAccent: rawAccent,
          accent: accent,
        ),
        _MetaPill(
          icon: Icons.emoji_events_outlined,
          label: 'Best ${stats.bestStreak}d',
          rawAccent: rawAccent,
          accent: accent,
        ),
        _MetaPill(
          icon: Icons.percent_rounded,
          label: '30d: ${(stats.completionRate30d * 100).round()}%',
          rawAccent: rawAccent,
          accent: accent,
        ),
        _MetaPill(
          icon: Icons.repeat_rounded,
          label: 'Every day · ${stats.totalCompletions} total',
          rawAccent: rawAccent,
          accent: accent,
        ),
      ],
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({
    required this.icon,
    required this.label,
    required this.rawAccent,
    required this.accent,
  });

  final IconData icon;
  final String label;
  final Color rawAccent;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: palette.iconTileFill(rawAccent),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color:
              palette.isMonochrome
                  ? palette.borderHairline
                  : accent.withValues(alpha: 0.25),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: accent),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: palette.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
