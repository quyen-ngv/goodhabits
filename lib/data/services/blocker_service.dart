import 'dart:async';

import 'package:flutter/services.dart';

import '../../domain/models/block_window.dart';
import '../../domain/models/blocking.dart';

/// Talks to the platform code that notices when a chosen app is opened.
abstract interface class BlockerService {
  /// Whether this device can step in front of other apps at all.
  bool get isSupported;

  /// Emits the package name each time the companion steps in.
  Stream<String> get intercepts;

  /// The interception that started the app, if any. Returned once.
  Future<String?> consumePendingIntercept();

  Future<bool> isEnabled();
  Future<void> openPermissionSettings();
  Future<List<BlockTarget>> installedTargets(List<String> candidates);
  Future<Set<String>> blockedPackages();
  Future<void> setBlockedPackages(Set<String> packages);

  /// Every app on this phone the user could choose, where the app is told
  /// which ones there are.
  Future<List<BlockTarget>> launchableApps();

  /// The icon of [package] as a PNG, or null where it cannot be had.
  Future<Uint8List?> appIcon(String package);

  /// Lets [package] be used for [minutes] and opens it.
  Future<void> grantPass(String package, int minutes);

  /// Seconds each chosen app was in front between [from] and [to], by
  /// package. Null where the system does not tell.
  Future<Map<String, int>?> usage(DateTime from, DateTime to);

  /// Roughly how many minutes the chosen apps were used, by day key, where
  /// the system says no more than "it has been this long by now". A day it
  /// said nothing about is left out.
  Future<Map<String, int>> measuredMinutes();

  /// Leaves to the phone's home screen.
  Future<void> goHome();

  /// Whether the system picks the apps and draws the pause screen itself
  /// (iOS). The app then never learns which apps were chosen, the methods
  /// that work with package names do nothing, and the ones below take over.
  bool get usesSystemShield;

  /// How much is chosen in the system's picker.
  Future<BlockSelection> selection();

  /// Opens the system's picker, asking for the permission first if needed.
  /// Returns the new selection, or null if the user backed out.
  Future<BlockSelection?> pickTargets();

  /// Hands the system's pause screen what it should show.
  Future<void> syncShieldContent(ShieldContent content);

  /// Choices made on the system's pause screen since the last call.
  Future<List<InterceptEvent>> drainEvents();

  /// Stops stepping in front of apps without forgetting which ones were
  /// chosen, and starts again. For when the free days are over: a pause
  /// screen the user cannot switch off must not go on running.
  Future<void> setSuspended(bool isSuspended);

  /// The hours in which nothing opens, week after week. The platform keeps
  /// them, so they hold with the app closed.
  Future<void> setWindows(List<BlockWindow> windows);

  /// Lets every chosen app open freely until [until]; null steps in again at
  /// once. The platform ends it by itself, and goes on counting the use.
  Future<void> setPausedUntil(DateTime? until);

  /// Whether the notifications of the chosen apps are taken away while they
  /// are kept shut. Null where there is nothing to switch: the system does
  /// it by itself, or it cannot be done.
  Future<bool?> isMuting();

  /// Switches that on or off; asks for the permission if it is missing.
  Future<void> setMuting(bool isMuting);
}

/// How the platform code is told about [windows]: only those switched on.
List<Map<String, int>> windowsToPlatform(List<BlockWindow> windows) => [
  for (final window in windows)
    if (window.isOn && window.length >= BlockWindow.minMinutes)
      {
        'start': window.startMinutes,
        'end': window.endMinutes,
        'weekdays': window.weekdays,
      },
];

/// For platforms where the app draws its own pause screen.
mixin NoSystemShield implements BlockerService {
  @override
  Future<Map<String, int>> measuredMinutes() async => const {};

  @override
  bool get usesSystemShield => false;

  @override
  Future<void> setSuspended(bool isSuspended) async {}

  @override
  Future<void> setWindows(List<BlockWindow> windows) async {}

  @override
  Future<void> setPausedUntil(DateTime? until) async {}

  @override
  Future<bool?> isMuting() async => null;

  @override
  Future<void> setMuting(bool isMuting) async {}

  @override
  Future<BlockSelection> selection() async => const BlockSelection();

  @override
  Future<BlockSelection?> pickTargets() async => null;

  @override
  Future<void> syncShieldContent(ShieldContent content) async {}

  @override
  Future<List<InterceptEvent>> drainEvents() async => const [];
}

class MethodChannelBlockerService with NoSystemShield {
  MethodChannelBlockerService() {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onIntercept') {
        _intercepts.add(call.arguments as String);
      }
    });
  }

  static const _channel = MethodChannel('companion/blocker');
  final _intercepts = StreamController<String>.broadcast();

  @override
  bool get isSupported => true;

  @override
  Stream<String> get intercepts => _intercepts.stream;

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

  @override
  Future<bool?> isMuting() => _channel.invokeMethod<bool>('muting');

  @override
  Future<void> setMuting(bool isMuting) =>
      _channel.invokeMethod<void>('setMuting', {'muting': isMuting});

  @override
  Future<bool> isEnabled() async =>
      await _channel.invokeMethod<bool>('isServiceEnabled') ?? false;

  @override
  Future<void> openPermissionSettings() =>
      _channel.invokeMethod<void>('openPermissionSettings');

  @override
  Future<List<BlockTarget>> installedTargets(List<String> candidates) async {
    final rows = await _channel.invokeListMethod<Map<Object?, Object?>>(
      'installedTargets',
      {'packages': candidates},
    );
    return [
      for (final row in rows ?? const <Map<Object?, Object?>>[])
        BlockTarget(
          package: row['package']! as String,
          label: row['label']! as String,
        ),
    ];
  }

  @override
  Future<List<BlockTarget>> launchableApps() async {
    final rows = await _channel.invokeListMethod<Map<Object?, Object?>>(
      'launchableApps',
    );
    return [
      for (final row in rows ?? const <Map<Object?, Object?>>[])
        BlockTarget(
          package: row['package']! as String,
          label: row['label']! as String,
          isTempting:
              temptingPackages.contains(row['package']) ||
              temptingCategories.contains(row['category']),
          isSocial: socialPackages.contains(row['package']),
        ),
    ];
  }

  @override
  Future<Uint8List?> appIcon(String package) => _channel
      .invokeMethod<Uint8List>('appIcon', {'package': package, 'size': 96});

  @override
  Future<Set<String>> blockedPackages() async =>
      (await _channel.invokeListMethod<String>('getBlockedPackages') ??
              const <String>[])
          .toSet();

  @override
  Future<void> setBlockedPackages(Set<String> packages) =>
      _channel.invokeMethod<void>('setBlockedPackages', {
        'packages': packages.toList(),
      });

  @override
  Future<void> grantPass(String package, int minutes) =>
      _channel.invokeMethod<void>('grantPass', {
        'package': package,
        'minutes': minutes,
      });

  @override
  Future<void> goHome() => _channel.invokeMethod<void>('goHome');

  @override
  Future<Map<String, int>?> usage(DateTime from, DateTime to) =>
      _channel.invokeMapMethod<String, int>('usage', {
        'from': from.millisecondsSinceEpoch,
        'to': to.millisecondsSinceEpoch,
      });
}

/// Used where stepping in front of apps is not possible.
class UnsupportedBlockerService with NoSystemShield {
  @override
  bool get isSupported => false;

  @override
  Future<Map<String, int>?> usage(DateTime from, DateTime to) async => null;

  @override
  Stream<String> get intercepts => const Stream.empty();

  @override
  Future<String?> consumePendingIntercept() async => null;

  @override
  Future<bool> isEnabled() async => false;

  @override
  Future<void> openPermissionSettings() async {}

  @override
  Future<List<BlockTarget>> installedTargets(List<String> candidates) async =>
      const [];

  @override
  Future<List<BlockTarget>> launchableApps() async => const [];

  @override
  Future<Uint8List?> appIcon(String package) async => null;

  @override
  Future<Set<String>> blockedPackages() async => const {};

  @override
  Future<void> setBlockedPackages(Set<String> packages) async {}

  @override
  Future<void> grantPass(String package, int minutes) async {}

  @override
  Future<void> goHome() async {}
}
