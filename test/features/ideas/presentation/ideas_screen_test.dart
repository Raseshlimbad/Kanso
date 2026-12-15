import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/features/ideas/presentation/ideas_screen.dart';

import '../../../helpers/pump_kanso_app.dart';

void main() {
  testWidgets('Ideas tab opens and shows pinned ideas', (tester) async {
    await pumpKansoApp(tester);
    await openTab(tester, 'Ideas');

    expect(find.byType(IdeasScreen), findsOneWidget);
    expect(find.text('PINNED'), findsOneWidget);
    expect(find.text('Kanso Pastel Widget'), findsOneWidget);
  });
}
