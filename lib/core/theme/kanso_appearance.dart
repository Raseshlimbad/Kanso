import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sqflite/sqflite.dart';

import '../providers/kanso_providers.dart';

/// Visual palette world chosen by the user.
enum KansoThemeStyle {
  pastel('pastel', 'Kanso Pastel', 'Soft pastel accents on calm surfaces'),
  monochrome(
    'monochrome',
    'Stoic Monochrome',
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

/// Five curated open-source font personalities for Kanso.
enum KansoFontStyle {
  stoicSans(
    'stoic_sans',
    'Stoic Sans',
    'Plus Jakarta Sans · Bold geometric editorial',
    'good morning.',
  ),
  cleanUi(
    'clean_ui',
    'Clean UI',
    'DM Sans · Crisp HabitKit-style clarity',
    'daily rhythm.',
  ),
  calmReader(
    'calm_reader',
    'Calm Reader',
    'Lexend · Wide-aperture, low visual stress',
    'quiet focus.',
  ),
  journalSerif(
    'journal_serif',
    'Journal Serif',
    'Lora · Classic printed philosophy notebook',
    'reflect deeply.',
  ),
  studioGrotesk(
    'studio_grotesk',
    'Studio Grotesk',
    'Space Grotesk · Sharp architectural numbers',
    '49 day streak.',
  );

  const KansoFontStyle(
    this.storageKey,
    this.label,
    this.subtitle,
    this.previewSample,
  );

  final String storageKey;
  final String label;
  final String subtitle;
  final String previewSample;

  static KansoFontStyle fromKey(String? raw) {
    return KansoFontStyle.values.firstWhere(
      (e) => e.storageKey == raw,
      orElse: () => KansoFontStyle.stoicSans,
    );
  }
}

@immutable
class KansoAppearanceSettings {
  const KansoAppearanceSettings({
    this.themeStyle = KansoThemeStyle.pastel,
    this.appearanceMode = KansoAppearanceMode.system,
    this.fontStyle = KansoFontStyle.stoicSans,
  });

  final KansoThemeStyle themeStyle;
  final KansoAppearanceMode appearanceMode;
  final KansoFontStyle fontStyle;

  KansoAppearanceSettings copyWith({
    KansoThemeStyle? themeStyle,
    KansoAppearanceMode? appearanceMode,
    KansoFontStyle? fontStyle,
  }) {
    return KansoAppearanceSettings(
      themeStyle: themeStyle ?? this.themeStyle,
      appearanceMode: appearanceMode ?? this.appearanceMode,
      fontStyle: fontStyle ?? this.fontStyle,
    );
  }
}

/// Applies the selected [KansoFontStyle] across a [TextTheme] or preview style.
/// Set [useSystemFallback] to `true` in unit/widget tests to prevent network
/// font fetches under Flutter's test HTTP binding.
abstract final class KansoTypography {
  static bool useSystemFallback = false;

  static TextTheme applyToTextTheme(KansoFontStyle style, TextTheme base) {
    if (useSystemFallback) {
      return switch (style) {
        KansoFontStyle.journalSerif => base.apply(fontFamily: 'serif'),
        KansoFontStyle.studioGrotesk => base.apply(fontFamily: 'monospace'),
        _ => base,
      };
    }

    return switch (style) {
      KansoFontStyle.stoicSans => GoogleFonts.plusJakartaSansTextTheme(base),
      KansoFontStyle.cleanUi => GoogleFonts.dmSansTextTheme(base),
      KansoFontStyle.calmReader => GoogleFonts.lexendTextTheme(base),
      KansoFontStyle.journalSerif => GoogleFonts.loraTextTheme(base),
      KansoFontStyle.studioGrotesk => GoogleFonts.spaceGroteskTextTheme(base),
    };
  }

  static TextStyle previewStyle(KansoFontStyle style, TextStyle base) {
    if (useSystemFallback) {
      return switch (style) {
        KansoFontStyle.journalSerif => base.copyWith(fontFamily: 'serif'),
        KansoFontStyle.studioGrotesk => base.copyWith(fontFamily: 'monospace'),
        _ => base,
      };
    }

    return switch (style) {
      KansoFontStyle.stoicSans => GoogleFonts.plusJakartaSans(textStyle: base),
      KansoFontStyle.cleanUi => GoogleFonts.dmSans(textStyle: base),
      KansoFontStyle.calmReader => GoogleFonts.lexend(textStyle: base),
      KansoFontStyle.journalSerif => GoogleFonts.lora(textStyle: base),
      KansoFontStyle.studioGrotesk => GoogleFonts.spaceGrotesk(textStyle: base),
    };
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
