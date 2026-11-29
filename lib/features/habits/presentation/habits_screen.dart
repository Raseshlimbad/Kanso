import 'dart:async';
import 'dart:math' as math;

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

enum HabitStatusFilter { all, remaining, completed }

enum HabitSortOrder { defaultOrder, nameAsc, longestStreak, remainingFirst }

enum HabitLayoutMode { heatmap, compact }

class HabitsScreen extends ConsumerStatefulWidget {
  const HabitsScreen({super.key});

  @override
  ConsumerState<HabitsScreen> createState() => _HabitsScreenState();
}

class _HabitsScreenState extends ConsumerState<HabitsScreen> {
  HabitStatusFilter _statusFilter = HabitStatusFilter.all;
  HabitParameterType? _typeFilter;
  String? _categoryFilter;
  HabitSortOrder _sortOrder = HabitSortOrder.defaultOrder;
  HabitLayoutMode _layoutMode = HabitLayoutMode.heatmap;

  bool get _hasActiveFilter =>
      _statusFilter != HabitStatusFilter.all ||
      _typeFilter != null ||
      _categoryFilter != null ||
      _sortOrder != HabitSortOrder.defaultOrder;

  void _clearFilters() {
    setState(() {
      _statusFilter = HabitStatusFilter.all;
      _typeFilter = null;
      _categoryFilter = null;
      _sortOrder = HabitSortOrder.defaultOrder;
    });
  }

  String _editorialGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'good morning.';
    if (hour < 17) return 'good afternoon.';
    return 'good evening.';
  }

  List<Habit> _applyFilterAndSort(
    HabitsViewState viewState,
    String selectedDateKey,
  ) {
    final filtered =
        viewState.habits.where((habit) {
          final isDone =
              viewState.logFor(habit.id, selectedDateKey)?.completed ?? false;
          if (_statusFilter == HabitStatusFilter.completed && !isDone) {
            return false;
          }
          if (_statusFilter == HabitStatusFilter.remaining && isDone) {
            return false;
          }
          if (_typeFilter != null && habit.parameterType != _typeFilter) {
            return false;
          }
          if (_categoryFilter != null && habit.category != _categoryFilter) {
            return false;
          }
          return true;
        }).toList();

    switch (_sortOrder) {
      case HabitSortOrder.defaultOrder:
        break;
      case HabitSortOrder.nameAsc:
        filtered.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
      case HabitSortOrder.longestStreak:
        filtered.sort((a, b) {
          final sa =
              computeHabitStreaks(
                viewState.logsByHabit[a.id] ?? const {},
              ).currentStreak;
          final sb =
              computeHabitStreaks(
                viewState.logsByHabit[b.id] ?? const {},
              ).currentStreak;
          return sb.compareTo(sa);
        });
      case HabitSortOrder.remainingFirst:
        filtered.sort((a, b) {
          final da =
              (viewState.logFor(a.id, selectedDateKey)?.completed ?? false)
                  ? 1
                  : 0;
          final db =
              (viewState.logFor(b.id, selectedDateKey)?.completed ?? false)
                  ? 1
                  : 0;
          return da.compareTo(db);
        });
    }
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final selectedDateKey = ref.watch(selectedHabitDateProvider);
    final asyncState = ref.watch(habitsControllerProvider);
    final selectedDate = DateKey.parse(selectedDateKey);
    final todayKey = DateKey.today();
    final isToday = selectedDateKey == todayKey;

    return Scaffold(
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
            final visibleHabits = _applyFilterAndSort(
              viewState,
              selectedDateKey,
            );
            final headerDate = DateFormat('EEE, MMM d').format(selectedDate);
            final total = viewState.habits.length;
            final completed = viewState.completedOnSelectedDate;
            final pct = total == 0 ? 0 : ((completed / total) * 100).round();

            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Tactile circular utility top bar
                        Row(
                          children: [
                            _TopCircleButton(
                              tooltip: 'Settings & backup',
                              icon: Icons.settings_outlined,
                              onTap: () => context.push('/settings'),
                            ),
                            const Spacer(),
                            _TopCircleButton(
                              tooltip: 'Filter & sort habits',
                              icon: Icons.tune_rounded,
                              badgeActive: _hasActiveFilter,
                              onTap: _openFilterSheet,
                            ),
                            const SizedBox(width: 8),
                            _TopCircleButton(
                              tooltip:
                                  _layoutMode == HabitLayoutMode.heatmap
                                      ? 'Switch to compact list'
                                      : 'Switch to heatmap cards',
                              icon:
                                  _layoutMode == HabitLayoutMode.heatmap
                                      ? Icons.view_agenda_outlined
                                      : Icons.grid_view_rounded,
                              onTap: () {
                                setState(() {
                                  _layoutMode =
                                      _layoutMode == HabitLayoutMode.heatmap
                                          ? HabitLayoutMode.compact
                                          : HabitLayoutMode.heatmap;
                                });
                              },
                            ),
                            const SizedBox(width: 8),
                            _TopCircleButton(
                              tooltip: 'New habit',
                              icon: Icons.add_rounded,
                              isPrimary: true,
                              onTap: () => _createHabit(context, ref),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // Editorial greeting + calendar trigger
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Text(
                                _editorialGreeting(),
                                style: Theme.of(context).textTheme.displaySmall,
                              ),
                            ),
                            if (!isToday)
                              TextButton(
                                style: TextButton.styleFrom(
                                  visualDensity: VisualDensity.compact,
                                ),
                                onPressed: () {
                                  ref
                                      .read(selectedHabitDateProvider.notifier)
                                      .state = todayKey;
                                },
                                child: const Text('Today'),
                              ),
                            IconButton(
                              tooltip: 'Pick date ($headerDate)',
                              visualDensity: VisualDensity.compact,
                              onPressed:
                                  () => _pickDate(context, ref, selectedDate),
                              icon: Icon(
                                Icons.calendar_month_outlined,
                                size: 20,
                                color: palette.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        // Precision horizontal 7-day week strip
                        _WeekStripSelector(
                          selectedDate: selectedDate,
                          onSelectDate: (date) {
                            ref
                                .read(selectedHabitDateProvider.notifier)
                                .state = DateKey.fromDate(date);
                          },
                        ),
                        if (total > 0) ...[
                          const SizedBox(height: 14),
                          // Precision Category Progress Rings
                          _CategoryRingsRow(
                            viewState: viewState,
                            selectedDateKey: selectedDateKey,
                            activeCategory: _categoryFilter,
                            onSelectCategory: (cat) {
                              setState(() {
                                _categoryFilter =
                                    _categoryFilter == cat ? null : cat;
                              });
                            },
                          ),
                          const SizedBox(height: 12),
                          // Offline "Today's Read" Pulse Card
                          _TodaysReadCard(
                            completed: completed,
                            total: total,
                            pct: pct,
                            bestStreak: _topActiveStreak(viewState),
                          ),
                        ],
                        if (_hasActiveFilter) ...[
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              if (_statusFilter != HabitStatusFilter.all)
                                _ActiveFilterChip(
                                  label:
                                      _statusFilter ==
                                              HabitStatusFilter.completed
                                          ? 'Completed'
                                          : 'Remaining',
                                  onClear:
                                      () => setState(
                                        () =>
                                            _statusFilter =
                                                HabitStatusFilter.all,
                                      ),
                                ),
                              if (_categoryFilter != null)
                                _ActiveFilterChip(
                                  label: _categoryFilter!,
                                  onClear:
                                      () => setState(
                                        () => _categoryFilter = null,
                                      ),
                                ),
                              if (_typeFilter != null)
                                _ActiveFilterChip(
                                  label: _typeFilter!.label,
                                  onClear:
                                      () => setState(() => _typeFilter = null),
                                ),
                              if (_sortOrder != HabitSortOrder.defaultOrder)
                                _ActiveFilterChip(
                                  label: _sortLabel(_sortOrder),
                                  onClear:
                                      () => setState(
                                        () =>
                                            _sortOrder =
                                                HabitSortOrder.defaultOrder,
                                      ),
                                ),
                              ActionChip(
                                label: const Text('Clear all'),
                                visualDensity: VisualDensity.compact,
                                onPressed: _clearFilters,
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (viewState.habits.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _EmptyHabitsState(
                      dateLabel: DateFormat(
                        'EEEE, MMM d, y',
                      ).format(selectedDate),
                      onAddPressed: () => _createHabit(context, ref),
                    ),
                  )
                else if (visibleHabits.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(28),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.filter_list_off_rounded,
                              size: 36,
                              color: palette.textMuted,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'No habits match your filter',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 12),
                            OutlinedButton(
                              onPressed: _clearFilters,
                              child: const Text('Reset filters'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 118),
                    sliver: SliverLayoutBuilder(
                      builder: (context, constraints) {
                        final isWide = constraints.crossAxisExtent >= 680;
                        if (!isWide) {
                          return SliverList.separated(
                            itemCount: visibleHabits.length,
                            separatorBuilder:
                                (_, _) => const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final habit = visibleHabits[index];
                              return _HabitOverviewCard(
                                habit: habit,
                                selectedDateKey: selectedDateKey,
                                logsByDate:
                                    viewState.logsByHabit[habit.id] ??
                                    const <String, HabitLog>{},
                                compactMode:
                                    _layoutMode == HabitLayoutMode.compact,
                              );
                            },
                          );
                        }

                        return SliverGrid.builder(
                          itemCount: visibleHabits.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                mainAxisSpacing: 12,
                                crossAxisSpacing: 12,
                                mainAxisExtent:
                                    _layoutMode == HabitLayoutMode.compact
                                        ? 92
                                        : 205,
                              ),
                          itemBuilder: (context, index) {
                            final habit = visibleHabits[index];
                            return _HabitOverviewCard(
                              habit: habit,
                              selectedDateKey: selectedDateKey,
                              logsByDate:
                                  viewState.logsByHabit[habit.id] ??
                                  const <String, HabitLog>{},
                              compactMode:
                                  _layoutMode == HabitLayoutMode.compact,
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

  int _topActiveStreak(HabitsViewState viewState) {
    var best = 0;
    for (final habit in viewState.habits) {
      final s =
          computeHabitStreaks(
            viewState.logsByHabit[habit.id] ?? const {},
          ).currentStreak;
      if (s > best) best = s;
    }
    return best;
  }

  String _sortLabel(HabitSortOrder order) {
    return switch (order) {
      HabitSortOrder.defaultOrder => 'Default',
      HabitSortOrder.nameAsc => 'Name A–Z',
      HabitSortOrder.longestStreak => 'Streak',
      HabitSortOrder.remainingFirst => 'Remaining first',
    };
  }

  Future<void> _openFilterSheet() async {
    var status = _statusFilter;
    var type = _typeFilter;
    var category = _categoryFilter;
    var sort = _sortOrder;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final palette = context.kanso;
            final maxSheetHeight = MediaQuery.of(context).size.height * 0.85;
            return ConstrainedBox(
              constraints: BoxConstraints(maxHeight: maxSheetHeight),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 38,
                          height: 4,
                          decoration: BoxDecoration(
                            color: palette.borderHairline,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Text(
                            'filter & sort.',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const Spacer(),
                          TextButton(
                            onPressed: () {
                              setSheetState(() {
                                status = HabitStatusFilter.all;
                                type = null;
                                category = null;
                                sort = HabitSortOrder.defaultOrder;
                              });
                            },
                            child: const Text('Reset'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Flexible(
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'STATUS',
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                children: [
                                  ChoiceChip(
                                    label: const Text('All'),
                                    selected: status == HabitStatusFilter.all,
                                    onSelected:
                                        (_) => setSheetState(
                                          () => status = HabitStatusFilter.all,
                                        ),
                                  ),
                                  ChoiceChip(
                                    label: const Text('Remaining'),
                                    selected:
                                        status == HabitStatusFilter.remaining,
                                    onSelected:
                                        (_) => setSheetState(
                                          () =>
                                              status =
                                                  HabitStatusFilter.remaining,
                                        ),
                                  ),
                                  ChoiceChip(
                                    label: const Text('Completed'),
                                    selected:
                                        status == HabitStatusFilter.completed,
                                    onSelected:
                                        (_) => setSheetState(
                                          () =>
                                              status =
                                                  HabitStatusFilter.completed,
                                        ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Text(
                                'CATEGORY',
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                children: [
                                  ChoiceChip(
                                    label: const Text('All'),
                                    selected: category == null,
                                    onSelected:
                                        (_) => setSheetState(
                                          () => category = null,
                                        ),
                                  ),
                                  for (final cat in habitCategoryPresets)
                                    ChoiceChip(
                                      label: Text(cat),
                                      selected: category == cat,
                                      onSelected:
                                          (_) => setSheetState(
                                            () => category = cat,
                                          ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Text(
                                'TYPE',
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                children: [
                                  ChoiceChip(
                                    label: const Text('Any'),
                                    selected: type == null,
                                    onSelected:
                                        (_) => setSheetState(() => type = null),
                                  ),
                                  for (final pType in HabitParameterType.values)
                                    ChoiceChip(
                                      label: Text(pType.label),
                                      selected: type == pType,
                                      onSelected:
                                          (_) =>
                                              setSheetState(() => type = pType),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Text(
                                'SORT BY',
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                children: [
                                  for (final option in HabitSortOrder.values)
                                    ChoiceChip(
                                      label: Text(_sortLabel(option)),
                                      selected: sort == option,
                                      onSelected:
                                          (_) => setSheetState(
                                            () => sort = option,
                                          ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: palette.primary,
                            foregroundColor: palette.onPrimary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                          ),
                          onPressed: () {
                            setState(() {
                              _statusFilter = status;
                              _typeFilter = type;
                              _categoryFilter = category;
                              _sortOrder = sort;
                            });
                            Navigator.of(sheetContext).pop();
                          },
                          child: const Text(
                            'Apply',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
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
          category: result.category,
        );
  }
}

/// Precision horizontal 7-day week selector.
class _WeekStripSelector extends StatelessWidget {
  const _WeekStripSelector({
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
    final monday = selectedDate.subtract(
      Duration(days: selectedDate.weekday - DateTime.monday),
    );

    return Row(
      children: [
        for (var i = 0; i < 7; i++) ...[
          Expanded(
            child: Builder(
              builder: (context) {
                final day = monday.add(Duration(days: i));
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

/// Precision thin-stroke category progress rings row.
class _CategoryRingsRow extends StatelessWidget {
  const _CategoryRingsRow({
    required this.viewState,
    required this.selectedDateKey,
    required this.activeCategory,
    required this.onSelectCategory,
  });

  final HabitsViewState viewState;
  final String selectedDateKey;
  final String? activeCategory;
  final ValueChanged<String> onSelectCategory;

  static const _categoryAccents = {
    'Personal': KansoColors.powderSky,
    'Health': KansoColors.matchaSage,
    'Focus': KansoColors.softLavender,
    'Growth': KansoColors.warmPeach,
    'Mind': KansoColors.blushRose,
  };

  @override
  Widget build(BuildContext context) {
    final grouped = <String, ({int done, int total})>{};
    for (final habit in viewState.habits) {
      final isDone =
          viewState.logFor(habit.id, selectedDateKey)?.completed ?? false;
      final prev = grouped[habit.category] ?? (done: 0, total: 0);
      grouped[habit.category] = (
        done: prev.done + (isDone ? 1 : 0),
        total: prev.total + 1,
      );
    }
    final entries = grouped.entries.toList();
    if (entries.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 86,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: entries.length,
        separatorBuilder: (_, _) => const SizedBox(width: 14),
        itemBuilder: (context, index) {
          final entry = entries[index];
          final palette = context.kanso;
          final raw = _categoryAccents[entry.key] ?? KansoColors.matchaSage;
          final accent = palette.resolveAccent(raw);
          final selected = activeCategory == entry.key;
          final ratio =
              entry.value.total == 0
                  ? 0.0
                  : entry.value.done / entry.value.total;

          return InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => onSelectCategory(entry.key),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 56,
                    height: 56,
                    child: CustomPaint(
                      painter: _MiniCategoryRingPainter(
                        progress: ratio,
                        activeColor: accent,
                        trackColor: palette.borderHairline,
                        highlighted: selected,
                      ),
                      child: Center(
                        child: Text(
                          '${entry.value.done}/${entry.value.total}',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: palette.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    entry.key,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color:
                          selected
                              ? palette.textPrimary
                              : palette.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _MiniCategoryRingPainter extends CustomPainter {
  _MiniCategoryRingPainter({
    required this.progress,
    required this.activeColor,
    required this.trackColor,
    required this.highlighted,
  });

  final double progress;
  final Color activeColor;
  final Color trackColor;
  final bool highlighted;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) / 2) - 3;

    final trackPaint =
        Paint()
          ..color = trackColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = highlighted ? 3.2 : 2.2;
    canvas.drawCircle(center, radius, trackPaint);

    if (progress > 0) {
      final activePaint =
          Paint()
            ..color = activeColor
            ..style = PaintingStyle.stroke
            ..strokeWidth = highlighted ? 3.6 : 2.8
            ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * progress.clamp(0.0, 1.0),
        false,
        activePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MiniCategoryRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.highlighted != highlighted;
  }
}

/// Precision offline "Today's Read" pulse card.
class _TodaysReadCard extends StatelessWidget {
  const _TodaysReadCard({
    required this.completed,
    required this.total,
    required this.pct,
    required this.bestStreak,
  });

  final int completed;
  final int total;
  final int pct;
  final int bestStreak;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final headline =
        pct >= 80
            ? 'Anchored Clarity'
            : (pct >= 40 ? 'Building Momentum' : 'Fresh Canvas');
    final subline =
        pct >= 80
            ? 'Strong rhythm today — keep it steady.'
            : (pct > 0
                ? '$completed of $total habits complete so far.'
                : 'Start with one small habit to spark momentum.');
    final paceLabel = pct >= 80 ? 'High' : (pct >= 40 ? 'Steady' : 'Warm-up');

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "TODAY'S READ",
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    headline,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subline,
                    style: TextStyle(
                      fontSize: 12,
                      color: palette.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _ReadStat('Pace', paceLabel),
                      const SizedBox(width: 16),
                      _ReadStat('Done', '$pct%'),
                      const SizedBox(width: 16),
                      _ReadStat('Streak', '${bestStreak}d'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 56,
              height: 56,
              child: CustomPaint(
                painter: _MiniTickGaugePainter(
                  progress: total == 0 ? 0 : (completed / total),
                  activeColor: palette.primary,
                  inactiveColor: palette.borderHairline,
                ),
                child: Center(
                  child: Text(
                    '$pct',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: palette.textPrimary,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReadStat extends StatelessWidget {
  const _ReadStat(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 10, color: palette.textMuted)),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: palette.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _MiniTickGaugePainter extends CustomPainter {
  _MiniTickGaugePainter({
    required this.progress,
    required this.activeColor,
    required this.inactiveColor,
  });

  final double progress;
  final Color activeColor;
  final Color inactiveColor;

  @override
  void paint(Canvas canvas, Size size) {
    const ticks = 20;
    const startAngle = 150 * math.pi / 180;
    const sweepAngle = 240 * math.pi / 180;
    final center = Offset(size.width / 2, size.height / 2);
    final outer = (math.min(size.width, size.height) / 2) - 2;
    final active = (progress.clamp(0.0, 1.0) * ticks).round();

    for (var i = 0; i <= ticks; i++) {
      final angle = startAngle + sweepAngle * (i / ticks);
      final p1 = Offset(
        center.dx + (outer - 5.5) * math.cos(angle),
        center.dy + (outer - 5.5) * math.sin(angle),
      );
      final p2 = Offset(
        center.dx + outer * math.cos(angle),
        center.dy + outer * math.sin(angle),
      );
      final paint =
          Paint()
            ..color = i <= active && progress > 0 ? activeColor : inactiveColor
            ..strokeWidth = 1.6
            ..strokeCap = StrokeCap.round;
      canvas.drawLine(p1, p2, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _MiniTickGaugePainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.activeColor != activeColor;
  }
}

class _HabitOverviewCard extends ConsumerWidget {
  const _HabitOverviewCard({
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
          onTap: () => context.push('/habits/${habit.id}'),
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

class _TopCircleButton extends StatelessWidget {
  const _TopCircleButton({
    required this.tooltip,
    required this.icon,
    required this.onTap,
    this.isPrimary = false,
    this.badgeActive = false,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;
  final bool isPrimary;
  final bool badgeActive;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final bg = isPrimary ? palette.primary : palette.bgCard;
    final fg = isPrimary ? palette.onPrimary : palette.textPrimary;

    return Tooltip(
      message: tooltip,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onTap,
              child: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: bg,
                  shape: BoxShape.circle,
                  border:
                      isPrimary
                          ? null
                          : Border.all(color: palette.borderHairline),
                  boxShadow:
                      palette.isDark
                          ? null
                          : [
                            BoxShadow(
                              color: palette.cardShadow,
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                ),
                child: Icon(icon, size: 20, color: fg),
              ),
            ),
          ),
          if (badgeActive)
            Positioned(
              top: 2,
              right: 2,
              child: Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  color: palette.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: palette.bgCanvas, width: 1.5),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ActiveFilterChip extends StatelessWidget {
  const _ActiveFilterChip({required this.label, required this.onClear});

  final String label;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    return InputChip(
      label: Text(label, style: const TextStyle(fontSize: 12)),
      backgroundColor: palette.bgCard,
      side: BorderSide(color: palette.borderHairline),
      visualDensity: VisualDensity.compact,
      onDeleted: onClear,
    );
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
    final palette = context.kanso;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                color: palette.invertedSurface,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Icon(
                Icons.grid_view_rounded,
                size: 32,
                color: palette.onInvertedSurface,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              dateLabel.toUpperCase(),
              style: Theme.of(context).textTheme.labelSmall,
            ),
            const SizedBox(height: 6),
            Text(
              'Start your daily rhythm',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Track habits as Yes/No, counts, durations, or 1–5 scales—each with its own heatmap and daily notes.',
              textAlign: TextAlign.center,
              style: TextStyle(color: palette.textSecondary),
            ),
            const SizedBox(height: 22),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: palette.primary,
                foregroundColor: palette.onPrimary,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              onPressed: onAddPressed,
              icon: const Icon(Icons.add_rounded),
              label: const Text(
                'Create your first habit',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
