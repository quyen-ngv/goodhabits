import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

import '../../config/features.dart';
import '../../domain/models/alarm_mission.dart';

/// User preferences kept on the device.
class SettingsRepository {
  SettingsRepository(this._preferences);

  static const defaultCompanionName = 'Momo';

  static const _localeKey = 'locale';
  static const _companionNameKey = 'companion_name';
  static const _onboardingDoneKey = 'onboarding_done';
  static const _assistantUrlKey = 'assistant_server_url';
  static const _themeKey = 'theme';
  static const _currencyKey = 'currency';
  static const _lunarKey = 'lunar_calendar';

  /// Where chat requests go unless Settings says otherwise, set when the
  /// app is built.
  static const _builtInAssistantUrl = String.fromEnvironment(
    'ASSISTANT_BASE_URL',
  );

  /// The access code the chat server asks for (its `COMPANION_APP_TOKEN`),
  /// set when the app is built. Never typed or stored on the device.
  static const assistantAccessCode = String.fromEnvironment(
    'ASSISTANT_ACCESS_CODE',
  );

  final SharedPreferences _preferences;

  /// A random name for this install, made up on first use. The chat server
  /// counts the day's requests under it; it says nothing about the phone or
  /// the user.
  String get installId {
    final known = _preferences.getString('install_id');
    if (known != null) return known;
    final random = Random.secure();
    final made = [
      for (var i = 0; i < 16; i++)
        random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ].join();
    _preferences.setString('install_id', made);
    return made;
  }

  /// Language code chosen by the user, or null to follow the device.
  String? get localeCode => _preferences.getString(_localeKey);

  Future<void> setLocaleCode(String? code) async {
    if (code == null) {
      await _preferences.remove(_localeKey);
    } else {
      await _preferences.setString(_localeKey, code);
    }
  }

  /// Code of the currency chosen by the user, like "VND", or null to go by
  /// the language.
  String? get currencyCode => _preferences.getString(_currencyKey);

  Future<void> setCurrencyCode(String code) =>
      _preferences.setString(_currencyKey, code);

  /// Whether the user wants the lunar date shown, or null when they never
  /// said, so the language decides.
  bool? get showsLunar => _preferences.getBool(_lunarKey);

  Future<void> setShowsLunar(bool value) =>
      _preferences.setBool(_lunarKey, value);

  /// The name of the [Strictness] the user chose, or null for the usual one.
  String? get strictnessName => _preferences.getString(strictnessKey);

  static const strictnessKey = 'strictness';

  Future<void> setStrictnessName(String name) =>
      _preferences.setString(strictnessKey, name);

  /// Whether the user is asked if they are up a few minutes after an alarm.
  bool get asksAwake => _preferences.getBool('asks_awake') ?? true;

  Future<void> setAsksAwake(bool value) =>
      _preferences.setBool('asks_awake', value);

  /// Whether the companion writes shortly before something is due.
  bool get sendsHeadsUp => _preferences.getBool('heads_up') ?? true;

  Future<void> setSendsHeadsUp(bool value) =>
      _preferences.setBool('heads_up', value);

  /// Whether the user switched the AI on, and with it agreed that what they
  /// write to the companion, and what it needs to know to answer, is sent to
  /// the model. Null, and so off, until they do: the app needs none of it.
  ///
  /// An older build kept a yes under `allows_assistant`. There was no
  /// chatting without it then, so it does not count as having wanted this.
  bool? get allowsAssistant =>
      Features.assistant ? _preferences.getBool('uses_assistant') : false;

  Future<void> setAllowsAssistant(bool value) =>
      _preferences.setBool('uses_assistant', value);

  /// Whether touches and finished things make a small sound.
  bool get hasSounds => _preferences.getBool('sounds') ?? true;

  Future<void> setHasSounds(bool value) =>
      _preferences.setBool('sounds', value);

  /// What was answered in the walk-through so far, as JSON, so it opens
  /// where it was left. Null once it is finished or not begun.
  String? get onboardingDraft => _preferences.getString('onboarding_draft');

  Future<void> setOnboardingDraft(String? json) => json == null
      ? _preferences.remove('onboarding_draft')
      : _preferences.setString('onboarding_draft', json);

  /// Whether a pinned notification with a box to type spending and to-dos
  /// into is shown. Off until the user asks for it.
  bool get hasQuickNotice => _preferences.getBool('quick_notice') ?? false;

  Future<void> setHasQuickNotice(bool value) =>
      _preferences.setBool('quick_notice', value);

  /// Whether today's list is kept in the Dynamic Island and on the Lock
  /// Screen (iOS). Off until the user asks for it.
  bool get hasLiveDay => _preferences.getBool('live_day') ?? false;

  Future<void> setHasLiveDay(bool value) =>
      _preferences.setBool('live_day', value);

  /// The lines read on the phone that the chat model has not looked over
  /// yet, as JSON.
  String get quickReview => _preferences.getString('quick_review') ?? '[]';

  Future<void> setQuickReview(String json) =>
      _preferences.setString('quick_review', json);

  /// Whether this build came with a chat server of its own.
  static bool get hasBuiltInAssistant => _builtInAssistantUrl.isNotEmpty;

  /// What quiets an alarm that names no mission of its own, or null until
  /// the user has been asked.
  AlarmMission? get alarmMission =>
      AlarmMission.named(_preferences.getString('alarm_mission'));

  Future<void> setAlarmMission(AlarmMission mission) =>
      _preferences.setString('alarm_mission', mission.name);

  /// The name of the scenery the user chose, or null to follow the region.
  String? get sceneName => _preferences.getString('scene');

  Future<void> setSceneName(String? name) => name == null
      ? _preferences.remove('scene')
      : _preferences.setString('scene', name);

  /// 'light' or 'dark' as chosen by the user, or null to follow the device.
  String? get themeName => _preferences.getString(_themeKey);

  Future<void> setThemeName(String? name) async {
    if (name == null) {
      await _preferences.remove(_themeKey);
    } else {
      await _preferences.setString(_themeKey, name);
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

  /// Address of the server that answers the chat (see `server/`): the one
  /// typed in Settings, else the one the app was built with. Empty when
  /// there is none, and then the companion answers from the device.
  String get assistantServerUrl => Features.assistant
      ? _preferences.getString(_assistantUrlKey) ?? _builtInAssistantUrl
      : '';

  Future<void> setAssistantServerUrl(String url) =>
      _setOrRemove(_assistantUrlKey, url);

  Future<void> _setOrRemove(String key, String value) async {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      await _preferences.remove(key);
    } else {
      await _preferences.setString(key, trimmed);
    }
  }
}
