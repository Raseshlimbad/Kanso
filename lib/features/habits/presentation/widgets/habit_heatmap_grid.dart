import 'package:flutter/material.dart';

import '../../../../core/theme/kanso_colors.dart';
import '../../../../core/utils/date_key.dart';
import '../../domain/habit.dart';
import '../habit_icons.dart';

/// GitHub-style contribution heatmap rendered with Kanso Dark Pastel shading.
/// Automatically adapts its visible weeks to fill available card width when
/// [weeks] is omitted.
class HabitHeatmapGrid extends StatelessWidget {
  const HabitHeatmapGrid({
    super.key,
    required this.habit,
    required this.logsByDate,
    this.weeks,
    this.tileSize = 11,
    this.tileSpacing = 3,
    this.referenceDate,
  });

  final Habit habit;
  final Map<String, HabitLog> logsByDate;
  final int? weeks;
  final double tileSize;
  final double tileSpacing;
  final DateTime? referenceDate;

  @override
  Widget build(BuildContext context) {
    final now = referenceDate ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final baseColor = parseHexColor(habit.colorHex);

    return LayoutBuilder(
      builder: (context, constraints) {
        final computedWeeks =
            weeks ??
            ((constraints.maxWidth + tileSpacing) / (tileSize + tileSpacing))
                .floor()
                .clamp(12, 52);

        final totalWidth =
            computedWeeks * (tileSize + tileSpacing) - tileSpacing;
        final totalHeight = 7 * (tileSize + tileSpacing) - tileSpacing;

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          reverse: true,
          child: CustomPaint(
            size: Size(totalWidth, totalHeight),
            painter: _HeatmapPainter(
              habit: habit,
              logsByDate: logsByDate,
              baseColor: baseColor,
              today: today,
              weeks: computedWeeks,
              tileSize: tileSize,
              tileSpacing: tileSpacing,
            ),
          ),
        );
      },
    );
  }
}

class _HeatmapPainter extends CustomPainter {
  _HeatmapPainter({
    required this.habit,
    required this.logsByDate,
    required this.baseColor,
    required this.today,
    required this.weeks,
    required this.tileSize,
    required this.tileSpacing,
  });

  final Habit habit;
  final Map<String, HabitLog> logsByDate;
  final Color baseColor;
  final DateTime today;
  final int weeks;
  final double tileSize;
  final double tileSpacing;

  @override
  void paint(Canvas canvas, Size size) {
    final daysFromMonday = today.weekday - DateTime.monday;
    final currentWeekMonday = today.subtract(Duration(days: daysFromMonday));
    final startMonday = currentWeekMonday.subtract(
      Duration(days: (weeks - 1) * 7),
    );

    final todayKey = DateKey.fromDate(today);
    final fillPaint = Paint()..style = PaintingStyle.fill;
    final todayRingPaint =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = KansoColors.textPrimary;

    for (var col = 0; col < weeks; col++) {
      for (var row = 0; row < 7; row++) {
        final cellDate = startMonday.add(Duration(days: col * 7 + row));
        final left = col * (tileSize + tileSpacing);
        final top = row * (tileSize + tileSpacing);
        final rect = RRect.fromRectAndRadius(
          Rect.fromLTWH(left, top, tileSize, tileSize),
          const Radius.circular(3),
        );

        if (cellDate.isAfter(today)) {
          fillPaint.color = KansoColors.bgSubtle.withValues(alpha: 0.45);
          canvas.drawRRect(rect, fillPaint);
          continue;
        }

        final key = DateKey.fromDate(cellDate);
        final log = logsByDate[key];
        final level = log == null ? 0 : habit.heatmapLevelFor(log.value);

        fillPaint.color = KansoColors.heatmapTile(baseColor, level);
        canvas.drawRRect(rect, fillPaint);

        if (key == todayKey) {
          canvas.drawRRect(rect.deflate(0.7), todayRingPaint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _HeatmapPainter oldDelegate) {
    return oldDelegate.logsByDate != logsByDate ||
        oldDelegate.habit != habit ||
        oldDelegate.today != today ||
        oldDelegate.weeks != weeks;
  }
}
