import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/kanso_colors.dart';
import '../../../../core/theme/kanso_dyes.dart';

/// 7-day vertical bar chart highlighting your strongest day of the week.
class WeekdayRhythmChart extends StatelessWidget {
  const WeekdayRhythmChart({
    super.key,
    required this.weekdayRates,
    required this.bestWeekday,
  });

  final Map<int, double> weekdayRates;
  final int? bestWeekday;

  static const _labels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  /// One natural dye per weekday in Kanso Ink.
  static const _dyes = [
    KansoDyes.indigo,
    KansoDyes.teaGreen,
    KansoDyes.persimmon,
    KansoDyes.gold,
    KansoDyes.plum,
    KansoDyes.blossom,
    KansoDyes.celadon,
  ];

  @override
  Widget build(BuildContext context) {
    // Taller at large text sizes so the % labels above the bars fit.
    return SizedBox(
      height: 106 + MediaQuery.textScalerOf(context).scale(18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var day = 1; day <= 7; day++)
            Expanded(
              child: _WeekdayBar(
                dye: _dyes[day - 1],
                label: _labels[day - 1],
                rate: (weekdayRates[day] ?? 0.0).clamp(0.0, 1.0),
                isBest: bestWeekday == day,
              ),
            ),
        ],
      ),
    );
  }
}

class _WeekdayBar extends StatelessWidget {
  const _WeekdayBar({
    required this.dye,
    required this.label,
    required this.rate,
    required this.isBest,
  });

  final Color dye;
  final String label;
  final double rate;
  final bool isBest;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final percent = (rate * 100).round();
    final bestColor = palette.resolveAccent(KansoColors.buttercream);
    final normalColor = palette.resolveAccent(KansoColors.matchaSage);
    final barColor =
        palette.isInk
            ? palette.resolveAccent(dye)
            : (isBest ? bestColor : normalColor);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          // Narrow column: shrink "100%" rather than wrap it.
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              percent > 0 ? '$percent%' : '–',
              maxLines: 1,
              style: TextStyle(
                fontSize: 12,
                color: isBest ? bestColor : palette.textSecondary,
                fontWeight: isBest ? FontWeight.w700 : FontWeight.w400,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                width: 22,
                height: double.infinity,
                decoration: BoxDecoration(
                  color: palette.bgSubtle,
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.bottomCenter,
                child: FractionallySizedBox(
                  heightFactor: rate == 0 ? 0.04 : rate.clamp(0.08, 1.0),
                  widthFactor: 1,
                  child: Container(
                    decoration: BoxDecoration(
                      color:
                          rate == 0
                              ? palette.borderHairline
                              : barColor.withValues(
                                alpha: isBest ? 0.95 : 0.55,
                              ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isBest ? FontWeight.w700 : FontWeight.w500,
              color: isBest ? bestColor : palette.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
