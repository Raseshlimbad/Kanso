import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/kanso_colors.dart';
import '../../domain/habit.dart';
import 'habit_icons.dart';

/// Tactile segmented circular `+` progress button for numeric habits,
/// and crisp squircle `✓` button for Yes/No habits.
class HabitQuickActionButton extends StatelessWidget {
  const HabitQuickActionButton({
    super.key,
    required this.habit,
    required this.currentValue,
    required this.isCompleted,
    required this.onTap,
    this.onLongPress,
  });

  final Habit habit;
  final double currentValue;
  final bool isCompleted;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final rawAccent = parseHexColor(habit.colorHex);
    final accent = palette.resolveAccent(rawAccent);

    if (habit.parameterType == HabitParameterType.boolean) {
      return Tooltip(
        message: isCompleted ? 'Mark incomplete' : 'Mark complete',
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: isCompleted ? accent : palette.bgCard,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isCompleted ? accent : palette.borderHairline,
                  width: 1.2,
                ),
              ),
              child: Icon(
                Icons.check_rounded,
                size: 21,
                color:
                    isCompleted
                        ? palette.inkOnAccent(accent)
                        : palette.textSecondary,
              ),
            ),
          ),
        ),
      );
    }

    final progress =
        habit.targetValue <= 0
            ? (isCompleted ? 1.0 : 0.0)
            : (currentValue / habit.targetValue).clamp(0.0, 1.0);

    return Tooltip(
      message: 'Tap to log value · Hold to toggle complete',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          onLongPress: onLongPress,
          child: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: palette.bgCard,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: palette.borderHairline, width: 1),
            ),
            child: CustomPaint(
              painter: _SegmentedRingPainter(
                progress: progress,
                activeColor: accent,
                trackColor:
                    palette.isMonochrome
                        ? palette.borderHairline
                        : accent.withValues(alpha: 0.22),
              ),
              child: Center(
                child: Icon(
                  isCompleted ? Icons.check_rounded : Icons.add_rounded,
                  size: 19,
                  color: isCompleted ? accent : palette.textSecondary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SegmentedRingPainter extends CustomPainter {
  _SegmentedRingPainter({
    required this.progress,
    required this.activeColor,
    required this.trackColor,
  });

  final double progress;
  final Color activeColor;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) / 2) - 5.5;
    final rect = Rect.fromCircle(center: center, radius: radius);

    const segments = 8;
    const gapRadians = 0.20;
    const segmentSweep = (2 * math.pi / segments) - gapRadians;
    final activeSegments = (progress * segments).round();

    final trackPaint =
        Paint()
          ..color = trackColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..strokeCap = StrokeCap.round;

    final activePaint =
        Paint()
          ..color = activeColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.8
          ..strokeCap = StrokeCap.round;

    for (var i = 0; i < segments; i++) {
      final startAngle = -math.pi / 2 + i * (segmentSweep + gapRadians);
      canvas.drawArc(
        rect,
        startAngle,
        segmentSweep,
        false,
        i < activeSegments ? activePaint : trackPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SegmentedRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.trackColor != trackColor;
  }
}
