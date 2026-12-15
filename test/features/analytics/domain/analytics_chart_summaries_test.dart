import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/features/analytics/domain/analytics_chart_summaries.dart';

void main() {
  group('describeDailyTrend', () {
    test('empty range', () {
      expect(describeDailyTrend({}), 'No days in this range yet.');
    });

    test('short range has no trend word', () {
      expect(
        describeDailyTrend({'2026-12-01': 1, '2026-12-02': 0.5}),
        'Average 75% of habits done per day across 2 days. '
        '1 day with every habit done.',
      );
    });

    test('rising second half says trending up', () {
      final text = describeDailyTrend({
        '2026-12-01': 0,
        '2026-12-02': 0.2,
        '2026-12-03': 0.8,
        '2026-12-04': 1,
      });
      expect(text, contains('trending up'));
      expect(text, contains('50%'));
    });

    test('falling and flat ranges', () {
      expect(
        describeDailyTrend({
          '2026-12-01': 1,
          '2026-12-02': 1,
          '2026-12-03': 0,
          '2026-12-04': 0,
        }),
        contains('trending down'),
      );
      expect(
        describeDailyTrend({
          '2026-12-01': 0.5,
          '2026-12-02': 0.5,
          '2026-12-03': 0.5,
          '2026-12-04': 0.5,
        }),
        contains('holding steady'),
      );
    });
  });

  group('describeWeekdayRhythm', () {
    test('nothing logged', () {
      expect(
        describeWeekdayRhythm({1: 0, 2: 0}, null),
        'No habits completed on any weekday yet.',
      );
    });

    test('names best and lightest days', () {
      expect(
        describeWeekdayRhythm({
          1: 0.9,
          2: 0.5,
          3: 0.5,
          4: 0.5,
          5: 0.5,
          6: 0.1,
          7: 0.4,
        }, 1),
        'Strongest on Mondays at 90%, lightest on Saturdays at 10%.',
      );
    });
  });
}
