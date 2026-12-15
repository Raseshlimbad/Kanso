import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/features/analytics/domain/analytics_insights.dart';
import 'package:kanso/features/analytics/domain/analytics_summary.dart';

DateRangeAnalytics _summary({
  double completion = 0.75,
  double? mood,
  Map<int, double> weekdays = const {},
  int journals = 0,
  HabitMoodInsight? insight,
}) => DateRangeAnalytics(
  startDate: '2026-12-01',
  endDate: '2026-12-31',
  totalDays: 31,
  overallCompletionRate: completion,
  habitStats: const [],
  dailyCompletionRates: const {},
  weekdayCompletionRates: weekdays,
  dailyMoodScores: const {},
  averageMoodScore: mood,
  journalEntriesCount: journals,
  ideasCapturedCount: 0,
  bestWeekday: null,
  topMoodInsight: insight,
);

void main() {
  test('Kanso score mixes rituals done and inner weather', () {
    expect(kansoScore(_summary(completion: 0.75, mood: 4.5)), 79);
    // No weather logged: completion counts for everything.
    expect(kansoScore(_summary(completion: 0.6)), 60);
    expect(kansoScore(_summary(completion: 1, mood: 5)), 100);
    expect(kansoScore(_summary(completion: 0, mood: 1)), 0);
  });

  test('score phrases and change lines', () {
    expect(kansoScorePhrase(74), 'Steady, like a slow river.');
    expect(kansoScorePhrase(90), 'Bright, like a clear morning.');
    expect(kansoScorePhrase(10), 'A blank page, ready for ink.');
    expect(kansoScoreChange(74, 65, 'November'), '+9 since November');
    expect(kansoScoreChange(60, 64, 'November'), '−4 since November');
    expect(kansoScoreChange(60, 60, 'November'), 'Same as November');
  });

  test('weather sentence needs a clear difference', () {
    const lift = HabitMoodInsight(
      habitName: 'Walk',
      colorHex: '#5E8F32',
      avgMoodWhenDone: 4.3,
      avgMoodWhenMissed: 3.1,
      sampleDays: 10,
    );
    expect(
      weatherSentence(lift),
      'On days you Walk, your weather is sunny (4.3) vs cloudy (3.1) when you skip.',
    );
    const flat = HabitMoodInsight(
      habitName: 'Read',
      colorHex: '#2E5AA7',
      avgMoodWhenDone: 3.2,
      avgMoodWhenMissed: 3.1,
      sampleDays: 10,
    );
    expect(weatherSentence(flat), isNull);
    expect(weatherSentence(null), isNull);
  });

  test('weekday sentence names the strongest and weakest day', () {
    expect(
      weekdaySentence(const {1: 0.6, 3: 0.52, 7: 0.88}),
      'Sunday is your strongest day at 88%. Wednesday dips to 52%.',
    );
    expect(weekdaySentence(const {1: 0.6}), isNull);
    expect(weekdaySentence(const {1: 0.5, 2: 0.5}), isNull);
  });

  test('insight sentences skip what has nothing to say', () {
    expect(insightSentences(_summary()), isEmpty);
    expect(insightSentences(_summary(journals: 12)), [
      'You wrote on 12 of 31 days.',
    ]);
  });

  test('weather names follow the journal order', () {
    expect(weatherNameFor(1), 'stormy');
    expect(weatherNameFor(2.6), 'cloudy');
    expect(weatherNameFor(5), 'rainbow');
  });
}
