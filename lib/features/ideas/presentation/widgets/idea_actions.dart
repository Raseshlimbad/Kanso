import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/kanso_colors.dart';
import '../../domain/idea_card.dart';
import '../controllers/ideas_controller.dart';
import '../../../habits/presentation/widgets/habit_icons.dart';
import 'idea_form_sheet.dart';

// Ideas actions that open sheets and show snackbars: create, edit,
// long-press quick actions and delete with undo.

Future<void> openCreateIdeaSheet(
  BuildContext context,
  WidgetRef ref,
  List<String> suggestedTags,
) async {
  final result = await showIdeaFormSheet(context, suggestedTags: suggestedTags);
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

Future<void> openEditIdeaSheet(
  BuildContext context,
  WidgetRef ref,
  IdeaCard card,
  List<String> suggestedTags,
) async {
  final result = await showIdeaFormSheet(
    context,
    initialCard: card,
    suggestedTags: suggestedTags,
  );
  if (result == null || !context.mounted) return;

  if (result.deleteRequested) {
    await deleteIdeaWithUndo(context, ref, card);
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

Future<void> showIdeaQuickActions(
  BuildContext context,
  WidgetRef ref,
  IdeaCard card,
) async {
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
                  leading: Icon(Icons.edit_outlined, color: accent),
                  title: const Text('Edit idea'),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    final tags =
                        ref
                            .read(ideasControllerProvider)
                            .valueOrNull
                            ?.allTags ??
                        const <String>[];
                    unawaited(openEditIdeaSheet(context, ref, card, tags));
                  },
                ),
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
                    unawaited(deleteIdeaWithUndo(context, ref, card));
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

Future<void> deleteIdeaWithUndo(
  BuildContext context,
  WidgetRef ref,
  IdeaCard card,
) async {
  await ref.read(ideasControllerProvider.notifier).deleteIdea(card.id);
  if (!context.mounted) return;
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
