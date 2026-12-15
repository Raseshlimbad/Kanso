import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/core/theme/kanso_appearance.dart';
import 'package:kanso/core/theme/kanso_theme.dart';

/// Every theme combination a widget must work in (3 styles × light/dark).
const kansoThemeCombos = [
  (KansoThemeStyle.ink, Brightness.light),
  (KansoThemeStyle.ink, Brightness.dark),
  (KansoThemeStyle.pastel, Brightness.light),
  (KansoThemeStyle.pastel, Brightness.dark),
  (KansoThemeStyle.monochrome, Brightness.light),
  (KansoThemeStyle.monochrome, Brightness.dark),
];

/// Pumps a single widget inside a real Kanso theme, on a Scaffold, so
/// `context.kanso` and text styles work exactly as in the app.
Future<void> pumpKansoWidget(
  WidgetTester tester,
  Widget child, {
  KansoThemeStyle style = KansoThemeStyle.pastel,
  Brightness brightness = Brightness.light,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: KansoTheme.build(
        style: style,
        brightness: brightness,
        fontStyle: KansoFontStyle.values.first,
      ),
      home: Scaffold(body: Center(child: child)),
    ),
  );
  await tester.pumpAndSettle();
}
