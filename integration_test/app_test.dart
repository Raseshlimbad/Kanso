import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:kanso/app/app.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Kanso boots and navigates across all 4 tabs on Android 17', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: KansoApp()));
    await tester.pumpAndSettle();

    // Default tab: Habits
    expect(find.text('Kanso Habits'), findsOneWidget);

    // Navigate to Ideas
    await tester.tap(find.text('Ideas'));
    await tester.pumpAndSettle();
    expect(find.text('Quick Idea Dumps'), findsOneWidget);

    // Navigate to Journal
    await tester.tap(find.text('Journal'));
    await tester.pumpAndSettle();
    expect(find.text('Smart Daily Journal'), findsOneWidget);

    // Navigate to Analytics
    await tester.tap(find.text('Analytics'));
    await tester.pumpAndSettle();
    expect(find.text('Smart Self-Analytics'), findsOneWidget);
  });
}
