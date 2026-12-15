import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../features/habits/presentation/controllers/habits_controller.dart';
import '../../../features/habits/presentation/widgets/habit_form_sheet.dart';
import '../../../features/ideas/presentation/controllers/ideas_controller.dart';
import '../../../features/ideas/presentation/widgets/idea_form_sheet.dart';
import '../../theme/kanso_colors.dart';

/// Opens the universal quick-capture bottom sheet from the shell navigation.
Future<void> showUniversalQuickCaptureSheet(
  BuildContext context,
  WidgetRef ref, {
  required VoidCallback onOpenJournal,
  required VoidCallback onOpenSettings,
}) async {
  final action = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) {
      final palette = sheetContext.kanso;
      final maxSheetHeight = MediaQuery.sizeOf(sheetContext).height * 0.85;
      return ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxSheetHeight),
        child: SafeArea(
          child: SingleChildScrollView(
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
                  style: Theme.of(sheetContext).textTheme.titleLarge,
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
            timeOfDay: result.timeOfDay,
            restDaysPerMonth: result.restDaysPerMonth,
            reminderMinute: result.reminderMinute,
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
      onOpenJournal();
    case 'settings':
      onOpenSettings();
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
              style: TextStyle(fontSize: 12, color: palette.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
