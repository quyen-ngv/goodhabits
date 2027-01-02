import 'package:flutter/services.dart';

import '../../domain/models/block_window.dart';
import '../../domain/models/blocking.dart';
import 'blocker_service.dart';

/// Blocking through Apple's Screen Time. The system picks the apps and
/// draws the pause screen; the app only sees opaque keys for what was
/// chosen. A "package" here is such a key.
class IosBlockerService implements BlockerService {
  static const _channel = MethodChannel('companion/blocker');

  @override
  bool get isSupported => true;

  @override
  bool get usesSystemShield => true;

  /// Nothing is pushed: the system opens the app, and whoever sees the app
  /// come to the front asks [consumePendingIntercept].
  @override
  Stream<String> get intercepts => const Stream.empty();

  @override
  Future<String?> consumePendingIntercept() =>
      _channel.invokeMethod<String>('consumePendingIntercept');

  @override
  Future<void> setSuspended(bool isSuspended) =>
      _channel.invokeMethod<void>('setSuspended', {'suspended': isSuspended});

  @override
  Future<void> setWindows(List<BlockWindow> windows) =>
      _channel.invokeMethod<void>('setWindows', {
        'windows': windowsToPlatform(windows),
      });

  @override
  Future<void> setPausedUntil(DateTime? until) => _channel.invokeMethod<void>(
    'setPausedUntil',
    {'until': until?.millisecondsSinceEpoch ?? 0},
  );

  /// An app behind the shield sends nothing: Screen Time sees to it.
  @override
  Future<bool?> isMuting() async => null;

  @override
  Future<void> setMuting(bool isMuting) async {}

  @override
  Future<bool> isEnabled() async =>
      await _channel.invokeMethod<bool>('isAuthorized') ?? false;

  @override
  Future<void> openPermissionSettings() =>
      _channel.invokeMethod<void>('requestAuthorization');

  /// The system only sometimes says what a key is called, so a candidate
  /// without a known name is left out.
  @override
  Future<List<BlockTarget>> installedTargets(List<String> candidates) async {
    final targets = <BlockTarget>[];
    for (final key in candidates) {
      final label = await _channel.invokeMethod<String>('labelFor', {
        'key': key,
      });
      if (label != null) targets.add(BlockTarget(package: key, label: label));
    }
    return targets;
  }

  /// The system keeps the list of apps to itself.
  @override
  Future<List<BlockTarget>> launchableApps() async => const [];

  @override
  Future<Uint8List?> appIcon(String package) async => null;

  @override
  Future<Set<String>> blockedPackages() async => const {};

  /// Only the system's picker can choose; an empty set lets go of it all.
  @override
  Future<void> setBlockedPackages(Set<String> packages) async {
    if (packages.isEmpty) await _channel.invokeMethod<void>('clearSelection');
  }

  /// Lifts the pause screen for a while. The app cannot be opened from
  /// here; the user switches back to it.
  @override
  Future<void> grantPass(String package, int minutes) => _channel
      .invokeMethod<void>('grantPass', {'key': package, 'minutes': minutes});

  /// iOS has no way to send the user to the home screen.
  @override
  Future<void> goHome() async {}

  @override
  Future<BlockSelection> selection() async =>
      _selection(await _channel.invokeMapMethod<String, int>('selection')) ??
      const BlockSelection();

  @override
  Future<BlockSelection?> pickTargets() async =>
      _selection(await _channel.invokeMapMethod<String, int>('pickTargets'));

  @override
  Future<void> syncShieldContent(ShieldContent content) =>
      _channel.invokeMethod<void>('syncShieldContent', content.toMap());

  @override
  Future<List<InterceptEvent>> drainEvents() async {
    final rows = await _channel.invokeListMethod<Map<Object?, Object?>>(
      'drainEvents',
    );
    return [
      for (final row in rows ?? const <Map<Object?, Object?>>[])
        InterceptEvent(
          package: row['key']! as String,
          outcome: InterceptOutcome.values.byName(row['outcome']! as String),
          at: DateTime.fromMillisecondsSinceEpoch(row['at']! as int),
        ),
    ];
  }

  @override
  Future<Map<String, int>> measuredMinutes() async =>
      await _channel.invokeMapMethod<String, int>('measuredMinutes') ??
      const {};

  // The system keeps how long each app was used to itself.
  @override
  Future<Map<String, int>?> usage(DateTime from, DateTime to) async => null;

  BlockSelection? _selection(Map<String, int>? counts) => counts == null
      ? null
      : BlockSelection(
          apps: counts['apps'] ?? 0,
          categories: counts['categories'] ?? 0,
          sites: counts['sites'] ?? 0,
        );
}
