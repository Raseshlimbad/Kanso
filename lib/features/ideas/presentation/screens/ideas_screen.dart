import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/kanso_colors.dart';
import '../controllers/ideas_controller.dart';
import '../../../../core/ui/kanso_ui.dart';
import '../widgets/idea_actions.dart';
import '../widgets/idea_cards_sliver.dart';

class IdeasScreen extends ConsumerStatefulWidget {
  const IdeasScreen({super.key});

  @override
  ConsumerState<IdeasScreen> createState() => _IdeasScreenState();
}

class _IdeasScreenState extends ConsumerState<IdeasScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: ref.read(ideaSearchQueryProvider),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final asyncState = ref.watch(ideasControllerProvider);
    final isGridView = ref.watch(ideaGridViewProvider);
    final searchQuery = ref.watch(ideaSearchQueryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('ideas.'),
        actions: [
          IconButton(
            tooltip: isGridView ? 'Switch to list view' : 'Switch to grid view',
            icon: Icon(
              isGridView ? Icons.view_agenda_outlined : Icons.grid_view_rounded,
            ),
            onPressed: () {
              ref.read(ideaGridViewProvider.notifier).state = !isGridView;
            },
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton(
              tooltip: 'Quick Idea',
              style: IconButton.styleFrom(
                backgroundColor: palette.primary,
                foregroundColor: palette.onPrimary,
              ),
              icon: const Icon(Icons.add_rounded),
              onPressed:
                  () => openCreateIdeaSheet(
                    context,
                    ref,
                    asyncState.valueOrNull?.allTags ?? const [],
                  ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: asyncState.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error:
              (error, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text('Could not load ideas: $error'),
                ),
              ),
          data: (viewState) {
            if (viewState.allIdeas.isEmpty) {
              return KansoEmptyState(
                icon: Icons.lightbulb_rounded,
                title: 'Capture thoughts before they fade',
                message:
                    'Drop quick ideas as cards with tags and pins—every card automatically links into that day’s journal.',
                actionLabel: 'Dump your first idea',
                onAction: () => openCreateIdeaSheet(context, ref, const []),
              );
            }

            final pinned = viewState.pinnedIdeas;
            final others = viewState.unpinnedIdeas;

            // Search and tag chips stay put above the scrolling cards.
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (value) {
                      ref.read(ideaSearchQueryProvider.notifier).state = value;
                    },
                    decoration: InputDecoration(
                      hintText: 'Search ideas, thoughts, or tags…',
                      prefixIcon: const Icon(Icons.search_rounded, size: 20),
                      suffixIcon:
                          searchQuery.isEmpty
                              ? null
                              : IconButton(
                                tooltip: 'Clear search',
                                icon: const Icon(Icons.close_rounded, size: 18),
                                onPressed: () {
                                  _searchController.clear();
                                  ref
                                      .read(ideaSearchQueryProvider.notifier)
                                      .state = '';
                                },
                              ),
                      isDense: true,
                      filled: true,
                      fillColor: palette.bgCard,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: palette.borderHairline),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: palette.borderHairline),
                      ),
                    ),
                  ),
                ),
                if (viewState.allTags.isNotEmpty)
                  SizedBox(
                    height: 44,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: const Text('All'),
                            selected: viewState.selectedTag == null,
                            onSelected: (_) {
                              ref.read(selectedIdeaTagProvider.notifier).state =
                                  null;
                            },
                          ),
                        ),
                        for (final tag in viewState.allTags)
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text('#$tag'),
                              selected: viewState.selectedTag == tag,
                              onSelected: (_) {
                                ref
                                        .read(selectedIdeaTagProvider.notifier)
                                        .state =
                                    viewState.selectedTag == tag ? null : tag;
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                Expanded(
                  child: CustomScrollView(
                    slivers: [
                      if (viewState.filteredIdeas.isEmpty)
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: KansoEmptyState(
                            icon: Icons.search_off_rounded,
                            title: 'No matching ideas',
                            actionLabel: 'Clear filters',
                            actionIcon: Icons.restart_alt_rounded,
                            onAction: () {
                              _searchController.clear();
                              ref.read(ideaSearchQueryProvider.notifier).state =
                                  '';
                              ref.read(selectedIdeaTagProvider.notifier).state =
                                  null;
                            },
                          ),
                        )
                      else ...[
                        if (pinned.isNotEmpty) ...[
                          const IdeaSectionHeaderSliver(label: 'Pinned'),
                          IdeaCardsSliver(
                            cards: pinned,
                            isGridView: isGridView,
                            allTags: viewState.allTags,
                            onTapCard:
                                (card) => openEditIdeaSheet(
                                  context,
                                  ref,
                                  card,
                                  viewState.allTags,
                                ),
                            onLongPressCard:
                                (card) =>
                                    showIdeaQuickActions(context, ref, card),
                          ),
                        ],
                        if (others.isNotEmpty) ...[
                          if (pinned.isNotEmpty)
                            const IdeaSectionHeaderSliver(label: 'Others'),
                          IdeaCardsSliver(
                            cards: others,
                            isGridView: isGridView,
                            allTags: viewState.allTags,
                            onTapCard:
                                (card) => openEditIdeaSheet(
                                  context,
                                  ref,
                                  card,
                                  viewState.allTags,
                                ),
                            onLongPressCard:
                                (card) =>
                                    showIdeaQuickActions(context, ref, card),
                          ),
                        ],
                        const SliverToBoxAdapter(child: SizedBox(height: 112)),
                      ],
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
