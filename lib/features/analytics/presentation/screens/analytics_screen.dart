import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/kanso_routes.dart';
import '../../../../core/theme/kanso_colors.dart';
import '../../../../core/ui/kanso_ui.dart';
import '../../domain/analytics_chart_summaries.dart';
import '../../domain/analytics_insights.dart';
import '../controllers/analytics_controller.dart';
import '../widgets/analytics_habit_breakdown_card.dart';
import '../widgets/analytics_hero_card.dart';
import '../widgets/analytics_ideas_moved_card.dart';
import '../widgets/analytics_insights_card.dart';
import '../widgets/analytics_score_card.dart';
import '../widgets/analytics_range_bars.dart';
import '../widgets/month_year_picker_dialog.dart';
import '../widgets/daily_trend_chart.dart';
import '../widgets/weekday_rhythm_chart.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  static const _weekdayNames = {
    1: 'Monday',
    2: 'Tuesday',
    3: 'Wednesday',
    4: 'Thursday',
    5: 'Friday',
    6: 'Saturday',
    7: 'Sunday',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.kanso;
    final filter = ref.watch(analyticsFilterProvider);
    final filterNotifier = ref.read(analyticsFilterProvider.notifier);
    final asyncAnalytics = ref.watch(analyticsControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('trends.'),
        actions: [
          IconButton(
            tooltip: 'Settings & backup',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push(KansoRoutes.settings),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 112),
              children: [
                KansoSegmented<AnalyticsFilterMode>(
                  segments: const [
                    KansoSegment(
                      value: AnalyticsFilterMode.monthly,
                      label: 'Month',
                      icon: Icons.calendar_month_rounded,
                    ),
                    KansoSegment(
                      value: AnalyticsFilterMode.custom,
                      label: 'Custom range',
                      icon: Icons.date_range_rounded,
                    ),
                  ],
                  selected: filter.mode,
                  onChanged: filterNotifier.setMode,
                ),
                const SizedBox(height: 12),
                if (filter.mode == AnalyticsFilterMode.monthly)
                  AnalyticsMonthBar(
                    year: filter.year,
                    month: filter.month,
                    onShiftMonth: filterNotifier.shiftMonth,
                    onTapPicker:
                        () => _openMonthYearPicker(
                          context,
                          filter,
                          filterNotifier,
                        ),
                  )
                else
                  AnalyticsCustomRangeBar(
                    filter: filter,
                    onSelectPreset: (days, label) {
                      filterNotifier.applyPresetDays(days, label);
                    },
                    onSelectYtd: filterNotifier.applyThisYear,
                    onOpenRangePicker:
                        () => _openDateRangePicker(
                          context,
                          filter,
                          filterNotifier,
                        ),
                  ),
                const SizedBox(height: 14),
                asyncAnalytics.when(
                  loading:
                      () => const Padding(
                        padding: EdgeInsets.symmetric(vertical: 64),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                  error:
                      (error, _) => Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text('Could not compute analytics: $error'),
                      ),
                  data: (summary) {
                    final hasAnyActivity =
                        summary.habitStats.any(
                          (h) => h.completedDays > 0 || h.totalLoggedValue > 0,
                        ) ||
                        summary.journalEntriesCount > 0 ||
                        summary.ideasCapturedCount > 0;

                    final score = kansoScore(summary);
                    final previous =
                        ref.watch(previousAnalyticsProvider).valueOrNull;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AnalyticsScoreCard(
                          score: score,
                          previousScore:
                              previous == null
                                  ? null
                                  : kansoScore(previous.summary),
                          previousLabel: previous?.label,
                        ),
                        const SizedBox(height: 14),
                        AnalyticsHeroCard(
                          summary: summary,
                          bestWeekdayName:
                              summary.bestWeekday != null
                                  ? _weekdayNames[summary.bestWeekday!]!
                                  : '–',
                        ),
                        if (!hasAnyActivity) ...[
                          const SizedBox(height: 14),
                          Card(
                            margin: EdgeInsets.zero,
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.insights_rounded,
                                    size: 36,
                                    color: palette.primary,
                                  ),
                                  const SizedBox(height: 10),
                                  const Text(
                                    'No activity logged in this window yet',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Log habits, capture ideas, or write a journal entry—or pick another month/date range above.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: palette.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ] else ...[
                          if (insightSentences(summary).isNotEmpty) ...[
                            const SizedBox(height: 14),
                            AnalyticsInsightsCard(
                              sentences: insightSentences(summary),
                            ),
                          ],
                          if (summary.ideaStageCounts.isNotEmpty) ...[
                            const SizedBox(height: 14),
                            AnalyticsIdeasMovedCard(
                              stageCounts: summary.ideaStageCounts,
                              title:
                                  filter.mode == AnalyticsFilterMode.monthly
                                      ? 'Your ideas this month'
                                      : 'Your ideas in this window',
                            ),
                          ],
                          const SizedBox(height: 14),
                          Card(
                            margin: EdgeInsets.zero,
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Daily Consistency Trend',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    describeDailyTrend(
                                      summary.dailyCompletionRates,
                                    ),
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall?.copyWith(
                                      color: palette.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  ExcludeSemantics(
                                    child: DailyTrendChart(
                                      dailyRates: summary.dailyCompletionRates,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Card(
                            margin: EdgeInsets.zero,
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Day-of-Week Rhythm',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    describeWeekdayRhythm(
                                      summary.weekdayCompletionRates,
                                      summary.bestWeekday,
                                    ),
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall?.copyWith(
                                      color: palette.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  ExcludeSemantics(
                                    child: WeekdayRhythmChart(
                                      weekdayRates:
                                          summary.weekdayCompletionRates,
                                      bestWeekday: summary.bestWeekday,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (summary.habitStats.isNotEmpty) ...[
                            const SizedBox(height: 18),
                            Text(
                              'HABIT BREAKDOWN',
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                            const SizedBox(height: 10),
                            for (final stat in summary.habitStats)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: AnalyticsHabitBreakdownCard(stat: stat),
                              ),
                          ],
                        ],
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openMonthYearPicker(
    BuildContext context,
    AnalyticsFilterState filter,
    AnalyticsFilterNotifier notifier,
  ) async {
    final chosen = await showMonthYearPickerDialog(
      context,
      selectedYear: filter.year,
      selectedMonth: filter.month,
    );
    if (chosen == null) return;
    notifier.setMonthYear(chosen.year, chosen.month);
  }

  Future<void> _openDateRangePicker(
    BuildContext context,
    AnalyticsFilterState filter,
    AnalyticsFilterNotifier notifier,
  ) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020, 1, 1),
      lastDate: today,
      initialDateRange: DateTimeRange(
        start: filter.customStart,
        end: filter.customEnd.isAfter(today) ? today : filter.customEnd,
      ),
    );
    if (picked == null) return;
    notifier.setCustomRange(picked.start, picked.end);
  }
}
