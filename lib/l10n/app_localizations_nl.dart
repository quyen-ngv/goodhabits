// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Dutch Flemish (`nl`).
class AppLocalizationsNl extends AppLocalizations {
  AppLocalizationsNl([String locale = 'nl']) : super(locale);

  @override
  String get appTitle => 'Socius';

  @override
  String get todaySectionTitle => 'Vandaag';

  @override
  String todayProgress(int done, int total) {
    return '$done van $total klaar';
  }

  @override
  String get emptyTodayTitle => 'Nog niets gepland';

  @override
  String get emptyTodayBody =>
      'Voeg iets kleins toe dat je liever doet dan scrollen.';

  @override
  String get addItem => 'Toevoegen';

  @override
  String get addItemHint => 'Wat wil je doen?';

  @override
  String get kindTodo => 'Taak';

  @override
  String get kindHabit => 'Gewoonte';

  @override
  String get habitRepeatsDaily => 'Elke dag';

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagen op rij',
      one: '1 dag op rij',
    );
    return '$_temp0';
  }

  @override
  String get delete => 'Verwijderen';

  @override
  String get itemDeleted => 'Verwijderd';

  @override
  String get loadError => 'Er ging iets mis. Probeer het opnieuw.';

  @override
  String get retry => 'Opnieuw';

  @override
  String get moodSleepy => 'Zullen we iets kleins plannen voor vandaag?';

  @override
  String get moodWaiting => 'Ik ben er. Welke eerst?';

  @override
  String get moodHappy => 'Mooi. Je bent op gang.';

  @override
  String get moodProud => 'Alles klaar. Je was er vandaag.';

  @override
  String get settingsTitle => 'Instellingen';

  @override
  String get language => 'Taal';

  @override
  String get languageSystem => 'Systeemstandaard';

  @override
  String get settingsApps => 'Apps om te minderen';

  @override
  String get settingsCompanionName => 'Naam van je maatje';

  @override
  String get save => 'Opslaan';

  @override
  String get next => 'Volgende';

  @override
  String get notNow => 'Niet nu';

  @override
  String get getStarted => 'Aan de slag';

  @override
  String get notesTitle => 'Notities';

  @override
  String get notesHint => 'Schrijf een snelle notitie…';

  @override
  String get notesEmptyTitle => 'Nog geen notities';

  @override
  String get notesEmptyBody =>
      'Schrijf een gedachte op, dan blijft die niet rondmalen.';

  @override
  String get summaryTitle => 'Jouw dag';

  @override
  String get summaryResistedLabel => 'Keren niet gescrold';

  @override
  String get summaryContinuedLabel => 'Keren toch gescrold';

  @override
  String get reminderAdd => 'Herinnering toevoegen';

  @override
  String reminderAt(String time) {
    return 'Herinnering om $time';
  }

  @override
  String get reminderRemove => 'Herinnering wissen';

  @override
  String get reminderBody => 'Zullen we dit nu doen?';

  @override
  String get reminderChannelName => 'Herinneringen';

  @override
  String get onboardingWelcomeTitle => 'Maak kennis met je maatje';

  @override
  String get onboardingWelcomeBody =>
      'Het houdt je gezelschap terwijl je minder scrolt en meer doet wat voor jou telt.';

  @override
  String get onboardingNameLabel => 'Geef het een naam';

  @override
  String get appsTitle => 'Welke apps wil je minder gebruiken?';

  @override
  String get appsBody => 'Je maatje springt ertussen als je ze opent.';

  @override
  String get appsNoneInstalled =>
      'Geen van de ondersteunde apps staat op deze telefoon.';

  @override
  String get blockerUnsupported =>
      'Tussen apps springen kan op dit apparaat nog niet.';

  @override
  String get permissionTitle => 'Laat je maatje ertussen springen';

  @override
  String get permissionBody =>
      'Om te merken dat je die apps opent, heeft Socius twee toestemmingen nodig: toegang tot gebruik, om te weten welke app geopend is, en weergeven over andere apps, om het pauzescherm te tonen. Socius leest nooit wat er op je scherm staat, en niets verlaat je telefoon.';

  @override
  String get permissionSteps =>
      'Tik op de knop, zoek Socius en zet het aan. Kom terug en tik nog een keer voor de tweede toestemming.';

  @override
  String get permissionOpenSettings => 'Open instellingen';

  @override
  String get permissionMissing =>
      'Toestemming staat uit, dus je maatje kan er nog niet tussen springen.';

  @override
  String interceptTitle(String app) {
    return 'Voordat je $app opent…';
  }

  @override
  String get interceptSuggest => 'Wat dacht je van een van deze?';

  @override
  String get interceptNoSuggestions =>
      'Haal even adem. Wil je nu echt scrollen?';

  @override
  String get interceptLeave => 'Ik sla over';

  @override
  String interceptContinue(String app, int minutes) {
    return 'Open $app voor $minutes min';
  }

  @override
  String interceptWait(int seconds) {
    return 'Wacht ${seconds}s';
  }

  @override
  String get gardenTitle => 'Jouw tuin';

  @override
  String gardenBloomDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagen in bloei',
      one: '1 dag in bloei',
      zero: 'Nog geen bloemen',
    );
    return '$_temp0';
  }

  @override
  String get flowerDaisy => 'Madeliefje';

  @override
  String get flowerCosmos => 'Cosmea';

  @override
  String get flowerTulip => 'Tulp';

  @override
  String get flowerForgetMeNot => 'Vergeet-mij-nietje';

  @override
  String get flowerSunflower => 'Zonnebloem';

  @override
  String get flowerMoonflower => 'Maanbloem';

  @override
  String seedStepsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nog $count stappen en hij bloeit',
      one: 'Nog 1 stap en hij bloeit',
    );
    return '$_temp0';
  }

  @override
  String get seedBloomed => 'Vandaag in bloei';

  @override
  String get collectionTitle => 'Verzameling';

  @override
  String collectionCount(int found, int total) {
    return '$found van $total';
  }

  @override
  String get greetingMorning => 'Goedemorgen';

  @override
  String get greetingDay => 'Goedemiddag';

  @override
  String get greetingEvening => 'Goedenavond';

  @override
  String get composerHint => 'Voeg een taak of gewoonte toe…';

  @override
  String get editItem => 'Bewerken';

  @override
  String get saveItem => 'Opslaan';

  @override
  String get iconLabel => 'Icoon';

  @override
  String get ideasLabel => 'Snelle ideeën';

  @override
  String get presetWater => 'Water drinken';

  @override
  String get presetRead => '10 minuten lezen';

  @override
  String get presetWalk => 'Een wandeling maken';

  @override
  String get presetCalm => '5 minuten ademen';

  @override
  String get presetSleep => 'Om 11 uur in bed';

  @override
  String get presetPhone => '30 minuten zonder telefoon';

  @override
  String get appsChoose => 'Kies apps';

  @override
  String appsChosenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count apps of groepen gekozen',
      one: '1 app of groep gekozen',
      zero: 'Nog niets gekozen',
    );
    return '$_temp0';
  }

  @override
  String get appsSystemPickerBody =>
      'Je iPhone vraagt om toegang tot Schermtijd en toont dan zijn eigen lijst. Socius weet alleen hoeveel je er koos, nooit welke.';

  @override
  String get screenTimeDenied =>
      'Toegang tot Schermtijd staat uit, dus je maatje kan er nog niet tussen springen. Tik weer op Kies apps om het toe te staan.';

  @override
  String get interceptTitleGeneric => 'Voordat je gaat scrollen…';

  @override
  String interceptPassGranted(int minutes) {
    return 'Hij is $minutes min open. Schakel terug wanneer je wilt.';
  }

  @override
  String get shieldSeeList => 'Bekijk mijn lijst';

  @override
  String get shieldOpenAnyway => 'Toch openen';

  @override
  String shieldWaitHint(String seconds, String minutes) {
    return 'Haal even adem. Tik over ${seconds}s nog eens om $minutes min te openen.';
  }

  @override
  String get shieldNudgeTitle => 'Je lijst wacht op je';

  @override
  String get shieldNudgeBody => 'Goed zo. Tik om iets van vandaag te kiezen.';

  @override
  String chatOpen(String name) {
    return 'Chat met $name';
  }

  @override
  String get chatBack => 'Terug naar vandaag';

  @override
  String get chatSend => 'Versturen';

  @override
  String get chatClear => 'Chat wissen';

  @override
  String chatEmptyTitle(String name) {
    return 'Hoi, ik ben $name';
  }

  @override
  String get chatEmptyBody => 'Zeg wat ik moet noteren. Tik er een aan:';

  @override
  String get chatStarterPlan => 'Plan mijn dag';

  @override
  String get chatStarterUrge => 'Ik wil scrollen';

  @override
  String get chatStarterCheer => 'Hoe doe ik het?';

  @override
  String chatThinking(String name) {
    return '$name denkt na';
  }

  @override
  String get chatErrorNetwork =>
      'Ik kon nu niet antwoorden. Check je verbinding en probeer het opnieuw.';

  @override
  String get chatErrorKey =>
      'De AI-server zei nee. Check het serveradres in Instellingen.';

  @override
  String get chatOfflineReply =>
      'Dat begreep ik niet. Typ @ om te zien wat ik kan noteren, of zet het op je lijst:';

  @override
  String get chatOfferAdd => 'Als taak toevoegen';

  @override
  String chatActionAdded(String title) {
    return 'Toegevoegd: $title';
  }

  @override
  String chatActionDone(String title) {
    return 'Klaar: $title';
  }

  @override
  String chatActionNote(String title) {
    return 'Notitie bewaard: $title';
  }

  @override
  String get chatPlanEmpty =>
      'Je lijst is leeg. Noem iets kleins dat je liever doet dan scrollen en ik zet het erop.';

  @override
  String get chatPlanIntro => 'Dit staat vandaag nog open:';

  @override
  String chatPlanFirst(String title) {
    return 'Begin met “$title”. Alleen de eerste twee minuten.';
  }

  @override
  String get chatUrgeIntro =>
      'Die drang gaat in een paar minuten over. Adem één keer rustig uit.';

  @override
  String chatUrgeTask(String title) {
    return 'Geef daarna “$title” twee minuten.';
  }

  @override
  String chatCheerLevel(int level, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'met een reeks van $days dagen',
      one: 'met een reeks van 1 dag',
      zero: 'en vandaag kan een nieuwe reeks beginnen',
    );
    return 'Je bent level $level, $_temp0.';
  }

  @override
  String levelShort(int level) {
    return 'Lv $level';
  }

  @override
  String get levelRankSeed => 'Zaadje';

  @override
  String get levelRankSprout => 'Spruit';

  @override
  String get levelRankBud => 'Knop';

  @override
  String get levelRankGardener => 'Tuinier';

  @override
  String get levelRankKeeper => 'Boswachter';

  @override
  String xpGain(int xp) {
    return '+$xp XP';
  }

  @override
  String levelUp(int level) {
    return 'Level $level!';
  }

  @override
  String get settingsAiTitle => 'AI-maatje';

  @override
  String get settingsAiHelp =>
      'Je gegevens blijven op dit apparaat. Om te antwoorden gaan je berichten en wat je maatje moet weten naar deze server.';

  @override
  String petOpen(String name) {
    return 'Huis van $name';
  }

  @override
  String get petFeed => 'Voeren';

  @override
  String petTreats(int count) {
    return 'Snoepjes: $count';
  }

  @override
  String get petSectionCharacter => 'Karakter';

  @override
  String get petSectionOutfit => 'Outfit';

  @override
  String get petSectionHome => 'Huis';

  @override
  String get petNone => 'Geen';

  @override
  String get petKindPebble => 'Kiezel';

  @override
  String get petKindCat => 'Kat';

  @override
  String get petKindBunny => 'Konijn';

  @override
  String get petKindBear => 'Beer';

  @override
  String get petKindChick => 'Kuiken';

  @override
  String get accScarf => 'Sjaal';

  @override
  String get accBowTie => 'Strikje';

  @override
  String get accGlasses => 'Bril';

  @override
  String get accRibbon => 'Lintje';

  @override
  String get accCrown => 'Kroon';

  @override
  String get accPartyHat => 'Feesthoedje';

  @override
  String get homeTent => 'Tent';

  @override
  String get homeMushroom => 'Paddenstoelhuis';

  @override
  String get homeCabin => 'Hutje';

  @override
  String missionItemsDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Rond $count dingen af',
      one: 'Rond één ding af',
    );
    return '$_temp0';
  }

  @override
  String rewardTreats(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count snoepjes',
      one: '1 snoepje',
    );
    return '$_temp0';
  }

  @override
  String interceptAttempt(int count) {
    return 'Poging $count vandaag';
  }

  @override
  String interceptLate(String name) {
    return 'Het is laat. $name gaat slapen, en jij kunt dat ook.';
  }

  @override
  String get breatheIn => 'Adem in';

  @override
  String get breatheOut => 'Adem uit';

  @override
  String petSleeping(String name) {
    return '$name slaapt. Tot morgen.';
  }

  @override
  String get appsSearch => 'Zoek apps';

  @override
  String get appsSectionTempting => 'Hier raak je snel tijd kwijt';

  @override
  String get appsSectionAll => 'Alle andere apps';

  @override
  String appsGuarding(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bewaakt $count apps',
      one: 'Bewaakt 1 app',
    );
    return '$_temp0';
  }

  @override
  String get appsNoMatch => 'Geen app met die naam.';

  @override
  String widgetOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nog $count dingen open',
      one: 'Nog 1 ding open',
    );
    return '$_temp0';
  }

  @override
  String get widgetAllDone => 'Alles klaar voor vandaag';

  @override
  String get widgetEmpty => 'Nog niets gepland';

  @override
  String get widgetAddHint => 'Tik om iets kleins toe te voegen.';

  @override
  String get widgetRest => 'Tijd om te rusten. De telefoon kan wachten.';

  @override
  String widgetWalked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vandaag $count keer weggelopen',
      one: 'Vandaag één keer weggelopen',
    );
    return '$_temp0';
  }

  @override
  String passTitle(String name) {
    return '$name houdt de tijd bij';
  }

  @override
  String passBody(String name) {
    return 'Als de tijd om is, komt $name terug.';
  }

  @override
  String get passChannel => 'Aftellen na toch openen';

  @override
  String get petKindPuppy => 'Puppy';

  @override
  String get petKindFox => 'Vos';

  @override
  String get petKindPenguin => 'Pinguïn';

  @override
  String get petKindAxolotl => 'Axolotl';

  @override
  String get petKindCloud => 'Wolkje';

  @override
  String get petKindGhost => 'Spookje';

  @override
  String get petKindDrop => 'Druppel';

  @override
  String get obEggTitle => 'Kies een ei';

  @override
  String get obEggBody =>
      'Uit elk ei komt een ander vriendje. Je kunt altijd wisselen.';

  @override
  String get obEggCta => 'Uitbroeden';

  @override
  String get obHatchTap => 'Tik op het ei';

  @override
  String obHatched(String kind) {
    return '$kind is uitgekomen!';
  }

  @override
  String get obFocusAsk => 'Waarvoor wil je meer tijd?';

  @override
  String get obFocusBody => 'Kies er zoveel als je wilt.';

  @override
  String get obAreaSleep => 'Goed slapen';

  @override
  String get obAreaMove => 'Bewegen';

  @override
  String get obAreaLearn => 'Lezen en leren';

  @override
  String get obAreaFocus => 'Geconcentreerd werken';

  @override
  String get obAreaPeople => 'Mensen van wie ik houd';

  @override
  String get obAreaRest => 'Rust en kalmte';

  @override
  String get obPlanTitle => 'Een klein plan om te starten';

  @override
  String get obPlanBody =>
      'Expres heel klein. Vink uit wat je niet wilt; aanpassen kan altijd.';

  @override
  String get obHabitWater => 'Een glas water drinken';

  @override
  String get obHabitSleep => 'Telefoon weg voor het slapen';

  @override
  String get obHabitMove => '10 minuten wandelen';

  @override
  String get obHabitLearn => '10 pagina\'s lezen';

  @override
  String get obHabitFocus => '25 minuten geconcentreerd werken';

  @override
  String get obHabitPeople => 'Een dierbare een berichtje sturen';

  @override
  String get obHabitRest => 'Een minuut rustig ademen';

  @override
  String obReadyTitle(String name) {
    return '$name is er klaar voor';
  }

  @override
  String obReadyBody(String name) {
    return '$name stuurt nooit meldingen om je terug te lokken. Het verschijnt alleen als je de gekozen apps opent.';
  }

  @override
  String get settingsTheme => 'Weergave';

  @override
  String get themeSystem => 'Systeem';

  @override
  String get themeLight => 'Licht';

  @override
  String get themeDark => 'Donker';

  @override
  String get settingsCompanion => 'Maatje';

  @override
  String get settingsChangeLook => 'Karakter, outfits en huis';

  @override
  String get settingsAiServer => 'Serveradres';

  @override
  String memoriesTitle(String name) {
    return 'Wat $name onthoudt';
  }

  @override
  String get memoriesEmpty =>
      'Nog niets. Wat je in de chat deelt, verschijnt hier en kun je altijd verwijderen.';

  @override
  String chatActionExpense(String title) {
    return 'Uitgave genoteerd: $title';
  }

  @override
  String chatActionUpdated(String title) {
    return 'Gewijzigd: $title';
  }

  @override
  String chatActionDeleted(String title) {
    return 'Verwijderd: $title';
  }

  @override
  String chatActionRemembered(String title) {
    return 'Onthouden: $title';
  }

  @override
  String chatActionForgot(String title) {
    return 'Vergeten: $title';
  }

  @override
  String get spendingTitle => 'Uitgaven';

  @override
  String get spendingToday => 'Vandaag uitgegeven';

  @override
  String get spendingHint => 'koffie 4,50';

  @override
  String get spendingAdd => 'Uitgave noteren';

  @override
  String get spendingNeedAmount => 'Schrijf wat het was en hoeveel';

  @override
  String get spendingEmptyTitle => 'Deze maand nog niets';

  @override
  String get spendingEmptyBody => 'Typ wat je kocht en hoeveel, op één regel.';

  @override
  String get catFood => 'Eten & drinken';

  @override
  String get catTransport => 'Vervoer';

  @override
  String get catShopping => 'Winkelen';

  @override
  String get catBills => 'Rekeningen';

  @override
  String get catFun => 'Leuk';

  @override
  String get catHealth => 'Gezondheid';

  @override
  String get catOther => 'Overig';

  @override
  String get walletTitle => 'Portemonnee';

  @override
  String get walletEmptyTitle => 'Je portemonnee is nog leeg';

  @override
  String get walletEmptyBody =>
      'Bewaar hier foto\'s van je ID, tickets of briefjes en vind ze op naam.';

  @override
  String get walletCamera => 'Foto maken';

  @override
  String get walletGallery => 'Foto kiezen';

  @override
  String get walletNameLabel => 'Geef deze foto een naam';

  @override
  String get walletNameHint => 'ID-kaart, voorkant';

  @override
  String get walletSearch => 'Zoek op naam';

  @override
  String get walletDeleteQuestion =>
      'Deze foto uit de portemonnee verwijderen? Dit kan niet ongedaan worden.';

  @override
  String get walletPrivate =>
      'Foto\'s blijven in deze app op deze telefoon. Ze gaan nooit naar de AI.';

  @override
  String get sectionToday => 'Vandaag';

  @override
  String get tagTodo => 'Taak';

  @override
  String get voiceStart => 'Spreek';

  @override
  String get voiceListening => 'Luisteren…';

  @override
  String get voiceTapToSpeak => 'Tik op de microfoon om te spreken';

  @override
  String get voiceAutoSend => 'Wordt vanzelf verstuurd als je stopt met praten';

  @override
  String get voiceStop => 'Stop met luisteren';

  @override
  String get voiceUnavailable =>
      'Spraakinvoer is niet beschikbaar. Check de microfoontoestemming.';

  @override
  String get settingsCurrency => 'Valuta';

  @override
  String get settingsCalendar => 'Kalender';

  @override
  String get settingsLunar => 'Toon de maandatum';

  @override
  String lunarDate(int day, String month) {
    return '$day/$month maan';
  }

  @override
  String lunarLeapMonth(int month) {
    return '$month (schrikkel)';
  }

  @override
  String get expensePhotoAdd => 'Foto toevoegen';

  @override
  String get expensePhotoRemove => 'Foto verwijderen';

  @override
  String get expenseScan => 'Bon scannen';

  @override
  String get expenseScanning => 'Bon lezen…';

  @override
  String get expenseScanFailed => 'Totaal niet gelezen. Typ het zelf in.';

  @override
  String get expenseScanNoServer =>
      'Scannen kan alleen met het AI-maatje. Verbind het in Instellingen.';

  @override
  String get expenseScanError =>
      'AI niet bereikbaar. De foto is nog bijgevoegd.';

  @override
  String get spendingDayEmpty => 'niets uitgegeven';

  @override
  String get composerShortcuts => 'Snelkoppelingen';

  @override
  String get chatNewDay => 'Vandaag · elke dag start een nieuwe chat';

  @override
  String get voiceNoSpeech => 'Niets gehoord. Probeer opnieuw.';

  @override
  String get voiceNoPermission =>
      'De microfoon mag niet gebruikt worden. Zet hem aan in de telefooninstellingen.';

  @override
  String get voiceLanguage =>
      'Deze telefoon heeft nog geen spraakherkenning voor deze taal.';

  @override
  String get voiceNetwork => 'Spraakherkenning heeft internet nodig.';

  @override
  String get walletCardLocal => 'Alleen op deze telefoon';

  @override
  String get settingsScene => 'Landschap';

  @override
  String get sceneAuto => 'Automatisch';

  @override
  String get sceneHills => 'Groene heuvels';

  @override
  String get sceneRice => 'Rijstvelden';

  @override
  String get sceneBeach => 'Strand';

  @override
  String get sceneMountains => 'Bergen';

  @override
  String get sceneCity => 'Stad';

  @override
  String walletCardKeeper(String name) {
    return 'Bewaard door $name';
  }

  @override
  String walletCardCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count foto\'s',
      one: '1 foto',
      zero: 'Nog geen foto\'s',
    );
    return '$_temp0';
  }

  @override
  String get summaryMinutesLabel => 'minuten geopend';

  @override
  String get alarmChip => 'Wekker';

  @override
  String get alarmBody =>
      'Gaat door tot je doet wat je hieronder hebt gekozen.';

  @override
  String get alarmChannelName => 'Wekkers';

  @override
  String get alarmDone => 'Je bent wakker. Goed gedaan!';

  @override
  String get alarmContinue => 'Start de dag';

  @override
  String get alarmWrong => 'Die niet. Probeer het nog eens.';

  @override
  String get repeatEveryDay => 'Elke dag';

  @override
  String get repeatRestDays => 'Tik op een datum om dan te rusten';

  @override
  String get focusTitle => 'Focus';

  @override
  String get focusStart => 'Start';

  @override
  String get focusStop => 'Stop';

  @override
  String get focusStopQuestion => 'Deze sessie stoppen?';

  @override
  String get focusAgain => 'Nog een';

  @override
  String get focusLeftTitle => 'De sessie stopte te vroeg';

  @override
  String get focusPrinciple =>
      'Langer dan 15 seconden naar een andere app beëindigt de sessie. Je telefoon vergrendelen mag. Gepauzeerde apps blijven dicht tot de tijd om is.';

  @override
  String interceptWaitClock(String time) {
    return 'Wacht $time';
  }

  @override
  String interceptMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String alarmHint(int count) {
    return '$count goede antwoorden stoppen het alarm';
  }

  @override
  String repeatRestCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rustdagen',
      one: '1 rustdag',
    );
    return '$_temp0';
  }

  @override
  String focusMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String focusDoneTitle(int minutes) {
    return '$minutes minuten focus, klaar';
  }

  @override
  String focusToday(int sessions, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      sessions,
      locale: localeName,
      other: '$sessions sessies',
      one: '1 sessie',
    );
    return 'Vandaag: $_temp0 · $minutes min';
  }

  @override
  String get awakeTitle => 'Ben je op?';

  @override
  String get awakeBody =>
      'Tik voor ja. Anders gaat de wekker over 2 minuten nog eens.';

  @override
  String get awakeAction => 'Ik ben op';

  @override
  String get alarmTest => 'Probeer het';

  @override
  String get alarmTestBanner => 'Even uitproberen · er gaat niets af';

  @override
  String get alarmEmergency => 'Noodgeval: houd 5 seconden vast';

  @override
  String get alarmAskLater => 'Over 5 minuten vraag ik of je echt op bent.';

  @override
  String get settingsLimits => 'Limieten en wekkers';

  @override
  String get settingsOpenLimit =>
      'Keer per dag dat gepauzeerde apps open mogen';

  @override
  String get settingsOpenLimitOff => 'Geen limiet';

  @override
  String get settingsAskAwake => 'Na een wekker nog eens vragen';

  @override
  String get settingsAskAwakeHint =>
      'Na 5 minuten: \"Ben je op?\" Zonder antwoord gaat de wekker nog eens.';

  @override
  String interceptTimeUp(int minutes) {
    return 'Je $minutes minuten zijn om';
  }

  @override
  String interceptLimitReached(int count) {
    return 'Vandaag $count keer geopend, dat is jouw limiet. Tot morgen.';
  }

  @override
  String get interceptFocusing => 'In een focussessie';

  @override
  String get interceptFocusTitle => 'Deze app gaat open als je sessie klaar is';

  @override
  String get interceptBackToFocus => 'Terug naar focus';

  @override
  String get calendarTitle => 'Kalender';

  @override
  String get calendarAdd => 'Voeg een speciale dag toe';

  @override
  String get calendarUpcoming => 'Binnenkort';

  @override
  String get calendarNothing =>
      'Nog niets. Tik op + om een speciale dag toe te voegen.';

  @override
  String get calendarNoJournal => 'Op deze dag is niets opgeschreven.';

  @override
  String calendarSpent(String amount) {
    return '$amount uitgegeven';
  }

  @override
  String calendarFocus(int minutes) {
    return '$minutes min focus';
  }

  @override
  String get eventTitleHint => 'Wat is het? Opa\'s gedenkdag, een verjaardag…';

  @override
  String get eventSolar => 'Zon';

  @override
  String get eventLunar => 'Maan';

  @override
  String get eventDay => 'Dag';

  @override
  String get eventMonth => 'Maand';

  @override
  String get eventYearly => 'Elk jaar';

  @override
  String get eventRemind => 'Herinner me';

  @override
  String get eventRemindOnDay => 'Op de dag';

  @override
  String eventRemindDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dagen eerder',
      one: '1 dag eerder',
    );
    return '$_temp0';
  }

  @override
  String get eventTime => 'Tijd';

  @override
  String get eventToday => 'Vandaag';

  @override
  String get eventTomorrow => 'Morgen';

  @override
  String eventInDays(int days) {
    return 'over $days dagen';
  }

  @override
  String chatActionEvent(String label) {
    return 'In de kalender: $label';
  }

  @override
  String interceptEmergency(int left) {
    String _temp0 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other: 'Nood · nog $left vandaag',
      one: 'Nood · nog 1 vandaag',
    );
    return '$_temp0';
  }

  @override
  String get interceptEmergencyTitle => 'Noodpas gebruiken?';

  @override
  String interceptEmergencyBody(int minutes, int left) {
    return 'Noodpassen over vandaag: $left. Opent meteen voor $minutes minuten.';
  }

  @override
  String get interceptEmergencyConfirm => 'Nu openen';

  @override
  String interceptOpenShort(int minutes) {
    return 'Open $minutes min';
  }

  @override
  String get interceptEmergencyAdvice =>
      'Is het echt dringend? Het meeste kan vijf minuten wachten.|Elke sluiproute maakt de volgende makkelijker. Maak er geen gewoonte van.|Je stelde deze pauze niet voor niets in. Sla hem alleen over als het moet.|Jij van morgen had liever dat je wachtte.|Deze deur is voor echte nood, niet voor verveling.|Probeer te wachten: het duurt korter dan het voelt.';

  @override
  String get settingsStrictness => 'Hoe streng';

  @override
  String settingsStrictnessHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count noodpassen per dag openen een gepauzeerde app meteen.',
      one: '1 noodpas per dag opent een gepauzeerde app meteen.',
      zero: 'Geen noodpas: elke keer wachten.',
    );
    return '$_temp0';
  }

  @override
  String get strictnessGentle => 'Mild';

  @override
  String get strictnessBalanced => 'Gemiddeld';

  @override
  String get strictnessStrict => 'Streng';

  @override
  String get strictnessLocked => 'Op slot';

  @override
  String get undo => 'Herstel';

  @override
  String deleteQuestion(String title) {
    return '“$title” verwijderen?';
  }

  @override
  String eventDeleted(String title) {
    return '“$title” verwijderd';
  }

  @override
  String get calendarAddToDay => 'Aan deze dag toevoegen';

  @override
  String get calendarHoldHint => 'Houd een dag vast om iets toe te voegen';

  @override
  String get eventTitleLabel => 'Naam';

  @override
  String get eventYear => 'Jaar';

  @override
  String get eventAllDay => 'Hele dag';

  @override
  String get eventOtherTime => 'Anders';

  @override
  String get eventPassed => 'Die dag is al voorbij';

  @override
  String get eventPresetMemorial => 'Gedenkdag';

  @override
  String get eventPresetBirthday => 'Verjaardag';

  @override
  String get eventPresetAnniversary => 'Jubileum';

  @override
  String get eventPresetAppointment => 'Afspraak';

  @override
  String get walletScreenTitle => 'Portemonnee';

  @override
  String get walletMoneyTab => 'Geld';

  @override
  String get walletPapersTab => 'Documenten';

  @override
  String get chatMenu => 'Chatmenu';

  @override
  String get chatHistory => 'Eerdere chats';

  @override
  String get chatHistoryEmpty =>
      'Nog geen eerdere chats. Vanaf morgen blijft de chat van elke dag hier bewaard.';

  @override
  String get chatSettings => 'Instellingen';

  @override
  String get walletEditPhoto => 'Bijsnijden en draaien';

  @override
  String get chatThinkingWords =>
      'Denken|Mijmeren|Koken|Peinzen|Brouwen|Roeren|Puzzelen|Graven|Sudderen|Verbanden leggen';

  @override
  String get walletLocked => 'Documenten zijn vergrendeld';

  @override
  String get walletUnlock => 'Ontgrendel';

  @override
  String get walletUnlockTitle => 'Ontgrendel je documenten';

  @override
  String get voiceMute => 'Stop met voorlezen';

  @override
  String get voiceUnmute => 'Antwoorden voorlezen';

  @override
  String get tourDay => 'Jouw dag';

  @override
  String get tourDayBody => 'Taken en kleine gewoontes in één lijst.';

  @override
  String get tourScroll => 'Minder scrollen';

  @override
  String get tourScrollBody => 'Een pauze vóór de apps die je tijd opslokken.';

  @override
  String get tourMoney => 'Geld en data';

  @override
  String get tourMoneyBody =>
      'Noteer je uitgaven. Mis nooit een belangrijke dag.';

  @override
  String get tourChat => 'Eén regel is genoeg';

  @override
  String get tourChatBody =>
      'Typ of zeg ‘koffie 3 euro’ of ‘mama bellen 9 uur’ en het staat erin.';

  @override
  String obTrialTitle(int days) {
    return '$days dagen alles open';
  }

  @override
  String get obTrialBody =>
      'Geen kaart nodig. Er wordt niets vanzelf afgeschreven.';

  @override
  String obTrialCta(int days) {
    return 'Start mijn $days gratis dagen';
  }

  @override
  String obTrialThen(String price) {
    return 'Daarna vanaf $price per maand. Bekijk';
  }

  @override
  String get trialToday => 'Vandaag';

  @override
  String get trialTodayBody => 'Alles is open.';

  @override
  String trialDay(int day) {
    return 'Dag $day';
  }

  @override
  String get trialNoteBody => 'Een stil berichtje in de app. Geen melding.';

  @override
  String get trialEndBody =>
      'Kies een abonnement om door te gaan, of stop hier.';

  @override
  String get planTitle => 'Je abonnement';

  @override
  String get planPro => 'Socius Pro';

  @override
  String get planProBody => 'Dank je wel. Alles is open.';

  @override
  String planTrialLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nog $count gratis dagen',
      one: 'Laatste gratis dag',
      zero: 'Gratis dagen zijn om',
    );
    return '$_temp0';
  }

  @override
  String get planTrialBody =>
      'Tot dan blijft alles open. Kies een abonnement wanneer je wilt.';

  @override
  String get planTrialOver => 'Je gratis dagen zijn om';

  @override
  String planTrialOverBody(String name) {
    return 'Alles wat je hebt bewaard kun je nog steeds bekijken. Kies een abonnement om meer toe te voegen en $name weer voor je apps te zetten.';
  }

  @override
  String get planYearly => 'Jaarlijks';

  @override
  String get planMonthly => 'Maandelijks';

  @override
  String planPerYear(String price) {
    return '$price per jaar';
  }

  @override
  String planPerMonth(String price) {
    return '$price per maand';
  }

  @override
  String planSave(int percent) {
    return 'Bespaar $percent%';
  }

  @override
  String get planContinueYearly => 'Verder met jaarlijks';

  @override
  String get planContinueMonthly => 'Verder met maandelijks';

  @override
  String get planRenewNote =>
      'Wordt verlengd tot je opzegt. Opzeggen kan altijd in de store.';

  @override
  String get planRestore => 'Aankopen herstellen';

  @override
  String get planRestoreNone => 'Geen aankoop gevonden op dit account.';

  @override
  String get planStoreUnavailable => 'De store is nu niet beschikbaar.';

  @override
  String get planFailed =>
      'De aankoop is niet gelukt. Er is niets afgeschreven.';

  @override
  String get planSeePlans => 'Bekijk abonnementen';

  @override
  String get quickNoticeTitle => 'Snelle notitie';

  @override
  String get quickNoticeBody =>
      'Typ ‘koffie 3 euro’ of ‘mama bellen morgen 9 uur’';

  @override
  String get quickNoticeAction => 'Schrijven';

  @override
  String get quickNoticeHint => 'Uitgave of taak';

  @override
  String get settingsQuickNotice => 'Snelle notitie in meldingen';

  @override
  String get settingsQuickNoticeHint =>
      'Een stille, vastgezette regel om een uitgave of taak te noteren zonder de app te openen.';

  @override
  String get chatQuickNoted => 'Genoteerd.';

  @override
  String get settingsGeneral => 'Algemeen';

  @override
  String get settingsLook => 'Uiterlijk';

  @override
  String get itemDay => 'Dag';

  @override
  String get chatQuickKept =>
      'Ik kom nu niet online. Ik heb dit bewaard en kijk ernaar zodra ik terug ben.';

  @override
  String levelOpens(int count) {
    return 'Keer openen per dag: $count';
  }

  @override
  String get levelOpensNone => 'Keer openen per dag: geen limiet';

  @override
  String levelFirstWait(String time) {
    return 'Eerste wachttijd: $time';
  }

  @override
  String levelPasses(int count) {
    return 'Noodopeningen per dag: $count';
  }

  @override
  String get levelWaitGrows =>
      'Elke keer openen maakt de volgende wachttijd langer.';

  @override
  String dodgeRemoveWarning(String app) {
    return '$app staat niet meer op de lijst. Komt die binnen een dag terug, dan verdubbelen je wachttijden.';
  }

  @override
  String dodgeCaught(String app, int factor) {
    return '$app staat na een pauze weer op de lijst. Wachttijden ×$factor gedurende 24 uur.';
  }

  @override
  String interceptPenalty(int factor) {
    return 'Wachttijden nu ×$factor: een gepauzeerde app is van de lijst gehaald en teruggezet.';
  }

  @override
  String get noticesTitle => 'Meldingen';

  @override
  String get noticesEmpty => 'Niets nieuws.';

  @override
  String get noticesClear => 'Alles wissen';

  @override
  String noticeDodgeTitle(int factor) {
    return 'Wachttijden ×$factor';
  }

  @override
  String noticeDodgeBody(String app) {
    return '$app is van de lijst gehaald en teruggezet. De wachttijden blijven 24 uur langer.';
  }

  @override
  String get noticeQuickImportedTitle => 'Opgeslagen vanuit de melding';

  @override
  String get noticeQuickReviewedTitle => 'Offline regels nagekeken';

  @override
  String noticeLines(int count) {
    return 'Regels: $count';
  }

  @override
  String get appsHistory => 'Geschiedenis van de lijst';

  @override
  String appsHistoryAdded(String app) {
    return '$app toegevoegd';
  }

  @override
  String appsHistoryRemoved(String app) {
    return '$app verwijderd';
  }

  @override
  String appsHistoryCount(int count) {
    return 'Gepauzeerde items gewijzigd naar $count';
  }

  @override
  String get itemLate => 'Te laat';

  @override
  String get todayDone => 'Klaar';

  @override
  String get appsGuardingNone => 'Nog geen apps gekozen';

  @override
  String get appsGuardingHint =>
      'Zet de apps aan waar je tijd aan verliest. Ze verschijnen hier; tik op een app om hem weg te halen.';

  @override
  String get settingsSounds => 'Geluiden';

  @override
  String get planHeroTitle => 'Pak je tijd terug van sociale media';

  @override
  String get planHeroPause =>
      'Een pauze voor elke keer openen, zodat jij kiest in plaats van erin te glijden';

  @override
  String get planHeroLimit =>
      'Een daglimiet op openen, met wachttijden die elke keer groeien';

  @override
  String get planHeroLevels =>
      'Vier niveaus van strengheid, van zacht tot op slot';

  @override
  String get planStatWalks => 'keer weggelopen';

  @override
  String get planStatQuiet => 'dagen zonder scrollen';

  @override
  String get planAlso =>
      'Ook inbegrepen: taken, gewoontes, uitgaven, agenda en notities.';

  @override
  String get chatErrorLimit =>
      'Mijn AI-antwoorden zijn voorlopig op. Regels met @ werken nog gewoon.';

  @override
  String get chatErrorLimitPlans => 'Bekijk abonnementen voor meer';

  @override
  String get chatErrorEmpty =>
      'Het lukte me niet om te antwoorden. Probeer het anders te zeggen.';

  @override
  String get expenseNote => 'Waarvoor';

  @override
  String get expenseAmount => 'Bedrag';

  @override
  String get planPending =>
      'Je betaling wacht op bevestiging. Pro gaat vanzelf open zodra die rond is.';

  @override
  String get planLoading => 'Prijzen ophalen uit de store…';

  @override
  String get planPricesFailed =>
      'De prijzen konden niet worden geladen. Controleer je verbinding en probeer het opnieuw.';

  @override
  String get planRetry => 'Opnieuw proberen';

  @override
  String get planTerms => 'Voorwaarden';

  @override
  String get planPrivacy => 'Privacy';

  @override
  String get planManage => 'Abonnement beheren of opzeggen';

  @override
  String planStartFree(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Start $n gratis dagen',
      one: 'Start 1 gratis dag',
    );
    return '$_temp0';
  }

  @override
  String get planPopular => 'Meest gekozen';

  @override
  String planNoteTrial(int n, String date, String price) {
    return '$n dagen gratis. Eerste betaling op $date: $price. Wordt verlengd tot je opzegt. Opzeggen kan altijd in de store.';
  }

  @override
  String planNoteNow(String price) {
    return 'Eerste betaling vandaag: $price. Wordt verlengd tot je opzegt. Opzeggen kan altijd in de store.';
  }

  @override
  String get planSoFar => 'Wat je tot nu toe hebt gedaan';

  @override
  String get planStatDone => 'dingen gedaan';

  @override
  String get planStatBlooms => 'dagen in bloei';

  @override
  String obOfferTitleApps(String name, String apps) {
    return '$name helpt je minder te scrollen op $apps en elke dag dingen af te krijgen';
  }

  @override
  String obOfferTitle(String name) {
    return '$name helpt je minder te scrollen en elke dag dingen af te krijgen';
  }

  @override
  String obOfferTwo(String first, String second) {
    return '$first en $second';
  }

  @override
  String get obOfferFree => 'Vandaag: gratis';

  @override
  String obOfferCharge(String date) {
    return '$date: eerste betaling';
  }

  @override
  String obOfferNote(int day) {
    return 'Dag $day: een bericht in de app';
  }

  @override
  String obOfferChoose(int day) {
    return 'Dag $day: kies een abonnement of stop';
  }

  @override
  String get alarmMissionTitle => 'Zo zet je hem uit';

  @override
  String get alarmMissionBody =>
      'Kies wat je doet voordat het alarm stil wordt. Hou je niet van puzzels, kies dan de makkelijke.';

  @override
  String get missionHold => 'Ingedrukt houden';

  @override
  String missionHoldBody(int seconds) {
    return 'Houd een grote knop $seconds seconden ingedrukt. Niets om over na te denken.';
  }

  @override
  String get missionShake => 'Telefoon schudden';

  @override
  String missionShakeBody(int count) {
    return 'Schud $count keer.';
  }

  @override
  String get missionSteps => 'Lopen';

  @override
  String missionStepsBody(int count) {
    return 'Zet $count stappen met je telefoon in de hand.';
  }

  @override
  String get missionMatch => 'Zoek het plaatje';

  @override
  String missionMatchBody(int count) {
    return 'Tik $count keer op hetzelfde plaatje. Geen cijfers, geen woorden.';
  }

  @override
  String get missionMath => 'Sommen';

  @override
  String missionMathBody(int count) {
    return 'Los $count sommen op. Kies hoe moeilijk.';
  }

  @override
  String get missionMathEasy => 'Makkelijk';

  @override
  String get missionMathMedium => 'Gemiddeld';

  @override
  String get missionMathHard => 'Moeilijk';

  @override
  String get missionScan => 'Code scannen';

  @override
  String get missionScanBody =>
      'Scan een streepjescode of QR-code die je hebt gekozen, bijvoorbeeld die op je tandpasta. Werkt zonder internet.';

  @override
  String get missionScanChoose => 'Code kiezen';

  @override
  String get missionScanChange => 'Code wijzigen';

  @override
  String get missionScanSaved => 'Code opgeslagen';

  @override
  String get missionScanPrompt =>
      'Richt de camera op de streepjescode of QR-code die je wilt gebruiken.';

  @override
  String get missionScanNoCamera =>
      'De camera kan niet worden gebruikt. Sta die toe in de instellingen van je telefoon of kies iets anders.';

  @override
  String get missionTry => 'Nu proberen';

  @override
  String get alarmHoldButton => 'Houd vast om te stoppen';

  @override
  String get alarmHoldHint => 'Houd je vinger op de knop tot de ring vol is';

  @override
  String get alarmShakeHint => 'Schud je telefoon';

  @override
  String get alarmStepsHint => 'Sta op en loop even';

  @override
  String get alarmMatchHint => 'Tik op hetzelfde plaatje';

  @override
  String get alarmScanHint => 'Scan de code die je hebt gekozen';

  @override
  String get alarmScanWrong => 'Dat is een andere code';

  @override
  String get alarmCantDo => 'Dit lukt me nu niet';

  @override
  String get alarmFallback => 'Gewisseld naar plaatjes zoeken.';

  @override
  String get alarmEased => 'Iets makkelijker gemaakt.';

  @override
  String alarmCount(int done, int total) {
    return '$done van $total';
  }

  @override
  String get alarmRepeatNote =>
      'Op deze iPhone herinnert een alarm je meerdere keren achter elkaar in plaats van eindeloos door te gaan.';

  @override
  String get settingsAlarmMission => 'Alarmen uitzetten';

  @override
  String get wakeTitle => 'Opstaan';

  @override
  String wakeStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagen op rij op tijd opgestaan',
      one: '1 dag op tijd opgestaan',
      zero: 'Nog geen dag op tijd op',
    );
    return '$_temp0';
  }

  @override
  String get wakeEmpty => 'Alarmen die je beantwoordt, komen hier te staan.';

  @override
  String wakeUpIn(String time) {
    return 'Op na $time';
  }

  @override
  String get wakeEmergency => 'Gestopt als noodgeval';

  @override
  String get obAlarmTitle => 'Hoe wil je alarmen uitzetten?';

  @override
  String get obAlarmBody =>
      'Een alarm gaat door tot je één klein dingetje doet. Kies wat bij je past; je kunt het altijd wijzigen.';

  @override
  String get widgetSpendToday => 'Vandaag';

  @override
  String get widgetSpendMonth => 'Deze maand';

  @override
  String get widgetQuickExpense => 'Uitgave';

  @override
  String get widgetQuickTodo => 'Taak';

  @override
  String get widgetQuickVoice => 'Spreken';

  @override
  String journeyTitle(String name) {
    return 'De reisjes van $name';
  }

  @override
  String journeyHomeHint(String name) {
    return 'Maak de lijst van vandaag af of laat de plant bloeien en $name gaat op reis.';
  }

  @override
  String journeyDoneToday(String name) {
    return '$name is vandaag al op pad geweest. Morgen weer.';
  }

  @override
  String journeyAway(String name, String time) {
    return '$name is op pad. Om $time terug met een verhaal voor je';
  }

  @override
  String journeyBack(String name) {
    return '$name is terug met een verhaal';
  }

  @override
  String get journeyHear => 'Hoor het verhaal';

  @override
  String journeyFound(String name, String thing) {
    return '$name heeft meegebracht: $thing';
  }

  @override
  String get journeyJustListen => 'Alleen luisteren';

  @override
  String get journeyStageBaby => 'Baby';

  @override
  String get journeyStageSmall => 'Kleintje';

  @override
  String get journeyStageBig => 'Grote';

  @override
  String get journeyStageGrown => 'Volwassen';

  @override
  String journeyGrow(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nog $count reizen en $name groeit',
      one: 'Nog 1 reis en $name groeit',
    );
    return '$_temp0';
  }

  @override
  String journeyGrownUp(String name) {
    return '$name is helemaal volgroeid';
  }

  @override
  String journeyTrips(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reizen',
      one: '1 reis',
      zero: 'Nog geen reizen',
    );
    return '$_temp0';
  }

  @override
  String get traitCurious => 'Nieuwsgierig';

  @override
  String get traitCalm => 'Rustig';

  @override
  String get traitPlayful => 'Speels';

  @override
  String get traitCaring => 'Zorgzaam';

  @override
  String get traitBrave => 'Dapper';

  @override
  String get journeyCharacter => 'Karakter';

  @override
  String journeyCharacterEmpty(String name) {
    return 'Beantwoord de vragen van $name, dan krijgt het karakter vorm.';
  }

  @override
  String journeyBook(int count, int total) {
    return 'Vondsten · $count van $total';
  }

  @override
  String get journeyUnknown => 'Nog niet gevonden';

  @override
  String journeyEnergy(int count, int max) {
    return 'Eten voor onderweg · $count van $max';
  }

  @override
  String journeyEnergyHint(String name) {
    return 'Met een volle buik komt $name verder en vindt zeldzamere dingen.';
  }

  @override
  String get tale0 =>
      'Ik volgde een rij mieren tot aan hun hoop. Ze dragen dingen tien keer zo groot als zijzelf en klagen nooit.';

  @override
  String get tale1 =>
      'Ik zat bij de vijver tot een kikker me genoeg vertrouwde om erbij te komen. Geen woord. Het was perfect.';

  @override
  String get tale2 =>
      'De wind draaide me om en ik was even verdwaald. Toen zag ik onze heuvel en was alles weer goed.';

  @override
  String get tale3 =>
      'Ik kwam een slak tegen die dezelfde kant op ging. We deden een wedstrijdje. Ik zeg niet wie won.';

  @override
  String get tale4 =>
      'Het regende, dus ik wachtte onder een groot blad en luisterde. Regen klinkt op elk blad anders.';

  @override
  String get tale5 =>
      'Ik klom op de hoogste rots die ik kon vinden. Daarboven lijkt een hele dag klein en haalbaar.';

  @override
  String get tale6 =>
      'Een vogel leerde me drie noten van zijn liedje. Ik oefende de hele weg naar huis.';

  @override
  String get tale7 =>
      'Ik vond een plekje met zulk zacht gras dat ik bijna in slaap viel. Dat laat ik je ooit zien.';

  @override
  String get tale8 =>
      'Ik hielp een kever weer op zijn pootjes. Hij liep weg zonder bedankje, en dat geeft niet.';

  @override
  String get tale9 =>
      'Ik keek naar de wolken, en eentje leek precies op jou als je je lijst af hebt.';

  @override
  String get tale10 =>
      'Ik stak de beek over via stapstenen. De derde wiebelde. Ik ging toch.';

  @override
  String get tale11 =>
      'Ik liep tot het licht goud werd, en toen wilde ik alleen nog naar huis om het je te vertellen.';

  @override
  String get find0 => 'Een gladde rivierkiezel';

  @override
  String get find1 => 'Een veertje';

  @override
  String get find2 => 'Een eikel';

  @override
  String get find3 => 'Een klavertjevier';

  @override
  String get find4 => 'Een schelp';

  @override
  String get find5 => 'Een dennenappel';

  @override
  String get find6 => 'Een rode knoop';

  @override
  String get find7 => 'Een gedroogde bloem';

  @override
  String get find8 => 'Een piepkleine lantaarn';

  @override
  String get find9 => 'Een kaart waar een hoekje mist';

  @override
  String get find10 => 'Een stervormige steen';

  @override
  String get find11 => 'Een potje ochtendmist';

  @override
  String get find12 => 'Een zilveren belletje';

  @override
  String get find13 => 'Een versteend blad';

  @override
  String get find14 => 'Een kompas dat naar huis wijst';

  @override
  String get find15 => 'Een knikker met een sterrenstelsel erin';

  @override
  String get ask0 =>
      'Zie je een onbekend paadje: volg je het of kijk je eerst even?';

  @override
  String get ask0a => 'Volgen';

  @override
  String get ask0b => 'Eerst kijken';

  @override
  String get ask1 =>
      'Wat maakt een fijne dag nog fijner: een gek spelletje of iets liefs doen voor iemand?';

  @override
  String get ask1a => 'Gek spelletje';

  @override
  String get ask1b => 'Iets liefs';

  @override
  String get ask2 =>
      'Als iets een beetje eng is, doe je het toch of wacht je tot het goed voelt?';

  @override
  String get ask2a => 'Toch doen';

  @override
  String get ask2b => 'Even wachten';

  @override
  String get ask3 =>
      'Een uurtje vrij: leer je iets nieuws of ga je gewoon spelen?';

  @override
  String get ask3a => 'Iets leren';

  @override
  String get ask3b => 'Gewoon spelen';

  @override
  String get ask4 =>
      'Een vriend heeft een rotdag. Blijf je erbij of ga je het oplossen?';

  @override
  String get ask4a => 'Erbij blijven';

  @override
  String get ask4b => 'Oplossen';

  @override
  String get ask5 => 'Hoe heb je je avonden het liefst: rustig of vol pret?';

  @override
  String get ask5a => 'Rustig';

  @override
  String get ask5b => 'Vol pret';

  @override
  String get guardOffTitle => 'Het pauzeren van apps is gestopt';

  @override
  String get guardOffBody =>
      'De toestemming is uitgezet. Tik om hem weer aan te zetten.';

  @override
  String get reminderNoPermission =>
      'Opgeslagen, maar meldingen staan uit voor deze app, dus de herinnering kan niet afgaan. Zet ze aan in de instellingen van je telefoon.';

  @override
  String get widgetGuardTitle => 'Sociale media vandaag';

  @override
  String get widgetGuardSaved => 'bespaard';

  @override
  String get widgetGuardWaited => 'gewacht';

  @override
  String get widgetGuardWalks => 'weggelopen';

  @override
  String get widgetGuardOpens => 'geopend';

  @override
  String get widgetUnitMin => ' min';

  @override
  String get widgetUnitHour => ' u';

  @override
  String progressLess(String time) {
    return '$time minder dan gisteren rond deze tijd';
  }

  @override
  String progressMore(String time) {
    return '$time meer dan gisteren rond deze tijd';
  }

  @override
  String get progressSame => 'Net als gisteren rond deze tijd';

  @override
  String get rewardNewOutfit => 'Nieuwe outfit';

  @override
  String get rewardNewHome => 'Nieuw huis';

  @override
  String get rewardTreatsEarned => 'Snoepjes verdiend';

  @override
  String rewardGrew(String name) {
    return '$name is gegroeid';
  }

  @override
  String rewardOutfitUse(String name) {
    return '$name kan het meteen dragen. Wissel wanneer je wilt in de kamer.';
  }

  @override
  String rewardHomeUse(String name) {
    return 'Het staat nu in de tuin van $name, ook op het beginscherm van de app.';
  }

  @override
  String rewardTreatsUse(String name) {
    return 'Snoepjes zijn het eten van $name. Goed gevoed gaat het op reis en groeit het.';
  }

  @override
  String rewardGrewUse(String name) {
    return 'Elke reis maakt $name een beetje groter.';
  }

  @override
  String get rewardWear => 'Nu aantrekken';

  @override
  String get rewardMoveIn => 'Intrekken';

  @override
  String rewardFeed(String name) {
    return '$name voeren';
  }

  @override
  String get rewardNice => 'Mooi!';

  @override
  String get settingsLiveDay => 'Vandaag in de Dynamic Island';

  @override
  String get settingsLiveDayHint =>
      'Houdt wat er vandaag nog openstaat op het toegangsscherm en in de Dynamic Island, met knoppen om een uitgave te noteren of een taak toe te voegen.';

  @override
  String liveFocusBody(String name) {
    return 'Telefoon weg. $name houdt de wacht.';
  }

  @override
  String get liveFocusDone => 'Sessie voltooid';

  @override
  String shieldLimitReached(String count) {
    return 'Je hebt het aantal keer openen voor vandaag ($count) opgebruikt. Morgen kan het weer.';
  }

  @override
  String get liveTick => 'Klaar';

  @override
  String journeyWidgetAway(String name) {
    return '$name is op ontdekkingstocht';
  }

  @override
  String get alarmKitTitle => 'Tijd om op te staan';

  @override
  String get alarmKitOpen => 'Uitzetten in Socius';

  @override
  String get alarmKitUsage =>
      'Socius laat je wekkers afgaan, ook als je telefoon op stil of in een focus staat.';

  @override
  String get settingsDataTitle => 'Je gegevens';

  @override
  String get settingsExport => 'Mijn gegevens exporteren';

  @override
  String get settingsExportHint =>
      'Een bestand met je lijst, notities, uitgaven en agenda, om te bewaren of elders te gebruiken.';

  @override
  String get settingsDelete => 'Al mijn gegevens wissen';

  @override
  String get settingsDeleteHint =>
      'Verwijdert alles wat deze app op deze telefoon bewaart.';

  @override
  String get settingsDeleteQuestion => 'Alles wissen?';

  @override
  String get settingsDeleteBody =>
      'Je lijst, notities, uitgaven, agenda, tuin en maatje worden van deze telefoon verwijderd. Dit kan niet ongedaan worden gemaakt. Een betaald abonnement wordt hiermee niet opgezegd.';

  @override
  String get settingsDeleteConfirm => 'Alles wissen';

  @override
  String get settingsDeleteDone =>
      'Alles is gewist. Sluit de app en open hem opnieuw om fris te beginnen.';

  @override
  String get settingsSupport => 'Contact met support';

  @override
  String settingsVersion(String version) {
    return 'Versie $version';
  }

  @override
  String get expenseDeleted => 'Uitgave verwijderd';

  @override
  String get homeAllNotes => 'Alle notities';

  @override
  String get notesSearchHint => 'Notities zoeken';

  @override
  String get notesEmpty => 'Nog geen notities.';

  @override
  String get notesNoMatch => 'Niets gevonden.';

  @override
  String get noteDeleted => 'Notitie verwijderd';

  @override
  String get iconNames =>
      'Water|Boek|Wandelen|Hardlopen|Rust|Slaap|Minder telefoon|Eten|Pootje|Konijn|Vogel|Bij|Blad|Zon|Hart|Ster|Studie|Schrijven|Werk|Programmeren|Muziek|Kunst|Fiets|Sportschool|Schoonmaken|Boodschappen|Bellen|Medicijn';

  @override
  String get blockWindows => 'Rustige uren';

  @override
  String get blockWindowsNeedApps =>
      'Kies eerst minstens één app. Nu is er nog niets om dicht te houden.';

  @override
  String get blockWindowSleep => 'Bedtijd';

  @override
  String get blockWindowWork => 'Werktijd';

  @override
  String get blockWindowStudy => 'Studietijd';

  @override
  String blockWindowSleepNow(String name) {
    return '$name slaapt';
  }

  @override
  String blockWindowWorkNow(String name) {
    return '$name is aan het werk';
  }

  @override
  String blockWindowStudyNow(String name) {
    return '$name is aan het studeren';
  }

  @override
  String blockWindowUntil(String time) {
    return 'Je gepauzeerde apps gaan om $time weer open.';
  }

  @override
  String blockWindowFrom(String time) {
    return 'Van $time';
  }

  @override
  String blockWindowTo(String time) {
    return 'Tot $time';
  }

  @override
  String focusStopKeeps(String name) {
    return 'Deze minuten tellen niet mee. Wat $name aan het maken is, blijft half af en wacht op de volgende keer.';
  }

  @override
  String focusLeftKeeps(String name) {
    return 'Je ging naar een andere app, dus deze minuten tellen niet mee. $name bewaart het halve werkje voor de volgende keer.';
  }

  @override
  String craftDone(String name, String thing) {
    return '$name heeft dit gemaakt: $thing. Een beetje scheef. Heel trots.';
  }

  @override
  String craftHalfDone(String thing) {
    return 'Half af: $thing';
  }

  @override
  String craftShelfTitle(String name) {
    return 'Gemaakt door $name';
  }

  @override
  String craftShelfHint(String name) {
    return '$name maakt in elke focussessie één ding af.';
  }

  @override
  String get craftUnknown => 'Nog niet gemaakt';

  @override
  String craftTimes(String thing, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count keer gemaakt',
      one: '1 keer gemaakt',
    );
    return '$thing, $_temp0';
  }

  @override
  String get craftNames =>
      'mok|theekopje|want|trui|tas|paraplu|deken|minibankje|lamp|bootje|bel|sleutelhanger|taart|speelgoedauto|raket|horloge|notitieboekje|medaille|vogelhuisje|robot';

  @override
  String get craftColours => 'roze|geel|groen|blauw';

  @override
  String get weekReportOpen => 'Terugblik op vorige week';

  @override
  String get weekReportTitle => 'Vorige week';

  @override
  String weekReportPicture(String name) {
    return '$name in zijn eigen wereldje';
  }

  @override
  String weekReportWalked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count keer wilde je een gepauzeerde app openen en deed je het niet.',
      one: 'Eén keer wilde je een gepauzeerde app openen en deed je het niet.',
    );
    return '$_temp0';
  }

  @override
  String weekReportMore(int count) {
    return '$count meer dan de week ervoor.';
  }

  @override
  String get weekReportSame => 'Hetzelfde als de week ervoor.';

  @override
  String weekReportLess(int count) {
    return 'De week ervoor was het $count.';
  }

  @override
  String weekReportRegained(String time) {
    return '$time minder in gepauzeerde apps dan de week ervoor. Die tijd is weer van jou.';
  }

  @override
  String weekReportTime(String time, String before) {
    return '$time in gepauzeerde apps. De week ervoor: $before.';
  }

  @override
  String weekReportHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count uur',
      one: '1 uur',
    );
    return '$_temp0';
  }

  @override
  String weekReportMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minuten',
      one: '1 minuut',
    );
    return '$_temp0';
  }

  @override
  String weekReportOpened(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Je hebt $count keer gepauzeerde apps geopend.',
      one: 'Je hebt één keer een gepauzeerde app geopend.',
    );
    return '$_temp0';
  }

  @override
  String weekReportOpenedMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'In totaal hooguit $minutes minuten.',
      one: 'In totaal hooguit 1 minuut.',
    );
    return '$_temp0';
  }

  @override
  String weekReportBloomed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'De plant bloeide op $count dagen. Ik heb geteld.',
      one: 'De plant bloeide op één dag. Ik zag haar opengaan.',
    );
    return '$_temp0';
  }

  @override
  String weekReportDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Je hebt $count dingen afgerond.',
      one: 'Je hebt één ding afgerond.',
    );
    return '$_temp0';
  }

  @override
  String weekReportFocused(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minuten focus.',
      one: '1 minuut focus.',
    );
    return '$_temp0';
  }

  @override
  String get weekReportStepTurnBack =>
      'Probeer deze week één keer om te keren terwijl je wacht.';

  @override
  String weekReportStepPlant(int count) {
    return 'Met $count kleine dingen op een dag gaat de plant bloeien. Begin met één.';
  }

  @override
  String get weekReportStepKeep =>
      'Kies iets dat vorige week lukte en doe het vandaag weer.';

  @override
  String get weekReportOwn =>
      'Ik heb een sjaal gebreid. Het ene eind is langer dan het andere. Ik vind hem erg mooi.';

  @override
  String get weekReportQuiet => 'Ik heb niets opgeschreven over vorige week.';

  @override
  String get weekReportQuietOwn =>
      'Ik heb een kopje gemaakt. Het oor is scheef, maar er kan water in.';

  @override
  String get weekReportQuietStep => 'Eén klein ding is genoeg voor vandaag.';

  @override
  String get weekCardOpen => 'Maak een plaatje om te delen';

  @override
  String get weekCardShare => 'Delen';

  @override
  String weekCardTitle(String name) {
    return 'Een week met $name';
  }

  @override
  String get weekCardRegained => 'minder in gepauzeerde apps';

  @override
  String weekCardWalked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'keer dicht gelaten',
      one: 'keer dicht gelaten',
    );
    return '$_temp0';
  }

  @override
  String weekCardBloomed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dagen in bloei',
      one: 'dag in bloei',
    );
    return '$_temp0';
  }

  @override
  String weekCardDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dingen afgerond',
      one: 'ding afgerond',
    );
    return '$_temp0';
  }

  @override
  String weekCardFocus(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'minuten focus',
      one: 'minuut focus',
    );
    return '$_temp0';
  }

  @override
  String obMatchTitle(String name) {
    return '$name zou goed bij je kunnen passen';
  }

  @override
  String obMatchSleep(String name) {
    return '$name slaapt heel goed en wil graag samen met jou vroeg naar bed.';
  }

  @override
  String obMatchMove(String name) {
    return '$name is altijd in voor een wandeling, precies goed om meer te bewegen.';
  }

  @override
  String obMatchLearn(String name) {
    return '$name is nieuwsgierig naar alles, precies goed om te lezen en te leren.';
  }

  @override
  String obMatchFocus(String name) {
    return '$name kan rustig naast je zitten terwijl je werkt.';
  }

  @override
  String obMatchPeople(String name) {
    return '$name is graag dicht bij wie dierbaar is, net als jij.';
  }

  @override
  String obMatchRest(String name) {
    return '$name neemt de tijd en heeft nooit haast, fijn gezelschap om uit te rusten.';
  }

  @override
  String obMatchAnyone(String name) {
    return '$name is makkelijk in de omgang en kan met iedereen opschieten.';
  }

  @override
  String get obEggOthers => 'Of kies een ander ei';

  @override
  String get obWorldLine =>
      'Een klein wezentje dat in het landschap van deze app woont. Het kent je dag goed, maar niet alles daarbuiten.';

  @override
  String get obNameWhat => 'Hoe wil je me noemen?';

  @override
  String get obTimeAsk => 'Hoeveel uur per dag zit je ongeveer op je telefoon?';

  @override
  String get obTimeBody => 'Een ruwe schatting is prima.';

  @override
  String obTimeHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours uur',
      one: '1 uur',
    );
    return '$_temp0';
  }

  @override
  String obTimeYear(int days) {
    return 'Dat is samen ongeveer $days hele dagen per jaar, een schatting op basis van je eigen getal.';
  }

  @override
  String get accBeanie => 'Muts';

  @override
  String get accFlowerCrown => 'Bloemenkrans';

  @override
  String get accHeadphones => 'Koptelefoon';

  @override
  String get accBandana => 'Halsdoekje';

  @override
  String get homeTreehouse => 'Boomhut';

  @override
  String get homeIgloo => 'Iglo';

  @override
  String get talesByKind =>
      'Ik zat een uur lang stil naast een steen. Een mus landde op de verkeerde van ons twee.|Ik vond een warm muurtje en moest er wel op gaan liggen. Dat duurde bijna de hele reis. Het was het waard.|Ik rende het hele veld over met wapperende oren. Daarna weer terug, zo leuk was het.|Ik gaf een bijenkorf een hand. Ze bleven heel beleefd. Nu houd ik afstand.|Ik sprong van een trede en fladderde. Het was een korte vlucht, maar het was een vlucht.|Ik heb de hele weg een stok mee naar huis gedragen. Bij het hek paste hij er niet door. We zijn er nog over in gesprek.|Ik heb heel lang en heel stil een spoor gevolgd. Het was van mij.|Ik gleed op mijn buik de heuvel af. Beneden liep ik weer omhoog, heel serieus.|Ik zei hallo tegen een vis en hij zei iets terug. Ik denk dat het over het weer ging.|Ik zweefde boven een picknick en gaf ze wat schaduw. Iemand bedankte de boom.|Ik probeerde een pompoen bang te maken. Hij bewoog helemaal niet. Heel dapper, die pompoen.|Ik hing aan een blad om de wereld op zijn kop te zien. Die is hetzelfde, alleen kijken de eenden verbaasd.';

  @override
  String get talesByStage =>
      'Vandaag ging ik helemaal alleen voorbij de molen. Daarna gaat het pad gewoon door. Dat wilde ik altijd al weten.|Ik kan nu bij de onderste tak. Er lag niets op. Ik heb twee keer gekeken.|Er lag een oude boot in het riet, dus klom ik erin en speelde kapitein. Er kwam een eend aan boord, en daarna nog vier. We spraken een koers af en niemand roeide. Toen de zon laag stond, zei ik dat we er waren, en iedereen stapte heel tevreden uit.|Ik ontmoette een mol die naar de zee aan het graven was. Dat is ver, zei ik. Hij zei dat hij elke dag alleen tot de lunch graaft. Ik hielp een tijdje en we kwamen bij een raap uit. Hij was blij. Op een raap had hij niet gerekend.|Ik ging terug naar de vijver van mijn eerste reisjes. In mijn herinnering was hij enorm. Hij is best klein, en de kikker is nu opa. Eerst herkende hij me niet. Toen schoof hij een stukje op, net als vroeger, en ik ging zitten.|Een heel klein egeltje vroeg me de weg naar de rand van het bos. Die wist ik, dus liepen we er samen heen, op zijn tempo. Het duurde de hele middag. Hij legde me veel dingen uit. Ongeveer de helft klopte.';

  @override
  String get situationTales =>
      'Ik heb een sjaal gebreid. Het ene uiteinde is twee keer zo breed als het andere. Ik vind hem prachtig.|Ik heb heel lang naar iemand in een veld gezwaaid. Het was een vogelverschrikker. Laten we dat onder ons houden.|Ik heb een mop bedacht. Waarom droeg de slak een koffer? Hij ging verhuizen. Nog geen enkele slak heeft gelachen.|Ik heb een kopje van klei gemaakt. Het is scheef en lekt links, dus ik drink rechts. Werkt perfect.|Ik heb de hele dag geoefend om de uil te begroeten. Toen ze kwam, zei ik „eet smakelijk”. Ze was niet aan het eten.|Ik heb een week lang elke dag goedemorgen gezegd tegen een struik en hem ook water gegeven. Het was een egel. Hij was heel geduldig.';

  @override
  String get situationRecalls =>
      'Onderweg had ik mijn sjaal om. Het brede uiteinde is voor de wind.|Ik kwam weer langs de vogelverschrikker. Deze keer knikte ik alleen.|Ik vertelde mijn koffermop aan een andere slak. Hij denkt er nog over na.|Ik had mijn scheve kopje mee. Het lekt nu ook rechts. Ik drink snel.|Ik kwam de uil tegen en zei heel netjes goedenavond. Toen liep ik tegen een deur.|Vandaag zei de egel als eerste goedemorgen. Ik had de gieter bij me. Gewoonte.';

  @override
  String get situationOpen => 'Er is thuis iets kleins gebeurd';

  @override
  String get situationClose => 'Dank je dat je het vertelde';

  @override
  String get journeyAbilities =>
      'Vertelt je over de reisjes|Vindt af en toe dingen van ver, ook zonder eten|Vertelt langere verhalen|Brengt soms twee dingen mee';

  @override
  String journeyNextAbility(String stage, String ability) {
    return 'Hierna ($stage): $ability';
  }

  @override
  String get tasteNames =>
      'bessen|warm brood|noedelsoep|honing|augurken|wortels|stille vijvers|hoge heuvels|oude bibliotheken|drukke markten|diepe bossen|de kust|zachte regen|verse sneeuw|ochtendmist|harde wind|warme zon|onweer';

  @override
  String get tasteTitle => 'Wel en niet lekker';

  @override
  String tasteLikes(String things) {
    return 'Houdt van: $things';
  }

  @override
  String tasteDislikes(String things) {
    return 'Niet zo dol op: $things';
  }

  @override
  String tasteMore(String name) {
    return 'Reis na reis leer je $name beter kennen.';
  }

  @override
  String get petSectionRoom => 'Kamer';

  @override
  String get restTitle => 'Een paar dagen vrij';

  @override
  String restBody(String name) {
    return 'Je reeks blijft zoals hij is en $name rust thuis uit.';
  }

  @override
  String restLine(String name) {
    return '$name rust thuis uit. Neem rustig de tijd.';
  }

  @override
  String get restEnd => 'Ik ben er weer';

  @override
  String get seasonTitle => 'Seizoensversiering';

  @override
  String get seasonBody =>
      'Een klein accent in het tafereel, elke maand anders.';

  @override
  String get seasonLocked => 'Onderdeel van Pro.';

  @override
  String voiceSpeaking(String name) {
    return '$name is aan het praten. Tik om te onderbreken';
  }

  @override
  String get voiceInterrupt => 'Onderbreken en praten';

  @override
  String get alarmStopped => 'De wekker is uit.';

  @override
  String get blockBreak => 'Blokkeren even uitzetten';

  @override
  String get blockBreakPick => 'Tot…';

  @override
  String blockBreakOn(String time) {
    return 'Blokkeren staat uit tot $time';
  }

  @override
  String get blockBreakEnd => 'Weer blokkeren';

  @override
  String blockBreakLog(String time) {
    return 'Blokkeren uit: $time';
  }

  @override
  String get blockBreakEndLog => 'Blokkeren weer aan';

  @override
  String get creditsTitle => 'Credits vandaag';

  @override
  String creditsLeft(int count) {
    return 'Credits over vandaag: $count';
  }

  @override
  String get creditsUse => 'Een chatbericht kost 1 tot 5 credits.';

  @override
  String creditsRefill(String time) {
    return 'Om $time zijn ze weer aangevuld.';
  }

  @override
  String creditsPro(int count) {
    return 'Met Pro zijn het er $count per dag.';
  }

  @override
  String get quickAddedSpending => 'Toegevoegd aan je uitgaven';

  @override
  String get quickAddedTodo => 'Toegevoegd aan je taken';

  @override
  String get quickFailed => 'Niet toegevoegd';

  @override
  String quickFailedBody(String text) {
    return '“$text” was niet te lezen. Open de app om het na te kijken.';
  }

  @override
  String get quickNotYet => 'Nog niet toegevoegd';

  @override
  String get quickNotYetBody =>
      'Je regel is bewaard. Open de app om hem toe te voegen.';

  @override
  String get quickResultChannel => 'Resultaat van snelle notitie';

  @override
  String get emergencyOutTitle => 'Geen noodpassen meer vandaag';

  @override
  String get emergencyOutBody =>
      'Om middernacht krijg je nieuwe. Heb je je apps vandaag echt nodig, dan kun je het blokkeren even uitzetten.';

  @override
  String get emergencyHowTo => 'Zo zet je blokkeren uit';

  @override
  String get emergencyLast => 'Dit is je laatste voor vandaag.';

  @override
  String breakGuideChoose(String card) {
    return 'Kies bij “$card” hoelang.';
  }

  @override
  String get breakGuideEnds =>
      'Als de tijd om is, gaat blokkeren vanzelf weer aan.';

  @override
  String get breakGuideOpen => 'Breng me erheen';

  @override
  String levelBreakWait(String time) {
    return 'Wachten voor je blokkeren uitzet: $time';
  }

  @override
  String get levelForGentle => 'Een zacht duwtje, fijn om mee te beginnen';

  @override
  String get levelForBalanced => 'Genoeg pauze voor de meeste dagen';

  @override
  String get levelForStrict => 'Voor als je apps opent zonder na te denken';

  @override
  String get levelForLocked => 'Voor examens, deadlines en echte pauzes';

  @override
  String get breakAskTitle => 'Blokkeren uitzetten?';

  @override
  String get breakAskBody =>
      'Haal eerst even adem. Daarna kun je op de knop drukken; laat dit scherm open.';

  @override
  String get breakAskConfirm => 'Uitzetten';

  @override
  String get petTabGarden => 'Tuin';

  @override
  String get petTabCloset => 'Kledingkast';

  @override
  String petAbout(String name) {
    return 'Meer over $name';
  }

  @override
  String get storyNew => 'Nieuw in de tuin';

  @override
  String storyBlooms(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bloemen zijn uitgekomen',
      one: '1 bloem is uitgekomen',
    );
    return '$_temp0';
  }

  @override
  String storyNext(int count, String what) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nog $count bloemen',
      one: 'Nog 1 bloem',
    );
    return '$_temp0: $what';
  }

  @override
  String get storyBareTitle => 'Een leeg stuk land';

  @override
  String storyBareText(String name) {
    return '$name is net aangekomen. Elke dag die bloeit plant hier een bloem, voorgoed.';
  }

  @override
  String get storyFirstTitle => 'De eerste bloem';

  @override
  String storyFirstText(String name) {
    return 'Hij staat helemaal alleen, en $name kijkt er elke ochtend naar.';
  }

  @override
  String get storyButterflyTitle => 'Vlinders weten de weg';

  @override
  String storyButterflyText(String name) {
    return 'Ze zagen de bloemen van ver. $name probeert ze te tellen.';
  }

  @override
  String get storyFenceTitle => 'Een klein hek';

  @override
  String storyFenceText(String name) {
    return '$name heeft het gemaakt, zodat niemand op de bloemen trapt.';
  }

  @override
  String get storyLanternTitle => 'Een lantaarn langs het pad';

  @override
  String storyLanternText(String name) {
    return '\'s Nachts heeft de tuin nu zijn eigen licht. $name vindt altijd de weg naar huis.';
  }

  @override
  String get storyTreeTitle => 'De bloesemboom';

  @override
  String storyTreeText(String name) {
    return 'Wat $name op de eerste dag plantte, is nu de hoogste boom hier. Deze tuin heb jij gemaakt.';
  }

  @override
  String get billWeekly => 'Per week';

  @override
  String get billMonthly => 'Per maand';

  @override
  String get billYearly => 'Per jaar';

  @override
  String get billRepeat => 'Herhalen';

  @override
  String billPay(String name) {
    return '$name betalen';
  }

  @override
  String get billDeleteOne => 'Alleen deze';

  @override
  String get billStop => 'Niet meer herhalen';

  @override
  String get billStopHint =>
      'Alle komende betalingen en hun taken verdwijnen ook';

  @override
  String billStopped(String name) {
    return '$name herhaalt niet meer';
  }

  @override
  String get muteTitle => 'Hun meldingen dempen';

  @override
  String get muteBody =>
      'Socius kijkt alleen van welke app een melding komt, nooit wat erin staat.';

  @override
  String get widgetGuardSpent => 'Besteed';

  @override
  String get noticesReadAll => 'Alles als gelezen markeren';

  @override
  String headsUpOne(String title, String time) {
    return '“$title” is om $time. Ik ben er als je me nodig hebt.';
  }

  @override
  String headsUpTwo(String title, String time) {
    return 'Even een seintje: “$title” om $time. Je hebt nog tijd.';
  }

  @override
  String headsUpThree(String title, String time) {
    return '“$title” om $time. Zullen we ons klaarmaken?';
  }

  @override
  String get settingsHeadsUp => 'Een berichtje vooraf';

  @override
  String get settingsHeadsUpHint =>
      'Je maatje schrijft 15 minuten voor een taak en een uur voor een afspraak.';

  @override
  String aiOnNote(String name) {
    return '$name antwoordt met Claude, een AI van Anthropic. Als je doorgaat, ga je ermee akkoord dat je berichten en foto’s van bonnen daarheen gaan, met de taken, uitgaven, agenda en herinneringen die nodig zijn. Je kunt dit uitzetten in Instellingen.';
  }

  @override
  String aiConsentTitle(String name) {
    return 'Mag $name je berichten lezen?';
  }

  @override
  String aiConsentBody(String name) {
    return 'Om te antwoorden gebruikt $name Claude, een AI van Anthropic. Je berichten en foto’s van bonnen gaan daarheen, met wat nodig is om te antwoorden: taken, uitgaven, agenda en wat $name moet onthouden. Je kunt dit uitzetten in Instellingen.';
  }

  @override
  String get aiConsentAllow => 'Toestaan';

  @override
  String get settingsAiUse => 'AI-antwoorden';

  @override
  String get settingsAiUseHint =>
      'Berichten die ik zelf niet kan lezen gaan naar Claude van Anthropic, met wat nodig is om te antwoorden. Regels met @ nooit. Uitgezet werkt de app gewoon door.';

  @override
  String get billOnce => 'Eén keer';

  @override
  String billStarts(String date) {
    return 'Vanaf $date';
  }

  @override
  String billNext(String date) {
    return 'Volgende betaling: $date';
  }

  @override
  String get howBlooms =>
      'Maak op één dag vier goede keuzes en de plant van die dag bloeit. Elke dag geeft hooguit één bloem.';

  @override
  String get treatsHowTitle => 'Zo krijg je snoepjes';

  @override
  String get goodItem => 'Rond iets op je lijst af';

  @override
  String get goodWalk => 'Ga weg bij een gepauzeerde app';

  @override
  String get goodFocus => 'Rond een focussessie af';

  @override
  String get growToday => 'De plant van vandaag';

  @override
  String growLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nog $count goede keuzes en hij bloeit.',
      one: 'Nog één goede keuze en hij bloeit.',
    );
    return '$_temp0';
  }

  @override
  String get growDone =>
      'Hij bloeit. Morgen is er een nieuw zaadje en een nieuwe bloem.';

  @override
  String get growHow =>
      'Elk hiervan is één stap. Een dag geeft hooguit één bloem, dus meer dagen betekent meer bloemen.';

  @override
  String get flowerUnknownTitle => 'Een bloem die je nog niet kent';

  @override
  String get flowerUnknownBody =>
      'Het zaadje van elke dag verbergt één soort bloem. Laat het bloeien en je ziet welke. Sommige zijn zeldzamer.';

  @override
  String get obPermTitle => 'Wat je maatje nodig heeft';

  @override
  String get obPermBody =>
      'Je kunt dit later altijd aanpassen in de instellingen van je telefoon.';

  @override
  String get permNotifyTitle => 'Herinneringen en wekkers';

  @override
  String get permNotifyBody =>
      'Zonder meldingen kan je telefoon je nergens aan herinneren. Je krijgt alleen wat je zelf instelt.';

  @override
  String get permNotifyOff =>
      'Meldingen staan uit. Je kunt ze aanzetten in de instellingen van je telefoon.';

  @override
  String get permAllow => 'Toestaan';

  @override
  String get permGranted => 'Toegestaan';

  @override
  String get cutbackTitle => 'Elke week een beetje minder';

  @override
  String get cutbackIntro =>
      'Kies waar je wilt uitkomen. Het doel gaat elke week een stapje omlaag, en je maatje blijft daarna opletten. Het is een plan voor een gewoonte, geen medische behandeling.';

  @override
  String get cutbackStart => 'Vandaag beginnen';

  @override
  String get cutbackNeedApps =>
      'Kies eerst de apps die je minder wilt gebruiken.';

  @override
  String get cutbackRule =>
      'Een paar moeilijke dagen? Het doel wacht of gaat een stapje terug. Je begint nooit opnieuw.';

  @override
  String get cutbackStop => 'Plan stoppen';

  @override
  String get cutbackStopBody =>
      'Je voortgang in dit plan wordt gewist. De apps blijven gepauzeerd zoals nu.';

  @override
  String get missionToday => 'Missie van vandaag';

  @override
  String missionWithin(String goal) {
    return 'Hooguit $goal in de gekozen apps';
  }

  @override
  String missionLeft(String left) {
    return 'Nog $left vandaag';
  }

  @override
  String get missionOver =>
      'Het doel van vandaag is voorbij. Dat gebeurt. Morgen is er een nieuwe missie.';

  @override
  String get missionDone => 'Klaar voor vandaag';

  @override
  String missionDaysDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count missies gedaan',
      one: '1 missie gedaan',
    );
    return '$_temp0';
  }

  @override
  String get missionHow =>
      'Eén missie per dag. In de loop van de weken wordt die iets moeilijker. De dagen hoeven niet op elkaar te volgen.';

  @override
  String get giftNext => 'Volgende cadeau';

  @override
  String giftAfter(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Komt na $count missies',
      one: 'Komt na 1 missie',
    );
    return '$_temp0';
  }

  @override
  String get rewardMissionDone => 'Missie geslaagd';

  @override
  String cutbackUsual(String time) {
    return 'De laatste 7 dagen gebruikte je deze apps ongeveer $time per dag.';
  }

  @override
  String get cutbackGuess =>
      'Hoe lang gebruik je deze apps ongeveer op een gewone dag?';

  @override
  String get cutbackGuessNote =>
      'Ruw geschat is genoeg. Was het te laag, dan wordt het na drie dagen rechtgezet.';

  @override
  String get cutbackTarget => 'Waar je wilt uitkomen';

  @override
  String cutbackPerDay(String time) {
    return '$time per dag';
  }

  @override
  String cutbackWeeks(int count, String goal) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Doel van vandaag: $goal. Ongeveer $count weken tot je er bent.',
      one: 'Doel van vandaag: $goal. Ongeveer 1 week tot je er bent.',
    );
    return '$_temp0';
  }

  @override
  String cutbackFromTo(String from, String to) {
    return 'Van $from naar $to per dag';
  }

  @override
  String cutbackWeek(int week) {
    return 'Week $week';
  }

  @override
  String get cutbackThen =>
      'Daarna houd je het daar. Kruipt het weer omhoog, dan gaat het doel een stapje terug en daalt het opnieuw met je mee.';

  @override
  String get cutbackDown =>
      'Vorige week ging goed, dus het doel is een stapje lager.';

  @override
  String get cutbackStay =>
      'Vorige week was wisselend, dus het doel blijft gelijk.';

  @override
  String get cutbackUp =>
      'Vorige week was zwaar, dus het doel ging een stapje terug. Er is niets verloren.';

  @override
  String get cutbackThere => 'Je bent er. Nu gaat het om volhouden.';

  @override
  String cutbackKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Al $count weken volgehouden. Je maatje blijft meekijken.',
      one: 'Al 1 week volgehouden. Je maatje blijft meekijken.',
    );
    return '$_temp0';
  }

  @override
  String get cutbackChange => 'Doel wijzigen';

  @override
  String get cutbackRough =>
      'De iPhone zegt alleen ongeveer hoe lang apps gebruikt zijn; de minuten zijn bij benadering.';

  @override
  String get commandSpendExample => '3 euro koffie';

  @override
  String get commandTodoExample => 'mama bellen morgen 9 uur';

  @override
  String get commandHabitExample => 'lezen elke dag om 21 uur';

  @override
  String get commandEventExample => 'verjaardag mama 12 mei';

  @override
  String get commandNoteExample => 'cadeau-idee: blauwe sjaal';

  @override
  String get chatHelpIntro =>
      'Begin met een teken en ik noteer het meteen, zonder AI:';

  @override
  String chatHelpOwn(String words) {
    return '$words werkt ook.';
  }

  @override
  String chatNeedAmount(String example) {
    return 'Hoeveel was het? Zo: $example';
  }

  @override
  String chatNeedDay(String example) {
    return 'Op welke dag? Zo: $example';
  }

  @override
  String chatNeedWords(String example) {
    return 'Schrijf het achter het teken: $example';
  }

  @override
  String chatUnread(String text) {
    return '‘$text’ kon ik niet lezen.';
  }

  @override
  String get quickAddedNote => 'Toegevoegd aan je notities';

  @override
  String get quickEveryDay => 'elke dag';

  @override
  String get chatHintSigns => 'Koffie 3 euro, of typ @';

  @override
  String get chatSigns => 'Wat ik kan noteren';
}
