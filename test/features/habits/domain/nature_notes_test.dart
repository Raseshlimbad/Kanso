import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/features/habits/domain/nature_notes.dart';

void main() {
  test('mid December is the bears season, Dec 12 to 15', () {
    final note = natureNoteFor(DateTime(2026, 12, 15));
    expect(note.text, 'Bears settle into their dens');
    expect(note.start, DateTime(2026, 12, 12));
    expect(note.end, DateTime(2026, 12, 15));
  });

  test('early January still belongs to last year\'s final season', () {
    final note = natureNoteFor(DateTime(2027, 1, 2));
    expect(note.start, DateTime(2026, 12, 31));
    expect(note.end, DateTime(2027, 1, 4));
  });

  test('every day of a year has a note with a sensible range', () {
    for (
      var d = DateTime(2026, 1, 1);
      d.year == 2026;
      d = DateTime(d.year, d.month, d.day + 1)
    ) {
      final note = natureNoteFor(d);
      expect(note.text, isNotEmpty);
      expect(
        !note.start.isAfter(d) && !note.end.isBefore(d),
        isTrue,
        reason: '$d',
      );
      expect(note.end.difference(note.start).inDays, inInclusiveRange(3, 6));
    }
  });
}
