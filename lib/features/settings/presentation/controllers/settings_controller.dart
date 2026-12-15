import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/backup/backup_service.dart';
import '../../../../core/providers/kanso_providers.dart';
import '../../../analytics/presentation/controllers/analytics_controller.dart';
import '../../../habits/domain/habit.dart';
import '../../../habits/presentation/controllers/habits_controller.dart';
import '../../../ideas/presentation/controllers/ideas_controller.dart';
import '../../../journal/presentation/controllers/journal_controller.dart';

class SettingsViewState {
  const SettingsViewState({
    required this.overview,
    required this.archivedHabits,
    required this.savedBackups,
  });

  final DataOverviewCounts overview;
  final List<Habit> archivedHabits;
  final List<LocalBackupFile> savedBackups;
}

final settingsControllerProvider =
    AsyncNotifierProvider<SettingsController, SettingsViewState>(
      SettingsController.new,
    );

class SettingsController extends AsyncNotifier<SettingsViewState> {
  @override
  Future<SettingsViewState> build() async {
    return _load();
  }

  Future<SettingsViewState> _load() async {
    final backupService = ref.read(backupServiceProvider);
    final habitRepo = ref.read(habitRepositoryProvider);

    final overview = await backupService.getDataOverview();
    final allHabits = await habitRepo.getHabits(includeArchived: true);
    final archived = allHabits.where((h) => h.isArchived).toList();

    List<LocalBackupFile> savedBackups;
    try {
      savedBackups = await backupService.listLocalBackupFiles();
    } catch (_) {
      savedBackups = const [];
    }

    return SettingsViewState(
      overview: overview,
      archivedHabits: archived,
      savedBackups: savedBackups,
    );
  }

  Future<void> refreshAll() async {
    ref.invalidate(habitsControllerProvider);
    ref.invalidate(ideasControllerProvider);
    ref.invalidate(journalControllerProvider);
    ref.invalidate(analyticsControllerProvider);
    state = AsyncValue.data(await _load());
  }

  Future<LocalBackupFile> createLocalBackup() async {
    final file = await ref.read(backupServiceProvider).saveLocalBackupFile();
    state = AsyncValue.data(await _load());
    return file;
  }

  Future<String> exportBackupJson() {
    return ref.read(backupServiceProvider).exportToJson();
  }

  BackupSummary inspectBackupJson(String rawJson) {
    return ref.read(backupServiceProvider).inspectJson(rawJson);
  }

  Future<BackupSummary> importBackupJson(
    String rawJson, {
    required bool replaceExisting,
  }) async {
    final summary = await ref
        .read(backupServiceProvider)
        .importFromJson(rawJson, replaceExisting: replaceExisting);
    await refreshAll();
    return summary;
  }

  Future<String> readLocalBackup(String filePath) {
    return ref.read(backupServiceProvider).readLocalBackupFile(filePath);
  }

  Future<void> deleteLocalBackup(String filePath) async {
    await ref.read(backupServiceProvider).deleteLocalBackupFile(filePath);
    state = AsyncValue.data(await _load());
  }

  Future<void> unarchiveHabit(String habitId) async {
    await ref
        .read(habitRepositoryProvider)
        .setArchived(habitId, archived: false);
    await refreshAll();
  }

  Future<void> resetAllData() async {
    await ref.read(backupServiceProvider).clearAllData();
    await refreshAll();
  }
}
