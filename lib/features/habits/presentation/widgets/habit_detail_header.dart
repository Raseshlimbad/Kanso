import '../../../../core/reminders/reminder_spec.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/kanso_appearance.dart';
import '../../../../core/theme/kanso_colors.dart';
import '../../../../core/theme/kanso_tokens.dart';
import '../../../../core/ui/kanso_ui.dart';
import '../../../../core/utils/date_key.dart';
import '../../domain/habit.dart';
import '../../domain/habit_streaks.dart';
import 'habit_icons.dart';
import 'habit_time_style.dart';

/// Top of the habit detail screen: when it happens, its name, your "why"
/// as a quote, and the streak counted in stamps.
class HabitDetailHeader extends StatelessWidget {
  const HabitDetailHeader({
    super.key,
    required this.habit,
    required this.rawAccent,
    required this.accent,
    this.logsByDate = const {},
  });

  final Habit habit;
  final Color rawAccent;
  final Color accent;
  final Map<String, HabitLog> logsByDate;

  static const int _stampDays = 12;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final textTheme = Theme.of(context).textTheme;
    final stats = computeHabitStreaks(logsByDate);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final restLeft = restDaysLeftInMonth(habit, logsByDate, reference: now);
    final time = habit.timeOfDay;

    return Padding(
      padding: const EdgeInsets.only(bottom: KansoSpace.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                time.icon,
                size: KansoIconSize.sm,
                color: palette.resolveAccent(time.dye),
              ),
              const SizedBox(width: KansoSpace.xxs),
              Flexible(
                child: Text(
                  [
                    time.label,
                    habit.parameterType.label,
                    if (habit.reminderMinute != null)
                      'Reminder ${formatReminderMinute(habit.reminderMinute!)}',
                  ].join(' · ').toUpperCase(),
                  style: textTheme.labelSmall?.copyWith(
                    fontFamily: KansoTypography.inkMonoFamily,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: KansoSpace.xxs),
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: palette.iconTileFill(rawAccent),
                  borderRadius: KansoRadius.mdAll,
                ),
                child: Icon(
                  habitIconFor(habit.iconName),
                  color: accent,
                  size: KansoIconSize.lg,
                ),
              ),
              const SizedBox(width: KansoSpace.sm),
              Expanded(child: Text(habit.name, style: textTheme.displaySmall)),
            ],
          ),
          if (habit.description.isNotEmpty) ...[
            const SizedBox(height: KansoSpace.sm),
            Text(
              '“${habit.description}”',
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: palette.textPrimary,
                height: 1.4,
              ),
            ),
          ],
          const SizedBox(height: KansoSpace.md),
          KansoCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${stats.currentStreak}',
                      style: textTheme.headlineMedium,
                    ),
                    const SizedBox(width: KansoSpace.xs),
                    Expanded(
                      child: Text(
                        stats.currentStreak == 1
                            ? 'stamp in a row'
                            : 'stamps in a row',
                        style: textTheme.bodyMedium,
                      ),
                    ),
                    Text(
                      'best ${stats.bestStreak}',
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: KansoSpace.sm),
                Semantics(
                  label: 'Last $_stampDays days',
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final size = ((constraints.maxWidth -
                                  (_stampDays - 1) * KansoSpace.xxs) /
                              _stampDays)
                          .clamp(14.0, 30.0);
                      return Row(
                        children: [
                          for (var i = _stampDays - 1; i >= 0; i--) ...[
                            _DayMark(
                              log:
                                  logsByDate[DateKey.fromDate(
                                    DateKey.addDays(today, -i),
                                  )],
                              size: size,
                            ),
                            if (i > 0) const SizedBox(width: KansoSpace.xxs),
                          ],
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(height: KansoSpace.sm),
                Text(
                  '$restLeft of ${habit.restDaysPerMonth} rest days left in '
                  '${DateFormat('MMMM').format(now)}. Swipe a habit left on '
                  'Today to rest without losing the streak.',
                  style: textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DayMark extends StatelessWidget {
  const _DayMark({required this.log, required this.size});

  final HabitLog? log;
  final double size;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    if (log?.completed ?? false) {
      return KansoSealStamp(color: palette.seal, size: size, animate: false);
    }
    final rest = log?.isRest ?? false;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: rest ? palette.bgSubtle : Colors.transparent,
        borderRadius: BorderRadius.circular(size * 0.2),
        border: Border.all(color: palette.borderHairline),
      ),
      child:
          rest
              ? Icon(
                Icons.pause_rounded,
                size: size * 0.6,
                color: palette.textSecondary,
              )
              : null,
    );
  }
}
