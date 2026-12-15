import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/kanso_colors.dart';
import '../../../core/utils/date_key.dart';
import '../../habits/presentation/widgets/habit_icons.dart';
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
                  () => _openCreateSheet(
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
                  const SliverToBoxAdapter(child: SizedBox(height: 112)),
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
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        final palette = sheetContext.kanso;
        final maxSheetHeight = MediaQuery.sizeOf(sheetContext).height * 0.85;
        final accent = palette.resolveAccent(
          parseHexColor(card.colorHex, fallback: KansoColors.warmPeach),
        );
        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxSheetHeight),
          child: SafeArea(
            child: SingleChildScrollView(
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
                        color: palette.borderHairline,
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
                      unawaited(
                        Clipboard.setData(ClipboardData(text: fullText)),
                      );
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
                    child: Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        for (final hex in habitPastelHexOptions)
                          GestureDetector(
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
                                          ? palette.textPrimary
                                          : palette.borderHairline,
                                  width: card.colorHex == hex ? 2.2 : 0.8,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  ListTile(
                    leading: Icon(
                      Icons.delete_outline_rounded,
                      color: palette.danger,
                    ),
                    title: Text(
                      'Delete idea',
                      style: TextStyle(color: palette.danger),
                    ),
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      unawaited(_deleteWithUndo(card));
                    },
                  ),
                ],
              ),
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
          style: Theme.of(context).textTheme.labelSmall,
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

          return SliverGrid.builder(
            itemCount: cards.length,
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 260,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              mainAxisExtent: 188,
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
    final palette = context.kanso;
    final rawAccent = parseHexColor(
      card.colorHex,
      fallback: KansoColors.warmPeach,
    );
    final accent = palette.resolveAccent(rawAccent);
    final shortDate = DateFormat(
      'MMM d',
    ).format(DateKey.parse(card.createdDate));

    return Material(
      color: palette.cardTint(rawAccent),
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color:
                  palette.isMonochrome
                      ? palette.borderHairline
                      : accent.withValues(alpha: palette.isDark ? 0.30 : 0.25),
            ),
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
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: palette.textPrimary,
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
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.35,
                            color: palette.textSecondary,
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
                                        fontWeight: FontWeight.w600,
                                        color: accent,
                                      ),
                                    ),
                          ),
                          Text(
                            shortDate,
                            style: TextStyle(
                              fontSize: 11,
                              color: palette.textMuted,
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
    final palette = context.kanso;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                color: palette.invertedSurface,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Icon(
                Icons.lightbulb_rounded,
                size: 32,
                color: palette.onInvertedSurface,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Capture thoughts before they fade',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Drop quick ideas as cards with tags and pins—every card automatically links into that day’s journal.',
              textAlign: TextAlign.center,
              style: TextStyle(color: palette.textSecondary),
            ),
            const SizedBox(height: 22),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: palette.primary,
                foregroundColor: palette.onPrimary,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              onPressed: onCreatePressed,
              icon: const Icon(Icons.add_rounded),
              label: const Text(
                'Dump your first idea',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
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
    final palette = context.kanso;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off_rounded, size: 40, color: palette.textMuted),
            const SizedBox(height: 12),
            Text(
              'No matching ideas',
              style: Theme.of(context).textTheme.titleMedium,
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
