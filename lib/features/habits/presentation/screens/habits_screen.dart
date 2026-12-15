import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/feel/kanso_feel.dart';
import '../../../../core/router/kanso_routes.dart';
import '../../../../core/utils/date_key.dart';
import '../../domain/habit.dart';
import '../../../../core/theme/kanso_tokens.dart';
import '../../../../core/ui/kanso_ui.dart';
import '../widgets/habit_active_filters.dart';
import '../widgets/habit_filter_sheet.dart';
import '../controllers/habits_controller.dart';
import '../widgets/habit_form_sheet.dart';
import '../widgets/habit_week_strip.dart';
import '../widgets/habit_category_rings.dart';
import '../widgets/today_summary_section.dart';
import '../widgets/todays_read_card.dart';
import '../widgets/habit_time_group_header.dart';
import '../widgets/ink_habit_card.dart';
import '../widgets/today_ink_header.dart';
import '../../../ideas/presentation/widgets/seed_of_the_day_strip.dart';

class HabitsScreen extends ConsumerStatefulWidget {
  const HabitsScreen({super.key});

  @override
  ConsumerState<HabitsScreen> createState() => _HabitsScreenState();
}

class _HabitsScreenState extends ConsumerState<HabitsScreen> {
  /// Parts of the day the person opened or folded by hand, per date.
  final Map<HabitTimeOfDay, bool> _foldOverrides = {};
  String? _foldDateKey;

  void _clearFilters() {
    ref.read(habitFilterProvider.notifier).state = const HabitFilterState();
  }

  bool _isOpen(HabitTimeOfDay time, {required bool isToday}) {
    final override = _foldOverrides[time];
    if (override != null) return override;
    if (!isToday) return true;
    final now = HabitTimeOfDay.current(DateTime.now());
    return time == now || time == HabitTimeOfDay.anytime;
  }

  void _toggleGroup(HabitTimeOfDay time, {required bool isToday}) {
    unawaited(ref.read(kansoFeelProvider.notifier).play(KansoSound.paper));
    setState(() => _foldOverrides[time] = !_isOpen(time, isToday: isToday));
  }

  /// Rings the small bell the moment the last habit of today is stamped.
  void _listenForAllDone() {
    ref.listen<AsyncValue<HabitsViewState>>(habitsControllerProvider, (
      previous,
      next,
    ) {
      final before = previous?.valueOrNull;
      final after = next.valueOrNull;
      if (before == null || after == null) return;
      final todayKey = DateKey.today();
      if (after.selectedDateKey != todayKey) return;
      final total = after.habits.length;
      if (total == 0) return;
      if (before.completedOnSelectedDate < total &&
          after.completedOnSelectedDate == total) {
        unawaited(ref.read(kansoFeelProvider.notifier).ringDailyBell(todayKey));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final selectedDateKey = ref.watch(selectedHabitDateProvider);
    final filter = ref.watch(habitFilterProvider);
    final asyncState = ref.watch(habitsControllerProvider);
    final selectedDate = DateKey.parse(selectedDateKey);
    final todayKey = DateKey.today();
    final isToday = selectedDateKey == todayKey;
    _listenForAllDone();
    if (_foldDateKey != selectedDateKey) {
      _foldDateKey = selectedDateKey;
      _foldOverrides.clear();
    }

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
            final visibleHabits = filterAndSortHabits(
              viewState,
              selectedDateKey,
              filter,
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
                            KansoIconButton(
                              tooltip: 'Settings & backup',
                              icon: Icons.settings_outlined,
                              onPressed:
                                  () => context.push(KansoRoutes.settings),
                            ),
                            const Spacer(),
                            KansoIconButton(
                              tooltip: 'Filter & sort habits',
                              icon: Icons.tune_rounded,
                              showBadge: filter.hasActiveFilter,
                              onPressed:
                                  () => unawaited(
                                    showHabitFilterSheet(context, ref),
                                  ),
                            ),
                            const SizedBox(width: KansoSpace.xxs),
                            KansoIconButton(
                              tooltip: 'Pick date ($headerDate)',
                              icon: Icons.calendar_month_outlined,
                              onPressed:
                                  () => unawaited(
                                    _pickDate(context, ref, selectedDate),
                                  ),
                            ),
                            const SizedBox(width: KansoSpace.xxs),
                            KansoIconButton(
                              tooltip: 'New habit',
                              icon: Icons.add_rounded,
                              isPrimary: true,
                              onPressed: () => _createHabit(context, ref),
                            ),
                          ],
                        ),
                        const SizedBox(height: KansoSpace.md),
                        TodayInkHeader(
                          date: selectedDate,
                          isToday: isToday,
                          done: completed,
                          total: total,
                        ),
                        if (!isToday)
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton.icon(
                              onPressed: () {
                                ref
                                    .read(selectedHabitDateProvider.notifier)
                                    .state = todayKey;
                              },
                              icon: const Icon(Icons.undo_rounded),
                              label: const Text('Back to today'),
                            ),
                          ),
                        if (isToday) const SeedOfTheDayStrip(),
                        const SizedBox(height: KansoSpace.sm),
                        // Precision horizontal 7-day week strip
                        HabitWeekStrip(
                          selectedDate: selectedDate,
                          onSelectDate: (date) {
                            ref
                                .read(selectedHabitDateProvider.notifier)
                                .state = DateKey.fromDate(date);
                          },
                        ),
                        if (filter.hasActiveFilter) ...[
                          const SizedBox(height: 10),
                          HabitActiveFilters(
                            filter: filter,
                            onChanged:
                                (next) =>
                                    ref
                                        .read(habitFilterProvider.notifier)
                                        .state = next,
                            onClearAll: _clearFilters,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (viewState.habits.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: KansoEmptyState(
                      icon: Icons.grid_view_rounded,
                      eyebrow: DateFormat(
                        'EEEE, MMM d, y',
                      ).format(selectedDate),
                      title: 'Start your daily rhythm',
                      message:
                          'Track habits as Yes/No, counts, durations, or 1–5 scales—each with its own heatmap and daily notes.',
                      actionLabel: 'Create your first habit',
                      onAction: () => _createHabit(context, ref),
                    ),
                  )
                else if (visibleHabits.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: KansoEmptyState(
                      icon: Icons.filter_list_off_rounded,
                      title: 'No habits match your filter',
                      actionLabel: 'Reset filters',
                      actionIcon: Icons.restart_alt_rounded,
                      onAction: _clearFilters,
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                    sliver: SliverList.list(
                      children: [
                        for (final time in HabitTimeOfDay.values)
                          ..._groupChildren(
                            time,
                            visibleHabits
                                .where((h) => h.timeOfDay == time)
                                .toList(),
                            viewState,
                            selectedDateKey,
                            isToday: isToday,
                          ),
                        if (isToday && total > 0 && completed == total)
                          Padding(
                            padding: const EdgeInsets.only(top: KansoSpace.md),
                            child: Text(
                              'Beautifully done. Every habit stamped.',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          ),
                      ],
                    ),
                  ),
                if (total > 0)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                    sliver: SliverToBoxAdapter(
                      child: TodaySummarySection(
                        completed: completed,
                        total: total,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            HabitCategoryRings(
                              viewState: viewState,
                              selectedDateKey: selectedDateKey,
                              activeCategory: filter.category,
                              onSelectCategory: (cat) {
                                ref.read(habitFilterProvider.notifier).state =
                                    filter.category == cat
                                        ? filter.copyWith(clearCategory: true)
                                        : filter.copyWith(category: cat);
                              },
                            ),
                            const SizedBox(height: 12),
                            TodaysReadCard(
                              completed: completed,
                              total: total,
                              pct: pct,
                              bestStreak: computeTopActiveStreak(viewState),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                const SliverToBoxAdapter(child: SizedBox(height: 118)),
              ],
            );
          },
        ),
      ),
    );
  }

  List<Widget> _groupChildren(
    HabitTimeOfDay time,
    List<Habit> habits,
    HabitsViewState viewState,
    String dateKey, {
    required bool isToday,
  }) {
    if (habits.isEmpty) return const [];
    final open = _isOpen(time, isToday: isToday);
    final done =
        habits
            .where((h) => viewState.logFor(h.id, dateKey)?.completed ?? false)
            .length;
    return [
      Padding(
        padding: const EdgeInsets.only(top: KansoSpace.sm),
        child: HabitTimeGroupHeader(
          time: time,
          done: done,
          total: habits.length,
          isNow:
              isToday &&
              time != HabitTimeOfDay.anytime &&
              time == HabitTimeOfDay.current(DateTime.now()),
          open: open,
          onToggle: () => _toggleGroup(time, isToday: isToday),
        ),
      ),
      if (open)
        for (final habit in habits)
          Padding(
            padding: const EdgeInsets.only(top: KansoSpace.xs),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: InkHabitCard(
                  habit: habit,
                  dateKey: dateKey,
                  logsByDate:
                      viewState.logsByHabit[habit.id] ??
                      const <String, HabitLog>{},
                ),
              ),
            ),
          ),
    ];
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
          timeOfDay: result.timeOfDay,
          restDaysPerMonth: result.restDaysPerMonth,
          reminderMinute: result.reminderMinute,
        );
  }
}
