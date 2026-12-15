import 'package:material_ui/material_ui.dart';

import 'kanso_reminders.dart';

/// Opens the clock picker. Returns minutes after midnight, or null when
/// the picker was dismissed.
Future<int?> pickReminderMinute(
  BuildContext context, {
  int? initialMinute,
}) async {
  final start = initialMinute ?? 8 * 60;
  final picked = await showTimePicker(
    context: context,
    initialTime: TimeOfDay(hour: start ~/ 60, minute: start % 60),
    helpText: 'Remind me at',
  );
  if (picked == null) return null;
  return picked.hour * 60 + picked.minute;
}

/// Asks Android for notification permission if needed. When it stays
/// off, shows a snackbar with a shortcut to the phone's settings.
Future<bool> ensureRemindersAllowed(
  BuildContext context, {
  KansoReminders reminders = const KansoReminders(),
}) async {
  final allowed = await reminders.requestPermission();
  if (!allowed && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text(
          'Notifications are off for Kanso, so reminders will stay quiet.',
        ),
        action: SnackBarAction(
          label: 'Turn on',
          onPressed: () => reminders.openSettings(),
        ),
      ),
    );
  }
  return allowed;
}
