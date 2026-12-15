import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/ui/kanso_ui.dart';
import '../controllers/settings_controller.dart';
import '../widgets/settings_about_section.dart';
import '../widgets/settings_app_icon_section.dart';
import '../widgets/settings_appearance_section.dart';
import '../widgets/settings_data_sections.dart';
import '../widgets/settings_font_section.dart';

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
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 44),
                  children: [
                    // APPEARANCE: Theme Style (Kanso Pastel vs Pure Monochrome) + Light/Dark/Device
                    const KansoSectionHeader('APPEARANCE'),
                    const SizedBox(height: 8),
                    const SettingsAppearanceSection(),
                    const SizedBox(height: 22),

                    // TYPOGRAPHY: 5 Font Style Options with Live Previews
                    const KansoSectionHeader(
                      'TYPOGRAPHY · 5 UNIQUE OFFLINE FONTS',
                    ),
                    const SizedBox(height: 8),
                    const SettingsFontSection(),
                    const SizedBox(height: 22),

                    // APP ICON PICKER: 8 Launcher Icon Variants
                    const KansoSectionHeader('APP ICON · LAUNCHER STYLE'),
                    const SizedBox(height: 8),
                    const SettingsAppIconSection(),
                    const SizedBox(height: 22),

                    // DATA ARCHIVE
                    const KansoSectionHeader('YOUR DATA ARCHIVE'),
                    const SizedBox(height: 8),
                    SettingsDataArchiveSection(viewState: viewState),
                    const SizedBox(height: 22),

                    // BACKUP & RESTORE
                    const KansoSectionHeader('BACKUP & RESTORE (OFFLINE JSON)'),
                    const SizedBox(height: 8),
                    const SettingsBackupActions(),

                    if (viewState.savedBackups.isNotEmpty) ...[
                      const SizedBox(height: 22),
                      const KansoSectionHeader('SAVED LOCAL BACKUPS'),
                      const SizedBox(height: 8),
                      SettingsSavedBackupsSection(viewState: viewState),
                    ],

                    if (viewState.archivedHabits.isNotEmpty) ...[
                      const SizedBox(height: 22),
                      const KansoSectionHeader('ARCHIVED HABITS'),
                      const SizedBox(height: 8),
                      SettingsArchivedHabitsSection(viewState: viewState),
                    ],

                    // EDITORIAL PRIVACY & ABOUT CARD
                    const SizedBox(height: 22),
                    const KansoSectionHeader('PRIVACY & ABOUT'),
                    const SizedBox(height: 8),
                    const SettingsAboutSection(),

                    const SizedBox(height: 22),
                    const KansoSectionHeader('DANGER ZONE'),
                    const SizedBox(height: 8),
                    const SettingsDangerZone(),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
