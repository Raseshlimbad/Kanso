import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/features/journal/presentation/widgets/journal_mood_picker.dart';
import 'package:kanso/features/journal/presentation/widgets/journal_save_status_pill.dart';

import '../../../../helpers/pump_kanso_widget.dart';

void main() {
  testWidgets('mood picker selects a mood and tapping it again clears it', (
    tester,
  ) async {
    int? selected;
    await pumpKansoWidget(
      tester,
      StatefulBuilder(
        builder:
            (context, setState) => JournalMoodPicker(
              selectedScore: selected,
              onChanged: (score) => setState(() => selected = score),
            ),
      ),
    );

    expect(find.text('Stormy'), findsOneWidget);
    expect(find.text('Rainbow'), findsOneWidget);

    await tester.tap(find.text('Sunny'));
    await tester.pumpAndSettle();
    expect(selected, 4);

    await tester.tap(find.text('Sunny'));
    await tester.pumpAndSettle();
    expect(selected, isNull);
  });

  testWidgets('save pill shows Saving, Editing and Saved', (tester) async {
    await pumpKansoWidget(
      tester,
      const JournalSaveStatusPill(isSaving: true, hasUnsaved: true),
    );
    expect(find.text('Saving…'), findsOneWidget);

    await pumpKansoWidget(
      tester,
      const JournalSaveStatusPill(isSaving: false, hasUnsaved: true),
    );
    expect(find.text('Editing'), findsOneWidget);

    await pumpKansoWidget(
      tester,
      const JournalSaveStatusPill(isSaving: false, hasUnsaved: false),
    );
    expect(find.text('Saved'), findsOneWidget);
  });
}
