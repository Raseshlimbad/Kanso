import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import '../providers/kanso_providers.dart';

/// Visual palette world chosen by the user.
enum KansoThemeStyle {
  pastel('pastel', 'Kanso Pastel', 'Soft pastel accents on calm surfaces'),
  monochrome(
    'monochrome',
    'Pure Monochrome',
    'Pure black & white editorial contrast',
  );

  const KansoThemeStyle(this.storageKey, this.label, this.tagline);

  final String storageKey;
  final String label;
  final String tagline;

  static KansoThemeStyle fromKey(String? raw) {
    return KansoThemeStyle.values.firstWhere(
      (e) => e.storageKey == raw,
      orElse: () => KansoThemeStyle.pastel,
    );
  }
}

/// Brightness mode applicable independently to BOTH Pastel and Monochrome.
enum KansoAppearanceMode {
  system('system', 'Auto (Device)'),
  light('light', 'Light'),
  dark('dark', 'Dark');

  const KansoAppearanceMode(this.storageKey, this.label);

  final String storageKey;
  final String label;

  ThemeMode toFlutterThemeMode() {
    return switch (this) {
      KansoAppearanceMode.system => ThemeMode.system,
      KansoAppearanceMode.light => ThemeMode.light,
      KansoAppearanceMode.dark => ThemeMode.dark,
    };
  }

  static KansoAppearanceMode fromKey(String? raw) {
    return KansoAppearanceMode.values.firstWhere(
      (e) => e.storageKey == raw,
      orElse: () => KansoAppearanceMode.system,
    );
  }
}

/// Five unmistakably distinct, 100% offline-bundled OFL font styles.
enum KansoFontStyle {
  outfit(
    'outfit',
    'Outfit',
    'Kanso Geometric',
    'Outfit · Clean modern poise',
    'good morning.',
  ),
  bricolage(
    'bricolage',
    'BricolageGrotesque',
    'Bricolage',
    'Bricolage Grotesque · Expressive neo-grotesk',
    'daily rhythm.',
  ),
  fraunces(
    'fraunces',
    'Fraunces',
    'Editorial Serif',
    'Fraunces · Warm optical-size serif',
    'reflect deeply.',
  ),
  syne(
    'syne',
    'Syne',
    'Studio Avant',
    'Syne · Wide architectural studio type',
    'kanso studio.',
  ),
  jetbrainsMono(
    'jetbrains_mono',
    'JetBrainsMono',
    'Instrument Mono',
    'JetBrains Mono · Precision monospace',
    '49 day streak.',
  );

  const KansoFontStyle(
    this.storageKey,
    this.fontFamily,
    this.label,
    this.subtitle,
    this.previewSample,
  );

  final String storageKey;
  final String fontFamily;
  final String label;
  final String subtitle;
  final String previewSample;

  static KansoFontStyle fromKey(String? raw) {
    return KansoFontStyle.values.firstWhere(
      (e) => e.storageKey == raw,
      orElse: () => KansoFontStyle.outfit,
    );
  }
}

/// Switchable Android launcher icons (themed monochrome + pastel colors).
enum KansoAppIcon {
  defaultIcon(
    'default',
    'Kanso Classic',
    Color(0xFF0D0E11),
    Color(0xFFA8D5BA),
    isMultiPastel: true,
  ),
  obsidianInk(
    'obsidian_ink',
    'Obsidian Ink',
    Color(0xFF000000),
    Color(0xFFFFFFFF),
  ),
  alabasterPaper(
    'alabaster_paper',
    'Alabaster Paper',
    Color(0xFFFFFFFF),
    Color(0xFF111214),
  ),
  matcha('matcha', 'Matcha', Color(0xFFA8D5BA), Color(0xFF111214)),
  sky('sky', 'Powder Sky', Color(0xFFA5D1F3), Color(0xFF111214)),
  lavender('lavender', 'Lavender', Color(0xFFC7B8EA), Color(0xFF111214)),
  peach('peach', 'Warm Peach', Color(0xFFF6C6A5), Color(0xFF111214)),
  rose('rose', 'Blush Rose', Color(0xFFF2B5C4), Color(0xFF111214));

  const KansoAppIcon(
    this.aliasKey,
    this.label,
    this.backgroundColor,
    this.foregroundColor, {
    this.isMultiPastel = false,
  });

  final String aliasKey;
  final String label;
  final Color backgroundColor;
  final Color foregroundColor;
  final bool isMultiPastel;

  static KansoAppIcon fromKey(String? raw) {
    return KansoAppIcon.values.firstWhere(
      (e) => e.aliasKey == raw,
      orElse: () => KansoAppIcon.defaultIcon,
    );
  }
}

@immutable
class KansoAppearanceSettings {
  const KansoAppearanceSettings({
    this.themeStyle = KansoThemeStyle.pastel,
    this.appearanceMode = KansoAppearanceMode.system,
    this.fontStyle = KansoFontStyle.outfit,
    this.appIcon = KansoAppIcon.defaultIcon,
  });

  final KansoThemeStyle themeStyle;
  final KansoAppearanceMode appearanceMode;
  final KansoFontStyle fontStyle;
  final KansoAppIcon appIcon;

  KansoAppearanceSettings copyWith({
    KansoThemeStyle? themeStyle,
    KansoAppearanceMode? appearanceMode,
    KansoFontStyle? fontStyle,
    KansoAppIcon? appIcon,
  }) {
    return KansoAppearanceSettings(
      themeStyle: themeStyle ?? this.themeStyle,
      appearanceMode: appearanceMode ?? this.appearanceMode,
      fontStyle: fontStyle ?? this.fontStyle,
      appIcon: appIcon ?? this.appIcon,
    );
  }
}

/// Applies the bundled offline [KansoFontStyle] across any [TextTheme] or style.
abstract final class KansoTypography {
  /// Kept for backward compatibility with tests; bundled fonts work offline.
  static bool useSystemFallback = false;

  static TextTheme applyToTextTheme(KansoFontStyle style, TextTheme base) {
    return base.apply(fontFamily: style.fontFamily);
  }

  static TextStyle previewStyle(KansoFontStyle style, TextStyle base) {
    return base.copyWith(fontFamily: style.fontFamily);
  }
}

final appearanceControllerProvider =
    NotifierProvider<AppearanceController, KansoAppearanceSettings>(
      AppearanceController.new,
    );

class AppearanceController extends Notifier<KansoAppearanceSettings> {
  static const _keyThemeStyle = 'appearance.theme_style';
  static const _keyAppearanceMode = 'appearance.mode';
  static const _keyFontStyle = 'appearance.font_style';
  static const _keyAppIcon = 'appearance.app_icon';
  static const _iconChannel = MethodChannel('com.rasesh.kanso/app_icon');

  bool _hydrated = false;

  @override
  KansoAppearanceSettings build() {
    if (!_hydrated) {
      _hydrated = true;
      unawaited(_hydrateFromDatabase());
    }
    return const KansoAppearanceSettings();
  }

  Future<void> _hydrateFromDatabase() async {
    try {
      final db = ref.read(kansoDatabaseProvider).raw;
      final rows = await db.query('app_preferences');
      if (rows.isEmpty) return;

      final map = <String, String>{
        for (final row in rows)
          row['pref_key'] as String: row['pref_value'] as String,
      };

      state = KansoAppearanceSettings(
        themeStyle: KansoThemeStyle.fromKey(map[_keyThemeStyle]),
        appearanceMode: KansoAppearanceMode.fromKey(map[_keyAppearanceMode]),
        fontStyle: KansoFontStyle.fromKey(map[_keyFontStyle]),
        appIcon: KansoAppIcon.fromKey(map[_keyAppIcon]),
      );
    } catch (_) {
      // Safe fallback in widget tests where kansoDatabaseProvider is not mounted.
    }
  }

  Future<void> setThemeStyle(KansoThemeStyle style) async {
    state = state.copyWith(themeStyle: style);
    await _persist(_keyThemeStyle, style.storageKey);
  }

  Future<void> setAppearanceMode(KansoAppearanceMode mode) async {
    state = state.copyWith(appearanceMode: mode);
    await _persist(_keyAppearanceMode, mode.storageKey);
  }

  Future<void> setFontStyle(KansoFontStyle font) async {
    state = state.copyWith(fontStyle: font);
    await _persist(_keyFontStyle, font.storageKey);
  }

  Future<bool> setAppIcon(KansoAppIcon icon) async {
    state = state.copyWith(appIcon: icon);
    await _persist(_keyAppIcon, icon.aliasKey);
    try {
      await _iconChannel.invokeMethod<bool>('setIcon', {
        'iconKey': icon.aliasKey,
      });
      return true;
    } catch (_) {
      // MissingPluginException on non-Android or in widget tests.
      return false;
    }
  }

  Future<void> _persist(String key, String value) async {
    try {
      final db = ref.read(kansoDatabaseProvider).raw;
      await db.insert('app_preferences', {
        'pref_key': key,
        'pref_value': value,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    } catch (_) {
      // Ignore persistence failures when running without a mounted DB (tests).
    }
  }
}
