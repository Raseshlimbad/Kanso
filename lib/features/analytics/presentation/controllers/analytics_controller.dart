import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/kanso_providers.dart';
import '../../domain/analytics_summary.dart';
import '../../../../core/utils/date_key.dart';

enum AnalyticsFilterMode { monthly, custom }

class AnalyticsFilterState {
  const AnalyticsFilterState({
    required this.mode,
    required this.year,
    required this.month,
    required this.customStart,
    required this.customEnd,
    this.activePreset = '30D',
  });

  final AnalyticsFilterMode mode;
  final int year;
  final int month;
  final DateTime customStart;
  final DateTime customEnd;
  final String? activePreset;

  factory AnalyticsFilterState.initial() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return AnalyticsFilterState(
      mode: AnalyticsFilterMode.monthly,
      year: today.year,
      month: today.month,
      customStart: DateKey.addDays(today, -29),
      customEnd: today,
      activePreset: '30D',
    );
  }

  AnalyticsFilterState copyWith({
    AnalyticsFilterMode? mode,
    int? year,
    int? month,
    DateTime? customStart,
    DateTime? customEnd,
    String? activePreset,
    bool clearPreset = false,
  }) {
    return AnalyticsFilterState(
      mode: mode ?? this.mode,
      year: year ?? this.year,
      month: month ?? this.month,
      customStart: customStart ?? this.customStart,
      customEnd: customEnd ?? this.customEnd,
      activePreset: clearPreset ? null : (activePreset ?? this.activePreset),
    );
  }
}

class AnalyticsFilterNotifier extends StateNotifier<AnalyticsFilterState> {
  AnalyticsFilterNotifier() : super(AnalyticsFilterState.initial());

  void setMode(AnalyticsFilterMode mode) {
    state = state.copyWith(mode: mode);
  }

  void shiftMonth(int delta) {
    final next = DateTime(state.year, state.month + delta, 1);
    state = state.copyWith(
      mode: AnalyticsFilterMode.monthly,
      year: next.year,
      month: next.month,
    );
  }

  void setMonthYear(int year, int month) {
    state = state.copyWith(
      mode: AnalyticsFilterMode.monthly,
      year: year,
      month: month,
    );
  }

  void applyPresetDays(int days, String label) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    state = state.copyWith(
      mode: AnalyticsFilterMode.custom,
      customStart: DateKey.addDays(today, 1 - days),
      customEnd: today,
      activePreset: label,
    );
  }

  void applyThisYear() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    state = state.copyWith(
      mode: AnalyticsFilterMode.custom,
      customStart: DateTime(today.year, 1, 1),
      customEnd: today,
      activePreset: 'YTD',
    );
  }

  void setCustomRange(DateTime start, DateTime end) {
    state = state.copyWith(
      mode: AnalyticsFilterMode.custom,
      customStart: DateTime(start.year, start.month, start.day),
      customEnd: DateTime(end.year, end.month, end.day),
      clearPreset: true,
    );
  }
}

final analyticsFilterProvider =
    StateNotifierProvider<AnalyticsFilterNotifier, AnalyticsFilterState>(
      (ref) => AnalyticsFilterNotifier(),
    );

final analyticsControllerProvider =
    AsyncNotifierProvider<AnalyticsController, DateRangeAnalytics>(
      AnalyticsController.new,
    );

class AnalyticsController extends AsyncNotifier<DateRangeAnalytics> {
  @override
  Future<DateRangeAnalytics> build() async {
    final filter = ref.watch(analyticsFilterProvider);
    final repo = ref.read(analyticsRepositoryProvider);

    if (filter.mode == AnalyticsFilterMode.monthly) {
      return repo.getMonthlyAnalytics(year: filter.year, month: filter.month);
    }

    return repo.getRangeAnalytics(
      start: filter.customStart,
      end: filter.customEnd,
    );
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
  }
}

/// The window just before the one on screen, for "+9 since November".
class PreviousAnalytics {
  const PreviousAnalytics({required this.summary, required this.label});

  final DateRangeAnalytics summary;

  /// "November", or "the 30 days before" for a custom range.
  final String label;
}

/// Analytics for the window before the current filter.
final previousAnalyticsProvider = FutureProvider.autoDispose<PreviousAnalytics>(
  (ref) async {
    final filter = ref.watch(analyticsFilterProvider);
    final repo = ref.read(analyticsRepositoryProvider);
    if (filter.mode == AnalyticsFilterMode.monthly) {
      final prev = DateTime(filter.year, filter.month - 1);
      final summary = await repo.getMonthlyAnalytics(
        year: prev.year,
        month: prev.month,
      );
      return PreviousAnalytics(
        summary: summary,
        label: monthNames[prev.month - 1],
      );
    }
    final days =
        DateKey.rangeInclusive(filter.customStart, filter.customEnd).length;
    final end = DateKey.addDays(filter.customStart, -1);
    final start = DateKey.addDays(end, 1 - days);
    final summary = await repo.getRangeAnalytics(start: start, end: end);
    return PreviousAnalytics(
      summary: summary,
      label: 'the $days ${days == 1 ? 'day' : 'days'} before',
    );
  },
);

/// English month names, January first.
const List<String> monthNames = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];
