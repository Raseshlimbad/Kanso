import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/kanso_providers.dart';
import '../../../../core/utils/date_key.dart';
import '../../domain/journal_entry.dart';

class JournalViewState {
  const JournalViewState({
    required this.selectedDateKey,
    required this.snapshot,
    required this.recentEntries,
  });

  final String selectedDateKey;
  final DailyJournalSnapshot snapshot;
  final List<JournalEntry> recentEntries;
}

final selectedJournalDateProvider = StateProvider<String>(
  (ref) => DateKey.today(),
);

final journalControllerProvider =
    AsyncNotifierProvider<JournalController, JournalViewState>(
      JournalController.new,
    );

class JournalController extends AsyncNotifier<JournalViewState> {
  @override
  Future<JournalViewState> build() async {
    final dateKey = ref.watch(selectedJournalDateProvider);
    return _load(dateKey);
  }

  Future<JournalViewState> _load(String dateKey) async {
    final repo = ref.read(journalRepositoryProvider);
    final snapshot = await repo.getDailySnapshot(dateKey);
    final todayKey = DateKey.today();
    final recentEntries = await repo.getEntriesInRange('2020-01-01', todayKey);

    return JournalViewState(
      selectedDateKey: dateKey,
      snapshot: snapshot,
      recentEntries: recentEntries,
    );
  }

  Future<void> refresh() async {
    final dateKey = ref.read(selectedJournalDateProvider);
    state = AsyncValue.data(await _load(dateKey));
  }

  Future<void> saveEntry({
    required String dateKey,
    int? moodScore,
    String? title,
    String? bodyMarkdown,
    bool? showHabitsSnapshot,
    bool? showIdeasSnapshot,
  }) async {
    final repo = ref.read(journalRepositoryProvider);
    await repo.upsertEntry(
      dateKey: dateKey,
      moodScore: moodScore,
      title: title,
      bodyMarkdown: bodyMarkdown,
      showHabitsSnapshot: showHabitsSnapshot,
      showIdeasSnapshot: showIdeasSnapshot,
    );
    await refresh();
  }

  Future<void> deleteEntry(String dateKey) async {
    final repo = ref.read(journalRepositoryProvider);
    await repo.deleteEntry(dateKey);
    await refresh();
  }
}
