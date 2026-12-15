import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/features/ideas/domain/idea_card.dart';
import 'package:kanso/features/ideas/domain/idea_platform.dart';
import 'package:kanso/features/ideas/domain/seed_of_the_day.dart';

IdeaCard _idea(
  String id, {
  required int day,
  IdeaStage stage = IdeaStage.seed,
  int updatedDay = 0,
  String outcome = '',
  String next = '',
}) {
  return IdeaCard(
    id: id,
    title: 'Idea $id',
    stage: stage,
    outcome: outcome,
    nextStep: next,
    createdDate: '2026-12-${day.toString().padLeft(2, '0')}',
    createdAt: DateTime(2026, 12, day, 9),
    updatedAt: DateTime(2026, 12, updatedDay == 0 ? day : updatedDay, 9),
  );
}

void main() {
  final ideas = [
    _idea('c', day: 10),
    _idea('a', day: 1, stage: IdeaStage.sprout, updatedDay: 12),
    _idea('b', day: 5, stage: IdeaStage.bloom),
    _idea('d', day: 11, stage: IdeaStage.letGo),
  ];

  test('ticket numbers follow the order ideas were written', () {
    expect(ideaTicketNumbers(ideas), {'a': 1, 'b': 2, 'c': 3, 'd': 4});
    expect(formatTicketNumber(28), '0028');
  });

  test('stage counts and tabs (All leaves out let go)', () {
    final counts = ideaStageCounts(ideas);
    expect(counts[IdeaStage.seed], 1);
    expect(counts[IdeaStage.sprout], 1);
    expect(counts[IdeaStage.bloom], 1);
    expect(counts[IdeaStage.letGo], 1);
    expect(ideasForStage(ideas, null).map((i) => i.id), ['c', 'a', 'b']);
    expect(ideasForStage(ideas, IdeaStage.bloom).single.id, 'b');
  });

  test('Thinking time walks seeds and sprouts, longest left alone first', () {
    expect(thinkingTimeQueue(ideas).map((i) => i.id), ['c', 'a']);
  });

  test('punching forward goes seed → sprout → bloom, then stops', () {
    expect(IdeaStage.seed.next, IdeaStage.sprout);
    expect(IdeaStage.sprout.next, IdeaStage.bloom);
    expect(IdeaStage.bloom.next, isNull);
    expect(IdeaStage.letGo.next, isNull);
  });

  test('destination shows the outcome, else the next step, else ?', () {
    expect(ideaDestination(_idea('x', day: 1)), '?');
    expect(ideaDestination(_idea('x', day: 1, next: 'Ask')), 'Next: Ask');
    expect(
      ideaDestination(_idea('x', day: 1, next: 'Ask', outcome: 'Ritual: W')),
      'Ritual: W',
    );
  });

  test('a ticket survives a save and load with all its answers', () {
    final card = _idea('x', day: 3).copyWith(
      stage: IdeaStage.sprout,
      headspace: IdeaHeadspace.shower,
      whyItMatters: 'Because',
      nextStep: 'Visit',
      whatCouldStop: 'Rain',
      linkedIdeaIds: ['a', 'b'],
      outcome: 'Soon',
    );
    final back = IdeaCard.fromMap(card.toMap());
    expect(back.stage, IdeaStage.sprout);
    expect(back.headspace, IdeaHeadspace.shower);
    expect(back.whyItMatters, 'Because');
    expect(back.nextStep, 'Visit');
    expect(back.whatCouldStop, 'Rain');
    expect(back.linkedIdeaIds, ['a', 'b']);
    expect(back.outcome, 'Soon');
  });

  test('an old row with no ticket columns reads as a plain seed', () {
    final row =
        _idea('x', day: 3).toMap()
          ..remove('stage')
          ..remove('headspace')
          ..remove('links_json');
    final back = IdeaCard.fromMap(row);
    expect(back.stage, IdeaStage.seed);
    expect(back.headspace, IdeaHeadspace.none);
    expect(back.linkedIdeaIds, isEmpty);
  });

  test('Journal it writes the title, note and answers', () {
    final card = _idea('x', day: 3).copyWith(
      content: 'Sell prints',
      whyItMatters: 'I miss it',
      nextStep: 'Visit the market',
    );
    expect(
      ideaJournalBlock(card, number: 24),
      '**Idea No. 0024 · Idea x**\n'
      'Sell prints\n'
      'Why it matters: I miss it\n'
      'Smallest next step: Visit the market',
    );
  });

  test('seed of the day skips bloomed and let-go ideas', () {
    final picked = pickSeedOfTheDay([
      _idea('b', day: 1, stage: IdeaStage.bloom),
      _idea('d', day: 2, stage: IdeaStage.letGo),
    ], DateTime(2026, 12, 15));
    expect(picked, isNull);
  });
}
