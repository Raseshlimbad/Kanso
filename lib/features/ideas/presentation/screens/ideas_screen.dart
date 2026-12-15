import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/feel/kanso_feel.dart';
import '../../../../core/router/kanso_routes.dart';
import '../../../../core/theme/kanso_colors.dart';
import '../../../../core/theme/kanso_tokens.dart';
import '../../../../core/ui/kanso_ui.dart';
import '../../domain/idea_card.dart';
import '../controllers/ideas_controller.dart';
import '../widgets/idea_actions.dart';
import '../widgets/idea_cards_sliver.dart';
import '../widgets/idea_dump_sheet.dart';
import '../widgets/idea_platform_header.dart';
import '../widgets/idea_platform_tabs.dart';
import '../widgets/idea_tickets_sliver.dart';

/// The ideas platform: every idea is a ticket that waits (seed), grows
/// (sprout) or blooms. Tap a ticket to think it through.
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

  void _clearFilters() {
    _searchController.clear();
    ref.read(ideaSearchQueryProvider.notifier).state = '';
    ref.read(selectedIdeaTagProvider.notifier).state = null;
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final asyncState = ref.watch(ideasControllerProvider);
    final searchQuery = ref.watch(ideaSearchQueryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ideas'),
        actions: [
          IconButton(
            tooltip: 'Thinking time',
            icon: const Icon(Icons.self_improvement_rounded),
            onPressed: () => context.push(KansoRoutes.thinking),
          ),
          Padding(
            padding: const EdgeInsets.only(right: KansoSpace.sm),
            child: IconButton(
              tooltip: 'Dump an idea',
              style: IconButton.styleFrom(
                backgroundColor: palette.isInk ? palette.seal : palette.primary,
                foregroundColor:
                    palette.isInk
                        ? palette.inkOnAccent(palette.seal)
                        : palette.onPrimary,
              ),
              icon: const Icon(Icons.add_rounded),
              onPressed: () => unawaited(showIdeaDumpSheet(context)),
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
                  padding: const EdgeInsets.all(KansoSpace.lg),
                  child: Text('Could not load ideas: $error'),
                ),
              ),
          data: (viewState) {
            if (viewState.allIdeas.isEmpty) {
              return KansoEmptyState(
                icon: Icons.confirmation_number_outlined,
                title: 'Capture thoughts before they fade',
                message:
                    'Dump an idea in a few seconds. It waits here as a ticket '
                    'until Thinking time helps it grow.',
                actionLabel: 'Dump your first idea',
                onAction: () => unawaited(showIdeaDumpSheet(context)),
              );
            }

            final pinned = viewState.pinnedIdeas;
            final others = viewState.unpinnedIdeas;
            final numbers = viewState.ticketNumbers;
            void openThinking(IdeaCard card) =>
                context.push(KansoRoutes.thinkingFor(card.id));
            void openActions(IdeaCard card) =>
                unawaited(showIdeaQuickActions(context, ref, card));

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: KansoSpace.xs,
                      ),
                      child: IdeaPlatformTabs(
                        selected: viewState.stageFilter,
                        counts: viewState.stageCounts,
                        onSelect: (stage) {
                          unawaited(
                            ref
                                .read(kansoFeelProvider.notifier)
                                .play(KansoSound.paper),
                          );
                          ref.read(ideaStageFilterProvider.notifier).state =
                              stage;
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        KansoSpace.md,
                        KansoSpace.xs,
                        KansoSpace.md,
                        KansoSpace.xs,
                      ),
                      child: _SearchField(
                        controller: _searchController,
                        query: searchQuery,
                        onChanged:
                            (value) =>
                                ref
                                    .read(ideaSearchQueryProvider.notifier)
                                    .state = value,
                        onClear: () {
                          _searchController.clear();
                          ref.read(ideaSearchQueryProvider.notifier).state = '';
                        },
                      ),
                    ),
                    if (viewState.allTags.isNotEmpty)
                      _TagChips(
                        tags: viewState.allTags,
                        selected: viewState.selectedTag,
                        onSelect:
                            (tag) =>
                                ref
                                    .read(selectedIdeaTagProvider.notifier)
                                    .state = tag,
                      ),
                    Expanded(
                      child: CustomScrollView(
                        slivers: [
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(
                                KansoSpace.md,
                                KansoSpace.xs,
                                KansoSpace.md,
                                KansoSpace.xs,
                              ),
                              child: IdeaPlatformHeader(
                                counts: viewState.stageCounts,
                              ),
                            ),
                          ),
                          if (viewState.platformIdeas.isEmpty)
                            SliverFillRemaining(
                              hasScrollBody: false,
                              child:
                                  viewState.hasActiveFilters
                                      ? KansoEmptyState(
                                        icon: Icons.search_off_rounded,
                                        title: 'No matching ideas',
                                        actionLabel: 'Clear filters',
                                        actionIcon: Icons.restart_alt_rounded,
                                        onAction: _clearFilters,
                                      )
                                      : _EmptyTab(stage: viewState.stageFilter),
                            )
                          else ...[
                            if (pinned.isNotEmpty) ...[
                              const IdeaSectionHeaderSliver(label: 'Pinned'),
                              IdeaTicketsSliver(
                                cards: pinned,
                                numbers: numbers,
                                onTapCard: openThinking,
                                onMoreCard: openActions,
                              ),
                            ],
                            if (others.isNotEmpty) ...[
                              if (pinned.isNotEmpty)
                                const IdeaSectionHeaderSliver(label: 'Others'),
                              if (pinned.isEmpty)
                                const SliverToBoxAdapter(
                                  child: SizedBox(height: KansoSpace.xs),
                                ),
                              IdeaTicketsSliver(
                                cards: others,
                                numbers: numbers,
                                onTapCard: openThinking,
                                onMoreCard: openActions,
                              ),
                            ],
                            const SliverToBoxAdapter(
                              child: SizedBox(height: 112),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.query,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final String query;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final border = OutlineInputBorder(
      borderRadius: KansoRadius.lgAll,
      borderSide: BorderSide(color: palette.borderHairline),
    );
    return TextField(
      controller: controller,
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: 'Search ideas, thoughts, or tags…',
        prefixIcon: const Icon(Icons.search_rounded, size: KansoIconSize.md),
        suffixIcon:
            query.isEmpty
                ? null
                : IconButton(
                  tooltip: 'Clear search',
                  icon: const Icon(Icons.close_rounded, size: KansoIconSize.sm),
                  onPressed: onClear,
                ),
        isDense: true,
        filled: true,
        fillColor: palette.bgCard,
        border: border,
        enabledBorder: border,
      ),
    );
  }
}

class _TagChips extends StatelessWidget {
  const _TagChips({
    required this.tags,
    required this.selected,
    required this.onSelect,
  });

  final List<String> tags;
  final String? selected;
  final ValueChanged<String?> onSelect;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: KansoSpace.md),
        children: [
          Padding(
            padding: const EdgeInsets.only(right: KansoSpace.xs),
            child: ChoiceChip(
              label: const Text('All tags'),
              selected: selected == null,
              onSelected: (_) => onSelect(null),
            ),
          ),
          for (final tag in tags)
            Padding(
              padding: const EdgeInsets.only(right: KansoSpace.xs),
              child: ChoiceChip(
                label: Text('#$tag'),
                selected: selected == tag,
                onSelected: (_) => onSelect(selected == tag ? null : tag),
              ),
            ),
        ],
      ),
    );
  }
}

class _EmptyTab extends StatelessWidget {
  const _EmptyTab({required this.stage});

  final IdeaStage? stage;

  @override
  Widget build(BuildContext context) {
    final (title, message) = switch (stage) {
      IdeaStage.seed => (
        'No seeds waiting',
        'Dump an idea whenever one comes. It waits here for Thinking time.',
      ),
      IdeaStage.sprout => (
        'Nothing growing yet',
        'In Thinking time, punch a seed forward once it has a next step.',
      ),
      IdeaStage.bloom => (
        'No blooms yet',
        'An idea blooms when it becomes a ritual, a journal entry, or is done.',
      ),
      _ => ('No ideas here', 'Ideas you let go are kept out of this list.'),
    };
    return KansoEmptyState(
      icon: Icons.confirmation_number_outlined,
      title: title,
      message: message,
    );
  }
}
