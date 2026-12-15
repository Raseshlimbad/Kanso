import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/kanso_providers.dart';

/// Whether the Day Snapshot card on the Journal screen is open. Closed by
/// default; the choice is saved so the screen remembers it.
final journalSnapshotExpandedProvider =
    NotifierProvider<JournalSnapshotController, bool>(
      JournalSnapshotController.new,
    );

class JournalSnapshotController extends Notifier<bool> {
  static const String prefKey = 'journal_snapshot_expanded';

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
