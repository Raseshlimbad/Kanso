import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/reminders/kanso_reminders.dart';
import '../../../../core/reminders/reminder_prompts.dart';
import '../../../../core/theme/kanso_colors.dart';
import '../../../../core/theme/kanso_tokens.dart';
import '../../../../core/ui/kanso_ui.dart';
import '../../../habits/presentation/controllers/habits_controller.dart';

const List<String> _weekdayShort = [
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

/// Notification status, the weekly Thinking time reminder, and a list of
/// the habits that have their own reminder.
class SettingsRemindersSection extends ConsumerStatefulWidget {
  const SettingsRemindersSection({super.key});

  @override
  ConsumerState<SettingsRemindersSection> createState() =>
      _SettingsRemindersSectionState();
}

class _SettingsRemindersSectionState
    extends ConsumerState<SettingsRemindersSection>
    with WidgetsBindingObserver {
  bool? _canNotify;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_checkPermission());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Coming back from Android settings: read the switch again.
    if (state == AppLifecycleState.resumed) unawaited(_checkPermission());
  }

  Future<void> _checkPermission() async {
    final allowed = await ref.read(kansoRemindersProvider).canNotify();
    if (mounted) setState(() => _canNotify = allowed);
  }

  Future<void> _turnOn() async {
    final reminders = ref.read(kansoRemindersProvider);
    final allowed = await reminders.requestPermission();
    if (!allowed) await reminders.openSettings();
    await _checkPermission();
  }

  Future<void> _setThinking(bool value) async {
    await ref.read(thinkingTimeProvider.notifier).setEnabled(value);
    if (value && mounted) await ensureRemindersAllowed(context);
    await _checkPermission();
  }

  Future<void> _pickThinkingTime(int current) async {
    final picked = await pickReminderMinute(context, initialMinute: current);
    if (picked == null) return;
    await ref.read(thinkingTimeProvider.notifier).setMinuteOfDay(picked);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final textTheme = Theme.of(context).textTheme;
    final thinking = ref.watch(thinkingTimeProvider);
    final habits =
        ref.watch(habitsControllerProvider).valueOrNull?.habits ?? const [];
    final withReminder =
        habits.where((h) => h.reminderMinute != null).toList()
          ..sort((a, b) => a.reminderMinute!.compareTo(b.reminderMinute!));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_canNotify == false) ...[
          KansoCard(
            child: Row(
              children: [
                Icon(Icons.notifications_off_outlined, color: palette.seal),
                const SizedBox(width: KansoSpace.sm),
                Expanded(
                  child: Text(
                    'Notifications are off for Kanso, so reminders stay quiet.',
                    style: textTheme.bodyMedium,
                  ),
                ),
                const SizedBox(width: KansoSpace.xs),
                FilledButton(
                  onPressed: () => unawaited(_turnOn()),
                  child: const Text('Turn on'),
                ),
              ],
            ),
          ),
          const SizedBox(height: KansoSpace.lg),
        ],
        const Padding(
          padding: EdgeInsets.only(bottom: KansoSpace.xs),
          child: KansoSectionHeader('THINKING TIME'),
        ),
        KansoCard(
          padding: const EdgeInsets.symmetric(vertical: KansoSpace.xs),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SwitchListTile(
                title: const Text('Weekly Thinking time'),
                subtitle: const Text(
                  'Once a week, a nudge to sit with the ideas you saved',
                ),
                value: thinking.enabled,
                onChanged: (v) => unawaited(_setThinking(v)),
              ),
              if (thinking.enabled) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    KansoSpace.md,
                    KansoSpace.xs,
                    KansoSpace.md,
                    0,
                  ),
                  child: Wrap(
                    spacing: KansoSpace.xs,
                    runSpacing: KansoSpace.xs,
                    children: [
                      for (var day = 1; day <= 7; day++)
                        ChoiceChip(
                          label: Text(_weekdayShort[day - 1]),
                          selected: thinking.weekday == day,
                          onSelected:
                              (_) => unawaited(
                                ref
                                    .read(thinkingTimeProvider.notifier)
                                    .setWeekday(day),
                              ),
                        ),
                    ],
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.schedule_rounded),
                  title: const Text('Time'),
                  trailing: Text(
                    formatReminderMinute(thinking.minuteOfDay),
                    style: textTheme.titleMedium,
                  ),
                  onTap:
                      () => unawaited(_pickThinkingTime(thinking.minuteOfDay)),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: KansoSpace.lg),
        const Padding(
          padding: EdgeInsets.only(bottom: KansoSpace.xs),
          child: KansoSectionHeader('HABIT REMINDERS'),
        ),
        KansoCard(
          padding: const EdgeInsets.symmetric(vertical: KansoSpace.xs),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final habit in withReminder)
                ListTile(
                  leading: const Icon(Icons.notifications_active_outlined),
                  title: Text(habit.name),
                  trailing: Text(
                    formatReminderMinute(habit.reminderMinute!),
                    style: textTheme.titleMedium,
                  ),
                ),
              Padding(
                padding: const EdgeInsets.all(KansoSpace.md),
                child: Text(
                  withReminder.isEmpty
                      ? 'No habit has a reminder yet. Open a habit, tap Edit, '
                          'then Reminder to pick a time.'
                      : 'To change one, open the habit and tap Edit. A habit '
                          'that is already stamped or resting stays quiet '
                          'that day. Reminders may arrive a few minutes late '
                          'to save battery.',
                  style: textTheme.bodySmall?.copyWith(
                    color: palette.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
