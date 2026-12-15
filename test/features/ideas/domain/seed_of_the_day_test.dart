import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/features/ideas/domain/idea_card.dart';
import 'package:kanso/features/ideas/domain/seed_of_the_day.dart';

IdeaCard _idea(String id, DateTime created, DateTime updated) => IdeaCard(
  id: id,
  title: id,
  createdDate: '${created.year}',
  createdAt: created,
  updatedAt: updated,
);

void main() {
  final today = DateTime(2026, 12, 15, 10);

  test('ideas from today are never the seed', () {
    final fresh = _idea(
      'fresh',
      DateTime(2026, 12, 15, 8),
      DateTime(2026, 12, 15, 8),
    );
    expect(pickSeedOfTheDay([fresh], today), isNull);
  });

  test('picks one of the five least recently touched ideas', () {
    final ideas = [
      for (var i = 0; i < 8; i++)
        _idea('i$i', DateTime(2026, 11, 1 + i), DateTime(2026, 11, 1 + i)),
    ];
    final seed = pickSeedOfTheDay(ideas, today)!;
    expect(['i0', 'i1', 'i2', 'i3', 'i4'], contains(seed.id));
    // Same day, same seed.
    expect(pickSeedOfTheDay(ideas, today)!.id, seed.id);
  });

  test('age counts whole calendar days', () {
    final idea = _idea(
      'x',
      DateTime(2026, 12, 9, 23),
      DateTime(2026, 12, 9, 23),
    );
    expect(ideaAgeInDays(idea, today), 6);
  });
}
