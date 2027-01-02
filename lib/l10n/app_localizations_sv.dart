// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Swedish (`sv`).
class AppLocalizationsSv extends AppLocalizations {
  AppLocalizationsSv([String locale = 'sv']) : super(locale);

  @override
  String get appTitle => 'Socius';

  @override
  String get todaySectionTitle => 'Idag';

  @override
  String todayProgress(int done, int total) {
    return '$done av $total klara';
  }

  @override
  String get emptyTodayTitle => 'Inget planerat än';

  @override
  String get emptyTodayBody =>
      'Lägg till en liten sak du hellre gör än scrollar.';

  @override
  String get addItem => 'Lägg till';

  @override
  String get addItemHint => 'Vad vill du göra?';

  @override
  String get kindTodo => 'Uppgift';

  @override
  String get kindHabit => 'Vana';

  @override
  String get habitRepeatsDaily => 'Varje dag';

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagar i rad',
      one: '1 dag i rad',
    );
    return '$_temp0';
  }

  @override
  String get delete => 'Ta bort';

  @override
  String get itemDeleted => 'Borttagen';

  @override
  String get loadError => 'Något gick fel. Försök igen.';

  @override
  String get retry => 'Försök igen';

  @override
  String get moodSleepy => 'Ska vi planera något litet för idag?';

  @override
  String get moodWaiting => 'Jag är här. Vilken tar vi först?';

  @override
  String get moodHappy => 'Snyggt. Du är igång.';

  @override
  String get moodProud => 'Allt klart. Du ställde upp idag.';

  @override
  String get settingsTitle => 'Inställningar';

  @override
  String get language => 'Språk';

  @override
  String get languageSystem => 'Systemets språk';

  @override
  String get settingsApps => 'Appar att dra ner på';

  @override
  String get settingsCompanionName => 'Kompisens namn';

  @override
  String get save => 'Spara';

  @override
  String get next => 'Nästa';

  @override
  String get notNow => 'Inte nu';

  @override
  String get getStarted => 'Kom igång';

  @override
  String get notesTitle => 'Anteckningar';

  @override
  String get notesHint => 'Skriv en snabb anteckning…';

  @override
  String get notesEmptyTitle => 'Inga anteckningar än';

  @override
  String get notesEmptyBody =>
      'Skriv ner en tanke så slutar den snurra i huvudet.';

  @override
  String get summaryTitle => 'Din dag';

  @override
  String get summaryResistedLabel => 'Gånger du lät bli att scrolla';

  @override
  String get summaryContinuedLabel => 'Gånger du scrollade ändå';

  @override
  String get reminderAdd => 'Lägg till påminnelse';

  @override
  String reminderAt(String time) {
    return 'Påminnelse kl. $time';
  }

  @override
  String get reminderRemove => 'Ta bort påminnelse';

  @override
  String get reminderBody => 'Ska vi göra det nu?';

  @override
  String get reminderChannelName => 'Påminnelser';

  @override
  String get onboardingWelcomeTitle => 'Möt din kompis';

  @override
  String get onboardingWelcomeBody =>
      'Den håller dig sällskap medan du scrollar mindre och gör mer av det som är viktigt för dig.';

  @override
  String get onboardingNameLabel => 'Ge den ett namn';

  @override
  String get appsTitle => 'Vilka appar vill du använda mindre?';

  @override
  String get appsBody => 'Din kompis kliver in när du öppnar dem.';

  @override
  String get appsNoneInstalled =>
      'Ingen av apparna som stöds finns på den här telefonen.';

  @override
  String get blockerUnsupported =>
      'Att kliva in före appar går inte på den här enheten än.';

  @override
  String get permissionTitle => 'Låt din kompis kliva in';

  @override
  String get permissionBody =>
      'För att märka när du öppnar de apparna behöver Socius två behörigheter: åtkomst till användningsdata, för att veta vilken app som öppnades, och visning över andra appar, för att visa pausskärmen. Den läser aldrig det som finns på skärmen, och inget lämnar telefonen.';

  @override
  String get permissionSteps =>
      'Tryck på knappen, leta upp Socius och slå på. Kom tillbaka och tryck en gång till för den andra behörigheten.';

  @override
  String get permissionOpenSettings => 'Öppna inställningar';

  @override
  String get permissionMissing =>
      'Behörigheten är av, så din kompis kan inte kliva in än.';

  @override
  String interceptTitle(String app) {
    return 'Innan du öppnar $app…';
  }

  @override
  String get interceptSuggest => 'Vad sägs om något av det här istället?';

  @override
  String get interceptNoSuggestions =>
      'Ta ett andetag. Vill du verkligen scrolla just nu?';

  @override
  String get interceptLeave => 'Jag hoppar över';

  @override
  String interceptContinue(String app, int minutes) {
    return 'Öppna $app i $minutes min';
  }

  @override
  String interceptWait(int seconds) {
    return 'Vänta $seconds s';
  }

  @override
  String get gardenTitle => 'Din trädgård';

  @override
  String gardenBloomDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagar i blom',
      one: '1 dag i blom',
      zero: 'Inga blommor än',
    );
    return '$_temp0';
  }

  @override
  String get flowerDaisy => 'Prästkrage';

  @override
  String get flowerCosmos => 'Rosenskära';

  @override
  String get flowerTulip => 'Tulpan';

  @override
  String get flowerForgetMeNot => 'Förgätmigej';

  @override
  String get flowerSunflower => 'Solros';

  @override
  String get flowerMoonflower => 'Månblomma';

  @override
  String seedStepsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count steg till så blommar den',
      one: '1 steg till så blommar den',
    );
    return '$_temp0';
  }

  @override
  String get seedBloomed => 'Blommar idag';

  @override
  String get collectionTitle => 'Samling';

  @override
  String collectionCount(int found, int total) {
    return '$found av $total';
  }

  @override
  String get greetingMorning => 'God morgon';

  @override
  String get greetingDay => 'God eftermiddag';

  @override
  String get greetingEvening => 'God kväll';

  @override
  String get composerHint => 'Ny uppgift eller vana…';

  @override
  String get editItem => 'Redigera';

  @override
  String get saveItem => 'Spara';

  @override
  String get iconLabel => 'Ikon';

  @override
  String get ideasLabel => 'Snabba idéer';

  @override
  String get presetWater => 'Drick vatten';

  @override
  String get presetRead => 'Läs i 10 minuter';

  @override
  String get presetWalk => 'Ta en promenad';

  @override
  String get presetCalm => 'Andas i 5 minuter';

  @override
  String get presetSleep => 'I säng före 23';

  @override
  String get presetPhone => '30 minuter utan mobilen';

  @override
  String get appsChoose => 'Välj appar';

  @override
  String appsChosenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count appar eller grupper valda',
      one: '1 app eller grupp vald',
      zero: 'Inget valt än',
    );
    return '$_temp0';
  }

  @override
  String get appsSystemPickerBody =>
      'Din iPhone ber om åtkomst till Skärmtid och visar sedan sin egen lista. Socius får bara veta hur många du valde, aldrig vilka.';

  @override
  String get screenTimeDenied =>
      'Åtkomsten till Skärmtid är av, så din kompis kan inte kliva in än. Tryck på Välj appar igen för att tillåta.';

  @override
  String get interceptTitleGeneric => 'Innan du scrollar…';

  @override
  String interceptPassGranted(int minutes) {
    return 'Den är öppen i $minutes min. Byt tillbaka till den när du vill.';
  }

  @override
  String get shieldSeeList => 'Se min lista';

  @override
  String get shieldOpenAnyway => 'Öppna ändå';

  @override
  String shieldWaitHint(String seconds, String minutes) {
    return 'Ta ett andetag. Tryck igen om $seconds s för att öppna i $minutes min.';
  }

  @override
  String get shieldNudgeTitle => 'Din lista väntar';

  @override
  String get shieldNudgeBody => 'Snyggt. Tryck för att välja något från idag.';

  @override
  String chatOpen(String name) {
    return 'Chatta med $name';
  }

  @override
  String get chatBack => 'Tillbaka till idag';

  @override
  String get chatSend => 'Skicka';

  @override
  String get chatClear => 'Rensa chatten';

  @override
  String chatEmptyTitle(String name) {
    return 'Hej, jag heter $name';
  }

  @override
  String get chatEmptyBody =>
      'Säg vad jag ska anteckna. Tryck på en rad för att börja:';

  @override
  String get chatStarterPlan => 'Planera min dag';

  @override
  String get chatStarterUrge => 'Jag vill bara scrolla';

  @override
  String get chatStarterCheer => 'Hur går det för mig?';

  @override
  String chatThinking(String name) {
    return '$name tänker';
  }

  @override
  String get chatErrorNetwork =>
      'Jag kunde inte svara just nu. Kolla uppkopplingen och försök igen.';

  @override
  String get chatErrorKey =>
      'AI-servern sa nej. Kolla serveradressen i Inställningar.';

  @override
  String get chatOfflineReply =>
      'Det där förstod jag inte. Skriv @ för att se vad jag kan anteckna, eller lägg det på din lista:';

  @override
  String get chatOfferAdd => 'Lägg till som uppgift';

  @override
  String chatActionAdded(String title) {
    return 'Tillagd: $title';
  }

  @override
  String chatActionDone(String title) {
    return 'Klar: $title';
  }

  @override
  String chatActionNote(String title) {
    return 'Anteckning sparad: $title';
  }

  @override
  String get chatPlanEmpty =>
      'Din lista är tom. Berätta en liten sak du hellre gör än scrollar, så lägger jag till den.';

  @override
  String get chatPlanIntro => 'Det här är kvar idag:';

  @override
  String chatPlanFirst(String title) {
    return 'Börja med ”$title”. Bara de första två minuterna.';
  }

  @override
  String get chatUrgeIntro =>
      'Det suget går över på några minuter. Andas ut långsamt, en gång.';

  @override
  String chatUrgeTask(String title) {
    return 'Ge sedan ”$title” två minuter istället.';
  }

  @override
  String chatCheerLevel(int level, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'med en svit på $days dagar',
      one: 'med en svit på 1 dag',
      zero: 'och idag kan en ny svit börja',
    );
    return 'Du är på nivå $level, $_temp0.';
  }

  @override
  String levelShort(int level) {
    return 'Nv $level';
  }

  @override
  String get levelRankSeed => 'Frö';

  @override
  String get levelRankSprout => 'Grodd';

  @override
  String get levelRankBud => 'Knopp';

  @override
  String get levelRankGardener => 'Trädgårdsmästare';

  @override
  String get levelRankKeeper => 'Skogsvaktare';

  @override
  String xpGain(int xp) {
    return '+$xp XP';
  }

  @override
  String levelUp(int level) {
    return 'Nivå $level!';
  }

  @override
  String get settingsAiTitle => 'AI-kompis';

  @override
  String get settingsAiHelp =>
      'Din data stannar på enheten. För att få svar skickas dina meddelanden och det kompisen behöver veta till den här servern.';

  @override
  String petOpen(String name) {
    return 'Hemma hos $name';
  }

  @override
  String get petFeed => 'Mata';

  @override
  String petTreats(int count) {
    return 'Godis: $count';
  }

  @override
  String get petSectionCharacter => 'Figur';

  @override
  String get petSectionOutfit => 'Kläder';

  @override
  String get petSectionHome => 'Hem';

  @override
  String get petNone => 'Inget';

  @override
  String get petKindPebble => 'Sten';

  @override
  String get petKindCat => 'Katt';

  @override
  String get petKindBunny => 'Kanin';

  @override
  String get petKindBear => 'Björn';

  @override
  String get petKindChick => 'Kyckling';

  @override
  String get accScarf => 'Halsduk';

  @override
  String get accBowTie => 'Fluga';

  @override
  String get accGlasses => 'Glasögon';

  @override
  String get accRibbon => 'Rosett';

  @override
  String get accCrown => 'Krona';

  @override
  String get accPartyHat => 'Partyhatt';

  @override
  String get homeTent => 'Tält';

  @override
  String get homeMushroom => 'Svamphus';

  @override
  String get homeCabin => 'Stuga';

  @override
  String missionItemsDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Gör klart $count saker',
      one: 'Gör klart en sak',
    );
    return '$_temp0';
  }

  @override
  String rewardTreats(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count godisbitar',
      one: '1 godisbit',
    );
    return '$_temp0';
  }

  @override
  String interceptAttempt(int count) {
    return 'Försök $count idag';
  }

  @override
  String interceptLate(String name) {
    return 'Det är sent. $name ska sova, och det kan du också.';
  }

  @override
  String get breatheIn => 'Andas in';

  @override
  String get breatheOut => 'Andas ut';

  @override
  String petSleeping(String name) {
    return '$name sover. Vi ses imorgon.';
  }

  @override
  String get appsSearch => 'Sök appar';

  @override
  String get appsSectionTempting => 'Lätt att fastna i';

  @override
  String get appsSectionAll => 'Alla andra appar';

  @override
  String appsGuarding(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vaktar $count appar',
      one: 'Vaktar 1 app',
    );
    return '$_temp0';
  }

  @override
  String get appsNoMatch => 'Ingen app med det namnet.';

  @override
  String widgetOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count saker kvar',
      one: '1 sak kvar',
    );
    return '$_temp0';
  }

  @override
  String get widgetAllDone => 'Allt klart för idag';

  @override
  String get widgetEmpty => 'Inget planerat än';

  @override
  String get widgetAddHint => 'Tryck för att lägga till något litet.';

  @override
  String get widgetRest => 'Dags att vila. Mobilen kan vänta.';

  @override
  String widgetWalked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Gick därifrån $count gånger idag',
      one: 'Gick därifrån en gång idag',
    );
    return '$_temp0';
  }

  @override
  String passTitle(String name) {
    return '$name håller koll på tiden';
  }

  @override
  String passBody(String name) {
    return 'När tiden är slut kommer $name tillbaka.';
  }

  @override
  String get passChannel => 'Nedräkning efter att ha öppnat ändå';

  @override
  String get petKindPuppy => 'Valp';

  @override
  String get petKindFox => 'Räv';

  @override
  String get petKindPenguin => 'Pingvin';

  @override
  String get petKindAxolotl => 'Axolotl';

  @override
  String get petKindCloud => 'Moln';

  @override
  String get petKindGhost => 'Spöke';

  @override
  String get petKindDrop => 'Droppe';

  @override
  String get obEggTitle => 'Välj ett ägg';

  @override
  String get obEggBody =>
      'Varje ägg kläcks till en ny vän. Du kan byta när som helst.';

  @override
  String get obEggCta => 'Kläck det';

  @override
  String get obHatchTap => 'Tryck på ägget';

  @override
  String obHatched(String kind) {
    return '$kind har kläckts!';
  }

  @override
  String get obFocusAsk => 'Vad vill du få mer tid till?';

  @override
  String get obFocusBody => 'Välj så många du vill.';

  @override
  String get obAreaSleep => 'Sova gott';

  @override
  String get obAreaMove => 'Röra på mig';

  @override
  String get obAreaLearn => 'Läsa och lära';

  @override
  String get obAreaFocus => 'Fokuserat jobb';

  @override
  String get obAreaPeople => 'Mina nära';

  @override
  String get obAreaRest => 'Vila och lugn';

  @override
  String get obPlanTitle => 'En liten plan att börja med';

  @override
  String get obPlanBody =>
      'Liten med flit. Bocka ur det du inte vill ha, du kan ändra när som helst.';

  @override
  String get obHabitWater => 'Drick ett glas vatten';

  @override
  String get obHabitSleep => 'Lägg undan mobilen före läggdags';

  @override
  String get obHabitMove => 'Promenera i 10 minuter';

  @override
  String get obHabitLearn => 'Läs 10 sidor';

  @override
  String get obHabitFocus => '25 minuters fokuserat jobb';

  @override
  String get obHabitPeople => 'Skriv till någon jag tycker om';

  @override
  String get obHabitRest => 'Andas långsamt en minut';

  @override
  String obReadyTitle(String name) {
    return '$name är redo';
  }

  @override
  String obReadyBody(String name) {
    return '$name skickar aldrig notiser för att locka tillbaka dig. Den dyker bara upp när du öppnar apparna du valt.';
  }

  @override
  String get settingsTheme => 'Utseende';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Ljust';

  @override
  String get themeDark => 'Mörkt';

  @override
  String get settingsCompanion => 'Kompisen';

  @override
  String get settingsChangeLook => 'Figur, kläder och hem';

  @override
  String get settingsAiServer => 'Serveradress';

  @override
  String memoriesTitle(String name) {
    return 'Det $name minns';
  }

  @override
  String get memoriesEmpty =>
      'Inget än. Det du delar i chatten syns här, och du kan ta bort vad du vill.';

  @override
  String chatActionExpense(String title) {
    return 'Utgift noterad: $title';
  }

  @override
  String chatActionUpdated(String title) {
    return 'Ändrad: $title';
  }

  @override
  String chatActionDeleted(String title) {
    return 'Borttagen: $title';
  }

  @override
  String chatActionRemembered(String title) {
    return 'Kommer ihåg: $title';
  }

  @override
  String chatActionForgot(String title) {
    return 'Glömt: $title';
  }

  @override
  String get spendingTitle => 'Utgifter';

  @override
  String get spendingToday => 'Spenderat idag';

  @override
  String get spendingHint => 'kaffe 45';

  @override
  String get spendingAdd => 'Notera utgift';

  @override
  String get spendingNeedAmount => 'Skriv vad det var och hur mycket';

  @override
  String get spendingEmptyTitle => 'Inget noterat den här månaden';

  @override
  String get spendingEmptyBody =>
      'Skriv vad du köpte och för hur mycket, på en rad.';

  @override
  String get catFood => 'Mat och dryck';

  @override
  String get catTransport => 'Transport';

  @override
  String get catShopping => 'Shopping';

  @override
  String get catBills => 'Räkningar';

  @override
  String get catFun => 'Nöje';

  @override
  String get catHealth => 'Hälsa';

  @override
  String get catOther => 'Övrigt';

  @override
  String get walletTitle => 'Plånbok';

  @override
  String get walletEmptyTitle => 'Plånboken är tom än';

  @override
  String get walletEmptyBody =>
      'Spara foton på legitimation, biljetter eller lappar här och hitta dem med namnet.';

  @override
  String get walletCamera => 'Ta foto';

  @override
  String get walletGallery => 'Välj foto';

  @override
  String get walletNameLabel => 'Namnge fotot';

  @override
  String get walletNameHint => 'ID-kort, framsida';

  @override
  String get walletSearch => 'Sök på namn';

  @override
  String get walletDeleteQuestion =>
      'Ta bort fotot från plånboken? Det går inte att få tillbaka.';

  @override
  String get walletPrivate =>
      'Fotona stannar i appen på den här telefonen. De skickas aldrig till AI:n.';

  @override
  String get sectionToday => 'Idag';

  @override
  String get tagTodo => 'Uppgift';

  @override
  String get voiceStart => 'Prata';

  @override
  String get voiceListening => 'Lyssnar…';

  @override
  String get voiceTapToSpeak => 'Tryck på mikrofonen och prata';

  @override
  String get voiceAutoSend => 'Skickas av sig självt när du slutat prata';

  @override
  String get voiceStop => 'Sluta lyssna';

  @override
  String get voiceUnavailable =>
      'Röstinmatning går inte. Kolla mikrofonbehörigheten.';

  @override
  String get settingsCurrency => 'Valuta';

  @override
  String get settingsCalendar => 'Kalender';

  @override
  String get settingsLunar => 'Visa måndatum';

  @override
  String lunarDate(int day, String month) {
    return '$day/$month mån.';
  }

  @override
  String lunarLeapMonth(int month) {
    return '$month (skott)';
  }

  @override
  String get expensePhotoAdd => 'Lägg till foto';

  @override
  String get expensePhotoRemove => 'Ta bort foto';

  @override
  String get expenseScan => 'Skanna kvitto';

  @override
  String get expenseScanning => 'Läser kvittot…';

  @override
  String get expenseScanFailed =>
      'Kunde inte läsa summan. Skriv in den istället.';

  @override
  String get expenseScanNoServer =>
      'Skanning kräver AI-kompisen. Anslut den i Inställningar.';

  @override
  String get expenseScanError => 'Kunde inte nå AI:n. Fotot är kvar.';

  @override
  String get spendingDayEmpty => 'inget spenderat';

  @override
  String get composerShortcuts => 'Genvägar';

  @override
  String get chatNewDay => 'Idag · en ny chatt börjar varje dag';

  @override
  String get voiceNoSpeech => 'Hörde inget. Försök igen.';

  @override
  String get voiceNoPermission =>
      'Mikrofonen är inte tillåten. Slå på den i telefonens inställningar.';

  @override
  String get voiceLanguage =>
      'Telefonen har ingen taligenkänning för det här språket än.';

  @override
  String get voiceNetwork => 'Taligenkänning kräver nätverk.';

  @override
  String get walletCardLocal => 'Bara på den här telefonen';

  @override
  String get settingsScene => 'Landskap';

  @override
  String get sceneAuto => 'Automatiskt';

  @override
  String get sceneHills => 'Gröna kullar';

  @override
  String get sceneRice => 'Risfält';

  @override
  String get sceneBeach => 'Strand';

  @override
  String get sceneMountains => 'Berg';

  @override
  String get sceneCity => 'Stad';

  @override
  String walletCardKeeper(String name) {
    return 'Vaktas av $name';
  }

  @override
  String walletCardCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count foton',
      one: '1 foto',
      zero: 'Inga foton än',
    );
    return '$_temp0';
  }

  @override
  String get summaryMinutesLabel => 'minuter öppet';

  @override
  String get alarmChip => 'Alarm';

  @override
  String get alarmBody => 'Ringer tills du gör det du valt nedan.';

  @override
  String get alarmChannelName => 'Alarm';

  @override
  String get alarmDone => 'Du är vaken. Bra jobbat!';

  @override
  String get alarmContinue => 'Börja dagen';

  @override
  String get alarmWrong => 'Inte den. Försök igen.';

  @override
  String get repeatEveryDay => 'Varje dag';

  @override
  String get repeatRestDays => 'Tryck på ett datum för att vila då';

  @override
  String get focusTitle => 'Fokus';

  @override
  String get focusStart => 'Starta';

  @override
  String get focusStop => 'Stoppa';

  @override
  String get focusStopQuestion => 'Stoppa passet?';

  @override
  String get focusAgain => 'En till';

  @override
  String get focusLeftTitle => 'Passet avbröts i förtid';

  @override
  String get focusPrinciple =>
      'Går du till en annan app i mer än 15 sekunder avslutas passet. Att låsa mobilen går bra. Pausade appar är stängda tills tiden är slut.';

  @override
  String interceptWaitClock(String time) {
    return 'Vänta $time';
  }

  @override
  String interceptMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String alarmHint(int count) {
    return '$count rätta svar stoppar ringningen';
  }

  @override
  String repeatRestCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vilodagar',
      one: '1 vilodag',
    );
    return '$_temp0';
  }

  @override
  String focusMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String focusDoneTitle(int minutes) {
    return '$minutes minuters fokus, klart';
  }

  @override
  String focusToday(int sessions, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      sessions,
      locale: localeName,
      other: '$sessions pass',
      one: '1 pass',
    );
    return 'Idag: $_temp0 · $minutes min';
  }

  @override
  String get awakeTitle => 'Är du uppe?';

  @override
  String get awakeBody =>
      'Tryck för att svara ja. Annars ringer alarmet en gång till om 2 minuter.';

  @override
  String get awakeAction => 'Jag är uppe';

  @override
  String get alarmTest => 'Testa';

  @override
  String get alarmTestBanner => 'Bara ett test · inget ringer';

  @override
  String get alarmEmergency => 'Nödfall: håll in i 5 sekunder';

  @override
  String get alarmAskLater =>
      'Om 5 minuter frågar jag om du verkligen är uppe.';

  @override
  String get settingsLimits => 'Gränser och alarm';

  @override
  String get settingsOpenLimit => 'Gånger per dag pausade appar får öppnas';

  @override
  String get settingsOpenLimitOff => 'Ingen gräns';

  @override
  String get settingsAskAwake => 'Fråga igen efter alarm';

  @override
  String get settingsAskAwakeHint =>
      'Efter 5 minuter: \"Är du uppe?\" Utan svar ringer alarmet en gång till.';

  @override
  String interceptTimeUp(int minutes) {
    return 'Dina $minutes minuter är slut';
  }

  @override
  String interceptLimitReached(int count) {
    return 'Öppnad $count gånger idag, vilket är din gräns. Vi ses imorgon.';
  }

  @override
  String get interceptFocusing => 'Fokuspass pågår';

  @override
  String get interceptFocusTitle => 'Appen öppnas när ditt pass är slut';

  @override
  String get interceptBackToFocus => 'Tillbaka till fokus';

  @override
  String get calendarTitle => 'Kalender';

  @override
  String get calendarAdd => 'Lägg till en dag att minnas';

  @override
  String get calendarUpcoming => 'På gång';

  @override
  String get calendarNothing =>
      'Inget här än. Tryck + för att lägga till en dag att minnas.';

  @override
  String get calendarNoJournal => 'Inget skrevs ner den här dagen.';

  @override
  String calendarSpent(String amount) {
    return 'Spenderat $amount';
  }

  @override
  String calendarFocus(int minutes) {
    return '$minutes min fokus';
  }

  @override
  String get eventTitleHint => 'Vad är det? Morfars minnesdag, en födelsedag…';

  @override
  String get eventSolar => 'Solkalender';

  @override
  String get eventLunar => 'Månkalender';

  @override
  String get eventDay => 'Dag';

  @override
  String get eventMonth => 'Månad';

  @override
  String get eventYearly => 'Varje år';

  @override
  String get eventRemind => 'Påminn mig';

  @override
  String get eventRemindOnDay => 'Samma dag';

  @override
  String eventRemindDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dagar före',
      one: '1 dag före',
    );
    return '$_temp0';
  }

  @override
  String get eventTime => 'Tid';

  @override
  String get eventToday => 'Idag';

  @override
  String get eventTomorrow => 'Imorgon';

  @override
  String eventInDays(int days) {
    return 'om $days dagar';
  }

  @override
  String chatActionEvent(String label) {
    return 'I kalendern: $label';
  }

  @override
  String interceptEmergency(int left) {
    String _temp0 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other: 'Nödfall · $left kvar idag',
      one: 'Nödfall · 1 kvar idag',
    );
    return '$_temp0';
  }

  @override
  String get interceptEmergencyTitle => 'Använda ett nödpass?';

  @override
  String interceptEmergencyBody(int minutes, int left) {
    return 'Nödpass kvar idag: $left. Öppnar direkt i $minutes minuter.';
  }

  @override
  String get interceptEmergencyConfirm => 'Öppna nu';

  @override
  String interceptOpenShort(int minutes) {
    return 'Öppna $minutes min';
  }

  @override
  String get interceptEmergencyAdvice =>
      'Är det verkligen bråttom? Det mesta kan vänta fem minuter.|Varje genväg gör nästa lättare. Försök att inte göra det till en vana.|Du satte den här pausen av en anledning. Hoppa inte över den om du inte måste.|Ditt morgondagsjag hade hellre sett att du väntade.|Den här dörren är för riktiga nödfall, inte för tristess.|Testa att vänta istället: det går fortare än det känns.';

  @override
  String get settingsStrictness => 'Hur strängt';

  @override
  String settingsStrictnessHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nödpass om dagen öppnar en pausad app direkt.',
      one: '1 nödpass om dagen öppnar en pausad app direkt.',
      zero: 'Inget nödpass: varje öppning får vänta.',
    );
    return '$_temp0';
  }

  @override
  String get strictnessGentle => 'Mild';

  @override
  String get strictnessBalanced => 'Lagom';

  @override
  String get strictnessStrict => 'Sträng';

  @override
  String get strictnessLocked => 'Låst';

  @override
  String get undo => 'Ångra';

  @override
  String deleteQuestion(String title) {
    return 'Ta bort ”$title”?';
  }

  @override
  String eventDeleted(String title) {
    return 'Tog bort ”$title”';
  }

  @override
  String get calendarAddToDay => 'Lägg till på dagen';

  @override
  String get calendarHoldHint => 'Håll in en dag för att lägga till något';

  @override
  String get eventTitleLabel => 'Namn';

  @override
  String get eventYear => 'År';

  @override
  String get eventAllDay => 'Hela dagen';

  @override
  String get eventOtherTime => 'Annan';

  @override
  String get eventPassed => 'Den dagen har redan varit';

  @override
  String get eventPresetMemorial => 'Minnesdag';

  @override
  String get eventPresetBirthday => 'Födelsedag';

  @override
  String get eventPresetAnniversary => 'Årsdag';

  @override
  String get eventPresetAppointment => 'Bokad tid';

  @override
  String get walletScreenTitle => 'Plånbok';

  @override
  String get walletMoneyTab => 'Pengar';

  @override
  String get walletPapersTab => 'Dokument';

  @override
  String get chatMenu => 'Chattmeny';

  @override
  String get chatHistory => 'Tidigare chattar';

  @override
  String get chatHistoryEmpty =>
      'Inga tidigare chattar än. Varje dags chatt sparas här från och med imorgon.';

  @override
  String get chatSettings => 'Inställningar';

  @override
  String get walletEditPhoto => 'Beskär och rotera';

  @override
  String get chatThinkingWords =>
      'Tänker|Funderar|Kokar ihop|Grubblar|Brygger|Rör om|Klurar|Gräver|Puttrar|Kopplar ihop';

  @override
  String get walletLocked => 'Dokumenten är låsta';

  @override
  String get walletUnlock => 'Lås upp';

  @override
  String get walletUnlockTitle => 'Lås upp dina dokument';

  @override
  String get voiceMute => 'Sluta läsa upp';

  @override
  String get voiceUnmute => 'Läs upp svaren';

  @override
  String get tourDay => 'Din dag';

  @override
  String get tourDayBody => 'Uppgifter och små vanor i en lista.';

  @override
  String get tourScroll => 'Scrolla mindre';

  @override
  String get tourScrollBody => 'En paus före apparna som äter upp din tid.';

  @override
  String get tourMoney => 'Pengar och datum';

  @override
  String get tourMoneyBody =>
      'Notera vad du köper. Missa aldrig en viktig dag.';

  @override
  String get tourChat => 'En rad räcker';

  @override
  String get tourChatBody =>
      'Skriv eller säg ”kaffe 40 kr” eller ”ring mamma kl 9”, så hamnar det rätt.';

  @override
  String obTrialTitle(int days) {
    return '$days dagar med allt öppet';
  }

  @override
  String get obTrialBody => 'Inget kort. Inget dras av sig självt.';

  @override
  String obTrialCta(int days) {
    return 'Starta mina $days gratisdagar';
  }

  @override
  String obTrialThen(String price) {
    return 'Sedan från $price i månaden. Se planer';
  }

  @override
  String get trialToday => 'Idag';

  @override
  String get trialTodayBody => 'Allt är öppet.';

  @override
  String trialDay(int day) {
    return 'Dag $day';
  }

  @override
  String get trialNoteBody => 'En diskret påminnelse i appen. Ingen notis.';

  @override
  String get trialEndBody => 'Välj en plan för att fortsätta, eller sluta här.';

  @override
  String get planTitle => 'Din plan';

  @override
  String get planPro => 'Socius Pro';

  @override
  String get planProBody => 'Tack. Allt är öppet.';

  @override
  String planTrialLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gratisdagar kvar',
      one: 'Sista gratisdagen',
      zero: 'Gratisdagarna är slut',
    );
    return '$_temp0';
  }

  @override
  String get planTrialBody =>
      'Allt är öppet fram till dess. Välj en plan när du vill.';

  @override
  String get planTrialOver => 'Dina gratisdagar är slut';

  @override
  String planTrialOverBody(String name) {
    return 'Allt du har sparat finns kvar att läsa. Välj en plan för att lägga till mer och ställa $name framför dina appar igen.';
  }

  @override
  String get planYearly => 'Årsvis';

  @override
  String get planMonthly => 'Månadsvis';

  @override
  String planPerYear(String price) {
    return '$price per år';
  }

  @override
  String planPerMonth(String price) {
    return '$price per månad';
  }

  @override
  String planSave(int percent) {
    return 'Spara $percent %';
  }

  @override
  String get planContinueYearly => 'Fortsätt med årsplan';

  @override
  String get planContinueMonthly => 'Fortsätt med månadsplan';

  @override
  String get planRenewNote =>
      'Förnyas tills du säger upp. Säg upp när du vill i butiken.';

  @override
  String get planRestore => 'Återställ köp';

  @override
  String get planRestoreNone => 'Inget köp hittades på det här kontot.';

  @override
  String get planStoreUnavailable => 'Butiken är inte tillgänglig just nu.';

  @override
  String get planFailed => 'Köpet gick inte igenom. Inget har dragits.';

  @override
  String get planSeePlans => 'Se planer';

  @override
  String get quickNoticeTitle => 'Snabb anteckning';

  @override
  String get quickNoticeBody =>
      'Skriv ”kaffe 40 kr” eller ”ring mamma imorgon kl 9”';

  @override
  String get quickNoticeAction => 'Skriv';

  @override
  String get quickNoticeHint => 'Utgift eller att göra';

  @override
  String get settingsQuickNotice => 'Snabb anteckning i aviseringar';

  @override
  String get settingsQuickNoticeHint =>
      'En tyst, fäst rad för att anteckna en utgift eller något att göra utan att öppna appen.';

  @override
  String get chatQuickNoted => 'Antecknat.';

  @override
  String get settingsGeneral => 'Allmänt';

  @override
  String get settingsLook => 'Utseende';

  @override
  String get itemDay => 'Dag';

  @override
  String get chatQuickKept =>
      'Jag kommer inte ut på nätet just nu. Jag har sparat det här och tittar på det så fort jag är tillbaka.';

  @override
  String levelOpens(int count) {
    return 'Öppningar per dag: $count';
  }

  @override
  String get levelOpensNone => 'Öppningar per dag: ingen gräns';

  @override
  String levelFirstWait(String time) {
    return 'Första väntan: $time';
  }

  @override
  String levelPasses(int count) {
    return 'Akuta öppningar per dag: $count';
  }

  @override
  String get levelWaitGrows => 'Varje öppning gör nästa väntan längre.';

  @override
  String dodgeRemoveWarning(String app) {
    return '$app är borta från listan. Läggs den tillbaka inom ett dygn dubblas dina väntetider.';
  }

  @override
  String dodgeCaught(String app, int factor) {
    return '$app är tillbaka på listan efter en paus. Väntetider ×$factor i 24 timmar.';
  }

  @override
  String interceptPenalty(int factor) {
    return 'Väntetider ×$factor just nu: en pausad app togs bort från listan och lades tillbaka.';
  }

  @override
  String get noticesTitle => 'Aviseringar';

  @override
  String get noticesEmpty => 'Inget nytt.';

  @override
  String get noticesClear => 'Rensa allt';

  @override
  String noticeDodgeTitle(int factor) {
    return 'Väntetider ×$factor';
  }

  @override
  String noticeDodgeBody(String app) {
    return '$app togs bort från listan och lades tillbaka. Väntetiderna är längre i 24 timmar.';
  }

  @override
  String get noticeQuickImportedTitle => 'Sparat från aviseringen';

  @override
  String get noticeQuickReviewedTitle => 'Offlinerader kontrollerade';

  @override
  String noticeLines(int count) {
    return 'Rader: $count';
  }

  @override
  String get appsHistory => 'Listans historik';

  @override
  String appsHistoryAdded(String app) {
    return '$app tillagd';
  }

  @override
  String appsHistoryRemoved(String app) {
    return '$app borttagen';
  }

  @override
  String appsHistoryCount(int count) {
    return 'Pausade objekt ändrade till $count';
  }

  @override
  String get itemLate => 'Försenad';

  @override
  String get todayDone => 'Klart';

  @override
  String get appsGuardingNone => 'Inga appar valda än';

  @override
  String get appsGuardingHint =>
      'Slå på apparna som stjäl din tid. De visas här; tryck på en för att ta bort den.';

  @override
  String get settingsSounds => 'Ljud';

  @override
  String get planHeroTitle => 'Ta tillbaka din tid från sociala medier';

  @override
  String get planHeroPause =>
      'En paus före varje öppning, så att du väljer i stället för att glida in';

  @override
  String get planHeroLimit =>
      'En daglig gräns för öppningar, med väntetider som växer varje gång';

  @override
  String get planHeroLevels => 'Fyra nivåer av stränghet, från mild till låst';

  @override
  String get planStatWalks => 'gånger du gick därifrån';

  @override
  String get planStatQuiet => 'dagar utan scrollande';

  @override
  String get planAlso =>
      'Ingår också: att göra, vanor, utgifter, kalender och anteckningar.';

  @override
  String get chatErrorLimit =>
      'Mina AI-svar är slut för tillfället. Rader med @ fungerar fortfarande.';

  @override
  String get chatErrorLimitPlans => 'Se abonnemang för fler';

  @override
  String get chatErrorEmpty =>
      'Jag lyckades inte svara. Försök säga det på ett annat sätt.';

  @override
  String get expenseNote => 'Vad det var';

  @override
  String get expenseAmount => 'Belopp';

  @override
  String get planPending =>
      'Betalningen väntar på bekräftelse. Pro öppnas av sig självt när den går igenom.';

  @override
  String get planLoading => 'Hämtar priser från butiken…';

  @override
  String get planPricesFailed =>
      'Priserna kunde inte läsas in. Kontrollera anslutningen och försök igen.';

  @override
  String get planRetry => 'Försök igen';

  @override
  String get planTerms => 'Villkor';

  @override
  String get planPrivacy => 'Integritet';

  @override
  String get planManage => 'Hantera eller avsluta din plan';

  @override
  String planStartFree(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Starta $n gratisdagar',
      one: 'Starta 1 gratis dag',
    );
    return '$_temp0';
  }

  @override
  String get planPopular => 'Mest populär';

  @override
  String planNoteTrial(int n, String date, String price) {
    return '$n dagar gratis. Första betalningen den $date: $price. Förnyas tills du säger upp. Säg upp när du vill i butiken.';
  }

  @override
  String planNoteNow(String price) {
    return 'Första betalningen i dag: $price. Förnyas tills du säger upp. Säg upp när du vill i butiken.';
  }

  @override
  String get planSoFar => 'Det här har du gjort hittills';

  @override
  String get planStatDone => 'saker gjorda';

  @override
  String get planStatBlooms => 'dagar i blom';

  @override
  String obOfferTitleApps(String name, String apps) {
    return '$name hjälper dig att scrolla mindre på $apps och få saker gjorda varje dag';
  }

  @override
  String obOfferTitle(String name) {
    return '$name hjälper dig att scrolla mindre och få saker gjorda varje dag';
  }

  @override
  String obOfferTwo(String first, String second) {
    return '$first och $second';
  }

  @override
  String get obOfferFree => 'I dag: gratis';

  @override
  String obOfferCharge(String date) {
    return '$date: första betalningen';
  }

  @override
  String obOfferNote(int day) {
    return 'Dag $day: en påminnelse i appen';
  }

  @override
  String obOfferChoose(int day) {
    return 'Dag $day: välj en plan eller sluta';
  }

  @override
  String get alarmMissionTitle => 'Så stänger du av det';

  @override
  String get alarmMissionBody =>
      'Välj vad du gör innan larmet tystnar. Ta det enkla om kluriga uppgifter inte är din grej.';

  @override
  String get missionHold => 'Håll in';

  @override
  String missionHoldBody(int seconds) {
    return 'Håll in en stor knapp i $seconds sekunder. Inget att fundera på.';
  }

  @override
  String get missionShake => 'Skaka telefonen';

  @override
  String missionShakeBody(int count) {
    return 'Skaka den $count gånger.';
  }

  @override
  String get missionSteps => 'Gå';

  @override
  String missionStepsBody(int count) {
    return 'Ta $count steg med telefonen i handen.';
  }

  @override
  String get missionMatch => 'Matcha bilden';

  @override
  String missionMatchBody(int count) {
    return 'Tryck på bilden som är likadan, $count gånger. Inga siffror, inga ord.';
  }

  @override
  String get missionMath => 'Räkna';

  @override
  String missionMathBody(int count) {
    return 'Lös $count tal. Välj svårighetsgrad.';
  }

  @override
  String get missionMathEasy => 'Lätt';

  @override
  String get missionMathMedium => 'Medel';

  @override
  String get missionMathHard => 'Svår';

  @override
  String get missionScan => 'Skanna en kod';

  @override
  String get missionScanBody =>
      'Skanna en streckkod eller QR-kod du valt, till exempel den på tandkrämen. Fungerar utan internet.';

  @override
  String get missionScanChoose => 'Välj kod';

  @override
  String get missionScanChange => 'Byt kod';

  @override
  String get missionScanSaved => 'Koden sparad';

  @override
  String get missionScanPrompt =>
      'Rikta kameran mot streckkoden eller QR-koden du vill använda.';

  @override
  String get missionScanNoCamera =>
      'Kameran kan inte användas. Tillåt den i telefonens inställningar eller välj ett annat sätt.';

  @override
  String get missionTry => 'Testa nu';

  @override
  String get alarmHoldButton => 'Håll in för att stänga av';

  @override
  String get alarmHoldHint =>
      'Håll kvar fingret på knappen tills ringen är full';

  @override
  String get alarmShakeHint => 'Skaka telefonen';

  @override
  String get alarmStepsHint => 'Res dig och gå';

  @override
  String get alarmMatchHint => 'Tryck på bilden som är likadan';

  @override
  String get alarmScanHint => 'Skanna koden du valt';

  @override
  String get alarmScanWrong => 'Det är en annan kod';

  @override
  String get alarmCantDo => 'Jag kan inte göra det just nu';

  @override
  String get alarmFallback => 'Bytte till att matcha bilder.';

  @override
  String get alarmEased => 'Vi gjorde det lite enklare.';

  @override
  String alarmCount(int done, int total) {
    return '$done av $total';
  }

  @override
  String get alarmRepeatNote =>
      'På den här iPhonen påminner larmet flera gånger i rad i stället för att ringa utan slut.';

  @override
  String get settingsAlarmMission => 'Stänga av larm';

  @override
  String get wakeTitle => 'Uppstigning';

  @override
  String wakeStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagar i rad uppe i tid',
      one: '1 dag uppe i tid',
      zero: 'Inga dagar uppe i tid än',
    );
    return '$_temp0';
  }

  @override
  String get wakeEmpty => 'Larm du svarar på visas här.';

  @override
  String wakeUpIn(String time) {
    return 'Uppe efter $time';
  }

  @override
  String get wakeEmergency => 'Stoppat som nödfall';

  @override
  String get obAlarmTitle => 'Hur vill du stänga av larm?';

  @override
  String get obAlarmBody =>
      'Larmet ringer tills du gör en liten sak. Välj det som passar dig; du kan ändra när som helst.';

  @override
  String get widgetSpendToday => 'Idag';

  @override
  String get widgetSpendMonth => 'Den här månaden';

  @override
  String get widgetQuickExpense => 'Utgift';

  @override
  String get widgetQuickTodo => 'Att göra';

  @override
  String get widgetQuickVoice => 'Tala';

  @override
  String journeyTitle(String name) {
    return '${name}s resor';
  }

  @override
  String journeyHomeHint(String name) {
    return 'Gör klart dagens lista eller få växten att blomma, så ger sig $name ut på en resa.';
  }

  @override
  String journeyDoneToday(String name) {
    return '$name har redan varit ute i dag. Ny resa i morgon.';
  }

  @override
  String journeyAway(String name, String time) {
    return '$name är på utflykt. Tillbaka $time med en historia till dig';
  }

  @override
  String journeyBack(String name) {
    return '$name är tillbaka med en historia';
  }

  @override
  String get journeyHear => 'Hör historien';

  @override
  String journeyFound(String name, String thing) {
    return '$name hade med sig: $thing';
  }

  @override
  String get journeyJustListen => 'Bara lyssna';

  @override
  String get journeyStageBaby => 'Bebis';

  @override
  String get journeyStageSmall => 'Liten';

  @override
  String get journeyStageBig => 'Stor';

  @override
  String get journeyStageGrown => 'Vuxen';

  @override
  String journeyGrow(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count resor till, sedan växer $name',
      one: '1 resa till, sedan växer $name',
    );
    return '$_temp0';
  }

  @override
  String journeyGrownUp(String name) {
    return '$name är fullvuxen';
  }

  @override
  String journeyTrips(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count resor',
      one: '1 resa',
      zero: 'Inga resor än',
    );
    return '$_temp0';
  }

  @override
  String get traitCurious => 'Nyfiken';

  @override
  String get traitCalm => 'Lugn';

  @override
  String get traitPlayful => 'Lekfull';

  @override
  String get traitCaring => 'Omtänksam';

  @override
  String get traitBrave => 'Modig';

  @override
  String get journeyCharacter => 'Personlighet';

  @override
  String journeyCharacterEmpty(String name) {
    return 'Svara på ${name}s frågor så tar personligheten form.';
  }

  @override
  String journeyBook(int count, int total) {
    return 'Fynd · $count av $total';
  }

  @override
  String get journeyUnknown => 'Inte hittat än';

  @override
  String journeyEnergy(int count, int max) {
    return 'Matsäck · $count av $max';
  }

  @override
  String journeyEnergyHint(String name) {
    return 'Med mätt mage går $name längre och hittar ovanligare saker.';
  }

  @override
  String get tale0 =>
      'Jag följde en rad myror ända till stacken. De bär saker tio gånger så stora som de själva och klagar aldrig.';

  @override
  String get tale1 =>
      'Jag satt vid dammen tills en groda vågade sätta sig bredvid. Ingen av oss sa ett ord. Det var perfekt.';

  @override
  String get tale2 =>
      'Vinden snurrade runt mig och jag gick vilse ett tag. Sedan såg jag vår kulle och allt blev bra igen.';

  @override
  String get tale3 =>
      'Jag mötte en snigel som skulle åt samma håll. Vi tävlade. Jag säger inte vem som vann.';

  @override
  String get tale4 =>
      'Det regnade, så jag väntade under ett stort löv och lyssnade. Regnet låter olika på varje löv.';

  @override
  String get tale5 =>
      'Jag klättrade upp på den högsta stenen jag hittade. Därifrån ser en hel dag liten och överkomlig ut.';

  @override
  String get tale6 =>
      'En fågel lärde mig tre toner ur sin sång. Jag övade hela vägen hem.';

  @override
  String get tale7 =>
      'Jag hittade en plats med så mjukt gräs att jag nästan somnade. Den ska jag visa dig någon dag.';

  @override
  String get tale8 =>
      'Jag hjälpte en skalbagge upp på benen igen. Den gick utan att tacka, men det gör inget.';

  @override
  String get tale9 =>
      'Jag tittade på molnen, och ett såg precis ut som du när du är klar med din lista.';

  @override
  String get tale10 =>
      'Jag gick över bäcken på stenar. Den tredje vickade. Jag gick ändå.';

  @override
  String get tale11 =>
      'Jag gick tills ljuset blev gyllene, och sedan ville jag bara hem och berätta för dig.';

  @override
  String get find0 => 'En slät flodsten';

  @override
  String get find1 => 'En fjäder';

  @override
  String get find2 => 'Ett ekollon';

  @override
  String get find3 => 'En fyrklöver';

  @override
  String get find4 => 'En snäcka';

  @override
  String get find5 => 'En kotte';

  @override
  String get find6 => 'En röd knapp';

  @override
  String get find7 => 'En torkad blomma';

  @override
  String get find8 => 'En pytteliten lykta';

  @override
  String get find9 => 'En karta med ett hörn borta';

  @override
  String get find10 => 'En stjärnformad sten';

  @override
  String get find11 => 'En burk morgondimma';

  @override
  String get find12 => 'En silverklocka';

  @override
  String get find13 => 'Ett förstenat löv';

  @override
  String get find14 => 'En kompass som pekar hem';

  @override
  String get find15 => 'En kula med en galax inuti';

  @override
  String get ask0 =>
      'När du hittar en okänd stig, följer du den eller stannar du och tittar först?';

  @override
  String get ask0a => 'Följa den';

  @override
  String get ask0b => 'Titta först';

  @override
  String get ask1 =>
      'Vad gör en bra dag ännu bättre: en tokig lek eller att göra något snällt för någon?';

  @override
  String get ask1a => 'En tokig lek';

  @override
  String get ask1b => 'Något snällt';

  @override
  String get ask2 =>
      'När något känns lite läskigt, gör du det ändå eller väntar du tills det känns rätt?';

  @override
  String get ask2a => 'Göra det ändå';

  @override
  String get ask2b => 'Vänta lite';

  @override
  String get ask3 =>
      'Med en ledig timme, skulle du lära dig något nytt eller bara leka?';

  @override
  String get ask3a => 'Lära mig något';

  @override
  String get ask3b => 'Bara leka';

  @override
  String get ask4 =>
      'En vän har en dålig dag. Stannar du nära eller går du och fixar det som är fel?';

  @override
  String get ask4a => 'Stanna nära';

  @override
  String get ask4b => 'Fixa det';

  @override
  String get ask5 => 'Hur gillar du dina kvällar: lugna eller fulla av skoj?';

  @override
  String get ask5a => 'Lugna';

  @override
  String get ask5b => 'Fulla av skoj';

  @override
  String get guardOffTitle => 'Pausningen av appar har stannat';

  @override
  String get guardOffBody =>
      'Behörigheten har stängts av. Tryck för att slå på den igen.';

  @override
  String get reminderNoPermission =>
      'Sparat, men aviseringar är avstängda för appen, så påminnelsen kan inte ringa. Slå på dem i telefonens inställningar.';

  @override
  String get widgetGuardTitle => 'Sociala medier i dag';

  @override
  String get widgetGuardSaved => 'sparat';

  @override
  String get widgetGuardWaited => 'väntat';

  @override
  String get widgetGuardWalks => 'gick därifrån';

  @override
  String get widgetGuardOpens => 'öppnat';

  @override
  String get widgetUnitMin => ' min';

  @override
  String get widgetUnitHour => ' h';

  @override
  String progressLess(String time) {
    return '$time mindre än i går vid den här tiden';
  }

  @override
  String progressMore(String time) {
    return '$time mer än i går vid den här tiden';
  }

  @override
  String get progressSame => 'Som i går vid den här tiden';

  @override
  String get rewardNewOutfit => 'Nya kläder';

  @override
  String get rewardNewHome => 'Nytt hem';

  @override
  String get rewardTreatsEarned => 'Godbitar intjänade';

  @override
  String rewardGrew(String name) {
    return '$name har vuxit';
  }

  @override
  String rewardOutfitUse(String name) {
    return '$name kan ha den på sig direkt. Byt när du vill i rummet.';
  }

  @override
  String rewardHomeUse(String name) {
    return 'Det står nu i ${name}s trädgård, även på appens startskärm.';
  }

  @override
  String rewardTreatsUse(String name) {
    return 'Godbitar är maten för $name. Mätt ger den sig ut på resor och växer.';
  }

  @override
  String rewardGrewUse(String name) {
    return 'Varje resa gör $name lite större.';
  }

  @override
  String get rewardWear => 'Ta på nu';

  @override
  String get rewardMoveIn => 'Flytta in';

  @override
  String rewardFeed(String name) {
    return 'Mata $name';
  }

  @override
  String get rewardNice => 'Fint!';

  @override
  String get settingsLiveDay => 'Idag i Dynamic Island';

  @override
  String get settingsLiveDayHint =>
      'Visar det som återstår idag på låsskärmen och i Dynamic Island, med knappar för att notera en utgift eller lägga till en uppgift.';

  @override
  String liveFocusBody(String name) {
    return 'Lägg ifrån dig mobilen. $name håller vakt.';
  }

  @override
  String get liveFocusDone => 'Passet är klart';

  @override
  String shieldLimitReached(String count) {
    return 'Du har använt dagens $count öppningar. Den öppnas igen imorgon.';
  }

  @override
  String get liveTick => 'Klar';

  @override
  String journeyWidgetAway(String name) {
    return '$name är ute och utforskar';
  }

  @override
  String get alarmKitTitle => 'Dags att gå upp';

  @override
  String get alarmKitOpen => 'Stäng av i Socius';

  @override
  String get alarmKitUsage =>
      'Socius ringer dina alarm även när mobilen är tyst eller i ett fokusläge.';

  @override
  String get settingsDataTitle => 'Dina data';

  @override
  String get settingsExport => 'Exportera mina data';

  @override
  String get settingsExportHint =>
      'En fil med din lista, anteckningar, utgifter och kalender, att spara eller flytta någon annanstans.';

  @override
  String get settingsDelete => 'Radera alla mina data';

  @override
  String get settingsDeleteHint =>
      'Tar bort allt som appen sparar på den här telefonen.';

  @override
  String get settingsDeleteQuestion => 'Radera allt?';

  @override
  String get settingsDeleteBody =>
      'Din lista, anteckningar, utgifter, kalender, trädgård och följeslagare tas bort från telefonen. Det går inte att ångra. En betald plan sägs inte upp av detta.';

  @override
  String get settingsDeleteConfirm => 'Radera allt';

  @override
  String get settingsDeleteDone =>
      'Allt är raderat. Stäng appen och öppna den igen för att börja om.';

  @override
  String get settingsSupport => 'Kontakta supporten';

  @override
  String settingsVersion(String version) {
    return 'Version $version';
  }

  @override
  String get expenseDeleted => 'Utgiften raderad';

  @override
  String get homeAllNotes => 'Alla anteckningar';

  @override
  String get notesSearchHint => 'Sök anteckningar';

  @override
  String get notesEmpty => 'Inga anteckningar än.';

  @override
  String get notesNoMatch => 'Inget matchar.';

  @override
  String get noteDeleted => 'Anteckningen raderad';

  @override
  String get iconNames =>
      'Vatten|Bok|Promenad|Löpning|Lugn|Sömn|Mindre mobil|Mat|Tass|Kanin|Fågel|Bi|Löv|Sol|Hjärta|Stjärna|Plugg|Skrivande|Jobb|Kod|Musik|Konst|Cykel|Gym|Städning|Inköp|Samtal|Medicin';

  @override
  String get blockWindows => 'Lugna timmar';

  @override
  String get blockWindowsNeedApps =>
      'Välj minst en app först. Just nu finns det inget att hålla stängt.';

  @override
  String get blockWindowSleep => 'Läggdags';

  @override
  String get blockWindowWork => 'Arbetstid';

  @override
  String get blockWindowStudy => 'Pluggtid';

  @override
  String blockWindowSleepNow(String name) {
    return '$name sover';
  }

  @override
  String blockWindowWorkNow(String name) {
    return '$name jobbar';
  }

  @override
  String blockWindowStudyNow(String name) {
    return '$name pluggar';
  }

  @override
  String blockWindowUntil(String time) {
    return 'Dina pausade appar öppnas igen $time.';
  }

  @override
  String blockWindowFrom(String time) {
    return 'Från $time';
  }

  @override
  String blockWindowTo(String time) {
    return 'Till $time';
  }

  @override
  String focusStopKeeps(String name) {
    return 'De här minuterna räknas inte. Det $name håller på med blir halvfärdigt och väntar till nästa gång.';
  }

  @override
  String focusLeftKeeps(String name) {
    return 'Du gick till en annan app, så de här minuterna räknas inte. $name sparar det halvfärdiga till nästa gång.';
  }

  @override
  String craftDone(String name, String thing) {
    return '$name har gjort det här: $thing. Lite snett. Väldigt stolt.';
  }

  @override
  String craftHalfDone(String thing) {
    return 'Halvfärdigt: $thing';
  }

  @override
  String craftShelfTitle(String name) {
    return 'Gjort av $name';
  }

  @override
  String craftShelfHint(String name) {
    return '$name gör klart en sak under varje fokuspass.';
  }

  @override
  String get craftUnknown => 'Inte gjort än';

  @override
  String craftTimes(String thing, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'gjord $count gånger',
      one: 'gjord 1 gång',
    );
    return '$thing, $_temp0';
  }

  @override
  String get craftNames =>
      'mugg|tekopp|vante|tröja|väska|paraply|filt|minisoffa|lampa|båt|klocka|nyckelring|tårta|leksaksbil|raket|armbandsur|anteckningsbok|medalj|fågelholk|robot';

  @override
  String get craftColours => 'rosa|gul|grön|blå';

  @override
  String get weekReportOpen => 'En titt tillbaka på förra veckan';

  @override
  String get weekReportTitle => 'Förra veckan';

  @override
  String weekReportPicture(String name) {
    return '$name i sin lilla värld';
  }

  @override
  String weekReportWalked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count gånger var du på väg att öppna en pausad app, men lät bli.',
      one: 'En gång var du på väg att öppna en pausad app, men lät bli.',
    );
    return '$_temp0';
  }

  @override
  String weekReportMore(int count) {
    return '$count fler än veckan innan.';
  }

  @override
  String get weekReportSame => 'Samma som veckan innan.';

  @override
  String weekReportLess(int count) {
    return 'Veckan innan var det $count.';
  }

  @override
  String weekReportRegained(String time) {
    return '$time mindre i pausade appar än veckan innan. Den tiden är din igen.';
  }

  @override
  String weekReportTime(String time, String before) {
    return '$time i pausade appar. Veckan innan: $before.';
  }

  @override
  String weekReportHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count timmar',
      one: '1 timme',
    );
    return '$_temp0';
  }

  @override
  String weekReportMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minuter',
      one: '1 minut',
    );
    return '$_temp0';
  }

  @override
  String weekReportOpened(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Du öppnade pausade appar $count gånger.',
      one: 'Du öppnade en pausad app en gång.',
    );
    return '$_temp0';
  }

  @override
  String weekReportOpenedMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Högst $minutes minuter totalt.',
      one: 'Högst 1 minut totalt.',
    );
    return '$_temp0';
  }

  @override
  String weekReportBloomed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Plantan blommade $count dagar. Jag räknade.',
      one: 'Plantan blommade en dag. Jag såg den slå ut.',
    );
    return '$_temp0';
  }

  @override
  String weekReportDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Du gjorde klart $count saker.',
      one: 'Du gjorde klart en sak.',
    );
    return '$_temp0';
  }

  @override
  String weekReportFocused(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minuter fokus.',
      one: '1 minut fokus.',
    );
    return '$_temp0';
  }

  @override
  String get weekReportStepTurnBack =>
      'Testa att vända om en gång medan du väntar den här veckan.';

  @override
  String weekReportStepPlant(int count) {
    return '$count små saker på en dag får plantan att blomma. Börja med en.';
  }

  @override
  String get weekReportStepKeep =>
      'Välj en sak som funkade förra veckan och gör den igen idag.';

  @override
  String get weekReportOwn =>
      'Jag har stickat en halsduk. Ena änden är längre än den andra. Jag gillar den jättemycket.';

  @override
  String get weekReportQuiet => 'Jag har inget nedskrivet om förra veckan.';

  @override
  String get weekReportQuietOwn =>
      'Jag har gjort en kopp. Örat sitter snett, men den håller vatten.';

  @override
  String get weekReportQuietStep => 'En liten sak räcker för idag.';

  @override
  String get weekCardOpen => 'Skapa en bild att dela';

  @override
  String get weekCardShare => 'Dela';

  @override
  String weekCardTitle(String name) {
    return 'En vecka med $name';
  }

  @override
  String get weekCardRegained => 'mindre i pausade appar';

  @override
  String weekCardWalked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'gånger lät bli',
      one: 'gång lät bli',
    );
    return '$_temp0';
  }

  @override
  String weekCardBloomed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dagar i blom',
      one: 'dag i blom',
    );
    return '$_temp0';
  }

  @override
  String weekCardDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'saker klara',
      one: 'sak klar',
    );
    return '$_temp0';
  }

  @override
  String weekCardFocus(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'minuter fokus',
      one: 'minut fokus',
    );
    return '$_temp0';
  }

  @override
  String obMatchTitle(String name) {
    return '$name kan passa bra för dig';
  }

  @override
  String obMatchSleep(String name) {
    return '$name sover väldigt gott och vill gärna gå och lägga sig tidigt med dig.';
  }

  @override
  String obMatchMove(String name) {
    return '$name är alltid sugen på en promenad, perfekt för att röra sig mer.';
  }

  @override
  String obMatchLearn(String name) {
    return '$name är nyfiken på allt, perfekt för att läsa och lära sig.';
  }

  @override
  String obMatchFocus(String name) {
    return '$name kan sitta stilla bredvid dig medan du jobbar.';
  }

  @override
  String obMatchPeople(String name) {
    return '$name gillar att vara nära dem den tycker om, precis som du.';
  }

  @override
  String obMatchRest(String name) {
    return '$name tar det lugnt och har aldrig bråttom, fint sällskap när du vilar.';
  }

  @override
  String obMatchAnyone(String name) {
    return '$name är lättsam och kommer överens med alla.';
  }

  @override
  String get obEggOthers => 'Eller välj ett annat ägg';

  @override
  String get obWorldLine =>
      'En liten varelse som bor i appens landskap. Den känner din dag väl, men inte allt utanför.';

  @override
  String get obNameWhat => 'Vad vill du kalla mig?';

  @override
  String get obTimeAsk =>
      'Ungefär hur många timmar om dagen har du mobilen framme?';

  @override
  String get obTimeBody => 'En grov gissning räcker.';

  @override
  String obTimeHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours timmar',
      one: '1 timme',
    );
    return '$_temp0';
  }

  @override
  String obTimeYear(int days) {
    return 'Det blir ungefär $days hela dagar om året, en uppskattning utifrån din egen siffra.';
  }

  @override
  String get accBeanie => 'Mössa';

  @override
  String get accFlowerCrown => 'Blomsterkrans';

  @override
  String get accHeadphones => 'Hörlurar';

  @override
  String get accBandana => 'Snusnäsduk';

  @override
  String get homeTreehouse => 'Trädkoja';

  @override
  String get homeIgloo => 'Igloo';

  @override
  String get talesByKind =>
      'Jag satt stilla bredvid en sten i en timme. En sparv landade på fel en av oss.|Jag hittade en varm mur och var bara tvungen att lägga mig på den. Det tog nästan hela resan. Det var värt det.|Jag sprang över hela ängen med fladdrande öron. Sedan sprang jag tillbaka, så härligt var det.|Jag skakade hand med en bikupa. Bina var artiga. Nu håller jag avstånd.|Jag hoppade från ett trappsteg och flaxade. Det blev en kort flygtur, men det var en flygtur.|Jag bar hem en pinne hela vägen. Vid grinden gick den inte igenom. Vi diskuterar fortfarande saken.|Jag följde några spår alldeles tyst jättelänge. De var mina.|Jag kanade nerför backen på magen. Längst ner gick jag upp igen, väldigt allvarligt.|Jag sa hej till en fisk, och den sa något tillbaka. Jag tror det handlade om vädret.|Jag svävade över en picknick och gav dem lite skugga. Någon tackade trädet.|Jag försökte skrämma en pumpa. Den rörde sig inte alls. Väldigt modig, den pumpan.|Jag hängde i ett löv för att se världen upp och ner. Den är likadan, bara ankorna ser förvånade ut.';

  @override
  String get talesByStage =>
      'I dag gick jag förbi kvarnen, alldeles själv. Stigen fortsätter efter den. Det har jag alltid undrat.|Nu når jag den lägsta grenen. Det fanns ingenting på den. Jag kollade två gånger.|Det låg en gammal båt i vassen, så jag klättrade i och lekte kapten. En anka steg ombord, sedan fyra till. Vi kom överens om en kurs, och ingen rodde. När solen stod lågt sa jag att vi var framme, och alla gick i land väldigt nöjda.|Jag träffade en mullvad som grävde till havet. Det är långt, sa jag. Han sa att han bara gräver till lunch, varje dag. Jag hjälpte till ett tag och vi kom fram till en rova. Han blev glad. Han hade inte räknat med någon rova.|Jag gick tillbaka till dammen från mina första resor. Jag mindes den som enorm. Den är ganska liten, och grodan är morfar nu. Först kände han inte igen mig. Sedan flyttade han sig lite, som förr, och jag satte mig.|En pytteliten igelkott frågade mig om vägen till skogsbrynet. Den kunde jag, så vi gick dit tillsammans, i hans takt. Det tog hela eftermiddagen. Han förklarade många saker för mig. Ungefär hälften stämde.';

  @override
  String get situationTales =>
      'Jag har stickat en halsduk. Ena änden är dubbelt så bred som den andra. Jag tycker den är magnifik.|Jag vinkade länge åt någon ute på ett fält. Det var en fågelskrämma. Det stannar mellan oss.|Jag hittade på ett skämt. Varför bar snigeln på en resväska? Den skulle flytta. Ingen snigel har skrattat än.|Jag gjorde en mugg av lera. Den är sned och läcker till vänster, så jag dricker till höger. Fungerar perfekt.|Jag övade hela dagen på att hälsa på ugglan. När hon kom sa jag ”smaklig måltid”. Hon åt inte.|Jag sa god morgon till en buske varje dag i en vecka, och vattnade den också. Det var en igelkott. Han hade stort tålamod.';

  @override
  String get situationRecalls =>
      'Jag hade min halsduk på mig på vägen. Den breda änden är mot blåsten.|Jag gick förbi fågelskrämman igen. Den här gången nickade jag bara.|Jag berättade mitt resväskeskämt för en annan snigel. Den tänker fortfarande på det.|Jag tog med min sneda mugg. Nu läcker den till höger också. Jag dricker fort.|Jag träffade ugglan. Jag sa god kväll, helt korrekt. Sedan gick jag in i en dörr.|I dag sa igelkotten god morgon först. Jag hade vattenkannan med mig. Vanans makt.';

  @override
  String get situationOpen => 'Det har hänt en liten sak hemma';

  @override
  String get situationClose => 'Tack för att du berättade';

  @override
  String get journeyAbilities =>
      'Berättar om sina resor|Hittar då och då saker långt bortifrån även utan matsäck|Berättar längre historier|Kan ta med sig två saker hem';

  @override
  String journeyNextAbility(String stage, String ability) {
    return 'Härnäst ($stage): $ability';
  }

  @override
  String get tasteNames =>
      'bär|varmt bröd|nudelsoppa|honung|inlagd gurka|morötter|stilla dammar|höga kullar|gamla bibliotek|livliga marknader|djupa skogar|havet|duggregn|nysnö|morgondimma|hård vind|varm sol|åska';

  @override
  String get tasteTitle => 'Gillar och ogillar';

  @override
  String tasteLikes(String things) {
    return 'Gillar: $things';
  }

  @override
  String tasteDislikes(String things) {
    return 'Inte så förtjust i: $things';
  }

  @override
  String tasteMore(String name) {
    return 'Resa för resa lär du känna $name.';
  }

  @override
  String get petSectionRoom => 'Rum';

  @override
  String get restTitle => 'Ta några dagars paus';

  @override
  String restBody(String name) {
    return 'Din svit står kvar och $name vilar hemma.';
  }

  @override
  String restLine(String name) {
    return '$name vilar hemma. Ta den tid du behöver.';
  }

  @override
  String get restEnd => 'Jag är tillbaka';

  @override
  String get seasonTitle => 'Säsongspynt';

  @override
  String get seasonBody => 'En liten detalj i scenen, olika varje månad.';

  @override
  String get seasonLocked => 'Ingår i Pro.';

  @override
  String voiceSpeaking(String name) {
    return '$name pratar. Tryck för att avbryta';
  }

  @override
  String get voiceInterrupt => 'Avbryt och prata';

  @override
  String get alarmStopped => 'Alarmet är avstängt.';

  @override
  String get blockBreak => 'Stäng av blockeringen en stund';

  @override
  String get blockBreakPick => 'Till…';

  @override
  String blockBreakOn(String time) {
    return 'Blockeringen är av till $time';
  }

  @override
  String get blockBreakEnd => 'Blockera igen';

  @override
  String blockBreakLog(String time) {
    return 'Blockering av: $time';
  }

  @override
  String get blockBreakEndLog => 'Blockeringen på igen';

  @override
  String get creditsTitle => 'Krediter i dag';

  @override
  String creditsLeft(int count) {
    return 'Krediter kvar i dag: $count';
  }

  @override
  String get creditsUse => 'Ett chattmeddelande använder 1 till 5 krediter.';

  @override
  String creditsRefill(String time) {
    return 'De fylls på igen kl. $time.';
  }

  @override
  String creditsPro(int count) {
    return 'Med Pro får du $count om dagen.';
  }

  @override
  String get quickAddedSpending => 'Tillagt bland utgifterna';

  @override
  String get quickAddedTodo => 'Tillagt bland dina uppgifter';

  @override
  String get quickFailed => 'Inte tillagt';

  @override
  String quickFailedBody(String text) {
    return '”$text” gick inte att läsa. Öppna appen och kontrollera.';
  }

  @override
  String get quickNotYet => 'Inte tillagt än';

  @override
  String get quickNotYetBody =>
      'Din rad är sparad. Öppna appen för att lägga till den.';

  @override
  String get quickResultChannel => 'Resultat av snabbanteckning';

  @override
  String get emergencyOutTitle => 'Inga nödpass kvar idag';

  @override
  String get emergencyOutBody =>
      'Nya kommer vid midnatt. Om du verkligen behöver apparna idag kan du stänga av blockeringen en stund.';

  @override
  String get emergencyHowTo => 'Så stänger du av blockeringen';

  @override
  String get emergencyLast => 'Det här är ditt sista för idag.';

  @override
  String breakGuideChoose(String card) {
    return 'Välj hur länge under ”$card”.';
  }

  @override
  String get breakGuideEnds =>
      'Blockeringen slås på igen av sig själv när tiden är ute.';

  @override
  String get breakGuideOpen => 'Ta mig dit';

  @override
  String levelBreakWait(String time) {
    return 'Väntan innan blockeringen stängs av: $time';
  }

  @override
  String get levelForGentle => 'En mild påminnelse, bra att börja med';

  @override
  String get levelForBalanced => 'Lagom paus för de flesta dagar';

  @override
  String get levelForStrict => 'När du öppnar appar utan att tänka';

  @override
  String get levelForLocked => 'För prov, deadlines och riktiga pauser';

  @override
  String get breakAskTitle => 'Stänga av blockeringen?';

  @override
  String get breakAskBody =>
      'Ta ett andetag först. Knappen går att trycka på när tiden är ute; håll skärmen öppen.';

  @override
  String get breakAskConfirm => 'Stäng av';

  @override
  String get petTabGarden => 'Trädgård';

  @override
  String get petTabCloset => 'Garderob';

  @override
  String petAbout(String name) {
    return 'Mer om $name';
  }

  @override
  String get storyNew => 'Nytt i trädgården';

  @override
  String storyBlooms(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count blommor har slagit ut',
      one: '1 blomma har slagit ut',
    );
    return '$_temp0';
  }

  @override
  String storyNext(int count, String what) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count blommor till',
      one: '1 blomma till',
    );
    return '$_temp0: $what';
  }

  @override
  String get storyBareTitle => 'En tom bit mark';

  @override
  String storyBareText(String name) {
    return '$name har precis kommit hit. Varje dag som blommar planterar en blomma här, för alltid.';
  }

  @override
  String get storyFirstTitle => 'Den första blomman';

  @override
  String storyFirstText(String name) {
    return 'Den står alldeles ensam, och $name tittar på den varje morgon.';
  }

  @override
  String get storyButterflyTitle => 'Fjärilarna hittade hit';

  @override
  String storyButterflyText(String name) {
    return 'De såg blommorna på långt håll. $name försöker räkna dem.';
  }

  @override
  String get storyFenceTitle => 'Ett litet staket';

  @override
  String storyFenceText(String name) {
    return '$name byggde det, så att ingen trampar på blommorna.';
  }

  @override
  String get storyLanternTitle => 'En lykta vid stigen';

  @override
  String storyLanternText(String name) {
    return 'Nu har trädgården eget ljus på natten. $name hittar alltid hem.';
  }

  @override
  String get storyTreeTitle => 'Det blommande trädet';

  @override
  String storyTreeText(String name) {
    return 'Det $name planterade första dagen är nu det högsta trädet här. Den här trädgården har du gjort.';
  }

  @override
  String get billWeekly => 'Varje vecka';

  @override
  String get billMonthly => 'Varje månad';

  @override
  String get billYearly => 'Varje år';

  @override
  String get billRepeat => 'Upprepa';

  @override
  String billPay(String name) {
    return 'Betala $name';
  }

  @override
  String get billDeleteOne => 'Bara den här';

  @override
  String get billStop => 'Sluta upprepa';

  @override
  String get billStopHint =>
      'Alla kommande betalningar och deras uppgifter försvinner också';

  @override
  String billStopped(String name) {
    return '$name upprepas inte längre';
  }

  @override
  String get muteTitle => 'Tysta deras aviseringar';

  @override
  String get muteBody =>
      'Socius ser bara vilken app en avisering kommer från, aldrig vad den säger.';

  @override
  String get widgetGuardSpent => 'Använt';

  @override
  String get noticesReadAll => 'Markera alla som lästa';

  @override
  String headsUpOne(String title, String time) {
    return '”$title” är $time. Jag finns här om du behöver mig.';
  }

  @override
  String headsUpTwo(String title, String time) {
    return 'Bara en liten påminnelse: ”$title” $time. Du har tid på dig.';
  }

  @override
  String headsUpThree(String title, String time) {
    return '”$title” $time. Ska vi göra oss redo?';
  }

  @override
  String get settingsHeadsUp => 'Ett meddelande innan det är dags';

  @override
  String get settingsHeadsUpHint =>
      'Din följeslagare skriver 15 minuter före en uppgift och en timme före en händelse.';

  @override
  String aiOnNote(String name) {
    return '$name svarar med Claude, en AI från Anthropic. Genom att fortsätta godkänner du att dina meddelanden och kvittofoton skickas dit, med de uppgifter, utgifter, datum och minnen som behövs för att svara. Du kan stänga av det i Inställningar.';
  }

  @override
  String aiConsentTitle(String name) {
    return 'Får $name läsa dina meddelanden?';
  }

  @override
  String aiConsentBody(String name) {
    return 'För att svara använder $name Claude, en AI från Anthropic. Dit skickas dina meddelanden och kvittofoton, med det som behövs för att svara: uppgifter, utgifter, kalender och det du bett $name minnas. Du kan stänga av det i Inställningar.';
  }

  @override
  String get aiConsentAllow => 'Tillåt';

  @override
  String get settingsAiUse => 'AI-svar';

  @override
  String get settingsAiUseHint =>
      'Meddelanden jag inte kan läsa själv skickas till Claude från Anthropic, med det som behövs för att svara. Rader med @ skickas aldrig. Appen fungerar även när det är av.';

  @override
  String get billOnce => 'En gång';

  @override
  String billStarts(String date) {
    return 'Från $date';
  }

  @override
  String billNext(String date) {
    return 'Nästa betalning: $date';
  }

  @override
  String get howBlooms =>
      'Gör fyra bra val på en dag så blommar dagens planta. Varje dag ger högst en blomma.';

  @override
  String get treatsHowTitle => 'Så får du godis';

  @override
  String get goodItem => 'Gör klart något på listan';

  @override
  String get goodWalk => 'Gå ur en pausad app';

  @override
  String get goodFocus => 'Gör klart ett fokuspass';

  @override
  String get growToday => 'Dagens planta';

  @override
  String growLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bra val till så blommar den.',
      one: 'Ett bra val till så blommar den.',
    );
    return '$_temp0';
  }

  @override
  String get growDone =>
      'Den har blommat. I morgon kommer ett nytt frö och en ny blomma.';

  @override
  String get growHow =>
      'Var och en är ett steg. En dag ger högst en blomma, så fler dagar ger fler blommor.';

  @override
  String get flowerUnknownTitle => 'En blomma du inte har mött än';

  @override
  String get flowerUnknownBody =>
      'Varje dags frö gömmer en sorts blomma. Låt den blomma så ser du vilken. Vissa är ovanligare.';

  @override
  String get obPermTitle => 'Vad din kompis behöver';

  @override
  String get obPermBody =>
      'Du kan ändra det senare i telefonens inställningar.';

  @override
  String get permNotifyTitle => 'Påminnelser och alarm';

  @override
  String get permNotifyBody =>
      'Utan aviseringar kan telefonen inte påminna dig om något på listan. Bara det du själv ställer in skickas.';

  @override
  String get permNotifyOff =>
      'Aviseringar är av. Du kan slå på dem i telefonens inställningar.';

  @override
  String get permAllow => 'Tillåt';

  @override
  String get permGranted => 'Tillåtet';

  @override
  String get cutbackTitle => 'Lite mindre varje vecka';

  @override
  String get cutbackIntro =>
      'Välj var du vill landa. Målet sänks ett steg i veckan, och din följeslagare håller koll även efteråt. Det är en plan för en vana, inte en medicinsk behandling.';

  @override
  String get cutbackStart => 'Börja i dag';

  @override
  String get cutbackNeedApps => 'Välj först apparna du vill använda mindre.';

  @override
  String get cutbackRule =>
      'Några tunga dagar? Målet väntar eller går tillbaka ett steg. Du börjar aldrig om.';

  @override
  String get cutbackStop => 'Avsluta planen';

  @override
  String get cutbackStopBody =>
      'Dina framsteg i planen tas bort. Apparna är pausade som förut.';

  @override
  String get missionToday => 'Dagens uppdrag';

  @override
  String missionWithin(String goal) {
    return 'Högst $goal i apparna du valt';
  }

  @override
  String missionLeft(String left) {
    return '$left kvar i dag';
  }

  @override
  String get missionOver =>
      'Över dagens mål. Det händer. I morgon kommer ett nytt uppdrag.';

  @override
  String get missionDone => 'Klart för i dag';

  @override
  String missionDaysDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count uppdrag klara',
      one: '1 uppdrag klart',
    );
    return '$_temp0';
  }

  @override
  String get missionHow =>
      'Ett uppdrag om dagen. Det blir lite svårare med veckorna. Dagarna behöver inte komma i följd.';

  @override
  String get giftNext => 'Nästa present';

  @override
  String giftAfter(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Kommer efter $count uppdrag',
      one: 'Kommer efter 1 uppdrag',
    );
    return '$_temp0';
  }

  @override
  String get rewardMissionDone => 'Uppdrag klart';

  @override
  String cutbackUsual(String time) {
    return 'De senaste 7 dagarna använde du apparna ungefär $time om dagen.';
  }

  @override
  String get cutbackGuess =>
      'Ungefär hur länge använder du apparna en vanlig dag?';

  @override
  String get cutbackGuessNote =>
      'En grov gissning räcker. Var den för låg rättas den efter tre dagar.';

  @override
  String get cutbackTarget => 'Var du vill landa';

  @override
  String cutbackPerDay(String time) {
    return '$time om dagen';
  }

  @override
  String cutbackWeeks(int count, String goal) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dagens mål: $goal. Ungefär $count veckor dit.',
      one: 'Dagens mål: $goal. Ungefär 1 vecka kvar dit.',
    );
    return '$_temp0';
  }

  @override
  String cutbackFromTo(String from, String to) {
    return 'Från $from till $to om dagen';
  }

  @override
  String cutbackWeek(int week) {
    return 'Vecka $week';
  }

  @override
  String get cutbackThen =>
      'Sedan håller du det där. Kryper det upp igen backar målet ett steg och går ner med dig en gång till.';

  @override
  String get cutbackDown =>
      'Förra veckan gick bra, så målet är ett steg lägre.';

  @override
  String get cutbackStay => 'Förra veckan var blandad, så målet står kvar.';

  @override
  String get cutbackUp =>
      'Förra veckan var tuff, så målet backade ett steg. Inget är förlorat.';

  @override
  String get cutbackThere => 'Du är framme. Nu gäller det att hålla det.';

  @override
  String cutbackKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hållit i $count veckor. Din följeslagare är med dig.',
      one: 'Hållit i 1 vecka. Din följeslagare är med dig.',
    );
    return '$_temp0';
  }

  @override
  String get cutbackChange => 'Ändra målet';

  @override
  String get cutbackRough =>
      'iPhone anger bara ungefär hur länge appar använts, så minuterna är ungefärliga.';

  @override
  String get commandSpendExample => '40 kr kaffe';

  @override
  String get commandTodoExample => 'ring mamma imorgon kl 9';

  @override
  String get commandHabitExample => 'läsa varje dag kl 21';

  @override
  String get commandEventExample => 'mammas födelsedag 12 maj';

  @override
  String get commandNoteExample => 'presentidé: blå halsduk';

  @override
  String get chatHelpIntro =>
      'Börja med ett tecken så antecknar jag direkt, utan AI:';

  @override
  String chatHelpOwn(String words) {
    return '$words går också bra.';
  }

  @override
  String chatNeedAmount(String example) {
    return 'Hur mycket var det? Så här: $example';
  }

  @override
  String chatNeedDay(String example) {
    return 'Vilken dag är det? Så här: $example';
  }

  @override
  String chatNeedWords(String example) {
    return 'Skriv det efter tecknet: $example';
  }

  @override
  String chatUnread(String text) {
    return 'Jag kunde inte läsa ”$text”.';
  }

  @override
  String get quickAddedNote => 'Tillagt bland dina anteckningar';

  @override
  String get quickEveryDay => 'varje dag';

  @override
  String get chatHintSigns => 'Kaffe 40 kr, eller skriv @';

  @override
  String get chatSigns => 'Det jag kan anteckna';
}
