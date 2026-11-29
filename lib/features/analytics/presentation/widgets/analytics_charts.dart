import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/kanso_colors.dart';
import '../../../../core/utils/date_key.dart';

/// FocusPilot-inspired precision radial tick-mark dial (0..100%) for consistency.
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

    return SizedBox(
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
          Column(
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
                style: TextStyle(fontSize: 10, color: palette.textSecondary),
              ),
            ],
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

/// Custom-painted area/line chart for daily completion rates.
class DailyTrendChart extends StatelessWidget {
  const DailyTrendChart({
    super.key,
    required this.dailyRates,
    this.accent = KansoColors.powderSky,
  });

  final Map<String, double> dailyRates;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final resolvedAccent = palette.resolveAccent(accent);
    final entries = dailyRates.entries.toList();
    if (entries.isEmpty) {
      return SizedBox(
        height: 120,
        child: Center(
          child: Text(
            'No data in this date range',
            style: TextStyle(fontSize: 12, color: palette.textMuted),
          ),
        ),
      );
    }

    final startLabel = DateFormat(
      'MMM d',
    ).format(DateKey.parse(entries.first.key));
    final midLabel = DateFormat(
      'MMM d',
    ).format(DateKey.parse(entries[entries.length ~/ 2].key));
    final endLabel = DateFormat(
      'MMM d',
    ).format(DateKey.parse(entries.last.key));

    return Column(
      children: [
        SizedBox(
          height: 130,
          width: double.infinity,
          child: CustomPaint(
            painter: _TrendPainter(
              values: entries.map((e) => e.value).toList(),
              accent: resolvedAccent,
              gridColor: palette.borderHairline,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              startLabel,
              style: TextStyle(fontSize: 11, color: palette.textMuted),
            ),
            if (entries.length > 2)
              Text(
                midLabel,
                style: TextStyle(fontSize: 11, color: palette.textMuted),
              ),
            Text(
              endLabel,
              style: TextStyle(fontSize: 11, color: palette.textMuted),
            ),
          ],
        ),
      ],
    );
  }
}

class _TrendPainter extends CustomPainter {
  _TrendPainter({
    required this.values,
    required this.accent,
    required this.gridColor,
  });

  final List<double> values;
  final Color accent;
  final Color gridColor;

  @override
  void paint(Canvas canvas, Size size) {
    const topPad = 8.0;
    const bottomPad = 8.0;
    final usableHeight = size.height - topPad - bottomPad;

    final gridPaint =
        Paint()
          ..color = gridColor.withValues(alpha: 0.7)
          ..strokeWidth = 1;

    for (final level in [0.0, 0.5, 1.0]) {
      final y = topPad + usableHeight * (1.0 - level);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    if (values.isEmpty) return;

    final points = <Offset>[];
    final count = values.length;
    for (var i = 0; i < count; i++) {
      final x = count == 1 ? size.width / 2 : (i / (count - 1)) * size.width;
      final clamped = values[i].clamp(0.0, 1.0);
      final y = topPad + usableHeight * (1.0 - clamped);
      points.add(Offset(x, y));
    }

    if (points.length == 1) {
      final dotPaint = Paint()..color = accent;
      canvas.drawCircle(points.first, 4.5, dotPaint);
      return;
    }

    final linePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      final prev = points[i - 1];
      final curr = points[i];
      final midX = (prev.dx + curr.dx) / 2;
      linePath.cubicTo(midX, prev.dy, midX, curr.dy, curr.dx, curr.dy);
    }

    final areaPath =
        Path.from(linePath)
          ..lineTo(points.last.dx, topPad + usableHeight)
          ..lineTo(points.first.dx, topPad + usableHeight)
          ..close();

    final areaPaint =
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              accent.withValues(alpha: 0.24),
              accent.withValues(alpha: 0.02),
            ],
          ).createShader(Rect.fromLTWH(0, topPad, size.width, usableHeight));

    final strokePaint =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..strokeCap = StrokeCap.round
          ..color = accent;

    canvas.drawPath(areaPath, areaPaint);
    canvas.drawPath(linePath, strokePaint);
  }

  @override
  bool shouldRepaint(covariant _TrendPainter oldDelegate) {
    return oldDelegate.values != values ||
        oldDelegate.accent != accent ||
        oldDelegate.gridColor != gridColor;
  }
}

/// 7-day vertical bar chart highlighting your strongest day of the week.
class WeekdayRhythmChart extends StatelessWidget {
  const WeekdayRhythmChart({
    super.key,
    required this.weekdayRates,
    required this.bestWeekday,
  });

  final Map<int, double> weekdayRates;
  final int? bestWeekday;

  static const _labels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 124,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var day = 1; day <= 7; day++)
            Expanded(
              child: _WeekdayBar(
                label: _labels[day - 1],
                rate: (weekdayRates[day] ?? 0.0).clamp(0.0, 1.0),
                isBest: bestWeekday == day,
              ),
            ),
        ],
      ),
    );
  }
}

class _WeekdayBar extends StatelessWidget {
  const _WeekdayBar({
    required this.label,
    required this.rate,
    required this.isBest,
  });

  final String label;
  final double rate;
  final bool isBest;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final percent = (rate * 100).round();
    final bestColor = palette.resolveAccent(KansoColors.buttercream);
    final normalColor = palette.resolveAccent(KansoColors.matchaSage);
    final barColor = isBest ? bestColor : normalColor;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            percent > 0 ? '$percent%' : '–',
            style: TextStyle(
              fontSize: 10,
              color: isBest ? bestColor : palette.textSecondary,
              fontWeight: isBest ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                width: 22,
                height: double.infinity,
                decoration: BoxDecoration(
                  color: palette.bgSubtle,
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.bottomCenter,
                child: FractionallySizedBox(
                  heightFactor: rate == 0 ? 0.04 : rate.clamp(0.08, 1.0),
                  widthFactor: 1,
                  child: Container(
                    decoration: BoxDecoration(
                      color:
                          rate == 0
                              ? palette.borderHairline
                              : barColor.withValues(
                                alpha: isBest ? 0.95 : 0.55,
                              ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isBest ? FontWeight.w700 : FontWeight.w500,
              color: isBest ? bestColor : palette.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
