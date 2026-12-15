import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/kanso_appearance.dart';
import '../../../../core/theme/kanso_colors.dart';

/// Title + body editor card with word count, font toggle ("Aa") and Save.
class JournalEditorCard extends ConsumerWidget {
  const JournalEditorCard({
    super.key,
    required this.titleController,
    required this.bodyController,
    required this.wordCount,
    required this.isSaving,
    required this.onChanged,
    required this.onSave,
  });

  final TextEditingController titleController;
  final TextEditingController bodyController;
  final int wordCount;
  final bool isSaving;
  final VoidCallback onChanged;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.kanso;
    final words = wordCount;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: titleController,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (_) => onChanged(),
              style: Theme.of(context).textTheme.titleLarge,
              decoration: const InputDecoration(
                hintText: 'Entry title (optional)',
                border: InputBorder.none,
                isDense: true,
              ),
            ),
            const Divider(height: 20),
            TextField(
              controller: bodyController,
              minLines: 8,
              maxLines: null,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (_) => onChanged(),
              style: Theme.of(context).textTheme.bodyLarge,
              decoration: const InputDecoration(
                hintText: 'Reflect on your day, habits, or ideas…',
                border: InputBorder.none,
              ),
            ),
            const SizedBox(height: 12),
            // Wrap (not Row) so the buttons drop to a new line at large
            // text sizes instead of overflowing.
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 10,
              runSpacing: 8,
              children: [
                Text(
                  '$words ${words == 1 ? 'word' : 'words'}',
                  style: TextStyle(fontSize: 12, color: palette.textMuted),
                ),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    side: BorderSide(color: palette.borderHairline),
                  ),
                  onPressed: () {
                    final current =
                        ref.read(appearanceControllerProvider).fontStyle;
                    final next =
                        KansoFontStyle.values[(current.index + 1) %
                            KansoFontStyle.values.length];
                    unawaited(
                      ref
                          .read(appearanceControllerProvider.notifier)
                          .setFontStyle(next),
                    );
                  },
                  child: const Text(
                    'Aa',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: palette.primary,
                    foregroundColor: palette.onPrimary,
                  ),
                  onPressed: isSaving ? null : onSave,
                  icon: const Icon(Icons.check_rounded, size: 16),
                  label: const Text('Save'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
