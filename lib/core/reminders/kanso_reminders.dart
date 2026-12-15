import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/kanso_providers.dart';
import 'reminder_spec.dart';

export 'reminder_spec.dart';

final kansoRemindersProvider = Provider<KansoReminders>(
  (ref) => const KansoReminders(),
);

/// Talks to Android's alarm and notification system through the native
/// `com.rasesh.kanso/reminders` channel. Every call is safe in tests and
/// on other platforms: it simply does nothing.
class KansoReminders {
  const KansoReminders();

  static const MethodChannel _channel = MethodChannel(
    'com.rasesh.kanso/reminders',
  );

  /// Replaces every scheduled reminder with [specs].
  Future<void> sync(List<ReminderSpec> specs) async {
    try {
      await _channel.invokeMethod<void>('sync', {
        'reminders': [for (final s in specs) s.toMap()],
      });
    } catch (_) {
      // MissingPluginException in tests.
    }
  }

  /// Whether Android will show Kanso's notifications.
  Future<bool> canNotify() async {
    try {
      return await _channel.invokeMethod<bool>('canNotify') ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Asks for notification permission (Android 13 and newer). Returns
  /// whether notifications are allowed afterwards.
  Future<bool> requestPermission() async {
    try {
      return await _channel.invokeMethod<bool>('requestPermission') ?? false;
    } catch (_) {
      return false;
    }
  }

  /// The screen a tapped notification asked for, once. Null when the app
  /// was opened normally.
  Future<String?> takeLaunchRoute() async {
    try {
      return await _channel.invokeMethod<String>('takeLaunchRoute');
    } catch (_) {
      return null;
    }
  }

  /// Opens Android's notification settings for Kanso.
  Future<void> openSettings() async {
    try {
      await _channel.invokeMethod<void>('openSettings');
    } catch (_) {}
  }
}

/// Where the Thinking time notification leads (same as
/// `KansoRoutes.thinking`; core/reminders keeps no router import).
const String thinkingTimeRoute = '/ideas/think';

/// The weekly Thinking time reminder.
@immutable
class ThinkingTimeSettings {
  const ThinkingTimeSettings({
    this.enabled = false,
    this.weekday = DateTime.sunday,
    this.minuteOfDay = 10 * 60,
  });

  final bool enabled;

  /// 1 = Monday … 7 = Sunday.
  final int weekday;
  final int minuteOfDay;

  ThinkingTimeSettings copyWith({
    bool? enabled,
    int? weekday,
    int? minuteOfDay,
  }) {
    return ThinkingTimeSettings(
      enabled: enabled ?? this.enabled,
      weekday: weekday ?? this.weekday,
      minuteOfDay: minuteOfDay ?? this.minuteOfDay,
    );
  }

  /// The reminder to schedule, or null when it is off.
  ReminderSpec? toSpec() {
    if (!enabled) return null;
    return ReminderSpec(
      id: thinkingTimeReminderId,
      title: 'Thinking time',
      body: 'Ten quiet minutes with the ideas you saved this week.',
      minuteOfDay: minuteOfDay,
      weekdays: [weekday],
      route: thinkingTimeRoute,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ThinkingTimeSettings &&
      other.enabled == enabled &&
      other.weekday == weekday &&
      other.minuteOfDay == minuteOfDay;

  @override
  int get hashCode => Object.hash(enabled, weekday, minuteOfDay);
}

final thinkingTimeProvider =
    NotifierProvider<ThinkingTimeController, ThinkingTimeSettings>(
      ThinkingTimeController.new,
    );

class ThinkingTimeController extends Notifier<ThinkingTimeSettings> {
  static const String keyEnabled = 'reminders.thinking_on';
  static const String keyWeekday = 'reminders.thinking_day';
  static const String keyMinute = 'reminders.thinking_minute';

  @override
  ThinkingTimeSettings build() {
    unawaited(_hydrate());
    return const ThinkingTimeSettings();
  }

  Future<void> _hydrate() async {
    try {
      final map = await ref.read(preferencesRepositoryProvider).getAll();
      const fallback = ThinkingTimeSettings();
      state = ThinkingTimeSettings(
        enabled: map[keyEnabled] == 'true',
        weekday: int.tryParse(map[keyWeekday] ?? '') ?? fallback.weekday,
        minuteOfDay: int.tryParse(map[keyMinute] ?? '') ?? fallback.minuteOfDay,
      );
    } catch (_) {
      // No database in widget tests: keep the defaults.
    }
  }

  Future<void> setEnabled(bool value) async {
    state = state.copyWith(enabled: value);
    await _persist(keyEnabled, '$value');
  }

  Future<void> setWeekday(int weekday) async {
    state = state.copyWith(weekday: weekday);
    await _persist(keyWeekday, '$weekday');
  }

  Future<void> setMinuteOfDay(int minute) async {
    state = state.copyWith(minuteOfDay: minute);
    await _persist(keyMinute, '$minute');
  }

  Future<void> _persist(String key, String value) async {
    try {
      await ref.read(preferencesRepositoryProvider).setValue(key, value);
    } catch (_) {
      // No database in widget tests.
    }
  }
}
