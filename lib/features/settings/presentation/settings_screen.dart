import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/backup/backup_service.dart';
import '../../../core/theme/kanso_colors.dart';
import '../../habits/presentation/habit_icons.dart';
import 'settings_controller.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncState = ref.watch(settingsControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings & Backup')),
      body: SafeArea(
        child: asyncState.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error:
              (error, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text('Could not load settings: $error'),
                ),
              ),
          data: (viewState) {
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
                  children: [
                    _SectionLabel('YOUR DATA ARCHIVE'),
                    const SizedBox(height: 8),
                    Card(
                      margin: EdgeInsets.zero,
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            _CountPill(
                              label: 'Habits',
                              count: viewState.overview.activeHabits,
                              accent: KansoColors.matchaSage,
                            ),
                            const SizedBox(width: 8),
                            _CountPill(
                              label: 'Logs',
                              count: viewState.overview.habitLogs,
                              accent: KansoColors.powderSky,
                            ),
                            const SizedBox(width: 8),
                            _CountPill(
                              label: 'Ideas',
                              count: viewState.overview.ideas,
                              accent: KansoColors.warmPeach,
                            ),
                            const SizedBox(width: 8),
                            _CountPill(
                              label: 'Journals',
                              count: viewState.overview.journals,
                              accent: KansoColors.softLavender,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    _SectionLabel('BACKUP & RESTORE (OFFLINE JSON)'),
                    const SizedBox(height: 8),
                    Card(
                      margin: EdgeInsets.zero,
                      child: Column(
                        children: [
                          ListTile(
                            leading: const Icon(
                              Icons.save_alt_rounded,
                              color: KansoColors.matchaSage,
                            ),
                            title: const Text('Save Local Backup Snapshot'),
                            subtitle: const Text(
                              'Stores a timestamped .json backup on this device',
                              style: TextStyle(fontSize: 12),
                            ),
                            onTap:
                                () => unawaited(_saveLocalBackup(context, ref)),
                          ),
                          const Divider(height: 1),
                          ListTile(
                            leading: const Icon(
                              Icons.copy_all_rounded,
                              color: KansoColors.powderSky,
                            ),
                            title: const Text('Copy Full JSON Backup'),
                            subtitle: const Text(
                              'Copy all data to clipboard to save anywhere',
                              style: TextStyle(fontSize: 12),
                            ),
                            onTap:
                                () => unawaited(_copyJsonBackup(context, ref)),
                          ),
                          const Divider(height: 1),
                          ListTile(
                            leading: const Icon(
                              Icons.restore_rounded,
                              color: KansoColors.softLavender,
                            ),
                            title: const Text('Import / Restore from JSON'),
                            subtitle: const Text(
                              'Paste a Kanso JSON backup (Merge or Replace)',
                              style: TextStyle(fontSize: 12),
                            ),
                            onTap:
                                () => unawaited(
                                  _openPasteImportSheet(context, ref),
                                ),
                          ),
                        ],
                      ),
                    ),
                    if (viewState.savedBackups.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      _SectionLabel('SAVED LOCAL BACKUPS'),
                      const SizedBox(height: 8),
                      Card(
                        margin: EdgeInsets.zero,
                        child: Column(
                          children: [
                            for (
                              var i = 0;
                              i < viewState.savedBackups.length;
                              i++
                            ) ...[
                              if (i > 0) const Divider(height: 1),
                              _LocalBackupTile(
                                file: viewState.savedBackups[i],
                                onRestore:
                                    () => unawaited(
                                      _restoreFromFile(
                                        context,
                                        ref,
                                        viewState.savedBackups[i],
                                      ),
                                    ),
                                onDelete:
                                    () => unawaited(
                                      ref
                                          .read(
                                            settingsControllerProvider.notifier,
                                          )
                                          .deleteLocalBackup(
                                            viewState.savedBackups[i].filePath,
                                          ),
                                    ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                    if (viewState.archivedHabits.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      _SectionLabel('ARCHIVED HABITS'),
                      const SizedBox(height: 8),
                      Card(
                        margin: EdgeInsets.zero,
                        child: Column(
                          children: [
                            for (
                              var i = 0;
                              i < viewState.archivedHabits.length;
                              i++
                            ) ...[
                              if (i > 0) const Divider(height: 1),
                              ListTile(
                                leading: Icon(
                                  habitIconFor(
                                    viewState.archivedHabits[i].iconName,
                                  ),
                                  color: parseHexColor(
                                    viewState.archivedHabits[i].colorHex,
                                  ),
                                ),
                                title: Text(viewState.archivedHabits[i].name),
                                trailing: TextButton(
                                  onPressed: () {
                                    unawaited(
                                      ref
                                          .read(
                                            settingsControllerProvider.notifier,
                                          )
                                          .unarchiveHabit(
                                            viewState.archivedHabits[i].id,
                                          ),
                                    );
                                  },
                                  child: const Text('Restore'),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    _SectionLabel('ABOUT KANSO'),
                    const SizedBox(height: 8),
                    const Card(
                      margin: EdgeInsets.zero,
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.shield_outlined,
                                  size: 18,
                                  color: KansoColors.matchaSage,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Kanso v1.0.0',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 6),
                            Text(
                              '100% offline-first • Your habits, ideas, and journals stay privately on your device with zero tracking or cloud lock-in.',
                              style: TextStyle(
                                fontSize: 13,
                                color: KansoColors.textSecondary,
                                height: 1.4,
                              ),
                            ),
                            SizedBox(height: 6),
                            Text(
                              'Package: com.rasesh.kanso · Android 17 (API 37) ready',
                              style: TextStyle(
                                fontSize: 11,
                                color: KansoColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    _SectionLabel('DANGER ZONE'),
                    const SizedBox(height: 8),
                    Card(
                      margin: EdgeInsets.zero,
                      child: ListTile(
                        leading: const Icon(
                          Icons.delete_forever_rounded,
                          color: KansoColors.blushRose,
                        ),
                        title: const Text(
                          'Reset All Data',
                          style: TextStyle(color: KansoColors.blushRose),
                        ),
                        subtitle: const Text(
                          'Permanently erase all habits, logs, ideas, and journals',
                          style: TextStyle(fontSize: 12),
                        ),
                        onTap: () => unawaited(_confirmResetAll(context, ref)),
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

  Future<void> _saveLocalBackup(BuildContext context, WidgetRef ref) async {
    try {
      final file =
          await ref
              .read(settingsControllerProvider.notifier)
              .createLocalBackup();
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

  Future<void> _copyJsonBackup(BuildContext context, WidgetRef ref) async {
    final json =
        await ref.read(settingsControllerProvider.notifier).exportBackupJson();
    await Clipboard.setData(ClipboardData(text: json));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Full Kanso JSON backup copied to clipboard'),
      ),
    );
  }

  Future<void> _restoreFromFile(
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

  Future<void> _openPasteImportSheet(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final controller = TextEditingController();
    String? errorText;

    final rawJson = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: KansoColors.bgCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final bottomInset = MediaQuery.of(context).viewInsets.bottom;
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
                      decoration: const InputDecoration(
                        hintText: 'Paste your exported Kanso JSON here…',
                        filled: true,
                        fillColor: KansoColors.bgSubtle,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(12)),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    if (errorText != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        errorText!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: KansoColors.blushRose,
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: KansoColors.softLavender,
                          foregroundColor: KansoColors.bgCanvas,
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
    final choice = await showDialog<String>(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            backgroundColor: KansoColors.bgCard,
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
                  backgroundColor: KansoColors.blushRose,
                  foregroundColor: KansoColors.bgCanvas,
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

  Future<void> _confirmResetAll(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            backgroundColor: KansoColors.bgCard,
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
                  backgroundColor: KansoColors.blushRose,
                  foregroundColor: KansoColors.bgCanvas,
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
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 11,
          letterSpacing: 1.0,
          fontWeight: FontWeight.w600,
          color: KansoColors.textSecondary,
        ),
      ),
    );
  }
}

class _CountPill extends StatelessWidget {
  const _CountPill({
    required this.label,
    required this.count,
    required this.accent,
  });

  final String label;
  final int count;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: KansoColors.bgSubtle,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              '$count',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: accent,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: KansoColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LocalBackupTile extends StatelessWidget {
  const _LocalBackupTile({
    required this.file,
    required this.onRestore,
    required this.onDelete,
  });

  final LocalBackupFile file;
  final VoidCallback onRestore;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final kb = (file.sizeBytes / 1024).toStringAsFixed(1);
    final date = DateFormat('MMM d, y · HH:mm').format(file.modifiedAt);

    return ListTile(
      leading: const Icon(
        Icons.description_outlined,
        color: KansoColors.buttercream,
      ),
      title: Text(
        file.fileName,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
      ),
      subtitle: Text(
        '$date · $kb KB',
        style: const TextStyle(fontSize: 11, color: KansoColors.textSecondary),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextButton(onPressed: onRestore, child: const Text('Restore')),
          IconButton(
            tooltip: 'Delete backup',
            icon: const Icon(
              Icons.close_rounded,
              size: 18,
              color: KansoColors.textMuted,
            ),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}
