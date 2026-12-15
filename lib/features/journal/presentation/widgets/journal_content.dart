import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/kanso_dyes.dart';

// Fixed content for the Journal screen: moods, prompts, templates, quotes.

/// One of the five "What was the weather inside you?" choices. The stored
/// score stays 1..5, so older entries keep their meaning.
class JournalMoodOption {
  const JournalMoodOption({
    required this.score,
    required this.label,
    required this.icon,
    required this.color,
  });

  final int score;
  final String label;
  final IconData icon;
  final Color color;
}

/// Inner weather from 1 (Stormy) to 5 (Rainbow).
const List<JournalMoodOption> journalMoodOptions = [
  JournalMoodOption(
    score: 1,
    label: 'Stormy',
    icon: Icons.thunderstorm_rounded,
    color: KansoDyes.nightBlue,
  ),
  JournalMoodOption(
    score: 2,
    label: 'Rainy',
    icon: Icons.water_drop_rounded,
    color: KansoDyes.indigo,
  ),
  JournalMoodOption(
    score: 3,
    label: 'Cloudy',
    icon: Icons.cloud_rounded,
    color: KansoDyes.stone,
  ),
  JournalMoodOption(
    score: 4,
    label: 'Sunny',
    icon: Icons.wb_sunny_rounded,
    color: KansoDyes.persimmon,
  ),
  JournalMoodOption(
    score: 5,
    label: 'Rainbow',
    icon: Icons.looks_rounded,
    color: KansoDyes.gold,
  ),
];

/// The weather for a stored 1..5 score, or null when none was picked.
JournalMoodOption? journalWeatherFor(int? score) {
  if (score == null) return null;
  for (final option in journalMoodOptions) {
    if (option.score == score) return option;
  }
  return null;
}

/// One-tap prompts shown as chips above the editor.
const List<String> journalGuidedPrompts = [
  'What gave me energy today?',
  'One win worth remembering',
  'What slowed me down?',
  'Tomorrow’s #1 focus',
  'Grateful for…',
];

/// Precision structured journal modes.
const List<({String title, String subtitle, IconData icon, String template})>
journalTemplates = [
  (
    title: 'Check-in',
    subtitle: 'Notice how you feel and where your focus is',
    icon: Icons.wb_twilight_rounded,
    template:
        'Energy & mood right now:\n\nWhere my attention is going:\n\nOne thing that matters most today:\n',
  ),
  (
    title: 'Sort thoughts',
    subtitle: 'Write freely. Order comes after.',
    icon: Icons.sort_rounded,
    template:
        'What is taking up mental space:\n\nWhat I can control right now:\n\nWhat I can let go of:\n',
  ),
  (
    title: 'Decision',
    subtitle: 'What you decided, and why. Read it back later.',
    icon: Icons.alt_route_rounded,
    template:
        'Decision:\n\nWhy this choice makes sense:\n\nWhat I expect to happen next:\n',
  ),
  (
    title: 'Reflection',
    subtitle: 'Understand a moment. Keep what matters.',
    icon: Icons.auto_awesome_outlined,
    template:
        'Highlight of today:\n\nWhat challenged me:\n\nLesson to carry into tomorrow:\n',
  ),
  (
    title: 'Free writing',
    subtitle: 'Unstructured thoughts to clear your head',
    icon: Icons.edit_outlined,
    template: '',
  ),
];

/// Quote of the day, picked by the day of the month.
const List<({String text, String author})> journalDailyQuotes = [
  (
    text:
        'Wealth consists not in having great possessions, but in having few wants.',
    author: 'Epictetus',
  ),
  (
    text:
        'You have power over your mind — not outside events. Realize this, and you will find strength.',
    author: 'Marcus Aurelius',
  ),
  (
    text: 'We suffer more often in imagination than in reality.',
    author: 'Seneca',
  ),
  (
    text:
        'Waste no more time arguing about what a good person should be. Be one.',
    author: 'Marcus Aurelius',
  ),
  (
    text:
        'First say to yourself what you would be; and then do what you have to do.',
    author: 'Epictetus',
  ),
  (
    text:
        'It is not that we have a short time to live, but that we waste much of it.',
    author: 'Seneca',
  ),
  (
    text:
        'The happiness of your life depends upon the quality of your thoughts.',
    author: 'Marcus Aurelius',
  ),
];
