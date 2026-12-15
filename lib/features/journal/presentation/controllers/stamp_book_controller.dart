import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/kanso_providers.dart';
import '../../../../core/utils/date_key.dart';
import '../../domain/stamp_book.dart';

/// First day of the month the stamp book shows. Starts on this month.
final stampBookMonthProvider = StateProvider.autoDispose<DateTime>((ref) {
  final now = DateTime.now();
  return DateTime(now.year, now.month);
});

/// Day picked in the stamp book grid (its date key), or null.
final stampBookSelectedDayProvider = StateProvider.autoDispose<String?>(
  (ref) => null,
);

/// The stamp book for the month in [stampBookMonthProvider].
final stampBookProvider = FutureProvider.autoDispose<StampBookMonth>((
  ref,
) async {
  final month = ref.watch(stampBookMonthProvider);
  final first = DateTime(month.year, month.month);
  final last = DateTime(month.year, month.month + 1, 0);
  final entries = await ref
      .read(journalRepositoryProvider)
      .getEntriesInRange(DateKey.fromDate(first), DateKey.fromDate(last));
  return buildStampBook(
    year: month.year,
    month: month.month,
    entries: entries,
    todayKey: DateKey.today(),
  );
});
