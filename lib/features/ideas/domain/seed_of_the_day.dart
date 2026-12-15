import 'idea_card.dart';

/// Picks one idea to bring back on Today: one of the five you have left
/// alone the longest, rotating daily. Ideas from today are skipped (they
/// are still fresh in your head), and so are ideas that bloomed or were let
/// go. Returns null when there is nothing older.
IdeaCard? pickSeedOfTheDay(List<IdeaCard> ideas, DateTime today) {
  final day = DateTime(today.year, today.month, today.day);
  final older =
      ideas
          .where(
            (i) =>
                i.createdAt.toLocal().isBefore(day) &&
                (i.stage == IdeaStage.seed || i.stage == IdeaStage.sprout),
          )
          .toList()
        ..sort((a, b) => a.updatedAt.compareTo(b.updatedAt));
  if (older.isEmpty) return null;
  final pool = older.take(5).toList();
  final dayNumber = day.difference(DateTime(day.year)).inDays;
  return pool[dayNumber % pool.length];
}

/// Whole days since [idea] was written down, as of [today].
int ideaAgeInDays(IdeaCard idea, DateTime today) {
  final created = idea.createdAt.toLocal();
  final from = DateTime(created.year, created.month, created.day);
  final to = DateTime(today.year, today.month, today.day);
  return to.difference(from).inDays;
}
