import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/router/app_router.dart';
import '../core/theme/kanso_theme.dart';

class KansoApp extends ConsumerWidget {
  const KansoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'Kanso',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      darkTheme: KansoTheme.dark(),
      routerConfig: router,
    );
  }
}
