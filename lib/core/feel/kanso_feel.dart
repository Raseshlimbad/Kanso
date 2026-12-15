import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';

import '../providers/kanso_providers.dart';

/// The four Kanso sounds. Each one is a short, quiet file bundled in
/// `assets/sounds/` and always paired with a small vibration.
enum KansoSound {
  /// Wood-block tick for buttons and + / − steps.
  tap('tap', 'Tap', KansoHaptic.tick),

  /// Soft thud when a habit is stamped done or an entry is saved.
  stamp('stamp', 'Stamp', KansoHaptic.heavy),

  /// Paper rustle when a sheet opens or a section folds.
  paper('paper', 'Paper', KansoHaptic.tick),

  /// Small bell, once a day, when every habit is stamped.
  bell('bell', 'Bell', KansoHaptic.click);

  const KansoSound(this.fileName, this.label, this.haptic);

  final String fileName;
  final String label;
  final KansoHaptic haptic;

  String get assetPath => 'assets/sounds/$fileName.ogg';
}

/// Vibration strengths, matched to Android's built-in haptic effects.
enum KansoHaptic { tick, click, heavy }

/// What the phone's ringer switch is set to.
enum KansoRingerMode { normal, vibrate, silent }

/// Saved Sound & feel choices.
@immutable
class KansoFeelSettings {
  const KansoFeelSettings({this.soundsOn = true, this.hapticsOn = true});

  final bool soundsOn;
  final bool hapticsOn;

  KansoFeelSettings copyWith({bool? soundsOn, bool? hapticsOn}) {
    return KansoFeelSettings(
      soundsOn: soundsOn ?? this.soundsOn,
      hapticsOn: hapticsOn ?? this.hapticsOn,
    );
  }
}

/// What to do for one sound cue, given the settings and the ringer.
/// Pure so it can be unit-tested.
@visibleForTesting
({bool playSound, bool vibrate}) resolveFeel(
  KansoFeelSettings settings,
  KansoRingerMode ringer,
) {
  final ringerOn = ringer == KansoRingerMode.normal;
  final playSound = settings.soundsOn && ringerOn;
  // On a silent or vibrate-only phone, a vibration replaces the sound.
  final vibrate = settings.hapticsOn || (settings.soundsOn && !ringerOn);
  return (playSound: playSound, vibrate: vibrate);
}

final kansoFeelProvider =
    NotifierProvider<KansoFeelController, KansoFeelSettings>(
      KansoFeelController.new,
    );

/// Plays Kanso's sounds and vibrations through the native
/// `com.rasesh.kanso/feel` channel (Android SoundPool + Vibrator).
class KansoFeelController extends Notifier<KansoFeelSettings> {
  static const String keySounds = 'feel.sounds';
  static const String keyHaptics = 'feel.haptics';
  static const String keyBellDay = 'feel.bell_day';
  static const MethodChannel _channel = MethodChannel('com.rasesh.kanso/feel');

  bool _loaded = false;

  @override
  KansoFeelSettings build() {
    unawaited(_hydrate());
    return const KansoFeelSettings();
  }

  Future<void> _hydrate() async {
    try {
      final map = await ref.read(preferencesRepositoryProvider).getAll();
      state = KansoFeelSettings(
        soundsOn: map[keySounds] != 'false',
        hapticsOn: map[keyHaptics] != 'false',
      );
    } catch (_) {
      // No database in widget tests: keep the defaults.
    }
  }

  Future<void> setSoundsOn(bool value) async {
    state = state.copyWith(soundsOn: value);
    await _persist(keySounds, '$value');
  }

  Future<void> setHapticsOn(bool value) async {
    state = state.copyWith(hapticsOn: value);
    await _persist(keyHaptics, '$value');
  }

  /// Plays [sound] (or vibrates instead when the phone is silent).
  /// Never throws: feedback must not break the action it decorates.
  Future<void> play(KansoSound sound) async {
    try {
      final ringer = await _ringerMode();
      final plan = resolveFeel(state, ringer);
      if (plan.vibrate) {
        await _channel.invokeMethod<void>('vibrate', {
          'kind': sound.haptic.name,
        });
      }
      if (plan.playSound) {
        await _ensureLoaded();
        await _channel.invokeMethod<void>('play', {'name': sound.fileName});
      }
    } catch (_) {
      // MissingPluginException in tests or on other platforms.
    }
  }

  /// Rings the bell at most once per calendar day ([dateKey]).
  Future<void> ringDailyBell(String dateKey) async {
    try {
      final prefs = ref.read(preferencesRepositoryProvider);
      final map = await prefs.getAll();
      if (map[keyBellDay] == dateKey) return;
      await prefs.setValue(keyBellDay, dateKey);
    } catch (_) {
      // No database in widget tests: skip the once-a-day guard.
    }
    await play(KansoSound.bell);
  }

  Future<void> _ensureLoaded() async {
    if (_loaded) return;
    await _channel.invokeMethod<void>('load', {
      'sounds': {for (final s in KansoSound.values) s.fileName: s.assetPath},
    });
    _loaded = true;
  }

  Future<KansoRingerMode> _ringerMode() async {
    final raw = await _channel.invokeMethod<String>('ringerMode');
    return KansoRingerMode.values.firstWhere(
      (m) => m.name == raw,
      orElse: () => KansoRingerMode.normal,
    );
  }

  Future<void> _persist(String key, String value) async {
    try {
      await ref.read(preferencesRepositoryProvider).setValue(key, value);
    } catch (_) {
      // No database in widget tests.
    }
  }
}
