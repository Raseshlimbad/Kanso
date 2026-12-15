import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/kanso_colors.dart';
import '../../../../core/utils/date_key.dart';
import '../../domain/habit.dart';
import 'habit_icons.dart';

/// Custom-painted contribution heatmap inspired by a crisp rounded dot grid.
/// Automatically adapts to Kanso Pastel (Light/Dark) and Pure Monochrome
/// (pure black/white inverted ramps).
class HabitHeatmapGrid extends StatelessWidget {
  const HabitHeatmapGrid({
    super.key,
    required this.habit,
    required this.logsByDate,
    this.weeks,
    this.tileSize = 10.5,
    this.tileSpacing = 3.0,
    this.showLabels = false,
  });

  final Habit habit;
  final Map<String, HabitLog> logsByDate;

  /// Fixed week count (e.g. 26 on Detail screen). When null, auto-fills the
  /// available horizontal width cleanly without overflow.
  final int? weeks;
  final double tileSize;
  final double tileSpacing;
  final bool showLabels;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final rawAccent = parseHexColor(habit.colorHex);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return LayoutBuilder(
      builder: (context, constraints) {
        final weekdayColumnWidth = showLabels ? 28.0 : 0.0;
        final availableWidth = (constraints.maxWidth - weekdayColumnWidth)
            .clamp(80.0, 2000.0);
        final step = tileSize + tileSpacing;
        final computedWeeks =
            weeks ??
            ((availableWidth + tileSpacing) / step).floor().clamp(10, 32);

        final daysSinceMonday = today.weekday - DateTime.monday;
        final currentWeekMonday = DateKey.addDays(today, -daysSinceMonday);
        final firstMonday = DateKey.addDays(
          currentWeekMonday,
          -(computedWeeks - 1) * 7,
        );

        final levels = <List<int>>[];
        final monthHeaders = <int, String>{};
        int? lastMonth;

        for (var w = 0; w < computedWeeks; w++) {
          final weekStart = DateKey.addDays(firstMonday, w * 7);
          if (showLabels && weekStart.month != lastMonth) {
            monthHeaders[w] = DateFormat('MMM').format(weekStart);
            lastMonth = weekStart.month;
          }
          final col = <int>[];
          for (var d = 0; d < 7; d++) {
            final date = DateKey.addDays(weekStart, d);
            if (date.isAfter(today)) {
              col.add(-1);
            } else {
              final log = logsByDate[DateKey.fromDate(date)];
              col.add(log == null ? 0 : habit.heatmapLevelFor(log.value));
            }
          }
          levels.add(col);
        }

        final gridWidth =
            computedWeeks * tileSize + (computedWeeks - 1) * tileSpacing;
        final gridHeight = 7 * tileSize + 6 * tileSpacing;

        final pastDays = levels.expand((c) => c).where((l) => l >= 0).length;
        final loggedDays = levels.expand((c) => c).where((l) => l > 0).length;
        final painter = Semantics(
          label:
              '${habit.name} heatmap: logged on $loggedDays of the last '
              '$pastDays days',
          excludeSemantics: true,
          child: CustomPaint(
            size: Size(gridWidth, gridHeight),
            painter: _HeatmapPainter(
              levels: levels,
              tileSize: tileSize,
              tileSpacing: tileSpacing,
              colorForLevel: (level) => palette.heatmapTile(rawAccent, level),
            ),
          ),
        );

        if (!showLabels) {
          return Align(alignment: Alignment.centerLeft, child: painter);
        }

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          reverse: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(left: weekdayColumnWidth, bottom: 5),
                child: SizedBox(
                  width: gridWidth,
                  height: 14,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      for (final entry in monthHeaders.entries)
                        Positioned(
                          left: entry.key * step,
                          child: Text(
                            entry.value,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                              color: palette.textMuted,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: weekdayColumnWidth,
                    height: gridHeight,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _WeekdayLabel('', palette.textMuted),
                        _WeekdayLabel('Tue', palette.textMuted),
                        _WeekdayLabel('', palette.textMuted),
                        _WeekdayLabel('Thu', palette.textMuted),
                        _WeekdayLabel('', palette.textMuted),
                        _WeekdayLabel('Sat', palette.textMuted),
                        _WeekdayLabel('', palette.textMuted),
                      ],
                    ),
                  ),
                  painter,
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _WeekdayLabel extends StatelessWidget {
  const _WeekdayLabel(this.text, this.color);

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(fontSize: 9.5, color: color, height: 1.0),
    );
  }
}

class _HeatmapPainter extends CustomPainter {
  _HeatmapPainter({
    required this.levels,
    required this.tileSize,
    required this.tileSpacing,
    required this.colorForLevel,
  });

  final List<List<int>> levels;
  final double tileSize;
  final double tileSpacing;
  final Color Function(int level) colorForLevel;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = Radius.circular(tileSize * 0.36);
    final step = tileSize + tileSpacing;

    for (var w = 0; w < levels.length; w++) {
      final col = levels[w];
      for (var d = 0; d < col.length; d++) {
        final level = col[d];
        if (level < 0) continue;
        final rect = Rect.fromLTWH(w * step, d * step, tileSize, tileSize);
        final paint = Paint()..color = colorForLevel(level);
        canvas.drawRRect(RRect.fromRectAndRadius(rect, radius), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _HeatmapPainter oldDelegate) {
    return oldDelegate.levels != levels ||
        oldDelegate.tileSize != tileSize ||
        oldDelegate.tileSpacing != tileSpacing;
  }
}
