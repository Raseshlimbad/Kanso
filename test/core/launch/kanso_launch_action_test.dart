import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/core/launch/kanso_launch_action.dart';
import 'package:kanso/core/router/kanso_routes.dart';

void main() {
  test('tabs switch, other screens push', () {
    expect(KansoLaunchAction.parse('/journal')!.kind, KansoLaunchKind.tab);
    expect(KansoLaunchAction.parse('/habits')!.kind, KansoLaunchKind.tab);
    final think = KansoLaunchAction.parse('/ideas/think')!;
    expect(think.kind, KansoLaunchKind.push);
    expect(think.path, '/ideas/think');
    expect(
      KansoLaunchAction.parse(KansoRoutes.stampBook)!.kind,
      KansoLaunchKind.push,
    );
  });

  test('capture reads shared text from the address', () {
    final plain = KansoLaunchAction.parse(KansoRoutes.captureIdea)!;
    expect(plain.kind, KansoLaunchKind.captureIdea);
    expect(plain.sharedText, '');

    final uri = Uri(
      path: KansoRoutes.captureIdea,
      queryParameters: {'text': ' Café & tea: try it\nhttps://x.y/z '},
    );
    final shared = KansoLaunchAction.parse(uri.toString())!;
    expect(shared.sharedText, 'Café & tea: try it\nhttps://x.y/z');
  });

  test('ignores anything that is not a Kanso address', () {
    expect(KansoLaunchAction.parse(null), isNull);
    expect(KansoLaunchAction.parse('https://example.com'), isNull);
    expect(KansoLaunchAction.parse(''), isNull);
  });

  test('shared text becomes a title and, when long, a note', () {
    expect(splitSharedText('  Paint the door  '), (
      title: 'Paint the door',
      note: '',
    ));
    expect(splitSharedText('Recipe\nhttps://food.example/soup'), (
      title: 'Recipe',
      note: 'Recipe\nhttps://food.example/soup',
    ));
    final long = splitSharedText('a' * 100, maxTitle: 10);
    expect(long.title, '${'a' * 9}…');
    expect(long.note, 'a' * 100);
    expect(splitSharedText('   '), (title: '', note: ''));
  });
}
