import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/kanso_colors.dart';
import '../../../../core/utils/date_key.dart';
import '../../domain/habit.dart';
import '../habit_icons.dart';

/// Interactive monthly calendar with clickable Year/Month picker and per-day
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
  static const _monthShortNames = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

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

  Future<void> _openYearMonthPicker(Color accent) async {
    final now = DateTime.now();
    var pickedYear = _displayedMonth.year;

    final chosen = await showDialog<DateTime>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: KansoColors.bgCard,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(color: KansoColors.borderHairline),
              ),
              title: Row(
                children: [
                  IconButton(
                    tooltip: 'Previous year',
                    onPressed: () => setDialogState(() => pickedYear--),
                    icon: const Icon(Icons.chevron_left_rounded),
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        '$pickedYear',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Next year',
                    onPressed:
                        pickedYear >= now.year
                            ? null
                            : () => setDialogState(() => pickedYear++),
                    icon: const Icon(Icons.chevron_right_rounded),
                  ),
                ],
              ),
              content: SizedBox(
                width: 280,
                child: GridView.builder(
                  shrinkWrap: true,
                  itemCount: 12,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 2.1,
                  ),
                  itemBuilder: (context, index) {
                    final month = index + 1;
                    final isFutureMonth =
                        pickedYear > now.year ||
                        (pickedYear == now.year && month > now.month);
                    final isSelected =
                        pickedYear == _displayedMonth.year &&
                        month == _displayedMonth.month;

                    return InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap:
                          isFutureMonth
                              ? null
                              : () => Navigator.of(
                                context,
                              ).pop(DateTime(pickedYear, month, 1)),
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color:
                              isSelected
                                  ? accent.withValues(alpha: 0.25)
                                  : KansoColors.bgSubtle,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color:
                                isSelected
                                    ? accent
                                    : KansoColors.borderHairline,
                          ),
                        ),
                        child: Text(
                          _monthShortNames[index],
                          style: TextStyle(
                            fontWeight:
                                isSelected ? FontWeight.w700 : FontWeight.w500,
                            color:
                                isFutureMonth
                                    ? KansoColors.textMuted
                                    : (isSelected
                                        ? accent
                                        : KansoColors.textPrimary),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            );
          },
        );
      },
    );

    if (chosen == null) return;
    setState(() => _displayedMonth = chosen);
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
                InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => _openYearMonthPicker(accent),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 4,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          monthLabel,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 20,
                          color: KansoColors.textSecondary,
                        ),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'Previous month',
                  onPressed: () => _shiftMonth(-1),
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                IconButton(
                  tooltip: 'Next month',
                  onPressed:
                      (_displayedMonth.year == today.year &&
                              _displayedMonth.month >= today.month)
                          ? null
                          : () => _shiftMonth(1),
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
