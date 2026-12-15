import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/kanso_colors.dart';
import '../../../../core/theme/kanso_tokens.dart';
import '../../../../core/ui/kanso_ui.dart';
import '../controllers/settings_controller.dart';
import 'settings_page_screen.dart';

/// Main Settings list: one row per sub-page.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final archivedCount =
        ref
            .watch(settingsControllerProvider)
            .valueOrNull
            ?.archivedHabits
            .length;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings & Backup')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                KansoSpace.md,
                KansoSpace.xs,
                KansoSpace.md,
                KansoSpace.xxl,
              ),
              children: [
                for (final page in SettingsPage.values) ...[
                  _SettingsPageTile(
                    page: page,
                    trailingCount:
                        page == SettingsPage.archived ? archivedCount : null,
                  ),
                  const SizedBox(height: KansoSpace.xs),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SettingsPageTile extends StatelessWidget {
  const _SettingsPageTile({required this.page, this.trailingCount});

  final SettingsPage page;
  final int? trailingCount;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final textTheme = Theme.of(context).textTheme;
    return KansoCard(
      padding: const EdgeInsets.symmetric(
        horizontal: KansoSpace.md,
        vertical: KansoSpace.sm,
      ),
      onTap: () => context.push(page.route),
      child: Row(
        children: [
          Icon(page.icon, color: palette.textSecondary),
          const SizedBox(width: KansoSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(page.title, style: textTheme.titleMedium),
                Text(
                  page.subtitle,
                  style: textTheme.bodySmall?.copyWith(
                    color: palette.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (trailingCount != null && trailingCount! > 0) ...[
            KansoChip(label: '$trailingCount'),
            const SizedBox(width: KansoSpace.xs),
          ],
          Icon(Icons.chevron_right_rounded, color: palette.textSecondary),
        ],
      ),
    );
  }
}
