import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/reminders/kanso_reminders.dart';
import '../../../../core/utils/date_key.dart';
import '../../domain/habit_reminders.dart';
import 'habits_controller.dart';

/// Keeps Android's scheduled reminders in step with the habits and the
/// Thinking time setting. Watch it once near the app root.
final reminderSyncProvider = Provider<void>((ref) {
  List<ReminderSpec>? lastSent;

  void push() {
    final view = ref.read(habitsControllerProvider).valueOrNull;
    if (view == null) return;
    final thinking = ref.read(thinkingTimeProvider).toSpec();
    final specs = [
      ...buildHabitReminders(
        habits: view.habits,
        logsByHabit: view.logsByHabit,
        todayKey: DateKey.today(),
      ),
      if (thinking != null) thinking,
    ];
    if (lastSent != null && listEquals(lastSent, specs)) return;
    lastSent = specs;
    unawaited(ref.read(kansoRemindersProvider).sync(specs));
  }

  ref.listen(habitsControllerProvider, (_, _) => push());
  ref.listen(thinkingTimeProvider, (_, _) => push());
  push();
});
