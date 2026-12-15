import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/core/ui/kanso_ui.dart';
import 'package:kanso/features/ideas/presentation/controllers/ideas_controller.dart';
import 'package:kanso/features/ideas/presentation/screens/ideas_screen.dart';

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

  testWidgets('layout toggle switches between grid and list', (tester) async {
    await pumpKansoApp(tester);
    await openTab(tester, 'Ideas');

    final grid = find.byTooltip('Switch to list view');
    final list = find.byTooltip('Switch to grid view');
    final startsInGrid = grid.evaluate().isNotEmpty;
    await tester.tap(startsInGrid ? grid : list);
    await tester.pumpAndSettle();
    expect(
      find.byTooltip(
        startsInGrid ? 'Switch to grid view' : 'Switch to list view',
      ),
      findsOneWidget,
    );
  });
}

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
