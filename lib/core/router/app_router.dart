import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/analytics/presentation/screens/analytics_screen.dart';
import '../../features/habits/presentation/screens/habit_detail_screen.dart';
import '../../features/habits/presentation/screens/habits_screen.dart';
import '../../features/ideas/presentation/screens/ideas_screen.dart';
import '../../features/ideas/presentation/screens/thinking_time_screen.dart';
import '../../features/journal/presentation/screens/journal_screen.dart';
import '../../features/journal/presentation/screens/stamp_book_screen.dart';
import '../../features/settings/presentation/screens/settings_page_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import 'kanso_routes.dart';
import 'shell/kanso_shell_scaffold.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: KansoRoutes.habits,
    routes: [
      GoRoute(
        path: KansoRoutes.settings,
        builder: (context, state) => const SettingsScreen(),
        routes: [
          for (final page in SettingsPage.values)
            GoRoute(
              path: page.path,
              builder: (context, state) => SettingsPageScreen(page: page),
            ),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return KansoShellScaffold(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: KansoRoutes.habits,
                builder: (context, state) => const HabitsScreen(),
                routes: [
                  GoRoute(
                    path: KansoRoutes.habitDetailPattern,
                    builder: (context, state) {
                      final habitId =
                          state.pathParameters[KansoRoutes.habitIdParam] ?? '';
                      return HabitDetailScreen(habitId: habitId);
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: KansoRoutes.ideas,
                builder: (context, state) => const IdeasScreen(),
                routes: [
                  GoRoute(
                    path: KansoRoutes.thinkingPath,
                    builder:
                        (context, state) => ThinkingTimeScreen(
                          startIdeaId:
                              state.uri.queryParameters[KansoRoutes
                                  .ideaIdParam],
                        ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: KansoRoutes.journal,
                builder: (context, state) => const JournalScreen(),
                routes: [
                  GoRoute(
                    path: KansoRoutes.stampBookPath,
                    builder: (context, state) => const StampBookScreen(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: KansoRoutes.analytics,
                builder: (context, state) => const AnalyticsScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
