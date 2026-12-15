import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../core/reminders/reminder_spec.dart';
import '../../../../core/theme/kanso_colors.dart';
import '../../../../core/theme/kanso_tokens.dart';

/// "Reminder" row in the habit form: tap to pick a time, × to turn it off.
class HabitReminderRow extends StatelessWidget {
  const HabitReminderRow({
    super.key,
    required this.minute,
    required this.onPick,
    required this.onClear,
  });

  /// Minutes after midnight, or null when there is no reminder.
  final int? minute;
  final Future<void> Function() onPick;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final textTheme = Theme.of(context).textTheme;
    final current = minute;
    final isOn = current != null;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(KansoRadius.md),
        onTap: () => unawaited(onPick()),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: KansoIconSize.minTapTarget,
          ),
          child: Row(
            children: [
              Icon(
                isOn
                    ? Icons.notifications_active_outlined
                    : Icons.notifications_none_rounded,
                color: isOn ? palette.seal : palette.textSecondary,
              ),
              const SizedBox(width: KansoSpace.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Reminder', style: textTheme.titleMedium),
                    Text(
                      isOn
                          ? 'A gentle nudge at ${formatReminderMinute(current)} '
                              'on its days, unless it is already stamped'
                          : 'Off. Tap to pick a time',
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              if (isOn)
                IconButton(
                  tooltip: 'Turn reminder off',
                  onPressed: onClear,
                  icon: const Icon(Icons.close_rounded),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
