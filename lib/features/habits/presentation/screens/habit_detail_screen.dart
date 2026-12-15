import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/kanso_colors.dart';
import '../../../../core/theme/kanso_tokens.dart';
import '../../../../core/ui/kanso_ui.dart';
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
import '../widgets/habit_detail_header.dart';
import '../widgets/habit_overflow_menu.dart';
import '../widgets/habit_selected_day_card.dart';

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
        final stats = computeHabitStreaks(logsByDate);
        final rawAccent = parseHexColor(habit.colorHex);
        final accent = palette.resolveAccent(rawAccent);
        final notedLogs =
            logsByDate.values
                .where((l) => (l.note?.trim().isNotEmpty) ?? false)
                .toList()
              ..sort((a, b) => b.logDate.compareTo(a.logDate));

        Widget tabList(List<Widget> children) => Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                KansoSpace.md,
                KansoSpace.md,
                KansoSpace.md,
                KansoSpace.xl,
              ),
              children: children,
            ),
          ),
        );

        return DefaultTabController(
          length: 3,
          child: Scaffold(
            appBar: AppBar(
              actions: [
                HabitOverflowMenu(
                  onEdit: () => _editHabit(habit),
                  onArchive: () => _archiveHabit(habit),
                  onDelete: () => _confirmDelete(habit),
                ),
              ],
            ),
            body: SafeArea(
              top: false,
              child: NestedScrollView(
                headerSliverBuilder:
                    (context, _) => [
                      SliverToBoxAdapter(
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 760),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: KansoSpace.md,
                              ),
                              child: HabitDetailHeader(
                                habit: habit,
                                rawAccent: rawAccent,
                                accent: accent,
                                logsByDate: logsByDate,
                              ),
                            ),
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: TabBar(
                          tabs: [
                            const Tab(text: 'Overview'),
                            const Tab(text: 'Calendar'),
                            Tab(
                              text:
                                  notedLogs.isEmpty
                                      ? 'Notes'
                                      : 'Notes (${notedLogs.length})',
                            ),
                          ],
                        ),
                      ),
                    ],
                body: TabBarView(
                  children: [
                    tabList([
                      _dayCard(habit, logsByDate, rawAccent),
                      const SizedBox(height: KansoSpace.sm),
                      HabitStatPills(
                        stats: stats,
                        rawAccent: rawAccent,
                        accent: accent,
                      ),
                      const SizedBox(height: KansoSpace.sm),
                      KansoCard(
                        child: HabitHeatmapGrid(
                          habit: habit,
                          logsByDate: logsByDate,
                          weeks: 26,
                          tileSize: 12,
                          tileSpacing: 3.5,
                          showLabels: true,
                        ),
                      ),
                    ]),
                    tabList([
                      HabitMonthlyCalendar(
                        habit: habit,
                        logsByDate: logsByDate,
                        selectedDateKey: _selectedDateKey,
                        onSelectDate: (key) {
                          setState(() => _selectedDateKey = key);
                          if (habit.parameterType !=
                              HabitParameterType.boolean) {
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
                      const SizedBox(height: KansoSpace.md),
                      _dayCard(habit, logsByDate, rawAccent),
                    ]),
                    if (notedLogs.isEmpty)
                      KansoEmptyState(
                        icon: Icons.notes_rounded,
                        title: 'No notes yet',
                        message:
                            'Add a note to any day from Overview or Calendar.',
                        actionLabel: "Add today's note",
                        onAction: () {
                          setState(() => _selectedDateKey = DateKey.today());
                          unawaited(
                            _editNote(
                              habit,
                              logsByDate[DateKey.today()],
                              dateKey: DateKey.today(),
                            ),
                          );
                        },
                      )
                    else
                      tabList([
                        HabitNotesFeed(
                          notedLogs: notedLogs,
                          onTapNote: (item) {
                            setState(() => _selectedDateKey = item.logDate);
                            unawaited(
                              _editNote(habit, item, dateKey: item.logDate),
                            );
                          },
                        ),
                      ]),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _dayCard(
    Habit habit,
    Map<String, HabitLog> logsByDate,
    Color rawAccent,
  ) {
    final controller = ref.read(habitsControllerProvider.notifier);
    final log = logsByDate[_selectedDateKey];
    return HabitSelectedDayCard(
      habit: habit,
      dateKey: _selectedDateKey,
      log: log,
      accent: rawAccent,
      onToggleComplete:
          () => controller.toggleHabitCompletion(habit, _selectedDateKey),
      onValueCommitted:
          (val) => controller.logHabitValue(
            habit: habit,
            dateKey: _selectedDateKey,
            value: val,
          ),
      onEditNote: () => unawaited(_editNote(habit, log)),
    );
  }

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
            timeOfDay: result.timeOfDay,
            restDaysPerMonth: result.restDaysPerMonth,
            reminderMinute: result.reminderMinute,
            clearReminder: result.reminderMinute == null,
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
