import 'package:flutter/widgets.dart';

import '../../../../data/repositories/settings_repository.dart';

class SettingsViewModel extends ChangeNotifier {
  SettingsViewModel({required SettingsRepository settingsRepository})
    : _settingsRepository = settingsRepository;

  final SettingsRepository _settingsRepository;

  /// The chosen language, or null to follow the device.
  Locale? get locale {
    final code = _settingsRepository.localeCode;
    return code == null ? null : Locale(code);
  }

  String get companionName => _settingsRepository.companionName;

  Future<void> setLocale(Locale? locale) async {
    await _settingsRepository.setLocaleCode(locale?.languageCode);
    notifyListeners();
  }

  Future<void> setCompanionName(String name) async {
    await _settingsRepository.setCompanionName(name);
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    await _settingsRepository.setOnboardingDone();
    notifyListeners();
  }
}
