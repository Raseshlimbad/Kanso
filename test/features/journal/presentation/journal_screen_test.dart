import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/features/journal/presentation/journal_screen.dart';

import '../../../helpers/pump_kanso_app.dart';

void main() {
  testWidgets('Journal tab opens and shows the Day Snapshot', (tester) async {
    await pumpKansoApp(tester);
    await openTab(tester, 'Journal');

    expect(find.byType(JournalScreen), findsOneWidget);
    expect(find.text('Day Snapshot'), findsOneWidget);
    expect(find.byTooltip('Journal templates'), findsOneWidget);
  });
}
