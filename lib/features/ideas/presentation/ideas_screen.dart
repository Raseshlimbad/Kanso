import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/kanso_colors.dart';
import '../../../core/utils/date_key.dart';
import '../../habits/presentation/habit_icons.dart';
import '../domain/idea_card.dart';
import 'ideas_controller.dart';
import 'widgets/idea_form_sheet.dart';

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
    final asyncState = ref.watch(ideasControllerProvider);
    final isGridView = ref.watch(ideaGridViewProvider);
    final searchQuery = ref.watch(ideaSearchQueryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ideas'),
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
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: KansoColors.warmPeach,
        foregroundColor: KansoColors.bgCanvas,
        onPressed:
            () => _openCreateSheet(asyncState.valueOrNull?.allTags ?? const []),
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Quick Idea',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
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
              return _EmptyIdeasState(
                onCreatePressed: () => _openCreateSheet(const []),
              );
            }

            final pinned = viewState.pinnedIdeas;
            final others = viewState.unpinnedIdeas;

            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (value) {
                        ref.read(ideaSearchQueryProvider.notifier).state =
                            value;
                      },
                      decoration: InputDecoration(
                        hintText: 'Search ideas, thoughts, or tags…',
                        prefixIcon: const Icon(Icons.search_rounded, size: 20),
                        suffixIcon:
                            searchQuery.isEmpty
                                ? null
                                : IconButton(
                                  tooltip: 'Clear search',
                                  icon: const Icon(
                                    Icons.close_rounded,
                                    size: 18,
                                  ),
                                  onPressed: () {
                                    _searchController.clear();
                                    ref
                                        .read(ideaSearchQueryProvider.notifier)
                                        .state = '';
                                  },
                                ),
                        isDense: true,
                        filled: true,
                        fillColor: KansoColors.bgCard,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                            color: KansoColors.borderHairline,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                            color: KansoColors.borderHairline,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (viewState.allTags.isNotEmpty)
                  SliverToBoxAdapter(
                    child: SizedBox(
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
                              selectedColor: KansoColors.warmPeach.withValues(
                                alpha: 0.24,
                              ),
                              onSelected: (_) {
                                ref
                                    .read(selectedIdeaTagProvider.notifier)
                                    .state = null;
                              },
                            ),
                          ),
                          for (final tag in viewState.allTags)
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text('#$tag'),
                                selected: viewState.selectedTag == tag,
                                selectedColor: KansoColors.warmPeach.withValues(
                                  alpha: 0.24,
                                ),
                                onSelected: (_) {
                                  ref
                                      .read(selectedIdeaTagProvider.notifier)
                                      .state = viewState.selectedTag == tag
                                          ? null
                                          : tag;
                                },
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                if (viewState.filteredIdeas.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _NoMatchingIdeasState(
                      onClearFilters: () {
                        _searchController.clear();
                        ref.read(ideaSearchQueryProvider.notifier).state = '';
                        ref.read(selectedIdeaTagProvider.notifier).state = null;
                      },
                    ),
                  )
                else ...[
                  if (pinned.isNotEmpty) ...[
                    const _SectionHeaderSliver(label: 'Pinned'),
                    _IdeaCardsSliver(
                      cards: pinned,
                      isGridView: isGridView,
                      allTags: viewState.allTags,
                      onTapCard:
                          (card) => _openEditSheet(card, viewState.allTags),
                      onLongPressCard: _openQuickActionsSheet,
                    ),
                  ],
                  if (others.isNotEmpty) ...[
                    if (pinned.isNotEmpty)
                      const _SectionHeaderSliver(label: 'Others'),
                    _IdeaCardsSliver(
                      cards: others,
                      isGridView: isGridView,
                      allTags: viewState.allTags,
                      onTapCard:
                          (card) => _openEditSheet(card, viewState.allTags),
                      onLongPressCard: _openQuickActionsSheet,
                    ),
                  ],
                  const SliverToBoxAdapter(child: SizedBox(height: 96)),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _openCreateSheet(List<String> suggestedTags) async {
    final result = await showIdeaFormSheet(
      context,
      suggestedTags: suggestedTags,
    );
    if (result == null) return;
    await ref
        .read(ideasControllerProvider.notifier)
        .createIdea(
          title: result.title,
          content: result.content,
          colorHex: result.colorHex,
          tags: result.tags,
          isPinned: result.isPinned,
        );
  }

  Future<void> _openEditSheet(IdeaCard card, List<String> suggestedTags) async {
    final result = await showIdeaFormSheet(
      context,
      initialCard: card,
      suggestedTags: suggestedTags,
    );
    if (result == null) return;

    if (result.deleteRequested) {
      await _deleteWithUndo(card);
      return;
    }

    await ref
        .read(ideasControllerProvider.notifier)
        .updateIdea(
          card.copyWith(
            title: result.title,
            content: result.content,
            colorHex: result.colorHex,
            tags: result.tags,
            isPinned: result.isPinned,
          ),
        );
  }

  Future<void> _openQuickActionsSheet(IdeaCard card) async {
    final accent = parseHexColor(
      card.colorHex,
      fallback: KansoColors.warmPeach,
    );
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: KansoColors.bgCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: KansoColors.borderHairline,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    card.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                const SizedBox(height: 8),
                ListTile(
                  leading: Icon(
                    card.isPinned
                        ? Icons.push_pin_outlined
                        : Icons.push_pin_rounded,
                    color: accent,
                  ),
                  title: Text(card.isPinned ? 'Unpin idea' : 'Pin to top'),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    unawaited(
                      ref
                          .read(ideasControllerProvider.notifier)
                          .togglePin(card),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.copy_rounded),
                  title: const Text('Copy text'),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    final fullText =
                        card.content.isEmpty
                            ? card.title
                            : '${card.title}\n\n${card.content}';
                    unawaited(Clipboard.setData(ClipboardData(text: fullText)));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Idea copied to clipboard'),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  },
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      for (final hex in habitPastelHexOptions)
                        Padding(
                          padding: const EdgeInsets.only(right: 12),
                          child: GestureDetector(
                            onTap: () {
                              Navigator.of(sheetContext).pop();
                              unawaited(
                                ref
                                    .read(ideasControllerProvider.notifier)
                                    .updateIdea(card.copyWith(colorHex: hex)),
                              );
                            },
                            child: Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: parseHexColor(hex),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color:
                                      card.colorHex == hex
                                          ? KansoColors.textPrimary
                                          : Colors.transparent,
                                  width: 2,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                ListTile(
                  leading: const Icon(
                    Icons.delete_outline_rounded,
                    color: KansoColors.blushRose,
                  ),
                  title: const Text(
                    'Delete idea',
                    style: TextStyle(color: KansoColors.blushRose),
                  ),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    unawaited(_deleteWithUndo(card));
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _deleteWithUndo(IdeaCard card) async {
    await ref.read(ideasControllerProvider.notifier).deleteIdea(card.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Deleted "${card.title}"'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              unawaited(
                ref.read(ideasControllerProvider.notifier).restoreIdea(card),
              );
            },
          ),
        ),
      );
  }
}

class _SectionHeaderSliver extends StatelessWidget {
  const _SectionHeaderSliver({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 12, 16, 6),
        child: Text(
          label.toUpperCase(),
          style: const TextStyle(
            fontSize: 11,
            letterSpacing: 1.0,
            fontWeight: FontWeight.w600,
            color: KansoColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _IdeaCardsSliver extends StatelessWidget {
  const _IdeaCardsSliver({
    required this.cards,
    required this.isGridView,
    required this.allTags,
    required this.onTapCard,
    required this.onLongPressCard,
  });

  final List<IdeaCard> cards;
  final bool isGridView;
  final List<String> allTags;
  final ValueChanged<IdeaCard> onTapCard;
  final ValueChanged<IdeaCard> onLongPressCard;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      sliver: SliverLayoutBuilder(
        builder: (context, constraints) {
          if (!isGridView) {
            return SliverList.separated(
              itemCount: cards.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final card = cards[index];
                return _IdeaCardTile(
                  card: card,
                  compact: false,
                  onTap: () => onTapCard(card),
                  onLongPress: () => onLongPressCard(card),
                );
              },
            );
          }

          final columns = constraints.crossAxisExtent >= 720 ? 3 : 2;
          return SliverGrid.builder(
            itemCount: cards.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              mainAxisExtent: 176,
            ),
            itemBuilder: (context, index) {
              final card = cards[index];
              return _IdeaCardTile(
                card: card,
                compact: true,
                onTap: () => onTapCard(card),
                onLongPress: () => onLongPressCard(card),
              );
            },
          );
        },
      ),
    );
  }
}

class _IdeaCardTile extends StatelessWidget {
  const _IdeaCardTile({
    required this.card,
    required this.compact,
    required this.onTap,
    required this.onLongPress,
  });

  final IdeaCard card;
  final bool compact;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final accent = parseHexColor(
      card.colorHex,
      fallback: KansoColors.warmPeach,
    );
    final shortDate = DateFormat(
      'MMM d',
    ).format(DateKey.parse(card.createdDate));

    return Material(
      color: KansoColors.bgCard,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: accent.withValues(alpha: 0.32)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(height: 3.5, color: accent),
              Expanded(
                flex: compact ? 1 : 0,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              card.title,
                              maxLines: compact ? 2 : 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: KansoColors.textPrimary,
                              ),
                            ),
                          ),
                          if (card.isPinned) ...[
                            const SizedBox(width: 4),
                            Icon(
                              Icons.push_pin_rounded,
                              size: 14,
                              color: accent,
                            ),
                          ],
                        ],
                      ),
                      if (card.content.isNotEmpty &&
                          card.content != card.title) ...[
                        const SizedBox(height: 6),
                        Text(
                          card.content,
                          maxLines: compact ? 3 : 5,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            height: 1.35,
                            color: KansoColors.textSecondary,
                          ),
                        ),
                      ],
                      if (compact)
                        const Spacer()
                      else
                        const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child:
                                card.tags.isEmpty
                                    ? const SizedBox.shrink()
                                    : Text(
                                      card.tags
                                          .take(compact ? 2 : 4)
                                          .map((t) => '#$t')
                                          .join(' '),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w500,
                                        color: accent,
                                      ),
                                    ),
                          ),
                          Text(
                            shortDate,
                            style: const TextStyle(
                              fontSize: 11,
                              color: KansoColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyIdeasState extends StatelessWidget {
  const _EmptyIdeasState({required this.onCreatePressed});

  final VoidCallback onCreatePressed;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: KansoColors.warmPeach.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.lightbulb_rounded,
                size: 32,
                color: KansoColors.warmPeach,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Capture thoughts before they fade',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            const Text(
              'Drop quick ideas as pastel cards with tags and pins—every card automatically links into that day’s journal.',
              textAlign: TextAlign.center,
              style: TextStyle(color: KansoColors.textSecondary),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: KansoColors.warmPeach,
                foregroundColor: KansoColors.bgCanvas,
              ),
              onPressed: onCreatePressed,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Dump your first idea'),
            ),
          ],
        ),
      ),
    );
  }
}

class _NoMatchingIdeasState extends StatelessWidget {
  const _NoMatchingIdeasState({required this.onClearFilters});

  final VoidCallback onClearFilters;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.search_off_rounded,
              size: 40,
              color: KansoColors.textMuted,
            ),
            const SizedBox(height: 12),
            const Text(
              'No matching ideas',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: onClearFilters,
              child: const Text('Clear filters'),
            ),
          ],
        ),
      ),
    );
  }
}
