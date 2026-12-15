import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/kanso_ui.dart';
import '../controllers/habits_controller.dart';
import 'habit_filter_sheet.dart';

/// Row of removable chips showing which Habits filters are on, plus
/// "Clear all". Shown only when at least one filter is active.
class HabitActiveFilters extends StatelessWidget {
  const HabitActiveFilters({
    super.key,
    required this.filter,
    required this.onChanged,
    required this.onClearAll,
  });

  final HabitFilterState filter;
  final ValueChanged<HabitFilterState> onChanged;
  final VoidCallback onClearAll;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        if (filter.status != HabitStatusFilter.all)
          KansoChip(
            label:
                filter.status == HabitStatusFilter.completed
                    ? 'Completed'
                    : 'Remaining',
            onDeleted:
                () => onChanged(filter.copyWith(status: HabitStatusFilter.all)),
          ),
        if (filter.category != null)
          KansoChip(
            label: filter.category!,
            onDeleted: () => onChanged(filter.copyWith(clearCategory: true)),
          ),
        if (filter.type != null)
          KansoChip(
            label: filter.type!.label,
            onDeleted: () => onChanged(filter.copyWith(clearType: true)),
          ),
        if (filter.sortOrder != HabitSortOrder.defaultOrder)
          KansoChip(
            label: habitSortLabel(filter.sortOrder),
            onDeleted:
                () => onChanged(
                  filter.copyWith(sortOrder: HabitSortOrder.defaultOrder),
                ),
          ),
        ActionChip(label: const Text('Clear all'), onPressed: onClearAll),
      ],
    );
  }
}
