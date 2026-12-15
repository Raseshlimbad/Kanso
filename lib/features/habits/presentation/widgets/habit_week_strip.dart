import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/kanso_colors.dart';
import '../../../../core/utils/date_key.dart';

/// Precision horizontal 7-day week selector.
class HabitWeekStrip extends StatelessWidget {
  const HabitWeekStrip({
    super.key,
    required this.selectedDate,
    required this.onSelectDate,
  });

  final DateTime selectedDate;
  final ValueChanged<DateTime> onSelectDate;

  static const _shortDays = ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'];

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final monday = DateKey.addDays(
      selectedDate,
      DateTime.monday - selectedDate.weekday,
    );

    return Row(
      children: [
        for (var i = 0; i < 7; i++) ...[
          Expanded(
            child: Builder(
              builder: (context) {
                final day = DateKey.addDays(monday, i);
                final isFuture = day.isAfter(today);
                final isSelected =
                    DateKey.fromDate(day) == DateKey.fromDate(selectedDate);
                final isToday =
                    DateKey.fromDate(day) == DateKey.fromDate(today);

                return InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: isFuture ? null : () => onSelectDate(day),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color:
                          isSelected
                              ? palette.invertedSurface
                              : Colors.transparent,
                      borderRadius: BorderRadius.circular(14),
                      border:
                          isToday && !isSelected
                              ? Border.all(
                                color: palette.borderHairline,
                                width: 1.2,
                              )
                              : null,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _shortDays[i],
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w500,
                            color:
                                isSelected
                                    ? palette.onInvertedSurface.withValues(
                                      alpha: 0.72,
                                    )
                                    : (isFuture
                                        ? palette.textMuted
                                        : palette.textSecondary),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${day.day}',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight:
                                isSelected || isToday
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                            color:
                                isSelected
                                    ? palette.onInvertedSurface
                                    : (isFuture
                                        ? palette.textMuted
                                        : palette.textPrimary),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}
