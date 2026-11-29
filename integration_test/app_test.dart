import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:kanso/app/app.dart';
import 'package:kanso/core/database/kanso_database.dart';
import 'package:kanso/core/providers/kanso_providers.dart';
import 'package:kanso/core/theme/kanso_appearance.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    KansoTypography.useSystemFallback = true;
  });

  testWidgets('Kanso boots and navigates across all 4 tabs on Android 17', (
    tester,
  ) async {
    final db = await KansoDatabase.open();
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [kansoDatabaseProvider.overrideWithValue(db)],
        child: const KansoApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Default tab: Habits
    expect(find.text('Habits'), findsWidgets);

    // Navigate to Ideas
    await tester.tap(find.text('Ideas'));
    await tester.pumpAndSettle();
    expect(find.text('ideas.'), findsOneWidget);

    // Navigate to Journal
    await tester.tap(find.text('Journal'));
    await tester.pumpAndSettle();
    expect(find.text('journal.'), findsOneWidget);

    // Navigate to Analytics
    await tester.tap(find.text('Analytics'));
    await tester.pumpAndSettle();
    expect(find.text('trends.'), findsOneWidget);
  });
}
