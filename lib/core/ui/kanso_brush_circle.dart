import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/kanso_tokens.dart';

/// A hand-drawn looking ring that fills like a brush stroke as [progress]
/// goes from 0 to 1. Used for the day meter and the log dial.
class KansoBrushCircle extends StatelessWidget {
  const KansoBrushCircle({
    super.key,
    required this.progress,
    required this.color,
    required this.trackColor,
    this.size = 92,
    this.strokeWidth = 9,
    this.semanticsLabel,
    this.child,
  });

  final double progress;
  final Color color;
  final Color trackColor;
  final double size;
  final double strokeWidth;
  final String? semanticsLabel;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final target = progress.clamp(0.0, 1.0);
    return Semantics(
      label: semanticsLabel,
      child: SizedBox.square(
        dimension: size,
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: target),
          duration: KansoMotion.of(context, const Duration(milliseconds: 800)),
          curve: Curves.easeOutCubic,
          builder:
              (context, value, child) => CustomPaint(
                painter: _BrushCirclePainter(
                  progress: value,
                  color: color,
                  trackColor: trackColor,
                  strokeWidth: strokeWidth,
                ),
                child: child,
              ),
          child: Center(child: child),
        ),
      ),
    );
  }
}

class _BrushCirclePainter extends CustomPainter {
  _BrushCirclePainter({
    required this.progress,
    required this.color,
    required this.trackColor,
    required this.strokeWidth,
  });

  final double progress;
  final Color color;
  final Color trackColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - strokeWidth;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth * 0.35,
    );
    if (progress <= 0) return;

    // Draw the stroke as many short segments whose width swells and thins,
    // like ink from a brush: heavy at the start, light at the tail.
    const steps = 90;
    final sweep = 2 * math.pi * progress;
    const start = -math.pi / 2 - 0.12;
    final paint =
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round;
    final count = math.max(2, (steps * progress).round());
    for (var i = 0; i < count; i++) {
      final t0 = i / count;
      final t1 = (i + 1) / count;
      final wobble = 1 + 0.06 * math.sin(t0 * 9);
      final taper = 1.0 - 0.55 * math.pow(t0, 2.2);
      paint.strokeWidth = strokeWidth * taper * wobble;
      final r = radius + 1.2 * math.sin(t0 * 5);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: r),
        start + sweep * t0,
        sweep * (t1 - t0) + 0.01,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BrushCirclePainter old) {
    return old.progress != progress ||
        old.color != color ||
        old.trackColor != trackColor ||
        old.strokeWidth != strokeWidth;
  }
}
