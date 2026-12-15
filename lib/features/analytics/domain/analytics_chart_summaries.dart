/// One-sentence plain-language summaries of the Analytics charts. Shown
/// above each chart and read out by TalkBack, so no chart relies on
/// colour or shape alone.
library;

const List<String> kWeekdayNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

int _pct(double rate) => (rate.clamp(0.0, 1.0) * 100).round();

/// Summary for the daily completion trend. [dailyRates] maps date keys
/// (yyyy-MM-dd, in order) to completion rates from 0 to 1.
String describeDailyTrend(Map<String, double> dailyRates) {
  final values = dailyRates.values.toList();
  if (values.isEmpty) return 'No days in this range yet.';
  final avg = values.reduce((a, b) => a + b) / values.length;
  final fullDays = values.where((v) => v >= 0.999).length;
  final dayWord = values.length == 1 ? 'day' : 'days';
  final buffer = StringBuffer(
    'Average ${_pct(avg)}% of habits done per day across '
    '${values.length} $dayWord',
  );
  if (values.length >= 4) {
    final half = values.length ~/ 2;
    final first = values.take(half).reduce((a, b) => a + b) / half;
    final secondCount = values.length - half;
    final second = values.skip(half).reduce((a, b) => a + b) / secondCount;
    final diff = _pct(second) - _pct(first);
    if (diff >= 5) {
      buffer.write(', trending up');
    } else if (diff <= -5) {
      buffer.write(', trending down');
    } else {
      buffer.write(', holding steady');
    }
  }
  buffer.write('.');
  if (fullDays > 0) {
    buffer.write(
      ' $fullDays ${fullDays == 1 ? 'day' : 'days'} with every habit done.',
    );
  }
  return buffer.toString();
}

/// Summary for the weekday rhythm bars. [weekdayRates] uses 1 = Monday
/// … 7 = Sunday.
String describeWeekdayRhythm(Map<int, double> weekdayRates, int? bestWeekday) {
  final logged = weekdayRates.entries.where((e) => e.value > 0).toList();
  if (logged.isEmpty) return 'No habits completed on any weekday yet.';
  final best =
      bestWeekday ?? logged.reduce((a, b) => b.value > a.value ? b : a).key;
  final worst = weekdayRates.entries.reduce(
    (a, b) => b.value < a.value ? b : a,
  );
  final bestName = kWeekdayNames[best - 1];
  final bestPct = _pct(weekdayRates[best] ?? 0);
  if (worst.key == best) return 'Strongest on ${bestName}s at $bestPct%.';
  return 'Strongest on ${bestName}s at $bestPct%, '
      'lightest on ${kWeekdayNames[worst.key - 1]}s at ${_pct(worst.value)}%.';
}
