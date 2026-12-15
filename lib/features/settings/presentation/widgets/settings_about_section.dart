import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/kanso_colors.dart';
import 'settings_actions.dart';

/// "private & offline." card with the privacy principles and app version.
class SettingsAboutSection extends ConsumerWidget {
  const SettingsAboutSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.kanso;
    return Card(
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
            const _PrivacyLine('02.', 'It stays on your device'),
            const SizedBox(height: 6),
            const _PrivacyLine('03.', 'Only you have access to it'),
            const SizedBox(height: 14),
            Text(
              'Kanso v1.2.0 · com.rasesh.kanso · Android 17 (API 37)',
              style: TextStyle(fontSize: 12, color: palette.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Reset All Data" row, guarded by a confirmation dialog.
class SettingsDangerZone extends ConsumerWidget {
  const SettingsDangerZone({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.kanso;
    return Card(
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
          style: TextStyle(color: palette.danger, fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          'Permanently erase all habits, logs, ideas, and journals',
          style: TextStyle(fontSize: 12, color: palette.textSecondary),
        ),
        onTap: () => unawaited(confirmResetAllData(context, ref)),
      ),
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
