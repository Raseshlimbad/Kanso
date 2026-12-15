import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kanso/core/ui/kanso_ui.dart';
import 'package:kanso/features/ideas/presentation/controllers/ideas_controller.dart';
import 'package:kanso/features/ideas/presentation/screens/ideas_screen.dart';
import 'package:kanso/features/ideas/presentation/screens/thinking_time_screen.dart';

import '../../../../helpers/fake_controllers.dart';
import '../../../../helpers/pump_kanso_app.dart';

void main() {
  testWidgets('Ideas tab opens and shows pinned ideas', (tester) async {
    await pumpKansoApp(tester);
    await openTab(tester, 'Ideas');

    expect(find.byType(IdeasScreen), findsOneWidget);
    expect(find.text('PINNED'), findsOneWidget);
    expect(find.text('Kanso Pastel Widget'), findsOneWidget);
  });

  testWidgets('no ideas shows the empty state with a create button', (
    tester,
  ) async {
    await pumpKansoApp(
      tester,
      overrides: [ideasControllerProvider.overrideWith(_NoIdeasController.new)],
    );
    await openTab(tester, 'Ideas');

    expect(find.byType(KansoEmptyState), findsOneWidget);
    expect(find.text('Capture thoughts before they fade'), findsOneWidget);
    expect(find.text('Dump your first idea'), findsOneWidget);
  });

  testWidgets('a search with no results offers to clear filters', (
    tester,
  ) async {
    await pumpKansoApp(
      tester,
      overrides: [
        ideasControllerProvider.overrideWith(_NoMatchesController.new),
      ],
    );
    await openTab(tester, 'Ideas');

    expect(find.text('No matching ideas'), findsOneWidget);
    expect(find.text('Clear filters'), findsOneWidget);
  });

  testWidgets('long-press opens quick actions for the idea', (tester) async {
    await pumpKansoApp(tester);
    await openTab(tester, 'Ideas');

    await tester.longPress(find.text('Kanso Pastel Widget'));
    await tester.pumpAndSettle();

    expect(find.text('Unpin idea'), findsOneWidget);
    expect(find.text('Copy text'), findsOneWidget);
  });

  testWidgets('the ⋮ button on a card opens the same quick actions', (
    tester,
  ) async {
    await pumpKansoApp(tester);
    await openTab(tester, 'Ideas');

    await tester.tap(find.byTooltip('Idea actions').first);
    await tester.pumpAndSettle();
    expect(find.text('Copy text'), findsOneWidget);
  });

  testWidgets('search stays visible while the cards scroll', (tester) async {
    await pumpKansoApp(tester);
    await openTab(tester, 'Ideas');

    final searchTop = tester.getTopLeft(find.byType(TextField)).dy;
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.byType(TextField)).dy, searchTop);
  });

  testWidgets('Ideas and Thinking time fit a phone at 200% text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpKansoApp(tester);
    await openTab(tester, 'Ideas');
    await tester.tap(find.byTooltip('Thinking time'));
    await tester.pumpAndSettle();
    expect(find.byType(ThinkingTimeScreen), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Let go'),
      300,
      scrollable: _thinkingScroll,
    );
    await tester.pumpAndSettle();
    // Any overflow is reported by the framework and fails the test.
  });

  testWidgets('platform tabs show counts and filter tickets by stage', (
    tester,
  ) async {
    await pumpKansoApp(tester);
    await openTab(tester, 'Ideas');

    expect(find.text('1 WAITING · 0 GROWING · 0 BLOOMED'), findsOneWidget);
    expect(find.text('Waiting 1'), findsOneWidget);
    await tester.tap(find.text('Growing 0'));
    await tester.pumpAndSettle();
    expect(find.text('Nothing growing yet'), findsOneWidget);
    await tester.tap(find.text('All 1'));
    await tester.pumpAndSettle();
    expect(find.text('Kanso Pastel Widget'), findsOneWidget);
  });

  testWidgets('tapping a ticket opens Thinking time with its questions', (
    tester,
  ) async {
    await pumpKansoApp(tester);
    await openTab(tester, 'Ideas');
    await tester.tap(find.text('Kanso Pastel Widget'));
    await tester.pumpAndSettle();

    expect(find.byType(ThinkingTimeScreen), findsOneWidget);
    expect(find.text('WHY DOES IT MATTER?'), findsOneWidget);
    expect(find.text('Punch forward to Sprout'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Make it a ritual'),
      300,
      scrollable: _thinkingScroll,
    );
    expect(find.text('Make it a ritual'), findsOneWidget);
  });

  testWidgets('the + button opens Dump it here', (tester) async {
    await pumpKansoApp(tester);
    await openTab(tester, 'Ideas');
    await tester.tap(find.byTooltip('Dump an idea'));
    await tester.pumpAndSettle();

    expect(find.text('Dump it here'), findsOneWidget);
    expect(find.text('Where was your head?'), findsOneWidget);
    expect(find.text('Shower'), findsOneWidget);
  });
}

final Finder _thinkingScroll =
    find
        .descendant(
          of: find.byType(ThinkingTimeScreen),
          matching: find.byType(Scrollable),
        )
        .first;

class _NoIdeasController extends IdeasController {
  @override
  Future<IdeasViewState> build() async => const IdeasViewState(
    allIdeas: [],
    filteredIdeas: [],
    allTags: [],
    searchQuery: '',
    selectedTag: null,
  );
}

class _NoMatchesController extends FakeIdeasController {
  @override
  Future<IdeasViewState> build() async {
    final real = await super.build();
    return IdeasViewState(
      allIdeas: real.allIdeas,
      filteredIdeas: const [],
      allTags: real.allTags,
      searchQuery: 'zzz',
      selectedTag: null,
    );
  }
}
