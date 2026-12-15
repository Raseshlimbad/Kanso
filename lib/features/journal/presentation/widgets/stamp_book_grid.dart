import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/kanso_appearance.dart';
import '../../../../core/theme/kanso_colors.dart';
import '../../../../core/theme/kanso_tokens.dart';
import '../../../../core/utils/date_key.dart';
import '../../domain/stamp_book.dart';
import 'journal_content.dart';

/// Monday-first month grid. A stamped day shows its weather icon in its
/// dye; an empty past day shows a faint dot; future days are faded.
class StampBookGrid extends StatelessWidget {
  const StampBookGrid({
    super.key,
    required this.book,
    required this.selectedKey,
    required this.onTapDay,
  });

  final StampBookMonth book;
  final String? selectedKey;
  final ValueChanged<StampBookDay> onTapDay;

  static const List<String> _weekdayLetters = [
    'M',
    'T',
    'W',
    'T',
    'F',
    'S',
    'S',
  ];

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final labelStyle = Theme.of(context).textTheme.labelSmall?.copyWith(
      fontFamily: KansoTypography.inkMonoFamily,
      color: palette.textSecondary,
    );
    final cells = <StampBookDay?>[
      for (var i = 0; i < book.leadingBlanks; i++) null,
      ...book.days,
    ];
    while (cells.length % 7 != 0) {
      cells.add(null);
    }
    final todayKey = DateKey.today();

    return Column(
      children: [
        ExcludeSemantics(
          child: Row(
            children: [
              for (final letter in _weekdayLetters)
                Expanded(
                  child: Text(
                    letter,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    style: labelStyle,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: KansoSpace.xs),
        for (var row = 0; row < cells.length ~/ 7; row++)
          Row(
            children: [
              for (var col = 0; col < 7; col++)
                Expanded(
                  child: AspectRatio(
                    aspectRatio: 0.9,
                    child: switch (cells[row * 7 + col]) {
                      null => const SizedBox.shrink(),
                      final day => _DayCell(
                        day: day,
                        selected: day.dateKey == selectedKey,
                        isToday: day.dateKey == todayKey,
                        onTap: () => onTapDay(day),
                      ),
                    },
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.selected,
    required this.isToday,
    required this.onTap,
  });

  final StampBookDay day;
  final bool selected;
  final bool isToday;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final weather = day.isStamped ? journalWeatherFor(day.moodScore) : null;
    final color =
        weather == null
            ? palette.textPrimary
            : palette.resolveAccent(weather.color);
    final numberStyle = Theme.of(context).textTheme.labelSmall?.copyWith(
      fontFamily: KansoTypography.inkMonoFamily,
      color: day.isFuture ? palette.textMuted : palette.textSecondary,
      fontWeight: isToday ? FontWeight.w700 : FontWeight.w400,
    );

    final Widget mark;
    if (weather != null) {
      mark = Icon(weather.icon, color: color, size: KansoIconSize.md);
    } else if (day.isStamped) {
      mark = Icon(
        Icons.edit_note_rounded,
        color: palette.textPrimary,
        size: KansoIconSize.md,
      );
    } else {
      mark = Container(
        width: 5,
        height: 5,
        decoration: BoxDecoration(
          color: palette.borderHairline,
          shape: BoxShape.circle,
        ),
      );
    }

    final label =
        'Day ${day.day}'
        '${day.isStamped ? ', ${weather?.label ?? 'written'}' : ', no entry'}'
        '${isToday ? ', today' : ''}';

    return Padding(
      padding: const EdgeInsets.all(2),
      child: Semantics(
        button: !day.isFuture,
        selected: selected,
        label: label,
        excludeSemantics: true,
        child: InkWell(
          borderRadius: KansoRadius.smAll,
          onTap: day.isFuture ? null : onTap,
          child: Container(
            decoration: BoxDecoration(
              color: selected ? palette.bgSubtle : null,
              borderRadius: KansoRadius.smAll,
              border: Border.all(
                color:
                    selected
                        ? color
                        : (isToday
                            ? palette.textSecondary
                            : Colors.transparent),
              ),
            ),
            child: Opacity(
              opacity: day.isFuture ? 0.4 : 1,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: const EdgeInsets.all(KansoSpace.xxs),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('${day.day}', style: numberStyle),
                      const SizedBox(height: 2),
                      SizedBox(
                        height: KansoIconSize.md,
                        child: Center(child: mark),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
