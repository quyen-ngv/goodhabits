// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Companion';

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
  String get summaryDoneLabel => 'Terminés aujourd\'hui';

  @override
  String get summaryResistedLabel => 'Fois où tu as renoncé à scroller';

  @override
  String get summaryContinuedLabel => 'Fois où tu as scrollé quand même';

  @override
  String get summaryClosing => 'Tu as été là aujourd\'hui. Ça compte.';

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
      'Pour remarquer quand tu ouvres ces applications, Companion a besoin de l\'autorisation d\'accessibilité. Il voit seulement quelle application est ouverte, jamais le contenu de ton écran, et rien ne quitte ton téléphone.';

  @override
  String get permissionSteps =>
      'Dans les réglages qui s\'ouvrent, trouve Companion parmi les applications installées et active-le.';

  @override
  String get permissionOpenSettings => 'Ouvrir les réglages';

  @override
  String get permissionGranted => 'L\'autorisation est activée';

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
  String get gardenRule =>
      'Chaque chose terminée, et chaque fois que tu renonces à scroller, fait grandir la plante du jour d\'un cran. Au bout de quatre, elle fleurit.';

  @override
  String get interceptPlantHint =>
      'Laisse tomber maintenant et la plante du jour grandit d\'un cran.';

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
  String get seedMystery => 'Graine mystère';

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
  String get seedNew => 'Nouvelle dans ta collection';

  @override
  String get summaryStreakLabel => 'Jours de suite avec une plante qui pousse';

  @override
  String get collectionTitle => 'Collection';

  @override
  String collectionCount(int found, int total) {
    return '$found sur $total';
  }

  @override
  String get collectionHint =>
      'Chaque jour cache une graine. Laisse-la fleurir pour la découvrir.';

  @override
  String get greetingMorning => 'Bonjour';

  @override
  String get greetingDay => 'Bon après-midi';

  @override
  String get greetingEvening => 'Bonsoir';

  @override
  String get sectionHabits => 'Habitudes du jour';

  @override
  String get sectionTodos => 'À faire';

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
  String get listHint =>
      'Touche pour cocher. Maintiens et fais glisser pour réordonner.';
}
