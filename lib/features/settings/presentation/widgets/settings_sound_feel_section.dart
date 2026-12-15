import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/feel/kanso_feel.dart';
import '../../../../core/theme/kanso_colors.dart';
import '../../../../core/theme/kanso_tokens.dart';
import '../../../../core/ui/kanso_ui.dart';

/// Sounds on/off, vibration on/off, and a button to hear each sound.
class SettingsSoundFeelSection extends ConsumerWidget {
  const SettingsSoundFeelSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.kanso;
    final textTheme = Theme.of(context).textTheme;
    final feel = ref.watch(kansoFeelProvider);
    final ctrl = ref.read(kansoFeelProvider.notifier);

    return KansoCard(
      padding: const EdgeInsets.symmetric(vertical: KansoSpace.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SwitchListTile(
            title: const Text('Sounds'),
            subtitle: const Text(
              'Soft paper and wood sounds. When your phone is on silent or '
              'vibrate, Kanso vibrates instead.',
            ),
            value: feel.soundsOn,
            onChanged: (v) => unawaited(ctrl.setSoundsOn(v)),
          ),
          SwitchListTile(
            title: const Text('Vibration'),
            subtitle: const Text('A small tap with each stamp and step'),
            value: feel.hapticsOn,
            onChanged: (v) => unawaited(ctrl.setHapticsOn(v)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              KansoSpace.md,
              KansoSpace.xs,
              KansoSpace.md,
              KansoSpace.xs,
            ),
            child: Text(
              'Hear them',
              style: textTheme.bodySmall?.copyWith(
                color: palette.textSecondary,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              KansoSpace.md,
              0,
              KansoSpace.md,
              KansoSpace.sm,
            ),
            child: Wrap(
              spacing: KansoSpace.xs,
              runSpacing: KansoSpace.xs,
              children: [
                for (final sound in KansoSound.values)
                  OutlinedButton.icon(
                    onPressed: () => unawaited(ctrl.play(sound)),
                    icon: Icon(_iconFor(sound), size: KansoIconSize.sm),
                    label: Text(sound.label),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static IconData _iconFor(KansoSound sound) => switch (sound) {
    KansoSound.tap => Icons.add_rounded,
    KansoSound.stamp => Icons.check_rounded,
    KansoSound.paper => Icons.description_outlined,
    KansoSound.bell => Icons.notifications_none_rounded,
  };
}
