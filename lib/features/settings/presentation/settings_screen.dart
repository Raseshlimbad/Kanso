import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/backup/backup_service.dart';
import '../../../core/theme/kanso_appearance.dart';
import '../../../core/theme/kanso_colors.dart';
import '../../habits/presentation/widgets/habit_icons.dart';
import 'settings_controller.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.kanso;
    final appearance = ref.watch(appearanceControllerProvider);
    final appearanceCtrl = ref.read(appearanceControllerProvider.notifier);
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
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 44),
                  children: [
                    // APPEARANCE: Theme Style (Kanso Pastel vs Pure Monochrome) + Light/Dark/Device
                    const _SectionLabel('APPEARANCE'),
                    const SizedBox(height: 8),
                    Card(
                      margin: EdgeInsets.zero,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Visual Theme',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Choose soft Kanso pastels or pure black & white Pure Monochrome.',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: palette.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: _ThemeStyleTile(
                                    style: KansoThemeStyle.pastel,
                                    selected:
                                        appearance.themeStyle ==
                                        KansoThemeStyle.pastel,
                                    onTap:
                                        () => unawaited(
                                          appearanceCtrl.setThemeStyle(
                                            KansoThemeStyle.pastel,
                                          ),
                                        ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _ThemeStyleTile(
                                    style: KansoThemeStyle.monochrome,
                                    selected:
                                        appearance.themeStyle ==
                                        KansoThemeStyle.monochrome,
                                    onTap:
                                        () => unawaited(
                                          appearanceCtrl.setThemeStyle(
                                            KansoThemeStyle.monochrome,
                                          ),
                                        ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            Text(
                              'Brightness',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              appearance.themeStyle ==
                                      KansoThemeStyle.monochrome
                                  ? 'Inverts pure white and black automatically across Light, Dark, or your device setting.'
                                  : 'Switch between airy Light mode, calm Dark Pastel, or follow your device.',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: palette.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                for (final mode
                                    in KansoAppearanceMode.values) ...[
                                  Expanded(
                                    child: _BrightnessSegment(
                                      mode: mode,
                                      selected:
                                          appearance.appearanceMode == mode,
                                      onTap:
                                          () => unawaited(
                                            appearanceCtrl.setAppearanceMode(
                                              mode,
                                            ),
                                          ),
                                    ),
                                  ),
                                  if (mode != KansoAppearanceMode.values.last)
                                    const SizedBox(width: 8),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),

                    // TYPOGRAPHY: 5 Font Style Options with Live Previews
                    const _SectionLabel('TYPOGRAPHY · 5 UNIQUE OFFLINE FONTS'),
                    const SizedBox(height: 8),
                    Card(
                      margin: EdgeInsets.zero,
                      child: Column(
                        children: [
                          for (
                            var i = 0;
                            i < KansoFontStyle.values.length;
                            i++
                          ) ...[
                            if (i > 0) const Divider(height: 1),
                            _FontOptionTile(
                              font: KansoFontStyle.values[i],
                              selected:
                                  appearance.fontStyle ==
                                  KansoFontStyle.values[i],
                              onTap:
                                  () => unawaited(
                                    appearanceCtrl.setFontStyle(
                                      KansoFontStyle.values[i],
                                    ),
                                  ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),

                    // APP ICON PICKER: 8 Launcher Icon Variants
                    const _SectionLabel('APP ICON · LAUNCHER STYLE'),
                    const SizedBox(height: 8),
                    Card(
                      margin: EdgeInsets.zero,
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Pick a monochrome or pastel home screen icon.',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: palette.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 12),
                            GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: KansoAppIcon.values.length,
                              gridDelegate:
                                  const SliverGridDelegateWithMaxCrossAxisExtent(
                                    maxCrossAxisExtent: 96,
                                    mainAxisSpacing: 10,
                                    crossAxisSpacing: 10,
                                    childAspectRatio: 0.82,
                                  ),
                              itemBuilder: (context, index) {
                                final icon = KansoAppIcon.values[index];
                                final selected = appearance.appIcon == icon;
                                return _AppIconTile(
                                  icon: icon,
                                  selected: selected,
                                  onTap: () async {
                                    await appearanceCtrl.setAppIcon(icon);
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'App icon set to ${icon.label} (launcher may take a moment to refresh)',
                                        ),
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),

                    // DATA ARCHIVE
                    const _SectionLabel('YOUR DATA ARCHIVE'),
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
                              rawAccent: KansoColors.matchaSage,
                            ),
                            const SizedBox(width: 8),
                            _CountPill(
                              label: 'Logs',
                              count: viewState.overview.habitLogs,
                              rawAccent: KansoColors.powderSky,
                            ),
                            const SizedBox(width: 8),
                            _CountPill(
                              label: 'Ideas',
                              count: viewState.overview.ideas,
                              rawAccent: KansoColors.warmPeach,
                            ),
                            const SizedBox(width: 8),
                            _CountPill(
                              label: 'Journals',
                              count: viewState.overview.journals,
                              rawAccent: KansoColors.softLavender,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),

                    // BACKUP & RESTORE
                    const _SectionLabel('BACKUP & RESTORE (OFFLINE JSON)'),
                    const SizedBox(height: 8),
                    Card(
                      margin: EdgeInsets.zero,
                      child: Column(
                        children: [
                          _SettingsActionRow(
                            icon: Icons.save_alt_rounded,
                            rawAccent: KansoColors.matchaSage,
                            title: 'Save Local Backup Snapshot',
                            subtitle:
                                'Stores a timestamped .json backup on this device',
                            onTap:
                                () => unawaited(_saveLocalBackup(context, ref)),
                          ),
                          const Divider(height: 1),
                          _SettingsActionRow(
                            icon: Icons.copy_all_rounded,
                            rawAccent: KansoColors.powderSky,
                            title: 'Copy Full JSON Backup',
                            subtitle:
                                'Copy all data to clipboard to save anywhere',
                            onTap:
                                () => unawaited(_copyJsonBackup(context, ref)),
                          ),
                          const Divider(height: 1),
                          _SettingsActionRow(
                            icon: Icons.restore_rounded,
                            rawAccent: KansoColors.softLavender,
                            title: 'Import / Restore from JSON',
                            subtitle:
                                'Paste a Kanso JSON backup (Merge or Replace)',
                            onTap:
                                () => unawaited(
                                  _openPasteImportSheet(context, ref),
                                ),
                          ),
                        ],
                      ),
                    ),

                    if (viewState.savedBackups.isNotEmpty) ...[
                      const SizedBox(height: 22),
                      const _SectionLabel('SAVED LOCAL BACKUPS'),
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
                      const SizedBox(height: 22),
                      const _SectionLabel('ARCHIVED HABITS'),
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
                                leading: Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: palette.iconTileFill(
                                      parseHexColor(
                                        viewState.archivedHabits[i].colorHex,
                                      ),
                                    ),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    habitIconFor(
                                      viewState.archivedHabits[i].iconName,
                                    ),
                                    size: 19,
                                    color: palette.resolveAccent(
                                      parseHexColor(
                                        viewState.archivedHabits[i].colorHex,
                                      ),
                                    ),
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

                    // EDITORIAL PRIVACY & ABOUT CARD
                    const SizedBox(height: 22),
                    const _SectionLabel('PRIVACY & ABOUT'),
                    const SizedBox(height: 8),
                    Card(
                      margin: EdgeInsets.zero,
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            Icon(
                              Icons.lock_outline_rounded,
                              size: 32,
                              color: palette.textPrimary,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'private & offline.',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 14),
                            const _PrivacyLine('01.', 'You own your data'),
                            const SizedBox(height: 6),
                            const _PrivacyLine(
                              '02.',
                              'It stays on your device',
                            ),
                            const SizedBox(height: 6),
                            const _PrivacyLine(
                              '03.',
                              'Only you have access to it',
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'Kanso v1.1.1 · com.rasesh.kanso · Android 17 (API 37)',
                              style: TextStyle(
                                fontSize: 11,
                                color: palette.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 22),
                    const _SectionLabel('DANGER ZONE'),
                    const SizedBox(height: 8),
                    Card(
                      margin: EdgeInsets.zero,
                      child: ListTile(
                        leading: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: palette.iconTileFill(KansoColors.blushRose),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.delete_forever_rounded,
                            size: 20,
                            color: palette.danger,
                          ),
                        ),
                        title: Text(
                          'Reset All Data',
                          style: TextStyle(
                            color: palette.danger,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          'Permanently erase all habits, logs, ideas, and journals',
                          style: TextStyle(
                            fontSize: 12,
                            color: palette.textSecondary,
                          ),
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

  Future<void> _confirmResetAll(BuildContext context, WidgetRef ref) async {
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
}

class _ThemeStyleTile extends StatelessWidget {
  const _ThemeStyleTile({
    required this.style,
    required this.selected,
    required this.onTap,
  });

  final KansoThemeStyle style;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final swatches =
        style == KansoThemeStyle.pastel
            ? const [
              KansoColors.matchaSage,
              KansoColors.powderSky,
              KansoColors.warmPeach,
              KansoColors.softLavender,
            ]
            : const [
              Color(0xFF000000),
              Color(0xFF555555),
              Color(0xFFB5B5B5),
              Color(0xFFFFFFFF),
            ];

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color:
              selected
                  ? palette.primary.withValues(
                    alpha: palette.isDark ? 0.14 : 0.08,
                  )
                  : palette.bgSubtle,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? palette.primary : palette.borderHairline,
            width: selected ? 1.8 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                for (final c in swatches) ...[
                  Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: c,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: palette.borderHairline,
                        width: 0.8,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                ],
                const Spacer(),
                if (selected)
                  Icon(
                    Icons.check_circle_rounded,
                    size: 16,
                    color: palette.primary,
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              style.label,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: palette.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              style.tagline,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11, color: palette.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _BrightnessSegment extends StatelessWidget {
  const _BrightnessSegment({
    required this.mode,
    required this.selected,
    required this.onTap,
  });

  final KansoAppearanceMode mode;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final icon = switch (mode) {
      KansoAppearanceMode.system => Icons.brightness_auto_rounded,
      KansoAppearanceMode.light => Icons.light_mode_outlined,
      KansoAppearanceMode.dark => Icons.dark_mode_outlined,
    };

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: selected ? palette.invertedSurface : palette.bgSubtle,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? palette.invertedSurface : palette.borderHairline,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 18,
              color:
                  selected ? palette.onInvertedSurface : palette.textSecondary,
            ),
            const SizedBox(height: 4),
            Text(
              mode.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color:
                    selected ? palette.onInvertedSurface : palette.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FontOptionTile extends StatelessWidget {
  const _FontOptionTile({
    required this.font,
    required this.selected,
    required this.onTap,
  });

  final KansoFontStyle font;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final preview = KansoTypography.previewStyle(
      font,
      TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: palette.textPrimary,
      ),
    );

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      onTap: onTap,
      leading: Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? palette.invertedSurface : palette.bgSubtle,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          'Aa',
          style: KansoTypography.previewStyle(
            font,
            TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: selected ? palette.onInvertedSurface : palette.textPrimary,
            ),
          ),
        ),
      ),
      title: Row(
        children: [
          Text(
            font.label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: palette.textPrimary,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              font.previewSample,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
              style: preview.copyWith(
                fontSize: 13.5,
                color: palette.textSecondary,
              ),
            ),
          ),
        ],
      ),
      subtitle: Text(
        font.subtitle,
        style: TextStyle(fontSize: 11.5, color: palette.textSecondary),
      ),
      trailing: Icon(
        selected ? Icons.check_circle_rounded : Icons.circle_outlined,
        size: 20,
        color: selected ? palette.primary : palette.textMuted,
      ),
    );
  }
}

class _SettingsActionRow extends StatelessWidget {
  const _SettingsActionRow({
    required this.icon,
    required this.rawAccent,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color rawAccent;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final accent = palette.resolveAccent(rawAccent);
    return ListTile(
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: palette.iconTileFill(rawAccent),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 19, color: accent),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      subtitle: Text(
        subtitle,
        style: TextStyle(fontSize: 12, color: palette.textSecondary),
      ),
      trailing: Icon(
        Icons.chevron_right_rounded,
        size: 20,
        color: palette.textMuted,
      ),
      onTap: onTap,
    );
  }
}

class _PrivacyLine extends StatelessWidget {
  const _PrivacyLine(this.number, this.text);

  final String number;
  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          number,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: palette.textPrimary,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          text,
          style: TextStyle(fontSize: 13.5, color: palette.textSecondary),
        ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(text, style: Theme.of(context).textTheme.labelSmall),
    );
  }
}

class _CountPill extends StatelessWidget {
  const _CountPill({
    required this.label,
    required this.count,
    required this.rawAccent,
  });

  final String label;
  final int count;
  final Color rawAccent;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final accent = palette.resolveAccent(rawAccent);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: palette.bgSubtle,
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
              style: TextStyle(fontSize: 11, color: palette.textSecondary),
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
    final palette = context.kanso;
    final kb = (file.sizeBytes / 1024).toStringAsFixed(1);
    final date = DateFormat('MMM d, y · HH:mm').format(file.modifiedAt);

    return ListTile(
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: palette.iconTileFill(KansoColors.buttercream),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          Icons.description_outlined,
          size: 19,
          color: palette.resolveAccent(KansoColors.buttercream),
        ),
      ),
      title: Text(
        file.fileName,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
      ),
      subtitle: Text(
        '$date · $kb KB',
        style: TextStyle(fontSize: 11, color: palette.textSecondary),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextButton(onPressed: onRestore, child: const Text('Restore')),
          IconButton(
            tooltip: 'Delete backup',
            icon: Icon(Icons.close_rounded, size: 18, color: palette.textMuted),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}

class _AppIconTile extends StatelessWidget {
  const _AppIconTile({
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final KansoAppIcon icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 50,
                height: 50,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: icon.backgroundColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: selected ? palette.primary : palette.borderHairline,
                    width: selected ? 2.4 : 1,
                  ),
                ),
                child: Column(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Expanded(
                            child: _MiniBlock(
                              icon.isMultiPastel
                                  ? KansoColors.matchaSage
                                  : icon.foregroundColor,
                            ),
                          ),
                          const SizedBox(width: 3),
                          Expanded(
                            child: _MiniBlock(
                              icon.isMultiPastel
                                  ? KansoColors.softLavender
                                  : icon.foregroundColor.withValues(
                                    alpha: 0.65,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 3),
                    Expanded(
                      child: Row(
                        children: [
                          Expanded(
                            child: _MiniBlock(
                              icon.isMultiPastel
                                  ? KansoColors.warmPeach
                                  : icon.foregroundColor.withValues(
                                    alpha: 0.65,
                                  ),
                            ),
                          ),
                          const SizedBox(width: 3),
                          Expanded(
                            child: _MiniBlock(
                              icon.isMultiPastel
                                  ? KansoColors.powderSky
                                  : icon.foregroundColor.withValues(
                                    alpha: 0.32,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (selected)
                Positioned(
                  right: -4,
                  top: -4,
                  child: Container(
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      color: palette.primary,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.check_rounded,
                      size: 12,
                      color: palette.onPrimary,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            icon.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? palette.textPrimary : palette.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniBlock extends StatelessWidget {
  const _MiniBlock(this.color);

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }
}
