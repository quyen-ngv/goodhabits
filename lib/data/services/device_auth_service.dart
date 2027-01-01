import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Checks that the person holding the phone is its owner.
abstract interface class DeviceAuthService {
  /// Asks for the fingerprint, the face or the screen lock, under [title].
  /// True when it was given, and also when the phone has no lock at all,
  /// since there is then nothing to ask for.
  Future<bool> authenticate(String title);

  /// Keeps what is on screen out of screenshots and the list of recent
  /// apps while [isPrivate]. Does nothing where the system cannot.
  Future<void> setScreenPrivate(bool isPrivate);
}

class SystemDeviceAuthService implements DeviceAuthService {
  static const _channel = MethodChannel('companion/auth');

  @override
  Future<bool> authenticate(String title) async {
    try {
      return await _channel.invokeMethod<bool>('authenticate', title) ?? false;
    } on MissingPluginException {
      // Nothing here can ask who is holding the phone, so nobody is let in.
      return false;
    } on PlatformException catch (error) {
      debugPrint('DeviceAuthService: $error');
      return false;
    }
  }

  @override
  Future<void> setScreenPrivate(bool isPrivate) async {
    try {
      await _channel.invokeMethod<void>('setPrivate', isPrivate);
    } on MissingPluginException {
      // The cover the app draws by itself is all there is.
    } on PlatformException catch (error) {
      debugPrint('DeviceAuthService: $error');
    }
  }
}
