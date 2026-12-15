import 'analytics_summary.dart';

// Plain-sentence insights for the Analytics screen. Pure Dart, so every
// sentence can be unit-tested.

/// Inner-weather names for the journal's 1..5 score.
const List<String> weatherNames = [
  'stormy',
  'rainy',
  'cloudy',
  'sunny',
  'rainbow',
];

/// Weather name for an average 1..5 score, rounded to the nearest one.
String weatherNameFor(double score) =>
    weatherNames[(score.round() - 1).clamp(0, weatherNames.length - 1)];

const List<String> _weekdayNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

/// Full English name for an ISO weekday (1 = Monday).
String weekdayName(int weekday) => _weekdayNames[(weekday - 1) % 7];

/// The Kanso score, 0..100: 70% how many rituals were done, 30% inner
/// weather. With no weather logged, completion counts for everything.
int kansoScore(DateRangeAnalytics summary) {
  final completion = summary.overallCompletionRate.clamp(0.0, 1.0);
  final mood = summary.averageMoodScore;
  final weather = mood == null ? completion : ((mood - 1) / 4).clamp(0.0, 1.0);
  return ((completion * 0.7 + weather * 0.3) * 100).round();
}

/// A short nature line for a Kanso score.
String kansoScorePhrase(int score) {
  if (score >= 85) return 'Bright, like a clear morning.';
  if (score >= 70) return 'Steady, like a slow river.';
  if (score >= 50) return 'Growing, like a young sprout.';
  if (score >= 25) return 'Quiet, like a winter field.';
  return 'A blank page, ready for ink.';
}

/// "+9 since November", "−4 since the 30 days before", or "Same as …".
String kansoScoreChange(int current, int previous, String previousLabel) {
  final delta = current - previous;
  if (delta == 0) return 'Same as $previousLabel';
  final sign = delta > 0 ? '+' : '−';
  return '$sign${delta.abs()} since $previousLabel';
}

/// "On days you Walk, your weather is sunny (4.3) vs cloudy (3.1) when
/// you skip." Null when the habit makes no clear difference.
String? weatherSentence(HabitMoodInsight? insight) {
  if (insight == null || insight.moodDelta <= 0.2) return null;
  final done = insight.avgMoodWhenDone;
  final missed = insight.avgMoodWhenMissed;
  return 'On days you ${insight.habitName}, your weather is '
      '${weatherNameFor(done)} (${done.toStringAsFixed(1)}) vs '
      '${weatherNameFor(missed)} (${missed.toStringAsFixed(1)}) when you skip.';
}

/// "Sunday is your strongest day at 88%. Wednesday dips to 52%." Null
/// until at least two weekdays have data and they differ.
String? weekdaySentence(Map<int, double> weekdayRates) {
  final withData =
      weekdayRates.entries.where((e) => e.value > 0).toList()
        ..sort((a, b) => a.key.compareTo(b.key));
  if (withData.length < 2) return null;
  var best = withData.first;
  var worst = withData.first;
  for (final e in withData) {
    if (e.value > best.value) best = e;
    if (e.value < worst.value) worst = e;
  }
  final bestPct = (best.value * 100).round();
  final worstPct = (worst.value * 100).round();
  if (bestPct == worstPct) return null;
  return '${weekdayName(best.key)} is your strongest day at $bestPct%. '
      '${weekdayName(worst.key)} dips to $worstPct%.';
}

/// "You wrote on 12 of 30 days." Null when nothing was written.
String? journalSentence(int entries, int totalDays) {
  if (entries <= 0 || totalDays <= 0) return null;
  return 'You wrote on $entries of $totalDays ${totalDays == 1 ? 'day' : 'days'}.';
}

/// Every sentence that has something to say, in reading order.
List<String> insightSentences(DateRangeAnalytics summary) {
  final weather = weatherSentence(summary.topMoodInsight);
  final weekday = weekdaySentence(summary.weekdayCompletionRates);
  final journal = journalSentence(
    summary.journalEntriesCount,
    summary.totalDays,
  );
  return [
    if (weather != null) weather,
    if (weekday != null) weekday,
    if (journal != null) journal,
  ];
}
