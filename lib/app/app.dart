import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/reminders/reminder_launch_handler.dart';
import '../core/router/app_router.dart';
import '../core/theme/kanso_appearance.dart';
import '../core/theme/kanso_theme.dart';
import '../features/habits/presentation/controllers/home_widget_sync_controller.dart';
import '../features/habits/presentation/controllers/reminder_sync_controller.dart';

class KansoApp extends ConsumerWidget {
  const KansoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final appearance = ref.watch(appearanceControllerProvider);
    // Keeps Android's habit and Thinking time reminders up to date.
    ref.watch(reminderSyncProvider);
    // Keeps the home-screen widget's numbers up to date.
    ref.watch(homeWidgetSyncProvider);

    return MaterialApp.router(
      title: 'Kanso',
      debugShowCheckedModeBanner: false,
      themeMode: appearance.appearanceMode.toFlutterThemeMode(),
      theme: KansoTheme.build(
        style: appearance.themeStyle,
        brightness: Brightness.light,
        fontStyle: appearance.fontStyle,
      ),
      darkTheme: KansoTheme.build(
        style: appearance.themeStyle,
        brightness: Brightness.dark,
        fontStyle: appearance.fontStyle,
      ),
      routerConfig: router,
      builder:
          (context, child) =>
              ReminderLaunchHandler(child: child ?? const SizedBox.shrink()),
    );
  }
}
