import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/kanso_routes.dart';
import '../../../../core/theme/kanso_tokens.dart';
import '../../../../core/ui/kanso_ui.dart';
import '../controllers/settings_controller.dart';
import '../widgets/settings_about_section.dart';
import '../widgets/settings_app_icon_section.dart';
import '../widgets/settings_appearance_section.dart';
import '../widgets/settings_data_sections.dart';
import '../widgets/settings_font_section.dart';
import '../widgets/settings_reminders_section.dart';
import '../widgets/settings_sound_feel_section.dart';

/// The Settings sub-pages, in the order the main Settings list shows them.
enum SettingsPage {
  appearance(
    path: KansoRoutes.settingsAppearancePath,
    route: KansoRoutes.settingsAppearance,
    title: 'Appearance',
    subtitle: 'Theme, light or dark, font, app icon',
    icon: Icons.palette_outlined,
  ),
  soundFeel(
    path: KansoRoutes.settingsSoundFeelPath,
    route: KansoRoutes.settingsSoundFeel,
    title: 'Sound & feel',
    subtitle: 'Soft sounds, vibration, silent mode',
    icon: Icons.volume_up_outlined,
  ),
  reminders(
    path: KansoRoutes.settingsRemindersPath,
    route: KansoRoutes.settingsReminders,
    title: 'Reminders',
    subtitle: 'Habit nudges and weekly Thinking time',
    icon: Icons.notifications_none_rounded,
  ),
  data(
    path: KansoRoutes.settingsDataPath,
    route: KansoRoutes.settingsData,
    title: 'Data & backup',
    subtitle: 'What is stored, save or restore a backup',
    icon: Icons.backup_outlined,
  ),
  archived(
    path: KansoRoutes.settingsArchivedPath,
    route: KansoRoutes.settingsArchived,
    title: 'Archived habits',
    subtitle: 'Bring back habits you archived',
    icon: Icons.archive_outlined,
  ),
  about(
    path: KansoRoutes.settingsAboutPath,
    route: KansoRoutes.settingsAbout,
    title: 'About & privacy',
    subtitle: 'Version, privacy, reset all data',
    icon: Icons.info_outline_rounded,
  );

  const SettingsPage({
    required this.path,
    required this.route,
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String path;
  final String route;
  final String title;
  final String subtitle;
  final IconData icon;
}

/// One Settings sub-page, showing only the sections that belong to [page].
class SettingsPageScreen extends ConsumerWidget {
  const SettingsPageScreen({super.key, required this.page});

  final SettingsPage page;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncState = ref.watch(settingsControllerProvider);

    return Scaffold(
      appBar: AppBar(title: Text(page.title)),
      body: SafeArea(
        child: asyncState.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error:
              (error, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(KansoSpace.lg),
                  child: Text('Could not load settings: $error'),
                ),
              ),
          data:
              (viewState) => Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(
                      KansoSpace.md,
                      KansoSpace.xs,
                      KansoSpace.md,
                      KansoSpace.xxl,
                    ),
                    children: _sections(viewState),
                  ),
                ),
              ),
        ),
      ),
    );
  }

  List<Widget> _sections(SettingsViewState viewState) {
    Widget gap() => const SizedBox(height: KansoSpace.lg);
    Widget header(String text) => Padding(
      padding: const EdgeInsets.only(bottom: KansoSpace.xs),
      child: KansoSectionHeader(text),
    );

    switch (page) {
      case SettingsPage.appearance:
        return [
          header('THEME'),
          const SettingsAppearanceSection(),
          gap(),
          header('FONT · 5 OFFLINE STYLES'),
          const SettingsFontSection(),
          gap(),
          header('APP ICON'),
          const SettingsAppIconSection(),
        ];
      case SettingsPage.soundFeel:
        return [header('SOUND & FEEL'), const SettingsSoundFeelSection()];
      case SettingsPage.reminders:
        return const [SettingsRemindersSection()];
      case SettingsPage.data:
        return [
          header('YOUR DATA ARCHIVE'),
          SettingsDataArchiveSection(viewState: viewState),
          gap(),
          header('BACKUP & RESTORE (OFFLINE JSON)'),
          const SettingsBackupActions(),
          if (viewState.savedBackups.isNotEmpty) ...[
            gap(),
            header('SAVED LOCAL BACKUPS'),
            SettingsSavedBackupsSection(viewState: viewState),
          ],
        ];
      case SettingsPage.archived:
        return [
          if (viewState.archivedHabits.isEmpty)
            const KansoEmptyState(
              icon: Icons.archive_outlined,
              title: 'No archived habits',
              message:
                  'Archive a habit from its ⋮ menu to hide it without losing its history.',
            )
          else
            SettingsArchivedHabitsSection(viewState: viewState),
        ];
      case SettingsPage.about:
        return [
          header('PRIVACY & ABOUT'),
          const SettingsAboutSection(),
          gap(),
          header('DANGER ZONE'),
          const SettingsDangerZone(),
        ];
    }
  }
}
