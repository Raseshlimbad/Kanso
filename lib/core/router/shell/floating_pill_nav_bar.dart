import 'package:material_ui/material_ui.dart';

import '../../theme/kanso_colors.dart';

/// One bottom-navigation / rail destination.
typedef KansoNavDestination =
    ({String label, IconData icon, IconData selectedIcon});

/// Tactile floating pill dock with universal `+` launcher.
class FloatingPillNavBar extends StatelessWidget {
  const FloatingPillNavBar({
    super.key,
    required this.selectedIndex,
    required this.destinations,
    required this.onSelect,
    required this.onQuickAction,
  });

  final int selectedIndex;
  final List<KansoNavDestination> destinations;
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
                        color:
                            palette.isInk
                                ? palette.seal
                                : palette.invertedSurface,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.add_rounded,
                        size: 22,
                        color:
                            palette.isInk
                                ? palette.onPrimary
                                : palette.onInvertedSurface,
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
                  fontSize: 12,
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
