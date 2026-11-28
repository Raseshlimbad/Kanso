import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/kanso_colors.dart';
import '../../../../core/utils/date_key.dart';

/// Smooth custom-painted pastel progress ring for overall consistency score.
class ConsistencyRing extends StatelessWidget {
  const ConsistencyRing({
    super.key,
    required this.rate,
    this.size = 112,
    this.accent = KansoColors.matchaSage,
  });

  final double rate;
  final double size;
  final Color accent;

  @override
  Widget build(BuildContext context) {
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
            painter: _RingPainter(progress: clamped, accent: accent),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$percent%',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: accent,
                ),
              ),
              const Text(
                'Consistency',
                style: TextStyle(
                  fontSize: 10,
                  color: KansoColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.progress, required this.accent});

  final double progress;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 10.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;

    final trackPaint =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..color = KansoColors.bgSubtle;

    final arcPaint =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.round
          ..color = accent;

    canvas.drawCircle(center, radius, trackPaint);
    if (progress > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        arcPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.accent != accent;
  }
}

/// Custom-painted pastel area/line chart for daily completion rates.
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
    final entries = dailyRates.entries.toList();
    if (entries.isEmpty) {
      return const SizedBox(
        height: 120,
        child: Center(
          child: Text(
            'No data in this date range',
            style: TextStyle(fontSize: 12, color: KansoColors.textMuted),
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
              accent: accent,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              startLabel,
              style: const TextStyle(
                fontSize: 11,
                color: KansoColors.textMuted,
              ),
            ),
            if (entries.length > 2)
              Text(
                midLabel,
                style: const TextStyle(
                  fontSize: 11,
                  color: KansoColors.textMuted,
                ),
              ),
            Text(
              endLabel,
              style: const TextStyle(
                fontSize: 11,
                color: KansoColors.textMuted,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _TrendPainter extends CustomPainter {
  _TrendPainter({required this.values, required this.accent});

  final List<double> values;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    const topPad = 8.0;
    const bottomPad = 8.0;
    final usableHeight = size.height - topPad - bottomPad;

    final gridPaint =
        Paint()
          ..color = KansoColors.borderHairline.withValues(alpha: 0.7)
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
              accent.withValues(alpha: 0.30),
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
    return oldDelegate.values != values || oldDelegate.accent != accent;
  }
}

/// 7-day vertical pastel bar chart highlighting your strongest day of the week.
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
    final percent = (rate * 100).round();
    final barColor = isBest ? KansoColors.buttercream : KansoColors.matchaSage;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            percent > 0 ? '$percent%' : '–',
            style: TextStyle(
              fontSize: 10,
              color:
                  isBest ? KansoColors.buttercream : KansoColors.textSecondary,
              fontWeight: isBest ? FontWeight.w600 : FontWeight.w400,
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
                  color: KansoColors.bgSubtle,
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
                              ? KansoColors.borderHairline
                              : barColor.withValues(
                                alpha: isBest ? 0.95 : 0.65,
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
              color:
                  isBest ? KansoColors.buttercream : KansoColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
