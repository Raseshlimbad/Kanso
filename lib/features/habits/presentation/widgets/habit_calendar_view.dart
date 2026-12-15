import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/kanso_colors.dart';
import '../../../../core/utils/date_key.dart';
import '../../domain/habit.dart';
import 'habit_icons.dart';

/// Tactile monthly calendar with inline logged values, completion dots,
/// top-right 3-line note indicators, long-press-to-add-note, and Year/Month picker.
class HabitMonthlyCalendar extends StatefulWidget {
  const HabitMonthlyCalendar({
    super.key,
    required this.habit,
    required this.logsByDate,
    required this.selectedDateKey,
    required this.onSelectDate,
    this.onLongPressDate,
  });

  final Habit habit;
  final Map<String, HabitLog> logsByDate;
  final String selectedDateKey;
  final ValueChanged<String> onSelectDate;
  final ValueChanged<String>? onLongPressDate;

  @override
  State<HabitMonthlyCalendar> createState() => _HabitMonthlyCalendarState();
}

class _HabitMonthlyCalendarState extends State<HabitMonthlyCalendar> {
  late DateTime _displayedMonth;

  static const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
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

  void _jumpToToday() {
    final now = DateTime.now();
    setState(() => _displayedMonth = DateTime(now.year, now.month, 1));
    widget.onSelectDate(DateKey.today());
  }

  Future<void> _openYearMonthPicker(Color accent) async {
    final palette = context.kanso;
    final now = DateTime.now();
    var pickedYear = _displayedMonth.year;

    final chosen = await showDialog<DateTime>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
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
                                  ? accent.withValues(alpha: 0.18)
                                  : palette.bgSubtle,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSelected ? accent : palette.borderHairline,
                          ),
                        ),
                        child: Text(
                          _monthShortNames[index],
                          style: TextStyle(
                            fontWeight:
                                isSelected ? FontWeight.w700 : FontWeight.w500,
                            color:
                                isFutureMonth
                                    ? palette.textMuted
                                    : (isSelected
                                        ? accent
                                        : palette.textPrimary),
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

  String _fmtShort(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final rawAccent = parseHexColor(widget.habit.colorHex);
    final accent = palette.resolveAccent(rawAccent);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final todayKey = DateKey.fromDate(today);
    final monthLabel = DateFormat('MMM yyyy').format(_displayedMonth);

    final daysInMonth =
        DateTime(_displayedMonth.year, _displayedMonth.month + 1, 0).day;
    final leadingBlanks = _displayedMonth.weekday - DateTime.monday;
    final totalCells = leadingBlanks + daysInMonth;
    final isNumeric = widget.habit.parameterType != HabitParameterType.boolean;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
        child: Column(
          children: [
            Row(
              children: [
                for (final label in _weekdays)
                  Expanded(
                    child: Center(
                      child: Text(
                        label,
                        style: TextStyle(
                          fontSize: 11,
                          color: palette.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: totalCells,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 6,
                crossAxisSpacing: 6,
                childAspectRatio: 0.94,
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
                final isToday = key == todayKey;
                final log = widget.logsByDate[key];
                final level =
                    log == null ? 0 : widget.habit.heatmapLevelFor(log.value);
                final hasNote = (log?.note?.trim().isNotEmpty) ?? false;
                final hasValue = (log?.value ?? 0) > 0;

                Color tileBg;
                if (isFuture) {
                  tileBg = Colors.transparent;
                } else if (level > 0) {
                  tileBg =
                      palette.isMonochrome
                          ? palette.heatmapTile(rawAccent, level >= 4 ? 2 : 1)
                          : accent.withValues(
                            alpha: palette.isDark ? 0.22 : 0.14,
                          );
                } else {
                  tileBg = Colors.transparent;
                }

                final borderColor =
                    isSelected
                        ? accent
                        : (isToday
                            ? palette.textPrimary.withValues(alpha: 0.45)
                            : Colors.transparent);

                final ratio =
                    (isNumeric && hasValue && widget.habit.targetValue > 0)
                        ? (log!.value / widget.habit.targetValue).clamp(
                          0.0,
                          1.0,
                        )
                        : 0.0;

                return Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(11),
                    onTap: isFuture ? null : () => widget.onSelectDate(key),
                    onLongPress:
                        isFuture || widget.onLongPressDate == null
                            ? null
                            : () => widget.onLongPressDate!(key),
                    child: Container(
                      decoration: BoxDecoration(
                        color: tileBg,
                        borderRadius: BorderRadius.circular(11),
                        border: Border.all(
                          color: borderColor,
                          width: isSelected ? 1.7 : 1.1,
                        ),
                      ),
                      child: Stack(
                        children: [
                          Center(
                            // Shrinks the day number at very large text
                            // sizes instead of overflowing the cell.
                            child: Padding(
                              padding: const EdgeInsets.all(2),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      '$dayNumber',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight:
                                            isSelected || isToday
                                                ? FontWeight.w700
                                                : FontWeight.w500,
                                        color:
                                            isFuture
                                                ? palette.textMuted
                                                : palette.textPrimary,
                                      ),
                                    ),
                                    if (!isFuture &&
                                        !isNumeric &&
                                        level > 0) ...[
                                      const SizedBox(height: 3),
                                      Container(
                                        width: 5,
                                        height: 5,
                                        decoration: BoxDecoration(
                                          color: accent,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ],
                                    if (!isFuture && isNumeric && hasValue) ...[
                                      const SizedBox(height: 1),
                                      Text(
                                        _fmtShort(log!.value),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w600,
                                          color: accent,
                                          height: 1.0,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ),
                          if (hasNote)
                            Positioned(
                              top: 4,
                              right: 4,
                              child: Icon(
                                Icons.notes_rounded,
                                size: 9,
                                color: palette.textSecondary,
                              ),
                            ),
                          if (!isFuture && isNumeric && hasValue)
                            Positioned(
                              left: 7,
                              right: 7,
                              bottom: 3,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(2),
                                child: LinearProgressIndicator(
                                  value: ratio,
                                  minHeight: 2.2,
                                  backgroundColor: palette.borderHairline,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    accent,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => _openYearMonthPicker(accent),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 38),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: palette.bgSubtle,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: palette.borderHairline),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(
                            child: Text(
                              monthLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: palette.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 18,
                            color: palette.textSecondary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(64, 38),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    side: BorderSide(color: palette.borderHairline),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  onPressed: _jumpToToday,
                  child: Text(
                    'Today',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: palette.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                _CircleArrowButton(
                  tooltip: 'Previous month',
                  icon: Icons.chevron_left_rounded,
                  onTap: () => _shiftMonth(-1),
                ),
                const SizedBox(width: 4),
                _CircleArrowButton(
                  tooltip: 'Next month',
                  icon: Icons.chevron_right_rounded,
                  onTap:
                      (_displayedMonth.year == today.year &&
                              _displayedMonth.month >= today.month)
                          ? null
                          : () => _shiftMonth(1),
                ),
              ],
            ),
            if (widget.onLongPressDate != null) ...[
              const SizedBox(height: 10),
              Text(
                'Press and hold a day to add a note',
                style: TextStyle(fontSize: 11.5, color: palette.textMuted),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CircleArrowButton extends StatelessWidget {
  const _CircleArrowButton({
    required this.tooltip,
    required this.icon,
    required this.onTap,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    return Tooltip(
      message: tooltip,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        // 48dp touch area around the 36dp circle.
        child: SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: palette.bgSubtle,
                shape: BoxShape.circle,
                border: Border.all(color: palette.borderHairline),
              ),
              child: Icon(
                icon,
                size: 19,
                color: onTap == null ? palette.textMuted : palette.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
