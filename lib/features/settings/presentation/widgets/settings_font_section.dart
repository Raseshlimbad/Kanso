import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/kanso_appearance.dart';
import '../../../../core/theme/kanso_colors.dart';

/// The 5 bundled font styles with live previews.
class SettingsFontSection extends ConsumerWidget {
  const SettingsFontSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appearance = ref.watch(appearanceControllerProvider);
    final appearanceCtrl = ref.read(appearanceControllerProvider.notifier);
    return Card(
      margin: EdgeInsets.zero,
      child: Column(
        children: [
          for (var i = 0; i < KansoFontStyle.values.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            _FontOptionTile(
              font: KansoFontStyle.values[i],
              selected: appearance.fontStyle == KansoFontStyle.values[i],
              onTap:
                  () => unawaited(
                    appearanceCtrl.setFontStyle(KansoFontStyle.values[i]),
                  ),
            ),
          ],
        ],
      ),
    );
  }
}

class _FontOptionTile extends StatelessWidget {
  const _FontOptionTile({
    required this.font,
    required this.selected,
    required this.onTap,
  });

  final KansoFontStyle font;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final preview = KansoTypography.previewStyle(
      font,
      TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: palette.textPrimary,
      ),
    );

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      onTap: onTap,
      leading: Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? palette.invertedSurface : palette.bgSubtle,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          'Aa',
          style: KansoTypography.previewStyle(
            font,
            TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: selected ? palette.onInvertedSurface : palette.textPrimary,
            ),
          ),
        ),
      ),
      title: Row(
        children: [
          Text(
            font.label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: palette.textPrimary,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              font.previewSample,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
              style: preview.copyWith(
                fontSize: 13.5,
                color: palette.textSecondary,
              ),
            ),
          ),
        ],
      ),
      subtitle: Text(
        font.subtitle,
        style: TextStyle(fontSize: 11.5, color: palette.textSecondary),
      ),
      trailing: Icon(
        selected ? Icons.check_circle_rounded : Icons.circle_outlined,
        size: 20,
        color: selected ? palette.primary : palette.textMuted,
      ),
    );
  }
}
