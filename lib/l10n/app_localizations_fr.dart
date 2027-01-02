// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Socius';

  @override
  String get todaySectionTitle => 'Aujourd\'hui';

  @override
  String todayProgress(int done, int total) {
    return '$done sur $total terminés';
  }

  @override
  String get emptyTodayTitle => 'Rien de prévu pour l\'instant';

  @override
  String get emptyTodayBody =>
      'Ajoute une petite chose que tu préférerais faire plutôt que de scroller.';

  @override
  String get addItem => 'Ajouter';

  @override
  String get addItemHint => 'Que veux-tu faire ?';

  @override
  String get kindTodo => 'Tâche';

  @override
  String get kindHabit => 'Habitude';

  @override
  String get habitRepeatsDaily => 'Tous les jours';

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours de suite',
      one: '1 jour de suite',
    );
    return '$_temp0';
  }

  @override
  String get delete => 'Supprimer';

  @override
  String get itemDeleted => 'Supprimé';

  @override
  String get loadError => 'Une erreur s\'est produite. Réessaie.';

  @override
  String get retry => 'Réessayer';

  @override
  String get moodSleepy =>
      'On prévoit un petit quelque chose pour aujourd\'hui ?';

  @override
  String get moodWaiting => 'Je suis là. Par quoi on commence ?';

  @override
  String get moodHappy => 'Bien. Tu avances.';

  @override
  String get moodProud => 'Tout est fait. Tu as été là aujourd\'hui.';

  @override
  String get settingsTitle => 'Réglages';

  @override
  String get language => 'Langue';

  @override
  String get languageSystem => 'Langue du système';

  @override
  String get settingsApps => 'Applications à réduire';

  @override
  String get settingsCompanionName => 'Nom de ton compagnon';

  @override
  String get save => 'Enregistrer';

  @override
  String get next => 'Suivant';

  @override
  String get notNow => 'Pas maintenant';

  @override
  String get getStarted => 'C\'est parti';

  @override
  String get notesTitle => 'Notes';

  @override
  String get notesHint => 'Écris une note rapide…';

  @override
  String get notesEmptyTitle => 'Pas encore de notes';

  @override
  String get notesEmptyBody =>
      'Note une pensée pour qu\'elle arrête de tourner dans ta tête.';

  @override
  String get summaryTitle => 'Ta journée';

  @override
  String get summaryResistedLabel => 'Fois où tu as renoncé à scroller';

  @override
  String get summaryContinuedLabel => 'Fois où tu as scrollé quand même';

  @override
  String get reminderAdd => 'Ajouter un rappel';

  @override
  String reminderAt(String time) {
    return 'Rappel à $time';
  }

  @override
  String get reminderRemove => 'Supprimer le rappel';

  @override
  String get reminderBody => 'On le fait maintenant ?';

  @override
  String get reminderChannelName => 'Rappels';

  @override
  String get onboardingWelcomeTitle => 'Voici ton compagnon';

  @override
  String get onboardingWelcomeBody =>
      'Il te tient compagnie pendant que tu scrolles moins et que tu fais plus de ce qui compte pour toi.';

  @override
  String get onboardingNameLabel => 'Donne-lui un nom';

  @override
  String get appsTitle => 'Quelles applications veux-tu moins utiliser ?';

  @override
  String get appsBody => 'Ton compagnon interviendra quand tu les ouvriras.';

  @override
  String get appsNoneInstalled =>
      'Aucune des applications prises en charge n\'est installée sur ce téléphone.';

  @override
  String get blockerUnsupported =>
      'L\'intervention devant les applications n\'est pas encore disponible sur cet appareil.';

  @override
  String get permissionTitle => 'Laisse ton compagnon intervenir';

  @override
  String get permissionBody =>
      'Pour remarquer quand tu ouvres ces applis, Socius a besoin de deux autorisations : l\'accès aux données d\'utilisation, pour savoir quelle appli a été ouverte, et la superposition aux autres applis, pour l\'écran de pause. Il ne lit jamais ce qui est à l\'écran et rien ne quitte ton téléphone.';

  @override
  String get permissionSteps =>
      'Touche le bouton, trouve Socius et active-le. Reviens et touche encore une fois pour la seconde autorisation.';

  @override
  String get permissionOpenSettings => 'Ouvrir les réglages';

  @override
  String get permissionMissing =>
      'L\'autorisation est désactivée, ton compagnon ne peut donc pas encore intervenir.';

  @override
  String interceptTitle(String app) {
    return 'Avant d\'ouvrir $app…';
  }

  @override
  String get interceptSuggest =>
      'Et si tu faisais plutôt l\'une de ces choses ?';

  @override
  String get interceptNoSuggestions =>
      'Respire un instant. Tu veux vraiment scroller maintenant ?';

  @override
  String get interceptLeave => 'Je laisse tomber';

  @override
  String interceptContinue(String app, int minutes) {
    return 'Ouvrir $app pendant $minutes min';
  }

  @override
  String interceptWait(int seconds) {
    return 'Attends $seconds s';
  }

  @override
  String get gardenTitle => 'Ton jardin';

  @override
  String gardenBloomDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours en fleur',
      one: '1 jour en fleur',
      zero: 'Pas encore de fleurs',
    );
    return '$_temp0';
  }

  @override
  String get flowerDaisy => 'Pâquerette';

  @override
  String get flowerCosmos => 'Cosmos';

  @override
  String get flowerTulip => 'Tulipe';

  @override
  String get flowerForgetMeNot => 'Myosotis';

  @override
  String get flowerSunflower => 'Tournesol';

  @override
  String get flowerMoonflower => 'Fleur de lune';

  @override
  String seedStepsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Encore $count étapes avant la fleur',
      one: 'Encore 1 étape avant la fleur',
    );
    return '$_temp0';
  }

  @override
  String get seedBloomed => 'En fleur aujourd\'hui';

  @override
  String get collectionTitle => 'Collection';

  @override
  String collectionCount(int found, int total) {
    return '$found sur $total';
  }

  @override
  String get greetingMorning => 'Bonjour';

  @override
  String get greetingDay => 'Bon après-midi';

  @override
  String get greetingEvening => 'Bonsoir';

  @override
  String get composerHint => 'Ajouter une tâche ou une habitude…';

  @override
  String get editItem => 'Modifier';

  @override
  String get saveItem => 'Enregistrer';

  @override
  String get iconLabel => 'Icône';

  @override
  String get ideasLabel => 'Idées rapides';

  @override
  String get presetWater => 'Boire de l\'eau';

  @override
  String get presetRead => 'Lire 10 minutes';

  @override
  String get presetWalk => 'Aller marcher';

  @override
  String get presetCalm => 'Respirer 5 minutes';

  @override
  String get presetSleep => 'Au lit à 23 h';

  @override
  String get presetPhone => '30 minutes sans téléphone';

  @override
  String get appsChoose => 'Choisir des applications';

  @override
  String appsChosenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count applications ou groupes choisis',
      one: '1 application ou groupe choisi',
      zero: 'Rien de choisi pour l\'instant',
    );
    return '$_temp0';
  }

  @override
  String get appsSystemPickerBody =>
      'Ton iPhone demandera l\'accès à Temps d\'écran, puis affichera sa propre liste. Socius sait seulement combien tu en choisis, jamais lesquelles.';

  @override
  String get screenTimeDenied =>
      'L\'accès à Temps d\'écran est désactivé, ton compagnon ne peut donc pas encore intervenir. Touche de nouveau Choisir des applications pour l\'autoriser.';

  @override
  String get interceptTitleGeneric => 'Avant de scroller…';

  @override
  String interceptPassGranted(int minutes) {
    return 'Ouverte pendant $minutes min. Reviens-y quand tu es prêt.';
  }

  @override
  String get shieldSeeList => 'Voir ma liste';

  @override
  String get shieldOpenAnyway => 'Ouvrir quand même';

  @override
  String shieldWaitHint(String seconds, String minutes) {
    return 'Respire un instant. Touche à nouveau dans $seconds s pour l\'ouvrir pendant $minutes min.';
  }

  @override
  String get shieldNudgeTitle => 'Ta liste t\'attend';

  @override
  String get shieldNudgeBody =>
      'Bien joué. Touche pour choisir quelque chose d\'aujourd\'hui.';

  @override
  String chatOpen(String name) {
    return 'Discuter avec $name';
  }

  @override
  String get chatBack => 'Retour à aujourd\'hui';

  @override
  String get chatSend => 'Envoyer';

  @override
  String get chatClear => 'Effacer la discussion';

  @override
  String chatEmptyTitle(String name) {
    return 'Salut, moi c\'est $name';
  }

  @override
  String get chatEmptyBody =>
      'Dis-moi quoi noter. Touche une ligne pour commencer :';

  @override
  String get chatStarterPlan => 'Planifie ma journée';

  @override
  String get chatStarterUrge => 'J\'ai envie de scroller';

  @override
  String get chatStarterCheer => 'Comment je m\'en sors ?';

  @override
  String chatThinking(String name) {
    return '$name réfléchit';
  }

  @override
  String get chatErrorNetwork =>
      'Je n\'ai pas pu répondre. Vérifie la connexion et réessaie.';

  @override
  String get chatErrorKey =>
      'Le serveur IA a refusé. Vérifie l\'adresse du serveur dans les réglages.';

  @override
  String get chatOfflineReply =>
      'Je n’ai pas compris. Tape @ pour voir ce que je peux noter, ou mets-le sur ta liste :';

  @override
  String get chatOfferAdd => 'Ajouter comme tâche';

  @override
  String chatActionAdded(String title) {
    return 'Ajouté : $title';
  }

  @override
  String chatActionDone(String title) {
    return 'Fait : $title';
  }

  @override
  String chatActionNote(String title) {
    return 'Note enregistrée : $title';
  }

  @override
  String get chatPlanEmpty =>
      'Ta liste est vide. Dis-moi une petite chose que tu préfères faire plutôt que scroller et je l\'ajoute.';

  @override
  String get chatPlanIntro => 'Voici ce qu\'il reste aujourd\'hui :';

  @override
  String chatPlanFirst(String title) {
    return 'Commence par « $title ». Juste les deux premières minutes.';
  }

  @override
  String get chatUrgeIntro =>
      'Cette envie passe en quelques minutes. Expire lentement, une fois.';

  @override
  String chatUrgeTask(String title) {
    return 'Puis donne deux minutes à « $title » à la place.';
  }

  @override
  String chatCheerLevel(int level, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'avec une série de $days jours',
      one: 'avec une série de 1 jour',
      zero: 'et aujourd\'hui peut lancer une nouvelle série',
    );
    return 'Tu es niveau $level, $_temp0.';
  }

  @override
  String levelShort(int level) {
    return 'Niv $level';
  }

  @override
  String get levelRankSeed => 'Graine';

  @override
  String get levelRankSprout => 'Pousse';

  @override
  String get levelRankBud => 'Bourgeon';

  @override
  String get levelRankGardener => 'Jardinier';

  @override
  String get levelRankKeeper => 'Gardien de la forêt';

  @override
  String xpGain(int xp) {
    return '+$xp XP';
  }

  @override
  String levelUp(int level) {
    return 'Niveau $level !';
  }

  @override
  String get settingsAiTitle => 'Compagnon IA';

  @override
  String get settingsAiHelp =>
      'Tes données restent sur cet appareil. Pour répondre, tes messages et ce que le compagnon doit savoir vont à ce serveur.';

  @override
  String petOpen(String name) {
    return 'Chez $name';
  }

  @override
  String get petFeed => 'Nourrir';

  @override
  String petTreats(int count) {
    return 'Friandises : $count';
  }

  @override
  String get petSectionCharacter => 'Personnage';

  @override
  String get petSectionOutfit => 'Tenue';

  @override
  String get petSectionHome => 'Maison';

  @override
  String get petNone => 'Rien';

  @override
  String get petKindPebble => 'Galet';

  @override
  String get petKindCat => 'Chat';

  @override
  String get petKindBunny => 'Lapin';

  @override
  String get petKindBear => 'Ours';

  @override
  String get petKindChick => 'Poussin';

  @override
  String get accScarf => 'Écharpe';

  @override
  String get accBowTie => 'Nœud papillon';

  @override
  String get accGlasses => 'Lunettes';

  @override
  String get accRibbon => 'Ruban';

  @override
  String get accCrown => 'Couronne';

  @override
  String get accPartyHat => 'Chapeau de fête';

  @override
  String get homeTent => 'Tente';

  @override
  String get homeMushroom => 'Maison champignon';

  @override
  String get homeCabin => 'Cabane';

  @override
  String missionItemsDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Termine $count choses',
      one: 'Termine une chose',
    );
    return '$_temp0';
  }

  @override
  String rewardTreats(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count friandises',
      one: '1 friandise',
    );
    return '$_temp0';
  }

  @override
  String interceptAttempt(int count) {
    return 'Tentative $count aujourd’hui';
  }

  @override
  String interceptLate(String name) {
    return 'Il est tard. $name va dormir, et toi aussi peut-être.';
  }

  @override
  String get breatheIn => 'Inspire';

  @override
  String get breatheOut => 'Expire';

  @override
  String petSleeping(String name) {
    return '$name dort. À demain.';
  }

  @override
  String get appsSearch => 'Chercher une app';

  @override
  String get appsSectionTempting => 'Là où le temps file';

  @override
  String get appsSectionAll => 'Toutes les autres apps';

  @override
  String appsGuarding(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count applis sous garde',
      one: '1 appli sous garde',
    );
    return '$_temp0';
  }

  @override
  String get appsNoMatch => 'Aucune app de ce nom.';

  @override
  String widgetOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count choses encore à faire',
      one: '1 chose encore à faire',
    );
    return '$_temp0';
  }

  @override
  String get widgetAllDone => 'Tout est fait pour aujourd’hui';

  @override
  String get widgetEmpty => 'Rien de prévu pour l’instant';

  @override
  String get widgetAddHint => 'Touche pour ajouter une petite chose.';

  @override
  String get widgetRest =>
      'C’est l’heure de souffler. Le téléphone peut attendre.';

  @override
  String widgetWalked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fois sans ouvrir aujourd’hui',
      one: '1 fois sans ouvrir aujourd’hui',
    );
    return '$_temp0';
  }

  @override
  String passTitle(String name) {
    return '$name surveille l’heure';
  }

  @override
  String passBody(String name) {
    return 'Quand le temps est écoulé, $name revient.';
  }

  @override
  String get passChannel => 'Compte à rebours après ouverture';

  @override
  String get petKindPuppy => 'Chiot';

  @override
  String get petKindFox => 'Renard';

  @override
  String get petKindPenguin => 'Manchot';

  @override
  String get petKindAxolotl => 'Axolotl';

  @override
  String get petKindCloud => 'Nuage';

  @override
  String get petKindGhost => 'Fantôme';

  @override
  String get petKindDrop => 'Goutte';

  @override
  String get obEggTitle => 'Choisis un œuf';

  @override
  String get obEggBody =>
      'De chacun sort un ami différent. Tu peux en changer quand tu veux.';

  @override
  String get obEggCta => 'Le faire éclore';

  @override
  String get obHatchTap => 'Touche l’œuf';

  @override
  String obHatched(String kind) {
    return '$kind vient d’éclore !';
  }

  @override
  String get obFocusAsk => 'Pour quoi aimerais-tu avoir plus de temps ?';

  @override
  String get obFocusBody => 'Choisis-en autant que tu veux.';

  @override
  String get obAreaSleep => 'Bien dormir';

  @override
  String get obAreaMove => 'Bouger';

  @override
  String get obAreaLearn => 'Lire et apprendre';

  @override
  String get obAreaFocus => 'Travailler concentré';

  @override
  String get obAreaPeople => 'Les gens que j’aime';

  @override
  String get obAreaRest => 'Repos et calme';

  @override
  String get obPlanTitle => 'Un petit plan pour commencer';

  @override
  String get obPlanBody =>
      'Tout petit, exprès. Décoche ce que tu ne veux pas ; tu peux changer à tout moment.';

  @override
  String get obHabitWater => 'Boire un verre d’eau';

  @override
  String get obHabitSleep => 'Ranger le téléphone avant de dormir';

  @override
  String get obHabitMove => 'Marcher 10 minutes';

  @override
  String get obHabitLearn => 'Lire 10 pages';

  @override
  String get obHabitFocus => '25 minutes de travail concentré';

  @override
  String get obHabitPeople => 'Écrire à quelqu’un que j’aime';

  @override
  String get obHabitRest => 'Respirer lentement une minute';

  @override
  String obReadyTitle(String name) {
    return '$name est prêt';
  }

  @override
  String obReadyBody(String name) {
    return '$name n’enverra jamais de notification pour te faire revenir. Il n’apparaît que lorsque tu ouvres les apps choisies.';
  }

  @override
  String get settingsTheme => 'Apparence';

  @override
  String get themeSystem => 'Système';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get settingsCompanion => 'Compagnon';

  @override
  String get settingsChangeLook => 'Personnage, tenues et maison';

  @override
  String get settingsAiServer => 'Adresse du serveur';

  @override
  String memoriesTitle(String name) {
    return 'Ce que $name retient';
  }

  @override
  String get memoriesEmpty =>
      'Rien pour l\'instant. Ce que tu racontes dans le chat apparaîtra ici, et tu pourras l\'effacer.';

  @override
  String chatActionExpense(String title) {
    return 'Dépense notée : $title';
  }

  @override
  String chatActionUpdated(String title) {
    return 'Modifié : $title';
  }

  @override
  String chatActionDeleted(String title) {
    return 'Supprimé : $title';
  }

  @override
  String chatActionRemembered(String title) {
    return 'Retenu : $title';
  }

  @override
  String chatActionForgot(String title) {
    return 'Oublié : $title';
  }

  @override
  String get spendingTitle => 'Dépenses';

  @override
  String get spendingToday => 'Dépensé aujourd\'hui';

  @override
  String get spendingHint => 'café 4,50';

  @override
  String get spendingAdd => 'Noter une dépense';

  @override
  String get spendingNeedAmount => 'Écris ce que c\'était et combien';

  @override
  String get spendingEmptyTitle => 'Rien de noté ce mois-ci';

  @override
  String get spendingEmptyBody =>
      'Écris en une ligne ce que tu as acheté et combien.';

  @override
  String get catFood => 'Repas';

  @override
  String get catTransport => 'Transport';

  @override
  String get catShopping => 'Achats';

  @override
  String get catBills => 'Factures';

  @override
  String get catFun => 'Loisirs';

  @override
  String get catHealth => 'Santé';

  @override
  String get catOther => 'Autre';

  @override
  String get walletTitle => 'Pochette';

  @override
  String get walletEmptyTitle => 'Ta pochette est vide';

  @override
  String get walletEmptyBody =>
      'Garde ici des photos de ta carte d\'identité, de billets ou de notes papier et retrouve-les par leur nom.';

  @override
  String get walletCamera => 'Prendre une photo';

  @override
  String get walletGallery => 'Choisir une photo';

  @override
  String get walletNameLabel => 'Nomme cette photo';

  @override
  String get walletNameHint => 'Carte d\'identité, recto';

  @override
  String get walletSearch => 'Chercher par nom';

  @override
  String get walletDeleteQuestion =>
      'Supprimer cette photo de la pochette ? Impossible de la récupérer.';

  @override
  String get walletPrivate =>
      'Les photos restent dans cette appli sur ce téléphone. Elles ne sont jamais envoyées à l\'IA.';

  @override
  String get sectionToday => 'Aujourd\'hui';

  @override
  String get tagTodo => 'Tâche';

  @override
  String get voiceStart => 'Parler';

  @override
  String get voiceListening => 'J\'écoute…';

  @override
  String get voiceTapToSpeak => 'Touche le micro pour parler';

  @override
  String get voiceAutoSend => 'Envoyé tout seul quand tu arrêtes de parler';

  @override
  String get voiceStop => 'Arrêter l\'écoute';

  @override
  String get voiceUnavailable =>
      'La saisie vocale n\'est pas disponible. Vérifie l\'autorisation du micro.';

  @override
  String get settingsCurrency => 'Devise';

  @override
  String get settingsCalendar => 'Calendrier';

  @override
  String get settingsLunar => 'Afficher la date lunaire';

  @override
  String lunarDate(int day, String month) {
    return '$day/$month lunaire';
  }

  @override
  String lunarLeapMonth(int month) {
    return '$month (bis)';
  }

  @override
  String get expensePhotoAdd => 'Ajouter une photo';

  @override
  String get expensePhotoRemove => 'Retirer la photo';

  @override
  String get expenseScan => 'Scanner un reçu';

  @override
  String get expenseScanning => 'Lecture du reçu…';

  @override
  String get expenseScanFailed => 'Total illisible. Saisis-le à la main.';

  @override
  String get expenseScanNoServer =>
      'Le scan a besoin de l’IA. Connecte-la dans les Réglages.';

  @override
  String get expenseScanError => 'IA injoignable. La photo reste jointe.';

  @override
  String get spendingDayEmpty => 'aucune dépense';

  @override
  String get composerShortcuts => 'Raccourcis';

  @override
  String get chatNewDay => 'Aujourd’hui · une nouvelle discussion chaque jour';

  @override
  String get voiceNoSpeech => 'Rien entendu. Réessaie.';

  @override
  String get voiceNoPermission =>
      'Le micro n’est pas autorisé. Active-le dans les réglages du téléphone.';

  @override
  String get voiceLanguage =>
      'Ce téléphone ne reconnaît pas encore la voix dans cette langue.';

  @override
  String get voiceNetwork => 'La reconnaissance vocale a besoin du réseau.';

  @override
  String get walletCardLocal => 'Seulement sur ce téléphone';

  @override
  String get settingsScene => 'Paysage';

  @override
  String get sceneAuto => 'Automatique';

  @override
  String get sceneHills => 'Collines vertes';

  @override
  String get sceneRice => 'Rizières';

  @override
  String get sceneBeach => 'Plage';

  @override
  String get sceneMountains => 'Montagnes';

  @override
  String get sceneCity => 'Ville';

  @override
  String walletCardKeeper(String name) {
    return 'Gardé par $name';
  }

  @override
  String walletCardCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
      one: '1 photo',
      zero: 'Aucune photo',
    );
    return '$_temp0';
  }

  @override
  String get summaryMinutesLabel => 'minutes ouvertes';

  @override
  String get alarmChip => 'Réveil';

  @override
  String get alarmBody =>
      'Sonne jusqu’à ce que tu fasses ce que tu as choisi ci-dessous.';

  @override
  String get alarmChannelName => 'Réveils';

  @override
  String get alarmDone => 'Te voilà réveillé. Bravo !';

  @override
  String get alarmContinue => 'Commencer la journée';

  @override
  String get alarmWrong => 'Pas celui-là. Réessaie.';

  @override
  String get repeatEveryDay => 'Tous les jours';

  @override
  String get repeatRestDays => 'Touche une date pour faire une pause';

  @override
  String get focusTitle => 'Concentration';

  @override
  String get focusStart => 'Commencer';

  @override
  String get focusStop => 'Arrêter';

  @override
  String get focusStopQuestion => 'Arrêter cette session ?';

  @override
  String get focusAgain => 'Encore une';

  @override
  String get focusLeftTitle => 'La session s’est terminée tôt';

  @override
  String get focusPrinciple =>
      'Plus de 15 secondes dans une autre appli terminent la session. Verrouiller le téléphone ne pose pas de problème. Les applis en pause restent fermées jusqu’à la fin.';

  @override
  String interceptWaitClock(String time) {
    return 'Attends $time';
  }

  @override
  String interceptMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String alarmHint(int count) {
    return '$count bonnes réponses arrêtent la sonnerie';
  }

  @override
  String repeatRestCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours de pause',
      one: '1 jour de pause',
    );
    return '$_temp0';
  }

  @override
  String focusMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String focusDoneTitle(int minutes) {
    return '$minutes minutes de concentration, terminé';
  }

  @override
  String focusToday(int sessions, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      sessions,
      locale: localeName,
      other: '$sessions sessions',
      one: '1 session',
    );
    return 'Aujourd’hui : $_temp0 · $minutes min';
  }

  @override
  String get awakeTitle => 'Tu es debout ?';

  @override
  String get awakeBody =>
      'Touche pour dire oui. Sinon le réveil sonne encore une fois dans 2 minutes.';

  @override
  String get awakeAction => 'Je suis debout';

  @override
  String get alarmTest => 'Essayer';

  @override
  String get alarmTestBanner => 'Juste un essai · rien ne sonne';

  @override
  String get alarmEmergency => 'Urgence : maintiens 5 secondes';

  @override
  String get alarmAskLater =>
      'Dans 5 minutes je te demande si tu es vraiment debout.';

  @override
  String get settingsLimits => 'Limites et réveils';

  @override
  String get settingsOpenLimit => 'Ouvertures par jour des applis en pause';

  @override
  String get settingsOpenLimitOff => 'Sans limite';

  @override
  String get settingsAskAwake => 'Redemander après le réveil';

  @override
  String get settingsAskAwakeHint =>
      'Après 5 minutes : « Tu es debout ? » Sans réponse, le réveil sonne encore une fois.';

  @override
  String interceptTimeUp(int minutes) {
    return 'Tes $minutes minutes sont écoulées';
  }

  @override
  String interceptLimitReached(int count) {
    return 'Ouvert $count fois aujourd’hui, ta limite. À demain.';
  }

  @override
  String get interceptFocusing => 'En session de concentration';

  @override
  String get interceptFocusTitle => 'Cette appli s’ouvrira après ta session';

  @override
  String get interceptBackToFocus => 'Retour à la concentration';

  @override
  String get calendarTitle => 'Calendrier';

  @override
  String get calendarAdd => 'Ajouter un jour à retenir';

  @override
  String get calendarUpcoming => 'À venir';

  @override
  String get calendarNothing =>
      'Rien pour l’instant. Touchez + pour ajouter un jour à retenir.';

  @override
  String get calendarNoJournal => 'Rien n’a été noté ce jour-là.';

  @override
  String calendarSpent(String amount) {
    return 'Dépensé : $amount';
  }

  @override
  String calendarFocus(int minutes) {
    return '$minutes min de concentration';
  }

  @override
  String get eventTitleHint =>
      'Qu’est-ce que c’est ? Un anniversaire, une commémoration…';

  @override
  String get eventSolar => 'Solaire';

  @override
  String get eventLunar => 'Lunaire';

  @override
  String get eventDay => 'Jour';

  @override
  String get eventMonth => 'Mois';

  @override
  String get eventYearly => 'Chaque année';

  @override
  String get eventRemind => 'Me le rappeler';

  @override
  String get eventRemindOnDay => 'Le jour même';

  @override
  String eventRemindDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours avant',
      one: '1 jour avant',
    );
    return '$_temp0';
  }

  @override
  String get eventTime => 'Heure';

  @override
  String get eventToday => 'Aujourd’hui';

  @override
  String get eventTomorrow => 'Demain';

  @override
  String eventInDays(int days) {
    return 'dans $days jours';
  }

  @override
  String chatActionEvent(String label) {
    return 'Dans le calendrier : $label';
  }

  @override
  String interceptEmergency(int left) {
    String _temp0 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other: 'Urgence · $left restants aujourd’hui',
      one: 'Urgence · 1 restant aujourd’hui',
    );
    return '$_temp0';
  }

  @override
  String get interceptEmergencyTitle => 'Utiliser un passe d’urgence ?';

  @override
  String interceptEmergencyBody(int minutes, int left) {
    return 'Passes d\'urgence restants aujourd\'hui : $left. S\'ouvre tout de suite pour $minutes minutes.';
  }

  @override
  String get interceptEmergencyConfirm => 'Ouvrir maintenant';

  @override
  String interceptOpenShort(int minutes) {
    return 'Ouvrir $minutes min';
  }

  @override
  String get interceptEmergencyAdvice =>
      'C\'est vraiment urgent ? Presque tout peut attendre cinq minutes.|Chaque raccourci rend le suivant plus facile. N\'en fais pas une habitude.|Tu as mis cette pause pour une bonne raison. Ne la saute que s\'il le faut.|Le toi de demain préférerait que tu attendes.|Cette porte est pour les vraies urgences, pas pour l\'ennui.|Essaie d\'attendre : c\'est plus court qu\'il n\'y paraît.';

  @override
  String get settingsStrictness => 'Niveau de sévérité';

  @override
  String settingsStrictnessHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count passes d’urgence par jour ouvrent aussitôt une appli en pause.',
      one: '1 passe d’urgence par jour ouvre aussitôt une appli en pause.',
      zero: 'Aucun passe d’urgence : chaque ouverture attend.',
    );
    return '$_temp0';
  }

  @override
  String get strictnessGentle => 'Doux';

  @override
  String get strictnessBalanced => 'Équilibré';

  @override
  String get strictnessStrict => 'Strict';

  @override
  String get strictnessLocked => 'Verrouillé';

  @override
  String get undo => 'Annuler';

  @override
  String deleteQuestion(String title) {
    return 'Supprimer « $title » ?';
  }

  @override
  String eventDeleted(String title) {
    return '« $title » supprimé';
  }

  @override
  String get calendarAddToDay => 'Ajouter à ce jour';

  @override
  String get calendarHoldHint =>
      'Maintenez un jour appuyé pour y ajouter quelque chose';

  @override
  String get eventTitleLabel => 'Nom';

  @override
  String get eventYear => 'Année';

  @override
  String get eventAllDay => 'Toute la journée';

  @override
  String get eventOtherTime => 'Autre';

  @override
  String get eventPassed => 'Ce jour est déjà passé';

  @override
  String get eventPresetMemorial => 'Commémoration';

  @override
  String get eventPresetBirthday => 'Anniversaire';

  @override
  String get eventPresetAnniversary => 'Anniversaire de couple';

  @override
  String get eventPresetAppointment => 'Rendez-vous';

  @override
  String get walletScreenTitle => 'Portefeuille';

  @override
  String get walletMoneyTab => 'Argent';

  @override
  String get walletPapersTab => 'Documents';

  @override
  String get chatMenu => 'Menu du chat';

  @override
  String get chatHistory => 'Discussions passées';

  @override
  String get chatHistoryEmpty =>
      'Pas encore de discussions passées. Dès demain, la discussion de chaque jour est gardée ici.';

  @override
  String get chatSettings => 'Réglages';

  @override
  String get walletEditPhoto => 'Rogner et pivoter';

  @override
  String get chatThinkingWords =>
      'Je réfléchis|Je médite|Je cuisine|Je cogite|Ça infuse|Je remue|Je bricole|Je creuse|Ça mijote|Je relie les points';

  @override
  String get walletLocked => 'Les documents sont verrouillés';

  @override
  String get walletUnlock => 'Déverrouiller';

  @override
  String get walletUnlockTitle => 'Déverrouiller vos documents';

  @override
  String get voiceMute => 'Arrêter la lecture à voix haute';

  @override
  String get voiceUnmute => 'Lire les réponses à voix haute';

  @override
  String get tourDay => 'Votre journée';

  @override
  String get tourDayBody => 'Tâches et petites habitudes dans une seule liste.';

  @override
  String get tourScroll => 'Moins de défilement';

  @override
  String get tourScrollBody =>
      'Une pause avant les applis qui mangent votre temps.';

  @override
  String get tourMoney => 'Argent et dates';

  @override
  String get tourMoneyBody =>
      'Notez vos dépenses. Ne manquez aucun jour important.';

  @override
  String get tourChat => 'Une ligne suffit';

  @override
  String get tourChatBody =>
      'Écris ou dis « café 3 € » ou « appeler maman 9h », et c’est rangé.';

  @override
  String obTrialTitle(int days) {
    return '$days jours, tout est ouvert';
  }

  @override
  String get obTrialBody => 'Sans carte. Rien n\'est prélevé tout seul.';

  @override
  String obTrialCta(int days) {
    return 'Commencer mes $days jours gratuits';
  }

  @override
  String obTrialThen(String price) {
    return 'Ensuite à partir de $price par mois. Voir les offres';
  }

  @override
  String get trialToday => 'Aujourd\'hui';

  @override
  String get trialTodayBody => 'Tout est ouvert.';

  @override
  String trialDay(int day) {
    return 'Jour $day';
  }

  @override
  String get trialNoteBody =>
      'Un mot discret dans l\'appli. Aucune notification.';

  @override
  String get trialEndBody =>
      'Choisissez une offre pour continuer, ou arrêtez ici.';

  @override
  String get planTitle => 'Votre offre';

  @override
  String get planPro => 'Socius Pro';

  @override
  String get planProBody => 'Merci. Tout est ouvert.';

  @override
  String planTrialLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Encore $count jours gratuits',
      one: 'Dernier jour gratuit',
      zero: 'Les jours gratuits sont terminés',
    );
    return '$_temp0';
  }

  @override
  String get planTrialBody =>
      'Tout reste ouvert jusque-là. Choisissez une offre quand vous voulez.';

  @override
  String get planTrialOver => 'Vos jours gratuits sont terminés';

  @override
  String planTrialOverBody(String name) {
    return 'Tout ce que vous avez enregistré reste consultable. Choisissez une formule pour ajouter du nouveau et remettre $name devant vos applis.';
  }

  @override
  String get planYearly => 'Annuelle';

  @override
  String get planMonthly => 'Mensuelle';

  @override
  String planPerYear(String price) {
    return '$price par an';
  }

  @override
  String planPerMonth(String price) {
    return '$price par mois';
  }

  @override
  String planSave(int percent) {
    return 'Économisez $percent%';
  }

  @override
  String get planContinueYearly => 'Continuer avec l\'annuelle';

  @override
  String get planContinueMonthly => 'Continuer avec la mensuelle';

  @override
  String get planRenewNote =>
      'Se renouvelle jusqu\'à l\'annulation. Annulez à tout moment dans la boutique.';

  @override
  String get planRestore => 'Restaurer les achats';

  @override
  String get planRestoreNone => 'Aucun achat trouvé sur ce compte.';

  @override
  String get planStoreUnavailable =>
      'La boutique n\'est pas disponible pour le moment.';

  @override
  String get planFailed => 'L\'achat n\'a pas abouti. Rien n\'a été prélevé.';

  @override
  String get planSeePlans => 'Voir les offres';

  @override
  String get quickNoticeTitle => 'Note rapide';

  @override
  String get quickNoticeBody =>
      'Écris « café 3 € » ou « appeler maman demain 9h »';

  @override
  String get quickNoticeAction => 'Écrire';

  @override
  String get quickNoticeHint => 'Dépense ou tâche';

  @override
  String get settingsQuickNotice => 'Note rapide dans les notifications';

  @override
  String get settingsQuickNoticeHint =>
      'Une ligne épinglée et discrète pour noter une dépense ou une tâche sans ouvrir l\'app.';

  @override
  String get chatQuickNoted => 'Noté.';

  @override
  String get settingsGeneral => 'Général';

  @override
  String get settingsLook => 'Apparence';

  @override
  String get itemDay => 'Jour';

  @override
  String get chatQuickKept =>
      'Je n\'arrive pas à me connecter. Je garde ça et j\'y reviens dès que je suis en ligne.';

  @override
  String levelOpens(int count) {
    return 'Ouvertures par jour : $count';
  }

  @override
  String get levelOpensNone => 'Ouvertures par jour : sans limite';

  @override
  String levelFirstWait(String time) {
    return 'Première attente : $time';
  }

  @override
  String levelPasses(int count) {
    return 'Ouvertures urgentes par jour : $count';
  }

  @override
  String get levelWaitGrows => 'Chaque ouverture allonge l’attente suivante.';

  @override
  String dodgeRemoveWarning(String app) {
    return '$app a quitté la liste. Si elle revient dans la journée, tes attentes doublent.';
  }

  @override
  String dodgeCaught(String app, int factor) {
    return '$app est revenue dans la liste après une pause. Attentes ×$factor pendant 24 heures.';
  }

  @override
  String interceptPenalty(int factor) {
    return 'Attentes ×$factor pour l’instant : une appli en pause a été retirée de la liste puis remise.';
  }

  @override
  String get noticesTitle => 'Notifications';

  @override
  String get noticesEmpty => 'Rien de nouveau.';

  @override
  String get noticesClear => 'Tout effacer';

  @override
  String noticeDodgeTitle(int factor) {
    return 'Attentes ×$factor';
  }

  @override
  String noticeDodgeBody(String app) {
    return '$app a été retirée de la liste puis remise. Les attentes restent plus longues pendant 24 heures.';
  }

  @override
  String get noticeQuickImportedTitle => 'Enregistré depuis la notification';

  @override
  String get noticeQuickReviewedTitle => 'Lignes hors ligne vérifiées';

  @override
  String noticeLines(int count) {
    return 'Lignes : $count';
  }

  @override
  String get appsHistory => 'Historique de la liste';

  @override
  String appsHistoryAdded(String app) {
    return '$app ajoutée';
  }

  @override
  String appsHistoryRemoved(String app) {
    return '$app retirée';
  }

  @override
  String appsHistoryCount(int count) {
    return 'Éléments en pause passés à $count';
  }

  @override
  String get itemLate => 'En retard';

  @override
  String get todayDone => 'Terminé';

  @override
  String get appsGuardingNone => 'Aucune appli choisie';

  @override
  String get appsGuardingHint =>
      'Activez les applis qui vous font perdre du temps. Elles s’affichent ici ; touchez-en une pour la retirer.';

  @override
  String get settingsSounds => 'Sons';

  @override
  String get planHeroTitle => 'Reprenez votre temps aux réseaux sociaux';

  @override
  String get planHeroPause =>
      'Une pause avant chaque ouverture, pour choisir au lieu de vous laisser happer';

  @override
  String get planHeroLimit =>
      'Une limite d’ouvertures par jour, avec des attentes qui s’allongent';

  @override
  String get planHeroLevels =>
      'Quatre niveaux de rigueur, de doux à verrouillé';

  @override
  String get planStatWalks => 'fois où vous avez renoncé';

  @override
  String get planStatQuiet => 'jours sans défiler';

  @override
  String get planAlso =>
      'Aussi inclus : tâches, habitudes, dépenses, calendrier et notes.';

  @override
  String get chatErrorLimit =>
      'Mes réponses par IA sont épuisées pour l’instant. Les lignes avec @ marchent toujours.';

  @override
  String get chatErrorLimitPlans => 'Voir les offres pour en avoir plus';

  @override
  String get chatErrorEmpty =>
      'Je n\'ai pas réussi à répondre. Essaie de le dire autrement.';

  @override
  String get expenseNote => 'Quoi';

  @override
  String get expenseAmount => 'Montant';

  @override
  String get planPending =>
      'Votre paiement attend d\'être confirmé. Pro s\'ouvrira tout seul dès qu\'il sera validé.';

  @override
  String get planLoading => 'Récupération des prix auprès du store…';

  @override
  String get planPricesFailed =>
      'Impossible de charger les prix. Vérifiez votre connexion et réessayez.';

  @override
  String get planRetry => 'Réessayer';

  @override
  String get planTerms => 'Conditions';

  @override
  String get planPrivacy => 'Confidentialité';

  @override
  String get planManage => 'Gérer ou annuler votre abonnement';

  @override
  String planStartFree(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Commencer $n jours gratuits',
      one: 'Commencer 1 jour gratuit',
    );
    return '$_temp0';
  }

  @override
  String get planPopular => 'Le plus choisi';

  @override
  String planNoteTrial(int n, String date, String price) {
    return '$n jours gratuits. Premier prélèvement le $date : $price. Se renouvelle jusqu\'à l\'annulation. Annulez à tout moment dans la boutique.';
  }

  @override
  String planNoteNow(String price) {
    return 'Premier prélèvement aujourd\'hui : $price. Se renouvelle jusqu\'à l\'annulation. Annulez à tout moment dans la boutique.';
  }

  @override
  String get planSoFar => 'Ce que vous avez déjà accompli';

  @override
  String get planStatDone => 'choses faites';

  @override
  String get planStatBlooms => 'jours en fleur';

  @override
  String obOfferTitleApps(String name, String apps) {
    return '$name vous aide à moins scroller sur $apps et à avancer chaque jour';
  }

  @override
  String obOfferTitle(String name) {
    return '$name vous aide à moins scroller et à avancer chaque jour';
  }

  @override
  String obOfferTwo(String first, String second) {
    return '$first et $second';
  }

  @override
  String get obOfferFree => 'Aujourd\'hui : gratuit';

  @override
  String obOfferCharge(String date) {
    return '$date : premier prélèvement';
  }

  @override
  String obOfferNote(int day) {
    return 'Jour $day : un rappel dans l\'appli';
  }

  @override
  String obOfferChoose(int day) {
    return 'Jour $day : choisissez une formule ou arrêtez';
  }

  @override
  String get alarmMissionTitle => 'Comment l’arrêter';

  @override
  String get alarmMissionBody =>
      'Choisis ce que tu dois faire avant que l’alarme se taise. Prends l’option facile si les énigmes, ce n’est pas ton truc.';

  @override
  String get missionHold => 'Appui long';

  @override
  String missionHoldBody(int seconds) {
    return 'Maintiens un gros bouton pendant $seconds secondes. Rien à réfléchir.';
  }

  @override
  String get missionShake => 'Secouer le téléphone';

  @override
  String missionShakeBody(int count) {
    return 'Secoue-le $count fois.';
  }

  @override
  String get missionSteps => 'Marcher';

  @override
  String missionStepsBody(int count) {
    return 'Fais $count pas avec le téléphone à la main.';
  }

  @override
  String get missionMatch => 'Trouver l’image';

  @override
  String missionMatchBody(int count) {
    return 'Touche l’image identique, $count fois. Ni chiffres ni mots.';
  }

  @override
  String get missionMath => 'Calculs';

  @override
  String missionMathBody(int count) {
    return 'Résous $count calculs. Choisis la difficulté.';
  }

  @override
  String get missionMathEasy => 'Facile';

  @override
  String get missionMathMedium => 'Moyen';

  @override
  String get missionMathHard => 'Difficile';

  @override
  String get missionScan => 'Scanner un code';

  @override
  String get missionScanBody =>
      'Scanne un code-barres ou un QR code que tu as choisi, comme celui de ton dentifrice. Fonctionne sans internet.';

  @override
  String get missionScanChoose => 'Choisir le code';

  @override
  String get missionScanChange => 'Changer le code';

  @override
  String get missionScanSaved => 'Code enregistré';

  @override
  String get missionScanPrompt =>
      'Vise avec la caméra le code-barres ou le QR code que tu veux utiliser.';

  @override
  String get missionScanNoCamera =>
      'Impossible d’utiliser la caméra. Autorise-la dans les réglages du téléphone ou choisis une autre méthode.';

  @override
  String get missionTry => 'Essayer';

  @override
  String get alarmHoldButton => 'Maintenir pour arrêter';

  @override
  String get alarmHoldHint =>
      'Garde le doigt sur le bouton jusqu’à ce que l’anneau soit plein';

  @override
  String get alarmShakeHint => 'Secoue ton téléphone';

  @override
  String get alarmStepsHint => 'Lève-toi et marche';

  @override
  String get alarmMatchHint => 'Touche l’image identique';

  @override
  String get alarmScanHint => 'Scanne le code choisi';

  @override
  String get alarmScanWrong => 'C’est un autre code';

  @override
  String get alarmCantDo => 'Je ne peux pas le faire là';

  @override
  String get alarmFallback => 'Remplacé par les images à trouver.';

  @override
  String get alarmEased => 'C’est un peu plus facile maintenant.';

  @override
  String alarmCount(int done, int total) {
    return '$done sur $total';
  }

  @override
  String get alarmRepeatNote =>
      'Sur cet iPhone, l’alarme te relance plusieurs fois de suite au lieu de sonner sans fin.';

  @override
  String get settingsAlarmMission => 'Arrêt des alarmes';

  @override
  String get wakeTitle => 'Lever';

  @override
  String wakeStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours d’affilée levé à l’heure',
      one: '1 jour levé à l’heure',
      zero: 'Pas encore de jour levé à l’heure',
    );
    return '$_temp0';
  }

  @override
  String get wakeEmpty =>
      'Les alarmes auxquelles tu réponds s’afficheront ici.';

  @override
  String wakeUpIn(String time) {
    return 'Debout en $time';
  }

  @override
  String get wakeEmergency => 'Arrêtée en urgence';

  @override
  String get obAlarmTitle => 'Comment veux-tu arrêter tes alarmes ?';

  @override
  String get obAlarmBody =>
      'L’alarme sonne jusqu’à ce que tu fasses une petite chose. Choisis ce qui te convient ; tu peux changer à tout moment.';

  @override
  String get widgetSpendToday => 'Aujourd\'hui';

  @override
  String get widgetSpendMonth => 'Ce mois-ci';

  @override
  String get widgetQuickExpense => 'Dépense';

  @override
  String get widgetQuickTodo => 'Tâche';

  @override
  String get widgetQuickVoice => 'Parler';

  @override
  String journeyTitle(String name) {
    return 'Les voyages de $name';
  }

  @override
  String journeyHomeHint(String name) {
    return 'Termine la liste du jour ou fais fleurir la plante, et $name part en voyage.';
  }

  @override
  String journeyDoneToday(String name) {
    return '$name est déjà sorti aujourd\'hui. Nouveau voyage demain.';
  }

  @override
  String journeyAway(String name, String time) {
    return '$name est en balade. Retour à $time avec une histoire pour toi';
  }

  @override
  String journeyBack(String name) {
    return '$name est de retour avec une histoire';
  }

  @override
  String get journeyHear => 'Écouter l\'histoire';

  @override
  String journeyFound(String name, String thing) {
    return '$name a rapporté : $thing';
  }

  @override
  String get journeyJustListen => 'Juste écouter';

  @override
  String get journeyStageBaby => 'Bébé';

  @override
  String get journeyStageSmall => 'Petit';

  @override
  String get journeyStageBig => 'Grand';

  @override
  String get journeyStageGrown => 'Adulte';

  @override
  String journeyGrow(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Encore $count voyages et $name grandit',
      one: 'Encore 1 voyage et $name grandit',
    );
    return '$_temp0';
  }

  @override
  String journeyGrownUp(String name) {
    return '$name a fini de grandir';
  }

  @override
  String journeyTrips(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count voyages',
      one: '1 voyage',
      zero: 'Pas encore de voyage',
    );
    return '$_temp0';
  }

  @override
  String get traitCurious => 'Curieux';

  @override
  String get traitCalm => 'Calme';

  @override
  String get traitPlayful => 'Joueur';

  @override
  String get traitCaring => 'Attentionné';

  @override
  String get traitBrave => 'Courageux';

  @override
  String get journeyCharacter => 'Caractère';

  @override
  String journeyCharacterEmpty(String name) {
    return 'Réponds aux questions de $name et son caractère se dessinera.';
  }

  @override
  String journeyBook(int count, int total) {
    return 'Trouvailles · $count sur $total';
  }

  @override
  String get journeyUnknown => 'Pas encore trouvé';

  @override
  String journeyEnergy(int count, int max) {
    return 'Repas pour la route · $count sur $max';
  }

  @override
  String journeyEnergyHint(String name) {
    return 'Bien nourri, $name va plus loin et trouve des choses plus rares.';
  }

  @override
  String get tale0 =>
      'J\'ai suivi des fourmis jusqu\'à leur fourmilière. Elles portent dix fois leur taille sans jamais se plaindre.';

  @override
  String get tale1 =>
      'Je me suis assis au bord de la mare jusqu\'à ce qu\'une grenouille ose s\'asseoir aussi. Pas un mot. C\'était parfait.';

  @override
  String get tale2 =>
      'Le vent m\'a fait tourner et je me suis perdu un moment. Puis j\'ai vu notre colline et tout allait bien.';

  @override
  String get tale3 =>
      'J\'ai croisé un escargot qui allait par là aussi. On a fait la course. Je ne dirai pas qui a gagné.';

  @override
  String get tale4 =>
      'Il a plu, alors j\'ai attendu sous une grande feuille en écoutant. La pluie sonne différemment sur chaque feuille.';

  @override
  String get tale5 =>
      'J\'ai grimpé sur le plus haut rocher. De là-haut, une journée entière paraît petite et faisable.';

  @override
  String get tale6 =>
      'Un oiseau m\'a appris trois notes de sa chanson. J\'ai répété tout le long du retour.';

  @override
  String get tale7 =>
      'J\'ai trouvé un coin d\'herbe si douce que j\'ai failli m\'endormir. Je te le montrerai un jour.';

  @override
  String get tale8 =>
      'J\'ai aidé un scarabée à se remettre sur ses pattes. Il est parti sans merci, et ce n\'est pas grave.';

  @override
  String get tale9 =>
      'J\'ai regardé les nuages, et l\'un d\'eux te ressemblait tout à fait quand tu finis ta liste.';

  @override
  String get tale10 =>
      'J\'ai traversé le ruisseau de pierre en pierre. La troisième bougeait. J\'y suis allé quand même.';

  @override
  String get tale11 =>
      'J\'ai marché jusqu\'à ce que la lumière devienne dorée, puis je n\'ai voulu que rentrer te raconter.';

  @override
  String get find0 => 'Un galet de rivière tout lisse';

  @override
  String get find1 => 'Une plume';

  @override
  String get find2 => 'Un gland';

  @override
  String get find3 => 'Un trèfle à quatre feuilles';

  @override
  String get find4 => 'Un coquillage';

  @override
  String get find5 => 'Une pomme de pin';

  @override
  String get find6 => 'Un bouton rouge';

  @override
  String get find7 => 'Une fleur séchée';

  @override
  String get find8 => 'Une toute petite lanterne';

  @override
  String get find9 => 'Une carte avec un coin manquant';

  @override
  String get find10 => 'Une pierre en forme d\'étoile';

  @override
  String get find11 => 'Un bocal de brume du matin';

  @override
  String get find12 => 'Une clochette en argent';

  @override
  String get find13 => 'Une feuille changée en pierre';

  @override
  String get find14 => 'Une boussole qui montre la maison';

  @override
  String get find15 => 'Une bille avec une galaxie dedans';

  @override
  String get ask0 =>
      'Devant un chemin inconnu, tu le suis ou tu regardes d\'abord ?';

  @override
  String get ask0a => 'Le suivre';

  @override
  String get ask0b => 'Regarder';

  @override
  String get ask1 =>
      'Qu\'est-ce qui embellit une belle journée : un jeu rigolo ou un geste gentil pour quelqu\'un ?';

  @override
  String get ask1a => 'Un jeu rigolo';

  @override
  String get ask1b => 'Un geste gentil';

  @override
  String get ask2 =>
      'Quand quelque chose fait un peu peur, tu y vas quand même ou tu attends le bon moment ?';

  @override
  String get ask2a => 'J\'y vais';

  @override
  String get ask2b => 'J\'attends un peu';

  @override
  String get ask3 =>
      'Avec une heure libre, tu apprends quelque chose ou tu joues juste ?';

  @override
  String get ask3a => 'Apprendre';

  @override
  String get ask3b => 'Juste jouer';

  @override
  String get ask4 =>
      'Un ami passe une mauvaise journée. Tu restes près de lui ou tu vas arranger les choses ?';

  @override
  String get ask4a => 'Rester près';

  @override
  String get ask4b => 'Arranger ça';

  @override
  String get ask5 =>
      'Tu aimes tes soirées comment : calmes ou pleines de fun ?';

  @override
  String get ask5a => 'Calmes';

  @override
  String get ask5b => 'Pleines de fun';

  @override
  String get guardOffTitle => 'La pause des applis s\'est arrêtée';

  @override
  String get guardOffBody =>
      'L\'autorisation a été désactivée. Touche pour la réactiver.';

  @override
  String get reminderNoPermission =>
      'Enregistré, mais les notifications de cette appli sont désactivées : le rappel ne peut pas sonner. Active-les dans les réglages du téléphone.';

  @override
  String get widgetGuardTitle => 'Réseaux sociaux aujourd’hui';

  @override
  String get widgetGuardSaved => 'gagné';

  @override
  String get widgetGuardWaited => 'attendu';

  @override
  String get widgetGuardWalks => 'renoncements';

  @override
  String get widgetGuardOpens => 'ouvertures';

  @override
  String get widgetUnitMin => ' min';

  @override
  String get widgetUnitHour => ' h';

  @override
  String progressLess(String time) {
    return '$time de moins qu’hier à cette heure';
  }

  @override
  String progressMore(String time) {
    return '$time de plus qu’hier à cette heure';
  }

  @override
  String get progressSame => 'Comme hier à cette heure';

  @override
  String get rewardNewOutfit => 'Nouvelle tenue';

  @override
  String get rewardNewHome => 'Nouvelle maison';

  @override
  String get rewardTreatsEarned => 'Friandises gagnées';

  @override
  String rewardGrew(String name) {
    return '$name a grandi';
  }

  @override
  String rewardOutfitUse(String name) {
    return '$name peut la porter tout de suite. Changez-la quand vous voulez dans sa chambre.';
  }

  @override
  String rewardHomeUse(String name) {
    return 'Elle est maintenant dans le jardin de $name, sur l\'écran d\'accueil de l\'app aussi.';
  }

  @override
  String rewardTreatsUse(String name) {
    return 'Les friandises sont la nourriture de $name. Bien nourri, il part en voyage et grandit.';
  }

  @override
  String rewardGrewUse(String name) {
    return 'Chaque voyage fait grandir $name un peu.';
  }

  @override
  String get rewardWear => 'La porter maintenant';

  @override
  String get rewardMoveIn => 'Emménager';

  @override
  String rewardFeed(String name) {
    return 'Nourrir $name';
  }

  @override
  String get rewardNice => 'Super !';

  @override
  String get settingsLiveDay => 'Aujourd’hui dans la Dynamic Island';

  @override
  String get settingsLiveDayHint =>
      'Garde ce qu’il te reste aujourd’hui sur l’écran verrouillé et dans la Dynamic Island, avec des boutons pour noter une dépense ou ajouter une tâche.';

  @override
  String liveFocusBody(String name) {
    return 'Pose ton téléphone. $name veille.';
  }

  @override
  String get liveFocusDone => 'Séance terminée';

  @override
  String shieldLimitReached(String count) {
    return 'Tu as utilisé les $count ouvertures d’aujourd’hui. Elle rouvrira demain.';
  }

  @override
  String get liveTick => 'Fait';

  @override
  String journeyWidgetAway(String name) {
    return '$name est parti explorer';
  }

  @override
  String get alarmKitTitle => 'C’est l’heure de se lever';

  @override
  String get alarmKitOpen => 'Éteindre dans Socius';

  @override
  String get alarmKitUsage =>
      'Socius fait sonner tes alarmes même quand le téléphone est en silencieux ou en mode Concentration.';

  @override
  String get settingsDataTitle => 'Tes données';

  @override
  String get settingsExport => 'Exporter mes données';

  @override
  String get settingsExportHint =>
      'Un fichier avec ta liste, tes notes, tes dépenses et ton agenda, à garder ou à transférer ailleurs.';

  @override
  String get settingsDelete => 'Supprimer toutes mes données';

  @override
  String get settingsDeleteHint =>
      'Efface tout ce que cette appli conserve sur ce téléphone.';

  @override
  String get settingsDeleteQuestion => 'Tout supprimer ?';

  @override
  String get settingsDeleteBody =>
      'Ta liste, tes notes, tes dépenses, ton agenda, ton jardin et ton compagnon seront supprimés de ce téléphone. C\'est irréversible. Un abonnement payant n\'est pas résilié pour autant.';

  @override
  String get settingsDeleteConfirm => 'Tout supprimer';

  @override
  String get settingsDeleteDone =>
      'Tout est supprimé. Ferme l\'appli et rouvre-la pour repartir de zéro.';

  @override
  String get settingsSupport => 'Contacter l\'assistance';

  @override
  String settingsVersion(String version) {
    return 'Version $version';
  }

  @override
  String get expenseDeleted => 'Dépense supprimée';

  @override
  String get homeAllNotes => 'Toutes les notes';

  @override
  String get notesSearchHint => 'Rechercher des notes';

  @override
  String get notesEmpty => 'Pas encore de notes.';

  @override
  String get notesNoMatch => 'Aucun résultat.';

  @override
  String get noteDeleted => 'Note supprimée';

  @override
  String get iconNames =>
      'Eau|Livre|Marche|Course|Calme|Sommeil|Moins de téléphone|Repas|Patte|Lapin|Oiseau|Abeille|Feuille|Soleil|Cœur|Étoile|Études|Écriture|Travail|Code|Musique|Art|Vélo|Sport|Ménage|Courses|Appel|Médicament';

  @override
  String get blockWindows => 'Heures calmes';

  @override
  String get blockWindowsNeedApps =>
      'Choisis d’abord au moins une appli. Pour l’instant, il n’y a rien à garder fermé.';

  @override
  String get blockWindowSleep => 'Heure du coucher';

  @override
  String get blockWindowWork => 'Heures de travail';

  @override
  String get blockWindowStudy => 'Temps d’étude';

  @override
  String blockWindowSleepNow(String name) {
    return '$name dort';
  }

  @override
  String blockWindowWorkNow(String name) {
    return '$name travaille';
  }

  @override
  String blockWindowStudyNow(String name) {
    return '$name étudie';
  }

  @override
  String blockWindowUntil(String time) {
    return 'Tes applis en pause rouvrent à $time.';
  }

  @override
  String blockWindowFrom(String time) {
    return 'De $time';
  }

  @override
  String blockWindowTo(String time) {
    return 'À $time';
  }

  @override
  String focusStopKeeps(String name) {
    return 'Ces minutes ne comptent pas. Ce que $name fabrique reste à moitié fini et attend la prochaine fois.';
  }

  @override
  String focusLeftKeeps(String name) {
    return 'Tu es allé dans une autre appli, ces minutes ne comptent pas. $name garde l’objet à moitié fini pour la prochaine fois.';
  }

  @override
  String craftDone(String name, String thing) {
    return '$name a fabriqué ceci : $thing. Un peu de travers. Très grande fierté.';
  }

  @override
  String craftHalfDone(String thing) {
    return 'À moitié fini : $thing';
  }

  @override
  String craftShelfTitle(String name) {
    return 'Fabriqué par $name';
  }

  @override
  String craftShelfHint(String name) {
    return '$name termine un objet à chaque session de concentration.';
  }

  @override
  String get craftUnknown => 'Pas encore fabriqué';

  @override
  String craftTimes(String thing, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'fabriqué $count fois',
      one: 'fabriqué 1 fois',
    );
    return '$thing, $_temp0';
  }

  @override
  String get craftNames =>
      'mug|tasse à thé|moufle|pull|sac|parapluie|couverture|mini-canapé|lampe|bateau|cloche|porte-clés|gâteau|petite voiture|fusée|montre|carnet|médaille|nichoir|robot';

  @override
  String get craftColours => 'rose|jaune|vert|bleu';

  @override
  String get weekReportOpen => 'Retour sur la semaine dernière';

  @override
  String get weekReportTitle => 'La semaine dernière';

  @override
  String weekReportPicture(String name) {
    return '$name dans son petit monde';
  }

  @override
  String weekReportWalked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count fois, tu allais ouvrir une appli en pause, et tu ne l’as pas fait.',
      one:
          'Une fois, tu allais ouvrir une appli en pause, et tu ne l’as pas fait.',
    );
    return '$_temp0';
  }

  @override
  String weekReportMore(int count) {
    return '$count de plus que la semaine d’avant.';
  }

  @override
  String get weekReportSame => 'Comme la semaine d’avant.';

  @override
  String weekReportLess(int count) {
    return 'La semaine d’avant, c’était $count.';
  }

  @override
  String weekReportRegained(String time) {
    return '$time de moins dans les applis en pause que la semaine d’avant. Ce temps est de nouveau à toi.';
  }

  @override
  String weekReportTime(String time, String before) {
    return '$time dans les applis en pause. La semaine d’avant : $before.';
  }

  @override
  String weekReportHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count heures',
      one: '1 heure',
    );
    return '$_temp0';
  }

  @override
  String weekReportMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String weekReportOpened(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tu as ouvert des applis en pause $count fois.',
      one: 'Tu as ouvert une appli en pause une fois.',
    );
    return '$_temp0';
  }

  @override
  String weekReportOpenedMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes au plus en tout.',
      one: '1 minute au plus en tout.',
    );
    return '$_temp0';
  }

  @override
  String weekReportBloomed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'La plante a fleuri $count jours. J’ai compté.',
      one: 'La plante a fleuri un jour. Je l’ai vue s’ouvrir.',
    );
    return '$_temp0';
  }

  @override
  String weekReportDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tu as terminé $count tâches.',
      one: 'Tu as terminé une tâche.',
    );
    return '$_temp0';
  }

  @override
  String weekReportFocused(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes de concentration.',
      one: '1 minute de concentration.',
    );
    return '$_temp0';
  }

  @override
  String get weekReportStepTurnBack =>
      'Cette semaine, essaie de faire demi-tour une fois pendant l’attente.';

  @override
  String weekReportStepPlant(int count) {
    return '$count petites choses dans la journée font fleurir la plante. Commence par une.';
  }

  @override
  String get weekReportStepKeep =>
      'Choisis une chose qui a marché la semaine dernière et refais-la aujourd’hui.';

  @override
  String get weekReportOwn =>
      'J’ai tricoté une écharpe. Un bout est plus long que l’autre. Je l’aime beaucoup.';

  @override
  String get weekReportQuiet => 'Je n’ai rien noté pour la semaine dernière.';

  @override
  String get weekReportQuietOwn =>
      'J’ai fait une tasse. L’anse est de travers, mais elle tient l’eau.';

  @override
  String get weekReportQuietStep => 'Une petite chose suffit pour aujourd’hui.';

  @override
  String get weekCardOpen => 'Créer une image à partager';

  @override
  String get weekCardShare => 'Partager';

  @override
  String weekCardTitle(String name) {
    return 'Une semaine avec $name';
  }

  @override
  String get weekCardRegained => 'de moins sur les applis en pause';

  @override
  String weekCardWalked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'fois laissé tomber',
      one: 'fois laissé tomber',
    );
    return '$_temp0';
  }

  @override
  String weekCardBloomed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'jours en fleur',
      one: 'jour en fleur',
    );
    return '$_temp0';
  }

  @override
  String weekCardDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'tâches terminées',
      one: 'tâche terminée',
    );
    return '$_temp0';
  }

  @override
  String weekCardFocus(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'minutes de concentration',
      one: 'minute de concentration',
    );
    return '$_temp0';
  }

  @override
  String obMatchTitle(String name) {
    return '$name pourrait bien te correspondre';
  }

  @override
  String obMatchSleep(String name) {
    return '$name dort très bien et aimerait se coucher tôt avec toi.';
  }

  @override
  String obMatchMove(String name) {
    return '$name est toujours partant pour une balade, parfait pour bouger plus.';
  }

  @override
  String obMatchLearn(String name) {
    return 'Tout intrigue $name, parfait pour lire et apprendre.';
  }

  @override
  String obMatchFocus(String name) {
    return '$name sait rester tranquillement à côté de toi pendant que tu travailles.';
  }

  @override
  String obMatchPeople(String name) {
    return '$name aime rester près de ceux qu’on aime, comme toi.';
  }

  @override
  String obMatchRest(String name) {
    return '$name prend son temps et n’est jamais pressé, une bonne compagnie pour se reposer.';
  }

  @override
  String obMatchAnyone(String name) {
    return '$name est facile à vivre et s’entend avec tout le monde.';
  }

  @override
  String get obEggOthers => 'Ou choisis un autre œuf';

  @override
  String get obWorldLine =>
      'Une petite créature qui vit dans le paysage de cette appli. Elle connaît bien ta journée, mais pas tout ce qui se passe dehors.';

  @override
  String get obNameWhat => 'Comment aimerais-tu m’appeler ?';

  @override
  String get obTimeAsk =>
      'Environ combien d’heures par jour passes-tu sur ton téléphone ?';

  @override
  String get obTimeBody => 'Une estimation à la louche suffit.';

  @override
  String obTimeHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours heures',
      one: '1 heure',
    );
    return '$_temp0';
  }

  @override
  String obTimeYear(int days) {
    return 'Au total, cela fait environ $days jours entiers par an, une estimation à partir de ton propre chiffre.';
  }

  @override
  String get accBeanie => 'Bonnet';

  @override
  String get accFlowerCrown => 'Couronne de fleurs';

  @override
  String get accHeadphones => 'Casque audio';

  @override
  String get accBandana => 'Bandana';

  @override
  String get homeTreehouse => 'Cabane dans l’arbre';

  @override
  String get homeIgloo => 'Igloo';

  @override
  String get talesByKind =>
      'Pendant une heure, je n’ai pas bougé à côté d’un caillou. Un moineau s’est posé sur le mauvais des deux.|J’ai trouvé un mur bien chaud et il fallait absolument m’allonger dessus. Ça a pris presque tout le voyage. Ça valait le coup.|J’ai traversé tout le champ en courant, les oreilles au vent. Puis retour en courant, tellement c’était bien.|J’ai serré la main à une ruche. Les abeilles sont restées polies. Maintenant je garde mes distances.|J’ai sauté d’une marche en battant des ailes. C’était un vol court, mais c’était un vol.|J’ai rapporté un bâton tout le long du chemin. Au portail, il ne passait pas. On en discute encore.|J’ai suivi des traces tout doucement pendant longtemps. C’étaient les miennes.|J’ai dévalé la colline sur le ventre. En bas, j’ai remonté à pied, très sérieusement.|J’ai dit bonjour à un poisson et il a répondu quelque chose. Je crois que ça parlait de la météo.|J’ai flotté au-dessus d’un pique-nique pour leur faire un peu d’ombre. Quelqu’un a remercié l’arbre.|J’ai essayé de faire peur à une citrouille. Elle n’a pas bougé du tout. Très courageuse, cette citrouille.|Je me suis pendu à une feuille pour voir le monde à l’envers. C’est pareil, sauf que les canards ont l’air surpris.';

  @override
  String get talesByStage =>
      'Aujourd’hui j’ai dépassé le moulin, sans personne. Le chemin continue après. Je me le demandais depuis toujours.|J’atteins la branche la plus basse maintenant. Il n’y avait rien dessus. J’ai vérifié deux fois.|Une vieille barque dormait dans les roseaux, alors je suis monté jouer au capitaine. Un canard a embarqué, puis quatre autres. On s’est mis d’accord sur un cap, et personne n’a ramé. Quand le soleil a baissé, j’ai annoncé qu’on était arrivés, et tout le monde est descendu très satisfait.|J’ai rencontré une taupe qui creusait jusqu’à la mer. C’est loin, ai-je dit. Elle m’a répondu qu’elle ne creuse que jusqu’au déjeuner, chaque jour. J’ai aidé un moment et on est arrivés à un navet. Elle était ravie. Elle n’avait pas prévu de navet.|Je suis retourné à la mare de mes premiers voyages. Dans mon souvenir, elle était immense. Elle est toute petite, et la grenouille est devenue un papi. Au début, il ne m’a pas reconnu. Puis il s’est un peu poussé, comme avant, et je me suis assis.|Un tout petit hérisson m’a demandé le chemin de la lisière. Je le connaissais, alors on y a marché ensemble, à son rythme. Ça a pris tout l’après-midi. Il m’a expliqué plein de choses. À peu près la moitié était vraie.';

  @override
  String get situationTales =>
      'J’ai tricoté une écharpe. Un bout est deux fois plus large que l’autre. Je la trouve magnifique.|J’ai longtemps fait signe à quelqu’un dans un champ. C’était un épouvantail. Ça reste entre nous.|J’ai inventé une blague. Pourquoi l’escargot portait-il une valise ? Il déménageait. Aucun escargot n’a encore ri.|J’ai fait une tasse en argile. Elle est tordue et fuit à gauche, alors je bois à droite. Ça marche très bien.|J’ai passé la journée à m’entraîner à saluer la chouette. Quand elle est arrivée, j’ai dit « bon appétit ». Elle ne mangeait pas.|Pendant une semaine, j’ai dit bonjour à un buisson tous les matins, et je l’ai même arrosé. C’était un hérisson. Il a été très patient.';

  @override
  String get situationRecalls =>
      'J’ai mis mon écharpe en route. Le bout large, c’est pour le vent.|Je suis repassé devant l’épouvantail. Cette fois, juste un signe de tête.|J’ai raconté ma blague de la valise à un autre escargot. Il réfléchit encore.|J’ai emporté ma tasse tordue. Maintenant elle fuit aussi à droite. Je bois vite.|J’ai croisé la chouette. J’ai dit bonsoir, tout à fait correctement. Puis je suis rentré dans une porte.|Aujourd’hui, le hérisson a dit bonjour en premier. J’avais l’arrosoir avec moi. L’habitude.';

  @override
  String get situationOpen => 'Il s’est passé un petit truc à la maison';

  @override
  String get situationClose => 'Merci de me l’avoir raconté';

  @override
  String get journeyAbilities =>
      'Te raconte ses voyages|Trouve parfois des choses venues de loin même sans repas|Raconte des histoires plus longues|Peut rapporter deux choses';

  @override
  String journeyNextAbility(String stage, String ability) {
    return 'Bientôt ($stage) : $ability';
  }

  @override
  String get tasteNames =>
      'les baies|le pain chaud|la soupe de nouilles|le miel|les cornichons|les carottes|les mares tranquilles|les hautes collines|les vieilles bibliothèques|les marchés animés|les forêts profondes|le bord de mer|la pluie fine|la neige fraîche|la brume du matin|le grand vent|le soleil chaud|le tonnerre';

  @override
  String get tasteTitle => 'Goûts et dégoûts';

  @override
  String tasteLikes(String things) {
    return 'Aime : $things';
  }

  @override
  String tasteDislikes(String things) {
    return 'Pas trop fan de : $things';
  }

  @override
  String tasteMore(String name) {
    return 'Tu découvres $name voyage après voyage.';
  }

  @override
  String get petSectionRoom => 'Chambre';

  @override
  String get restTitle => 'Quelques jours de pause';

  @override
  String restBody(String name) {
    return 'Ta série reste telle quelle et $name se repose à la maison.';
  }

  @override
  String restLine(String name) {
    return '$name se repose à la maison. Prends ton temps.';
  }

  @override
  String get restEnd => 'Je suis de retour';

  @override
  String get seasonTitle => 'Décorations de saison';

  @override
  String get seasonBody =>
      'Une petite touche dans le décor, différente chaque mois.';

  @override
  String get seasonLocked => 'Inclus dans Pro.';

  @override
  String voiceSpeaking(String name) {
    return '$name est en train de parler. Touche pour couper';
  }

  @override
  String get voiceInterrupt => 'Couper et parler';

  @override
  String get alarmStopped => 'Le réveil est éteint.';

  @override
  String get blockBreak => 'Suspendre le blocage un moment';

  @override
  String get blockBreakPick => 'Jusqu’à…';

  @override
  String blockBreakOn(String time) {
    return 'Blocage suspendu jusqu’à $time';
  }

  @override
  String get blockBreakEnd => 'Réactiver le blocage';

  @override
  String blockBreakLog(String time) {
    return 'Blocage suspendu : $time';
  }

  @override
  String get blockBreakEndLog => 'Blocage réactivé';

  @override
  String get creditsTitle => 'Crédits du jour';

  @override
  String creditsLeft(int count) {
    return 'Crédits restants aujourd’hui : $count';
  }

  @override
  String get creditsUse => 'Un message du chat utilise 1 à 5 crédits.';

  @override
  String creditsRefill(String time) {
    return 'Ils se rechargent à $time.';
  }

  @override
  String creditsPro(int count) {
    return 'Avec Pro, tu en as $count par jour.';
  }

  @override
  String get quickAddedSpending => 'Ajouté aux dépenses';

  @override
  String get quickAddedTodo => 'Ajouté à tes tâches';

  @override
  String get quickFailed => 'Pas ajouté';

  @override
  String quickFailedBody(String text) {
    return '« $text » n’a pas pu être lu. Ouvre l’app pour vérifier.';
  }

  @override
  String get quickNotYet => 'Pas encore ajouté';

  @override
  String get quickNotYetBody =>
      'Ta ligne est conservée. Ouvre l’app pour l’ajouter.';

  @override
  String get quickResultChannel => 'Résultat de la note rapide';

  @override
  String get emergencyOutTitle => 'Plus de passes d\'urgence aujourd\'hui';

  @override
  String get emergencyOutBody =>
      'Tu en auras de nouveaux à minuit. Si tu as vraiment besoin de tes applis aujourd\'hui, tu peux suspendre le blocage un moment.';

  @override
  String get emergencyHowTo => 'Comment suspendre le blocage';

  @override
  String get emergencyLast => 'C\'est le dernier pour aujourd\'hui.';

  @override
  String breakGuideChoose(String card) {
    return 'Dans « $card », choisis la durée.';
  }

  @override
  String get breakGuideEnds => 'Le blocage revient tout seul à la fin.';

  @override
  String get breakGuideOpen => 'Y aller';

  @override
  String levelBreakWait(String time) {
    return 'Attente avant de suspendre le blocage : $time';
  }

  @override
  String get levelForGentle => 'Un petit rappel, idéal pour débuter';

  @override
  String get levelForBalanced => 'Assez de pause pour la plupart des jours';

  @override
  String get levelForStrict => 'Quand tu ouvres des applis sans y penser';

  @override
  String get levelForLocked =>
      'Pour les examens, les échéances et les vraies coupures';

  @override
  String get breakAskTitle => 'Suspendre le blocage ?';

  @override
  String get breakAskBody =>
      'Respire d\'abord. Le bouton s\'active à la fin du temps ; garde cet écran ouvert.';

  @override
  String get breakAskConfirm => 'Suspendre';

  @override
  String get petTabGarden => 'Jardin';

  @override
  String get petTabCloset => 'Garde-robe';

  @override
  String petAbout(String name) {
    return 'En savoir plus sur $name';
  }

  @override
  String get storyNew => 'Du nouveau au jardin';

  @override
  String storyBlooms(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fleurs ont éclos',
      one: '1 fleur a éclos',
    );
    return '$_temp0';
  }

  @override
  String storyNext(int count, String what) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Encore $count fleurs',
      one: 'Encore 1 fleur',
    );
    return '$_temp0 : $what';
  }

  @override
  String get storyBareTitle => 'Un terrain nu';

  @override
  String storyBareText(String name) {
    return '$name vient d\'arriver. Chaque jour fleuri plante ici une fleur, pour toujours.';
  }

  @override
  String get storyFirstTitle => 'La première fleur';

  @override
  String storyFirstText(String name) {
    return 'Elle est toute seule, et $name la regarde chaque matin.';
  }

  @override
  String get storyButterflyTitle => 'Les papillons arrivent';

  @override
  String storyButterflyText(String name) {
    return 'Ils ont vu les fleurs de loin. $name essaie de les compter.';
  }

  @override
  String get storyFenceTitle => 'Une petite clôture';

  @override
  String storyFenceText(String name) {
    return '$name l\'a construite pour que personne ne marche sur les fleurs.';
  }

  @override
  String get storyLanternTitle => 'Une lanterne au bord du chemin';

  @override
  String storyLanternText(String name) {
    return 'La nuit, le jardin a maintenant sa lumière. $name retrouve toujours la maison.';
  }

  @override
  String get storyTreeTitle => 'L\'arbre en fleurs';

  @override
  String storyTreeText(String name) {
    return 'Ce que $name a planté le premier jour est devenu le plus grand arbre d\'ici. Ce jardin, c\'est toi qui l\'as fait.';
  }

  @override
  String get billWeekly => 'Semaine';

  @override
  String get billMonthly => 'Mois';

  @override
  String get billYearly => 'Année';

  @override
  String get billRepeat => 'Répéter';

  @override
  String billPay(String name) {
    return 'Payer $name';
  }

  @override
  String get billDeleteOne => 'Seulement celui-ci';

  @override
  String get billStop => 'Ne plus répéter';

  @override
  String get billStopHint =>
      'Les prochains paiements et leurs tâches disparaissent aussi';

  @override
  String billStopped(String name) {
    return '$name ne se répète plus';
  }

  @override
  String get muteTitle => 'Couper leurs notifications';

  @override
  String get muteBody =>
      'Socius regarde seulement de quelle appli elle vient, jamais ce qu’elle dit.';

  @override
  String get widgetGuardSpent => 'Passé';

  @override
  String get noticesReadAll => 'Tout marquer comme lu';

  @override
  String headsUpOne(String title, String time) {
    return '« $title », c’est à $time. Je suis là si besoin.';
  }

  @override
  String headsUpTwo(String title, String time) {
    return 'Petit rappel : « $title » à $time. Vous avez encore le temps.';
  }

  @override
  String headsUpThree(String title, String time) {
    return '« $title » à $time. On se prépare ?';
  }

  @override
  String get settingsHeadsUp => 'Un message avant l’heure';

  @override
  String get settingsHeadsUpHint =>
      'Votre compagnon écrit 15 minutes avant une tâche et une heure avant un évènement.';

  @override
  String aiOnNote(String name) {
    return '$name répond grâce à Claude, une IA d’Anthropic. En continuant, tu acceptes que tes messages et photos de tickets y soient envoyés, avec les tâches, dépenses, dates et souvenirs utiles à la réponse. Tu peux désactiver cela dans les réglages.';
  }

  @override
  String aiConsentTitle(String name) {
    return 'Laisser $name lire vos messages ?';
  }

  @override
  String aiConsentBody(String name) {
    return 'Pour répondre, $name utilise Claude, une IA d’Anthropic. Vos messages et photos de tickets y sont envoyés, avec ce qu’il faut pour répondre : tâches, dépenses, calendrier et ce que $name doit retenir. Vous pouvez désactiver cela dans les réglages.';
  }

  @override
  String get aiConsentAllow => 'Autoriser';

  @override
  String get settingsAiUse => 'Réponses par IA';

  @override
  String get settingsAiUseHint =>
      'Les messages que je ne sais pas lire vont à Claude d’Anthropic, avec ce qu’il faut pour répondre. Les lignes avec @, jamais. Sans cela, l’app marche quand même.';

  @override
  String get billOnce => 'Une fois';

  @override
  String billStarts(String date) {
    return 'Début : $date';
  }

  @override
  String billNext(String date) {
    return 'Prochain paiement : $date';
  }

  @override
  String get howBlooms =>
      'Fais quatre bons choix dans la journée et sa plante fleurit. Chaque jour donne une fleur au plus.';

  @override
  String get treatsHowTitle => 'Comment gagner des friandises';

  @override
  String get goodItem => 'Termine une chose de ta liste';

  @override
  String get goodWalk => 'Ressors d’une app en pause';

  @override
  String get goodFocus => 'Termine une session de concentration';

  @override
  String get growToday => 'La plante du jour';

  @override
  String growLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Encore $count bons choix et elle fleurit.',
      one: 'Encore un bon choix et elle fleurit.',
    );
    return '$_temp0';
  }

  @override
  String get growDone =>
      'Elle a fleuri. Demain, une nouvelle graine et une nouvelle fleur.';

  @override
  String get growHow =>
      'Chacun compte pour un cran. Un jour donne une fleur au plus : plus de jours, plus de fleurs.';

  @override
  String get flowerUnknownTitle => 'Une fleur que tu ne connais pas encore';

  @override
  String get flowerUnknownBody =>
      'La graine de chaque jour cache une sorte de fleur. Fais-la fleurir pour découvrir laquelle. Certaines sont plus rares.';

  @override
  String get obPermTitle => 'Ce dont ton compagnon a besoin';

  @override
  String get obPermBody =>
      'Tu pourras changer cela plus tard dans les réglages du téléphone.';

  @override
  String get permNotifyTitle => 'Rappels et alarmes';

  @override
  String get permNotifyBody =>
      'Sans notifications, ton téléphone ne peut rien te rappeler. Tu ne reçois que ce que tu règles toi-même.';

  @override
  String get permNotifyOff =>
      'Les notifications sont désactivées. Tu peux les activer dans les réglages du téléphone.';

  @override
  String get permAllow => 'Autoriser';

  @override
  String get permGranted => 'Autorisé';

  @override
  String get cutbackTitle => 'Un peu moins chaque semaine';

  @override
  String get cutbackIntro =>
      'Choisis où tu veux arriver. L’objectif baisse d’un cran par semaine, et ton compagnon reste attentif ensuite. C’est un plan pour une habitude, pas un traitement médical.';

  @override
  String get cutbackStart => 'Commencer aujourd\'hui';

  @override
  String get cutbackNeedApps =>
      'Choisissez d\'abord les applis que vous voulez moins utiliser.';

  @override
  String get cutbackRule =>
      'Quelques jours difficiles ? L\'objectif attend ou remonte d\'un cran. On ne repart jamais de zéro.';

  @override
  String get cutbackStop => 'Arrêter le plan';

  @override
  String get cutbackStopBody =>
      'Votre progression dans ce plan sera effacée. Les applis restent en pause comme avant.';

  @override
  String get missionToday => 'Mission du jour';

  @override
  String missionWithin(String goal) {
    return 'Au plus $goal sur les applis choisies';
  }

  @override
  String missionLeft(String left) {
    return 'Il reste $left aujourd’hui';
  }

  @override
  String get missionOver =>
      'L’objectif du jour est dépassé. Ça arrive. Demain, une nouvelle mission.';

  @override
  String get missionDone => 'C’est fait pour aujourd’hui';

  @override
  String missionDaysDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count missions accomplies',
      one: '1 mission accomplie',
    );
    return '$_temp0';
  }

  @override
  String get missionHow =>
      'Une mission par jour. Elle devient un peu plus difficile au fil des semaines. Les jours n’ont pas à se suivre.';

  @override
  String get giftNext => 'Prochain cadeau';

  @override
  String giftAfter(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Arrive après $count missions',
      one: 'Arrive après 1 mission',
    );
    return '$_temp0';
  }

  @override
  String get rewardMissionDone => 'Mission accomplie';

  @override
  String cutbackUsual(String time) {
    return 'Ces 7 derniers jours, tu as utilisé ces applis environ $time par jour.';
  }

  @override
  String get cutbackGuess =>
      'Combien de temps utilises-tu ces applis un jour normal, à peu près ?';

  @override
  String get cutbackGuessNote =>
      'Une estimation suffit. Si elle est trop basse, elle est corrigée après trois jours.';

  @override
  String get cutbackTarget => 'Où tu veux arriver';

  @override
  String cutbackPerDay(String time) {
    return '$time par jour';
  }

  @override
  String cutbackWeeks(int count, String goal) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Objectif du jour : $goal. Environ $count semaines pour y arriver.',
      one: 'Objectif du jour : $goal. Environ 1 semaine pour y arriver.',
    );
    return '$_temp0';
  }

  @override
  String cutbackFromTo(String from, String to) {
    return 'De $from à $to par jour';
  }

  @override
  String cutbackWeek(int week) {
    return 'Semaine $week';
  }

  @override
  String get cutbackThen =>
      'Ensuite tu t’y tiens. Si ça remonte, l’objectif recule d’un cran puis redescend avec toi.';

  @override
  String get cutbackDown =>
      'La semaine dernière s’est bien passée : l’objectif baisse d’un cran.';

  @override
  String get cutbackStay =>
      'La semaine dernière était mitigée : l’objectif ne bouge pas.';

  @override
  String get cutbackUp =>
      'La semaine dernière était difficile : l’objectif recule d’un cran. Rien n’est perdu.';

  @override
  String get cutbackThere => 'Tu y es. Maintenant, il s’agit de tenir.';

  @override
  String cutbackKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tenu depuis $count semaines. Ton compagnon continue avec toi.',
      one: 'Tenu depuis 1 semaine. Ton compagnon continue avec toi.',
    );
    return '$_temp0';
  }

  @override
  String get cutbackChange => 'Changer l’objectif';

  @override
  String get cutbackRough =>
      'L’iPhone n’indique qu’à peu près la durée d’utilisation : les minutes sont approximatives.';

  @override
  String get commandSpendExample => '3 € café';

  @override
  String get commandTodoExample => 'appeler maman demain 9h';

  @override
  String get commandHabitExample => 'lire tous les jours à 21h';

  @override
  String get commandEventExample => 'anniversaire de maman 12 mai';

  @override
  String get commandNoteExample => 'idée cadeau : écharpe bleue';

  @override
  String get chatHelpIntro =>
      'Commence par un signe et je le note tout de suite, sans IA :';

  @override
  String chatHelpOwn(String words) {
    return '$words marchent aussi.';
  }

  @override
  String chatNeedAmount(String example) {
    return 'C’était combien ? Comme ceci : $example';
  }

  @override
  String chatNeedDay(String example) {
    return 'C’est quel jour ? Comme ceci : $example';
  }

  @override
  String chatNeedWords(String example) {
    return 'Écris-le après le signe : $example';
  }

  @override
  String chatUnread(String text) {
    return 'Je n’ai pas compris « $text ».';
  }

  @override
  String get quickAddedNote => 'Ajouté à tes notes';

  @override
  String get quickEveryDay => 'chaque jour';

  @override
  String get chatHintSigns => 'Café 3 €, ou tape @';

  @override
  String get chatSigns => 'Ce que je peux noter';
}
