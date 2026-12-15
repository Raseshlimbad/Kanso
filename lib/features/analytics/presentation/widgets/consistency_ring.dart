import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/kanso_colors.dart';

/// Precision precision radial tick-mark dial (0..100%) for consistency.
class ConsistencyRing extends StatelessWidget {
  const ConsistencyRing({
    super.key,
    required this.rate,
    this.size = 124,
    this.accent = KansoColors.matchaSage,
  });

  final double rate;
  final double size;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final resolvedAccent = palette.resolveAccent(accent);
    final clamped = rate.clamp(0.0, 1.0);
    final percent = (clamped * 100).round();

    return Semantics(
      label: 'Consistency score: $percent%',
      excludeSemantics: true,
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: Size(size, size),
              painter: _TickDialPainter(
                progress: clamped,
                activeColor: resolvedAccent,
                inactiveColor: palette.borderHairline,
              ),
            ),
            Padding(
              padding: EdgeInsets.all(size * 0.2),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$percent%',
                      style: TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.w700,
                        color: palette.textPrimary,
                        height: 1.0,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Consistency',
                      style: TextStyle(
                        fontSize: 10,
                        color: palette.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: 6,
              left: 16,
              right: 16,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '0',
                    style: TextStyle(fontSize: 9.5, color: palette.textMuted),
                  ),
                  Text(
                    '100',
                    style: TextStyle(fontSize: 9.5, color: palette.textMuted),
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

class _TickDialPainter extends CustomPainter {
  _TickDialPainter({
    required this.progress,
    required this.activeColor,
    required this.inactiveColor,
  });

  final double progress;
  final Color activeColor;
  final Color inactiveColor;

  @override
  void paint(Canvas canvas, Size size) {
    const tickCount = 36;
    const startAngle = 150 * math.pi / 180;
    const sweepAngle = 240 * math.pi / 180;
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = (math.min(size.width, size.height) / 2) - 4;
    final activeTicks = (progress * tickCount).round();

    for (var i = 0; i <= tickCount; i++) {
      final t = i / tickCount;
      final angle = startAngle + sweepAngle * t;
      final isMajor = i % 9 == 0;
      final tickLen = isMajor ? 10.0 : 6.5;
      final innerRadius = outerRadius - tickLen;

      final p1 = Offset(
        center.dx + innerRadius * math.cos(angle),
        center.dy + innerRadius * math.sin(angle),
      );
      final p2 = Offset(
        center.dx + outerRadius * math.cos(angle),
        center.dy + outerRadius * math.sin(angle),
      );

      final paint =
          Paint()
            ..color =
                i <= activeTicks && progress > 0 ? activeColor : inactiveColor
            ..strokeWidth = isMajor ? 2.2 : 1.5
            ..strokeCap = StrokeCap.round;

      canvas.drawLine(p1, p2, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _TickDialPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.inactiveColor != inactiveColor;
  }
}
