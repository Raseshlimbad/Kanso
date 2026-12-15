/// Canonical YYYY-MM-DD date key utilities shared across habits, journals,
/// heatmaps, and date-range analytics.
abstract final class DateKey {
  static String fromDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static String today() => fromDate(DateTime.now());

  static DateTime parse(String key) {
    final parts = key.split('-');
    if (parts.length != 3) {
      throw FormatException('Invalid DateKey format: $key');
    }
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  /// The calendar day [days] after [date] (negative goes back), at
  /// midnight. Unlike `add(Duration(days: n))`, this never lands on the
  /// wrong day when clocks change for daylight saving.
  static DateTime addDays(DateTime date, int days) =>
      DateTime(date.year, date.month, date.day + days);

  /// Returns every YYYY-MM-DD key from [start] through [end] inclusive.
  static List<String> rangeInclusive(DateTime start, DateTime end) {
    final normalizedStart = DateTime(start.year, start.month, start.day);
    final normalizedEnd = DateTime(end.year, end.month, end.day);
    if (normalizedEnd.isBefore(normalizedStart)) {
      return const [];
    }

    final keys = <String>[];
    var cursor = normalizedStart;
    while (!cursor.isAfter(normalizedEnd)) {
      keys.add(fromDate(cursor));
      cursor = addDays(cursor, 1);
    }
    return keys;
  }
}
