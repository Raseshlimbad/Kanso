import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/kanso_routes.dart';
import '../../../../core/theme/kanso_colors.dart';
import '../../domain/habit.dart';
import 'habit_icons.dart';
import '../controllers/habits_controller.dart';
import 'habit_heatmap_grid.dart';
import 'habit_log_sheet.dart';
import 'habit_note_sheet.dart';
import 'habit_quick_action_button.dart';

class HabitOverviewCard extends ConsumerWidget {
  const HabitOverviewCard({
    super.key,
    required this.habit,
    required this.selectedDateKey,
    required this.logsByDate,
    this.compactMode = false,
  });

  final Habit habit;
  final String selectedDateKey;
  final Map<String, HabitLog> logsByDate;
  final bool compactMode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.kanso;
    final log = logsByDate[selectedDateKey];
    final rawAccent = parseHexColor(habit.colorHex);
    final accent = palette.resolveAccent(rawAccent);
    final stats = computeHabitStreaks(logsByDate);
    final hasNote = (log?.note?.trim().isNotEmpty) ?? false;
    final controller = ref.read(habitsControllerProvider.notifier);

    return Container(
      decoration: BoxDecoration(
        color: palette.cardTint(rawAccent),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: palette.borderHairline, width: 1),
        boxShadow:
            palette.isDark
                ? null
                : [
                  BoxShadow(
                    color: palette.cardShadow,
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () => context.push(KansoRoutes.habitDetail(habit.id)),
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: palette.iconTileFill(rawAccent),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Icon(
                        habitIconFor(habit.iconName),
                        color: accent,
                        size: 21,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            habit.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  _subtitle(log, stats.currentStreak),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: palette.textSecondary,
                                  ),
                                ),
                              ),
                              if (hasNote) ...[
                                const SizedBox(width: 6),
                                Icon(
                                  Icons.notes_rounded,
                                  size: 13,
                                  color: accent,
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    HabitQuickActionButton(
                      habit: habit,
                      currentValue: log?.value ?? 0.0,
                      isCompleted: log?.completed ?? false,
                      onTap: () {
                        if (habit.parameterType == HabitParameterType.boolean) {
                          final wasDone = log?.completed ?? false;
                          unawaited(
                            controller.toggleHabitCompletion(
                              habit,
                              selectedDateKey,
                            ),
                          );
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              SnackBar(
                                duration: const Duration(seconds: 2),
                                content: Text(
                                  wasDone
                                      ? 'Unchecked "${habit.name}"'
                                      : 'Completed "${habit.name}"',
                                ),
                                action: SnackBarAction(
                                  label: 'Undo',
                                  onPressed: () {
                                    unawaited(
                                      controller.toggleHabitCompletion(
                                        habit,
                                        selectedDateKey,
                                      ),
                                    );
                                  },
                                ),
                              ),
                            );
                        } else {
                          unawaited(
                            _openNumericSheet(context, controller, log),
                          );
                        }
                      },
                      onLongPress:
                          habit.parameterType == HabitParameterType.boolean
                              ? null
                              : () => unawaited(
                                controller.toggleHabitCompletion(
                                  habit,
                                  selectedDateKey,
                                ),
                              ),
                    ),
                  ],
                ),
                if (!compactMode) ...[
                  const SizedBox(height: 14),
                  HabitHeatmapGrid(
                    habit: habit,
                    logsByDate: logsByDate,
                    tileSize: 10.0,
                    tileSpacing: 3.0,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openNumericSheet(
    BuildContext context,
    HabitsController controller,
    HabitLog? log,
  ) async {
    final result = await showHabitLogSheet(
      context,
      habit: habit,
      dateKey: selectedDateKey,
      currentValue: log?.value ?? 0.0,
      onOpenNote: () async {
        final note = await showHabitNoteSheet(
          context,
          habit: habit,
          dateKey: selectedDateKey,
          initialNote: log?.note,
        );
        if (note == null) return;
        await controller.saveHabitNote(
          habit: habit,
          dateKey: selectedDateKey,
          note: note,
        );
      },
    );
    if (result == null) return;
    await controller.logHabitValue(
      habit: habit,
      dateKey: selectedDateKey,
      value: result,
    );
  }

  String _subtitle(HabitLog? log, int streak) {
    final streakText = streak > 0 ? ' · ${streak}d' : '';
    final catPrefix = '${habit.category} · ';
    if (habit.parameterType == HabitParameterType.boolean) {
      return catPrefix +
          ((log?.completed ?? false) ? 'Done' : 'Pending') +
          streakText;
    }
    final val = log?.value ?? 0.0;
    final valStr =
        val == val.roundToDouble()
            ? val.toInt().toString()
            : val.toStringAsFixed(1);
    final tgtStr =
        habit.targetValue == habit.targetValue.roundToDouble()
            ? habit.targetValue.toInt().toString()
            : habit.targetValue.toStringAsFixed(1);
    final unit = habit.unit.isEmpty ? '' : ' ${habit.unit}';
    return '$catPrefix$valStr / $tgtStr$unit$streakText';
  }
}
