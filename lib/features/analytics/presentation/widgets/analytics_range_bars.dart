import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/kanso_colors.dart';
import '../controllers/analytics_controller.dart';

class AnalyticsMonthBar extends StatelessWidget {
  const AnalyticsMonthBar({
    super.key,
    required this.year,
    required this.month,
    required this.onShiftMonth,
    required this.onTapPicker,
  });

  final int year;
  final int month;
  final ValueChanged<int> onShiftMonth;
  final VoidCallback onTapPicker;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final now = DateTime.now();
    final isCurrentMonth = year == now.year && month >= now.month;
    final label = DateFormat('MMMM yyyy').format(DateTime(year, month, 1));

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          children: [
            IconButton(
              tooltip: 'Previous month',
              onPressed: () => onShiftMonth(-1),
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: onTapPicker,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 20,
                        color: palette.textSecondary,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            IconButton(
              tooltip: 'Next month',
              onPressed: isCurrentMonth ? null : () => onShiftMonth(1),
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ],
        ),
      ),
    );
  }
}

class AnalyticsCustomRangeBar extends StatelessWidget {
  const AnalyticsCustomRangeBar({
    super.key,
    required this.filter,
    required this.onSelectPreset,
    required this.onSelectYtd,
    required this.onOpenRangePicker,
  });

  final AnalyticsFilterState filter;
  final void Function(int days, String label) onSelectPreset;
  final VoidCallback onSelectYtd;
  final VoidCallback onOpenRangePicker;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final accent = palette.resolveAccent(KansoColors.powderSky);
    final rangeLabel =
        '${DateFormat('MMM d, y').format(filter.customStart)} – ${DateFormat('MMM d, y').format(filter.customEnd)}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final preset in const [
                (7, '7D'),
                (14, '14D'),
                (30, '30D'),
                (90, '90D'),
              ])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(preset.$2),
                    selected: filter.activePreset == preset.$2,
                    onSelected: (_) => onSelectPreset(preset.$1, preset.$2),
                  ),
                ),
              ChoiceChip(
                label: const Text('YTD'),
                selected: filter.activePreset == 'YTD',
                onSelected: (_) => onSelectYtd(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Card(
          margin: EdgeInsets.zero,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: onOpenRangePicker,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Icon(Icons.date_range_rounded, size: 18, color: accent),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      rangeLabel,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    'Change',
                    style: TextStyle(
                      fontSize: 12,
                      color: accent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
