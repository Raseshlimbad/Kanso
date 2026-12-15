import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/home_widget/kanso_home_widget.dart';
import '../../../ideas/presentation/controllers/seed_of_the_day_controller.dart';
import '../../domain/habit_day_summary.dart';
import 'habits_controller.dart';

/// Keeps the home-screen widget in step with today's rituals and the seed
/// of the day. Watch it once near the app root.
final homeWidgetSyncProvider = Provider<void>((ref) {
  HomeWidgetData? lastSent;

  void push() {
    final view = ref.read(habitsControllerProvider).valueOrNull;
    if (view == null) return;
    final summary = habitDaySummary(
      habits: view.habits,
      logsByHabit: view.logsByHabit,
      today: DateTime.now(),
    );
    final seed = ref.read(seedOfTheDayProvider).valueOrNull;
    final data = HomeWidgetData(
      stamped: summary.stamped,
      due: summary.due,
      seedTitle: seed?.title ?? '',
    );
    if (data == lastSent) return;
    lastSent = data;
    unawaited(ref.read(kansoHomeWidgetProvider).update(data));
  }

  ref.listen(habitsControllerProvider, (_, _) => push());
  ref.listen(seedOfTheDayProvider, (_, _) => push());
  push();
});
