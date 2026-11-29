import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/analytics/presentation/analytics_screen.dart';
import '../../features/habits/presentation/habit_detail_screen.dart';
import '../../features/habits/presentation/habits_controller.dart';
import '../../features/habits/presentation/habits_screen.dart';
import '../../features/habits/presentation/widgets/habit_form_sheet.dart';
import '../../features/ideas/presentation/ideas_controller.dart';
import '../../features/ideas/presentation/ideas_screen.dart';
import '../../features/ideas/presentation/widgets/idea_form_sheet.dart';
import '../../features/journal/presentation/journal_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../theme/kanso_colors.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/habits',
    routes: [
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return _KansoShellScaffold(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/habits',
                builder: (context, state) => const HabitsScreen(),
                routes: [
                  GoRoute(
                    path: ':habitId',
                    builder: (context, state) {
                      final habitId = state.pathParameters['habitId'] ?? '';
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
                path: '/ideas',
                builder: (context, state) => const IdeasScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/journal',
                builder: (context, state) => const JournalScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/analytics',
                builder: (context, state) => const AnalyticsScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});

class _KansoShellScaffold extends ConsumerWidget {
  const _KansoShellScaffold({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const _destinations = [
    (
      label: 'Habits',
      icon: Icons.grid_view_outlined,
      selectedIcon: Icons.grid_view_rounded,
    ),
    (
      label: 'Ideas',
      icon: Icons.lightbulb_outline_rounded,
      selectedIcon: Icons.lightbulb_rounded,
    ),
    (
      label: 'Journal',
      icon: Icons.auto_stories_outlined,
      selectedIcon: Icons.auto_stories_rounded,
    ),
    (
      label: 'Analytics',
      icon: Icons.bar_chart_rounded,
      selectedIcon: Icons.bar_chart_rounded,
    ),
  ];

  void _onSelectTab(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  Future<void> _openUniversalQuickSheet(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (sheetContext) {
        final palette = sheetContext.kanso;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: palette.borderHairline,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'quick actions.',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _QuickSheetTile(
                        icon: Icons.check_circle_outline_rounded,
                        label: 'New Habit',
                        subtitle: 'Track a rhythm',
                        onTap: () => Navigator.of(sheetContext).pop('habit'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _QuickSheetTile(
                        icon: Icons.lightbulb_outline_rounded,
                        label: 'Quick Idea',
                        subtitle: 'Dump a thought',
                        onTap: () => Navigator.of(sheetContext).pop('idea'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _QuickSheetTile(
                        icon: Icons.auto_stories_outlined,
                        label: 'Journal',
                        subtitle: 'Reflect today',
                        onTap: () => Navigator.of(sheetContext).pop('journal'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _QuickSheetTile(
                        icon: Icons.settings_outlined,
                        label: 'Settings',
                        subtitle: 'Themes & fonts',
                        onTap: () => Navigator.of(sheetContext).pop('settings'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    if (action == null || !context.mounted) return;
    switch (action) {
      case 'habit':
        final result = await showHabitFormSheet(context);
        if (result == null) return;
        await ref
            .read(habitsControllerProvider.notifier)
            .createHabit(
              name: result.name,
              description: result.description,
              iconName: result.iconName,
              colorHex: result.colorHex,
              parameterType: result.parameterType,
              targetValue: result.targetValue,
              unit: result.unit,
              category: result.category,
            );
      case 'idea':
        final tags =
            ref.read(ideasControllerProvider).valueOrNull?.allTags ?? const [];
        final result = await showIdeaFormSheet(context, suggestedTags: tags);
        if (result == null) return;
        await ref
            .read(ideasControllerProvider.notifier)
            .createIdea(
              title: result.title,
              content: result.content,
              colorHex: result.colorHex,
              tags: result.tags,
              isPinned: result.isPinned,
            );
      case 'journal':
        _onSelectTab(2);
      case 'settings':
        if (context.mounted) unawaited(context.push('/settings'));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.kanso;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 720;

        if (isWide) {
          return Scaffold(
            body: SafeArea(
              child: Row(
                children: [
                  NavigationRail(
                    backgroundColor: palette.bgCard,
                    indicatorColor:
                        palette.isMonochrome
                            ? palette.invertedSurface
                            : palette.primary.withValues(alpha: 0.18),
                    selectedIconTheme: IconThemeData(
                      color:
                          palette.isMonochrome
                              ? palette.onInvertedSurface
                              : palette.primary,
                    ),
                    unselectedIconTheme: IconThemeData(
                      color: palette.textSecondary,
                    ),
                    selectedLabelTextStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: palette.textPrimary,
                    ),
                    unselectedLabelTextStyle: TextStyle(
                      fontSize: 12,
                      color: palette.textSecondary,
                    ),
                    leading: Padding(
                      padding: const EdgeInsets.only(top: 8, bottom: 12),
                      child: FloatingActionButton.small(
                        heroTag: 'rail_quick_add',
                        backgroundColor: palette.primary,
                        foregroundColor: palette.onPrimary,
                        onPressed:
                            () => unawaited(
                              _openUniversalQuickSheet(context, ref),
                            ),
                        child: const Icon(Icons.add_rounded),
                      ),
                    ),
                    selectedIndex: navigationShell.currentIndex,
                    onDestinationSelected: _onSelectTab,
                    labelType: NavigationRailLabelType.all,
                    destinations: [
                      for (final d in _destinations)
                        NavigationRailDestination(
                          icon: Icon(d.icon),
                          selectedIcon: Icon(d.selectedIcon),
                          label: Text(d.label),
                        ),
                    ],
                  ),
                  VerticalDivider(width: 1, color: palette.borderHairline),
                  Expanded(child: navigationShell),
                ],
              ),
            ),
          );
        }

        return Scaffold(
          extendBody: true,
          body: navigationShell,
          bottomNavigationBar: _FloatingPillNavBar(
            selectedIndex: navigationShell.currentIndex,
            destinations: _destinations,
            onSelect: _onSelectTab,
            onQuickAction:
                () => unawaited(_openUniversalQuickSheet(context, ref)),
          ),
        );
      },
    );
  }
}

/// FocusPilot + HabitKit inspired floating pill dock with universal `+` launcher.
class _FloatingPillNavBar extends StatelessWidget {
  const _FloatingPillNavBar({
    required this.selectedIndex,
    required this.destinations,
    required this.onSelect,
    required this.onQuickAction,
  });

  final int selectedIndex;
  final List<({String label, IconData icon, IconData selectedIcon})>
  destinations;
  final ValueChanged<int> onSelect;
  final VoidCallback onQuickAction;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(14, 0, 14, 12),
      child: Center(
        heightFactor: 1,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 440),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          decoration: BoxDecoration(
            color: palette.bgElevated,
            borderRadius: BorderRadius.circular(32),
            border: Border.all(color: palette.borderHairline, width: 1),
            boxShadow: [
              BoxShadow(
                color: palette.cardShadow,
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              for (var i = 0; i < destinations.length; i++)
                Expanded(
                  child: _PillNavItem(
                    label: destinations[i].label,
                    icon:
                        i == selectedIndex
                            ? destinations[i].selectedIcon
                            : destinations[i].icon,
                    selected: i == selectedIndex,
                    onTap: () => onSelect(i),
                  ),
                ),
              const SizedBox(width: 4),
              Tooltip(
                message: 'Quick capture',
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: onQuickAction,
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: palette.invertedSurface,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.add_rounded,
                        size: 22,
                        color: palette.onInvertedSurface,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PillNavItem extends StatelessWidget {
  const _PillNavItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final activeBg =
        palette.isMonochrome
            ? palette.invertedSurface
            : palette.primary.withValues(alpha: palette.isDark ? 0.18 : 0.14);
    final activeFg =
        palette.isMonochrome ? palette.onInvertedSurface : palette.primary;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          decoration: BoxDecoration(
            color: selected ? activeBg : Colors.transparent,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 19,
                color: selected ? activeFg : palette.textSecondary,
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? activeFg : palette.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickSheetTile extends StatelessWidget {
  const _QuickSheetTile({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: palette.bgSubtle,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: palette.borderHairline),
        ),
        child: Column(
          children: [
            Icon(icon, size: 26, color: palette.textPrimary),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: palette.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(fontSize: 11.5, color: palette.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
