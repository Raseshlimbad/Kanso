import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/kanso_providers.dart';
import '../../../../core/utils/date_key.dart';
import '../../domain/idea_card.dart';
import '../../domain/idea_platform.dart';

class IdeasViewState {
  const IdeasViewState({
    required this.allIdeas,
    required this.filteredIdeas,
    required this.allTags,
    required this.searchQuery,
    required this.selectedTag,
    this.stageFilter = IdeaStage.seed,
  });

  final List<IdeaCard> allIdeas;
  final List<IdeaCard> filteredIdeas;
  final List<String> allTags;
  final String searchQuery;
  final String? selectedTag;

  /// The platform tab: a stage, or null for All.
  final IdeaStage? stageFilter;

  Map<String, int> get ticketNumbers => ideaTicketNumbers(allIdeas);
  Map<IdeaStage, int> get stageCounts => ideaStageCounts(allIdeas);

  /// Ideas on the current tab, after search and tag filters.
  List<IdeaCard> get platformIdeas => ideasForStage(filteredIdeas, stageFilter);

  List<IdeaCard> get pinnedIdeas =>
      platformIdeas.where((c) => c.isPinned).toList();

  List<IdeaCard> get unpinnedIdeas =>
      platformIdeas.where((c) => !c.isPinned).toList();

  IdeaCard? byId(String id) {
    for (final idea in allIdeas) {
      if (idea.id == id) return idea;
    }
    return null;
  }

  bool get hasActiveFilters =>
      searchQuery.trim().isNotEmpty ||
      (selectedTag != null && selectedTag!.isNotEmpty);
}

final ideaSearchQueryProvider = StateProvider<String>((ref) => '');
final selectedIdeaTagProvider = StateProvider<String?>((ref) => null);
final ideaGridViewProvider = StateProvider<bool>((ref) => false);

/// The platform tab. Starts on Waiting (seeds); null means All.
final ideaStageFilterProvider = StateProvider<IdeaStage?>(
  (ref) => IdeaStage.seed,
);

final ideasControllerProvider =
    AsyncNotifierProvider<IdeasController, IdeasViewState>(IdeasController.new);

class IdeasController extends AsyncNotifier<IdeasViewState> {
  @override
  Future<IdeasViewState> build() async {
    final query = ref.watch(ideaSearchQueryProvider);
    final tag = ref.watch(selectedIdeaTagProvider);
    final stage = ref.watch(ideaStageFilterProvider);
    return _load(searchQuery: query, selectedTag: tag, stage: stage);
  }

  Future<IdeasViewState> _load({
    required String searchQuery,
    required String? selectedTag,
    required IdeaStage? stage,
  }) async {
    final repo = ref.read(ideaRepositoryProvider);
    final allIdeas = await repo.getIdeas();
    final filtered = await repo.getIdeas(
      searchQuery: searchQuery,
      tag: selectedTag,
    );

    final tagSet = <String>{};
    for (final idea in allIdeas) {
      for (final t in idea.tags) {
        if (t.trim().isNotEmpty) {
          tagSet.add(t.trim());
        }
      }
    }
    final sortedTags = tagSet.toList()..sort();

    return IdeasViewState(
      allIdeas: allIdeas,
      filteredIdeas: filtered,
      allTags: sortedTags,
      searchQuery: searchQuery,
      selectedTag: selectedTag,
      stageFilter: stage,
    );
  }

  Future<void> refresh() async {
    final query = ref.read(ideaSearchQueryProvider);
    final tag = ref.read(selectedIdeaTagProvider);
    final stage = ref.read(ideaStageFilterProvider);
    state = AsyncValue.data(
      await _load(searchQuery: query, selectedTag: tag, stage: stage),
    );
  }

  Future<IdeaCard> createIdea({
    required String title,
    required String content,
    required String colorHex,
    required List<String> tags,
    required bool isPinned,
    IdeaHeadspace headspace = IdeaHeadspace.none,
    String? createdDate,
  }) async {
    final repo = ref.read(ideaRepositoryProvider);
    final created = await repo.createIdea(
      title: title,
      content: content,
      colorHex: colorHex,
      tags: tags,
      isPinned: isPinned,
      headspace: headspace,
      createdDate: createdDate,
    );
    await refresh();
    return created;
  }

  Future<void> updateIdea(IdeaCard card) async {
    final repo = ref.read(ideaRepositoryProvider);
    await repo.updateIdea(card);
    await refresh();
  }

  Future<void> togglePin(IdeaCard card) async {
    final repo = ref.read(ideaRepositoryProvider);
    await repo.togglePin(card.id, isPinned: !card.isPinned);
    await refresh();
  }

  Future<void> deleteIdea(String id) async {
    final repo = ref.read(ideaRepositoryProvider);
    await repo.deleteIdea(id);
    await refresh();
  }

  /// Restores a deleted card (used by the Undo delete SnackBar).
  Future<void> restoreIdea(IdeaCard card) async {
    final repo = ref.read(ideaRepositoryProvider);
    await repo.insertIdea(card);
    await refresh();
  }

  /// Moves a ticket one stage on (Seed → Sprout → Bloom). Returns the
  /// updated card, or null when it was already at the end.
  Future<IdeaCard?> punchForward(IdeaCard card) async {
    final next = card.stage.next;
    if (next == null) return null;
    return _save(card.copyWith(stage: next));
  }

  /// Sets the stage directly, with an optional [outcome] ("Became a ritual").
  Future<IdeaCard> setStage(IdeaCard card, IdeaStage stage, {String? outcome}) {
    return _save(card.copyWith(stage: stage, outcome: outcome));
  }

  /// Saves the Thinking time answers and links.
  Future<IdeaCard> saveThinking(
    IdeaCard card, {
    String? whyItMatters,
    String? nextStep,
    String? whatCouldStop,
    List<String>? linkedIdeaIds,
  }) {
    return _save(
      card.copyWith(
        whyItMatters: whyItMatters,
        nextStep: nextStep,
        whatCouldStop: whatCouldStop,
        linkedIdeaIds: linkedIdeaIds,
      ),
    );
  }

  /// Adds the idea to today's journal entry and marks it bloomed.
  Future<IdeaCard> journalIdea(IdeaCard card, {required int number}) async {
    final journal = ref.read(journalRepositoryProvider);
    final today = DateKey.today();
    final existing = await journal.getEntryForDate(today);
    final block = ideaJournalBlock(card, number: number);
    final body = existing?.bodyMarkdown.trim() ?? '';
    await journal.upsertEntry(
      dateKey: today,
      bodyMarkdown: body.isEmpty ? block : '$body\n\n$block',
    );
    return setStage(card, IdeaStage.bloom, outcome: 'Written in the journal');
  }

  Future<IdeaCard> _save(IdeaCard card) async {
    final updated = await ref.read(ideaRepositoryProvider).updateIdea(card);
    await refresh();
    return updated;
  }
}
