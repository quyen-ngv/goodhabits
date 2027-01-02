// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Socius';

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
  String get summaryResistedLabel => 'Mal aufs Scrollen verzichtet';

  @override
  String get summaryContinuedLabel => 'Mal trotzdem gescrollt';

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
      'Um zu bemerken, wenn du diese Apps öffnest, braucht Socius zwei Berechtigungen: Nutzungsdatenzugriff, um zu wissen, welche App geöffnet wurde, und die Anzeige über anderen Apps für den Pausenbildschirm. Es liest nie, was auf deinem Bildschirm steht, und nichts verlässt dein Handy.';

  @override
  String get permissionSteps =>
      'Tippe auf die Schaltfläche, suche Socius und schalte es ein. Komm zurück und tippe noch einmal für die zweite Berechtigung.';

  @override
  String get permissionOpenSettings => 'Einstellungen öffnen';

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
  String get collectionTitle => 'Sammlung';

  @override
  String collectionCount(int found, int total) {
    return '$found von $total';
  }

  @override
  String get greetingMorning => 'Guten Morgen';

  @override
  String get greetingDay => 'Guten Tag';

  @override
  String get greetingEvening => 'Guten Abend';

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
  String get appsChoose => 'Apps auswählen';

  @override
  String appsChosenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Apps oder Gruppen ausgewählt',
      one: '1 App oder Gruppe ausgewählt',
      zero: 'Noch nichts ausgewählt',
    );
    return '$_temp0';
  }

  @override
  String get appsSystemPickerBody =>
      'Dein iPhone fragt nach dem Zugriff auf die Bildschirmzeit und zeigt dann seine eigene Liste. Socius erfährt nur, wie viele du auswählst, nie welche.';

  @override
  String get screenTimeDenied =>
      'Der Zugriff auf die Bildschirmzeit ist aus, deshalb kann dein Begleiter noch nicht dazwischengehen. Tippe noch einmal auf „Apps auswählen“, um ihn zu erlauben.';

  @override
  String get interceptTitleGeneric => 'Bevor du scrollst …';

  @override
  String interceptPassGranted(int minutes) {
    return 'Für $minutes Min. geöffnet. Wechsle zurück, wenn du so weit bist.';
  }

  @override
  String get shieldSeeList => 'Meine Liste ansehen';

  @override
  String get shieldOpenAnyway => 'Trotzdem öffnen';

  @override
  String shieldWaitHint(String seconds, String minutes) {
    return 'Atme kurz durch. Tippe in $seconds s noch einmal, um für $minutes Min. zu öffnen.';
  }

  @override
  String get shieldNudgeTitle => 'Deine Liste wartet';

  @override
  String get shieldNudgeBody =>
      'Gut gemacht. Tippe, um etwas von heute auszusuchen.';

  @override
  String chatOpen(String name) {
    return 'Mit $name chatten';
  }

  @override
  String get chatBack => 'Zurück zu heute';

  @override
  String get chatSend => 'Senden';

  @override
  String get chatClear => 'Chat leeren';

  @override
  String chatEmptyTitle(String name) {
    return 'Hi, ich bin $name';
  }

  @override
  String get chatEmptyBody =>
      'Sag mir, was ich aufschreiben soll. Tippe eins an:';

  @override
  String get chatStarterPlan => 'Plane meinen Tag';

  @override
  String get chatStarterUrge => 'Ich will gerade scrollen';

  @override
  String get chatStarterCheer => 'Wie schlage ich mich?';

  @override
  String chatThinking(String name) {
    return '$name denkt nach';
  }

  @override
  String get chatErrorNetwork =>
      'Ich konnte gerade nicht antworten. Prüfe die Verbindung und versuch es noch einmal.';

  @override
  String get chatErrorKey =>
      'Der KI-Server hat abgelehnt. Prüfe die Serveradresse in den Einstellungen.';

  @override
  String get chatOfflineReply =>
      'Das habe ich nicht verstanden. Tippe @, um zu sehen, was ich aufschreiben kann, oder setz es auf deine Liste:';

  @override
  String get chatOfferAdd => 'Als Aufgabe hinzufügen';

  @override
  String chatActionAdded(String title) {
    return 'Hinzugefügt: $title';
  }

  @override
  String chatActionDone(String title) {
    return 'Erledigt: $title';
  }

  @override
  String chatActionNote(String title) {
    return 'Notiz gespeichert: $title';
  }

  @override
  String get chatPlanEmpty =>
      'Deine Liste ist leer. Nenn mir eine Kleinigkeit, die du lieber tust als scrollen, und ich füge sie hinzu.';

  @override
  String get chatPlanIntro => 'Das ist heute noch offen:';

  @override
  String chatPlanFirst(String title) {
    return 'Fang mit „$title“ an. Nur die ersten zwei Minuten.';
  }

  @override
  String get chatUrgeIntro =>
      'Der Drang vergeht in ein paar Minuten. Atme einmal langsam aus.';

  @override
  String chatUrgeTask(String title) {
    return 'Dann gib stattdessen „$title“ zwei Minuten.';
  }

  @override
  String chatCheerLevel(int level, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'mit einer Serie von $days Tagen',
      one: 'mit einer Serie von 1 Tag',
      zero: 'und heute kann eine neue Serie beginnen',
    );
    return 'Du bist Level $level, $_temp0.';
  }

  @override
  String levelShort(int level) {
    return 'Lv $level';
  }

  @override
  String get levelRankSeed => 'Samen';

  @override
  String get levelRankSprout => 'Spross';

  @override
  String get levelRankBud => 'Knospe';

  @override
  String get levelRankGardener => 'Gärtner';

  @override
  String get levelRankKeeper => 'Waldhüter';

  @override
  String xpGain(int xp) {
    return '+$xp XP';
  }

  @override
  String levelUp(int level) {
    return 'Level $level!';
  }

  @override
  String get settingsAiTitle => 'KI-Begleiter';

  @override
  String get settingsAiHelp =>
      'Deine Daten bleiben auf diesem Gerät. Zum Antworten gehen deine Nachrichten und was der Begleiter wissen muss an diesen Server.';

  @override
  String petOpen(String name) {
    return 'Zuhause von $name';
  }

  @override
  String get petFeed => 'Füttern';

  @override
  String petTreats(int count) {
    return 'Leckerlis: $count';
  }

  @override
  String get petSectionCharacter => 'Figur';

  @override
  String get petSectionOutfit => 'Outfit';

  @override
  String get petSectionHome => 'Zuhause';

  @override
  String get petNone => 'Nichts';

  @override
  String get petKindPebble => 'Kiesel';

  @override
  String get petKindCat => 'Katze';

  @override
  String get petKindBunny => 'Hase';

  @override
  String get petKindBear => 'Bär';

  @override
  String get petKindChick => 'Küken';

  @override
  String get accScarf => 'Schal';

  @override
  String get accBowTie => 'Fliege';

  @override
  String get accGlasses => 'Brille';

  @override
  String get accRibbon => 'Schleife';

  @override
  String get accCrown => 'Krone';

  @override
  String get accPartyHat => 'Partyhut';

  @override
  String get homeTent => 'Zelt';

  @override
  String get homeMushroom => 'Pilzhaus';

  @override
  String get homeCabin => 'Hütte';

  @override
  String missionItemsDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Erledige $count Sachen',
      one: 'Erledige eine Sache',
    );
    return '$_temp0';
  }

  @override
  String rewardTreats(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Leckerlis',
      one: '1 Leckerli',
    );
    return '$_temp0';
  }

  @override
  String interceptAttempt(int count) {
    return 'Versuch $count heute';
  }

  @override
  String interceptLate(String name) {
    return 'Es ist spät. $name geht schlafen – du vielleicht auch.';
  }

  @override
  String get breatheIn => 'Einatmen';

  @override
  String get breatheOut => 'Ausatmen';

  @override
  String petSleeping(String name) {
    return '$name schläft. Bis morgen.';
  }

  @override
  String get appsSearch => 'Apps suchen';

  @override
  String get appsSectionTempting => 'Hier vergeht die Zeit schnell';

  @override
  String get appsSectionAll => 'Alle anderen Apps';

  @override
  String appsGuarding(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bewacht $count Apps',
      one: 'Bewacht 1 App',
    );
    return '$_temp0';
  }

  @override
  String get appsNoMatch => 'Keine App mit diesem Namen.';

  @override
  String widgetOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Sachen noch offen',
      one: '1 Sache noch offen',
    );
    return '$_temp0';
  }

  @override
  String get widgetAllDone => 'Für heute alles erledigt';

  @override
  String get widgetEmpty => 'Noch nichts geplant';

  @override
  String get widgetAddHint => 'Tippe, um eine Kleinigkeit hinzuzufügen.';

  @override
  String get widgetRest => 'Zeit für eine Pause. Das Handy kann warten.';

  @override
  String widgetWalked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Heute $count-mal verzichtet',
      one: 'Heute einmal verzichtet',
    );
    return '$_temp0';
  }

  @override
  String passTitle(String name) {
    return '$name achtet auf die Zeit';
  }

  @override
  String passBody(String name) {
    return 'Wenn die Zeit um ist, kommt $name zurück.';
  }

  @override
  String get passChannel => 'Countdown nach dem Öffnen';

  @override
  String get petKindPuppy => 'Welpe';

  @override
  String get petKindFox => 'Fuchs';

  @override
  String get petKindPenguin => 'Pinguin';

  @override
  String get petKindAxolotl => 'Axolotl';

  @override
  String get petKindCloud => 'Wolke';

  @override
  String get petKindGhost => 'Geist';

  @override
  String get petKindDrop => 'Tropfen';

  @override
  String get obEggTitle => 'Wähle ein Ei';

  @override
  String get obEggBody =>
      'Aus jedem schlüpft ein anderer Freund. Du kannst jederzeit wechseln.';

  @override
  String get obEggCta => 'Ausbrüten';

  @override
  String get obHatchTap => 'Tippe auf das Ei';

  @override
  String obHatched(String kind) {
    return '$kind ist geschlüpft!';
  }

  @override
  String get obFocusAsk => 'Wofür hättest du gern mehr Zeit?';

  @override
  String get obFocusBody => 'Wähle so viele, wie du magst.';

  @override
  String get obAreaSleep => 'Gut schlafen';

  @override
  String get obAreaMove => 'Mich bewegen';

  @override
  String get obAreaLearn => 'Lesen und lernen';

  @override
  String get obAreaFocus => 'Konzentriert arbeiten';

  @override
  String get obAreaPeople => 'Menschen, die ich mag';

  @override
  String get obAreaRest => 'Ruhe und Erholung';

  @override
  String get obPlanTitle => 'Ein kleiner Plan für den Anfang';

  @override
  String get obPlanBody =>
      'Absichtlich winzig. Wähle ab, was du nicht willst; ändern geht jederzeit.';

  @override
  String get obHabitWater => 'Ein Glas Wasser trinken';

  @override
  String get obHabitSleep => 'Handy vor dem Schlafen weglegen';

  @override
  String get obHabitMove => '10 Minuten gehen';

  @override
  String get obHabitLearn => '10 Seiten lesen';

  @override
  String get obHabitFocus => '25 Minuten konzentriert arbeiten';

  @override
  String get obHabitPeople => 'Jemandem schreiben, den ich mag';

  @override
  String get obHabitRest => 'Eine Minute ruhig atmen';

  @override
  String obReadyTitle(String name) {
    return '$name ist bereit';
  }

  @override
  String obReadyBody(String name) {
    return '$name schickt nie Mitteilungen, um dich zurückzuholen – nur wenn du die gewählten Apps öffnest, taucht $name auf.';
  }

  @override
  String get settingsTheme => 'Darstellung';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get settingsCompanion => 'Begleiter';

  @override
  String get settingsChangeLook => 'Figur, Outfits und Zuhause';

  @override
  String get settingsAiServer => 'Serveradresse';

  @override
  String memoriesTitle(String name) {
    return 'Was $name sich merkt';
  }

  @override
  String get memoriesEmpty =>
      'Noch nichts. Was du im Chat erzählst, erscheint hier, und du kannst alles wieder löschen.';

  @override
  String chatActionExpense(String title) {
    return 'Ausgabe notiert: $title';
  }

  @override
  String chatActionUpdated(String title) {
    return 'Geändert: $title';
  }

  @override
  String chatActionDeleted(String title) {
    return 'Gelöscht: $title';
  }

  @override
  String chatActionRemembered(String title) {
    return 'Gemerkt: $title';
  }

  @override
  String chatActionForgot(String title) {
    return 'Vergessen: $title';
  }

  @override
  String get spendingTitle => 'Ausgaben';

  @override
  String get spendingToday => 'Heute ausgegeben';

  @override
  String get spendingHint => 'Kaffee 4,50';

  @override
  String get spendingAdd => 'Ausgabe notieren';

  @override
  String get spendingNeedAmount => 'Schreib, was es war und wie viel';

  @override
  String get spendingEmptyTitle => 'Diesen Monat noch nichts notiert';

  @override
  String get spendingEmptyBody =>
      'Schreib in einer Zeile, was du gekauft hast und wie viel.';

  @override
  String get catFood => 'Essen & Trinken';

  @override
  String get catTransport => 'Unterwegs';

  @override
  String get catShopping => 'Einkäufe';

  @override
  String get catBills => 'Rechnungen';

  @override
  String get catFun => 'Freizeit';

  @override
  String get catHealth => 'Gesundheit';

  @override
  String get catOther => 'Sonstiges';

  @override
  String get walletTitle => 'Mappe';

  @override
  String get walletEmptyTitle => 'Noch nichts in der Mappe';

  @override
  String get walletEmptyBody =>
      'Bewahre hier Fotos von Ausweis, Tickets oder Zetteln auf und finde sie per Namen.';

  @override
  String get walletCamera => 'Foto aufnehmen';

  @override
  String get walletGallery => 'Foto wählen';

  @override
  String get walletNameLabel => 'Foto benennen';

  @override
  String get walletNameHint => 'Ausweis, Vorderseite';

  @override
  String get walletSearch => 'Nach Namen suchen';

  @override
  String get walletDeleteQuestion =>
      'Dieses Foto aus der Mappe löschen? Das lässt sich nicht rückgängig machen.';

  @override
  String get walletPrivate =>
      'Fotos bleiben in dieser App auf diesem Handy. Sie gehen nie an die KI.';

  @override
  String get sectionToday => 'Heute';

  @override
  String get tagTodo => 'Aufgabe';

  @override
  String get voiceStart => 'Sprechen';

  @override
  String get voiceListening => 'Ich höre zu…';

  @override
  String get voiceTapToSpeak => 'Tippe auf das Mikrofon und sprich';

  @override
  String get voiceAutoSend =>
      'Wird von selbst gesendet, wenn du aufhörst zu sprechen';

  @override
  String get voiceStop => 'Zuhören beenden';

  @override
  String get voiceUnavailable =>
      'Spracheingabe ist nicht verfügbar. Prüfe die Mikrofon-Berechtigung.';

  @override
  String get settingsCurrency => 'Währung';

  @override
  String get settingsCalendar => 'Kalender';

  @override
  String get settingsLunar => 'Mondkalender-Datum zeigen';

  @override
  String lunarDate(int day, String month) {
    return '$day.$month. Mondkal.';
  }

  @override
  String lunarLeapMonth(int month) {
    return '$month (Schalt)';
  }

  @override
  String get expensePhotoAdd => 'Foto hinzufügen';

  @override
  String get expensePhotoRemove => 'Foto entfernen';

  @override
  String get expenseScan => 'Beleg scannen';

  @override
  String get expenseScanning => 'Beleg wird gelesen…';

  @override
  String get expenseScanFailed =>
      'Der Betrag war nicht lesbar. Bitte tippe ihn ein.';

  @override
  String get expenseScanNoServer =>
      'Zum Scannen wird die KI gebraucht. Verbinde sie in den Einstellungen.';

  @override
  String get expenseScanError =>
      'Die KI war nicht erreichbar. Das Foto bleibt angehängt.';

  @override
  String get spendingDayEmpty => 'nichts ausgegeben';

  @override
  String get composerShortcuts => 'Kurzbefehle';

  @override
  String get chatNewDay => 'Heute · jeden Tag beginnt ein neuer Chat';

  @override
  String get voiceNoSpeech => 'Nichts gehört. Versuch es noch einmal.';

  @override
  String get voiceNoPermission =>
      'Das Mikrofon ist nicht erlaubt. Schalte es in den Einstellungen des Telefons ein.';

  @override
  String get voiceLanguage =>
      'Dieses Telefon hat noch keine Spracherkennung für diese Sprache.';

  @override
  String get voiceNetwork => 'Die Spracherkennung braucht eine Netzverbindung.';

  @override
  String get walletCardLocal => 'Nur auf diesem Telefon';

  @override
  String get settingsScene => 'Landschaft';

  @override
  String get sceneAuto => 'Automatisch';

  @override
  String get sceneHills => 'Grüne Hügel';

  @override
  String get sceneRice => 'Reisfelder';

  @override
  String get sceneBeach => 'Strand';

  @override
  String get sceneMountains => 'Berge';

  @override
  String get sceneCity => 'Stadt';

  @override
  String walletCardKeeper(String name) {
    return 'Verwahrt von $name';
  }

  @override
  String walletCardCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Fotos',
      one: '1 Foto',
      zero: 'Noch keine Fotos',
    );
    return '$_temp0';
  }

  @override
  String get summaryMinutesLabel => 'Minuten geöffnet';

  @override
  String get alarmChip => 'Wecker';

  @override
  String get alarmBody =>
      'Klingelt, bis du erledigt hast, was du unten wählst.';

  @override
  String get alarmChannelName => 'Wecker';

  @override
  String get alarmDone => 'Du bist wach. Gut gemacht!';

  @override
  String get alarmContinue => 'In den Tag starten';

  @override
  String get alarmWrong => 'Das war’s nicht. Versuch’s nochmal.';

  @override
  String get repeatEveryDay => 'Jeden Tag';

  @override
  String get repeatRestDays => 'Tippe auf ein Datum zum Aussetzen';

  @override
  String get focusTitle => 'Fokus';

  @override
  String get focusStart => 'Starten';

  @override
  String get focusStop => 'Beenden';

  @override
  String get focusStopQuestion => 'Diese Runde beenden?';

  @override
  String get focusAgain => 'Noch eine';

  @override
  String get focusLeftTitle => 'Die Runde endete früh';

  @override
  String get focusPrinciple =>
      'Mehr als 15 Sekunden in einer anderen App beenden die Runde. Das Telefon zu sperren ist in Ordnung. Pausierte Apps bleiben bis zum Ende gesperrt.';

  @override
  String interceptWaitClock(String time) {
    return 'Warte $time';
  }

  @override
  String interceptMinutes(int minutes) {
    return '$minutes Min.';
  }

  @override
  String alarmHint(int count) {
    return '$count richtige Antworten stoppen das Klingeln';
  }

  @override
  String repeatRestCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Pausentage',
      one: '1 Pausentag',
    );
    return '$_temp0';
  }

  @override
  String focusMinutes(int minutes) {
    return '$minutes Min.';
  }

  @override
  String focusDoneTitle(int minutes) {
    return '$minutes Minuten Fokus geschafft';
  }

  @override
  String focusToday(int sessions, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      sessions,
      locale: localeName,
      other: '$sessions Runden',
      one: '1 Runde',
    );
    return 'Heute: $_temp0 · $minutes Min.';
  }

  @override
  String get awakeTitle => 'Bist du wach?';

  @override
  String get awakeBody =>
      'Tippe für Ja. Sonst klingelt der Wecker in 2 Minuten noch einmal.';

  @override
  String get awakeAction => 'Ich bin wach';

  @override
  String get alarmTest => 'Ausprobieren';

  @override
  String get alarmTestBanner => 'Nur zum Ausprobieren · nichts klingelt';

  @override
  String get alarmEmergency => 'Notfall: 5 Sekunden halten';

  @override
  String get alarmAskLater =>
      'In 5 Minuten frage ich, ob du wirklich wach bist.';

  @override
  String get settingsLimits => 'Grenzen und Wecker';

  @override
  String get settingsOpenLimit =>
      'Wie oft pausierte Apps am Tag geöffnet werden dürfen';

  @override
  String get settingsOpenLimitOff => 'Keine Grenze';

  @override
  String get settingsAskAwake => 'Nach dem Wecker nachfragen';

  @override
  String get settingsAskAwakeHint =>
      'Nach 5 Minuten: „Bist du wach?“ Ohne Antwort klingelt der Wecker noch einmal.';

  @override
  String interceptTimeUp(int minutes) {
    return 'Deine $minutes Minuten sind um';
  }

  @override
  String interceptLimitReached(int count) {
    return 'Heute $count-mal geöffnet, das ist deine Grenze. Bis morgen.';
  }

  @override
  String get interceptFocusing => 'In einer Fokusrunde';

  @override
  String get interceptFocusTitle => 'Diese App öffnet sich nach deiner Runde';

  @override
  String get interceptBackToFocus => 'Zurück zum Fokus';

  @override
  String get calendarTitle => 'Kalender';

  @override
  String get calendarAdd => 'Tag zum Merken hinzufügen';

  @override
  String get calendarUpcoming => 'Demnächst';

  @override
  String get calendarNothing =>
      'Noch nichts. Tippe auf +, um einen Tag zum Merken hinzuzufügen.';

  @override
  String get calendarNoJournal => 'An diesem Tag wurde nichts notiert.';

  @override
  String calendarSpent(String amount) {
    return '$amount ausgegeben';
  }

  @override
  String calendarFocus(int minutes) {
    return '$minutes Min. Fokus';
  }

  @override
  String get eventTitleHint => 'Was ist es? Gedenktag, Geburtstag…';

  @override
  String get eventSolar => 'Sonnenkalender';

  @override
  String get eventLunar => 'Mondkalender';

  @override
  String get eventDay => 'Tag';

  @override
  String get eventMonth => 'Monat';

  @override
  String get eventYearly => 'Jedes Jahr';

  @override
  String get eventRemind => 'Erinnern';

  @override
  String get eventRemindOnDay => 'Am Tag selbst';

  @override
  String eventRemindDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Tage vorher',
      one: '1 Tag vorher',
    );
    return '$_temp0';
  }

  @override
  String get eventTime => 'Uhrzeit';

  @override
  String get eventToday => 'Heute';

  @override
  String get eventTomorrow => 'Morgen';

  @override
  String eventInDays(int days) {
    return 'in $days Tagen';
  }

  @override
  String chatActionEvent(String label) {
    return 'Im Kalender: $label';
  }

  @override
  String interceptEmergency(int left) {
    return 'Notfall · heute noch $left';
  }

  @override
  String get interceptEmergencyTitle => 'Einen Notfall-Pass nutzen?';

  @override
  String interceptEmergencyBody(int minutes, int left) {
    return 'Notfall-Pässe heute übrig: $left. Öffnet sofort für $minutes Minuten.';
  }

  @override
  String get interceptEmergencyConfirm => 'Jetzt öffnen';

  @override
  String interceptOpenShort(int minutes) {
    return '$minutes Min. öffnen';
  }

  @override
  String get interceptEmergencyAdvice =>
      'Ist es wirklich dringend? Das meiste kann fünf Minuten warten.|Jede Abkürzung macht die nächste leichter. Lass es nicht zur Gewohnheit werden.|Du hast diese Pause aus gutem Grund gesetzt. Überspring sie nur, wenn es sein muss.|Dein Ich von morgen wäre froh, wenn du wartest.|Diese Tür ist für echte Notfälle, nicht für Langeweile.|Versuch es mit Warten: Es ist kürzer, als es sich anfühlt.';

  @override
  String get settingsStrictness => 'Wie streng';

  @override
  String settingsStrictnessHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Notfall-Pässe am Tag öffnen eine pausierte App sofort.',
      one: '1 Notfall-Pass am Tag öffnet eine pausierte App sofort.',
      zero: 'Kein Notfall-Pass: jedes Öffnen wartet.',
    );
    return '$_temp0';
  }

  @override
  String get strictnessGentle => 'Sanft';

  @override
  String get strictnessBalanced => 'Mittel';

  @override
  String get strictnessStrict => 'Streng';

  @override
  String get strictnessLocked => 'Gesperrt';

  @override
  String get undo => 'Rückgängig';

  @override
  String deleteQuestion(String title) {
    return '„$title“ löschen?';
  }

  @override
  String eventDeleted(String title) {
    return '„$title“ gelöscht';
  }

  @override
  String get calendarAddToDay => 'Zu diesem Tag hinzufügen';

  @override
  String get calendarHoldHint =>
      'Halte einen Tag gedrückt, um etwas hinzuzufügen';

  @override
  String get eventTitleLabel => 'Name';

  @override
  String get eventYear => 'Jahr';

  @override
  String get eventAllDay => 'Ganztägig';

  @override
  String get eventOtherTime => 'Andere';

  @override
  String get eventPassed => 'Dieser Tag ist schon vorbei';

  @override
  String get eventPresetMemorial => 'Gedenktag';

  @override
  String get eventPresetBirthday => 'Geburtstag';

  @override
  String get eventPresetAnniversary => 'Jahrestag';

  @override
  String get eventPresetAppointment => 'Termin';

  @override
  String get walletScreenTitle => 'Geldbörse';

  @override
  String get walletMoneyTab => 'Geld';

  @override
  String get walletPapersTab => 'Dokumente';

  @override
  String get chatMenu => 'Chat-Menü';

  @override
  String get chatHistory => 'Frühere Chats';

  @override
  String get chatHistoryEmpty =>
      'Noch keine früheren Chats. Ab morgen wird der Chat jedes Tages hier aufbewahrt.';

  @override
  String get chatSettings => 'Einstellungen';

  @override
  String get walletEditPhoto => 'Zuschneiden und drehen';

  @override
  String get chatThinkingWords =>
      'Denke nach|Grüble|Koche|Brüte|Braue|Rühre um|Tüftle|Grabe|Köchle|Verbinde Punkte';

  @override
  String get walletLocked => 'Dokumente sind gesperrt';

  @override
  String get walletUnlock => 'Entsperren';

  @override
  String get walletUnlockTitle => 'Dokumente entsperren';

  @override
  String get voiceMute => 'Vorlesen aus';

  @override
  String get voiceUnmute => 'Antworten vorlesen';

  @override
  String get tourDay => 'Dein Tag';

  @override
  String get tourDayBody => 'Aufgaben und kleine Gewohnheiten in einer Liste.';

  @override
  String get tourScroll => 'Weniger scrollen';

  @override
  String get tourScrollBody =>
      'Eine Pause vor den Apps, die deine Zeit fressen.';

  @override
  String get tourMoney => 'Geld und Termine';

  @override
  String get tourMoneyBody =>
      'Notiere Ausgaben. Verpasse keinen wichtigen Tag.';

  @override
  String get tourChat => 'Eine Zeile genügt';

  @override
  String get tourChatBody =>
      'Tippe oder sag „Kaffee 4,50 €“ oder „Mama anrufen 9 Uhr“, und es sitzt.';

  @override
  String obTrialTitle(int days) {
    return '$days Tage, alles offen';
  }

  @override
  String get obTrialBody => 'Keine Karte. Nichts wird von selbst abgebucht.';

  @override
  String obTrialCta(int days) {
    return 'Meine $days Gratistage starten';
  }

  @override
  String obTrialThen(String price) {
    return 'Danach ab $price im Monat. Tarife ansehen';
  }

  @override
  String get trialToday => 'Heute';

  @override
  String get trialTodayBody => 'Alles ist offen.';

  @override
  String trialDay(int day) {
    return 'Tag $day';
  }

  @override
  String get trialNoteBody =>
      'Ein leiser Hinweis in der App. Keine Mitteilung.';

  @override
  String get trialEndBody =>
      'Wähle einen Tarif, um weiterzumachen, oder höre hier auf.';

  @override
  String get planTitle => 'Dein Tarif';

  @override
  String get planPro => 'Socius Pro';

  @override
  String get planProBody => 'Danke. Alles ist offen.';

  @override
  String planTrialLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch $count Gratistage',
      one: 'Letzter Gratistag',
      zero: 'Die Gratistage sind vorbei',
    );
    return '$_temp0';
  }

  @override
  String get planTrialBody =>
      'Bis dahin bleibt alles offen. Wähle einen Tarif, wann du willst.';

  @override
  String get planTrialOver => 'Deine Gratistage sind vorbei';

  @override
  String planTrialOverBody(String name) {
    return 'Alles, was du gespeichert hast, kannst du weiter ansehen. Wähle einen Plan, um Neues hinzuzufügen und $name wieder vor deine Apps zu stellen.';
  }

  @override
  String get planYearly => 'Jährlich';

  @override
  String get planMonthly => 'Monatlich';

  @override
  String planPerYear(String price) {
    return '$price im Jahr';
  }

  @override
  String planPerMonth(String price) {
    return '$price im Monat';
  }

  @override
  String planSave(int percent) {
    return '$percent% sparen';
  }

  @override
  String get planContinueYearly => 'Weiter mit jährlich';

  @override
  String get planContinueMonthly => 'Weiter mit monatlich';

  @override
  String get planRenewNote =>
      'Verlängert sich, bis du kündigst. Jederzeit im Store kündbar.';

  @override
  String get planRestore => 'Käufe wiederherstellen';

  @override
  String get planRestoreNone => 'Auf diesem Konto wurde kein Kauf gefunden.';

  @override
  String get planStoreUnavailable => 'Der Store ist gerade nicht erreichbar.';

  @override
  String get planFailed =>
      'Der Kauf hat nicht geklappt. Es wurde nichts abgebucht.';

  @override
  String get planSeePlans => 'Tarife ansehen';

  @override
  String get quickNoticeTitle => 'Schnellnotiz';

  @override
  String get quickNoticeBody =>
      'Tippe „Kaffee 4,50 €“ oder „Mama anrufen morgen 9 Uhr“';

  @override
  String get quickNoticeAction => 'Schreiben';

  @override
  String get quickNoticeHint => 'Ausgabe oder Aufgabe';

  @override
  String get settingsQuickNotice => 'Schnellnotiz in den Mitteilungen';

  @override
  String get settingsQuickNoticeHint =>
      'Eine stille, angeheftete Zeile, um Ausgaben oder Aufgaben zu notieren, ohne die App zu öffnen.';

  @override
  String get chatQuickNoted => 'Notiert.';

  @override
  String get settingsGeneral => 'Allgemein';

  @override
  String get settingsLook => 'Aussehen';

  @override
  String get itemDay => 'Tag';

  @override
  String get chatQuickKept =>
      'Ich komme gerade nicht ins Netz. Ich habe das aufgehoben und schaue es mir an, sobald ich wieder online bin.';

  @override
  String levelOpens(int count) {
    return 'Öffnungen pro Tag: $count';
  }

  @override
  String get levelOpensNone => 'Öffnungen pro Tag: unbegrenzt';

  @override
  String levelFirstWait(String time) {
    return 'Erste Wartezeit: $time';
  }

  @override
  String levelPasses(int count) {
    return 'Notfall-Öffnungen pro Tag: $count';
  }

  @override
  String get levelWaitGrows => 'Jedes Öffnen verlängert die nächste Wartezeit.';

  @override
  String dodgeRemoveWarning(String app) {
    return '$app ist von der Liste. Kommt sie innerhalb eines Tages zurück, verdoppeln sich deine Wartezeiten.';
  }

  @override
  String dodgeCaught(String app, int factor) {
    return '$app ist nach einer Pause wieder auf der Liste. Wartezeiten ×$factor für 24 Stunden.';
  }

  @override
  String interceptPenalty(int factor) {
    return 'Wartezeiten gerade ×$factor: Eine pausierte App wurde von der Liste genommen und wieder hinzugefügt.';
  }

  @override
  String get noticesTitle => 'Mitteilungen';

  @override
  String get noticesEmpty => 'Nichts Neues.';

  @override
  String get noticesClear => 'Alle löschen';

  @override
  String noticeDodgeTitle(int factor) {
    return 'Wartezeiten ×$factor';
  }

  @override
  String noticeDodgeBody(String app) {
    return '$app wurde von der Liste genommen und wieder hinzugefügt. Die Wartezeiten bleiben 24 Stunden länger.';
  }

  @override
  String get noticeQuickImportedTitle => 'Aus der Mitteilung gespeichert';

  @override
  String get noticeQuickReviewedTitle => 'Offline-Zeilen geprüft';

  @override
  String noticeLines(int count) {
    return 'Zeilen: $count';
  }

  @override
  String get appsHistory => 'Verlauf der Liste';

  @override
  String appsHistoryAdded(String app) {
    return '$app hinzugefügt';
  }

  @override
  String appsHistoryRemoved(String app) {
    return '$app entfernt';
  }

  @override
  String appsHistoryCount(int count) {
    return 'Pausierte Einträge geändert auf $count';
  }

  @override
  String get itemLate => 'Überfällig';

  @override
  String get todayDone => 'Erledigt';

  @override
  String get appsGuardingNone => 'Noch keine Apps gewählt';

  @override
  String get appsGuardingHint =>
      'Schalte die Apps ein, die dir Zeit rauben. Sie erscheinen hier; tippe auf eine, um sie zu entfernen.';

  @override
  String get settingsSounds => 'Töne';

  @override
  String get planHeroTitle => 'Hol dir deine Zeit von Social Media zurück';

  @override
  String get planHeroPause =>
      'Eine Pause vor jedem Öffnen, damit du entscheidest statt hineinzurutschen';

  @override
  String get planHeroLimit =>
      'Ein Tageslimit fürs Öffnen, mit Wartezeiten, die jedes Mal wachsen';

  @override
  String get planHeroLevels =>
      'Vier Stufen der Strenge, von sanft bis gesperrt';

  @override
  String get planStatWalks => 'Mal weggegangen';

  @override
  String get planStatQuiet => 'Tage ohne Scrollen';

  @override
  String get planAlso =>
      'Auch dabei: Aufgaben, Gewohnheiten, Ausgaben, Kalender und Notizen.';

  @override
  String get chatErrorLimit =>
      'Meine KI-Antworten sind vorerst aufgebraucht. Zeilen mit @ gehen weiterhin.';

  @override
  String get chatErrorLimitPlans => 'Abos für mehr ansehen';

  @override
  String get chatErrorEmpty =>
      'Mir ist keine Antwort gelungen. Sag es bitte noch einmal anders.';

  @override
  String get expenseNote => 'Wofür';

  @override
  String get expenseAmount => 'Betrag';

  @override
  String get planPending =>
      'Deine Zahlung wartet auf Bestätigung. Pro öffnet sich von selbst, sobald sie durch ist.';

  @override
  String get planLoading => 'Preise werden vom Store geladen…';

  @override
  String get planPricesFailed =>
      'Die Preise konnten nicht geladen werden. Prüfe deine Verbindung und versuche es erneut.';

  @override
  String get planRetry => 'Erneut versuchen';

  @override
  String get planTerms => 'Bedingungen';

  @override
  String get planPrivacy => 'Datenschutz';

  @override
  String get planManage => 'Abo verwalten oder kündigen';

  @override
  String planStartFree(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Tage gratis starten',
      one: '1 Tag gratis starten',
    );
    return '$_temp0';
  }

  @override
  String get planPopular => 'Am beliebtesten';

  @override
  String planNoteTrial(int n, String date, String price) {
    return '$n Tage gratis. Erste Abbuchung am $date: $price. Verlängert sich, bis du kündigst. Jederzeit im Store kündbar.';
  }

  @override
  String planNoteNow(String price) {
    return 'Erste Abbuchung heute: $price. Verlängert sich, bis du kündigst. Jederzeit im Store kündbar.';
  }

  @override
  String get planSoFar => 'Das hast du schon geschafft';

  @override
  String get planStatDone => 'Dinge erledigt';

  @override
  String get planStatBlooms => 'Tage mit Blüte';

  @override
  String obOfferTitleApps(String name, String apps) {
    return '$name hilft dir, weniger auf $apps zu scrollen und jeden Tag etwas zu schaffen';
  }

  @override
  String obOfferTitle(String name) {
    return '$name hilft dir, weniger zu scrollen und jeden Tag etwas zu schaffen';
  }

  @override
  String obOfferTwo(String first, String second) {
    return '$first und $second';
  }

  @override
  String get obOfferFree => 'Heute: gratis';

  @override
  String obOfferCharge(String date) {
    return '$date: erste Abbuchung';
  }

  @override
  String obOfferNote(int day) {
    return 'Tag $day: ein Hinweis in der App';
  }

  @override
  String obOfferChoose(int day) {
    return 'Tag $day: Tarif wählen oder aufhören';
  }

  @override
  String get alarmMissionTitle => 'So schaltest du ihn aus';

  @override
  String get alarmMissionBody =>
      'Wähle, was du tun musst, bevor der Wecker verstummt. Nimm die leichte Variante, wenn Rätsel nicht dein Ding sind.';

  @override
  String get missionHold => 'Gedrückt halten';

  @override
  String missionHoldBody(int seconds) {
    return 'Halte einen großen Knopf $seconds Sekunden lang. Ganz ohne Nachdenken.';
  }

  @override
  String get missionShake => 'Handy schütteln';

  @override
  String missionShakeBody(int count) {
    return 'Schüttle es $count-mal.';
  }

  @override
  String get missionSteps => 'Gehen';

  @override
  String missionStepsBody(int count) {
    return 'Geh $count Schritte mit dem Handy in der Hand.';
  }

  @override
  String get missionMatch => 'Bild zuordnen';

  @override
  String missionMatchBody(int count) {
    return 'Tippe $count-mal auf das gleiche Bild. Keine Zahlen, keine Wörter.';
  }

  @override
  String get missionMath => 'Rechnen';

  @override
  String missionMathBody(int count) {
    return 'Löse $count Aufgaben. Wähle die Schwierigkeit.';
  }

  @override
  String get missionMathEasy => 'Leicht';

  @override
  String get missionMathMedium => 'Mittel';

  @override
  String get missionMathHard => 'Schwer';

  @override
  String get missionScan => 'Code scannen';

  @override
  String get missionScanBody =>
      'Scanne einen Barcode oder QR-Code deiner Wahl, z. B. den auf deiner Zahnpasta. Geht auch ohne Internet.';

  @override
  String get missionScanChoose => 'Code auswählen';

  @override
  String get missionScanChange => 'Code ändern';

  @override
  String get missionScanSaved => 'Code gespeichert';

  @override
  String get missionScanPrompt =>
      'Richte die Kamera auf den Barcode oder QR-Code, den du verwenden willst.';

  @override
  String get missionScanNoCamera =>
      'Die Kamera kann nicht genutzt werden. Erlaube sie in den Handy-Einstellungen oder wähle etwas anderes.';

  @override
  String get missionTry => 'Jetzt ausprobieren';

  @override
  String get alarmHoldButton => 'Zum Stoppen halten';

  @override
  String get alarmHoldHint =>
      'Lass den Finger auf dem Knopf, bis der Ring voll ist';

  @override
  String get alarmShakeHint => 'Schüttle dein Handy';

  @override
  String get alarmStepsHint => 'Steh auf und geh ein paar Schritte';

  @override
  String get alarmMatchHint => 'Tippe auf das gleiche Bild';

  @override
  String get alarmScanHint => 'Scanne deinen gewählten Code';

  @override
  String get alarmScanWrong => 'Das ist ein anderer Code';

  @override
  String get alarmCantDo => 'Das geht gerade nicht';

  @override
  String get alarmFallback => 'Jetzt: Bild zuordnen.';

  @override
  String get alarmEased => 'Etwas leichter gemacht.';

  @override
  String alarmCount(int done, int total) {
    return '$done von $total';
  }

  @override
  String get alarmRepeatNote =>
      'Auf diesem iPhone erinnert dich der Wecker mehrmals hintereinander, statt endlos zu klingeln.';

  @override
  String get settingsAlarmMission => 'Wecker ausschalten';

  @override
  String get wakeTitle => 'Aufstehen';

  @override
  String wakeStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage in Folge pünktlich aufgestanden',
      one: '1 Tag pünktlich aufgestanden',
      zero: 'Noch kein pünktlicher Tag',
    );
    return '$_temp0';
  }

  @override
  String get wakeEmpty =>
      'Hier erscheinen die Wecker, auf die du reagiert hast.';

  @override
  String wakeUpIn(String time) {
    return 'Nach $time auf';
  }

  @override
  String get wakeEmergency => 'Per Notfall gestoppt';

  @override
  String get obAlarmTitle => 'Wie möchtest du den Wecker ausschalten?';

  @override
  String get obAlarmBody =>
      'Der Wecker klingelt, bis du eine Kleinigkeit erledigst. Wähle, was zu dir passt; ändern kannst du es jederzeit.';

  @override
  String get widgetSpendToday => 'Heute';

  @override
  String get widgetSpendMonth => 'Diesen Monat';

  @override
  String get widgetQuickExpense => 'Ausgabe';

  @override
  String get widgetQuickTodo => 'Aufgabe';

  @override
  String get widgetQuickVoice => 'Sprechen';

  @override
  String journeyTitle(String name) {
    return 'Die Reisen von $name';
  }

  @override
  String journeyHomeHint(String name) {
    return 'Schaff die Liste für heute oder bring die Pflanze zum Blühen, und $name geht auf Reisen.';
  }

  @override
  String journeyDoneToday(String name) {
    return '$name war heute schon unterwegs. Morgen geht\'s wieder los.';
  }

  @override
  String journeyAway(String name, String time) {
    return '$name ist unterwegs und bringt dir um $time eine Geschichte mit';
  }

  @override
  String journeyBack(String name) {
    return '$name ist zurück und hat was zu erzählen';
  }

  @override
  String get journeyHear => 'Geschichte anhören';

  @override
  String journeyFound(String name, String thing) {
    return '$name hat mitgebracht: $thing';
  }

  @override
  String get journeyJustListen => 'Nur zuhören';

  @override
  String get journeyStageBaby => 'Baby';

  @override
  String get journeyStageSmall => 'Klein';

  @override
  String get journeyStageBig => 'Groß';

  @override
  String get journeyStageGrown => 'Erwachsen';

  @override
  String journeyGrow(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch $count Reisen, dann wächst $name',
      one: 'Noch 1 Reise, dann wächst $name',
    );
    return '$_temp0';
  }

  @override
  String journeyGrownUp(String name) {
    return '$name ist ausgewachsen';
  }

  @override
  String journeyTrips(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Reisen',
      one: '1 Reise',
      zero: 'Noch keine Reisen',
    );
    return '$_temp0';
  }

  @override
  String get traitCurious => 'Neugierig';

  @override
  String get traitCalm => 'Gelassen';

  @override
  String get traitPlayful => 'Verspielt';

  @override
  String get traitCaring => 'Fürsorglich';

  @override
  String get traitBrave => 'Mutig';

  @override
  String get journeyCharacter => 'Charakter';

  @override
  String journeyCharacterEmpty(String name) {
    return 'Beantworte die Fragen von $name, dann formt sich der Charakter.';
  }

  @override
  String journeyBook(int count, int total) {
    return 'Fundstücke · $count von $total';
  }

  @override
  String get journeyUnknown => 'Noch nicht gefunden';

  @override
  String journeyEnergy(int count, int max) {
    return 'Proviant für unterwegs · $count von $max';
  }

  @override
  String journeyEnergyHint(String name) {
    return 'Gut gefüttert kommt $name weiter und findet seltenere Dinge.';
  }

  @override
  String get tale0 =>
      'Ich bin einer Ameisenstraße bis zu ihrem Haufen gefolgt. Sie tragen das Zehnfache ihrer Größe und meckern nie.';

  @override
  String get tale1 =>
      'Ich saß am Teich, bis ein Frosch mir genug traute, um sich dazuzusetzen. Keiner sagte ein Wort. Es war perfekt.';

  @override
  String get tale2 =>
      'Der Wind hat mich umgedreht und ich hatte mich kurz verlaufen. Dann sah ich unseren Hügel und alles war wieder gut.';

  @override
  String get tale3 =>
      'Ich traf eine Schnecke mit demselben Weg. Wir sind um die Wette gelaufen. Wer gewonnen hat, verrate ich nicht.';

  @override
  String get tale4 =>
      'Es hat geregnet, also habe ich unter einem großen Blatt gewartet und gelauscht. Auf jedem Blatt klingt Regen anders.';

  @override
  String get tale5 =>
      'Ich bin auf den höchsten Felsen geklettert, den ich fand. Von da oben sieht ein ganzer Tag klein und machbar aus.';

  @override
  String get tale6 =>
      'Ein Vogel hat mir drei Töne von seinem Lied beigebracht. Ich habe den ganzen Heimweg geübt.';

  @override
  String get tale7 =>
      'Ich habe einen Platz mit so weichem Gras gefunden, dass ich fast eingeschlafen wäre. Den zeige ich dir mal.';

  @override
  String get tale8 =>
      'Ich habe einem Käfer wieder auf die Beine geholfen. Er ging ohne Danke, aber das ist okay.';

  @override
  String get tale9 =>
      'Ich habe Wolken angeschaut, und eine sah genau aus wie du, wenn du deine Liste geschafft hast.';

  @override
  String get tale10 =>
      'Ich bin auf Trittsteinen über den Bach. Der dritte hat gewackelt. Ich bin trotzdem weitergegangen.';

  @override
  String get tale11 =>
      'Ich bin gelaufen, bis das Licht golden wurde, und dann wollte ich nur noch heim und dir alles erzählen.';

  @override
  String get find0 => 'Ein glatter Flusskiesel';

  @override
  String get find1 => 'Eine Feder';

  @override
  String get find2 => 'Eine Eichel';

  @override
  String get find3 => 'Ein vierblättriges Kleeblatt';

  @override
  String get find4 => 'Eine Muschel';

  @override
  String get find5 => 'Ein Tannenzapfen';

  @override
  String get find6 => 'Ein roter Knopf';

  @override
  String get find7 => 'Eine getrocknete Blume';

  @override
  String get find8 => 'Eine winzige Laterne';

  @override
  String get find9 => 'Eine Karte, der eine Ecke fehlt';

  @override
  String get find10 => 'Ein sternförmiger Stein';

  @override
  String get find11 => 'Ein Glas Morgennebel';

  @override
  String get find12 => 'Ein silbernes Glöckchen';

  @override
  String get find13 => 'Ein versteinertes Blatt';

  @override
  String get find14 => 'Ein Kompass, der nach Hause zeigt';

  @override
  String get find15 => 'Eine Murmel mit einer Galaxie darin';

  @override
  String get ask0 =>
      'Du findest einen Weg, den du nicht kennst: Gehst du los oder schaust du erst mal?';

  @override
  String get ask0a => 'Losgehen';

  @override
  String get ask0b => 'Erst schauen';

  @override
  String get ask1 =>
      'Was macht einen guten Tag noch besser: ein albernes Spiel oder etwas Nettes für jemanden tun?';

  @override
  String get ask1a => 'Albernes Spiel';

  @override
  String get ask1b => 'Etwas Nettes';

  @override
  String get ask2 =>
      'Wenn dir etwas ein bisschen Angst macht: Machst du es trotzdem oder wartest du, bis es passt?';

  @override
  String get ask2a => 'Trotzdem machen';

  @override
  String get ask2b => 'Kurz warten';

  @override
  String get ask3 =>
      'Eine Stunde frei: Lernst du etwas Neues oder spielst du einfach?';

  @override
  String get ask3a => 'Etwas lernen';

  @override
  String get ask3b => 'Einfach spielen';

  @override
  String get ask4 =>
      'Jemand, den du magst, hat einen blöden Tag. Bleibst du dabei oder löst du das Problem?';

  @override
  String get ask4a => 'Dableiben';

  @override
  String get ask4b => 'Problem lösen';

  @override
  String get ask5 => 'Wie magst du deine Abende: ruhig oder voller Spaß?';

  @override
  String get ask5a => 'Ruhig';

  @override
  String get ask5b => 'Voller Spaß';

  @override
  String get guardOffTitle => 'Das Pausieren von Apps wurde gestoppt';

  @override
  String get guardOffBody =>
      'Die Berechtigung wurde ausgeschaltet. Tippe, um sie wieder einzuschalten.';

  @override
  String get reminderNoPermission =>
      'Gespeichert, aber Mitteilungen sind für diese App aus, also kann die Erinnerung nicht klingeln. Schalte sie in den Einstellungen des Telefons ein.';

  @override
  String get widgetGuardTitle => 'Social Media heute';

  @override
  String get widgetGuardSaved => 'gespart';

  @override
  String get widgetGuardWaited => 'gewartet';

  @override
  String get widgetGuardWalks => 'weggegangen';

  @override
  String get widgetGuardOpens => 'geöffnet';

  @override
  String get widgetUnitMin => ' Min';

  @override
  String get widgetUnitHour => ' Std';

  @override
  String progressLess(String time) {
    return '$time weniger als gestern um diese Zeit';
  }

  @override
  String progressMore(String time) {
    return '$time mehr als gestern um diese Zeit';
  }

  @override
  String get progressSame => 'Wie gestern um diese Zeit';

  @override
  String get rewardNewOutfit => 'Neues Outfit';

  @override
  String get rewardNewHome => 'Neues Zuhause';

  @override
  String get rewardTreatsEarned => 'Leckerlis verdient';

  @override
  String rewardGrew(String name) {
    return '$name ist gewachsen';
  }

  @override
  String rewardOutfitUse(String name) {
    return '$name kann es sofort tragen. Im Zimmer lässt es sich jederzeit wechseln.';
  }

  @override
  String rewardHomeUse(String name) {
    return 'Es steht jetzt im Garten von $name, auch auf dem Startbildschirm der App.';
  }

  @override
  String rewardTreatsUse(String name) {
    return 'Leckerlis sind das Futter von $name. Gut gefüttert geht es auf Reisen und wächst.';
  }

  @override
  String rewardGrewUse(String name) {
    return 'Jede Reise macht $name ein bisschen größer.';
  }

  @override
  String get rewardWear => 'Jetzt anziehen';

  @override
  String get rewardMoveIn => 'Einziehen';

  @override
  String rewardFeed(String name) {
    return '$name füttern';
  }

  @override
  String get rewardNice => 'Schön!';

  @override
  String get settingsLiveDay => 'Heute in der Dynamic Island';

  @override
  String get settingsLiveDayHint =>
      'Zeigt auf dem Sperrbildschirm und in der Dynamic Island, was heute noch ansteht, mit Tasten, um eine Ausgabe zu notieren oder ein To-do hinzuzufügen.';

  @override
  String liveFocusBody(String name) {
    return 'Handy weg. $name passt auf.';
  }

  @override
  String get liveFocusDone => 'Sitzung beendet';

  @override
  String shieldLimitReached(String count) {
    return 'Du hast die $count Öffnungen für heute aufgebraucht. Morgen geht’s wieder.';
  }

  @override
  String get liveTick => 'Fertig';

  @override
  String journeyWidgetAway(String name) {
    return '$name ist auf Entdeckungstour';
  }

  @override
  String get alarmKitTitle => 'Zeit aufzustehen';

  @override
  String get alarmKitOpen => 'In Socius ausschalten';

  @override
  String get alarmKitUsage =>
      'Socius lässt deine Wecker auch klingeln, wenn das Handy stumm oder in einem Fokus ist.';

  @override
  String get settingsDataTitle => 'Deine Daten';

  @override
  String get settingsExport => 'Meine Daten exportieren';

  @override
  String get settingsExportHint =>
      'Eine Datei mit deiner Liste, Notizen, Ausgaben und deinem Kalender, zum Aufbewahren oder Mitnehmen.';

  @override
  String get settingsDelete => 'Alle meine Daten löschen';

  @override
  String get settingsDeleteHint =>
      'Entfernt alles, was diese App auf diesem Handy speichert.';

  @override
  String get settingsDeleteQuestion => 'Alles löschen?';

  @override
  String get settingsDeleteBody =>
      'Deine Liste, Notizen, Ausgaben, dein Kalender, Garten und Begleiter werden von diesem Handy entfernt. Das lässt sich nicht rückgängig machen. Ein Bezahlabo wird dadurch nicht gekündigt.';

  @override
  String get settingsDeleteConfirm => 'Alles löschen';

  @override
  String get settingsDeleteDone =>
      'Alles ist gelöscht. Schließ die App und öffne sie neu, um von vorn zu beginnen.';

  @override
  String get settingsSupport => 'Support kontaktieren';

  @override
  String settingsVersion(String version) {
    return 'Version $version';
  }

  @override
  String get expenseDeleted => 'Ausgabe gelöscht';

  @override
  String get homeAllNotes => 'Alle Notizen';

  @override
  String get notesSearchHint => 'Notizen suchen';

  @override
  String get notesEmpty => 'Noch keine Notizen.';

  @override
  String get notesNoMatch => 'Nichts gefunden.';

  @override
  String get noteDeleted => 'Notiz gelöscht';

  @override
  String get iconNames =>
      'Wasser|Buch|Gehen|Laufen|Ruhe|Schlaf|Weniger Handy|Essen|Pfote|Hase|Vogel|Biene|Blatt|Sonne|Herz|Stern|Lernen|Schreiben|Arbeit|Programmieren|Musik|Kunst|Fahrrad|Fitness|Putzen|Einkaufen|Anrufen|Medizin';

  @override
  String get blockWindows => 'Ruhezeiten';

  @override
  String get blockWindowsNeedApps =>
      'Wähle zuerst mindestens eine App. Gerade gibt es nichts, was zubleiben könnte.';

  @override
  String get blockWindowSleep => 'Schlafenszeit';

  @override
  String get blockWindowWork => 'Arbeitszeit';

  @override
  String get blockWindowStudy => 'Lernzeit';

  @override
  String blockWindowSleepNow(String name) {
    return '$name schläft';
  }

  @override
  String blockWindowWorkNow(String name) {
    return '$name arbeitet';
  }

  @override
  String blockWindowStudyNow(String name) {
    return '$name lernt';
  }

  @override
  String blockWindowUntil(String time) {
    return 'Deine pausierten Apps öffnen wieder um $time.';
  }

  @override
  String blockWindowFrom(String time) {
    return 'Von $time';
  }

  @override
  String blockWindowTo(String time) {
    return 'Bis $time';
  }

  @override
  String focusStopKeeps(String name) {
    return 'Diese Minuten zählen nicht. Was $name gerade macht, bleibt halb fertig und wartet aufs nächste Mal.';
  }

  @override
  String focusLeftKeeps(String name) {
    return 'Du warst in einer anderen App, also zählen diese Minuten nicht. $name hebt das Halbfertige fürs nächste Mal auf.';
  }

  @override
  String craftDone(String name, String thing) {
    return '$name hat das gemacht: $thing. Etwas schief. Sehr stolz.';
  }

  @override
  String craftHalfDone(String thing) {
    return 'Halb fertig: $thing';
  }

  @override
  String craftShelfTitle(String name) {
    return 'Von $name gemacht';
  }

  @override
  String craftShelfHint(String name) {
    return 'In jeder Fokusrunde macht $name ein Teil fertig.';
  }

  @override
  String get craftUnknown => 'Noch nicht gemacht';

  @override
  String craftTimes(String thing, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count-mal gemacht',
      one: 'einmal gemacht',
    );
    return '$thing, $_temp0';
  }

  @override
  String get craftNames =>
      'Becher|Teetasse|Fäustling|Pulli|Tasche|Regenschirm|Decke|Minisofa|Lampe|Boot|Glocke|Schlüsselanhänger|Kuchen|Spielzeugauto|Rakete|Uhr|Notizbuch|Medaille|Vogelhäuschen|Roboter';

  @override
  String get craftColours => 'rosa|gelb|grün|blau';

  @override
  String get weekReportOpen => 'Rückblick auf letzte Woche';

  @override
  String get weekReportTitle => 'Letzte Woche';

  @override
  String weekReportPicture(String name) {
    return '$name in der eigenen kleinen Welt';
  }

  @override
  String weekReportWalked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count-mal wolltest du eine pausierte App öffnen und hast es gelassen.',
      one: 'Einmal wolltest du eine pausierte App öffnen und hast es gelassen.',
    );
    return '$_temp0';
  }

  @override
  String weekReportMore(int count) {
    return '$count mehr als in der Woche davor.';
  }

  @override
  String get weekReportSame => 'Genauso wie in der Woche davor.';

  @override
  String weekReportLess(int count) {
    return 'In der Woche davor waren es $count.';
  }

  @override
  String weekReportRegained(String time) {
    return '$time weniger in pausierten Apps als in der Woche davor. Diese Zeit gehört wieder dir.';
  }

  @override
  String weekReportTime(String time, String before) {
    return '$time in pausierten Apps. In der Woche davor: $before.';
  }

  @override
  String weekReportHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Stunden',
      one: '1 Stunde',
    );
    return '$_temp0';
  }

  @override
  String weekReportMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Minuten',
      one: '1 Minute',
    );
    return '$_temp0';
  }

  @override
  String weekReportOpened(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Du hast $count-mal pausierte Apps geöffnet.',
      one: 'Du hast einmal eine pausierte App geöffnet.',
    );
    return '$_temp0';
  }

  @override
  String weekReportOpenedMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Insgesamt höchstens $minutes Minuten.',
      one: 'Insgesamt höchstens 1 Minute.',
    );
    return '$_temp0';
  }

  @override
  String weekReportBloomed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'An $count Tagen hat die Pflanze geblüht. Ich hab mitgezählt.',
      one: 'An einem Tag hat die Pflanze geblüht. Ich hab sie aufgehen sehen.',
    );
    return '$_temp0';
  }

  @override
  String weekReportDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Du hast $count Dinge erledigt.',
      one: 'Du hast eine Sache erledigt.',
    );
    return '$_temp0';
  }

  @override
  String weekReportFocused(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes Minuten Fokus.',
      one: '1 Minute Fokus.',
    );
    return '$_temp0';
  }

  @override
  String get weekReportStepTurnBack =>
      'Versuch diese Woche, beim Warten einmal umzukehren.';

  @override
  String weekReportStepPlant(int count) {
    return '$count kleine Dinge am Tag bringen die Pflanze zum Blühen. Fang mit einem an.';
  }

  @override
  String get weekReportStepKeep =>
      'Such dir etwas aus, das letzte Woche geklappt hat, und mach es heute wieder.';

  @override
  String get weekReportOwn =>
      'Ich hab einen Schal gestrickt. Ein Ende ist länger als das andere. Ich mag ihn sehr.';

  @override
  String get weekReportQuiet =>
      'Für letzte Woche hab ich nichts aufgeschrieben.';

  @override
  String get weekReportQuietOwn =>
      'Ich hab eine Tasse gemacht. Der Henkel ist schief, aber sie hält Wasser.';

  @override
  String get weekReportQuietStep => 'Eine kleine Sache reicht für heute.';

  @override
  String get weekCardOpen => 'Bild zum Teilen erstellen';

  @override
  String get weekCardShare => 'Teilen';

  @override
  String weekCardTitle(String name) {
    return 'Eine Woche mit $name';
  }

  @override
  String get weekCardRegained => 'weniger in pausierten Apps';

  @override
  String weekCardWalked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mal liegen gelassen',
      one: 'Mal liegen gelassen',
    );
    return '$_temp0';
  }

  @override
  String weekCardBloomed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tage in Blüte',
      one: 'Tag in Blüte',
    );
    return '$_temp0';
  }

  @override
  String weekCardDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dinge erledigt',
      one: 'Sache erledigt',
    );
    return '$_temp0';
  }

  @override
  String weekCardFocus(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Minuten Fokus',
      one: 'Minute Fokus',
    );
    return '$_temp0';
  }

  @override
  String obMatchTitle(String name) {
    return '$name könnte gut zu dir passen';
  }

  @override
  String obMatchSleep(String name) {
    return '$name schläft sehr gut und würde gern früh mit dir ins Bett gehen.';
  }

  @override
  String obMatchMove(String name) {
    return '$name ist immer für einen Spaziergang zu haben, genau richtig, um sich mehr zu bewegen.';
  }

  @override
  String obMatchLearn(String name) {
    return '$name ist auf alles neugierig, genau richtig zum Lesen und Lernen.';
  }

  @override
  String obMatchFocus(String name) {
    return '$name kann ruhig neben dir sitzen, während du arbeitest.';
  }

  @override
  String obMatchPeople(String name) {
    return '$name ist gern nah bei den Lieben, genau wie du.';
  }

  @override
  String obMatchRest(String name) {
    return '$name lässt sich Zeit und hat es nie eilig, gute Gesellschaft zum Ausruhen.';
  }

  @override
  String obMatchAnyone(String name) {
    return '$name ist unkompliziert und versteht sich mit allen.';
  }

  @override
  String get obEggOthers => 'Oder wähle ein anderes Ei';

  @override
  String get obWorldLine =>
      'Ein kleines Wesen, das in der Landschaft dieser App lebt. Es kennt deinen Tag gut, aber nicht alles da draußen.';

  @override
  String get obNameWhat => 'Wie möchtest du mich nennen?';

  @override
  String get obTimeAsk => 'Wie viele Stunden am Tag bist du ungefähr am Handy?';

  @override
  String get obTimeBody => 'Eine grobe Schätzung reicht.';

  @override
  String obTimeHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours Stunden',
      one: '1 Stunde',
    );
    return '$_temp0';
  }

  @override
  String obTimeYear(int days) {
    return 'Das sind zusammen etwa $days ganze Tage im Jahr, geschätzt aus deiner eigenen Zahl.';
  }

  @override
  String get accBeanie => 'Mütze';

  @override
  String get accFlowerCrown => 'Blumenkranz';

  @override
  String get accHeadphones => 'Kopfhörer';

  @override
  String get accBandana => 'Halstuch';

  @override
  String get homeTreehouse => 'Baumhaus';

  @override
  String get homeIgloo => 'Iglu';

  @override
  String get talesByKind =>
      'Ich saß eine Stunde lang still neben einem Stein. Ein Spatz landete auf dem Falschen von uns beiden.|Ich habe eine warme Mauer gefunden und musste mich drauflegen. Das hat fast die ganze Reise gedauert. Hat sich gelohnt.|Ich bin über die ganze Wiese gerannt, mit fliegenden Ohren. Dann wieder zurück, weil es so schön war.|Ich habe einem Bienenstock die Hand geschüttelt. Sie waren höflich dabei. Seitdem halte ich Abstand.|Ich bin von einer Stufe gesprungen und habe geflattert. Es war ein kurzer Flug, aber es war ein Flug.|Ich habe den ganzen Weg einen Stock nach Hause getragen. Am Tor passte er nicht durch. Wir verhandeln noch.|Ich bin sehr lange ganz leise Spuren gefolgt. Es waren meine.|Ich bin auf dem Bauch den Hügel runtergerutscht. Unten bin ich wieder hochgelaufen, ganz ernsthaft.|Ich habe einen Fisch gegrüßt, und er hat etwas geantwortet. Ich glaube, es ging ums Wetter.|Ich bin über ein Picknick geschwebt und habe ihnen Schatten gespendet. Jemand hat sich beim Baum bedankt.|Ich wollte einen Kürbis erschrecken. Er hat sich kein bisschen bewegt. Sehr mutig, dieser Kürbis.|Ich habe mich an ein Blatt gehängt, um die Welt verkehrt herum zu sehen. Sie ist gleich, nur die Enten gucken überrascht.';

  @override
  String get talesByStage =>
      'Heute bin ich an der Mühle vorbeigegangen, ganz allein. Dahinter geht der Weg weiter. Das wollte ich schon immer wissen.|Jetzt komme ich an den untersten Ast. Da war nichts drauf. Ich habe zweimal nachgesehen.|Im Schilf lag ein altes Boot, also bin ich reingeklettert und habe das Kommando übernommen. Eine Ente kam an Bord, dann noch vier. Wir haben uns auf einen Kurs geeinigt, und niemand hat gerudert. Als die Sonne tief stand, sagte ich, wir sind da, und alle stiegen sehr zufrieden aus.|Ich habe einen Maulwurf getroffen, der bis zum Meer gräbt. Das ist weit, habe ich gesagt. Er meinte, er gräbt jeden Tag nur bis zum Mittagessen. Ich habe eine Weile geholfen, und wir kamen bis zu einer Rübe. Er hat sich gefreut. Mit einer Rübe hatte er nicht gerechnet.|Ich war wieder am Teich meiner ersten Reisen. In meiner Erinnerung war er riesig. Er ist ziemlich klein, und der Frosch ist jetzt Opa. Erst hat er mich nicht erkannt. Dann ist er ein Stück gerückt, wie früher, und ich habe mich gesetzt.|Ein ganz kleiner Igel hat mich nach dem Weg zum Waldrand gefragt. Ich kannte ihn, also sind wir zusammen hingegangen, in seinem Tempo. Es hat den ganzen Nachmittag gedauert. Er hat mir vieles erklärt. Ungefähr die Hälfte hat gestimmt.';

  @override
  String get situationTales =>
      'Ich habe einen Schal gestrickt. Ein Ende ist doppelt so breit wie das andere. Ich finde ihn großartig.|Ich habe lange jemandem auf dem Feld zugewinkt. Es war eine Vogelscheuche. Das bleibt unter uns.|Ich habe mir einen Witz ausgedacht. Warum trug die Schnecke einen Koffer? Sie ist umgezogen. Noch hat keine Schnecke gelacht.|Ich habe eine Tasse aus Ton gemacht. Sie ist schief und tropft links, also trinke ich rechts. Funktioniert perfekt.|Ich habe den ganzen Tag geübt, die Eule zu grüßen. Als sie kam, sagte ich „guten Appetit“. Sie hat gar nicht gegessen.|Ich habe eine Woche lang jeden Tag einem Busch guten Morgen gesagt und ihn auch gegossen. Es war ein Igel. Er war sehr geduldig.';

  @override
  String get situationRecalls =>
      'Unterwegs hatte ich meinen Schal um. Das breite Ende ist für den Wind.|Ich bin wieder an der Vogelscheuche vorbeigekommen. Diesmal habe ich nur genickt.|Ich habe einer anderen Schnecke meinen Kofferwitz erzählt. Sie denkt noch darüber nach.|Ich hatte meine schiefe Tasse dabei. Jetzt tropft sie auch rechts. Ich trinke schnell.|Ich habe die Eule getroffen und ganz richtig guten Abend gesagt. Dann bin ich gegen eine Tür gelaufen.|Heute hat der Igel zuerst guten Morgen gesagt. Ich hatte die Gießkanne dabei. Gewohnheit.';

  @override
  String get situationOpen => 'Zu Hause ist eine Kleinigkeit passiert';

  @override
  String get situationClose => 'Danke fürs Erzählen';

  @override
  String get journeyAbilities =>
      'Erzählt dir von den Reisen|Findet ab und zu auch ohne Proviant Dinge von weit her|Erzählt längere Geschichten|Bringt vielleicht zwei Dinge mit';

  @override
  String journeyNextAbility(String stage, String ability) {
    return 'Als Nächstes ($stage): $ability';
  }

  @override
  String get tasteNames =>
      'Beeren|warmes Brot|Nudelsuppe|Honig|Essiggurken|Karotten|stille Teiche|hohe Hügel|alte Bibliotheken|volle Märkte|tiefe Wälder|das Meer|leichter Regen|frischer Schnee|Morgennebel|starker Wind|warme Sonne|Donner';

  @override
  String get tasteTitle => 'Vorlieben und Abneigungen';

  @override
  String tasteLikes(String things) {
    return 'Mag: $things';
  }

  @override
  String tasteDislikes(String things) {
    return 'Nicht so begeistert von: $things';
  }

  @override
  String tasteMore(String name) {
    return 'Mit jeder Reise lernst du $name besser kennen.';
  }

  @override
  String get petSectionRoom => 'Zimmer';

  @override
  String get restTitle => 'Ein paar Tage Pause';

  @override
  String restBody(String name) {
    return 'Deine Serie bleibt, wie sie ist, und $name ruht sich zu Hause aus.';
  }

  @override
  String restLine(String name) {
    return '$name ruht sich zu Hause aus. Lass dir Zeit.';
  }

  @override
  String get restEnd => 'Ich bin zurück';

  @override
  String get seasonTitle => 'Saisondeko';

  @override
  String get seasonBody => 'Ein Hauch Deko in der Szene, jeden Monat anders.';

  @override
  String get seasonLocked => 'Teil von Pro.';

  @override
  String voiceSpeaking(String name) {
    return '$name spricht gerade. Tippe zum Unterbrechen';
  }

  @override
  String get voiceInterrupt => 'Unterbrechen und sprechen';

  @override
  String get alarmStopped => 'Der Wecker ist aus.';

  @override
  String get blockBreak => 'Blockieren eine Weile ausschalten';

  @override
  String get blockBreakPick => 'Bis…';

  @override
  String blockBreakOn(String time) {
    return 'Blockieren ist aus bis $time';
  }

  @override
  String get blockBreakEnd => 'Wieder blockieren';

  @override
  String blockBreakLog(String time) {
    return 'Blockieren aus für $time';
  }

  @override
  String get blockBreakEndLog => 'Blockieren wieder an';

  @override
  String get creditsTitle => 'Credits heute';

  @override
  String creditsLeft(int count) {
    return 'Heute noch übrige Credits: $count';
  }

  @override
  String get creditsUse => 'Eine Chatnachricht braucht 1 bis 5 Credits.';

  @override
  String creditsRefill(String time) {
    return 'Um $time sind sie wieder voll.';
  }

  @override
  String creditsPro(int count) {
    return 'Mit Pro sind es $count am Tag.';
  }

  @override
  String get quickAddedSpending => 'Zu den Ausgaben hinzugefügt';

  @override
  String get quickAddedTodo => 'Zu deinen Aufgaben hinzugefügt';

  @override
  String get quickFailed => 'Nicht hinzugefügt';

  @override
  String quickFailedBody(String text) {
    return '„$text“ war nicht zu verstehen. Öffne die App und sieh nach.';
  }

  @override
  String get quickNotYet => 'Noch nicht hinzugefügt';

  @override
  String get quickNotYetBody =>
      'Deine Zeile ist gesichert. Öffne die App, um sie hinzuzufügen.';

  @override
  String get quickResultChannel => 'Ergebnis der Schnellnotiz';

  @override
  String get emergencyOutTitle => 'Heute keine Notfall-Pässe mehr';

  @override
  String get emergencyOutBody =>
      'Um Mitternacht gibt es neue. Wenn du deine Apps heute wirklich brauchst, kannst du das Blockieren eine Weile ausschalten.';

  @override
  String get emergencyHowTo => 'So schaltest du das Blockieren aus';

  @override
  String get emergencyLast => 'Das ist dein letzter für heute.';

  @override
  String breakGuideChoose(String card) {
    return 'Wähle unter „$card“ die Dauer.';
  }

  @override
  String get breakGuideEnds =>
      'Ist die Zeit um, geht das Blockieren von selbst wieder an.';

  @override
  String get breakGuideOpen => 'Dorthin';

  @override
  String levelBreakWait(String time) {
    return 'Wartezeit vor dem Ausschalten: $time';
  }

  @override
  String get levelForGentle => 'Ein sanfter Anstoß, gut für den Anfang';

  @override
  String get levelForBalanced => 'Genug Pause für die meisten Tage';

  @override
  String get levelForStrict => 'Wenn du Apps öffnest, ohne nachzudenken';

  @override
  String get levelForLocked => 'Für Prüfungen, Deadlines und echte Auszeiten';

  @override
  String get breakAskTitle => 'Blockieren ausschalten?';

  @override
  String get breakAskBody =>
      'Atme erst mal durch. Danach kannst du die Taste drücken; lass diesen Bildschirm offen.';

  @override
  String get breakAskConfirm => 'Ausschalten';

  @override
  String get petTabGarden => 'Garten';

  @override
  String get petTabCloset => 'Schrank';

  @override
  String petAbout(String name) {
    return 'Mehr über $name';
  }

  @override
  String get storyNew => 'Neu im Garten';

  @override
  String storyBlooms(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Blumen sind aufgeblüht',
      one: '1 Blume ist aufgeblüht',
    );
    return '$_temp0';
  }

  @override
  String storyNext(int count, String what) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch $count Blumen',
      one: 'Noch 1 Blume',
    );
    return '$_temp0: $what';
  }

  @override
  String get storyBareTitle => 'Ein leeres Stück Land';

  @override
  String storyBareText(String name) {
    return '$name ist gerade angekommen. Jeder Tag, der blüht, pflanzt hier eine Blume, für immer.';
  }

  @override
  String get storyFirstTitle => 'Die erste Blume';

  @override
  String storyFirstText(String name) {
    return 'Sie steht ganz allein, und $name schaut jeden Morgen nach ihr.';
  }

  @override
  String get storyButterflyTitle => 'Schmetterlinge finden her';

  @override
  String storyButterflyText(String name) {
    return 'Sie haben die Blumen von Weitem gesehen. $name versucht, sie zu zählen.';
  }

  @override
  String get storyFenceTitle => 'Ein kleiner Zaun';

  @override
  String storyFenceText(String name) {
    return '$name hat ihn gebaut, damit niemand auf die Blumen tritt.';
  }

  @override
  String get storyLanternTitle => 'Eine Laterne am Weg';

  @override
  String storyLanternText(String name) {
    return 'Nachts hat der Garten jetzt sein eigenes Licht. $name findet immer heim.';
  }

  @override
  String get storyTreeTitle => 'Der Blütenbaum';

  @override
  String storyTreeText(String name) {
    return 'Was $name am ersten Tag gepflanzt hat, ist jetzt der höchste Baum hier. Diesen Garten hast du gemacht.';
  }

  @override
  String get billWeekly => 'Wöchentlich';

  @override
  String get billMonthly => 'Monatlich';

  @override
  String get billYearly => 'Jährlich';

  @override
  String get billRepeat => 'Wiederholen';

  @override
  String billPay(String name) {
    return '$name bezahlen';
  }

  @override
  String get billDeleteOne => 'Nur diese';

  @override
  String get billStop => 'Nicht mehr wiederholen';

  @override
  String get billStopHint =>
      'Alle kommenden Zahlungen und ihre Aufgaben verschwinden auch';

  @override
  String billStopped(String name) {
    return '$name wiederholt sich nicht mehr';
  }

  @override
  String get muteTitle => 'Ihre Mitteilungen stummschalten';

  @override
  String get muteBody =>
      'Socius sieht nur, von welcher App sie kommt, nie, was darin steht.';

  @override
  String get widgetGuardSpent => 'Verbracht';

  @override
  String get noticesReadAll => 'Alle als gelesen markieren';

  @override
  String headsUpOne(String title, String time) {
    return '„$title“ steht um $time an. Ich bin da, falls du mich brauchst.';
  }

  @override
  String headsUpTwo(String title, String time) {
    return 'Nur ein kleiner Hinweis: „$title“ um $time. Du hast noch Zeit.';
  }

  @override
  String headsUpThree(String title, String time) {
    return '„$title“ um $time. Machen wir uns langsam bereit?';
  }

  @override
  String get settingsHeadsUp => 'Nachricht, bevor etwas ansteht';

  @override
  String get settingsHeadsUpHint =>
      'Dein Begleiter schreibt 15 Minuten vor einer Aufgabe und eine Stunde vor einem Termin.';

  @override
  String aiOnNote(String name) {
    return '$name antwortet mit Claude, einer KI von Anthropic. Wenn du fortfährst, stimmst du zu, dass deine Nachrichten und Belegfotos dorthin gehen, mit den nötigen Aufgaben, Ausgaben, Terminen und Erinnerungen. In den Einstellungen kannst du das ausschalten.';
  }

  @override
  String aiConsentTitle(String name) {
    return 'Darf $name deine Nachrichten lesen?';
  }

  @override
  String aiConsentBody(String name) {
    return 'Zum Antworten nutzt $name Claude, eine KI von Anthropic. Dorthin gehen deine Nachrichten und Belegfotos und was zum Antworten nötig ist: Aufgaben, Ausgaben, Kalender und was $name sich merken soll. In den Einstellungen kannst du das ausschalten.';
  }

  @override
  String get aiConsentAllow => 'Erlauben';

  @override
  String get settingsAiUse => 'KI-Antworten';

  @override
  String get settingsAiUseHint =>
      'Nachrichten, die ich nicht selbst lesen kann, gehen mit dem zum Antworten Nötigen an Claude von Anthropic. Zeilen mit @ nie. Ausgeschaltet funktioniert die App trotzdem.';

  @override
  String get billOnce => 'Einmal';

  @override
  String billStarts(String date) {
    return 'Ab $date';
  }

  @override
  String billNext(String date) {
    return 'Nächste Zahlung: $date';
  }

  @override
  String get howBlooms =>
      'Triff an einem Tag vier gute Entscheidungen, dann blüht seine Pflanze. Pro Tag wächst höchstens eine Blume.';

  @override
  String get treatsHowTitle => 'So bekommst du Leckerlis';

  @override
  String get goodItem => 'Etwas auf deiner Liste erledigen';

  @override
  String get goodWalk => 'Aus einer pausierten App wieder rausgehen';

  @override
  String get goodFocus => 'Eine Fokus-Sitzung beenden';

  @override
  String get growToday => 'Die Pflanze von heute';

  @override
  String growLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch $count gute Entscheidungen, dann blüht sie.',
      one: 'Noch eine gute Entscheidung, dann blüht sie.',
    );
    return '$_temp0';
  }

  @override
  String get growDone =>
      'Sie blüht. Morgen gibt es einen neuen Samen und eine neue Blume.';

  @override
  String get growHow =>
      'Jedes davon ist ein Schritt. Pro Tag wächst höchstens eine Blume, also bringen mehr Tage mehr Blumen.';

  @override
  String get flowerUnknownTitle => 'Eine Blume, die du noch nicht kennst';

  @override
  String get flowerUnknownBody =>
      'Jeder Tag versteckt eine Blumenart in seinem Samen. Lass den Tag erblühen, dann siehst du, welche. Manche sind seltener.';

  @override
  String get obPermTitle => 'Was dein Begleiter braucht';

  @override
  String get obPermBody =>
      'Du kannst das später in den Einstellungen deines Handys ändern.';

  @override
  String get permNotifyTitle => 'Erinnerungen und Wecker';

  @override
  String get permNotifyBody =>
      'Ohne Mitteilungen kann dein Handy dich an nichts auf deiner Liste erinnern. Es kommt nur, was du selbst einstellst.';

  @override
  String get permNotifyOff =>
      'Mitteilungen sind aus. Du kannst sie in den Einstellungen deines Handys einschalten.';

  @override
  String get permAllow => 'Erlauben';

  @override
  String get permGranted => 'Erlaubt';

  @override
  String get cutbackTitle => 'Jede Woche etwas weniger';

  @override
  String get cutbackIntro =>
      'Wähle, wo du hinwillst. Das Ziel sinkt jede Woche um eine Stufe, und dein Begleiter bleibt auch danach dabei. Es geht um eine Gewohnheit, nicht um eine medizinische Behandlung.';

  @override
  String get cutbackStart => 'Heute anfangen';

  @override
  String get cutbackNeedApps =>
      'Wähle zuerst die Apps, die du weniger nutzen willst.';

  @override
  String get cutbackRule =>
      'Ein paar schwere Tage? Das Ziel wartet oder geht eine Stufe zurück. Du fängst nie von vorn an.';

  @override
  String get cutbackStop => 'Plan beenden';

  @override
  String get cutbackStopBody =>
      'Dein Fortschritt in diesem Plan wird gelöscht. Die Apps bleiben pausiert wie bisher.';

  @override
  String get missionToday => 'Heutige Aufgabe';

  @override
  String missionWithin(String goal) {
    return 'Höchstens $goal in den gewählten Apps';
  }

  @override
  String missionLeft(String left) {
    return 'Heute noch $left';
  }

  @override
  String get missionOver =>
      'Das heutige Ziel ist überschritten. Das kommt vor. Morgen gibt es eine neue Aufgabe.';

  @override
  String get missionDone => 'Für heute geschafft';

  @override
  String missionDaysDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Aufgaben geschafft',
      one: '1 Aufgabe geschafft',
    );
    return '$_temp0';
  }

  @override
  String get missionHow =>
      'Eine Aufgabe am Tag. Sie wird über die Wochen etwas schwerer. Die Tage müssen nicht aufeinanderfolgen.';

  @override
  String get giftNext => 'Nächstes Geschenk';

  @override
  String giftAfter(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Kommt nach $count Aufgaben',
      one: 'Kommt nach 1 Aufgabe',
    );
    return '$_temp0';
  }

  @override
  String get rewardMissionDone => 'Aufgabe geschafft';

  @override
  String cutbackUsual(String time) {
    return 'In den letzten 7 Tagen hast du diese Apps etwa $time am Tag genutzt.';
  }

  @override
  String get cutbackGuess =>
      'Wie lange nutzt du diese Apps an einem normalen Tag ungefähr?';

  @override
  String get cutbackGuessNote =>
      'Grob geschätzt reicht. War es zu niedrig, wird es nach drei Tagen korrigiert.';

  @override
  String get cutbackTarget => 'Wo du hinwillst';

  @override
  String cutbackPerDay(String time) {
    return '$time am Tag';
  }

  @override
  String cutbackWeeks(int count, String goal) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Heutiges Ziel: $goal. Etwa $count Wochen bis dahin.',
      one: 'Heutiges Ziel: $goal. Etwa 1 Woche bis dahin.',
    );
    return '$_temp0';
  }

  @override
  String cutbackFromTo(String from, String to) {
    return 'Von $from auf $to am Tag';
  }

  @override
  String cutbackWeek(int week) {
    return 'Woche $week';
  }

  @override
  String get cutbackThen =>
      'Danach hältst du es dort. Wird es wieder mehr, geht das Ziel eine Stufe zurück und kommt mit dir wieder herunter.';

  @override
  String get cutbackDown =>
      'Letzte Woche lief gut, also ist das Ziel eine Stufe niedriger.';

  @override
  String get cutbackStay =>
      'Letzte Woche war gemischt, also bleibt das Ziel, wo es ist.';

  @override
  String get cutbackUp =>
      'Letzte Woche war schwer, also ging das Ziel eine Stufe zurück. Nichts ist verloren.';

  @override
  String get cutbackThere => 'Du bist da. Jetzt geht es ums Halten.';

  @override
  String cutbackKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Seit $count Wochen gehalten. Dein Begleiter bleibt dabei.',
      one: 'Seit 1 Woche gehalten. Dein Begleiter bleibt dabei.',
    );
    return '$_temp0';
  }

  @override
  String get cutbackChange => 'Ziel ändern';

  @override
  String get cutbackRough =>
      'Das iPhone sagt nur ungefähr, wie lange Apps genutzt wurden; die Minuten hier sind Näherungen.';

  @override
  String get commandSpendExample => '4,50 € Kaffee';

  @override
  String get commandTodoExample => 'Mama anrufen morgen 9 Uhr';

  @override
  String get commandHabitExample => 'Lesen jeden Tag um 21 Uhr';

  @override
  String get commandEventExample => 'Geburtstag Mama 12. Mai';

  @override
  String get commandNoteExample => 'Geschenkidee: blauer Schal';

  @override
  String get chatHelpIntro =>
      'Beginne mit einem Zeichen, dann schreibe ich es sofort auf, ganz ohne KI:';

  @override
  String chatHelpOwn(String words) {
    return '$words geht auch.';
  }

  @override
  String chatNeedAmount(String example) {
    return 'Wie viel war es? Zum Beispiel so: $example';
  }

  @override
  String chatNeedDay(String example) {
    return 'An welchem Tag? Zum Beispiel so: $example';
  }

  @override
  String chatNeedWords(String example) {
    return 'Schreib es hinter das Zeichen: $example';
  }

  @override
  String chatUnread(String text) {
    return '„$text“ konnte ich nicht lesen.';
  }

  @override
  String get quickAddedNote => 'Zu deinen Notizen hinzugefügt';

  @override
  String get quickEveryDay => 'jeden Tag';

  @override
  String get chatHintSigns => 'Kaffee 4,50 €, oder tippe @';

  @override
  String get chatSigns => 'Was ich aufschreiben kann';
}
