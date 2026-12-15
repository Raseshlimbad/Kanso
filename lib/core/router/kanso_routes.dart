/// Every screen address in Kanso, in one place.
///
/// Widgets navigate with these constants (e.g.
/// `context.push(KansoRoutes.settings)`) instead of typing path strings, so a
/// renamed route can never leave a broken link behind.
abstract final class KansoRoutes {
  static const String habits = '/habits';
  static const String ideas = '/ideas';
  static const String journal = '/journal';
  static const String analytics = '/analytics';
  static const String settings = '/settings';

  /// Settings sub-pages (relative child paths of [settings]).
  static const String settingsAppearancePath = 'appearance';
  static const String settingsSoundFeelPath = 'sound';
  static const String settingsRemindersPath = 'reminders';
  static const String settingsDataPath = 'data';
  static const String settingsArchivedPath = 'archived';
  static const String settingsAboutPath = 'about';

  static const String settingsAppearance = '$settings/$settingsAppearancePath';
  static const String settingsSoundFeel = '$settings/$settingsSoundFeelPath';
  static const String settingsReminders = '$settings/$settingsRemindersPath';
  static const String settingsData = '$settings/$settingsDataPath';
  static const String settingsArchived = '$settings/$settingsArchivedPath';
  static const String settingsAbout = '$settings/$settingsAboutPath';

  /// Relative child path of [ideas] for Thinking time.
  static const String thinkingPath = 'think';

  /// Thinking time: walks through waiting and growing ideas.
  static const String thinking = '$ideas/$thinkingPath';

  /// Query parameter naming the idea Thinking time starts on.
  static const String ideaIdParam = 'idea';

  /// Thinking time, starting on one idea.
  static String thinkingFor(String ideaId) =>
      '$thinking?$ideaIdParam=${Uri.encodeQueryComponent(ideaId)}';

  /// Relative child path of [journal] for the stamp book.
  static const String stampBookPath = 'stamps';

  /// Stamp book: one month of journal days with their weather.
  static const String stampBook = '$journal/$stampBookPath';

  /// Opens the ideas tab with the Dump it here sheet (app shortcut, home
  /// widget, or text shared from another app via [captureTextParam]).
  static const String captureIdea = '/capture/idea';

  /// Query parameter carrying shared text for [captureIdea].
  static const String captureTextParam = 'text';

  /// Path parameter name for [habitDetail].
  static const String habitIdParam = 'habitId';

  /// Relative child path of [habits] for one habit's detail screen.
  static const String habitDetailPattern = ':$habitIdParam';

  /// Address of one habit's detail screen.
  static String habitDetail(String habitId) =>
      '$habits/${Uri.encodeComponent(habitId)}';

  /// Bottom-navigation tabs in display order. The index of a path here is
  /// its branch index in the navigation shell.
  static const List<String> tabs = [habits, ideas, journal, analytics];

  /// Tab index for [path]; throws if [path] is not a tab.
  static int tabIndexOf(String path) {
    final index = tabs.indexOf(path);
    if (index < 0) throw ArgumentError.value(path, 'path', 'Not a tab route');
    return index;
  }
}
