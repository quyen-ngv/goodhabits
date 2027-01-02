import 'package:companion/config/features.dart';
import 'package:companion/data/repositories/settings_repository.dart';
import 'package:companion/domain/models/alarm_mission.dart';
import 'package:companion/domain/models/blocking.dart';
import 'package:companion/domain/models/expense.dart';
import 'package:companion/domain/models/scene.dart';
import 'package:companion/ui/features/settings/view_models/settings_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  // The parts a model answers are hidden for now; they still have to work.
  setUp(() => Features.assistant = true);
  tearDown(() => Features.assistant = false);

  late SharedPreferences preferences;
  late SettingsRepository repository;
  late SettingsViewModel settings;
  late int changes;
  late int noticeUpdates;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    preferences = await SharedPreferences.getInstance();
    repository = SettingsRepository(preferences);
    changes = 0;
    noticeUpdates = 0;
    settings = SettingsViewModel(
      settingsRepository: repository,
      onQuickNoticeChanged: () async => noticeUpdates++,
    )..addListener(() => changes++);
  });

  tearDown(() => settings.dispose());

  /// What the app reads when it is opened the next time.
  SettingsViewModel reopened() {
    final next = SettingsViewModel(
      settingsRepository: SettingsRepository(preferences),
    );
    addTearDown(next.dispose);
    return next;
  }

  test('a new install has the usual settings', () {
    expect(settings.locale, isNull);
    expect(settings.themeMode, ThemeMode.system);
    expect(settings.companionName, 'Momo');
    expect(settings.scene, isNull);
    expect(settings.strictness, Strictness.balanced);
    expect(settings.alarmMission, AlarmMission.standard);
    expect(settings.hasSounds, isTrue);
    expect(settings.asksAwake, isTrue);
    expect(settings.hasQuickNotice, isFalse);
    expect(settings.hasLiveDay, isFalse);
    expect(settings.onboardingDraft, isNull);
    expect(repository.isOnboardingDone, isFalse);
    // Null tells "never asked" from a choice.
    expect(repository.alarmMission, isNull);
    expect(repository.showsLunar, isNull);
    expect(repository.currencyCode, isNull);
    expect(repository.quickReview, '[]');
  });

  test('every setting is announced and kept', () async {
    final steps = <Future<void> Function()>[
      () => settings.setLocale(const Locale('fr')),
      () => settings.setThemeMode(ThemeMode.dark),
      () => settings.setCompanionName('  Bơ  '),
      () => settings.setScene(SceneKind.beach),
      () => settings.setStrictness(Strictness.locked),
      () => settings.setAlarmMission(AlarmMission.shake),
      () => settings.setHasSounds(false),
      () => settings.setAsksAwake(false),
      () => settings.setHasQuickNotice(true),
      () => settings.setHasLiveDay(true),
      () => settings.setShowsLunar(true),
      () => settings.setCurrency(Currency.jpy),
      () => settings.setAssistantServerUrl(' https://example.test '),
    ];
    for (final step in steps) {
      final before = changes;
      await step();
      expect(changes, before + 1);
    }

    final next = reopened();
    expect(next.locale, const Locale('fr'));
    expect(next.themeMode, ThemeMode.dark);
    expect(next.companionName, 'Bơ');
    expect(next.scene, SceneKind.beach);
    expect(next.strictness, Strictness.locked);
    expect(next.alarmMission, AlarmMission.shake);
    expect(next.hasSounds, isFalse);
    expect(next.asksAwake, isFalse);
    expect(next.hasQuickNotice, isTrue);
    expect(next.hasLiveDay, isTrue);
    expect(next.showsLunarFor('en'), isTrue);
    expect(next.currencyFor('en'), Currency.jpy);
    expect(next.assistantServerUrl, 'https://example.test');
  });

  test('a choice can be handed back to the phone', () async {
    await settings.setLocale(const Locale('de'));
    await settings.setThemeMode(ThemeMode.light);
    await settings.setScene(SceneKind.city);
    await settings.setCompanionName('Bơ');
    expect(reopened().themeMode, ThemeMode.light);

    await settings.setLocale(null);
    await settings.setThemeMode(ThemeMode.system);
    await settings.setScene(null);
    await settings.setCompanionName('   ');

    final next = reopened();
    expect(next.locale, isNull);
    expect(next.themeMode, ThemeMode.system);
    expect(next.scene, isNull);
    expect(next.companionName, SettingsRepository.defaultCompanionName);
  });

  test('how firm the pause is, level by level', () async {
    for (final level in Strictness.values) {
      await settings.setStrictness(level);
      expect(reopened().strictness, level);
    }
    // A level this version does not know is the usual one.
    await repository.setStrictnessName('merciless');
    expect(settings.strictness, Strictness.balanced);

    // Each level is firmer than the one before; 0 opens means no limit.
    expect(Strictness.gentle.opens, 0);
    final limited = Strictness.values.skip(1).toList();
    for (var i = 1; i < limited.length; i++) {
      expect(limited[i].opens, lessThan(limited[i - 1].opens));
    }
    for (var i = 1; i < Strictness.values.length; i++) {
      final (softer, firmer) = (Strictness.values[i - 1], Strictness.values[i]);
      expect(firmer.emergencyPasses, lessThan(softer.emergencyPasses));
      expect(firmer.breakWaitSeconds, greaterThan(softer.breakWaitSeconds));
      expect(firmer.waits.first, greaterThan(softer.waits.first));
    }
  });

  test('the lunar date and the currency go by the language until chosen', () {
    expect(settings.showsLunarFor('vi'), isTrue);
    expect(settings.showsLunarFor('en'), isFalse);
    expect(settings.currencyFor('vi'), Currency.vnd);
    expect(settings.currencyFor('de'), Currency.eur);
  });

  test('a lunar date turned off stays off in Vietnamese', () async {
    await settings.setShowsLunar(false);
    expect(reopened().showsLunarFor('vi'), isFalse);
  });

  test('only what shows outside the app is drawn again', () async {
    await settings.setHasQuickNotice(true);
    await settings.setHasLiveDay(true);
    await settings.setLocale(const Locale('vi'));
    expect(noticeUpdates, 3);

    await settings.setHasSounds(false);
    await settings.setThemeMode(ThemeMode.dark);
    expect(noticeUpdates, 3);
  });

  test('finishing the walk-through drops what was half answered', () async {
    await settings.saveOnboardingDraft('{"step":2}');
    expect(reopened().onboardingDraft, '{"step":2}');

    await settings.completeOnboarding();
    expect(repository.isOnboardingDone, isTrue);
    expect(reopened().onboardingDraft, isNull);
  });
}
