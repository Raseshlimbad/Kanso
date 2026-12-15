import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/kanso_colors.dart';

/// Precision offline "Today's Read" pulse card.
class TodaysReadCard extends StatelessWidget {
  const TodaysReadCard({
    super.key,
    required this.completed,
    required this.total,
    required this.pct,
    required this.bestStreak,
  });

  final int completed;
  final int total;
  final int pct;
  final int bestStreak;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final headline =
        pct >= 80
            ? 'Anchored Clarity'
            : (pct >= 40 ? 'Building Momentum' : 'Fresh Canvas');
    final subline =
        pct >= 80
            ? 'Strong rhythm today — keep it steady.'
            : (pct > 0
                ? '$completed of $total habits complete so far.'
                : 'Start with one small habit to spark momentum.');
    final paceLabel = pct >= 80 ? 'High' : (pct >= 40 ? 'Steady' : 'Warm-up');

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "TODAY'S READ",
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    headline,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subline,
                    style: TextStyle(
                      fontSize: 12,
                      color: palette.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Wrap (not Row) so large text sizes flow onto a
                  // second line instead of overflowing.
                  Wrap(
                    spacing: 16,
                    runSpacing: 6,
                    children: [
                      _ReadStat('Pace', paceLabel),
                      _ReadStat('Done', '$pct%'),
                      _ReadStat('Streak', '${bestStreak}d'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 56,
              height: 56,
              child: CustomPaint(
                painter: _MiniTickGaugePainter(
                  progress: total == 0 ? 0 : (completed / total),
                  activeColor: palette.primary,
                  inactiveColor: palette.borderHairline,
                ),
                child: Center(
                  child: Text(
                    '$pct',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: palette.textPrimary,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReadStat extends StatelessWidget {
  const _ReadStat(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 10, color: palette.textMuted)),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: palette.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _MiniTickGaugePainter extends CustomPainter {
  _MiniTickGaugePainter({
    required this.progress,
    required this.activeColor,
    required this.inactiveColor,
  });

  final double progress;
  final Color activeColor;
  final Color inactiveColor;

  @override
  void paint(Canvas canvas, Size size) {
    const ticks = 20;
    const startAngle = 150 * math.pi / 180;
    const sweepAngle = 240 * math.pi / 180;
    final center = Offset(size.width / 2, size.height / 2);
    final outer = (math.min(size.width, size.height) / 2) - 2;
    final active = (progress.clamp(0.0, 1.0) * ticks).round();

    for (var i = 0; i <= ticks; i++) {
      final angle = startAngle + sweepAngle * (i / ticks);
      final p1 = Offset(
        center.dx + (outer - 5.5) * math.cos(angle),
        center.dy + (outer - 5.5) * math.sin(angle),
      );
      final p2 = Offset(
        center.dx + outer * math.cos(angle),
        center.dy + outer * math.sin(angle),
      );
      final paint =
          Paint()
            ..color = i <= active && progress > 0 ? activeColor : inactiveColor
            ..strokeWidth = 1.6
            ..strokeCap = StrokeCap.round;
      canvas.drawLine(p1, p2, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _MiniTickGaugePainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.activeColor != activeColor;
  }
}
