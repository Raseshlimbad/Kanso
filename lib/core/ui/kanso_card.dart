import 'package:material_ui/material_ui.dart';

import '../theme/kanso_colors.dart';
import '../theme/kanso_tokens.dart';

/// Standard Kanso card: card surface, hairline border, soft shadow in light
/// themes, and an optional tap ripple.
class KansoCard extends StatelessWidget {
  const KansoCard({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.padding = const EdgeInsets.all(KansoSpace.md),
    this.color,
    this.radius = KansoRadius.lg,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final EdgeInsetsGeometry padding;

  /// Background color. Defaults to the palette's card surface.
  final Color? color;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final borderRadius = BorderRadius.circular(radius);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color ?? palette.bgCard,
        borderRadius: borderRadius,
        border: Border.all(color: palette.borderHairline),
        boxShadow:
            palette.isDark
                ? null
                : [
                  BoxShadow(
                    color: palette.cardShadow,
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: borderRadius,
          onTap: onTap,
          onLongPress: onLongPress,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}
