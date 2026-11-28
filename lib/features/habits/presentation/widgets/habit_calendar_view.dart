import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/kanso_colors.dart';
import '../../../../core/utils/date_key.dart';
import '../../domain/habit.dart';
import '../habit_icons.dart';

/// Interactive monthly calendar allowing quick visual inspection and date
/// selection for historical backfilling and day notes.
class HabitMonthlyCalendar extends StatefulWidget {
  const HabitMonthlyCalendar({
    super.key,
    required this.habit,
    required this.logsByDate,
    required this.selectedDateKey,
    required this.onSelectDate,
  });

  final Habit habit;
  final Map<String, HabitLog> logsByDate;
  final String selectedDateKey;
  final ValueChanged<String> onSelectDate;

  @override
  State<HabitMonthlyCalendar> createState() => _HabitMonthlyCalendarState();
}

class _HabitMonthlyCalendarState extends State<HabitMonthlyCalendar> {
  late DateTime _displayedMonth;

  static const _weekdays = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  void initState() {
    super.initState();
    final selected = DateKey.parse(widget.selectedDateKey);
    _displayedMonth = DateTime(selected.year, selected.month, 1);
  }

  void _shiftMonth(int delta) {
    setState(() {
      _displayedMonth = DateTime(
        _displayedMonth.year,
        _displayedMonth.month + delta,
        1,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final accent = parseHexColor(widget.habit.colorHex);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final monthLabel = DateFormat('MMMM yyyy').format(_displayedMonth);

    final daysInMonth =
        DateTime(_displayedMonth.year, _displayedMonth.month + 1, 0).day;
    final leadingBlanks = _displayedMonth.weekday - DateTime.monday;
    final totalCells = leadingBlanks + daysInMonth;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Text(
                  monthLabel,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'Previous month',
                  onPressed: () => _shiftMonth(-1),
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                IconButton(
                  tooltip: 'Next month',
                  onPressed: () => _shiftMonth(1),
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                for (final label in _weekdays)
                  Expanded(
                    child: Center(
                      child: Text(
                        label,
                        style: const TextStyle(
                          fontSize: 12,
                          color: KansoColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: totalCells,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 6,
                crossAxisSpacing: 6,
              ),
              itemBuilder: (context, index) {
                if (index < leadingBlanks) {
                  return const SizedBox.shrink();
                }

                final dayNumber = index - leadingBlanks + 1;
                final date = DateTime(
                  _displayedMonth.year,
                  _displayedMonth.month,
                  dayNumber,
                );
                final key = DateKey.fromDate(date);
                final isFuture = date.isAfter(today);
                final isSelected = key == widget.selectedDateKey;
                final log = widget.logsByDate[key];
                final level =
                    log == null ? 0 : widget.habit.heatmapLevelFor(log.value);
                final hasNote = (log?.note?.trim().isNotEmpty) ?? false;

                final tileColor =
                    isFuture
                        ? KansoColors.bgSubtle.withValues(alpha: 0.35)
                        : KansoColors.heatmapTile(accent, level);

                final textColor =
                    isFuture
                        ? KansoColors.textMuted
                        : (level >= 3
                            ? KansoColors.bgCanvas
                            : KansoColors.textPrimary);

                return InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: isFuture ? null : () => widget.onSelectDate(key),
                  child: Container(
                    decoration: BoxDecoration(
                      color: tileColor,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color:
                            isSelected
                                ? KansoColors.textPrimary
                                : Colors.transparent,
                        width: 1.6,
                      ),
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Text(
                          '$dayNumber',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight:
                                isSelected ? FontWeight.w700 : FontWeight.w500,
                            color: textColor,
                          ),
                        ),
                        if (hasNote)
                          Positioned(
                            bottom: 4,
                            child: Container(
                              width: 4,
                              height: 4,
                              decoration: BoxDecoration(
                                color:
                                    level >= 3
                                        ? KansoColors.bgCanvas
                                        : KansoColors.textPrimary,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
