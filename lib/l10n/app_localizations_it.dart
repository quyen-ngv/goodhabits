// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'Socius';

  @override
  String get todaySectionTitle => 'Oggi';

  @override
  String todayProgress(int done, int total) {
    return '$done di $total fatti';
  }

  @override
  String get emptyTodayTitle => 'Ancora niente in programma';

  @override
  String get emptyTodayBody =>
      'Aggiungi una piccola cosa che preferisci fare invece di scrollare.';

  @override
  String get addItem => 'Aggiungi';

  @override
  String get addItemHint => 'Cosa vuoi fare?';

  @override
  String get kindTodo => 'Da fare';

  @override
  String get kindHabit => 'Abitudine';

  @override
  String get habitRepeatsDaily => 'Ogni giorno';

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni di fila',
      one: '1 giorno di fila',
    );
    return '$_temp0';
  }

  @override
  String get delete => 'Elimina';

  @override
  String get itemDeleted => 'Eliminato';

  @override
  String get loadError => 'Qualcosa è andato storto. Riprova.';

  @override
  String get retry => 'Riprova';

  @override
  String get moodSleepy => 'Programmiamo qualcosina per oggi?';

  @override
  String get moodWaiting => 'Sono qui. Da quale partiamo?';

  @override
  String get moodHappy => 'Bene. Ti stai muovendo.';

  @override
  String get moodProud => 'Tutto fatto. Oggi c\'eri.';

  @override
  String get settingsTitle => 'Impostazioni';

  @override
  String get language => 'Lingua';

  @override
  String get languageSystem => 'Predefinita di sistema';

  @override
  String get settingsApps => 'App da usare meno';

  @override
  String get settingsCompanionName => 'Nome del compagno';

  @override
  String get save => 'Salva';

  @override
  String get next => 'Avanti';

  @override
  String get notNow => 'Non ora';

  @override
  String get getStarted => 'Inizia';

  @override
  String get notesTitle => 'Note';

  @override
  String get notesHint => 'Scrivi una nota veloce…';

  @override
  String get notesEmptyTitle => 'Ancora nessuna nota';

  @override
  String get notesEmptyBody =>
      'Annota un pensiero, così smette di girarti in testa.';

  @override
  String get summaryTitle => 'La tua giornata';

  @override
  String get summaryResistedLabel => 'Volte che non hai scrollato';

  @override
  String get summaryContinuedLabel => 'Volte che hai scrollato lo stesso';

  @override
  String get reminderAdd => 'Aggiungi promemoria';

  @override
  String reminderAt(String time) {
    return 'Promemoria alle $time';
  }

  @override
  String get reminderRemove => 'Rimuovi promemoria';

  @override
  String get reminderBody => 'Lo facciamo adesso?';

  @override
  String get reminderChannelName => 'Promemoria';

  @override
  String get onboardingWelcomeTitle => 'Ecco il tuo compagno';

  @override
  String get onboardingWelcomeBody =>
      'Ti fa compagnia mentre scrolli meno e fai più di ciò che conta per te.';

  @override
  String get onboardingNameLabel => 'Dagli un nome';

  @override
  String get appsTitle => 'Quali app vuoi usare di meno?';

  @override
  String get appsBody => 'Il tuo compagno si farà avanti quando le apri.';

  @override
  String get appsNoneInstalled =>
      'Su questo telefono non c\'è nessuna delle app supportate.';

  @override
  String get blockerUnsupported =>
      'Su questo dispositivo non posso ancora fermarti davanti alle app.';

  @override
  String get permissionTitle => 'Lascia intervenire il compagno';

  @override
  String get permissionBody =>
      'Per capire quando apri quelle app, Socius ha bisogno di due permessi: accesso ai dati di utilizzo, per sapere quale app è stata aperta, e visualizzazione sopra altre app, per mostrare la schermata di pausa. Non legge mai cosa c\'è sullo schermo e niente lascia il telefono.';

  @override
  String get permissionSteps =>
      'Tocca il pulsante, trova Socius e attivalo. Torna qui e tocca ancora per il secondo permesso.';

  @override
  String get permissionOpenSettings => 'Apri impostazioni';

  @override
  String get permissionMissing =>
      'Permesso non attivo: il tuo compagno non può ancora intervenire.';

  @override
  String interceptTitle(String app) {
    return 'Prima di aprire $app…';
  }

  @override
  String get interceptSuggest => 'Che ne dici di una di queste?';

  @override
  String get interceptNoSuggestions =>
      'Fai un respiro. Vuoi davvero scrollare adesso?';

  @override
  String get interceptLeave => 'Lascio stare';

  @override
  String interceptContinue(String app, int minutes) {
    return 'Apri $app per $minutes min';
  }

  @override
  String interceptWait(int seconds) {
    return 'Aspetta ${seconds}s';
  }

  @override
  String get gardenTitle => 'Il tuo giardino';

  @override
  String gardenBloomDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni in fiore',
      one: '1 giorno in fiore',
      zero: 'Ancora nessun fiore',
    );
    return '$_temp0';
  }

  @override
  String get flowerDaisy => 'Margherita';

  @override
  String get flowerCosmos => 'Cosmea';

  @override
  String get flowerTulip => 'Tulipano';

  @override
  String get flowerForgetMeNot => 'Non ti scordar di me';

  @override
  String get flowerSunflower => 'Girasole';

  @override
  String get flowerMoonflower => 'Fiore di luna';

  @override
  String seedStepsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ancora $count passi e fiorisce',
      one: 'Ancora 1 passo e fiorisce',
    );
    return '$_temp0';
  }

  @override
  String get seedBloomed => 'Oggi è in fiore';

  @override
  String get collectionTitle => 'Collezione';

  @override
  String collectionCount(int found, int total) {
    return '$found di $total';
  }

  @override
  String get greetingMorning => 'Buongiorno';

  @override
  String get greetingDay => 'Buon pomeriggio';

  @override
  String get greetingEvening => 'Buonasera';

  @override
  String get composerHint => 'Aggiungi attività o abitudine…';

  @override
  String get editItem => 'Modifica';

  @override
  String get saveItem => 'Salva';

  @override
  String get iconLabel => 'Icona';

  @override
  String get ideasLabel => 'Idee veloci';

  @override
  String get presetWater => 'Bere acqua';

  @override
  String get presetRead => 'Leggere 10 minuti';

  @override
  String get presetWalk => 'Fare una passeggiata';

  @override
  String get presetCalm => 'Respirare 5 minuti';

  @override
  String get presetSleep => 'A letto entro le 23';

  @override
  String get presetPhone => '30 minuti senza telefono';

  @override
  String get appsChoose => 'Scegli le app';

  @override
  String appsChosenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count app o gruppi scelti',
      one: '1 app o gruppo scelto',
      zero: 'Ancora nessuna scelta',
    );
    return '$_temp0';
  }

  @override
  String get appsSystemPickerBody =>
      'Il tuo iPhone chiederà l\'accesso a Tempo di utilizzo, poi mostrerà il suo elenco. Socius sa solo quante ne hai scelte, mai quali.';

  @override
  String get screenTimeDenied =>
      'L\'accesso a Tempo di utilizzo è disattivato: il tuo compagno non può ancora intervenire. Tocca di nuovo Scegli le app per consentirlo.';

  @override
  String get interceptTitleGeneric => 'Prima di scrollare…';

  @override
  String interceptPassGranted(int minutes) {
    return 'È aperta per $minutes min. Torna all\'app quando vuoi.';
  }

  @override
  String get shieldSeeList => 'Vedi la lista';

  @override
  String get shieldOpenAnyway => 'Apri lo stesso';

  @override
  String shieldWaitHint(String seconds, String minutes) {
    return 'Fai un respiro. Tocca di nuovo tra ${seconds}s per aprirla per $minutes min.';
  }

  @override
  String get shieldNudgeTitle => 'La tua lista ti aspetta';

  @override
  String get shieldNudgeBody => 'Ottimo. Tocca per scegliere qualcosa di oggi.';

  @override
  String chatOpen(String name) {
    return 'Chatta con $name';
  }

  @override
  String get chatBack => 'Torna a oggi';

  @override
  String get chatSend => 'Invia';

  @override
  String get chatClear => 'Svuota chat';

  @override
  String chatEmptyTitle(String name) {
    return 'Ciao, sono $name';
  }

  @override
  String get chatEmptyBody =>
      'Dimmi cosa segnare. Tocca una riga per iniziare:';

  @override
  String get chatStarterPlan => 'Organizza la mia giornata';

  @override
  String get chatStarterUrge => 'Ho voglia di scrollare';

  @override
  String get chatStarterCheer => 'Come sto andando?';

  @override
  String chatThinking(String name) {
    return '$name sta pensando';
  }

  @override
  String get chatErrorNetwork =>
      'Non sono riuscito a rispondere. Controlla la connessione e riprova.';

  @override
  String get chatErrorKey =>
      'Il server AI ha detto no. Controlla l\'indirizzo del server nelle Impostazioni.';

  @override
  String get chatOfflineReply =>
      'Non ho capito. Scrivi @ per vedere cosa posso segnare, o mettilo nella lista:';

  @override
  String get chatOfferAdd => 'Aggiungi alle cose da fare';

  @override
  String chatActionAdded(String title) {
    return 'Aggiunto: $title';
  }

  @override
  String chatActionDone(String title) {
    return 'Fatto: $title';
  }

  @override
  String chatActionNote(String title) {
    return 'Nota salvata: $title';
  }

  @override
  String get chatPlanEmpty =>
      'La lista è vuota. Dimmi una piccola cosa che preferisci fare invece di scrollare e la aggiungo.';

  @override
  String get chatPlanIntro => 'Ecco cosa resta per oggi:';

  @override
  String chatPlanFirst(String title) {
    return 'Inizia da “$title”. Solo i primi due minuti.';
  }

  @override
  String get chatUrgeIntro =>
      'La voglia passa in pochi minuti. Butta fuori l\'aria piano, una volta.';

  @override
  String chatUrgeTask(String title) {
    return 'Poi dedica invece due minuti a “$title”.';
  }

  @override
  String chatCheerLevel(int level, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'con una serie di $days giorni',
      one: 'con una serie di 1 giorno',
      zero: 'e oggi può iniziare una nuova serie',
    );
    return 'Sei al livello $level, $_temp0.';
  }

  @override
  String levelShort(int level) {
    return 'Liv $level';
  }

  @override
  String get levelRankSeed => 'Seme';

  @override
  String get levelRankSprout => 'Germoglio';

  @override
  String get levelRankBud => 'Bocciolo';

  @override
  String get levelRankGardener => 'Giardiniere';

  @override
  String get levelRankKeeper => 'Custode del bosco';

  @override
  String xpGain(int xp) {
    return '+$xp XP';
  }

  @override
  String levelUp(int level) {
    return 'Livello $level!';
  }

  @override
  String get settingsAiTitle => 'Compagno AI';

  @override
  String get settingsAiHelp =>
      'I tuoi dati restano su questo dispositivo. Per rispondere, i messaggi e ciò che serve al compagno vanno a questo server.';

  @override
  String petOpen(String name) {
    return 'La casa di $name';
  }

  @override
  String get petFeed => 'Dai da mangiare';

  @override
  String petTreats(int count) {
    return 'Premietti: $count';
  }

  @override
  String get petSectionCharacter => 'Personaggio';

  @override
  String get petSectionOutfit => 'Look';

  @override
  String get petSectionHome => 'Casa';

  @override
  String get petNone => 'Niente';

  @override
  String get petKindPebble => 'Sassolino';

  @override
  String get petKindCat => 'Gatto';

  @override
  String get petKindBunny => 'Coniglietto';

  @override
  String get petKindBear => 'Orso';

  @override
  String get petKindChick => 'Pulcino';

  @override
  String get accScarf => 'Sciarpa';

  @override
  String get accBowTie => 'Papillon';

  @override
  String get accGlasses => 'Occhiali';

  @override
  String get accRibbon => 'Fiocco';

  @override
  String get accCrown => 'Corona';

  @override
  String get accPartyHat => 'Cappellino da festa';

  @override
  String get homeTent => 'Tenda';

  @override
  String get homeMushroom => 'Casa fungo';

  @override
  String get homeCabin => 'Baita';

  @override
  String missionItemsDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Finisci $count cose',
      one: 'Finisci una cosa',
    );
    return '$_temp0';
  }

  @override
  String rewardTreats(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count premietti',
      one: '1 premietto',
    );
    return '$_temp0';
  }

  @override
  String interceptAttempt(int count) {
    return 'Tentativo $count di oggi';
  }

  @override
  String interceptLate(String name) {
    return 'È tardi. $name va a dormire, potresti farlo anche tu.';
  }

  @override
  String get breatheIn => 'Inspira';

  @override
  String get breatheOut => 'Espira';

  @override
  String petSleeping(String name) {
    return '$name sta dormendo. A domani.';
  }

  @override
  String get appsSearch => 'Cerca app';

  @override
  String get appsSectionTempting => 'Dove il tempo vola';

  @override
  String get appsSectionAll => 'Tutte le altre app';

  @override
  String appsGuarding(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count app sorvegliate',
      one: '1 app sorvegliata',
    );
    return '$_temp0';
  }

  @override
  String get appsNoMatch => 'Nessuna app con questo nome.';

  @override
  String widgetOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cose ancora da fare',
      one: '1 cosa ancora da fare',
    );
    return '$_temp0';
  }

  @override
  String get widgetAllDone => 'Per oggi è tutto fatto';

  @override
  String get widgetEmpty => 'Ancora niente in programma';

  @override
  String get widgetAddHint => 'Tocca per aggiungere una piccola cosa.';

  @override
  String get widgetRest => 'Ora riposa. Il telefono può aspettare.';

  @override
  String widgetWalked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rinunce oggi',
      one: '1 rinuncia oggi',
    );
    return '$_temp0';
  }

  @override
  String passTitle(String name) {
    return '$name tiene d\'occhio l\'ora';
  }

  @override
  String passBody(String name) {
    return 'Allo scadere del tempo, $name torna.';
  }

  @override
  String get passChannel => 'Conto alla rovescia dopo l\'apertura';

  @override
  String get petKindPuppy => 'Cagnolino';

  @override
  String get petKindFox => 'Volpe';

  @override
  String get petKindPenguin => 'Pinguino';

  @override
  String get petKindAxolotl => 'Axolotl';

  @override
  String get petKindCloud => 'Nuvola';

  @override
  String get petKindGhost => 'Fantasmino';

  @override
  String get petKindDrop => 'Gocciolina';

  @override
  String get obEggTitle => 'Scegli un uovo';

  @override
  String get obEggBody =>
      'Da ognuno nasce un amico diverso. Puoi cambiare quando vuoi.';

  @override
  String get obEggCta => 'Fallo schiudere';

  @override
  String get obHatchTap => 'Tocca l\'uovo';

  @override
  String obHatched(String kind) {
    return 'È uscito dall\'uovo: $kind!';
  }

  @override
  String get obFocusAsk => 'A cosa vorresti dedicare più tempo?';

  @override
  String get obFocusBody => 'Scegline quante vuoi.';

  @override
  String get obAreaSleep => 'Dormire bene';

  @override
  String get obAreaMove => 'Muovermi';

  @override
  String get obAreaLearn => 'Leggere e imparare';

  @override
  String get obAreaFocus => 'Lavorare concentrato';

  @override
  String get obAreaPeople => 'Le persone che amo';

  @override
  String get obAreaRest => 'Riposo e calma';

  @override
  String get obPlanTitle => 'Un piccolo piano per iniziare';

  @override
  String get obPlanBody =>
      'Piccolo apposta. Togli la spunta a ciò che non vuoi; puoi cambiarlo quando vuoi.';

  @override
  String get obHabitWater => 'Bere un bicchiere d\'acqua';

  @override
  String get obHabitSleep => 'Mettere via il telefono prima di dormire';

  @override
  String get obHabitMove => 'Camminare 10 minuti';

  @override
  String get obHabitLearn => 'Leggere 10 pagine';

  @override
  String get obHabitFocus => '25 minuti di concentrazione';

  @override
  String get obHabitPeople => 'Scrivere a una persona cara';

  @override
  String get obHabitRest => 'Respirare piano per un minuto';

  @override
  String obReadyTitle(String name) {
    return '$name c\'è!';
  }

  @override
  String obReadyBody(String name) {
    return '$name non ti manderà mai notifiche per richiamarti. Compare solo quando apri le app che hai scelto.';
  }

  @override
  String get settingsTheme => 'Aspetto';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Chiaro';

  @override
  String get themeDark => 'Scuro';

  @override
  String get settingsCompanion => 'Compagno';

  @override
  String get settingsChangeLook => 'Personaggio, look e casa';

  @override
  String get settingsAiServer => 'Indirizzo del server';

  @override
  String memoriesTitle(String name) {
    return 'Cosa ricorda $name';
  }

  @override
  String get memoriesEmpty =>
      'Ancora niente. Ciò che racconti in chat comparirà qui e potrai rimuovere quello che vuoi.';

  @override
  String chatActionExpense(String title) {
    return 'Spesa segnata: $title';
  }

  @override
  String chatActionUpdated(String title) {
    return 'Modificato: $title';
  }

  @override
  String chatActionDeleted(String title) {
    return 'Eliminato: $title';
  }

  @override
  String chatActionRemembered(String title) {
    return 'Memorizzato: $title';
  }

  @override
  String chatActionForgot(String title) {
    return 'Dimenticato: $title';
  }

  @override
  String get spendingTitle => 'Spese';

  @override
  String get spendingToday => 'Speso oggi';

  @override
  String get spendingHint => 'caffè 4,50';

  @override
  String get spendingAdd => 'Segna spesa';

  @override
  String get spendingNeedAmount => 'Scrivi cos\'era e quanto';

  @override
  String get spendingEmptyTitle => 'Nessuna spesa questo mese';

  @override
  String get spendingEmptyBody =>
      'Scrivi cosa hai comprato e quanto, in una riga.';

  @override
  String get catFood => 'Cibo e bevande';

  @override
  String get catTransport => 'Trasporti';

  @override
  String get catShopping => 'Shopping';

  @override
  String get catBills => 'Bollette';

  @override
  String get catFun => 'Svago';

  @override
  String get catHealth => 'Salute';

  @override
  String get catOther => 'Altro';

  @override
  String get walletTitle => 'Portafoglio';

  @override
  String get walletEmptyTitle => 'Il portafoglio è vuoto';

  @override
  String get walletEmptyBody =>
      'Conserva qui foto di documenti, biglietti o appunti e ritrovale per nome.';

  @override
  String get walletCamera => 'Scatta foto';

  @override
  String get walletGallery => 'Scegli foto';

  @override
  String get walletNameLabel => 'Dai un nome alla foto';

  @override
  String get walletNameHint => 'Carta d\'identità, fronte';

  @override
  String get walletSearch => 'Cerca per nome';

  @override
  String get walletDeleteQuestion =>
      'Eliminare questa foto dal portafoglio? Non si potrà recuperare.';

  @override
  String get walletPrivate =>
      'Le foto restano in questa app, su questo telefono. Non vengono mai inviate all\'AI.';

  @override
  String get sectionToday => 'Oggi';

  @override
  String get tagTodo => 'Da fare';

  @override
  String get voiceStart => 'Parla';

  @override
  String get voiceListening => 'Ti ascolto…';

  @override
  String get voiceTapToSpeak => 'Tocca il microfono per parlare';

  @override
  String get voiceAutoSend => 'Si invia da solo quando smetti di parlare';

  @override
  String get voiceStop => 'Smetti di ascoltare';

  @override
  String get voiceUnavailable =>
      'Input vocale non disponibile. Controlla il permesso del microfono.';

  @override
  String get settingsCurrency => 'Valuta';

  @override
  String get settingsCalendar => 'Calendario';

  @override
  String get settingsLunar => 'Mostra la data lunare';

  @override
  String lunarDate(int day, String month) {
    return '$day/$month lunare';
  }

  @override
  String lunarLeapMonth(int month) {
    return '$month (intercalare)';
  }

  @override
  String get expensePhotoAdd => 'Aggiungi foto';

  @override
  String get expensePhotoRemove => 'Rimuovi foto';

  @override
  String get expenseScan => 'Scansiona scontrino';

  @override
  String get expenseScanning => 'Leggo lo scontrino…';

  @override
  String get expenseScanFailed =>
      'Non riesco a leggere il totale. Scrivilo tu.';

  @override
  String get expenseScanNoServer =>
      'Per scansionare serve il compagno AI. Collegalo nelle Impostazioni.';

  @override
  String get expenseScanError =>
      'AI non raggiungibile. La foto è comunque allegata.';

  @override
  String get spendingDayEmpty => 'nessuna spesa';

  @override
  String get composerShortcuts => 'Scorciatoie';

  @override
  String get chatNewDay => 'Oggi · ogni giorno inizia una nuova chat';

  @override
  String get voiceNoSpeech => 'Non ho sentito nulla. Riprova.';

  @override
  String get voiceNoPermission =>
      'Il microfono non è consentito. Attivalo nelle impostazioni del telefono.';

  @override
  String get voiceLanguage =>
      'Questo telefono non ha ancora il riconoscimento vocale per questa lingua.';

  @override
  String get voiceNetwork => 'Il riconoscimento vocale richiede la rete.';

  @override
  String get walletCardLocal => 'Solo su questo telefono';

  @override
  String get settingsScene => 'Paesaggio';

  @override
  String get sceneAuto => 'Automatico';

  @override
  String get sceneHills => 'Colline verdi';

  @override
  String get sceneRice => 'Risaie';

  @override
  String get sceneBeach => 'Spiaggia';

  @override
  String get sceneMountains => 'Montagne';

  @override
  String get sceneCity => 'Città';

  @override
  String walletCardKeeper(String name) {
    return 'Custodito da $name';
  }

  @override
  String walletCardCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count foto',
      one: '1 foto',
      zero: 'Ancora nessuna foto',
    );
    return '$_temp0';
  }

  @override
  String get summaryMinutesLabel => 'minuti aperti';

  @override
  String get alarmChip => 'Sveglia';

  @override
  String get alarmBody =>
      'Suona finché non fai quello che hai scelto qui sotto.';

  @override
  String get alarmChannelName => 'Sveglie';

  @override
  String get alarmDone => 'Ci sei. Ben fatto!';

  @override
  String get alarmContinue => 'Inizia la giornata';

  @override
  String get alarmWrong => 'Non è quello. Riprova.';

  @override
  String get repeatEveryDay => 'Ogni giorno';

  @override
  String get repeatRestDays => 'Tocca una data per riposare';

  @override
  String get focusTitle => 'Focus';

  @override
  String get focusStart => 'Inizia';

  @override
  String get focusStop => 'Ferma';

  @override
  String get focusStopQuestion => 'Fermare la sessione?';

  @override
  String get focusAgain => 'Ancora una';

  @override
  String get focusLeftTitle => 'La sessione è finita prima';

  @override
  String get focusPrinciple =>
      'Se passi a un\'altra app per più di 15 secondi, la sessione termina. Bloccare il telefono va bene. Le app in pausa restano chiuse fino allo scadere del tempo.';

  @override
  String interceptWaitClock(String time) {
    return 'Aspetta $time';
  }

  @override
  String interceptMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String alarmHint(int count) {
    return '$count risposte giuste fermano la suoneria';
  }

  @override
  String repeatRestCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni di riposo',
      one: '1 giorno di riposo',
    );
    return '$_temp0';
  }

  @override
  String focusMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String focusDoneTitle(int minutes) {
    return '$minutes minuti di focus, fatti';
  }

  @override
  String focusToday(int sessions, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      sessions,
      locale: localeName,
      other: '$sessions sessioni',
      one: '1 sessione',
    );
    return 'Oggi: $_temp0 · $minutes min';
  }

  @override
  String get awakeTitle => 'Ti sei alzato?';

  @override
  String get awakeBody =>
      'Tocca per dire sì. Altrimenti la sveglia suona di nuovo tra 2 minuti.';

  @override
  String get awakeAction => 'Sono in piedi';

  @override
  String get alarmTest => 'Prova';

  @override
  String get alarmTestBanner => 'Solo una prova · non suona nulla';

  @override
  String get alarmEmergency => 'Emergenza: tieni premuto 5 secondi';

  @override
  String get alarmAskLater =>
      'Tra 5 minuti ti chiederò se sei davvero in piedi.';

  @override
  String get settingsLimits => 'Limiti e sveglie';

  @override
  String get settingsOpenLimit => 'Aperture al giorno per le app in pausa';

  @override
  String get settingsOpenLimitOff => 'Nessun limite';

  @override
  String get settingsAskAwake => 'Chiedi di nuovo dopo la sveglia';

  @override
  String get settingsAskAwakeHint =>
      'Dopo 5 minuti: \"Ti sei alzato?\" Senza risposta la sveglia suona ancora.';

  @override
  String interceptTimeUp(int minutes) {
    return 'I tuoi $minutes minuti sono finiti';
  }

  @override
  String interceptLimitReached(int count) {
    return 'Oggi $count aperture: è il limite che hai scelto. A domani.';
  }

  @override
  String get interceptFocusing => 'Sessione focus in corso';

  @override
  String get interceptFocusTitle => 'Questa app si apre a fine sessione';

  @override
  String get interceptBackToFocus => 'Torna al focus';

  @override
  String get calendarTitle => 'Calendario';

  @override
  String get calendarAdd => 'Aggiungi un giorno da ricordare';

  @override
  String get calendarUpcoming => 'In arrivo';

  @override
  String get calendarNothing =>
      'Ancora niente. Tocca + per aggiungere un giorno da ricordare.';

  @override
  String get calendarNoJournal => 'In questo giorno non è stato scritto nulla.';

  @override
  String calendarSpent(String amount) {
    return 'Spesi $amount';
  }

  @override
  String calendarFocus(int minutes) {
    return '$minutes min di focus';
  }

  @override
  String get eventTitleHint =>
      'Cos\'è? La ricorrenza del nonno, un compleanno…';

  @override
  String get eventSolar => 'Solare';

  @override
  String get eventLunar => 'Lunare';

  @override
  String get eventDay => 'Giorno';

  @override
  String get eventMonth => 'Mese';

  @override
  String get eventYearly => 'Ogni anno';

  @override
  String get eventRemind => 'Ricordamelo';

  @override
  String get eventRemindOnDay => 'Il giorno stesso';

  @override
  String eventRemindDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days giorni prima',
      one: '1 giorno prima',
    );
    return '$_temp0';
  }

  @override
  String get eventTime => 'Ora';

  @override
  String get eventToday => 'Oggi';

  @override
  String get eventTomorrow => 'Domani';

  @override
  String eventInDays(int days) {
    return 'tra $days giorni';
  }

  @override
  String chatActionEvent(String label) {
    return 'In calendario: $label';
  }

  @override
  String interceptEmergency(int left) {
    String _temp0 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other: 'Emergenza · $left rimaste oggi',
      one: 'Emergenza · 1 rimasta oggi',
    );
    return '$_temp0';
  }

  @override
  String get interceptEmergencyTitle => 'Usare un pass d\'emergenza?';

  @override
  String interceptEmergencyBody(int minutes, int left) {
    return 'Pass d\'emergenza rimasti oggi: $left. Si apre subito per $minutes minuti.';
  }

  @override
  String get interceptEmergencyConfirm => 'Apri ora';

  @override
  String interceptOpenShort(int minutes) {
    return 'Apri $minutes min';
  }

  @override
  String get interceptEmergencyAdvice =>
      'È davvero urgente? Quasi tutto può aspettare cinque minuti.|Ogni scorciatoia rende più facile la prossima. Non farne un\'abitudine.|Hai messo questa pausa per un motivo. Non saltarla se non è necessario.|Il te di domani preferirebbe che tu aspettassi.|Questa porta è per le vere emergenze, non per la noia.|Prova ad aspettare: è più breve di quanto sembri.';

  @override
  String get settingsStrictness => 'Quanto severo';

  @override
  String settingsStrictnessHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count pass d\'emergenza al giorno aprono subito un\'app in pausa.',
      one: '1 pass d\'emergenza al giorno apre subito un\'app in pausa.',
      zero: 'Nessun pass d\'emergenza: ogni apertura aspetta.',
    );
    return '$_temp0';
  }

  @override
  String get strictnessGentle => 'Morbido';

  @override
  String get strictnessBalanced => 'Equilibrato';

  @override
  String get strictnessStrict => 'Severo';

  @override
  String get strictnessLocked => 'Bloccato';

  @override
  String get undo => 'Annulla';

  @override
  String deleteQuestion(String title) {
    return 'Eliminare “$title”?';
  }

  @override
  String eventDeleted(String title) {
    return '“$title” eliminato';
  }

  @override
  String get calendarAddToDay => 'Aggiungi a questo giorno';

  @override
  String get calendarHoldHint =>
      'Tieni premuto un giorno per aggiungere qualcosa';

  @override
  String get eventTitleLabel => 'Nome';

  @override
  String get eventYear => 'Anno';

  @override
  String get eventAllDay => 'Tutto il giorno';

  @override
  String get eventOtherTime => 'Altro';

  @override
  String get eventPassed => 'Quel giorno è già passato';

  @override
  String get eventPresetMemorial => 'Ricorrenza';

  @override
  String get eventPresetBirthday => 'Compleanno';

  @override
  String get eventPresetAnniversary => 'Anniversario';

  @override
  String get eventPresetAppointment => 'Appuntamento';

  @override
  String get walletScreenTitle => 'Portafoglio';

  @override
  String get walletMoneyTab => 'Soldi';

  @override
  String get walletPapersTab => 'Documenti';

  @override
  String get chatMenu => 'Menu chat';

  @override
  String get chatHistory => 'Chat precedenti';

  @override
  String get chatHistoryEmpty =>
      'Ancora nessuna chat precedente. La chat di ogni giorno sarà salvata qui da domani.';

  @override
  String get chatSettings => 'Impostazioni';

  @override
  String get walletEditPhoto => 'Ritaglia e ruota';

  @override
  String get chatThinkingWords =>
      'Penso|Rifletto|Cucino|Pondero|Preparo|Mescolo|Rimugino|Frugo|Faccio sobbollire|Unisco i puntini';

  @override
  String get walletLocked => 'I documenti sono bloccati';

  @override
  String get walletUnlock => 'Sblocca';

  @override
  String get walletUnlockTitle => 'Sblocca i tuoi documenti';

  @override
  String get voiceMute => 'Non leggere ad alta voce';

  @override
  String get voiceUnmute => 'Leggi le risposte ad alta voce';

  @override
  String get tourDay => 'La tua giornata';

  @override
  String get tourDayBody =>
      'Cose da fare e piccole abitudini in un\'unica lista.';

  @override
  String get tourScroll => 'Scrolla meno';

  @override
  String get tourScrollBody =>
      'Una pausa prima delle app che ti mangiano il tempo.';

  @override
  String get tourMoney => 'Soldi e date';

  @override
  String get tourMoneyBody =>
      'Segna le spese. Non perdere mai un giorno importante.';

  @override
  String get tourChat => 'Basta una riga';

  @override
  String get tourChatBody =>
      'Scrivi o di’ «caffè 2 €» o «chiamare mamma alle 9» ed è a posto.';

  @override
  String obTrialTitle(int days) {
    return '$days giorni, tutto aperto';
  }

  @override
  String get obTrialBody => 'Nessuna carta. Nessun addebito automatico.';

  @override
  String obTrialCta(int days) {
    return 'Inizia i $days giorni gratis';
  }

  @override
  String obTrialThen(String price) {
    return 'Poi da $price al mese. Vedi i piani';
  }

  @override
  String get trialToday => 'Oggi';

  @override
  String get trialTodayBody => 'È tutto aperto.';

  @override
  String trialDay(int day) {
    return 'Giorno $day';
  }

  @override
  String get trialNoteBody => 'Un discreto avviso nell\'app. Nessuna notifica.';

  @override
  String get trialEndBody => 'Scegli un piano per continuare, o fermati qui.';

  @override
  String get planTitle => 'Il tuo piano';

  @override
  String get planPro => 'Socius Pro';

  @override
  String get planProBody => 'Grazie. È tutto aperto.';

  @override
  String planTrialLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni gratis rimasti',
      one: 'Ultimo giorno gratis',
      zero: 'Giorni gratis finiti',
    );
    return '$_temp0';
  }

  @override
  String get planTrialBody =>
      'Fino ad allora è tutto aperto. Scegli un piano quando vuoi.';

  @override
  String get planTrialOver => 'I tuoi giorni gratis sono finiti';

  @override
  String planTrialOverBody(String name) {
    return 'Tutto ciò che hai salvato è ancora qui da leggere. Scegli un piano per aggiungere altro e rimettere $name davanti alle tue app.';
  }

  @override
  String get planYearly => 'Annuale';

  @override
  String get planMonthly => 'Mensile';

  @override
  String planPerYear(String price) {
    return '$price all\'anno';
  }

  @override
  String planPerMonth(String price) {
    return '$price al mese';
  }

  @override
  String planSave(int percent) {
    return 'Risparmi $percent%';
  }

  @override
  String get planContinueYearly => 'Continua con l\'annuale';

  @override
  String get planContinueMonthly => 'Continua con il mensile';

  @override
  String get planRenewNote =>
      'Si rinnova finché non annulli. Annulla quando vuoi nello store.';

  @override
  String get planRestore => 'Ripristina acquisti';

  @override
  String get planRestoreNone => 'Nessun acquisto trovato su questo account.';

  @override
  String get planStoreUnavailable => 'Lo store non è disponibile al momento.';

  @override
  String get planFailed =>
      'Acquisto non riuscito. Non è stato addebitato nulla.';

  @override
  String get planSeePlans => 'Vedi i piani';

  @override
  String get quickNoticeTitle => 'Nota rapida';

  @override
  String get quickNoticeBody =>
      'Scrivi «caffè 2 €» o «chiamare mamma domani alle 9»';

  @override
  String get quickNoticeAction => 'Scrivi';

  @override
  String get quickNoticeHint => 'Spesa o cosa da fare';

  @override
  String get settingsQuickNotice => 'Nota rapida nelle notifiche';

  @override
  String get settingsQuickNoticeHint =>
      'Una riga fissa e discreta per annotare una spesa o una cosa da fare senza aprire l\'app.';

  @override
  String get chatQuickNoted => 'Annotato.';

  @override
  String get settingsGeneral => 'Generali';

  @override
  String get settingsLook => 'Aspetto';

  @override
  String get itemDay => 'Giorno';

  @override
  String get chatQuickKept =>
      'Ora non riesco a connettermi. L\'ho tenuto da parte e lo guardo appena torno online.';

  @override
  String levelOpens(int count) {
    return 'Aperture al giorno: $count';
  }

  @override
  String get levelOpensNone => 'Aperture al giorno: senza limite';

  @override
  String levelFirstWait(String time) {
    return 'Prima attesa: $time';
  }

  @override
  String levelPasses(int count) {
    return 'Aperture urgenti al giorno: $count';
  }

  @override
  String get levelWaitGrows => 'Ogni apertura allunga l’attesa successiva.';

  @override
  String dodgeRemoveWarning(String app) {
    return '$app è fuori dalla lista. Se torna entro un giorno, le attese raddoppiano.';
  }

  @override
  String dodgeCaught(String app, int factor) {
    return '$app è tornata in lista dopo una pausa. Attese ×$factor per 24 ore.';
  }

  @override
  String interceptPenalty(int factor) {
    return 'Attese ×$factor per ora: un’app in pausa è stata tolta dalla lista e rimessa.';
  }

  @override
  String get noticesTitle => 'Notifiche';

  @override
  String get noticesEmpty => 'Niente di nuovo.';

  @override
  String get noticesClear => 'Cancella tutto';

  @override
  String noticeDodgeTitle(int factor) {
    return 'Attese ×$factor';
  }

  @override
  String noticeDodgeBody(String app) {
    return '$app è stata tolta dalla lista e rimessa. Le attese restano più lunghe per 24 ore.';
  }

  @override
  String get noticeQuickImportedTitle => 'Salvato dalla notifica';

  @override
  String get noticeQuickReviewedTitle => 'Righe offline controllate';

  @override
  String noticeLines(int count) {
    return 'Righe: $count';
  }

  @override
  String get appsHistory => 'Cronologia della lista';

  @override
  String appsHistoryAdded(String app) {
    return '$app aggiunta';
  }

  @override
  String appsHistoryRemoved(String app) {
    return '$app tolta';
  }

  @override
  String appsHistoryCount(int count) {
    return 'Elementi in pausa cambiati a $count';
  }

  @override
  String get itemLate => 'In ritardo';

  @override
  String get todayDone => 'Fatto';

  @override
  String get appsGuardingNone => 'Nessuna app scelta';

  @override
  String get appsGuardingHint =>
      'Attiva le app che ti fanno perdere tempo. Compaiono qui; toccane una per toglierla.';

  @override
  String get settingsSounds => 'Suoni';

  @override
  String get planHeroTitle => 'Riprenditi il tempo dai social';

  @override
  String get planHeroPause =>
      'Una pausa prima di ogni apertura, per scegliere invece di scivolarci dentro';

  @override
  String get planHeroLimit =>
      'Un limite giornaliero di aperture, con attese che crescono ogni volta';

  @override
  String get planHeroLevels =>
      'Quattro livelli di rigore, da delicato a bloccato';

  @override
  String get planStatWalks => 'volte che hai rinunciato';

  @override
  String get planStatQuiet => 'giorni senza scorrere';

  @override
  String get planAlso =>
      'Incluso anche: cose da fare, abitudini, spese, calendario e note.';

  @override
  String get chatErrorLimit =>
      'Per ora ho finito le risposte con IA. Le righe con @ funzionano ancora.';

  @override
  String get chatErrorLimitPlans => 'Vedi i piani per averne di più';

  @override
  String get chatErrorEmpty =>
      'Non sono riuscito a rispondere. Prova a dirlo in un altro modo.';

  @override
  String get expenseNote => 'Che cosa';

  @override
  String get expenseAmount => 'Importo';

  @override
  String get planPending =>
      'Il pagamento è in attesa di conferma. Pro si apre da solo appena va a buon fine.';

  @override
  String get planLoading => 'Recupero dei prezzi dallo store…';

  @override
  String get planPricesFailed =>
      'Non è stato possibile caricare i prezzi. Controlla la connessione e riprova.';

  @override
  String get planRetry => 'Riprova';

  @override
  String get planTerms => 'Termini';

  @override
  String get planPrivacy => 'Privacy';

  @override
  String get planManage => 'Gestisci o annulla il piano';

  @override
  String planStartFree(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Inizia $n giorni gratis',
      one: 'Inizia 1 giorno gratis',
    );
    return '$_temp0';
  }

  @override
  String get planPopular => 'Il più scelto';

  @override
  String planNoteTrial(int n, String date, String price) {
    return '$n giorni gratis. Primo addebito il $date: $price. Si rinnova finché non annulli. Annulla quando vuoi nello store.';
  }

  @override
  String planNoteNow(String price) {
    return 'Primo addebito oggi: $price. Si rinnova finché non annulli. Annulla quando vuoi nello store.';
  }

  @override
  String get planSoFar => 'Cosa hai fatto finora';

  @override
  String get planStatDone => 'cose fatte';

  @override
  String get planStatBlooms => 'giorni in fiore';

  @override
  String obOfferTitleApps(String name, String apps) {
    return '$name ti aiuta a scorrere meno su $apps e a portare a termine le cose ogni giorno';
  }

  @override
  String obOfferTitle(String name) {
    return '$name ti aiuta a scorrere meno e a portare a termine le cose ogni giorno';
  }

  @override
  String obOfferTwo(String first, String second) {
    return '$first e $second';
  }

  @override
  String get obOfferFree => 'Oggi: gratis';

  @override
  String obOfferCharge(String date) {
    return '$date: primo addebito';
  }

  @override
  String obOfferNote(int day) {
    return 'Giorno $day: un promemoria nell\'app';
  }

  @override
  String obOfferChoose(int day) {
    return 'Giorno $day: scegli un piano o ti fermi';
  }

  @override
  String get alarmMissionTitle => 'Come spegnerla';

  @override
  String get alarmMissionBody =>
      'Scegli cosa fare prima che la sveglia taccia. Se i rompicapi non fanno per te, scegli quella facile.';

  @override
  String get missionHold => 'Tieni premuto';

  @override
  String missionHoldBody(int seconds) {
    return 'Tieni premuto un grande pulsante per $seconds secondi. Senza pensare a niente.';
  }

  @override
  String get missionShake => 'Scuoti il telefono';

  @override
  String missionShakeBody(int count) {
    return 'Scuotilo $count volte.';
  }

  @override
  String get missionSteps => 'Cammina';

  @override
  String missionStepsBody(int count) {
    return 'Fai $count passi con il telefono in mano.';
  }

  @override
  String get missionMatch => 'Abbina l’immagine';

  @override
  String missionMatchBody(int count) {
    return 'Tocca l’immagine uguale, $count volte. Niente numeri, niente parole.';
  }

  @override
  String get missionMath => 'Calcoli';

  @override
  String missionMathBody(int count) {
    return 'Risolvi $count calcoli. Scegli la difficoltà.';
  }

  @override
  String get missionMathEasy => 'Facile';

  @override
  String get missionMathMedium => 'Medio';

  @override
  String get missionMathHard => 'Difficile';

  @override
  String get missionScan => 'Scansiona un codice';

  @override
  String get missionScanBody =>
      'Scansiona un codice a barre o QR che hai scelto, per esempio quello del dentifricio. Funziona senza internet.';

  @override
  String get missionScanChoose => 'Scegli il codice';

  @override
  String get missionScanChange => 'Cambia codice';

  @override
  String get missionScanSaved => 'Codice salvato';

  @override
  String get missionScanPrompt =>
      'Inquadra il codice a barre o QR che vuoi usare.';

  @override
  String get missionScanNoCamera =>
      'Impossibile usare la fotocamera. Consentila nelle impostazioni del telefono o scegli un altro modo.';

  @override
  String get missionTry => 'Provalo ora';

  @override
  String get alarmHoldButton => 'Tieni premuto per fermare';

  @override
  String get alarmHoldHint =>
      'Tieni il dito sul pulsante finché l’anello non è pieno';

  @override
  String get alarmShakeHint => 'Scuoti il telefono';

  @override
  String get alarmStepsHint => 'Alzati e cammina';

  @override
  String get alarmMatchHint => 'Tocca l’immagine uguale';

  @override
  String get alarmScanHint => 'Scansiona il codice che hai scelto';

  @override
  String get alarmScanWrong => 'È un codice diverso';

  @override
  String get alarmCantDo => 'Ora non posso farlo';

  @override
  String get alarmFallback => 'Passato all’abbinamento di immagini.';

  @override
  String get alarmEased => 'Reso un po’ più facile.';

  @override
  String alarmCount(int done, int total) {
    return '$done di $total';
  }

  @override
  String get alarmRepeatNote =>
      'Su questo iPhone la sveglia ti avvisa più volte di fila invece di suonare senza fine.';

  @override
  String get settingsAlarmMission => 'Spegnere le sveglie';

  @override
  String get wakeTitle => 'Sveglia e alzata';

  @override
  String wakeStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni di fila in piedi in orario',
      one: '1 giorno in piedi in orario',
      zero: 'Ancora nessun giorno in orario',
    );
    return '$_temp0';
  }

  @override
  String get wakeEmpty => 'Qui compariranno le sveglie a cui rispondi.';

  @override
  String wakeUpIn(String time) {
    return 'In piedi in $time';
  }

  @override
  String get wakeEmergency => 'Fermata per emergenza';

  @override
  String get obAlarmTitle => 'Come vuoi spegnere le sveglie?';

  @override
  String get obAlarmBody =>
      'La sveglia suona finché non fai una piccola cosa. Scegli quella adatta a te; puoi cambiarla quando vuoi.';

  @override
  String get widgetSpendToday => 'Oggi';

  @override
  String get widgetSpendMonth => 'Questo mese';

  @override
  String get widgetQuickExpense => 'Spesa';

  @override
  String get widgetQuickTodo => 'Da fare';

  @override
  String get widgetQuickVoice => 'Parla';

  @override
  String journeyTitle(String name) {
    return 'I viaggi di $name';
  }

  @override
  String journeyHomeHint(String name) {
    return 'Finisci la lista di oggi o fai fiorire la pianta e $name parte per un viaggio.';
  }

  @override
  String journeyDoneToday(String name) {
    return '$name è già uscito oggi. Domani un altro viaggio.';
  }

  @override
  String journeyAway(String name, String time) {
    return '$name è in gita. Torna alle $time con una storia per te';
  }

  @override
  String journeyBack(String name) {
    return '$name è tornato con una storia';
  }

  @override
  String get journeyHear => 'Ascolta la storia';

  @override
  String journeyFound(String name, String thing) {
    return '$name ha portato: $thing';
  }

  @override
  String get journeyJustListen => 'Ascolta e basta';

  @override
  String get journeyStageBaby => 'Cucciolo';

  @override
  String get journeyStageSmall => 'Piccolino';

  @override
  String get journeyStageBig => 'Grandicello';

  @override
  String get journeyStageGrown => 'Adulto';

  @override
  String journeyGrow(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ancora $count viaggi e $name cresce',
      one: 'Ancora 1 viaggio e $name cresce',
    );
    return '$_temp0';
  }

  @override
  String journeyGrownUp(String name) {
    return '$name è diventato grande';
  }

  @override
  String journeyTrips(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count viaggi',
      one: '1 viaggio',
      zero: 'Ancora nessun viaggio',
    );
    return '$_temp0';
  }

  @override
  String get traitCurious => 'Curioso';

  @override
  String get traitCalm => 'Calmo';

  @override
  String get traitPlayful => 'Giocherellone';

  @override
  String get traitCaring => 'Premuroso';

  @override
  String get traitBrave => 'Coraggioso';

  @override
  String get journeyCharacter => 'Carattere';

  @override
  String journeyCharacterEmpty(String name) {
    return 'Rispondi alle domande di $name e il suo carattere prenderà forma.';
  }

  @override
  String journeyBook(int count, int total) {
    return 'Scoperte · $count di $total';
  }

  @override
  String get journeyUnknown => 'Non ancora trovato';

  @override
  String journeyEnergy(int count, int max) {
    return 'Pasti per il viaggio · $count di $max';
  }

  @override
  String journeyEnergyHint(String name) {
    return 'Con la pancia piena, $name va più lontano e trova cose più rare.';
  }

  @override
  String get tale0 =>
      'Ho seguito una fila di formiche fino al formicaio. Portano cose dieci volte più grandi di loro e non si lamentano mai.';

  @override
  String get tale1 =>
      'Mi sono seduto allo stagno finché una rana si è fidata e si è seduta con me. Nessuna parola. Perfetto.';

  @override
  String get tale2 =>
      'Il vento mi ha fatto girare e mi sono perso un po\'. Poi ho visto la nostra collina ed è tornato tutto a posto.';

  @override
  String get tale3 =>
      'Ho incontrato una lumaca che andava dalla mia parte. Abbiamo fatto una gara. Non dico chi ha vinto.';

  @override
  String get tale4 =>
      'Pioveva, così ho aspettato sotto una grande foglia ad ascoltare. La pioggia suona diversa su ogni foglia.';

  @override
  String get tale5 =>
      'Sono salito sul masso più alto che ho trovato. Da lassù un giorno intero sembra piccolo e fattibile.';

  @override
  String get tale6 =>
      'Un uccellino mi ha insegnato tre note della sua canzone. Ho provato per tutta la strada di casa.';

  @override
  String get tale7 =>
      'Ho trovato un posto con l\'erba così morbida che quasi mi addormentavo. Un giorno te lo mostro.';

  @override
  String get tale8 =>
      'Ho aiutato uno scarabeo a rimettersi in piedi. Se n\'è andato senza dire grazie, ma va bene così.';

  @override
  String get tale9 =>
      'Guardavo le nuvole, e una era identica a te quando finisci la tua lista.';

  @override
  String get tale10 =>
      'Ho attraversato il ruscello sui sassi. Il terzo traballava. Sono andato lo stesso.';

  @override
  String get tale11 =>
      'Ho camminato finché la luce è diventata dorata, e poi volevo solo tornare a casa a raccontartelo.';

  @override
  String get find0 => 'Un sassolino liscio di fiume';

  @override
  String get find1 => 'Una piuma';

  @override
  String get find2 => 'Una ghianda';

  @override
  String get find3 => 'Un quadrifoglio';

  @override
  String get find4 => 'Una conchiglia';

  @override
  String get find5 => 'Una pigna';

  @override
  String get find6 => 'Un bottone rosso';

  @override
  String get find7 => 'Un fiore secco';

  @override
  String get find8 => 'Una lanterna piccina';

  @override
  String get find9 => 'Una mappa senza un angolo';

  @override
  String get find10 => 'Un sasso a forma di stella';

  @override
  String get find11 => 'Un barattolo di nebbia del mattino';

  @override
  String get find12 => 'Un campanellino d\'argento';

  @override
  String get find13 => 'Una foglia diventata pietra';

  @override
  String get find14 => 'Una bussola che indica casa';

  @override
  String get find15 => 'Una biglia con dentro una galassia';

  @override
  String get ask0 =>
      'Se trovi un sentiero sconosciuto, lo segui o ti fermi prima a guardare?';

  @override
  String get ask0a => 'La seguo';

  @override
  String get ask0b => 'Guardo prima';

  @override
  String get ask1 =>
      'Cosa rende più bella una bella giornata: un gioco buffo o una gentilezza per qualcuno?';

  @override
  String get ask1a => 'Un gioco buffo';

  @override
  String get ask1b => 'Una gentilezza';

  @override
  String get ask2 =>
      'Quando qualcosa fa un po\' paura, vai lo stesso o aspetti il momento giusto?';

  @override
  String get ask2a => 'Vado lo stesso';

  @override
  String get ask2b => 'Aspetto un po\'';

  @override
  String get ask3 =>
      'Con un\'ora libera, impareresti qualcosa di nuovo o giocheresti e basta?';

  @override
  String get ask3a => 'Imparare';

  @override
  String get ask3b => 'Solo giocare';

  @override
  String get ask4 =>
      'Un amico ha una brutta giornata. Gli resti vicino o vai a risolvere il problema?';

  @override
  String get ask4a => 'Resto vicino';

  @override
  String get ask4b => 'Vado a risolvere';

  @override
  String get ask5 =>
      'Come ti piacciono le serate: tranquille o piene di allegria?';

  @override
  String get ask5a => 'Tranquille';

  @override
  String get ask5b => 'Allegre';

  @override
  String get guardOffTitle => 'La pausa delle app si è fermata';

  @override
  String get guardOffBody =>
      'Il permesso è stato disattivato. Tocca per riattivarlo.';

  @override
  String get reminderNoPermission =>
      'Salvato, ma le notifiche di questa app sono disattivate e il promemoria non può suonare. Attivale nelle impostazioni del telefono.';

  @override
  String get widgetGuardTitle => 'Social oggi';

  @override
  String get widgetGuardSaved => 'risparmiato';

  @override
  String get widgetGuardWaited => 'atteso';

  @override
  String get widgetGuardWalks => 'rinunce';

  @override
  String get widgetGuardOpens => 'aperture';

  @override
  String get widgetUnitMin => ' min';

  @override
  String get widgetUnitHour => ' h';

  @override
  String progressLess(String time) {
    return '$time in meno di ieri a quest’ora';
  }

  @override
  String progressMore(String time) {
    return '$time in più di ieri a quest’ora';
  }

  @override
  String get progressSame => 'Come ieri a quest’ora';

  @override
  String get rewardNewOutfit => 'Nuovo look';

  @override
  String get rewardNewHome => 'Nuova casa';

  @override
  String get rewardTreatsEarned => 'Premietti guadagnati';

  @override
  String rewardGrew(String name) {
    return '$name è cresciuto';
  }

  @override
  String rewardOutfitUse(String name) {
    return '$name può indossarlo subito. Cambialo quando vuoi nella sua stanza.';
  }

  @override
  String rewardHomeUse(String name) {
    return 'Ora è nel giardino di $name, anche nella schermata principale dell\'app.';
  }

  @override
  String rewardTreatsUse(String name) {
    return 'I premietti sono il cibo di $name. Ben nutrito, parte in viaggio e cresce.';
  }

  @override
  String rewardGrewUse(String name) {
    return 'Ogni viaggio fa crescere un po’ $name.';
  }

  @override
  String get rewardWear => 'Indossalo ora';

  @override
  String get rewardMoveIn => 'Trasloca';

  @override
  String rewardFeed(String name) {
    return 'Dai da mangiare a $name';
  }

  @override
  String get rewardNice => 'Bello!';

  @override
  String get settingsLiveDay => 'Oggi nella Dynamic Island';

  @override
  String get settingsLiveDayHint =>
      'Tiene ciò che ti resta da fare oggi sulla schermata di blocco e nella Dynamic Island, con pulsanti per annotare una spesa o aggiungere una cosa da fare.';

  @override
  String liveFocusBody(String name) {
    return 'Metti giù il telefono. $name fa la guardia.';
  }

  @override
  String get liveFocusDone => 'Sessione terminata';

  @override
  String shieldLimitReached(String count) {
    return 'Hai usato le $count aperture di oggi. Si riaprirà domani.';
  }

  @override
  String get liveTick => 'Fatto';

  @override
  String journeyWidgetAway(String name) {
    return '$name è in esplorazione';
  }

  @override
  String get alarmKitTitle => 'È ora di alzarsi';

  @override
  String get alarmKitOpen => 'Spegni in Socius';

  @override
  String get alarmKitUsage =>
      'Socius fa suonare le tue sveglie anche quando il telefono è in silenzioso o in una full immersion.';

  @override
  String get settingsDataTitle => 'I tuoi dati';

  @override
  String get settingsExport => 'Esporta i miei dati';

  @override
  String get settingsExportHint =>
      'Un file con la tua lista, note, spese e calendario, da conservare o spostare altrove.';

  @override
  String get settingsDelete => 'Elimina tutti i miei dati';

  @override
  String get settingsDeleteHint =>
      'Rimuove tutto ciò che questa app conserva su questo telefono.';

  @override
  String get settingsDeleteQuestion => 'Eliminare tutto?';

  @override
  String get settingsDeleteBody =>
      'La lista, le note, le spese, il calendario, il giardino e il compagno verranno rimossi da questo telefono. Non si può annullare. L\'eventuale piano a pagamento non viene disdetto.';

  @override
  String get settingsDeleteConfirm => 'Elimina tutto';

  @override
  String get settingsDeleteDone =>
      'È stato eliminato tutto. Chiudi l\'app e riaprila per ricominciare da capo.';

  @override
  String get settingsSupport => 'Contatta l\'assistenza';

  @override
  String settingsVersion(String version) {
    return 'Versione $version';
  }

  @override
  String get expenseDeleted => 'Spesa eliminata';

  @override
  String get homeAllNotes => 'Tutte le note';

  @override
  String get notesSearchHint => 'Cerca note';

  @override
  String get notesEmpty => 'Ancora nessuna nota.';

  @override
  String get notesNoMatch => 'Nessun risultato.';

  @override
  String get noteDeleted => 'Nota eliminata';

  @override
  String get iconNames =>
      'Acqua|Libro|Camminata|Corsa|Calma|Sonno|Meno telefono|Cibo|Zampa|Coniglio|Uccellino|Ape|Foglia|Sole|Cuore|Stella|Studio|Scrittura|Lavoro|Programmazione|Musica|Arte|Bici|Palestra|Pulizie|Spesa|Chiamata|Medicina';

  @override
  String get blockWindows => 'Ore tranquille';

  @override
  String get blockWindowsNeedApps =>
      'Scegli prima almeno un\'app. Al momento non c\'è niente da tenere chiuso.';

  @override
  String get blockWindowSleep => 'Ora di dormire';

  @override
  String get blockWindowWork => 'Orario di lavoro';

  @override
  String get blockWindowStudy => 'Ora di studio';

  @override
  String blockWindowSleepNow(String name) {
    return '$name sta dormendo';
  }

  @override
  String blockWindowWorkNow(String name) {
    return '$name sta lavorando';
  }

  @override
  String blockWindowStudyNow(String name) {
    return '$name sta studiando';
  }

  @override
  String blockWindowUntil(String time) {
    return 'Le tue app in pausa si riaprono alle $time.';
  }

  @override
  String blockWindowFrom(String time) {
    return 'Dalle $time';
  }

  @override
  String blockWindowTo(String time) {
    return 'Alle $time';
  }

  @override
  String focusStopKeeps(String name) {
    return 'Questi minuti non contano. Quello che $name sta facendo resta a metà e aspetta la prossima volta.';
  }

  @override
  String focusLeftKeeps(String name) {
    return 'Sei passato a un\'altra app, quindi questi minuti non contano. $name tiene la cosa a metà per la prossima volta.';
  }

  @override
  String craftDone(String name, String thing) {
    return '$name ha fatto questo: $thing. Un po\' storto. Con grande orgoglio.';
  }

  @override
  String craftHalfDone(String thing) {
    return 'A metà: $thing';
  }

  @override
  String craftShelfTitle(String name) {
    return 'Fatto da $name';
  }

  @override
  String craftShelfHint(String name) {
    return '$name finisce una cosa a ogni sessione focus.';
  }

  @override
  String get craftUnknown => 'Non ancora fatto';

  @override
  String craftTimes(String thing, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'fatto $count volte',
      one: 'fatto 1 volta',
    );
    return '$thing, $_temp0';
  }

  @override
  String get craftNames =>
      'tazza|tazzina da tè|muffola|maglione|borsa|ombrello|coperta|divanetto|lampada|barchetta|campanella|portachiavi|torta|macchinina|razzo|orologio|quaderno|medaglia|casetta per uccelli|robot';

  @override
  String get craftColours => 'rosa|giallo|verde|blu';

  @override
  String get weekReportOpen => 'Uno sguardo alla settimana scorsa';

  @override
  String get weekReportTitle => 'La settimana scorsa';

  @override
  String weekReportPicture(String name) {
    return '$name nel suo piccolo mondo';
  }

  @override
  String weekReportWalked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count volte stavi per aprire un\'app in pausa e hai lasciato stare.',
      one: 'Una volta stavi per aprire un\'app in pausa e hai lasciato stare.',
    );
    return '$_temp0';
  }

  @override
  String weekReportMore(int count) {
    return '$count in più della settimana prima.';
  }

  @override
  String get weekReportSame => 'Come la settimana prima.';

  @override
  String weekReportLess(int count) {
    return 'La settimana prima erano $count.';
  }

  @override
  String weekReportRegained(String time) {
    return '$time in meno nelle app in pausa rispetto alla settimana prima. Quel tempo è di nuovo tuo.';
  }

  @override
  String weekReportTime(String time, String before) {
    return '$time nelle app in pausa. La settimana prima: $before.';
  }

  @override
  String weekReportHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ore',
      one: '1 ora',
    );
    return '$_temp0';
  }

  @override
  String weekReportMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minuti',
      one: '1 minuto',
    );
    return '$_temp0';
  }

  @override
  String weekReportOpened(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hai aperto le app in pausa $count volte.',
      one: 'Hai aperto un\'app in pausa una volta.',
    );
    return '$_temp0';
  }

  @override
  String weekReportOpenedMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Al massimo $minutes minuti in tutto.',
      one: 'Al massimo 1 minuto in tutto.',
    );
    return '$_temp0';
  }

  @override
  String weekReportBloomed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'La pianta è fiorita $count giorni. Li ho contati.',
      one: 'La pianta è fiorita un giorno. L\'ho vista aprirsi.',
    );
    return '$_temp0';
  }

  @override
  String weekReportDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hai completato $count attività.',
      one: 'Hai completato un\'attività.',
    );
    return '$_temp0';
  }

  @override
  String weekReportFocused(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minuti di focus.',
      one: '1 minuto di focus.',
    );
    return '$_temp0';
  }

  @override
  String get weekReportStepTurnBack =>
      'Questa settimana, prova a tornare indietro una volta durante l\'attesa.';

  @override
  String weekReportStepPlant(int count) {
    return 'Con $count piccole cose in un giorno la pianta fiorisce. Comincia da una.';
  }

  @override
  String get weekReportStepKeep =>
      'Scegli una cosa che ha funzionato la settimana scorsa e rifalla oggi.';

  @override
  String get weekReportOwn =>
      'Ho fatto una sciarpa a maglia. Un\'estremità è più lunga dell\'altra. Mi piace un sacco.';

  @override
  String get weekReportQuiet =>
      'Non ho segnato niente per la settimana scorsa.';

  @override
  String get weekReportQuietOwn =>
      'Ho fatto una tazza. Il manico è storto, ma l\'acqua ci sta.';

  @override
  String get weekReportQuietStep => 'Per oggi basta una piccola cosa.';

  @override
  String get weekCardOpen => 'Crea un\'immagine da condividere';

  @override
  String get weekCardShare => 'Condividi';

  @override
  String weekCardTitle(String name) {
    return 'Una settimana con $name';
  }

  @override
  String get weekCardRegained => 'in meno nelle app in pausa';

  @override
  String weekCardWalked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'volte lasciato stare',
      one: 'volta lasciato stare',
    );
    return '$_temp0';
  }

  @override
  String weekCardBloomed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'giorni in fiore',
      one: 'giorno in fiore',
    );
    return '$_temp0';
  }

  @override
  String weekCardDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'attività fatte',
      one: 'attività fatta',
    );
    return '$_temp0';
  }

  @override
  String weekCardFocus(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'minuti di focus',
      one: 'minuto di focus',
    );
    return '$_temp0';
  }

  @override
  String obMatchTitle(String name) {
    return '$name potrebbe fare per te';
  }

  @override
  String obMatchSleep(String name) {
    return '$name dorme benissimo e vorrebbe andare a letto presto con te.';
  }

  @override
  String obMatchMove(String name) {
    return '$name ha sempre voglia di una passeggiata, l\'ideale per muoversi di più.';
  }

  @override
  String obMatchLearn(String name) {
    return '$name trova tutto interessante, l\'ideale per leggere e imparare.';
  }

  @override
  String obMatchFocus(String name) {
    return '$name sa stare in silenzio accanto a te mentre lavori.';
  }

  @override
  String obMatchPeople(String name) {
    return 'A $name piace stare vicino a chi vuole bene, proprio come a te.';
  }

  @override
  String obMatchRest(String name) {
    return '$name se la prende comoda e non ha mai fretta, ottima compagnia per riposare.';
  }

  @override
  String obMatchAnyone(String name) {
    return '$name è alla mano e va d\'accordo con tutti.';
  }

  @override
  String get obEggOthers => 'Oppure scegli un altro uovo';

  @override
  String get obWorldLine =>
      'Una piccola creatura che vive nel paesaggio di quest\'app. Conosce bene la tua giornata, ma non tutto quello che c\'è fuori.';

  @override
  String get obNameWhat => 'Come ti piacerebbe chiamarmi?';

  @override
  String get obTimeAsk => 'Più o meno quante ore al giorno stai al telefono?';

  @override
  String get obTimeBody => 'Va bene anche a occhio.';

  @override
  String obTimeHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours ore',
      one: '1 ora',
    );
    return '$_temp0';
  }

  @override
  String obTimeYear(int days) {
    return 'In tutto fanno circa $days giorni interi all\'anno, una stima basata sul tuo numero.';
  }

  @override
  String get accBeanie => 'Berretto';

  @override
  String get accFlowerCrown => 'Corona di fiori';

  @override
  String get accHeadphones => 'Cuffie';

  @override
  String get accBandana => 'Bandana';

  @override
  String get homeTreehouse => 'Casa sull’albero';

  @override
  String get homeIgloo => 'Igloo';

  @override
  String get talesByKind =>
      'Per un’ora non ho mosso un pelo accanto a un sasso. Un passero si è posato su quello sbagliato.|Ho trovato un muretto caldo e ho dovuto sdraiarmici sopra. Ci è voluto quasi tutto il viaggio. Ne valeva la pena.|Ho attraversato tutto il campo di corsa con le orecchie al vento. Poi di nuovo indietro, tanto era bello.|Ho stretto la mano a un alveare. Le api sono state educate. Ora tengo le distanze.|Sono saltato da un gradino sbattendo le ali. È stato un volo breve, ma era un volo.|Ho portato un bastone per tutta la strada. Al cancello non ci passava. Ne stiamo ancora parlando.|Ho seguito delle impronte in silenzio per tanto tempo. Erano le mie.|Sono sceso dalla collina scivolando sulla pancia. In fondo sono risalito a piedi, con grande serietà.|Ho salutato un pesce e lui ha risposto qualcosa. Credo parlasse del tempo.|Ho fluttuato sopra un picnic e ho fatto un po’ d’ombra. Qualcuno ha ringraziato l’albero.|Ho provato a spaventare una zucca. Non si è mossa per niente. Molto coraggiosa, quella zucca.|Mi sono appeso a una foglia per vedere il mondo a testa in giù. È uguale, solo che le anatre sembrano sorprese.';

  @override
  String get talesByStage =>
      'Oggi ho superato il mulino, senza nessuno con me. La strada continua. Me lo chiedevo da sempre.|Adesso arrivo al ramo più basso. Sopra non c’era niente. Ho controllato due volte.|C’era una vecchia barca tra le canne, così sono salito a fare il capitano. È salita un’anatra, poi altre quattro. Abbiamo deciso la rotta e nessuno ha remato. Quando il sole era basso ho detto che eravamo arrivati, e sono scesi tutti molto soddisfatti.|Ho conosciuto una talpa che scavava fino al mare. È lontano, le ho detto. Mi ha risposto che scava solo fino a pranzo, ogni giorno. Ho aiutato per un po’ e siamo arrivati a una rapa. Era contenta. Non aveva previsto una rapa.|Sono tornato allo stagno dei miei primi viaggi. Lo ricordavo enorme. È piuttosto piccolo, e la rana ormai è nonno. All’inizio non mi ha riconosciuto. Poi si è spostato un po’, come una volta, e mi sono seduto.|Un riccio piccolissimo mi ha chiesto la strada per il limitare del bosco. La sapevo, così ci siamo andati insieme, al suo passo. Ci è voluto tutto il pomeriggio. Mi ha spiegato tante cose. Più o meno metà erano vere.';

  @override
  String get situationTales =>
      'Ho fatto a maglia una sciarpa. Un’estremità è larga il doppio dell’altra. Secondo me è magnifica.|Ho salutato a lungo qualcuno in un campo. Era uno spaventapasseri. Che resti tra noi.|Ho inventato una barzelletta. Perché la lumaca portava una valigia? Stava traslocando. Nessuna lumaca ha ancora riso.|Ho fatto una tazza d’argilla. È storta e perde a sinistra, quindi bevo da destra. Funziona benissimo.|Mi sono esercitato tutto il giorno a salutare la civetta. Quando è arrivata ho detto “buon appetito”. Non stava mangiando.|Per una settimana ho dato il buongiorno a un cespuglio e l’ho anche annaffiato. Era un riccio. È stato molto paziente.';

  @override
  String get situationRecalls =>
      'Per strada avevo la mia sciarpa. L’estremità larga è per il vento.|Sono ripassato davanti allo spaventapasseri. Stavolta solo un cenno.|Ho raccontato la barzelletta della valigia a un’altra lumaca. Ci sta ancora pensando.|Ho portato la mia tazza storta. Ora perde anche a destra. Bevo in fretta.|Ho incontrato la civetta. Ho detto buonasera, in modo correttissimo. Poi ho sbattuto contro una porta.|Oggi il riccio ha detto buongiorno per primo. Avevo con me l’annaffiatoio. L’abitudine.';

  @override
  String get situationOpen => 'A casa è successa una cosina';

  @override
  String get situationClose => 'Grazie di avermelo raccontato';

  @override
  String get journeyAbilities =>
      'Ti racconta i suoi viaggi|Ogni tanto trova cose di posti lontani anche senza un pasto|Racconta storie più lunghe|Può portare a casa due cose';

  @override
  String journeyNextAbility(String stage, String ability) {
    return 'In arrivo ($stage): $ability';
  }

  @override
  String get tasteNames =>
      'i frutti di bosco|il pane caldo|la zuppa di noodle|il miele|i sottaceti|le carote|gli stagni tranquilli|le colline alte|le vecchie biblioteche|i mercati affollati|i boschi fitti|il mare|la pioggerella|la neve fresca|la nebbia del mattino|il vento forte|il sole caldo|i tuoni';

  @override
  String get tasteTitle => 'Gusti e antipatie';

  @override
  String tasteLikes(String things) {
    return 'Ama: $things';
  }

  @override
  String tasteDislikes(String things) {
    return 'Non va matto per: $things';
  }

  @override
  String tasteMore(String name) {
    return 'Viaggio dopo viaggio conoscerai meglio $name.';
  }

  @override
  String get petSectionRoom => 'Stanza';

  @override
  String get restTitle => 'Qualche giorno di pausa';

  @override
  String restBody(String name) {
    return 'La tua serie resta com’è e $name riposa a casa.';
  }

  @override
  String restLine(String name) {
    return '$name si riposa a casa. Fai con calma.';
  }

  @override
  String get restEnd => 'Rieccomi';

  @override
  String get seasonTitle => 'Decorazioni stagionali';

  @override
  String get seasonBody => 'Un tocco nella scena, diverso ogni mese.';

  @override
  String get seasonLocked => 'Incluso in Pro.';

  @override
  String voiceSpeaking(String name) {
    return '$name sta parlando. Tocca per interrompere';
  }

  @override
  String get voiceInterrupt => 'Interrompi e parla';

  @override
  String get alarmStopped => 'La sveglia è spenta.';

  @override
  String get blockBreak => 'Sospendi il blocco per un po’';

  @override
  String get blockBreakPick => 'Fino a…';

  @override
  String blockBreakOn(String time) {
    return 'Blocco sospeso fino a: $time';
  }

  @override
  String get blockBreakEnd => 'Riattiva il blocco';

  @override
  String blockBreakLog(String time) {
    return 'Blocco sospeso: $time';
  }

  @override
  String get blockBreakEndLog => 'Blocco riattivato';

  @override
  String get creditsTitle => 'Crediti di oggi';

  @override
  String creditsLeft(int count) {
    return 'Crediti rimasti oggi: $count';
  }

  @override
  String get creditsUse => 'Un messaggio in chat usa da 1 a 5 crediti.';

  @override
  String creditsRefill(String time) {
    return 'Si ricaricano alle $time.';
  }

  @override
  String creditsPro(int count) {
    return 'Con Pro sono $count al giorno.';
  }

  @override
  String get quickAddedSpending => 'Aggiunto alle spese';

  @override
  String get quickAddedTodo => 'Aggiunto alle cose da fare';

  @override
  String get quickFailed => 'Non aggiunto';

  @override
  String quickFailedBody(String text) {
    return 'Non è stato possibile leggere “$text”. Apri l’app per controllare.';
  }

  @override
  String get quickNotYet => 'Non ancora aggiunto';

  @override
  String get quickNotYetBody =>
      'La tua nota è al sicuro. Apri l’app per aggiungerla.';

  @override
  String get quickResultChannel => 'Esito della nota rapida';

  @override
  String get emergencyOutTitle => 'Nessun pass d\'emergenza rimasto oggi';

  @override
  String get emergencyOutBody =>
      'Ne avrai altri a mezzanotte. Se oggi le app ti servono davvero, puoi sospendere il blocco per un po’.';

  @override
  String get emergencyHowTo => 'Come sospendere il blocco';

  @override
  String get emergencyLast => 'È l\'ultimo di oggi.';

  @override
  String breakGuideChoose(String card) {
    return 'In “$card”, scegli per quanto.';
  }

  @override
  String get breakGuideEnds =>
      'Il blocco torna da solo allo scadere del tempo.';

  @override
  String get breakGuideOpen => 'Portami lì';

  @override
  String levelBreakWait(String time) {
    return 'Attesa prima di sospendere il blocco: $time';
  }

  @override
  String get levelForGentle => 'Un piccolo richiamo, ideale per iniziare';

  @override
  String get levelForBalanced => 'Una pausa giusta per quasi ogni giorno';

  @override
  String get levelForStrict => 'Per quando apri le app senza pensarci';

  @override
  String get levelForLocked => 'Per esami, scadenze e pause vere';

  @override
  String get breakAskTitle => 'Sospendere il blocco?';

  @override
  String get breakAskBody =>
      'Prima fai un respiro. Il pulsante si attiva allo scadere del tempo; lascia aperta questa schermata.';

  @override
  String get breakAskConfirm => 'Sospendi';

  @override
  String get petTabGarden => 'Giardino';

  @override
  String get petTabCloset => 'Armadio';

  @override
  String petAbout(String name) {
    return 'Scopri di più su $name';
  }

  @override
  String get storyNew => 'Novità in giardino';

  @override
  String storyBlooms(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sono sbocciati $count fiori',
      one: 'È sbocciato 1 fiore',
    );
    return '$_temp0';
  }

  @override
  String storyNext(int count, String what) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ancora $count fiori',
      one: 'Ancora 1 fiore',
    );
    return '$_temp0: $what';
  }

  @override
  String get storyBareTitle => 'Un terreno vuoto';

  @override
  String storyBareText(String name) {
    return '$name è appena arrivato qui. Ogni giorno fiorito pianta un fiore, per sempre.';
  }

  @override
  String get storyFirstTitle => 'Il primo fiore';

  @override
  String storyFirstText(String name) {
    return 'È tutto solo, e $name lo guarda ogni mattina.';
  }

  @override
  String get storyButterflyTitle => 'Arrivano le farfalle';

  @override
  String storyButterflyText(String name) {
    return 'Hanno visto i fiori da lontano. $name prova a contarle.';
  }

  @override
  String get storyFenceTitle => 'Un piccolo recinto';

  @override
  String storyFenceText(String name) {
    return 'L\'ha costruito $name, perché nessuno calpesti i fiori.';
  }

  @override
  String get storyLanternTitle => 'Una lanterna sul sentiero';

  @override
  String storyLanternText(String name) {
    return 'Di notte il giardino ha la sua luce. $name trova sempre la via di casa.';
  }

  @override
  String get storyTreeTitle => 'L\'albero in fiore';

  @override
  String storyTreeText(String name) {
    return 'Quello che $name ha piantato il primo giorno ora è l\'albero più alto. Questo giardino l\'hai fatto tu.';
  }

  @override
  String get billWeekly => 'Settimana';

  @override
  String get billMonthly => 'Mese';

  @override
  String get billYearly => 'Anno';

  @override
  String get billRepeat => 'Ripeti';

  @override
  String billPay(String name) {
    return 'Paga $name';
  }

  @override
  String get billDeleteOne => 'Solo questo';

  @override
  String get billStop => 'Non ripetere più';

  @override
  String get billStopHint =>
      'Spariscono anche i prossimi pagamenti e le loro attività';

  @override
  String billStopped(String name) {
    return '$name non si ripete più';
  }

  @override
  String get muteTitle => 'Silenzia le loro notifiche';

  @override
  String get muteBody =>
      'Socius guarda solo da quale app arriva, mai cosa dice.';

  @override
  String get widgetGuardSpent => 'Trascorso';

  @override
  String get noticesReadAll => 'Segna tutto come letto';

  @override
  String headsUpOne(String title, String time) {
    return '“$title” è alle $time. Sono qui se ti serve una mano.';
  }

  @override
  String headsUpTwo(String title, String time) {
    return 'Solo un promemoria: “$title” alle $time. Hai ancora tempo.';
  }

  @override
  String headsUpThree(String title, String time) {
    return '“$title” alle $time. Ci prepariamo?';
  }

  @override
  String get settingsHeadsUp => 'Un messaggio prima dell’ora';

  @override
  String get settingsHeadsUpHint =>
      'Il tuo compagno scrive 15 minuti prima di un’attività e un’ora prima di un evento.';

  @override
  String aiOnNote(String name) {
    return '$name risponde con Claude, un’IA di Anthropic. Continuando accetti che i tuoi messaggi e le foto degli scontrini siano inviati lì, con attività, spese, calendario e ricordi utili per rispondere. Puoi disattivarlo nelle Impostazioni.';
  }

  @override
  String aiConsentTitle(String name) {
    return 'Lasci leggere i tuoi messaggi a $name?';
  }

  @override
  String aiConsentBody(String name) {
    return 'Per rispondere, $name usa Claude, un’IA di Anthropic. Lì vengono inviati i tuoi messaggi e le foto degli scontrini, con ciò che serve per rispondere: attività, spese, calendario e ciò che $name deve ricordare. Puoi disattivarlo nelle Impostazioni.';
  }

  @override
  String get aiConsentAllow => 'Consenti';

  @override
  String get settingsAiUse => 'Risposte con IA';

  @override
  String get settingsAiUseHint =>
      'I messaggi che non so leggere vanno a Claude di Anthropic con ciò che serve per rispondere. Le righe con @ mai. Se lo spegni, l’app funziona lo stesso.';

  @override
  String get billOnce => 'Una volta';

  @override
  String billStarts(String date) {
    return 'Inizio: $date';
  }

  @override
  String billNext(String date) {
    return 'Prossimo pagamento: $date';
  }

  @override
  String get howBlooms =>
      'Fai quattro buone scelte in un giorno e la sua pianta fiorisce. Ogni giorno dà al massimo un fiore.';

  @override
  String get treatsHowTitle => 'Come ottenere premietti';

  @override
  String get goodItem => 'Finisci qualcosa nella lista';

  @override
  String get goodWalk => 'Esci da un’app in pausa';

  @override
  String get goodFocus => 'Finisci una sessione di concentrazione';

  @override
  String get growToday => 'La pianta di oggi';

  @override
  String growLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ancora $count buone scelte e fiorisce.',
      one: 'Ancora una buona scelta e fiorisce.',
    );
    return '$_temp0';
  }

  @override
  String get growDone => 'È fiorita. Domani un nuovo seme e un nuovo fiore.';

  @override
  String get growHow =>
      'Ognuna è un passo. Un giorno dà al massimo un fiore: più giorni, più fiori.';

  @override
  String get flowerUnknownTitle => 'Un fiore che non conosci ancora';

  @override
  String get flowerUnknownBody =>
      'Il seme di ogni giorno nasconde un tipo di fiore. Fallo fiorire e vedrai quale. Alcuni sono più rari.';

  @override
  String get obPermTitle => 'Cosa serve al tuo compagno';

  @override
  String get obPermBody =>
      'Puoi cambiarlo più tardi nelle impostazioni del telefono.';

  @override
  String get permNotifyTitle => 'Promemoria e sveglie';

  @override
  String get permNotifyBody =>
      'Senza notifiche il telefono non può ricordarti nulla della lista. Arriva solo ciò che imposti tu.';

  @override
  String get permNotifyOff =>
      'Le notifiche sono disattivate. Puoi attivarle nelle impostazioni del telefono.';

  @override
  String get permAllow => 'Consenti';

  @override
  String get permGranted => 'Consentito';

  @override
  String get cutbackTitle => 'Un po’ meno ogni settimana';

  @override
  String get cutbackIntro =>
      'Scegli dove vuoi arrivare. L’obiettivo scende di un gradino a settimana e il tuo compagno resta attento anche dopo. È un piano per un’abitudine, non una cura medica.';

  @override
  String get cutbackStart => 'Inizia oggi';

  @override
  String get cutbackNeedApps => 'Prima scegli le app che vuoi usare meno.';

  @override
  String get cutbackRule =>
      'Qualche giorno difficile? L\'obiettivo aspetta o torna indietro di un passo. Non si riparte mai da zero.';

  @override
  String get cutbackStop => 'Termina il piano';

  @override
  String get cutbackStopBody =>
      'I progressi di questo piano saranno cancellati. Le app restano in pausa come ora.';

  @override
  String get missionToday => 'Missione di oggi';

  @override
  String missionWithin(String goal) {
    return 'Al massimo $goal sulle app scelte';
  }

  @override
  String missionLeft(String left) {
    return 'Restano $left oggi';
  }

  @override
  String get missionOver =>
      'Obiettivo di oggi superato. Capita. Domani c’è una nuova missione.';

  @override
  String get missionDone => 'Fatto per oggi';

  @override
  String missionDaysDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count missioni completate',
      one: '1 missione completata',
    );
    return '$_temp0';
  }

  @override
  String get missionHow =>
      'Una missione al giorno. Diventa un po’ più difficile con le settimane. I giorni non devono essere di fila.';

  @override
  String get giftNext => 'Prossimo regalo';

  @override
  String giftAfter(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Arriva dopo $count missioni',
      one: 'Arriva dopo 1 missione',
    );
    return '$_temp0';
  }

  @override
  String get rewardMissionDone => 'Missione compiuta';

  @override
  String cutbackUsual(String time) {
    return 'Negli ultimi 7 giorni hai usato queste app circa $time al giorno.';
  }

  @override
  String get cutbackGuess =>
      'Quanto usi queste app in un giorno normale, più o meno?';

  @override
  String get cutbackGuessNote =>
      'Basta una stima. Se è troppo bassa, si corregge dopo tre giorni.';

  @override
  String get cutbackTarget => 'Dove vuoi arrivare';

  @override
  String cutbackPerDay(String time) {
    return '$time al giorno';
  }

  @override
  String cutbackWeeks(int count, String goal) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Obiettivo di oggi: $goal. Circa $count settimane per arrivarci.',
      one: 'Obiettivo di oggi: $goal. Circa 1 settimana per arrivarci.',
    );
    return '$_temp0';
  }

  @override
  String cutbackFromTo(String from, String to) {
    return 'Da $from a $to al giorno';
  }

  @override
  String cutbackWeek(int week) {
    return 'Settimana $week';
  }

  @override
  String get cutbackThen =>
      'Poi lo mantieni lì. Se risale, l’obiettivo fa un passo indietro e scende di nuovo con te.';

  @override
  String get cutbackDown =>
      'La settimana scorsa è andata bene, quindi l’obiettivo scende di un gradino.';

  @override
  String get cutbackStay =>
      'La settimana scorsa è stata così così, quindi l’obiettivo resta uguale.';

  @override
  String get cutbackUp =>
      'La settimana scorsa è stata dura, quindi l’obiettivo è tornato indietro di un gradino. Niente è perso.';

  @override
  String get cutbackThere => 'Ci sei. Ora si tratta di mantenerlo.';

  @override
  String cutbackKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mantenuto per $count settimane. Il tuo compagno resta con te.',
      one: 'Mantenuto per 1 settimana. Il tuo compagno resta con te.',
    );
    return '$_temp0';
  }

  @override
  String get cutbackChange => 'Cambia obiettivo';

  @override
  String get cutbackRough =>
      'L’iPhone dice solo all’incirca quanto si usano le app; i minuti sono approssimativi.';

  @override
  String get commandSpendExample => '2 € caffè';

  @override
  String get commandTodoExample => 'chiamare mamma domani alle 9';

  @override
  String get commandHabitExample => 'leggere ogni giorno alle 21';

  @override
  String get commandEventExample => 'compleanno di mamma 12 maggio';

  @override
  String get commandNoteExample => 'idea regalo: sciarpa blu';

  @override
  String get chatHelpIntro =>
      'Inizia con un simbolo e lo segno subito, senza IA:';

  @override
  String chatHelpOwn(String words) {
    return 'Va bene anche $words.';
  }

  @override
  String chatNeedAmount(String example) {
    return 'Quanto era? Così: $example';
  }

  @override
  String chatNeedDay(String example) {
    return 'Che giorno è? Così: $example';
  }

  @override
  String chatNeedWords(String example) {
    return 'Scrivilo dopo il simbolo: $example';
  }

  @override
  String chatUnread(String text) {
    return 'Non ho capito «$text».';
  }

  @override
  String get quickAddedNote => 'Aggiunto alle note';

  @override
  String get quickEveryDay => 'ogni giorno';

  @override
  String get chatHintSigns => 'Caffè 2 €, o scrivi @';

  @override
  String get chatSigns => 'Cosa posso segnare';
}
