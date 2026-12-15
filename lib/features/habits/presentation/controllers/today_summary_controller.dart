import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/kanso_providers.dart';

/// Whether the Summary section on the Today screen is open. Closed by
/// default; the choice is saved so the screen remembers it.
final todaySummaryExpandedProvider =
    NotifierProvider<TodaySummaryController, bool>(TodaySummaryController.new);

class TodaySummaryController extends Notifier<bool> {
  static const String prefKey = 'today_summary_expanded';

  @override
  bool build() {
    unawaited(_load());
    return false;
  }

  Future<void> _load() async {
    try {
      final prefs = await ref.read(preferencesRepositoryProvider).getAll();
      state = prefs[prefKey] == 'true';
    } catch (_) {
      // No database in widget tests: stay closed.
    }
  }

  Future<void> toggle() async {
    state = !state;
    try {
      await ref
          .read(preferencesRepositoryProvider)
          .setValue(prefKey, state.toString());
    } catch (_) {
      // No database in widget tests: keep the in-memory value only.
    }
  }
}
