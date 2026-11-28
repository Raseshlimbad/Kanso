import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/kanso_colors.dart';
import '../../../core/utils/date_key.dart';
import '../domain/habit.dart';
import 'habit_icons.dart';
import 'habits_controller.dart';
import 'widgets/habit_form_sheet.dart';
import 'widgets/habit_heatmap_grid.dart';
import 'widgets/habit_note_sheet.dart';
import 'widgets/habit_value_controls.dart';

class HabitsScreen extends ConsumerWidget {
  const HabitsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedDateKey = ref.watch(selectedHabitDateProvider);
    final asyncState = ref.watch(habitsControllerProvider);
    final selectedDate = DateKey.parse(selectedDateKey);
    final todayKey = DateKey.today();
    final isToday = selectedDateKey == todayKey;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kanso'),
        actions: [
          if (!isToday)
            TextButton(
              onPressed: () {
                ref.read(selectedHabitDateProvider.notifier).state = todayKey;
              },
              child: const Text('Today'),
            ),
          IconButton(
            tooltip: 'Pick date',
            icon: const Icon(Icons.calendar_month_outlined),
            onPressed: () => _pickDate(context, ref, selectedDate),
          ),
          IconButton(
            tooltip: 'Previous day',
            icon: const Icon(Icons.chevron_left_rounded),
            onPressed: () {
              final prev = selectedDate.subtract(const Duration(days: 1));
              ref
                  .read(selectedHabitDateProvider.notifier)
                  .state = DateKey.fromDate(prev);
            },
          ),
          IconButton(
            tooltip: 'Next day',
            icon: const Icon(Icons.chevron_right_rounded),
            onPressed:
                isToday
                    ? null
                    : () {
                      final next = selectedDate.add(const Duration(days: 1));
                      ref
                          .read(selectedHabitDateProvider.notifier)
                          .state = DateKey.fromDate(next);
                    },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: KansoColors.matchaSage,
        foregroundColor: KansoColors.bgCanvas,
        onPressed: () => _createHabit(context, ref),
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'New Habit',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: SafeArea(
        child: asyncState.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error:
              (error, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text('Could not load habits: $error'),
                ),
              ),
          data: (viewState) {
            final headerDate = DateFormat(
              'EEEE, MMM d, y',
            ).format(selectedDate);

            if (viewState.habits.isEmpty) {
              return _EmptyHabitsState(
                dateLabel: headerDate,
                onAddPressed: () => _createHabit(context, ref),
              );
            }

            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () => _pickDate(context, ref, selectedDate),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  headerDate,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineMedium
                                      ?.copyWith(fontSize: 21),
                                ),
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  size: 22,
                                  color: KansoColors.textSecondary,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${viewState.completedOnSelectedDate} of ${viewState.habits.length} completed',
                          style: const TextStyle(
                            fontSize: 13,
                            color: KansoColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                  sliver: SliverLayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.crossAxisExtent >= 680;
                      if (!isWide) {
                        return SliverList.separated(
                          itemCount: viewState.habits.length,
                          separatorBuilder:
                              (_, _) => const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final habit = viewState.habits[index];
                            return _HabitOverviewCard(
                              habit: habit,
                              selectedDateKey: selectedDateKey,
                              logsByDate:
                                  viewState.logsByHabit[habit.id] ??
                                  const <String, HabitLog>{},
                            );
                          },
                        );
                      }

                      return SliverGrid.builder(
                        itemCount: viewState.habits.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 12,
                              crossAxisSpacing: 12,
                              mainAxisExtent: 245,
                            ),
                        itemBuilder: (context, index) {
                          final habit = viewState.habits[index];
                          return _HabitOverviewCard(
                            habit: habit,
                            selectedDateKey: selectedDateKey,
                            logsByDate:
                                viewState.logsByHabit[habit.id] ??
                                const <String, HabitLog>{},
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _pickDate(
    BuildContext context,
    WidgetRef ref,
    DateTime current,
  ) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: current.isAfter(now) ? now : current,
      firstDate: DateTime(2020, 1, 1),
      lastDate: now,
    );
    if (picked == null) return;
    ref.read(selectedHabitDateProvider.notifier).state = DateKey.fromDate(
      picked,
    );
  }

  Future<void> _createHabit(BuildContext context, WidgetRef ref) async {
    final result = await showHabitFormSheet(context);
    if (result == null) return;
    await ref
        .read(habitsControllerProvider.notifier)
        .createHabit(
          name: result.name,
          description: result.description,
          iconName: result.iconName,
          colorHex: result.colorHex,
          parameterType: result.parameterType,
          targetValue: result.targetValue,
          unit: result.unit,
        );
  }
}

class _HabitOverviewCard extends ConsumerWidget {
  const _HabitOverviewCard({
    required this.habit,
    required this.selectedDateKey,
    required this.logsByDate,
  });

  final Habit habit;
  final String selectedDateKey;
  final Map<String, HabitLog> logsByDate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final log = logsByDate[selectedDateKey];
    final accent = parseHexColor(habit.colorHex);
    final stats = computeHabitStreaks(logsByDate);
    final hasNote = (log?.note?.trim().isNotEmpty) ?? false;
    final controller = ref.read(habitsControllerProvider.notifier);

    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.push('/habits/${habit.id}'),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(
                      habitIconFor(habit.iconName),
                      color: accent,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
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
                        Text(
                          _subtitle(log, stats.currentStreak),
                          style: const TextStyle(
                            fontSize: 12,
                            color: KansoColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: hasNote ? 'Edit day note' : 'Add day note',
                    icon: Icon(
                      hasNote
                          ? Icons.sticky_note_2_rounded
                          : Icons.sticky_note_2_outlined,
                      size: 20,
                      color: hasNote ? accent : KansoColors.textSecondary,
                    ),
                    onPressed: () async {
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
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: HabitValueControls(
                  habit: habit,
                  currentValue: log?.value ?? 0.0,
                  isCompleted: log?.completed ?? false,
                  accent: accent,
                  compact: true,
                  onToggleComplete:
                      () => controller.toggleHabitCompletion(
                        habit,
                        selectedDateKey,
                      ),
                  onValueCommitted:
                      (val) => controller.logHabitValue(
                        habit: habit,
                        dateKey: selectedDateKey,
                        value: val,
                      ),
                ),
              ),
              const SizedBox(height: 12),
              HabitHeatmapGrid(
                habit: habit,
                logsByDate: logsByDate,
                tileSize: 10.5,
                tileSpacing: 3,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _subtitle(HabitLog? log, int streak) {
    final streakText = streak > 0 ? ' • ${streak}d streak' : '';
    if (habit.parameterType == HabitParameterType.boolean) {
      return ((log?.completed ?? false) ? 'Done' : 'Pending') + streakText;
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
    return '$valStr / $tgtStr$unit$streakText';
  }
}

class _EmptyHabitsState extends StatelessWidget {
  const _EmptyHabitsState({
    required this.dateLabel,
    required this.onAddPressed,
  });

  final String dateLabel;
  final VoidCallback onAddPressed;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: KansoColors.matchaSage.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.grid_view_rounded,
                size: 32,
                color: KansoColors.matchaSage,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              dateLabel,
              style: const TextStyle(
                fontSize: 13,
                color: KansoColors.textSecondary,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Start your daily rhythm',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            const Text(
              'Track habits as Yes/No, counts, durations, or 1–5 scales—each with its own pastel heatmap and day notes.',
              textAlign: TextAlign.center,
              style: TextStyle(color: KansoColors.textSecondary),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: KansoColors.matchaSage,
                foregroundColor: KansoColors.bgCanvas,
              ),
              onPressed: onAddPressed,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Create your first habit'),
            ),
          ],
        ),
      ),
    );
  }
}
