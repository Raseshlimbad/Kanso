import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/features/analytics/presentation/widgets/consistency_ring.dart';
import 'package:kanso/features/analytics/presentation/widgets/daily_trend_chart.dart';
import 'package:kanso/features/analytics/presentation/widgets/month_year_picker_dialog.dart';
import 'package:kanso/features/analytics/presentation/widgets/weekday_rhythm_chart.dart';

import '../../../../helpers/pump_kanso_widget.dart';

void main() {
  for (final (style, brightness) in kansoThemeCombos) {
    testWidgets('charts draw in ${style.name} ${brightness.name}', (
      tester,
    ) async {
      await pumpKansoWidget(
        tester,
        const SingleChildScrollView(
          child: Column(
            children: [
              ConsistencyRing(rate: 0.75),
              DailyTrendChart(
                dailyRates: {'2026-11-01': 1.0, '2026-11-02': 0.5},
              ),
              WeekdayRhythmChart(
                weekdayRates: {1: 0.6, 2: 0.7, 3: 0.8, 4: 0.5},
                bestWeekday: 3,
              ),
            ],
          ),
        ),
        style: style,
        brightness: brightness,
      );
      expect(tester.takeException(), isNull);
      expect(find.byType(WeekdayRhythmChart), findsOneWidget);
    });
  }

  testWidgets('month picker returns the picked month', (tester) async {
    DateTime? picked;
    await pumpKansoWidget(
      tester,
      Builder(
        builder:
            (context) => TextButton(
              onPressed: () async {
                picked = await showMonthYearPickerDialog(
                  context,
                  selectedYear: 2025,
                  selectedMonth: 3,
                );
              },
              child: const Text('open'),
            ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('2025'), findsOneWidget);

    await tester.tap(find.text('Jul'));
    await tester.pumpAndSettle();
    expect(picked, DateTime(2025, 7, 1));
  });
}
