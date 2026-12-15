import '../router/kanso_routes.dart';

/// What to do with a route Android hands to Flutter: from a tapped
/// reminder, an app-icon shortcut, the home-screen widget, or text shared
/// from another app.
class KansoLaunchAction {
  const KansoLaunchAction._(this.kind, this.path, {this.sharedText = ''});

  /// Switch to a bottom tab (Today, Ideas, Journal, Analytics).
  const KansoLaunchAction.tab(String path) : this._(KansoLaunchKind.tab, path);

  /// Open a screen on top (for example Thinking time).
  const KansoLaunchAction.push(String path)
    : this._(KansoLaunchKind.push, path);

  /// Open Ideas with the Dump it here sheet, filled with [sharedText].
  const KansoLaunchAction.captureIdea({String sharedText = ''})
    : this._(
        KansoLaunchKind.captureIdea,
        KansoRoutes.ideas,
        sharedText: sharedText,
      );

  final KansoLaunchKind kind;
  final String path;
  final String sharedText;

  /// Reads [route]; null when it is not a Kanso address.
  static KansoLaunchAction? parse(String? route) {
    if (route == null || !route.startsWith('/')) return null;
    final uri = Uri.tryParse(route);
    if (uri == null) return null;
    if (uri.path == KansoRoutes.captureIdea) {
      final text = uri.queryParameters[KansoRoutes.captureTextParam] ?? '';
      return KansoLaunchAction.captureIdea(sharedText: text.trim());
    }
    if (KansoRoutes.tabs.contains(uri.path)) {
      return KansoLaunchAction.tab(uri.path);
    }
    return KansoLaunchAction.push(route);
  }
}

enum KansoLaunchKind { tab, push, captureIdea }

/// Splits text shared from another app into an idea title and note: a
/// short single line becomes the title; longer text keeps its first line
/// (cut to [maxTitle]) as the title and the whole text as the note.
({String title, String note}) splitSharedText(
  String text, {
  int maxTitle = 80,
}) {
  final clean = text.trim();
  if (clean.isEmpty) return (title: '', note: '');
  final firstLine = clean.split('\n').first.trim();
  if (firstLine == clean && clean.length <= maxTitle) {
    return (title: clean, note: '');
  }
  final title =
      firstLine.length <= maxTitle
          ? firstLine
          : '${firstLine.substring(0, maxTitle - 1).trimRight()}…';
  return (title: title, note: clean);
}
