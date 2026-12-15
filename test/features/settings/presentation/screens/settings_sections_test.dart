import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/core/router/kanso_routes.dart';
import 'package:kanso/features/settings/presentation/controllers/settings_controller.dart';
import 'package:kanso/features/settings/presentation/screens/settings_page_screen.dart';
import 'package:kanso/features/settings/presentation/screens/settings_screen.dart';
import 'package:kanso/features/settings/presentation/widgets/settings_about_section.dart';
import 'package:kanso/features/settings/presentation/widgets/settings_data_sections.dart';
import 'package:go_router/go_router.dart';

import '../../../../helpers/fake_controllers.dart';
import '../../../../helpers/pump_kanso_app.dart';

Future<FakeSettingsWithDataController> _openSettings(
  WidgetTester tester,
  SettingsPage page,
) async {
  // Tall window so most sections are visible without scrolling.
  tester.view.physicalSize = const Size(800, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final fake = FakeSettingsWithDataController();
  await pumpKansoApp(
    tester,
    overrides: [settingsControllerProvider.overrideWith(() => fake)],
  );
  GoRouter.of(
    tester.element(find.byType(Scaffold).first),
  ).push(KansoRoutes.settings).ignore();
  await tester.pumpAndSettle();
  expect(find.byType(SettingsScreen), findsOneWidget);
  await tester.tap(find.text(page.title));
  await tester.pumpAndSettle();
  expect(find.byType(SettingsPageScreen), findsOneWidget);
  return fake;
}

void main() {
  testWidgets('data archive shows the stored counts', (tester) async {
    await _openSettings(tester, SettingsPage.data);
    expect(find.byType(SettingsDataArchiveSection), findsOneWidget);
    expect(find.text('24'), findsOneWidget);
    expect(find.text('Journals'), findsOneWidget);
  });

  testWidgets('archived habit can be restored', (tester) async {
    final fake = await _openSettings(tester, SettingsPage.archived);
    await tester.ensureVisible(find.text('Cold showers'));
    await tester.tap(
      find.descendant(
        of: find.byType(SettingsArchivedHabitsSection),
        matching: find.text('Restore'),
      ),
    );
    await tester.pumpAndSettle();
    expect(fake.unarchived, [FakeSettingsWithDataController.archivedHabit.id]);
  });

  testWidgets('saved backups are listed', (tester) async {
    await _openSettings(tester, SettingsPage.data);
    expect(find.byType(SettingsSavedBackupsSection), findsOneWidget);
    expect(find.textContaining('kanso-backup-1.json'), findsOneWidget);
  });

  testWidgets('Reset All Data asks first and Cancel keeps the data', (
    tester,
  ) async {
    final fake = await _openSettings(tester, SettingsPage.about);
    await tester.ensureVisible(find.byType(SettingsDangerZone));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reset All Data'));
    await tester.pumpAndSettle();
    expect(find.text('Reset all Kanso data?'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(fake.resetCalls, 0);

    await tester.tap(find.text('Reset All Data'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Erase Everything'));
    await tester.pumpAndSettle();
    expect(fake.resetCalls, 1);
  });

  testWidgets('main list shows how many habits are archived', (tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpKansoApp(
      tester,
      overrides: [
        settingsControllerProvider.overrideWith(
          FakeSettingsWithDataController.new,
        ),
      ],
    );
    GoRouter.of(
      tester.element(find.byType(Scaffold).first),
    ).push(KansoRoutes.settings).ignore();
    await tester.pumpAndSettle();
    expect(find.text('1'), findsOneWidget);
  });
}
