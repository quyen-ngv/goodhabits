import 'dart:async';

import 'package:flutter/services.dart';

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

  /// Lets [package] be used for [minutes] and opens it.
  Future<void> grantPass(String package, int minutes);

  /// Leaves to the phone's home screen.
  Future<void> goHome();
}

class MethodChannelBlockerService implements BlockerService {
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
  Future<bool> isEnabled() async =>
      await _channel.invokeMethod<bool>('isServiceEnabled') ?? false;

  @override
  Future<void> openPermissionSettings() =>
      _channel.invokeMethod<void>('openAccessibilitySettings');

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
}

/// Used where stepping in front of apps is not built yet (iOS for now).
class UnsupportedBlockerService implements BlockerService {
  @override
  bool get isSupported => false;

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
  Future<Set<String>> blockedPackages() async => const {};

  @override
  Future<void> setBlockedPackages(Set<String> packages) async {}

  @override
  Future<void> grantPass(String package, int minutes) async {}

  @override
  Future<void> goHome() async {}
}
