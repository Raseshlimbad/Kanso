import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/router/kanso_routes.dart';
import '../../../../core/theme/kanso_colors.dart';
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
import '../widgets/habit_overview_card.dart';

enum HabitLayoutMode { heatmap, compact }

class HabitsScreen extends ConsumerStatefulWidget {
  const HabitsScreen({super.key});

  @override
  ConsumerState<HabitsScreen> createState() => _HabitsScreenState();
}

class _HabitsScreenState extends ConsumerState<HabitsScreen> {
  HabitLayoutMode _layoutMode = HabitLayoutMode.heatmap;

  void _clearFilters() {
    ref.read(habitFilterProvider.notifier).state = const HabitFilterState();
  }

  String _editorialGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'good morning.';
    if (hour < 17) return 'good afternoon.';
    return 'good evening.';
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final selectedDateKey = ref.watch(selectedHabitDateProvider);
    final filter = ref.watch(habitFilterProvider);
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
                              tooltip:
                                  _layoutMode == HabitLayoutMode.heatmap
                                      ? 'Switch to compact list'
                                      : 'Switch to heatmap cards',
                              icon:
                                  _layoutMode == HabitLayoutMode.heatmap
                                      ? Icons.view_agenda_outlined
                                      : Icons.grid_view_rounded,
                              onPressed: () {
                                setState(() {
                                  _layoutMode =
                                      _layoutMode == HabitLayoutMode.heatmap
                                          ? HabitLayoutMode.compact
                                          : HabitLayoutMode.heatmap;
                                });
                              },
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
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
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
                              return HabitOverviewCard(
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
                              SliverGridDelegateWithMaxCrossAxisExtent(
                                maxCrossAxisExtent: 420,
                                mainAxisSpacing: 12,
                                crossAxisSpacing: 12,
                                mainAxisExtent:
                                    _layoutMode == HabitLayoutMode.compact
                                        ? 104
                                        : 218,
                              ),
                          itemBuilder: (context, index) {
                            final habit = visibleHabits[index];
                            return HabitOverviewCard(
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
