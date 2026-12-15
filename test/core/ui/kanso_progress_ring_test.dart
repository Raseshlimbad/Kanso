import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/core/ui/kanso_ui.dart';

import '../../helpers/pump_kanso_widget.dart';

void main() {
  testWidgets('KansoProgressRing describes its value for TalkBack', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpKansoWidget(
      tester,
      const KansoProgressRing(progress: 0.624, semanticLabel: 'Health today'),
    );

    expect(
      tester.getSemantics(find.byType(KansoProgressRing)),
      matchesSemantics(label: 'Health today', value: '62%'),
    );
    semantics.dispose();
  });

  testWidgets('KansoProgressRing clamps values outside 0–1', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpKansoWidget(
      tester,
      const KansoProgressRing(progress: 1.7, semanticLabel: 'Score'),
    );
    expect(
      tester.getSemantics(find.byType(KansoProgressRing)),
      matchesSemantics(label: 'Score', value: '100%'),
    );
    semantics.dispose();
  });
}
