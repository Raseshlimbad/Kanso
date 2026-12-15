import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/router/kanso_routes.dart';
import '../../../core/theme/kanso_colors.dart';
import '../../habits/domain/habit.dart';
import '../../habits/presentation/widgets/habit_icons.dart';
import '../domain/analytics_summary.dart';
import 'analytics_controller.dart';
import 'widgets/analytics_charts.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  static const _monthShortNames = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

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
                SegmentedButton<AnalyticsFilterMode>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(
                      value: AnalyticsFilterMode.monthly,
                      label: Text('Monthly Analysis'),
                      icon: Icon(Icons.calendar_month_rounded, size: 17),
                    ),
                    ButtonSegment(
                      value: AnalyticsFilterMode.custom,
                      label: Text('Custom Range'),
                      icon: Icon(Icons.date_range_rounded, size: 17),
                    ),
                  ],
                  selected: {filter.mode},
                  onSelectionChanged: (selection) {
                    filterNotifier.setMode(selection.first);
                  },
                ),
                const SizedBox(height: 12),
                if (filter.mode == AnalyticsFilterMode.monthly)
                  _MonthlyPickerBar(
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
                  _CustomRangeBar(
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

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _HeroSummaryCard(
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
                          if (summary.topMoodInsight != null ||
                              summary.bestWeekday != null) ...[
                            const SizedBox(height: 14),
                            _SmartInsightBanner(
                              summary: summary,
                              bestWeekdayName:
                                  summary.bestWeekday != null
                                      ? _weekdayNames[summary.bestWeekday!]!
                                      : null,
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
                                  const SizedBox(height: 12),
                                  DailyTrendChart(
                                    dailyRates: summary.dailyCompletionRates,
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
                                  const SizedBox(height: 12),
                                  WeekdayRhythmChart(
                                    weekdayRates:
                                        summary.weekdayCompletionRates,
                                    bestWeekday: summary.bestWeekday,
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
                                child: _HabitBreakdownCard(stat: stat),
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
    final now = DateTime.now();
    var pickedYear = filter.year;

    final chosen = await showDialog<DateTime>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final palette = context.kanso;
            final accent = palette.resolveAccent(KansoColors.powderSky);
            return AlertDialog(
              title: Row(
                children: [
                  IconButton(
                    onPressed: () => setDialogState(() => pickedYear--),
                    icon: const Icon(Icons.chevron_left_rounded),
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        '$pickedYear',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed:
                        pickedYear >= now.year
                            ? null
                            : () => setDialogState(() => pickedYear++),
                    icon: const Icon(Icons.chevron_right_rounded),
                  ),
                ],
              ),
              content: SizedBox(
                width: 280,
                child: GridView.builder(
                  shrinkWrap: true,
                  itemCount: 12,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 2.1,
                  ),
                  itemBuilder: (context, index) {
                    final month = index + 1;
                    final isFuture =
                        pickedYear > now.year ||
                        (pickedYear == now.year && month > now.month);
                    final isSelected =
                        pickedYear == filter.year && month == filter.month;

                    return InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap:
                          isFuture
                              ? null
                              : () => Navigator.of(
                                dialogContext,
                              ).pop(DateTime(pickedYear, month, 1)),
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color:
                              isSelected
                                  ? accent.withValues(alpha: 0.18)
                                  : palette.bgSubtle,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSelected ? accent : palette.borderHairline,
                          ),
                        ),
                        child: Text(
                          _monthShortNames[index],
                          style: TextStyle(
                            fontWeight:
                                isSelected ? FontWeight.w700 : FontWeight.w500,
                            color:
                                isFuture
                                    ? palette.textMuted
                                    : (isSelected
                                        ? accent
                                        : palette.textPrimary),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            );
          },
        );
      },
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

class _MonthlyPickerBar extends StatelessWidget {
  const _MonthlyPickerBar({
    required this.year,
    required this.month,
    required this.onShiftMonth,
    required this.onTapPicker,
  });

  final int year;
  final int month;
  final ValueChanged<int> onShiftMonth;
  final VoidCallback onTapPicker;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final now = DateTime.now();
    final isCurrentMonth = year == now.year && month >= now.month;
    final label = DateFormat('MMMM yyyy').format(DateTime(year, month, 1));

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          children: [
            IconButton(
              tooltip: 'Previous month',
              onPressed: () => onShiftMonth(-1),
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: onTapPicker,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        label,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 20,
                        color: palette.textSecondary,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            IconButton(
              tooltip: 'Next month',
              onPressed: isCurrentMonth ? null : () => onShiftMonth(1),
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ],
        ),
      ),
    );
  }
}

class _CustomRangeBar extends StatelessWidget {
  const _CustomRangeBar({
    required this.filter,
    required this.onSelectPreset,
    required this.onSelectYtd,
    required this.onOpenRangePicker,
  });

  final AnalyticsFilterState filter;
  final void Function(int days, String label) onSelectPreset;
  final VoidCallback onSelectYtd;
  final VoidCallback onOpenRangePicker;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final accent = palette.resolveAccent(KansoColors.powderSky);
    final rangeLabel =
        '${DateFormat('MMM d, y').format(filter.customStart)} – ${DateFormat('MMM d, y').format(filter.customEnd)}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final preset in const [
                (7, '7D'),
                (14, '14D'),
                (30, '30D'),
                (90, '90D'),
              ])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(preset.$2),
                    selected: filter.activePreset == preset.$2,
                    onSelected: (_) => onSelectPreset(preset.$1, preset.$2),
                  ),
                ),
              ChoiceChip(
                label: const Text('YTD'),
                selected: filter.activePreset == 'YTD',
                onSelected: (_) => onSelectYtd(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Card(
          margin: EdgeInsets.zero,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: onOpenRangePicker,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Icon(Icons.date_range_rounded, size: 18, color: accent),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      rangeLabel,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    'Change',
                    style: TextStyle(
                      fontSize: 12,
                      color: accent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _HeroSummaryCard extends StatelessWidget {
  const _HeroSummaryCard({
    required this.summary,
    required this.bestWeekdayName,
  });

  final DateRangeAnalytics summary;
  final String bestWeekdayName;

  @override
  Widget build(BuildContext context) {
    final moodText =
        summary.averageMoodScore == null
            ? '–'
            : '${summary.averageMoodScore!.toStringAsFixed(1)} / 5';

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            ConsistencyRing(rate: summary.overallCompletionRate),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                children: [
                  Row(
                    children: [
                      _KpiMiniTile(
                        label: 'Avg Mood',
                        value: moodText,
                        rawAccent: KansoColors.powderSky,
                      ),
                      const SizedBox(width: 8),
                      _KpiMiniTile(
                        label: 'Best Day',
                        value:
                            bestWeekdayName.length > 3
                                ? bestWeekdayName.substring(0, 3)
                                : bestWeekdayName,
                        rawAccent: KansoColors.buttercream,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _KpiMiniTile(
                        label: 'Journals',
                        value: '${summary.journalEntriesCount}',
                        rawAccent: KansoColors.softLavender,
                      ),
                      const SizedBox(width: 8),
                      _KpiMiniTile(
                        label: 'Ideas',
                        value: '${summary.ideasCapturedCount}',
                        rawAccent: KansoColors.warmPeach,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _KpiMiniTile extends StatelessWidget {
  const _KpiMiniTile({
    required this.label,
    required this.value,
    required this.rawAccent,
  });

  final String label;
  final String value;
  final Color rawAccent;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final accent = palette.resolveAccent(rawAccent);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: palette.bgSubtle,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: accent,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(fontSize: 11, color: palette.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _SmartInsightBanner extends StatelessWidget {
  const _SmartInsightBanner({
    required this.summary,
    required this.bestWeekdayName,
  });

  final DateRangeAnalytics summary;
  final String? bestWeekdayName;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final accent = palette.resolveAccent(KansoColors.softLavender);
    final moodInsight = summary.topMoodInsight;
    final String message;

    if (moodInsight != null && moodInsight.moodDelta > 0.2) {
      message =
          'On days you complete ${moodInsight.habitName}, your average mood is '
          '${moodInsight.avgMoodWhenDone.toStringAsFixed(1)}/5 vs. '
          '${moodInsight.avgMoodWhenMissed.toStringAsFixed(1)}/5 when skipped.';
    } else if (bestWeekdayName != null) {
      final rate =
          ((summary.weekdayCompletionRates[summary.bestWeekday!] ?? 0) * 100)
              .round();
      message =
          'Your strongest rhythm is on $bestWeekdayName ($rate% average habit completion across ${summary.totalDays} days).';
    } else {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color:
            palette.isMonochrome
                ? palette.bgCard
                : accent.withValues(alpha: palette.isDark ? 0.12 : 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color:
              palette.isMonochrome
                  ? palette.borderHairline
                  : accent.withValues(alpha: 0.30),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.auto_awesome_rounded, size: 18, color: accent),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 13,
                height: 1.4,
                color: palette.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HabitBreakdownCard extends StatelessWidget {
  const _HabitBreakdownCard({required this.stat});

  final HabitRangeStats stat;

  String _fmt(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final habit = stat.habit;
    final accent = palette.resolveAccent(parseHexColor(habit.colorHex));
    final percent = (stat.completionRate * 100).round();
    final isNumeric = habit.parameterType != HabitParameterType.boolean;
    final unitSuffix = habit.unit.isEmpty ? '' : ' ${habit.unit}';

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(habitIconFor(habit.iconName), size: 18, color: accent),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    habit.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                Text(
                  '$percent%',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: accent,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: stat.completionRate.clamp(0.0, 1.0),
                minHeight: 7,
                backgroundColor: palette.bgSubtle,
                valueColor: AlwaysStoppedAnimation<Color>(accent),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 4,
              children: [
                Text(
                  '${stat.completedDays}/${stat.totalDaysInRange} days',
                  style: TextStyle(fontSize: 12, color: palette.textSecondary),
                ),
                Text(
                  'Best streak: ${stat.longestStreakInRange}d',
                  style: TextStyle(fontSize: 12, color: palette.textSecondary),
                ),
                if (isNumeric && stat.totalLoggedValue > 0)
                  Text(
                    'Total: ${_fmt(stat.totalLoggedValue)}$unitSuffix · Avg: ${_fmt(stat.averageLoggedValue)}$unitSuffix',
                    style: TextStyle(fontSize: 12, color: accent),
                  ),
                if (stat.notesCount > 0)
                  Text(
                    '${stat.notesCount} ${stat.notesCount == 1 ? 'note' : 'notes'}',
                    style: TextStyle(
                      fontSize: 12,
                      color: palette.textSecondary,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
