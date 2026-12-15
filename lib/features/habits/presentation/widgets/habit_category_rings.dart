import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/kanso_colors.dart';
import '../controllers/habits_controller.dart';

/// Precision thin-stroke category progress rings row.
class HabitCategoryRings extends StatelessWidget {
  const HabitCategoryRings({
    super.key,
    required this.viewState,
    required this.selectedDateKey,
    required this.activeCategory,
    required this.onSelectCategory,
  });

  final HabitsViewState viewState;
  final String selectedDateKey;
  final String? activeCategory;
  final ValueChanged<String> onSelectCategory;

  static const _categoryAccents = {
    'Personal': KansoColors.powderSky,
    'Health': KansoColors.matchaSage,
    'Focus': KansoColors.softLavender,
    'Growth': KansoColors.warmPeach,
    'Mind': KansoColors.blushRose,
  };

  @override
  Widget build(BuildContext context) {
    final grouped = <String, ({int done, int total})>{};
    for (final habit in viewState.habits) {
      final isDone =
          viewState.logFor(habit.id, selectedDateKey)?.completed ?? false;
      final prev = grouped[habit.category] ?? (done: 0, total: 0);
      grouped[habit.category] = (
        done: prev.done + (isDone ? 1 : 0),
        total: prev.total + 1,
      );
    }
    final entries = grouped.entries.toList();
    if (entries.isEmpty) return const SizedBox.shrink();

    // Ring (56) + gap + one label line that grows with the text size.
    final labelHeight = MediaQuery.textScalerOf(context).scale(11) * 1.5;
    return SizedBox(
      height: 56 + 5 + 4 + labelHeight + 2,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: entries.length,
        separatorBuilder: (_, _) => const SizedBox(width: 14),
        itemBuilder: (context, index) {
          final entry = entries[index];
          final palette = context.kanso;
          final raw = _categoryAccents[entry.key] ?? KansoColors.matchaSage;
          final accent = palette.resolveAccent(raw);
          final selected = activeCategory == entry.key;
          final ratio =
              entry.value.total == 0
                  ? 0.0
                  : entry.value.done / entry.value.total;

          return Semantics(
            button: true,
            selected: selected,
            label:
                '${entry.key}: ${entry.value.done} of '
                '${entry.value.total} done',
            excludeSemantics: true,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => onSelectCategory(entry.key),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 56,
                      height: 56,
                      child: CustomPaint(
                        painter: _MiniCategoryRingPainter(
                          progress: ratio,
                          activeColor: accent,
                          trackColor: palette.borderHairline,
                          highlighted: selected,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: FittedBox(
                            child: Text(
                              '${entry.value.done}/${entry.value.total}',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: palette.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      entry.key,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500,
                        color:
                            selected
                                ? palette.textPrimary
                                : palette.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _MiniCategoryRingPainter extends CustomPainter {
  _MiniCategoryRingPainter({
    required this.progress,
    required this.activeColor,
    required this.trackColor,
    required this.highlighted,
  });

  final double progress;
  final Color activeColor;
  final Color trackColor;
  final bool highlighted;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) / 2) - 3;

    final trackPaint =
        Paint()
          ..color = trackColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = highlighted ? 3.2 : 2.2;
    canvas.drawCircle(center, radius, trackPaint);

    if (progress > 0) {
      final activePaint =
          Paint()
            ..color = activeColor
            ..style = PaintingStyle.stroke
            ..strokeWidth = highlighted ? 3.6 : 2.8
            ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * progress.clamp(0.0, 1.0),
        false,
        activePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MiniCategoryRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.highlighted != highlighted;
  }
}
