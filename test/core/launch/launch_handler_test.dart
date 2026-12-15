import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/features/ideas/presentation/screens/ideas_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_kanso_app.dart';

void main() {
  const channel = MethodChannel('com.rasesh.kanso/reminders');

  Future<void> launchWith(WidgetTester tester, String route) async {
    var given = false;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          if (call.method == 'takeLaunchRoute' && !given) {
            given = true;
            return route;
          }
          return null;
        });
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null),
    );
    await pumpKansoApp(tester);
    await tester.pumpAndSettle();
  }

  testWidgets('text shared from another app opens Dump it here filled in', (
    tester,
  ) async {
    await launchWith(tester, '/capture/idea?text=Try+the+river+path');
    expect(find.byType(IdeasScreen), findsOneWidget);
    expect(find.text('Dump it here'), findsWidgets);
    expect(
      find.widgetWithText(TextField, 'Try the river path'),
      findsOneWidget,
    );
  });

  testWidgets('the Journal shortcut switches to the Journal tab', (
    tester,
  ) async {
    await launchWith(tester, '/journal');
    expect(find.text('journal.'), findsOneWidget);
  });
}
