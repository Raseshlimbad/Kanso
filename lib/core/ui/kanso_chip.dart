import 'package:material_ui/material_ui.dart';

import '../theme/kanso_colors.dart';
import '../theme/kanso_tokens.dart';

/// Kanso chip for tags and filters.
///
/// - With [onSelected]: a toggle chip (e.g. a tag filter).
/// - With [onDeleted]: a removable chip (e.g. an active filter).
/// - With neither: a read-only label.
///
/// Built on Material's [RawChip], so it keeps a 48dp tap area and correct
/// TalkBack semantics even though it looks compact.
class KansoChip extends StatelessWidget {
  const KansoChip({
    super.key,
    required this.label,
    this.icon,
    this.selected = false,
    this.onSelected,
    this.onDeleted,
  });

  final String label;
  final IconData? icon;
  final bool selected;
  final ValueChanged<bool>? onSelected;
  final VoidCallback? onDeleted;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final fg = selected ? palette.onInvertedSurface : palette.textPrimary;
    return RawChip(
      label: Text(label),
      labelStyle: Theme.of(
        context,
      ).textTheme.labelMedium?.copyWith(color: fg, fontWeight: FontWeight.w600),
      avatar:
          icon == null ? null : Icon(icon, size: KansoIconSize.sm, color: fg),
      selected: selected,
      onSelected: onSelected,
      onDeleted: onDeleted,
      deleteIconColor: fg,
      showCheckmark: false,
      backgroundColor: palette.bgCard,
      selectedColor: palette.invertedSurface,
      side: BorderSide(
        color: selected ? palette.invertedSurface : palette.borderHairline,
      ),
      shape: const RoundedRectangleBorder(borderRadius: KansoRadius.pillAll),
      materialTapTargetSize: MaterialTapTargetSize.padded,
    );
  }
}
