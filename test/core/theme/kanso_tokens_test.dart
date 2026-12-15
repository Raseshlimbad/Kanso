import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/core/theme/kanso_tokens.dart';

void main() {
  test('spacing scale stays on the 4dp grid and grows in order', () {
    const scale = [
      KansoSpace.xxs,
      KansoSpace.xs,
      KansoSpace.sm,
      KansoSpace.md,
      KansoSpace.lg,
      KansoSpace.xl,
      KansoSpace.xxl,
    ];
    expect(scale, [4, 8, 12, 16, 24, 32, 48]);
    for (final value in scale) {
      expect(value % 4, 0, reason: '$value is off the 4dp grid');
    }
  });

  test('radius, icon and motion tokens match DESIGN.md', () {
    expect(
      [KansoRadius.sm, KansoRadius.md, KansoRadius.lg, KansoRadius.xl],
      [8, 12, 16, 24],
    );
    expect(KansoIconSize.minTapTarget, greaterThanOrEqualTo(48));
    expect(KansoMotion.fast, lessThan(KansoMotion.medium));
    expect(KansoMotion.medium, lessThan(KansoMotion.slow));
  });

  testWidgets('gutter widens at 600dp and motion turns off on request', (
    tester,
  ) async {
    late double phoneGutter;
    late double tabletGutter;
    late Duration reduced;

    Widget probe(Size size, {bool disableAnimations = false}) {
      return MediaQuery(
        data: MediaQueryData(size: size, disableAnimations: disableAnimations),
        child: Builder(
          builder: (context) {
            if (size.width < 600) {
              phoneGutter = KansoSpace.gutter(context);
            } else {
              tabletGutter = KansoSpace.gutter(context);
            }
            if (disableAnimations) {
              reduced = KansoMotion.of(context, KansoMotion.slow);
            }
            return const SizedBox();
          },
        ),
      );
    }

    await tester.pumpWidget(probe(const Size(390, 800)));
    await tester.pumpWidget(
      probe(const Size(800, 1200), disableAnimations: true),
    );

    expect(phoneGutter, KansoSpace.md);
    expect(tabletGutter, KansoSpace.lg);
    expect(reduced, Duration.zero);
  });
}
