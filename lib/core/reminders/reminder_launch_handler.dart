import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/ideas/presentation/widgets/idea_dump_sheet.dart';
import '../launch/kanso_launch_action.dart';
import '../router/app_router.dart';
import 'kanso_reminders.dart';

/// Opens what Android asked for when the app starts or comes back to the
/// front: the screen of a tapped reminder (for example Thinking time), a tab
/// or the Dump it here sheet from an app-icon shortcut or the home widget,
/// or text shared from another app.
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
    final action = KansoLaunchAction.parse(route);
    if (action == null || !mounted) return;
    final router = ref.read(appRouterProvider);
    switch (action.kind) {
      case KansoLaunchKind.push:
        unawaited(router.push(action.path));
      case KansoLaunchKind.tab:
        router.go(action.path);
      case KansoLaunchKind.captureIdea:
        router.go(action.path);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final context = router.routerDelegate.navigatorKey.currentContext;
          if (context == null || !context.mounted) return;
          unawaited(showIdeaDumpSheet(context, sharedText: action.sharedText));
        });
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
