import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/core/utils/date_key.dart';

void main() {
  test('fromDate pads month and day', () {
    expect(DateKey.fromDate(DateTime(2026, 3, 7)), '2026-03-07');
  });

  test('parse reads a key back to the same day', () {
    expect(DateKey.parse('2024-02-29'), DateTime(2024, 2, 29));
    expect(() => DateKey.parse('2024/02/29'), throwsFormatException);
  });

  test('rangeInclusive includes both ends and Feb 29 in a leap year', () {
    final keys = DateKey.rangeInclusive(
      DateTime(2024, 2, 27),
      DateTime(2024, 3, 2),
    );
    expect(keys, [
      '2024-02-27',
      '2024-02-28',
      '2024-02-29',
      '2024-03-01',
      '2024-03-02',
    ]);
  });

  test('rangeInclusive is empty when end is before start', () {
    expect(
      DateKey.rangeInclusive(DateTime(2026, 1, 2), DateTime(2026, 1, 1)),
      isEmpty,
    );
  });

  test('rangeInclusive ignores the time of day', () {
    expect(
      DateKey.rangeInclusive(
        DateTime(2026, 1, 1, 23, 59),
        DateTime(2026, 1, 2, 0, 1),
      ),
      ['2026-01-01', '2026-01-02'],
    );
  });

  test('rangeInclusive gives every day exactly once across a whole year', () {
    // Covers daylight-saving switches in time zones that have them.
    final keys = DateKey.rangeInclusive(
      DateTime(2026, 1, 1),
      DateTime(2026, 12, 31),
    );
    expect(keys, hasLength(365));
    expect(keys.toSet(), hasLength(365));
    expect(keys.last, '2026-12-31');
  });
}
