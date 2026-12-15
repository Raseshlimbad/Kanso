import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/features/journal/domain/journal_entry.dart';
import 'package:kanso/features/journal/domain/stamp_book.dart';

JournalEntry _entry(
  String date, {
  int? mood,
  String title = '',
  String body = '',
}) {
  final at = DateTime(2026, 12, 1);
  return JournalEntry(
    id: date,
    entryDate: date,
    moodScore: mood,
    title: title,
    bodyMarkdown: body,
    createdAt: at,
    updatedAt: at,
  );
}

void main() {
  test('December 2026 starts on a Tuesday after one blank', () {
    final book = buildStampBook(
      year: 2026,
      month: 12,
      entries: const [],
      todayKey: '2026-12-15',
    );
    expect(book.leadingBlanks, 1);
    expect(book.days, hasLength(31));
    expect(book.daysSoFar, 15);
    expect(book.days[15].isFuture, isTrue);
    expect(book.days[14].isFuture, isFalse);
    expect(book.stamps, 0);
    expect(book.mostCommonMood, isNull);
    expect(book.longestRun, 0);
  });

  test('counts stamps, usual weather and the longest run', () {
    final book = buildStampBook(
      year: 2026,
      month: 12,
      entries: [
        _entry('2026-12-01', mood: 4),
        _entry('2026-12-02', mood: 2),
        _entry('2026-12-03', body: 'Long walk.'),
        _entry('2026-12-05', mood: 4),
        _entry('2026-12-06', mood: 2),
        // An empty entry earns no stamp.
        _entry('2026-12-07'),
      ],
      todayKey: '2026-12-15',
    );
    expect(book.stamps, 5);
    expect(book.longestRun, 3);
    // 4 and 2 tie on two days each: the brighter weather wins.
    expect(book.mostCommonMood, 4);
  });

  test('a past month counts all its days', () {
    final book = buildStampBook(
      year: 2026,
      month: 11,
      entries: const [],
      todayKey: '2026-12-15',
    );
    expect(book.daysSoFar, 30);
    expect(book.leadingBlanks, 6);
  });

  test('snippet uses the title, else the first written line', () {
    expect(journalEntrySnippet(_entry('d', title: 'Quiet day')), 'Quiet day');
    expect(
      journalEntrySnippet(
        _entry('d', body: '\n\nRain all morning.\nThen sun.'),
      ),
      'Rain all morning.',
    );
    final long = journalEntrySnippet(
      _entry('d', body: 'a' * 200),
      maxLength: 20,
    );
    expect(long.length, 20);
    expect(long.endsWith('…'), isTrue);
  });
}
