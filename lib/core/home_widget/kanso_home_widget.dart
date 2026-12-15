import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final kansoHomeWidgetProvider = Provider<KansoHomeWidget>(
  (ref) => const KansoHomeWidget(),
);

/// What the home-screen widget shows.
class HomeWidgetData {
  const HomeWidgetData({
    required this.stamped,
    required this.due,
    required this.seedTitle,
  });

  final int stamped;
  final int due;

  /// Seed of the day, or empty.
  final String seedTitle;

  Map<String, Object> toMap() => {
    'stamped': stamped,
    'due': due,
    'seed': seedTitle,
  };

  @override
  bool operator ==(Object other) =>
      other is HomeWidgetData &&
      other.stamped == stamped &&
      other.due == due &&
      other.seedTitle == seedTitle;

  @override
  int get hashCode => Object.hash(stamped, due, seedTitle);
}

/// Sends today's numbers to the native home-screen widget through the
/// `com.rasesh.kanso/widget` channel. Safe in tests: it does nothing.
class KansoHomeWidget {
  const KansoHomeWidget();

  static const MethodChannel _channel = MethodChannel(
    'com.rasesh.kanso/widget',
  );

  Future<void> update(HomeWidgetData data) async {
    try {
      await _channel.invokeMethod<void>('update', data.toMap());
    } catch (_) {
      // MissingPluginException in tests.
    }
  }
}
