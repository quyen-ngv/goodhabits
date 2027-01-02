import 'package:flutter/services.dart';

/// The picture for the lock screen in layers, for the platform to put
/// together by itself when the part of the day or the day changes.
class LockPictures {
  const LockPictures({
    required this.backs,
    required this.companions,
    required this.days,
    required this.width,
    required this.height,
  });

  /// The scenery by part of the day ("morning", "day", "evening", "night").
  /// Empty when it is the one handed over last time.
  final Map<String, Uint8List> backs;

  /// The companion on it, by part of the day; may be empty the same way.
  final Map<String, Uint8List> companions;

  /// What is written on it, by day key.
  final Map<String, Uint8List> days;

  /// The size of the finished picture in pixels.
  final int width;
  final int height;
}

abstract interface class LockScreenService {
  /// Whether the app itself can put a picture on the lock screen. Where it
  /// cannot (iOS) the user sets it up once in the Shortcuts app.
  Future<bool> canSet();

  /// Keeps [pictures] and, where the app can, shows the one for now. False
  /// when the phone did not let it.
  Future<bool> save(LockPictures pictures);

  /// Forgets the pictures and takes ours off the lock screen.
  Future<void> clear();
}

class MethodChannelLockScreenService implements LockScreenService {
  static const _channel = MethodChannel('companion/lock');

  @override
  Future<bool> canSet() async =>
      await _channel.invokeMethod<bool>('canSet') ?? false;

  @override
  Future<bool> save(LockPictures pictures) async =>
      await _channel.invokeMethod<bool>('save', {
        'backs': pictures.backs,
        'companions': pictures.companions,
        'days': pictures.days,
        'width': pictures.width,
        'height': pictures.height,
      }) ??
      false;

  @override
  Future<void> clear() => _channel.invokeMethod<void>('clear');
}

/// Used where there is no lock screen to draw on.
class NoLockScreenService implements LockScreenService {
  @override
  Future<bool> canSet() async => false;

  @override
  Future<bool> save(LockPictures pictures) async => false;

  @override
  Future<void> clear() async {}
}
