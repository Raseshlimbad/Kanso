import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/kanso_providers.dart';
import '../../domain/idea_card.dart';

class IdeasViewState {
  const IdeasViewState({
    required this.allIdeas,
    required this.filteredIdeas,
    required this.allTags,
    required this.searchQuery,
    required this.selectedTag,
  });

  final List<IdeaCard> allIdeas;
  final List<IdeaCard> filteredIdeas;
  final List<String> allTags;
  final String searchQuery;
  final String? selectedTag;

  List<IdeaCard> get pinnedIdeas =>
      filteredIdeas.where((c) => c.isPinned).toList();

  List<IdeaCard> get unpinnedIdeas =>
      filteredIdeas.where((c) => !c.isPinned).toList();

  bool get hasActiveFilters =>
      searchQuery.trim().isNotEmpty ||
      (selectedTag != null && selectedTag!.isNotEmpty);
}

final ideaSearchQueryProvider = StateProvider<String>((ref) => '');
final selectedIdeaTagProvider = StateProvider<String?>((ref) => null);
final ideaGridViewProvider = StateProvider<bool>((ref) => true);

final ideasControllerProvider =
    AsyncNotifierProvider<IdeasController, IdeasViewState>(IdeasController.new);

class IdeasController extends AsyncNotifier<IdeasViewState> {
  @override
  Future<IdeasViewState> build() async {
    final query = ref.watch(ideaSearchQueryProvider);
    final tag = ref.watch(selectedIdeaTagProvider);
    return _load(searchQuery: query, selectedTag: tag);
  }

  Future<IdeasViewState> _load({
    required String searchQuery,
    required String? selectedTag,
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
    );
  }

  Future<void> refresh() async {
    final query = ref.read(ideaSearchQueryProvider);
    final tag = ref.read(selectedIdeaTagProvider);
    state = AsyncValue.data(await _load(searchQuery: query, selectedTag: tag));
  }

  Future<IdeaCard> createIdea({
    required String title,
    required String content,
    required String colorHex,
    required List<String> tags,
    required bool isPinned,
    String? createdDate,
  }) async {
    final repo = ref.read(ideaRepositoryProvider);
    final created = await repo.createIdea(
      title: title,
      content: content,
      colorHex: colorHex,
      tags: tags,
      isPinned: isPinned,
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
    await repo.createIdea(
      title: card.title,
      content: card.content,
      colorHex: card.colorHex,
      tags: card.tags,
      isPinned: card.isPinned,
      createdDate: card.createdDate,
    );
    await refresh();
  }
}
