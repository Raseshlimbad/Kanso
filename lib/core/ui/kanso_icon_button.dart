import 'package:material_ui/material_ui.dart';

import '../theme/kanso_colors.dart';
import '../theme/kanso_tokens.dart';

/// Round icon button with a 48dp tap area.
///
/// [tooltip] is required: it is shown on long-press and read aloud by
/// TalkBack, so icon-only buttons are never unlabeled.
class KansoIconButton extends StatelessWidget {
  const KansoIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.isPrimary = false,
    this.showBadge = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  /// Filled with the primary color instead of the card surface.
  final bool isPrimary;

  /// Shows a small dot, e.g. when filters are active.
  final bool showBadge;

  static const double _visualSize = 42;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final bg = isPrimary ? palette.primary : palette.bgCard;
    final fg = isPrimary ? palette.onPrimary : palette.textPrimary;

    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        enabled: onPressed != null,
        child: SizedBox.square(
          dimension: KansoIconSize.minTapTarget,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onPressed,
              child: Center(
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: _visualSize,
                      height: _visualSize,
                      decoration: BoxDecoration(
                        color: bg,
                        shape: BoxShape.circle,
                        border:
                            isPrimary
                                ? null
                                : Border.all(color: palette.borderHairline),
                        boxShadow:
                            palette.isDark
                                ? null
                                : [
                                  BoxShadow(
                                    color: palette.cardShadow,
                                    blurRadius: 10,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                      ),
                      child: Icon(icon, size: KansoIconSize.md, color: fg),
                    ),
                    if (showBadge)
                      Positioned(
                        top: 2,
                        right: 2,
                        child: Container(
                          width: 9,
                          height: 9,
                          decoration: BoxDecoration(
                            color: palette.primary,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: palette.bgCanvas,
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
