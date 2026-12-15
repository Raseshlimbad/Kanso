import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/kanso_appearance.dart';
import '../../../../core/theme/kanso_colors.dart';

/// Grid of the 8 switchable launcher icons.
class SettingsAppIconSection extends ConsumerWidget {
  const SettingsAppIconSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.kanso;
    final appearance = ref.watch(appearanceControllerProvider);
    final appearanceCtrl = ref.read(appearanceControllerProvider.notifier);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Pick a monochrome or pastel home screen icon.',
              style: TextStyle(fontSize: 12.5, color: palette.textSecondary),
            ),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: KansoAppIcon.values.length,
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 96,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 0.82,
              ),
              itemBuilder: (context, index) {
                final icon = KansoAppIcon.values[index];
                final selected = appearance.appIcon == icon;
                return _AppIconTile(
                  icon: icon,
                  selected: selected,
                  onTap: () async {
                    await appearanceCtrl.setAppIcon(icon);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'App icon set to ${icon.label} (launcher may take a moment to refresh)',
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _AppIconTile extends StatelessWidget {
  const _AppIconTile({
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final KansoAppIcon icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 50,
                height: 50,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: icon.backgroundColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: selected ? palette.primary : palette.borderHairline,
                    width: selected ? 2.4 : 1,
                  ),
                ),
                child: Column(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Expanded(
                            child: _MiniBlock(
                              icon.isMultiPastel
                                  ? KansoColors.matchaSage
                                  : icon.foregroundColor,
                            ),
                          ),
                          const SizedBox(width: 3),
                          Expanded(
                            child: _MiniBlock(
                              icon.isMultiPastel
                                  ? KansoColors.softLavender
                                  : icon.foregroundColor.withValues(
                                    alpha: 0.65,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 3),
                    Expanded(
                      child: Row(
                        children: [
                          Expanded(
                            child: _MiniBlock(
                              icon.isMultiPastel
                                  ? KansoColors.warmPeach
                                  : icon.foregroundColor.withValues(
                                    alpha: 0.65,
                                  ),
                            ),
                          ),
                          const SizedBox(width: 3),
                          Expanded(
                            child: _MiniBlock(
                              icon.isMultiPastel
                                  ? KansoColors.powderSky
                                  : icon.foregroundColor.withValues(
                                    alpha: 0.32,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (selected)
                Positioned(
                  right: -4,
                  top: -4,
                  child: Container(
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      color: palette.primary,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.check_rounded,
                      size: 12,
                      color: palette.onPrimary,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            icon.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? palette.textPrimary : palette.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniBlock extends StatelessWidget {
  const _MiniBlock(this.color);

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }
}
