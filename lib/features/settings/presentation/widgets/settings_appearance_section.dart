import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/kanso_appearance.dart';
import '../../../../core/theme/kanso_colors.dart';

/// Theme style (Kanso Pastel / Pure Monochrome) and brightness picker.
class SettingsAppearanceSection extends ConsumerWidget {
  const SettingsAppearanceSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.kanso;
    final appearance = ref.watch(appearanceControllerProvider);
    final appearanceCtrl = ref.read(appearanceControllerProvider.notifier);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Visual Theme',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'Choose soft Kanso pastels or pure black & white Pure Monochrome.',
              style: TextStyle(fontSize: 12.5, color: palette.textSecondary),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _ThemeStyleTile(
                    style: KansoThemeStyle.pastel,
                    selected: appearance.themeStyle == KansoThemeStyle.pastel,
                    onTap:
                        () => unawaited(
                          appearanceCtrl.setThemeStyle(KansoThemeStyle.pastel),
                        ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ThemeStyleTile(
                    style: KansoThemeStyle.monochrome,
                    selected:
                        appearance.themeStyle == KansoThemeStyle.monochrome,
                    onTap:
                        () => unawaited(
                          appearanceCtrl.setThemeStyle(
                            KansoThemeStyle.monochrome,
                          ),
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text('Brightness', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              appearance.themeStyle == KansoThemeStyle.monochrome
                  ? 'Inverts pure white and black automatically across Light, Dark, or your device setting.'
                  : 'Switch between airy Light mode, calm Dark Pastel, or follow your device.',
              style: TextStyle(fontSize: 12.5, color: palette.textSecondary),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                for (final mode in KansoAppearanceMode.values) ...[
                  Expanded(
                    child: _BrightnessSegment(
                      mode: mode,
                      selected: appearance.appearanceMode == mode,
                      onTap:
                          () =>
                              unawaited(appearanceCtrl.setAppearanceMode(mode)),
                    ),
                  ),
                  if (mode != KansoAppearanceMode.values.last)
                    const SizedBox(width: 8),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ThemeStyleTile extends StatelessWidget {
  const _ThemeStyleTile({
    required this.style,
    required this.selected,
    required this.onTap,
  });

  final KansoThemeStyle style;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final swatches =
        style == KansoThemeStyle.pastel
            ? const [
              KansoColors.matchaSage,
              KansoColors.powderSky,
              KansoColors.warmPeach,
              KansoColors.softLavender,
            ]
            : const [
              Color(0xFF000000),
              Color(0xFF555555),
              Color(0xFFB5B5B5),
              Color(0xFFFFFFFF),
            ];

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color:
              selected
                  ? palette.primary.withValues(
                    alpha: palette.isDark ? 0.14 : 0.08,
                  )
                  : palette.bgSubtle,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? palette.primary : palette.borderHairline,
            width: selected ? 1.8 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                for (final c in swatches) ...[
                  Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: c,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: palette.borderHairline,
                        width: 0.8,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                ],
                const Spacer(),
                if (selected)
                  Icon(
                    Icons.check_circle_rounded,
                    size: 16,
                    color: palette.primary,
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              style.label,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: palette.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              style.tagline,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11, color: palette.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _BrightnessSegment extends StatelessWidget {
  const _BrightnessSegment({
    required this.mode,
    required this.selected,
    required this.onTap,
  });

  final KansoAppearanceMode mode;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final icon = switch (mode) {
      KansoAppearanceMode.system => Icons.brightness_auto_rounded,
      KansoAppearanceMode.light => Icons.light_mode_outlined,
      KansoAppearanceMode.dark => Icons.dark_mode_outlined,
    };

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: selected ? palette.invertedSurface : palette.bgSubtle,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? palette.invertedSurface : palette.borderHairline,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 18,
              color:
                  selected ? palette.onInvertedSurface : palette.textSecondary,
            ),
            const SizedBox(height: 4),
            Text(
              mode.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color:
                    selected ? palette.onInvertedSurface : palette.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
