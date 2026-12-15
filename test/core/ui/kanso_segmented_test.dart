import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/core/ui/kanso_ui.dart';

import '../../helpers/pump_kanso_widget.dart';

enum _Period { month, custom }

void main() {
  testWidgets('KansoSegmented reports the tapped value', (tester) async {
    _Period? picked;
    await pumpKansoWidget(
      tester,
      KansoSegmented<_Period>(
        segments: const [
          KansoSegment(value: _Period.month, label: 'Month'),
          KansoSegment(value: _Period.custom, label: 'Custom'),
        ],
        selected: _Period.month,
        onChanged: (value) => picked = value,
      ),
    );

    await tester.tap(find.text('Custom'));
    expect(picked, _Period.custom);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  });
}
