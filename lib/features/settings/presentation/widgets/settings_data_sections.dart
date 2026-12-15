import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/backup/backup_service.dart';
import '../../../../core/theme/kanso_colors.dart';
import '../../../habits/presentation/widgets/habit_icons.dart';
import '../controllers/settings_controller.dart';
import 'settings_actions.dart';

/// Counts of habits, logs, ideas and journals stored on the device.
class SettingsDataArchiveSection extends ConsumerWidget {
  const SettingsDataArchiveSection({super.key, required this.viewState});

  final SettingsViewState viewState;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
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
    );
  }
}

/// Save, copy and import JSON backup actions.
class SettingsBackupActions extends ConsumerWidget {
  const SettingsBackupActions({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      margin: EdgeInsets.zero,
      child: Column(
        children: [
          _SettingsActionRow(
            icon: Icons.save_alt_rounded,
            rawAccent: KansoColors.matchaSage,
            title: 'Save Local Backup Snapshot',
            subtitle: 'Stores a timestamped .json backup on this device',
            onTap: () => unawaited(saveLocalBackup(context, ref)),
          ),
          const Divider(height: 1),
          _SettingsActionRow(
            icon: Icons.copy_all_rounded,
            rawAccent: KansoColors.powderSky,
            title: 'Copy Full JSON Backup',
            subtitle: 'Copy all data to clipboard to save anywhere',
            onTap: () => unawaited(copyJsonBackup(context, ref)),
          ),
          const Divider(height: 1),
          _SettingsActionRow(
            icon: Icons.restore_rounded,
            rawAccent: KansoColors.softLavender,
            title: 'Import / Restore from JSON',
            subtitle: 'Paste a Kanso JSON backup (Merge or Replace)',
            onTap: () => unawaited(openPasteImportSheet(context, ref)),
          ),
        ],
      ),
    );
  }
}

/// List of backup snapshots saved on this device, with restore/delete.
class SettingsSavedBackupsSection extends ConsumerWidget {
  const SettingsSavedBackupsSection({super.key, required this.viewState});

  final SettingsViewState viewState;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      margin: EdgeInsets.zero,
      child: Column(
        children: [
          for (var i = 0; i < viewState.savedBackups.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            _LocalBackupTile(
              file: viewState.savedBackups[i],
              onRestore:
                  () => unawaited(
                    restoreBackupFromFile(
                      context,
                      ref,
                      viewState.savedBackups[i],
                    ),
                  ),
              onDelete:
                  () => unawaited(
                    ref
                        .read(settingsControllerProvider.notifier)
                        .deleteLocalBackup(viewState.savedBackups[i].filePath),
                  ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Archived habits with a Restore button each.
class SettingsArchivedHabitsSection extends ConsumerWidget {
  const SettingsArchivedHabitsSection({super.key, required this.viewState});

  final SettingsViewState viewState;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.kanso;
    return Card(
      margin: EdgeInsets.zero,
      child: Column(
        children: [
          for (var i = 0; i < viewState.archivedHabits.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            ListTile(
              leading: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: palette.iconTileFill(
                    parseHexColor(viewState.archivedHabits[i].colorHex),
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  habitIconFor(viewState.archivedHabits[i].iconName),
                  size: 19,
                  color: palette.resolveAccent(
                    parseHexColor(viewState.archivedHabits[i].colorHex),
                  ),
                ),
              ),
              title: Text(viewState.archivedHabits[i].name),
              trailing: TextButton(
                onPressed: () {
                  unawaited(
                    ref
                        .read(settingsControllerProvider.notifier)
                        .unarchiveHabit(viewState.archivedHabits[i].id),
                  );
                },
                child: const Text('Restore'),
              ),
            ),
          ],
        ],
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
              style: TextStyle(fontSize: 12, color: palette.textSecondary),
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
        style: TextStyle(fontSize: 12, color: palette.textSecondary),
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
