import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/kanso_colors.dart';
import '../../domain/habit.dart';
import '../controllers/habits_controller.dart';

/// Short label for a sort order, used in chips and the filter sheet.
String habitSortLabel(HabitSortOrder order) {
  return switch (order) {
    HabitSortOrder.defaultOrder => 'Default',
    HabitSortOrder.nameAsc => 'Name A–Z',
    HabitSortOrder.longestStreak => 'Streak',
    HabitSortOrder.remainingFirst => 'Remaining first',
  };
}

/// Opens the Habits "filter & sort" sheet and applies the choice to
/// [habitFilterProvider] when the user taps Apply.
Future<void> showHabitFilterSheet(BuildContext context, WidgetRef ref) async {
  final current = ref.read(habitFilterProvider);
  var status = current.status;
  var type = current.type;
  var category = current.category;
  var sort = current.sortOrder;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) {
      return StatefulBuilder(
        builder: (context, setSheetState) {
          final palette = context.kanso;
          final maxSheetHeight = MediaQuery.sizeOf(context).height * 0.85;
          return ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxSheetHeight),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 38,
                        height: 4,
                        decoration: BoxDecoration(
                          color: palette.borderHairline,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Text(
                          'filter & sort.',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: () {
                            setSheetState(() {
                              status = HabitStatusFilter.all;
                              type = null;
                              category = null;
                              sort = HabitSortOrder.defaultOrder;
                            });
                          },
                          child: const Text('Reset'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Flexible(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'STATUS',
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              children: [
                                ChoiceChip(
                                  label: const Text('All'),
                                  selected: status == HabitStatusFilter.all,
                                  onSelected:
                                      (_) => setSheetState(
                                        () => status = HabitStatusFilter.all,
                                      ),
                                ),
                                ChoiceChip(
                                  label: const Text('Remaining'),
                                  selected:
                                      status == HabitStatusFilter.remaining,
                                  onSelected:
                                      (_) => setSheetState(
                                        () =>
                                            status =
                                                HabitStatusFilter.remaining,
                                      ),
                                ),
                                ChoiceChip(
                                  label: const Text('Completed'),
                                  selected:
                                      status == HabitStatusFilter.completed,
                                  onSelected:
                                      (_) => setSheetState(
                                        () =>
                                            status =
                                                HabitStatusFilter.completed,
                                      ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'CATEGORY',
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                ChoiceChip(
                                  label: const Text('All'),
                                  selected: category == null,
                                  onSelected:
                                      (_) =>
                                          setSheetState(() => category = null),
                                ),
                                for (final cat in habitCategoryPresets)
                                  ChoiceChip(
                                    label: Text(cat),
                                    selected: category == cat,
                                    onSelected:
                                        (_) =>
                                            setSheetState(() => category = cat),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'TYPE',
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                ChoiceChip(
                                  label: const Text('Any'),
                                  selected: type == null,
                                  onSelected:
                                      (_) => setSheetState(() => type = null),
                                ),
                                for (final pType in HabitParameterType.values)
                                  ChoiceChip(
                                    label: Text(pType.label),
                                    selected: type == pType,
                                    onSelected:
                                        (_) =>
                                            setSheetState(() => type = pType),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'SORT BY',
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                for (final option in HabitSortOrder.values)
                                  ChoiceChip(
                                    label: Text(habitSortLabel(option)),
                                    selected: sort == option,
                                    onSelected:
                                        (_) =>
                                            setSheetState(() => sort = option),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: palette.primary,
                          foregroundColor: palette.onPrimary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                        onPressed: () {
                          ref
                              .read(habitFilterProvider.notifier)
                              .state = HabitFilterState(
                            status: status,
                            type: type,
                            category: category,
                            sortOrder: sort,
                          );
                          Navigator.of(sheetContext).pop();
                        },
                        child: const Text(
                          'Apply',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    },
  );
}
