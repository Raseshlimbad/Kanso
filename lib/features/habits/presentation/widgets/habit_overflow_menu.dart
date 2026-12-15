import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/kanso_colors.dart';

enum _HabitAction { edit, archive, delete }

/// The ⋮ menu in the app bar: Edit, Archive and Delete.
class HabitOverflowMenu extends StatelessWidget {
  const HabitOverflowMenu({
    super.key,
    required this.onEdit,
    required this.onArchive,
    required this.onDelete,
  });

  final VoidCallback onEdit;
  final VoidCallback onArchive;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    return PopupMenuButton<_HabitAction>(
      tooltip: 'More options',
      icon: const Icon(Icons.more_vert_rounded),
      onSelected:
          (action) => switch (action) {
            _HabitAction.edit => onEdit(),
            _HabitAction.archive => onArchive(),
            _HabitAction.delete => onDelete(),
          },
      itemBuilder:
          (context) => [
            const PopupMenuItem(
              value: _HabitAction.edit,
              child: ListTile(
                leading: Icon(Icons.edit_outlined),
                title: Text('Edit habit'),
              ),
            ),
            const PopupMenuItem(
              value: _HabitAction.archive,
              child: ListTile(
                leading: Icon(Icons.archive_outlined),
                title: Text('Archive habit'),
              ),
            ),
            PopupMenuItem(
              value: _HabitAction.delete,
              child: ListTile(
                leading: Icon(
                  Icons.delete_outline_rounded,
                  color: palette.danger,
                ),
                title: Text(
                  'Delete habit',
                  style: TextStyle(color: palette.danger),
                ),
              ),
            ),
          ],
    );
  }
}
