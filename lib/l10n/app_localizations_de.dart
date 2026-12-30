// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Companion';

  @override
  String get todaySectionTitle => 'Heute';

  @override
  String todayProgress(int done, int total) {
    return '$done von $total erledigt';
  }

  @override
  String get emptyTodayTitle => 'Noch nichts geplant';

  @override
  String get emptyTodayBody =>
      'Füge eine Kleinigkeit hinzu, die du lieber tun würdest als zu scrollen.';

  @override
  String get addItem => 'Hinzufügen';

  @override
  String get addItemHint => 'Was möchtest du tun?';

  @override
  String get kindTodo => 'Aufgabe';

  @override
  String get kindHabit => 'Gewohnheit';

  @override
  String get habitRepeatsDaily => 'Jeden Tag';

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage in Folge',
      one: '1 Tag in Folge',
    );
    return '$_temp0';
  }

  @override
  String get delete => 'Löschen';

  @override
  String get itemDeleted => 'Gelöscht';

  @override
  String get loadError => 'Etwas ist schiefgelaufen. Bitte versuche es erneut.';

  @override
  String get retry => 'Erneut versuchen';

  @override
  String get moodSleepy => 'Wollen wir etwas Kleines für heute planen?';

  @override
  String get moodWaiting => 'Ich bin da. Womit fangen wir an?';

  @override
  String get moodHappy => 'Schön. Du kommst voran.';

  @override
  String get moodProud => 'Alles erledigt. Du warst heute da.';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get language => 'Sprache';

  @override
  String get languageSystem => 'Systemstandard';

  @override
  String get settingsApps => 'Apps, die du reduzieren willst';

  @override
  String get settingsCompanionName => 'Name deines Begleiters';

  @override
  String get save => 'Speichern';

  @override
  String get next => 'Weiter';

  @override
  String get notNow => 'Nicht jetzt';

  @override
  String get getStarted => 'Los geht\'s';

  @override
  String get notesTitle => 'Notizen';

  @override
  String get notesHint => 'Schnelle Notiz schreiben …';

  @override
  String get notesEmptyTitle => 'Noch keine Notizen';

  @override
  String get notesEmptyBody =>
      'Schreib einen Gedanken auf, damit er nicht weiter in deinem Kopf kreist.';

  @override
  String get summaryTitle => 'Dein Tag';

  @override
  String get summaryDoneLabel => 'Heute erledigt';

  @override
  String get summaryResistedLabel => 'Mal aufs Scrollen verzichtet';

  @override
  String get summaryContinuedLabel => 'Mal trotzdem gescrollt';

  @override
  String get summaryClosing => 'Du warst heute da. Das zählt.';

  @override
  String get reminderAdd => 'Erinnerung hinzufügen';

  @override
  String reminderAt(String time) {
    return 'Erinnerung um $time';
  }

  @override
  String get reminderRemove => 'Erinnerung entfernen';

  @override
  String get reminderBody => 'Wollen wir das jetzt machen?';

  @override
  String get reminderChannelName => 'Erinnerungen';

  @override
  String get onboardingWelcomeTitle => 'Lerne deinen Begleiter kennen';

  @override
  String get onboardingWelcomeBody =>
      'Er leistet dir Gesellschaft, während du weniger scrollst und mehr von dem tust, was dir wichtig ist.';

  @override
  String get onboardingNameLabel => 'Gib ihm einen Namen';

  @override
  String get appsTitle => 'Welche Apps möchtest du weniger nutzen?';

  @override
  String get appsBody => 'Dein Begleiter meldet sich, wenn du sie öffnest.';

  @override
  String get appsNoneInstalled =>
      'Keine der unterstützten Apps ist auf diesem Handy installiert.';

  @override
  String get blockerUnsupported =>
      'Das Dazwischengehen bei Apps ist auf diesem Gerät noch nicht verfügbar.';

  @override
  String get permissionTitle => 'Lass deinen Begleiter dazwischengehen';

  @override
  String get permissionBody =>
      'Um zu bemerken, wenn du diese Apps öffnest, braucht Companion die Berechtigung für Bedienungshilfen. Es sieht nur, welche App geöffnet ist, nie den Inhalt deines Bildschirms, und nichts verlässt dein Handy.';

  @override
  String get permissionSteps =>
      'Suche in den Einstellungen, die sich öffnen, unter den installierten Apps nach Companion und schalte es ein.';

  @override
  String get permissionOpenSettings => 'Einstellungen öffnen';

  @override
  String get permissionGranted => 'Berechtigung ist an';

  @override
  String get permissionMissing =>
      'Die Berechtigung ist aus, daher kann dein Begleiter noch nicht dazwischengehen.';

  @override
  String interceptTitle(String app) {
    return 'Bevor du $app öffnest …';
  }

  @override
  String get interceptSuggest => 'Wie wäre es stattdessen damit?';

  @override
  String get interceptNoSuggestions =>
      'Atme kurz durch. Willst du jetzt wirklich scrollen?';

  @override
  String get interceptLeave => 'Ich lasse es';

  @override
  String interceptContinue(String app, int minutes) {
    return '$app für $minutes Min. öffnen';
  }

  @override
  String interceptWait(int seconds) {
    return 'Warte $seconds s';
  }

  @override
  String get gardenTitle => 'Dein Garten';

  @override
  String gardenBloomDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage in Blüte',
      one: '1 Tag in Blüte',
      zero: 'Noch keine Blüten',
    );
    return '$_temp0';
  }

  @override
  String get gardenRule =>
      'Alles, was du erledigst, und jedes Mal, wenn du nicht scrollst, lässt die Pflanze von heute ein Stück wachsen. Nach vier Schritten blüht sie.';

  @override
  String get interceptPlantHint =>
      'Lass es jetzt, und die Pflanze von heute wächst ein Stück.';

  @override
  String get flowerDaisy => 'Gänseblümchen';

  @override
  String get flowerCosmos => 'Kosmee';

  @override
  String get flowerTulip => 'Tulpe';

  @override
  String get flowerForgetMeNot => 'Vergissmeinnicht';

  @override
  String get flowerSunflower => 'Sonnenblume';

  @override
  String get flowerMoonflower => 'Mondblume';

  @override
  String get seedMystery => 'Geheimnisvoller Samen';

  @override
  String seedStepsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch $count Schritte bis zur Blüte',
      one: 'Noch 1 Schritt bis zur Blüte',
    );
    return '$_temp0';
  }

  @override
  String get seedBloomed => 'Blüht heute';

  @override
  String get seedNew => 'Neu in deiner Sammlung';

  @override
  String get summaryStreakLabel => 'Tage in Folge mit wachsender Pflanze';

  @override
  String get collectionTitle => 'Sammlung';

  @override
  String collectionCount(int found, int total) {
    return '$found von $total';
  }

  @override
  String get collectionHint =>
      'Jeder Tag verbirgt einen Samen. Lass ihn blühen, um zu sehen, was er ist.';

  @override
  String get greetingMorning => 'Guten Morgen';

  @override
  String get greetingDay => 'Guten Tag';

  @override
  String get greetingEvening => 'Guten Abend';

  @override
  String get sectionHabits => 'Tägliche Gewohnheiten';

  @override
  String get sectionTodos => 'Aufgaben';

  @override
  String get composerHint => 'Aufgabe oder Gewohnheit hinzufügen…';

  @override
  String get editItem => 'Bearbeiten';

  @override
  String get saveItem => 'Speichern';

  @override
  String get iconLabel => 'Symbol';

  @override
  String get ideasLabel => 'Schnelle Ideen';

  @override
  String get presetWater => 'Wasser trinken';

  @override
  String get presetRead => '10 Minuten lesen';

  @override
  String get presetWalk => 'Spazieren gehen';

  @override
  String get presetCalm => '5 Minuten atmen';

  @override
  String get presetSleep => 'Um 23 Uhr im Bett';

  @override
  String get presetPhone => '30 Minuten ohne Handy';

  @override
  String get listHint => 'Tippen zum Abhaken. Halten und ziehen zum Sortieren.';
}
