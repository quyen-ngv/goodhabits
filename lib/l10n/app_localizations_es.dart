// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Companion';

  @override
  String get todaySectionTitle => 'Hoy';

  @override
  String todayProgress(int done, int total) {
    return '$done de $total hechos';
  }

  @override
  String get emptyTodayTitle => 'Aún no hay nada planeado';

  @override
  String get emptyTodayBody =>
      'Añade una cosa pequeña que prefieras hacer en lugar de deslizar.';

  @override
  String get addItem => 'Añadir';

  @override
  String get addItemHint => '¿Qué quieres hacer?';

  @override
  String get kindTodo => 'Tarea';

  @override
  String get kindHabit => 'Hábito';

  @override
  String get habitRepeatsDaily => 'Cada día';

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días seguidos',
      one: '1 día seguido',
    );
    return '$_temp0';
  }

  @override
  String get delete => 'Eliminar';

  @override
  String get itemDeleted => 'Eliminado';

  @override
  String get loadError => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get retry => 'Reintentar';

  @override
  String get moodSleepy => '¿Planeamos algo pequeño para hoy?';

  @override
  String get moodWaiting => 'Estoy aquí. ¿Cuál primero?';

  @override
  String get moodHappy => 'Bien. Vas avanzando.';

  @override
  String get moodProud => 'Todo hecho. Hoy estuviste presente.';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get language => 'Idioma';

  @override
  String get languageSystem => 'Idioma del sistema';

  @override
  String get settingsApps => 'Apps que quieres reducir';

  @override
  String get settingsCompanionName => 'Nombre de tu compañero';

  @override
  String get save => 'Guardar';

  @override
  String get next => 'Siguiente';

  @override
  String get notNow => 'Ahora no';

  @override
  String get getStarted => 'Empezar';

  @override
  String get notesTitle => 'Notas';

  @override
  String get notesHint => 'Escribe una nota rápida…';

  @override
  String get notesEmptyTitle => 'Aún no hay notas';

  @override
  String get notesEmptyBody =>
      'Apunta una idea para que deje de dar vueltas en tu cabeza.';

  @override
  String get summaryTitle => 'Tu día';

  @override
  String get summaryDoneLabel => 'Hechos hoy';

  @override
  String get summaryResistedLabel => 'Veces que evitaste deslizar';

  @override
  String get summaryContinuedLabel => 'Veces que deslizaste igualmente';

  @override
  String get summaryClosing => 'Hoy estuviste presente. Eso cuenta.';

  @override
  String get reminderAdd => 'Añadir un recordatorio';

  @override
  String reminderAt(String time) {
    return 'Recordatorio a las $time';
  }

  @override
  String get reminderRemove => 'Quitar recordatorio';

  @override
  String get reminderBody => '¿Lo hacemos ahora?';

  @override
  String get reminderChannelName => 'Recordatorios';

  @override
  String get onboardingWelcomeTitle => 'Conoce a tu compañero';

  @override
  String get onboardingWelcomeBody =>
      'Te acompaña mientras deslizas menos y haces más de lo que te importa.';

  @override
  String get onboardingNameLabel => 'Ponle un nombre';

  @override
  String get appsTitle => '¿Qué apps quieres usar menos?';

  @override
  String get appsBody => 'Tu compañero intervendrá cuando las abras.';

  @override
  String get appsNoneInstalled =>
      'Ninguna de las apps compatibles está instalada en este teléfono.';

  @override
  String get blockerUnsupported =>
      'Intervenir delante de las apps aún no está disponible en este dispositivo.';

  @override
  String get permissionTitle => 'Deja que tu compañero intervenga';

  @override
  String get permissionBody =>
      'Para notar cuándo abres esas apps, Companion necesita el permiso de accesibilidad. Solo ve qué app está abierta, nunca lo que hay en tu pantalla, y nada sale de tu teléfono.';

  @override
  String get permissionSteps =>
      'En los ajustes que se abren, busca Companion entre las apps instaladas y actívalo.';

  @override
  String get permissionOpenSettings => 'Abrir ajustes';

  @override
  String get permissionGranted => 'El permiso está activado';

  @override
  String get permissionMissing =>
      'El permiso está desactivado, así que tu compañero aún no puede intervenir.';

  @override
  String interceptTitle(String app) {
    return 'Antes de abrir $app…';
  }

  @override
  String get interceptSuggest => '¿Qué tal una de estas en su lugar?';

  @override
  String get interceptNoSuggestions =>
      'Respira un momento. ¿De verdad quieres deslizar ahora?';

  @override
  String get interceptLeave => 'Lo dejo';

  @override
  String interceptContinue(String app, int minutes) {
    return 'Abrir $app durante $minutes min';
  }

  @override
  String interceptWait(int seconds) {
    return 'Espera $seconds s';
  }

  @override
  String get gardenTitle => 'Tu jardín';

  @override
  String gardenBloomDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días en flor',
      one: '1 día en flor',
      zero: 'Aún sin flores',
    );
    return '$_temp0';
  }

  @override
  String get gardenRule =>
      'Cada cosa que terminas, y cada vez que decides no deslizar, hace crecer un poco la planta de hoy. Con cuatro pasos, florece.';

  @override
  String get interceptPlantHint =>
      'Déjalo ahora y la planta de hoy crece un poco.';

  @override
  String get flowerDaisy => 'Margarita';

  @override
  String get flowerCosmos => 'Cosmos';

  @override
  String get flowerTulip => 'Tulipán';

  @override
  String get flowerForgetMeNot => 'Nomeolvides';

  @override
  String get flowerSunflower => 'Girasol';

  @override
  String get flowerMoonflower => 'Flor de luna';

  @override
  String get seedMystery => 'Semilla misteriosa';

  @override
  String seedStepsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltan $count pasos para que florezca',
      one: 'Falta 1 paso para que florezca',
    );
    return '$_temp0';
  }

  @override
  String get seedBloomed => 'En flor hoy';

  @override
  String get seedNew => 'Nueva en tu colección';

  @override
  String get summaryStreakLabel => 'Días seguidos con una planta creciendo';

  @override
  String get collectionTitle => 'Colección';

  @override
  String collectionCount(int found, int total) {
    return '$found de $total';
  }

  @override
  String get collectionHint =>
      'Cada día esconde una semilla. Deja que florezca para descubrirla.';

  @override
  String get greetingMorning => 'Buenos días';

  @override
  String get greetingDay => 'Buenas tardes';

  @override
  String get greetingEvening => 'Buenas noches';

  @override
  String get sectionHabits => 'Hábitos diarios';

  @override
  String get sectionTodos => 'Tareas';

  @override
  String get composerHint => 'Añade una tarea o un hábito…';

  @override
  String get editItem => 'Editar';

  @override
  String get saveItem => 'Guardar';

  @override
  String get iconLabel => 'Icono';

  @override
  String get ideasLabel => 'Ideas rápidas';

  @override
  String get presetWater => 'Beber agua';

  @override
  String get presetRead => 'Leer 10 minutos';

  @override
  String get presetWalk => 'Salir a caminar';

  @override
  String get presetCalm => 'Respirar 5 minutos';

  @override
  String get presetSleep => 'En la cama a las 23';

  @override
  String get presetPhone => '30 minutos sin el móvil';

  @override
  String get listHint => 'Toca para marcar. Mantén y arrastra para ordenar.';
}
