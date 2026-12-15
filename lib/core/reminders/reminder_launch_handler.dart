import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../router/app_router.dart';
import 'kanso_reminders.dart';

/// Opens the screen a tapped reminder asked for (for example Thinking
/// time), when the app starts or comes back to the front.
class ReminderLaunchHandler extends ConsumerStatefulWidget {
  const ReminderLaunchHandler({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<ReminderLaunchHandler> createState() =>
      _ReminderLaunchHandlerState();
}

class _ReminderLaunchHandlerState extends ConsumerState<ReminderLaunchHandler>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_check());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(_check());
  }

  Future<void> _check() async {
    final route = await ref.read(kansoRemindersProvider).takeLaunchRoute();
    if (route == null || !route.startsWith('/') || !mounted) return;
    unawaited(ref.read(appRouterProvider).push(route));
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
