import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/kanso_colors.dart';

const _monthShortNames = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// Year + 12-month grid dialog. Future months are disabled. Returns the
/// first day of the picked month, or null if dismissed.
Future<DateTime?> showMonthYearPickerDialog(
  BuildContext context, {
  required int selectedYear,
  required int selectedMonth,
}) async {
  var pickedYear = selectedYear;
  final now = DateTime.now();

  final chosen = await showDialog<DateTime>(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, setDialogState) {
          final palette = context.kanso;
          final accent = palette.resolveAccent(KansoColors.powderSky);
          return AlertDialog(
            title: Row(
              children: [
                IconButton(
                  tooltip: 'Previous year',
                  onPressed: () => setDialogState(() => pickedYear--),
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                Expanded(
                  child: Center(
                    child: Text(
                      '$pickedYear',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Next year',
                  onPressed:
                      pickedYear >= now.year
                          ? null
                          : () => setDialogState(() => pickedYear++),
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
            content: SizedBox(
              width: 280,
              child: GridView.builder(
                shrinkWrap: true,
                itemCount: 12,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 2.1,
                ),
                itemBuilder: (context, index) {
                  final month = index + 1;
                  final isFuture =
                      pickedYear > now.year ||
                      (pickedYear == now.year && month > now.month);
                  final isSelected =
                      pickedYear == selectedYear && month == selectedMonth;

                  return InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap:
                        isFuture
                            ? null
                            : () => Navigator.of(
                              dialogContext,
                            ).pop(DateTime(pickedYear, month, 1)),
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color:
                            isSelected
                                ? accent.withValues(alpha: 0.18)
                                : palette.bgSubtle,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isSelected ? accent : palette.borderHairline,
                        ),
                      ),
                      child: Text(
                        _monthShortNames[index],
                        style: TextStyle(
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w500,
                          color:
                              isFuture
                                  ? palette.textMuted
                                  : (isSelected ? accent : palette.textPrimary),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        },
      );
    },
  );
  return chosen;
}
