import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/core/ui/kanso_ui.dart';

import '../../helpers/pump_kanso_widget.dart';

void main() {
  testWidgets('KansoEmptyState shows its text and runs the action', (
    tester,
  ) async {
    var pressed = false;
    await pumpKansoWidget(
      tester,
      KansoEmptyState(
        icon: Icons.lightbulb_outline_rounded,
        eyebrow: 'Ideas',
        title: 'No ideas yet',
        message: 'Capture a thought in two seconds.',
        actionLabel: 'Add an idea',
        onAction: () => pressed = true,
      ),
    );

    expect(find.text('IDEAS'), findsOneWidget);
    expect(find.text('No ideas yet'), findsOneWidget);
    expect(find.text('Capture a thought in two seconds.'), findsOneWidget);
    await tester.tap(find.text('Add an idea'));
    expect(pressed, isTrue);
  });

  testWidgets('KansoEmptyState hides the button without an action', (
    tester,
  ) async {
    await pumpKansoWidget(
      tester,
      const KansoEmptyState(icon: Icons.search, title: 'No matches'),
    );
    expect(find.byType(FilledButton), findsNothing);
  });
}
