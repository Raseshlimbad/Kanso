import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/kanso_colors.dart';
import '../../../../core/utils/date_key.dart';
import '../../domain/habit.dart';
import '../widgets/habit_icons.dart';
import '../controllers/habits_controller.dart';
import '../widgets/habit_calendar_view.dart';
import '../widgets/habit_form_sheet.dart';
import '../widgets/habit_heatmap_grid.dart';
import '../widgets/habit_note_sheet.dart';
import '../widgets/habit_notes_feed.dart';
import '../widgets/habit_stat_pills.dart';
import '../widgets/habit_log_sheet.dart';
import '../widgets/habit_value_controls.dart';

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
    final palette = context.kanso;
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
        final rawAccent = parseHexColor(habit.colorHex);
        final accent = palette.resolveAccent(rawAccent);
        final formattedDate = DateFormat(
          'EEE, MMM d, yyyy',
        ).format(DateKey.parse(_selectedDateKey));
        final controller = ref.read(habitsControllerProvider.notifier);

        final notedLogs =
            logsByDate.values
                .where((l) => (l.note?.trim().isNotEmpty) ?? false)
                .toList()
              ..sort((a, b) => b.logDate.compareTo(a.logDate));

        return Scaffold(
          appBar: AppBar(
            actions: [
              IconButton(
                tooltip: 'Edit habit',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => _editHabit(habit),
              ),
              IconButton(
                tooltip: 'Archive habit',
                icon: const Icon(Icons.archive_outlined),
                onPressed: () => _archiveHabit(habit),
              ),
              IconButton(
                tooltip: 'Delete habit',
                icon: Icon(Icons.delete_outline_rounded, color: palette.danger),
                onPressed: () => _confirmDelete(habit),
              ),
            ],
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
                  children: [
                    // Clean large icon + title header
                    Row(
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: palette.iconTileFill(rawAccent),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(
                            habitIconFor(habit.iconName),
                            color: accent,
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                habit.name,
                                style:
                                    Theme.of(context).textTheme.headlineMedium,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                habit.description.isEmpty
                                    ? habit.parameterType.label
                                    : habit.description,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  color: palette.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Month & weekday labeled heatmap card
                    Card(
                      margin: EdgeInsets.zero,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: HabitHeatmapGrid(
                          habit: habit,
                          logsByDate: logsByDate,
                          weeks: 26,
                          tileSize: 12,
                          tileSpacing: 3.5,
                          showLabels: true,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Clean compact streak & rate pills
                    HabitStatPills(
                      stats: stats,
                      rawAccent: rawAccent,
                      accent: accent,
                    ),
                    const SizedBox(height: 16),
                    HabitMonthlyCalendar(
                      habit: habit,
                      logsByDate: logsByDate,
                      selectedDateKey: _selectedDateKey,
                      onSelectDate: (key) {
                        setState(() => _selectedDateKey = key);
                        if (habit.parameterType != HabitParameterType.boolean) {
                          unawaited(
                            _openNumericLogSheet(habit, key, logsByDate[key]),
                          );
                        }
                      },
                      onLongPressDate: (key) {
                        setState(() => _selectedDateKey = key);
                        unawaited(
                          _editNote(habit, logsByDate[key], dateKey: key),
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    // Selected Day quick control & note card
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        formattedDate,
                                        style:
                                            Theme.of(
                                              context,
                                            ).textTheme.titleMedium,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        _statusSubtitle(habit, selectedLog),
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: palette.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                HabitValueControls(
                                  habit: habit,
                                  currentValue: selectedLog?.value ?? 0.0,
                                  isCompleted: selectedLog?.completed ?? false,
                                  accent: rawAccent,
                                  onToggleComplete:
                                      () => controller.toggleHabitCompletion(
                                        habit,
                                        _selectedDateKey,
                                      ),
                                  onValueCommitted:
                                      (val) => controller.logHabitValue(
                                        habit: habit,
                                        dateKey: _selectedDateKey,
                                        value: val,
                                      ),
                                ),
                              ],
                            ),
                            const Divider(height: 24),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.notes_rounded,
                                  size: 18,
                                  color: palette.textSecondary,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    (selectedLog?.note?.trim().isNotEmpty ??
                                            false)
                                        ? selectedLog!.note!
                                        : 'No note for this day yet.',
                                    style: TextStyle(
                                      color:
                                          (selectedLog?.note
                                                      ?.trim()
                                                      .isNotEmpty ??
                                                  false)
                                              ? palette.textPrimary
                                              : palette.textMuted,
                                    ),
                                  ),
                                ),
                                TextButton(
                                  onPressed:
                                      () => _editNote(habit, selectedLog),
                                  child: Text(
                                    (selectedLog?.note?.trim().isNotEmpty ??
                                            false)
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
                    // Chronological Notes Feed (Tactile)
                    if (notedLogs.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      HabitNotesFeed(
                        notedLogs: notedLogs,
                        onTapNote: (item) {
                          setState(() => _selectedDateKey = item.logDate);
                          unawaited(
                            _editNote(habit, item, dateKey: item.logDate),
                          );
                        },
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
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

  Future<void> _openNumericLogSheet(
    Habit habit,
    String dateKey,
    HabitLog? log,
  ) async {
    final controller = ref.read(habitsControllerProvider.notifier);
    final result = await showHabitLogSheet(
      context,
      habit: habit,
      dateKey: dateKey,
      currentValue: log?.value ?? 0.0,
      onOpenNote: () => unawaited(_editNote(habit, log, dateKey: dateKey)),
    );
    if (result == null) return;
    await controller.logHabitValue(
      habit: habit,
      dateKey: dateKey,
      value: result,
    );
  }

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
            category: result.category,
          ),
        );
  }

  Future<void> _editNote(Habit habit, HabitLog? log, {String? dateKey}) async {
    final targetKey = dateKey ?? _selectedDateKey;
    final note = await showHabitNoteSheet(
      context,
      habit: habit,
      dateKey: targetKey,
      initialNote: log?.note,
    );
    if (note == null) return;
    await ref
        .read(habitsControllerProvider.notifier)
        .saveHabitNote(habit: habit, dateKey: targetKey, note: note);
  }

  Future<void> _archiveHabit(Habit habit) async {
    await ref.read(habitsControllerProvider.notifier).archiveHabit(habit.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Archived "${habit.name}" (restore anytime in Settings)'),
      ),
    );
    Navigator.of(context).pop();
  }

  Future<void> _confirmDelete(Habit habit) async {
    final palette = context.kanso;
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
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
                  backgroundColor: palette.danger,
                  foregroundColor: palette.inkOnAccent(palette.danger),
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
