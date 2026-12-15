import 'package:material_ui/material_ui.dart';

import '../theme/kanso_colors.dart';
import '../theme/kanso_tokens.dart';

/// One option in a [KansoSegmented] control.
class KansoSegment<T> {
  const KansoSegment({required this.value, required this.label, this.icon});

  final T value;
  final String label;
  final IconData? icon;
}

/// Pick-one control (e.g. Light / Dark / Auto, Month / Custom), styled for
/// Kanso on top of Material's [SegmentedButton].
class KansoSegmented<T> extends StatelessWidget {
  const KansoSegmented({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
  });

  final List<KansoSegment<T>> segments;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    return SegmentedButton<T>(
      segments: [
        for (final segment in segments)
          ButtonSegment<T>(
            value: segment.value,
            label: Text(
              segment.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            icon:
                segment.icon == null
                    ? null
                    : Icon(segment.icon, size: KansoIconSize.md),
          ),
      ],
      selected: {selected},
      onSelectionChanged: (values) => onChanged(values.first),
      showSelectedIcon: false,
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(
          Size(0, KansoIconSize.minTapTarget),
        ),
        shape: const WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: KansoRadius.pillAll),
        ),
        side: WidgetStatePropertyAll(BorderSide(color: palette.borderHairline)),
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected)
                  ? palette.invertedSurface
                  : palette.bgSubtle,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected)
                  ? palette.onInvertedSurface
                  : palette.textPrimary,
        ),
      ),
    );
  }
}
