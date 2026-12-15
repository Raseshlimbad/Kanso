import 'idea_card.dart';

/// Ticket numbers: the oldest idea is No. 1, the newest the highest.
Map<String, int> ideaTicketNumbers(List<IdeaCard> ideas) {
  final sorted = [...ideas]..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  return {for (var i = 0; i < sorted.length; i++) sorted[i].id: i + 1};
}

/// "0028" for 28.
String formatTicketNumber(int number) => number.toString().padLeft(4, '0');

/// How many tickets are in each stage.
Map<IdeaStage, int> ideaStageCounts(List<IdeaCard> ideas) {
  final counts = {for (final s in IdeaStage.values) s: 0};
  for (final idea in ideas) {
    counts[idea.stage] = counts[idea.stage]! + 1;
  }
  return counts;
}

/// The tickets Thinking time walks through: every seed and sprout, the
/// ones left alone the longest first.
List<IdeaCard> thinkingTimeQueue(List<IdeaCard> ideas) {
  return ideas
      .where((i) => i.stage == IdeaStage.seed || i.stage == IdeaStage.sprout)
      .toList()
    ..sort((a, b) => a.updatedAt.compareTo(b.updatedAt));
}

/// Ideas shown under one platform tab. A null [stage] is "All", which
/// leaves out ideas you let go.
List<IdeaCard> ideasForStage(List<IdeaCard> ideas, IdeaStage? stage) {
  if (stage == null) {
    return ideas.where((i) => i.stage != IdeaStage.letGo).toList();
  }
  return ideas.where((i) => i.stage == stage).toList();
}

/// The "TO …" half of a ticket: where it went, its next step, or "?".
String ideaDestination(IdeaCard idea) {
  if (idea.outcome.trim().isNotEmpty) return idea.outcome.trim();
  if (idea.nextStep.trim().isNotEmpty) return 'Next: ${idea.nextStep.trim()}';
  return '?';
}

/// The text "Journal it" adds to today's journal entry.
String ideaJournalBlock(IdeaCard idea, {required int number}) {
  final lines = <String>[
    '**Idea No. ${formatTicketNumber(number)} · ${idea.title.trim()}**',
    if (idea.content.trim().isNotEmpty) idea.content.trim(),
    if (idea.whyItMatters.trim().isNotEmpty)
      'Why it matters: ${idea.whyItMatters.trim()}',
    if (idea.nextStep.trim().isNotEmpty)
      'Smallest next step: ${idea.nextStep.trim()}',
    if (idea.whatCouldStop.trim().isNotEmpty)
      'What could stop it: ${idea.whatCouldStop.trim()}',
  ];
  return lines.join('\n');
}
