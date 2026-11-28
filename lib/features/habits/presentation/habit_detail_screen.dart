import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/kanso_colors.dart';
import '../../../core/utils/date_key.dart';
import '../domain/habit.dart';
import 'habit_icons.dart';
import 'habits_controller.dart';
import 'widgets/habit_calendar_view.dart';
import 'widgets/habit_form_sheet.dart';
import 'widgets/habit_heatmap_grid.dart';
import 'widgets/habit_note_sheet.dart';

class HabitDetailScreen extends ConsumerStatefulWidget {
  const HabitDetailScreen({super.key, required this.habitId});

  final String habitId;

  @override
  ConsumerState<HabitDetailScreen> createState() => _HabitDetailScreenState();
}

class _HabitDetailScreenState extends ConsumerState<HabitDetailScreen> {
  late String _selectedDateKey;

  @override
  void initState() {
    super.initState();
    _selectedDateKey = DateKey.today();
  }

  @override
  Widget build(BuildContext context) {
    final asyncState = ref.watch(habitsControllerProvider);

    return asyncState.when(
      loading:
          () =>
              const Scaffold(body: Center(child: CircularProgressIndicator())),
      error:
          (error, _) => Scaffold(
            appBar: AppBar(),
            body: Center(child: Text('Error loading habit: $error')),
          ),
      data: (viewState) {
        final match =
            viewState.habits.where((h) => h.id == widget.habitId).toList();
        if (match.isEmpty) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Habit not found')),
          );
        }

        final habit = match.first;
        final logsByDate =
            viewState.logsByHabit[habit.id] ?? const <String, HabitLog>{};
        final selectedLog = logsByDate[_selectedDateKey];
        final stats = computeHabitStreaks(logsByDate);
        final accent = parseHexColor(habit.colorHex);
        final formattedDate = DateFormat(
          'EEE, MMM d, yyyy',
        ).format(DateKey.parse(_selectedDateKey));

        return Scaffold(
          appBar: AppBar(
            title: Text(habit.name),
            actions: [
              IconButton(
                tooltip: 'Edit habit',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => _editHabit(habit),
              ),
              IconButton(
                tooltip: 'Delete habit',
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: KansoColors.blushRose,
                ),
                onPressed: () => _confirmDelete(habit),
              ),
            ],
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                if (habit.description.isNotEmpty) ...[
                  Text(
                    habit.description,
                    style: const TextStyle(
                      color: KansoColors.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                Row(
                  children: [
                    _StatPill(
                      label: 'Streak',
                      value: '${stats.currentStreak}d',
                      accent: KansoColors.buttercream,
                    ),
                    const SizedBox(width: 8),
                    _StatPill(
                      label: 'Best',
                      value: '${stats.bestStreak}d',
                      accent: accent,
                    ),
                    const SizedBox(width: 8),
                    _StatPill(
                      label: '30d Rate',
                      value: '${(stats.completionRate30d * 100).round()}%',
                      accent: KansoColors.powderSky,
                    ),
                    const SizedBox(width: 8),
                    _StatPill(
                      label: 'Total',
                      value: '${stats.totalCompletions}',
                      accent: KansoColors.softLavender,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Pastel Activity Heatmap',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 12),
                        HabitHeatmapGrid(
                          habit: habit,
                          logsByDate: logsByDate,
                          weeks: 26,
                          tileSize: 13,
                          tileSpacing: 3.5,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                HabitMonthlyCalendar(
                  habit: habit,
                  logsByDate: logsByDate,
                  selectedDateKey: _selectedDateKey,
                  onSelectDate: (key) => setState(() => _selectedDateKey = key),
                ),
                const SizedBox(height: 16),
                Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    formattedDate,
                                    style:
                                        Theme.of(context).textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    _statusSubtitle(habit, selectedLog),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: KansoColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            _buildDayControl(habit, selectedLog, accent),
                          ],
                        ),
                        const Divider(height: 24),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.notes_rounded,
                              size: 18,
                              color: KansoColors.textSecondary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                (selectedLog?.note?.trim().isNotEmpty ?? false)
                                    ? selectedLog!.note!
                                    : 'No note for this day yet.',
                                style: TextStyle(
                                  color:
                                      (selectedLog?.note?.trim().isNotEmpty ??
                                              false)
                                          ? KansoColors.textPrimary
                                          : KansoColors.textMuted,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: () => _editNote(habit, selectedLog),
                              child: Text(
                                (selectedLog?.note?.trim().isNotEmpty ?? false)
                                    ? 'Edit'
                                    : 'Add Note',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDayControl(Habit habit, HabitLog? log, Color accent) {
    final controller = ref.read(habitsControllerProvider.notifier);
    if (habit.parameterType == HabitParameterType.boolean) {
      final done = log?.completed ?? false;
      return FilledButton.tonalIcon(
        style: FilledButton.styleFrom(
          backgroundColor:
              done ? accent.withValues(alpha: 0.25) : KansoColors.bgSubtle,
          foregroundColor: done ? accent : KansoColors.textPrimary,
        ),
        onPressed: () async {
          await controller.toggleBooleanHabit(habit, _selectedDateKey);
        },
        icon: Icon(
          done ? Icons.check_circle_rounded : Icons.circle_outlined,
          size: 18,
        ),
        label: Text(done ? 'Done' : 'Mark Done'),
      );
    }

    final currentVal = log?.value ?? 0.0;
    final step = habit.parameterType == HabitParameterType.duration ? 5.0 : 1.0;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton.filledTonal(
          onPressed:
              currentVal <= 0
                  ? null
                  : () async {
                    await controller.logHabitValue(
                      habit: habit,
                      dateKey: _selectedDateKey,
                      value: currentVal - step,
                    );
                  },
          icon: const Icon(Icons.remove_rounded, size: 18),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Text(
            '${_fmt(currentVal)} / ${_fmt(habit.targetValue)}',
            style: TextStyle(fontWeight: FontWeight.w600, color: accent),
          ),
        ),
        IconButton.filledTonal(
          onPressed: () async {
            await controller.logHabitValue(
              habit: habit,
              dateKey: _selectedDateKey,
              value: currentVal + step,
            );
          },
          icon: const Icon(Icons.add_rounded, size: 18),
        ),
      ],
    );
  }

  String _statusSubtitle(Habit habit, HabitLog? log) {
    if (habit.parameterType == HabitParameterType.boolean) {
      return (log?.completed ?? false) ? 'Completed' : 'Not logged yet';
    }
    final val = log?.value ?? 0.0;
    final suffix = habit.unit.isEmpty ? '' : ' ${habit.unit}';
    return '${_fmt(val)} of ${_fmt(habit.targetValue)}$suffix';
  }

  String _fmt(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1);

  Future<void> _editHabit(Habit habit) async {
    final result = await showHabitFormSheet(context, initialHabit: habit);
    if (result == null) return;
    await ref
        .read(habitsControllerProvider.notifier)
        .updateHabit(
          habit.copyWith(
            name: result.name,
            description: result.description,
            iconName: result.iconName,
            colorHex: result.colorHex,
            parameterType: result.parameterType,
            targetValue: result.targetValue,
            unit: result.unit,
          ),
        );
  }

  Future<void> _editNote(Habit habit, HabitLog? log) async {
    final note = await showHabitNoteSheet(
      context,
      habit: habit,
      dateKey: _selectedDateKey,
      initialNote: log?.note,
    );
    if (note == null) return;
    await ref
        .read(habitsControllerProvider.notifier)
        .saveHabitNote(habit: habit, dateKey: _selectedDateKey, note: note);
  }

  Future<void> _confirmDelete(Habit habit) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            backgroundColor: KansoColors.bgCard,
            title: const Text('Delete habit?'),
            content: Text(
              'This permanently removes "${habit.name}" and all its logged history.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: KansoColors.blushRose,
                  foregroundColor: KansoColors.bgCanvas,
                ),
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('Delete'),
              ),
            ],
          ),
    );

    if (confirmed != true) return;
    await ref.read(habitsControllerProvider.notifier).deleteHabit(habit.id);
    if (mounted) Navigator.of(context).pop();
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.label,
    required this.value,
    required this.accent,
  });

  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: KansoColors.bgCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: KansoColors.borderHairline),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: accent,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: KansoColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
