import 'package:shared_preferences/shared_preferences.dart';

/// User preferences kept on the device.
class SettingsRepository {
  SettingsRepository(this._preferences);

  static const defaultCompanionName = 'Momo';

  static const _localeKey = 'locale';
  static const _companionNameKey = 'companion_name';
  static const _onboardingDoneKey = 'onboarding_done';

  final SharedPreferences _preferences;

  /// Language code chosen by the user, or null to follow the device.
  String? get localeCode => _preferences.getString(_localeKey);

  Future<void> setLocaleCode(String? code) async {
    if (code == null) {
      await _preferences.remove(_localeKey);
    } else {
      await _preferences.setString(_localeKey, code);
    }
  }

  String get companionName =>
      _preferences.getString(_companionNameKey) ?? defaultCompanionName;

  /// A blank name falls back to the default.
  Future<void> setCompanionName(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      await _preferences.remove(_companionNameKey);
    } else {
      await _preferences.setString(_companionNameKey, trimmed);
    }
  }

  bool get isOnboardingDone =>
      _preferences.getBool(_onboardingDoneKey) ?? false;

  Future<void> setOnboardingDone() =>
      _preferences.setBool(_onboardingDoneKey, true);
}
