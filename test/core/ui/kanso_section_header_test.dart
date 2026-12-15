import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/core/ui/kanso_ui.dart';

import '../../helpers/pump_kanso_widget.dart';

void main() {
  testWidgets('KansoSectionHeader is announced as a heading', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpKansoWidget(
      tester,
      const KansoSectionHeader('PINNED', trailing: Text('See all')),
    );

    expect(find.text('See all'), findsOneWidget);
    expect(
      tester.getSemantics(find.text('PINNED')),
      matchesSemantics(label: 'PINNED', isHeader: true),
    );
    semantics.dispose();
  });
}
