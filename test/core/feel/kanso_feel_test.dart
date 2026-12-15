import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/core/feel/kanso_feel.dart';

void main() {
  const on = KansoFeelSettings();

  test('ringer on: sound plays and a light vibration goes with it', () {
    final r = resolveFeel(on, KansoRingerMode.normal);
    expect(r.playSound, isTrue);
    expect(r.vibrate, isTrue);
  });

  test('phone on silent or vibrate: vibration replaces the sound', () {
    for (final mode in [KansoRingerMode.silent, KansoRingerMode.vibrate]) {
      final r = resolveFeel(const KansoFeelSettings(hapticsOn: false), mode);
      expect(r.playSound, isFalse, reason: '$mode');
      expect(r.vibrate, isTrue, reason: '$mode');
    }
  });

  test('both switches off: nothing at all', () {
    final r = resolveFeel(
      const KansoFeelSettings(soundsOn: false, hapticsOn: false),
      KansoRingerMode.silent,
    );
    expect(r.playSound, isFalse);
    expect(r.vibrate, isFalse);
  });

  test('every sound has a bundled file name', () {
    for (final s in KansoSound.values) {
      expect(s.assetPath, 'assets/sounds/${s.fileName}.ogg');
    }
  });
}
