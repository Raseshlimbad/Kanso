import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/backup/backup_service.dart';
import '../../../../core/theme/kanso_colors.dart';
import '../controllers/settings_controller.dart';

// Settings actions that show dialogs, sheets and snackbars: backup, restore
// and reset. Kept out of the widgets so each section stays small.

Future<void> saveLocalBackup(BuildContext context, WidgetRef ref) async {
  try {
    final file =
        await ref.read(settingsControllerProvider.notifier).createLocalBackup();
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Saved backup: ${file.fileName}')));
  } catch (e) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Backup failed: $e')));
  }
}

Future<void> copyJsonBackup(BuildContext context, WidgetRef ref) async {
  final json =
      await ref.read(settingsControllerProvider.notifier).exportBackupJson();
  await Clipboard.setData(ClipboardData(text: json));
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('Full Kanso JSON backup copied to clipboard')),
  );
}

Future<void> restoreBackupFromFile(
  BuildContext context,
  WidgetRef ref,
  LocalBackupFile file,
) async {
  final notifier = ref.read(settingsControllerProvider.notifier);
  try {
    final rawJson = await notifier.readLocalBackup(file.filePath);
    final summary = notifier.inspectBackupJson(rawJson);
    if (!context.mounted) return;
    await _confirmAndRunImport(context, ref, rawJson, summary);
  } catch (e) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Could not read backup: $e')));
  }
}

Future<void> openPasteImportSheet(BuildContext context, WidgetRef ref) async {
  final controller = TextEditingController();
  String? errorText;

  final rawJson = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) {
      return StatefulBuilder(
        builder: (context, setSheetState) {
          final palette = context.kanso;
          final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
          return SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, 16, 20, bottomInset + 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Import Kanso JSON',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const Spacer(),
                      TextButton.icon(
                        onPressed: () async {
                          final data = await Clipboard.getData(
                            Clipboard.kTextPlain,
                          );
                          if (data?.text != null) {
                            setSheetState(() {
                              controller.text = data!.text!;
                              errorText = null;
                            });
                          }
                        },
                        icon: const Icon(Icons.paste_rounded, size: 16),
                        label: const Text('Paste'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: controller,
                    maxLines: 6,
                    style: const TextStyle(fontSize: 12),
                    decoration: InputDecoration(
                      hintText: 'Paste your exported Kanso JSON here…',
                      filled: true,
                      fillColor: palette.bgSubtle,
                      border: const OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  if (errorText != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      errorText!,
                      style: TextStyle(fontSize: 12, color: palette.danger),
                    ),
                  ],
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: palette.primary,
                        foregroundColor: palette.onPrimary,
                      ),
                      onPressed: () {
                        try {
                          ref
                              .read(settingsControllerProvider.notifier)
                              .inspectBackupJson(controller.text);
                          Navigator.of(sheetContext).pop(controller.text);
                        } on FormatException catch (e) {
                          setSheetState(() => errorText = e.message);
                        }
                      },
                      child: const Text('Validate & Continue'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );

  controller.dispose();
  if (rawJson == null || !context.mounted) return;
  final summary = ref
      .read(settingsControllerProvider.notifier)
      .inspectBackupJson(rawJson);
  await _confirmAndRunImport(context, ref, rawJson, summary);
}

Future<void> _confirmAndRunImport(
  BuildContext context,
  WidgetRef ref,
  String rawJson,
  BackupSummary summary,
) async {
  final palette = context.kanso;
  final choice = await showDialog<String>(
    context: context,
    builder:
        (dialogContext) => AlertDialog(
          title: const Text('Restore Backup'),
          content: Text(
            'This backup contains:\n'
            '• ${summary.habitsCount} habits\n'
            '• ${summary.habitLogsCount} habit logs\n'
            '• ${summary.ideasCount} idea cards\n'
            '• ${summary.journalsCount} journal entries\n\n'
            'How would you like to restore it?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton.tonal(
              onPressed: () => Navigator.of(dialogContext).pop('merge'),
              child: const Text('Merge'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: palette.danger,
                foregroundColor: palette.inkOnAccent(palette.danger),
              ),
              onPressed: () => Navigator.of(dialogContext).pop('replace'),
              child: const Text('Replace All'),
            ),
          ],
        ),
  );

  if (choice == null || !context.mounted) return;
  await ref
      .read(settingsControllerProvider.notifier)
      .importBackupJson(rawJson, replaceExisting: choice == 'replace');

  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        choice == 'replace'
            ? 'Backup restored (replaced existing data)'
            : 'Backup merged cleanly with your existing data',
      ),
    ),
  );
}

Future<void> confirmResetAllData(BuildContext context, WidgetRef ref) async {
  final palette = context.kanso;
  final confirmed = await showDialog<bool>(
    context: context,
    builder:
        (dialogContext) => AlertDialog(
          title: const Text('Reset all Kanso data?'),
          content: const Text(
            'This permanently deletes every habit, log, idea card, and journal entry on this device. Consider saving a JSON backup first.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: palette.danger,
                foregroundColor: palette.inkOnAccent(palette.danger),
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Erase Everything'),
            ),
          ],
        ),
  );

  if (confirmed != true || !context.mounted) return;
  await ref.read(settingsControllerProvider.notifier).resetAllData();
  if (!context.mounted) return;
  ScaffoldMessenger.of(
    context,
  ).showSnackBar(const SnackBar(content: Text('All Kanso data cleared')));
}
