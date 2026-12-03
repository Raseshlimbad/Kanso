import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/analytics/data/analytics_repository.dart';
import '../../features/habits/data/habit_repository.dart';
import '../../features/ideas/data/idea_repository.dart';
import '../../features/journal/data/journal_repository.dart';
import '../backup/backup_service.dart';
import '../database/kanso_database.dart';
import '../database/preferences_repository.dart';

/// Must be overridden at app startup in [main] with the opened [KansoDatabase].
final kansoDatabaseProvider = Provider<KansoDatabase>((ref) {
  throw UnimplementedError(
    'kansoDatabaseProvider must be overridden in ProviderScope.',
  );
});

final preferencesRepositoryProvider = Provider<PreferencesRepository>((ref) {
  return PreferencesRepository(ref.watch(kansoDatabaseProvider));
});

final backupServiceProvider = Provider<BackupService>((ref) {
  return BackupService(ref.watch(kansoDatabaseProvider));
});

final habitRepositoryProvider = Provider<HabitRepository>((ref) {
  return HabitRepository(ref.watch(kansoDatabaseProvider));
});

final ideaRepositoryProvider = Provider<IdeaRepository>((ref) {
  return IdeaRepository(ref.watch(kansoDatabaseProvider));
});

final journalRepositoryProvider = Provider<JournalRepository>((ref) {
  return JournalRepository(
    ref.watch(kansoDatabaseProvider),
    habitRepository: ref.watch(habitRepositoryProvider),
    ideaRepository: ref.watch(ideaRepositoryProvider),
  );
});

final analyticsRepositoryProvider = Provider<AnalyticsRepository>((ref) {
  return AnalyticsRepository(
    habitRepository: ref.watch(habitRepositoryProvider),
    ideaRepository: ref.watch(ideaRepositoryProvider),
    journalRepository: ref.watch(journalRepositoryProvider),
  );
});
