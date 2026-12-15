import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../theme/kanso_colors.dart';
import '../kanso_routes.dart';
import 'floating_pill_nav_bar.dart';
import 'quick_capture_sheet.dart';

/// App frame around the four tabs: floating pill dock on narrow windows,
/// navigation rail from 720dp up, plus the universal quick-capture button.
class KansoShellScaffold extends ConsumerWidget {
  const KansoShellScaffold({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const List<KansoNavDestination> _destinations = [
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
    await showUniversalQuickCaptureSheet(
      context,
      ref,
      onOpenJournal:
          () => _onSelectTab(KansoRoutes.tabIndexOf(KansoRoutes.journal)),
      onOpenSettings: () {
        if (context.mounted) unawaited(context.push(KansoRoutes.settings));
      },
    );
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
          bottomNavigationBar: FloatingPillNavBar(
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
