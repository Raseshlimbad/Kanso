import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/kanso_colors.dart';
import '../../../../core/utils/date_key.dart';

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
              style: TextStyle(fontSize: 12, color: palette.textMuted),
            ),
            if (entries.length > 2)
              Text(
                midLabel,
                style: TextStyle(fontSize: 12, color: palette.textMuted),
              ),
            Text(
              endLabel,
              style: TextStyle(fontSize: 12, color: palette.textMuted),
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
