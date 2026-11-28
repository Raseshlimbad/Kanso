import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/app/app.dart';

void main() {
  testWidgets('KansoApp renders 4-tab navigation shell', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: KansoApp()));
    await tester.pumpAndSettle();

    expect(find.text('Habits'), findsWidgets);
    expect(find.text('Ideas'), findsOneWidget);
    expect(find.text('Journal'), findsOneWidget);
    expect(find.text('Analytics'), findsOneWidget);
  });
}
