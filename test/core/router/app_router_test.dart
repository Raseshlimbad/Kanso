import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/app/app.dart';
import 'package:kanso/core/router/app_router.dart';
import 'package:kanso/core/router/kanso_routes.dart';
import 'package:kanso/core/router/shell/floating_pill_nav_bar.dart';
import 'package:kanso/features/journal/presentation/screens/journal_screen.dart';
import 'package:kanso/features/settings/presentation/screens/settings_screen.dart';

import '../../helpers/pump_kanso_app.dart';

void main() {
  testWidgets('every named route opens its screen', (tester) async {
    await pumpKansoApp(tester);
    final router = ProviderScope.containerOf(
      tester.element(find.byType(KansoApp)),
    ).read(appRouterProvider);

    router.go(KansoRoutes.journal);
    await tester.pumpAndSettle();
    expect(find.byType(JournalScreen), findsOneWidget);

    unawaited(router.push(KansoRoutes.settings));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);
  });

  testWidgets('pill dock quick capture opens and Journal jumps to the tab', (
    tester,
  ) async {
    // Phone-sized window so the pill dock (not the side rail) is shown.
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pumpKansoApp(tester);
    expect(find.byType(FloatingPillNavBar), findsOneWidget);

    await tester.tap(find.byTooltip('Quick capture'));
    await tester.pumpAndSettle();
    expect(find.text('quick actions.'), findsOneWidget);

    await tester.tap(find.text('Journal').last);
    await tester.pumpAndSettle();
    expect(find.byType(JournalScreen), findsOneWidget);
  });
}
