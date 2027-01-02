import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../config/features.dart';
import '../../../../data/repositories/settings_repository.dart';
import '../../../../domain/models/alarm_mission.dart';
import '../../../../domain/models/blocking.dart';
import '../../../../domain/models/expense.dart';
import '../../../../domain/models/scene.dart';

class SettingsViewModel extends ChangeNotifier {
  SettingsViewModel({
    required SettingsRepository settingsRepository,
    Future<void> Function()? onQuickNoticeChanged,
  }) : _settingsRepository = settingsRepository,
       _onQuickNoticeChanged = onQuickNoticeChanged;

  final SettingsRepository _settingsRepository;

  /// Puts the pinned notification up or takes it down.
  final Future<void> Function()? _onQuickNoticeChanged;

  bool get hasQuickNotice => _settingsRepository.hasQuickNotice;

  Future<void> setHasQuickNotice(bool value) async {
    await _settingsRepository.setHasQuickNotice(value);
    notifyListeners();
    await _onQuickNoticeChanged?.call();
  }

  bool get hasLiveDay => _settingsRepository.hasLiveDay;

  Future<void> setHasLiveDay(bool value) async {
    await _settingsRepository.setHasLiveDay(value);
    notifyListeners();
    // The same hook brings what is shown outside the app up to date.
    await _onQuickNoticeChanged?.call();
  }

  /// The chosen language, or null to follow the device.
  Locale? get locale {
    final code = _settingsRepository.localeCode;
    return code == null ? null : Locale(code);
  }

  /// Light, dark, or whatever the device uses.
  ThemeMode get themeMode => switch (_settingsRepository.themeName) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    _ => ThemeMode.system,
  };

  Future<void> setThemeMode(ThemeMode mode) async {
    await _settingsRepository.setThemeName(switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => null,
    });
    notifyListeners();
  }

  String get companionName => _settingsRepository.companionName;

  /// The currency amounts are shown in: the chosen one, or else the usual
  /// one for [languageCode].
  Currency currencyFor(String languageCode) =>
      Currency.byCode(_settingsRepository.currencyCode) ??
      Currency.forLanguage(languageCode);

  /// Whether the lunar date is shown: as the user chose, or else on for
  /// Vietnamese, where it is part of everyday life.
  bool showsLunarFor(String languageCode) =>
      _settingsRepository.showsLunar ?? languageCode.startsWith('vi');

  /// The scenery the user chose, or null when it follows their region.
  SceneKind? get scene => SceneKind.byName(_settingsRepository.sceneName);

  Future<void> setScene(SceneKind? scene) async {
    await _settingsRepository.setSceneName(scene?.name);
    notifyListeners();
  }

  /// How firmly the pause holds: opens a day, first wait, emergency passes.
  Strictness get strictness =>
      Strictness.byName(_settingsRepository.strictnessName);

  Future<void> setStrictness(Strictness value) async {
    await _settingsRepository.setStrictnessName(value.name);
    notifyListeners();
  }

  bool get sendsHeadsUp => _settingsRepository.sendsHeadsUp;

  Future<void> setSendsHeadsUp(bool value) async {
    await _settingsRepository.setSendsHeadsUp(value);
    notifyListeners();
  }

  /// Whether there is a server the companion can answer from.
  bool get hasAssistantServer =>
      _settingsRepository.assistantServerUrl.trim().isNotEmpty;

  /// Whether the user agreed to what is sent to it.
  bool get allowsAssistant => _settingsRepository.allowsAssistant ?? false;

  Future<void> setAllowsAssistant(bool value) async {
    await _settingsRepository.setAllowsAssistant(value);
    notifyListeners();
  }

  bool get hasSounds => _settingsRepository.hasSounds;

  Future<void> setHasSounds(bool value) async {
    await _settingsRepository.setHasSounds(value);
    notifyListeners();
  }

  /// The walk-through as far as it was answered, as JSON.
  String? get onboardingDraft => _settingsRepository.onboardingDraft;

  Future<void> saveOnboardingDraft(String json) =>
      _settingsRepository.setOnboardingDraft(json);

  bool get asksAwake => _settingsRepository.asksAwake;

  /// What quiets an alarm that names no way of its own.
  AlarmMission get alarmMission =>
      _settingsRepository.alarmMission ?? AlarmMission.standard;

  Future<void> setAlarmMission(AlarmMission mission) async {
    await _settingsRepository.setAlarmMission(mission);
    notifyListeners();
  }

  Future<void> setAsksAwake(bool value) async {
    await _settingsRepository.setAsksAwake(value);
    notifyListeners();
  }

  Future<void> setShowsLunar(bool value) async {
    await _settingsRepository.setShowsLunar(value);
    notifyListeners();
  }

  Future<void> setCurrency(Currency currency) async {
    await _settingsRepository.setCurrencyCode(currency.code);
    notifyListeners();
  }

  Future<void> setLocale(Locale? locale) async {
    await _settingsRepository.setLocaleCode(locale?.languageCode);
    notifyListeners();
    // Its texts are in the old language until it is drawn again.
    await _onQuickNoticeChanged?.call();
  }

  Future<void> setCompanionName(String name) async {
    await _settingsRepository.setCompanionName(name);
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    await _settingsRepository.setOnboardingDone();
    await _settingsRepository.setOnboardingDraft(null);
    notifyListeners();
  }

  /// Whether the address of the chat server can be typed: only while
  /// developing. In a released app it would let anyone point the chat, and
  /// what is said in it, at a server of their choosing.
  bool get showsAssistantServer => kDebugMode && Features.assistant;

  /// Where the chat is answered, or empty for answers from the device.
  String get assistantServerUrl => _settingsRepository.assistantServerUrl;

  Future<void> setAssistantServerUrl(String url) async {
    await _settingsRepository.setAssistantServerUrl(url);
    notifyListeners();
  }
}
