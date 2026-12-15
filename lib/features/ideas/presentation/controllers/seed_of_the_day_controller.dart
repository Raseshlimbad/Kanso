import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/kanso_providers.dart';
import '../../domain/idea_card.dart';
import '../../domain/seed_of_the_day.dart';
import 'ideas_controller.dart';

/// The idea Today brings back, or null. Refreshes when ideas change.
final seedOfTheDayProvider = FutureProvider<IdeaCard?>((ref) async {
  // Re-run whenever the Ideas list reloads (an idea added, edited, deleted).
  ref.watch(ideasControllerProvider);
  final ideas = await ref.read(ideaRepositoryProvider).getIdeas();
  return pickSeedOfTheDay(ideas, DateTime.now());
});
