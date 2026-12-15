import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/core/router/kanso_routes.dart';

void main() {
  test('habitDetail builds a child path of habits', () {
    expect(KansoRoutes.habitDetail('h1'), '/habits/h1');
    expect(KansoRoutes.habitDetail('a b/c'), '/habits/a%20b%2Fc');
  });

  test('tabs are in display order and tabIndexOf matches', () {
    expect(KansoRoutes.tabs, [
      KansoRoutes.habits,
      KansoRoutes.ideas,
      KansoRoutes.journal,
      KansoRoutes.analytics,
    ]);
    expect(KansoRoutes.tabIndexOf(KansoRoutes.journal), 2);
    expect(
      () => KansoRoutes.tabIndexOf(KansoRoutes.settings),
      throwsArgumentError,
    );
  });
}
