// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Socius';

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
  String get summaryResistedLabel => 'Veces que evitaste deslizar';

  @override
  String get summaryContinuedLabel => 'Veces que deslizaste igualmente';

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
      'Para notar cuándo abres esas apps, Socius necesita dos permisos: acceso al uso, para saber qué app se abrió, y mostrar sobre otras apps, para la pantalla de pausa. Nunca lee lo que hay en tu pantalla y nada sale de tu teléfono.';

  @override
  String get permissionSteps =>
      'Toca el botón, busca Socius y actívalo. Vuelve y toca una vez más para el segundo permiso.';

  @override
  String get permissionOpenSettings => 'Abrir ajustes';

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
  String get collectionTitle => 'Colección';

  @override
  String collectionCount(int found, int total) {
    return '$found de $total';
  }

  @override
  String get greetingMorning => 'Buenos días';

  @override
  String get greetingDay => 'Buenas tardes';

  @override
  String get greetingEvening => 'Buenas noches';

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
  String get appsChoose => 'Elegir apps';

  @override
  String appsChosenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count apps o grupos elegidos',
      one: '1 app o grupo elegido',
      zero: 'Aún no has elegido nada',
    );
    return '$_temp0';
  }

  @override
  String get appsSystemPickerBody =>
      'Tu iPhone pedirá acceso a Tiempo de uso y luego mostrará su propia lista. Socius solo sabe cuántas eliges, nunca cuáles.';

  @override
  String get screenTimeDenied =>
      'El acceso a Tiempo de uso está desactivado, así que tu compañero aún no puede intervenir. Toca Elegir apps otra vez para permitirlo.';

  @override
  String get interceptTitleGeneric => 'Antes de deslizar…';

  @override
  String interceptPassGranted(int minutes) {
    return 'Abierta durante $minutes min. Vuelve a ella cuando quieras.';
  }

  @override
  String get shieldSeeList => 'Ver mi lista';

  @override
  String get shieldOpenAnyway => 'Abrir igualmente';

  @override
  String shieldWaitHint(String seconds, String minutes) {
    return 'Respira un momento. Toca otra vez en $seconds s para abrirla durante $minutes min.';
  }

  @override
  String get shieldNudgeTitle => 'Tu lista te espera';

  @override
  String get shieldNudgeBody => 'Bien hecho. Toca para elegir algo de hoy.';

  @override
  String chatOpen(String name) {
    return 'Chatear con $name';
  }

  @override
  String get chatBack => 'Volver a hoy';

  @override
  String get chatSend => 'Enviar';

  @override
  String get chatClear => 'Borrar chat';

  @override
  String chatEmptyTitle(String name) {
    return 'Hola, soy $name';
  }

  @override
  String get chatEmptyBody => 'Dime qué anoto. Toca una para empezar:';

  @override
  String get chatStarterPlan => 'Planifica mi día';

  @override
  String get chatStarterUrge => 'Tengo ganas de hacer scroll';

  @override
  String get chatStarterCheer => '¿Cómo voy?';

  @override
  String chatThinking(String name) {
    return '$name está pensando';
  }

  @override
  String get chatErrorNetwork =>
      'No he podido responder. Revisa la conexión e inténtalo de nuevo.';

  @override
  String get chatErrorKey =>
      'El servidor de IA lo rechazó. Revisa la dirección del servidor en Ajustes.';

  @override
  String get chatOfflineReply =>
      'Eso no lo entendí. Escribe @ para ver lo que puedo anotar, o ponlo en tu lista:';

  @override
  String get chatOfferAdd => 'Añadir como tarea';

  @override
  String chatActionAdded(String title) {
    return 'Añadido: $title';
  }

  @override
  String chatActionDone(String title) {
    return 'Hecho: $title';
  }

  @override
  String chatActionNote(String title) {
    return 'Nota guardada: $title';
  }

  @override
  String get chatPlanEmpty =>
      'Tu lista está vacía. Dime algo pequeño que prefieras hacer en vez de hacer scroll y lo añado.';

  @override
  String get chatPlanIntro => 'Esto sigue pendiente hoy:';

  @override
  String chatPlanFirst(String title) {
    return 'Empieza por «$title». Solo los dos primeros minutos.';
  }

  @override
  String get chatUrgeIntro =>
      'Esas ganas pasan en unos minutos. Suelta el aire despacio, una vez.';

  @override
  String chatUrgeTask(String title) {
    return 'Y dale dos minutos a «$title» en su lugar.';
  }

  @override
  String chatCheerLevel(int level, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'con una racha de $days días',
      one: 'con una racha de 1 día',
      zero: 'y hoy puede empezar una racha nueva',
    );
    return 'Estás en el nivel $level, $_temp0.';
  }

  @override
  String levelShort(int level) {
    return 'Nv $level';
  }

  @override
  String get levelRankSeed => 'Semilla';

  @override
  String get levelRankSprout => 'Brote';

  @override
  String get levelRankBud => 'Capullo';

  @override
  String get levelRankGardener => 'Jardinero';

  @override
  String get levelRankKeeper => 'Guardabosques';

  @override
  String xpGain(int xp) {
    return '+$xp XP';
  }

  @override
  String levelUp(int level) {
    return '¡Nivel $level!';
  }

  @override
  String get settingsAiTitle => 'Compañero con IA';

  @override
  String get settingsAiHelp =>
      'Tus datos se quedan en este dispositivo. Para responder, tus mensajes y lo que el compañero necesita saber van a este servidor.';

  @override
  String petOpen(String name) {
    return 'La casa de $name';
  }

  @override
  String get petFeed => 'Dar de comer';

  @override
  String petTreats(int count) {
    return 'Premios: $count';
  }

  @override
  String get petSectionCharacter => 'Personaje';

  @override
  String get petSectionOutfit => 'Atuendo';

  @override
  String get petSectionHome => 'Casa';

  @override
  String get petNone => 'Nada';

  @override
  String get petKindPebble => 'Piedrita';

  @override
  String get petKindCat => 'Gato';

  @override
  String get petKindBunny => 'Conejo';

  @override
  String get petKindBear => 'Oso';

  @override
  String get petKindChick => 'Pollito';

  @override
  String get accScarf => 'Bufanda';

  @override
  String get accBowTie => 'Pajarita';

  @override
  String get accGlasses => 'Gafas';

  @override
  String get accRibbon => 'Lazo';

  @override
  String get accCrown => 'Corona';

  @override
  String get accPartyHat => 'Gorro de fiesta';

  @override
  String get homeTent => 'Tienda';

  @override
  String get homeMushroom => 'Casa seta';

  @override
  String get homeCabin => 'Cabaña';

  @override
  String missionItemsDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Termina $count cosas',
      one: 'Termina una cosa',
    );
    return '$_temp0';
  }

  @override
  String rewardTreats(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count premios',
      one: '1 premio',
    );
    return '$_temp0';
  }

  @override
  String interceptAttempt(int count) {
    return 'Intento $count de hoy';
  }

  @override
  String interceptLate(String name) {
    return 'Es tarde. $name se va a dormir, y tú también podrías.';
  }

  @override
  String get breatheIn => 'Inspira';

  @override
  String get breatheOut => 'Espira';

  @override
  String petSleeping(String name) {
    return '$name está durmiendo. Hasta mañana.';
  }

  @override
  String get appsSearch => 'Buscar apps';

  @override
  String get appsSectionTempting => 'Donde se va el tiempo';

  @override
  String get appsSectionAll => 'Las demás apps';

  @override
  String appsGuarding(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vigilando $count apps',
      one: 'Vigilando 1 app',
    );
    return '$_temp0';
  }

  @override
  String get appsNoMatch => 'Ninguna app con ese nombre.';

  @override
  String widgetOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quedan $count cosas',
      one: 'Queda 1 cosa',
    );
    return '$_temp0';
  }

  @override
  String get widgetAllDone => 'Todo hecho por hoy';

  @override
  String get widgetEmpty => 'Aún no hay nada planeado';

  @override
  String get widgetAddHint => 'Toca para añadir una cosa pequeña.';

  @override
  String get widgetRest => 'Hora de descansar. El móvil puede esperar.';

  @override
  String widgetWalked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hoy lo dejaste pasar $count veces',
      one: 'Hoy lo dejaste pasar 1 vez',
    );
    return '$_temp0';
  }

  @override
  String passTitle(String name) {
    return '$name lleva la cuenta del tiempo';
  }

  @override
  String passBody(String name) {
    return 'Cuando se acabe el tiempo, $name vuelve.';
  }

  @override
  String get passChannel => 'Cuenta atrás al abrir igualmente';

  @override
  String get petKindPuppy => 'Perrito';

  @override
  String get petKindFox => 'Zorro';

  @override
  String get petKindPenguin => 'Pingüino';

  @override
  String get petKindAxolotl => 'Ajolote';

  @override
  String get petKindCloud => 'Nube';

  @override
  String get petKindGhost => 'Fantasma';

  @override
  String get petKindDrop => 'Gota';

  @override
  String get obEggTitle => 'Elige un huevo';

  @override
  String get obEggBody =>
      'De cada uno sale un amigo distinto. Puedes cambiarlo cuando quieras.';

  @override
  String get obEggCta => 'Incubarlo';

  @override
  String get obHatchTap => 'Toca el huevo';

  @override
  String obHatched(String kind) {
    return '¡Ha nacido $kind!';
  }

  @override
  String get obFocusAsk => '¿Para qué te gustaría tener más tiempo?';

  @override
  String get obFocusBody => 'Elige todas las que quieras.';

  @override
  String get obAreaSleep => 'Dormir bien';

  @override
  String get obAreaMove => 'Mover el cuerpo';

  @override
  String get obAreaLearn => 'Leer y aprender';

  @override
  String get obAreaFocus => 'Trabajar con foco';

  @override
  String get obAreaPeople => 'La gente que quiero';

  @override
  String get obAreaRest => 'Descanso y calma';

  @override
  String get obPlanTitle => 'Un pequeño plan para empezar';

  @override
  String get obPlanBody =>
      'Pequeño a propósito. Desmarca lo que no quieras; puedes cambiarlo cuando quieras.';

  @override
  String get obHabitWater => 'Beber un vaso de agua';

  @override
  String get obHabitSleep => 'Guardar el móvil antes de dormir';

  @override
  String get obHabitMove => 'Caminar 10 minutos';

  @override
  String get obHabitLearn => 'Leer 10 páginas';

  @override
  String get obHabitFocus => '25 minutos de trabajo con foco';

  @override
  String get obHabitPeople => 'Escribir a alguien que quiero';

  @override
  String get obHabitRest => 'Respirar despacio un minuto';

  @override
  String obReadyTitle(String name) {
    return '$name está listo';
  }

  @override
  String obReadyBody(String name) {
    return '$name nunca te enviará notificaciones para que vuelvas. Solo aparece cuando abres las apps que elegiste.';
  }

  @override
  String get settingsTheme => 'Apariencia';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get settingsCompanion => 'Compañero';

  @override
  String get settingsChangeLook => 'Personaje, ropa y casa';

  @override
  String get settingsAiServer => 'Dirección del servidor';

  @override
  String memoriesTitle(String name) {
    return 'Lo que $name recuerda';
  }

  @override
  String get memoriesEmpty =>
      'Nada todavía. Lo que cuentes en el chat aparecerá aquí y podrás borrarlo.';

  @override
  String chatActionExpense(String title) {
    return 'Gasto anotado: $title';
  }

  @override
  String chatActionUpdated(String title) {
    return 'Cambiado: $title';
  }

  @override
  String chatActionDeleted(String title) {
    return 'Eliminado: $title';
  }

  @override
  String chatActionRemembered(String title) {
    return 'Recordado: $title';
  }

  @override
  String chatActionForgot(String title) {
    return 'Olvidado: $title';
  }

  @override
  String get spendingTitle => 'Gastos';

  @override
  String get spendingToday => 'Gastado hoy';

  @override
  String get spendingHint => 'café 4,50';

  @override
  String get spendingAdd => 'Anotar gasto';

  @override
  String get spendingNeedAmount => 'Escribe qué fue y cuánto';

  @override
  String get spendingEmptyTitle => 'Nada anotado este mes';

  @override
  String get spendingEmptyBody =>
      'Escribe en una línea qué compraste y cuánto.';

  @override
  String get catFood => 'Comida';

  @override
  String get catTransport => 'Transporte';

  @override
  String get catShopping => 'Compras';

  @override
  String get catBills => 'Facturas';

  @override
  String get catFun => 'Ocio';

  @override
  String get catHealth => 'Salud';

  @override
  String get catOther => 'Otros';

  @override
  String get walletTitle => 'Cartera';

  @override
  String get walletEmptyTitle => 'Tu cartera está vacía';

  @override
  String get walletEmptyBody =>
      'Guarda aquí fotos de tu DNI, entradas o notas en papel y encuéntralas por nombre.';

  @override
  String get walletCamera => 'Hacer foto';

  @override
  String get walletGallery => 'Elegir foto';

  @override
  String get walletNameLabel => 'Ponle nombre';

  @override
  String get walletNameHint => 'DNI, anverso';

  @override
  String get walletSearch => 'Buscar por nombre';

  @override
  String get walletDeleteQuestion =>
      '¿Borrar esta foto de la cartera? No se puede recuperar.';

  @override
  String get walletPrivate =>
      'Las fotos se quedan en esta app en este móvil. Nunca se envían a la IA.';

  @override
  String get sectionToday => 'Hoy';

  @override
  String get tagTodo => 'Tarea';

  @override
  String get voiceStart => 'Hablar';

  @override
  String get voiceListening => 'Escuchando…';

  @override
  String get voiceTapToSpeak => 'Toca el micrófono para hablar';

  @override
  String get voiceAutoSend => 'Se envía solo cuando dejas de hablar';

  @override
  String get voiceStop => 'Dejar de escuchar';

  @override
  String get voiceUnavailable =>
      'La entrada de voz no está disponible. Revisa el permiso del micrófono.';

  @override
  String get settingsCurrency => 'Moneda';

  @override
  String get settingsCalendar => 'Calendario';

  @override
  String get settingsLunar => 'Mostrar la fecha lunar';

  @override
  String lunarDate(int day, String month) {
    return '$day/$month lunar';
  }

  @override
  String lunarLeapMonth(int month) {
    return '$month (bis.)';
  }

  @override
  String get expensePhotoAdd => 'Añadir foto';

  @override
  String get expensePhotoRemove => 'Quitar foto';

  @override
  String get expenseScan => 'Escanear recibo';

  @override
  String get expenseScanning => 'Leyendo el recibo…';

  @override
  String get expenseScanFailed => 'No se pudo leer el total. Escríbelo a mano.';

  @override
  String get expenseScanNoServer =>
      'Escanear necesita la IA. Conéctala en Ajustes.';

  @override
  String get expenseScanError =>
      'No se pudo contactar con la IA. La foto sigue adjunta.';

  @override
  String get spendingDayEmpty => 'sin gastos';

  @override
  String get composerShortcuts => 'Atajos';

  @override
  String get chatNewDay => 'Hoy · cada día empieza un chat nuevo';

  @override
  String get voiceNoSpeech => 'No se oyó nada. Inténtalo de nuevo.';

  @override
  String get voiceNoPermission =>
      'El micrófono no está permitido. Actívalo en los ajustes del teléfono.';

  @override
  String get voiceLanguage =>
      'Este teléfono aún no reconoce voz en este idioma.';

  @override
  String get voiceNetwork => 'El reconocimiento de voz necesita red.';

  @override
  String get walletCardLocal => 'Solo en este teléfono';

  @override
  String get settingsScene => 'Paisaje';

  @override
  String get sceneAuto => 'Automático';

  @override
  String get sceneHills => 'Colinas verdes';

  @override
  String get sceneRice => 'Arrozales';

  @override
  String get sceneBeach => 'Playa';

  @override
  String get sceneMountains => 'Montañas';

  @override
  String get sceneCity => 'Ciudad';

  @override
  String walletCardKeeper(String name) {
    return 'Guardado por $name';
  }

  @override
  String walletCardCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fotos',
      one: '1 foto',
      zero: 'Sin fotos',
    );
    return '$_temp0';
  }

  @override
  String get summaryMinutesLabel => 'minutos abiertos';

  @override
  String get alarmChip => 'Alarma';

  @override
  String get alarmBody => 'Suena hasta que hagas lo que elijas abajo.';

  @override
  String get alarmChannelName => 'Alarmas';

  @override
  String get alarmDone => 'Ya estás despierto. ¡Bien hecho!';

  @override
  String get alarmContinue => 'Empezar el día';

  @override
  String get alarmWrong => 'Ese no. Prueba otra vez.';

  @override
  String get repeatEveryDay => 'Cada día';

  @override
  String get repeatRestDays => 'Toca una fecha para descansar';

  @override
  String get focusTitle => 'Concentración';

  @override
  String get focusStart => 'Empezar';

  @override
  String get focusStop => 'Parar';

  @override
  String get focusStopQuestion => '¿Parar esta sesión?';

  @override
  String get focusAgain => 'Otra más';

  @override
  String get focusLeftTitle => 'La sesión terminó antes';

  @override
  String get focusPrinciple =>
      'Salir a otra app más de 15 segundos termina la sesión. Bloquear el teléfono no pasa nada. Las apps en pausa quedan cerradas hasta el final.';

  @override
  String interceptWaitClock(String time) {
    return 'Espera $time';
  }

  @override
  String interceptMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String alarmHint(int count) {
    return '$count respuestas correctas paran la alarma';
  }

  @override
  String repeatRestCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días libres',
      one: '1 día libre',
    );
    return '$_temp0';
  }

  @override
  String focusMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String focusDoneTitle(int minutes) {
    return '$minutes minutos de concentración, hecho';
  }

  @override
  String focusToday(int sessions, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      sessions,
      locale: localeName,
      other: '$sessions sesiones',
      one: '1 sesión',
    );
    return 'Hoy: $_temp0 · $minutes min';
  }

  @override
  String get awakeTitle => '¿Ya te levantaste?';

  @override
  String get awakeBody =>
      'Toca para decir que sí. Si no, la alarma suena otra vez en 2 minutos.';

  @override
  String get awakeAction => 'Ya estoy de pie';

  @override
  String get alarmTest => 'Probar';

  @override
  String get alarmTestBanner => 'Solo es una prueba · no suena nada';

  @override
  String get alarmEmergency => 'Emergencia: mantén 5 segundos';

  @override
  String get alarmAskLater =>
      'En 5 minutos te pregunto si de verdad estás de pie.';

  @override
  String get settingsLimits => 'Límites y alarmas';

  @override
  String get settingsOpenLimit =>
      'Veces al día que se pueden abrir las apps en pausa';

  @override
  String get settingsOpenLimitOff => 'Sin límite';

  @override
  String get settingsAskAwake => 'Preguntar de nuevo tras la alarma';

  @override
  String get settingsAskAwakeHint =>
      'A los 5 minutos: «¿Ya te levantaste?» Sin respuesta, la alarma suena una vez más.';

  @override
  String interceptTimeUp(int minutes) {
    return 'Tus $minutes minutos terminaron';
  }

  @override
  String interceptLimitReached(int count) {
    return 'Abierto $count veces hoy, tu límite. Hasta mañana.';
  }

  @override
  String get interceptFocusing => 'En una sesión de concentración';

  @override
  String get interceptFocusTitle => 'Esta app se abre cuando termine tu sesión';

  @override
  String get interceptBackToFocus => 'Volver a concentrarme';

  @override
  String get calendarTitle => 'Calendario';

  @override
  String get calendarAdd => 'Añadir un día para recordar';

  @override
  String get calendarUpcoming => 'Próximamente';

  @override
  String get calendarNothing =>
      'Aún no hay nada. Toca + para añadir un día para recordar.';

  @override
  String get calendarNoJournal => 'No se anotó nada este día.';

  @override
  String calendarSpent(String amount) {
    return 'Gastado: $amount';
  }

  @override
  String calendarFocus(int minutes) {
    return '$minutes min de concentración';
  }

  @override
  String get eventTitleHint => '¿Qué es? Un aniversario, un cumpleaños…';

  @override
  String get eventSolar => 'Solar';

  @override
  String get eventLunar => 'Lunar';

  @override
  String get eventDay => 'Día';

  @override
  String get eventMonth => 'Mes';

  @override
  String get eventYearly => 'Cada año';

  @override
  String get eventRemind => 'Recordarme';

  @override
  String get eventRemindOnDay => 'El mismo día';

  @override
  String eventRemindDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days días antes',
      one: '1 día antes',
    );
    return '$_temp0';
  }

  @override
  String get eventTime => 'Hora';

  @override
  String get eventToday => 'Hoy';

  @override
  String get eventTomorrow => 'Mañana';

  @override
  String eventInDays(int days) {
    return 'en $days días';
  }

  @override
  String chatActionEvent(String label) {
    return 'En el calendario: $label';
  }

  @override
  String interceptEmergency(int left) {
    String _temp0 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other: 'Emergencia · quedan $left hoy',
      one: 'Emergencia · queda 1 hoy',
    );
    return '$_temp0';
  }

  @override
  String get interceptEmergencyTitle => '¿Usar un pase de emergencia?';

  @override
  String interceptEmergencyBody(int minutes, int left) {
    return 'Pases de emergencia que quedan hoy: $left. Se abre al instante durante $minutes minutos.';
  }

  @override
  String get interceptEmergencyConfirm => 'Abrir ahora';

  @override
  String interceptOpenShort(int minutes) {
    return 'Abrir $minutes min';
  }

  @override
  String get interceptEmergencyAdvice =>
      '¿De verdad es urgente? Casi todo puede esperar cinco minutos.|Cada atajo hace más fácil el siguiente. Que no se vuelva costumbre.|Pusiste esta pausa por algo. No la saltes si no hace falta.|Tu yo de mañana preferiría que esperaras.|Esta puerta es para emergencias de verdad, no para el aburrimiento.|Prueba a esperar: es más corto de lo que parece.';

  @override
  String get settingsStrictness => 'Nivel de exigencia';

  @override
  String settingsStrictnessHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count pases de emergencia al día abren una app en pausa al instante.',
      one: '1 pase de emergencia al día abre una app en pausa al instante.',
      zero: 'Sin pase de emergencia: cada apertura espera.',
    );
    return '$_temp0';
  }

  @override
  String get strictnessGentle => 'Suave';

  @override
  String get strictnessBalanced => 'Equilibrado';

  @override
  String get strictnessStrict => 'Estricto';

  @override
  String get strictnessLocked => 'Bloqueado';

  @override
  String get undo => 'Deshacer';

  @override
  String deleteQuestion(String title) {
    return '¿Eliminar «$title»?';
  }

  @override
  String eventDeleted(String title) {
    return '«$title» eliminado';
  }

  @override
  String get calendarAddToDay => 'Añadir a este día';

  @override
  String get calendarHoldHint => 'Mantén pulsado un día para añadirle algo';

  @override
  String get eventTitleLabel => 'Nombre';

  @override
  String get eventYear => 'Año';

  @override
  String get eventAllDay => 'Todo el día';

  @override
  String get eventOtherTime => 'Otra';

  @override
  String get eventPassed => 'Ese día ya pasó';

  @override
  String get eventPresetMemorial => 'Conmemoración';

  @override
  String get eventPresetBirthday => 'Cumpleaños';

  @override
  String get eventPresetAnniversary => 'Aniversario';

  @override
  String get eventPresetAppointment => 'Cita';

  @override
  String get walletScreenTitle => 'Cartera';

  @override
  String get walletMoneyTab => 'Dinero';

  @override
  String get walletPapersTab => 'Documentos';

  @override
  String get chatMenu => 'Menú del chat';

  @override
  String get chatHistory => 'Chats anteriores';

  @override
  String get chatHistoryEmpty =>
      'Aún no hay chats anteriores. Desde mañana, el chat de cada día se guarda aquí.';

  @override
  String get chatSettings => 'Ajustes';

  @override
  String get walletEditPhoto => 'Recortar y girar';

  @override
  String get chatThinkingWords =>
      'Pensando|Cavilando|Cocinando|Meditando|Preparando|Removiendo|Dándole vueltas|Buscando|A fuego lento|Atando cabos';

  @override
  String get walletLocked => 'Los documentos están bloqueados';

  @override
  String get walletUnlock => 'Desbloquear';

  @override
  String get walletUnlockTitle => 'Desbloquea tus documentos';

  @override
  String get voiceMute => 'Dejar de leer en voz alta';

  @override
  String get voiceUnmute => 'Leer respuestas en voz alta';

  @override
  String get tourDay => 'Tu día';

  @override
  String get tourDayBody => 'Tareas y pequeños hábitos en una sola lista.';

  @override
  String get tourScroll => 'Menos scroll';

  @override
  String get tourScrollBody =>
      'Una pausa antes de las apps que se comen tu tiempo.';

  @override
  String get tourMoney => 'Dinero y fechas';

  @override
  String get tourMoneyBody =>
      'Anota lo que gastas. No olvides ningún día importante.';

  @override
  String get tourChat => 'Basta una línea';

  @override
  String get tourChatBody =>
      'Escribe o di «café 3 €» o «llamar a mamá 9:00» y queda en su sitio.';

  @override
  String obTrialTitle(int days) {
    return '$days días, todo abierto';
  }

  @override
  String get obTrialBody => 'Sin tarjeta. No se cobra nada por sí solo.';

  @override
  String obTrialCta(int days) {
    return 'Empezar mis $days días gratis';
  }

  @override
  String obTrialThen(String price) {
    return 'Después desde $price al mes. Ver planes';
  }

  @override
  String get trialToday => 'Hoy';

  @override
  String get trialTodayBody => 'Todo está abierto.';

  @override
  String trialDay(int day) {
    return 'Día $day';
  }

  @override
  String get trialNoteBody =>
      'Un aviso discreto dentro de la app. Sin notificación.';

  @override
  String get trialEndBody => 'Elige un plan para seguir, o déjalo aquí.';

  @override
  String get planTitle => 'Tu plan';

  @override
  String get planPro => 'Socius Pro';

  @override
  String get planProBody => 'Gracias. Todo está abierto.';

  @override
  String planTrialLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quedan $count días gratis',
      one: 'Último día gratis',
      zero: 'Se acabaron los días gratis',
    );
    return '$_temp0';
  }

  @override
  String get planTrialBody =>
      'Todo sigue abierto hasta entonces. Elige un plan cuando quieras.';

  @override
  String get planTrialOver => 'Se acabaron tus días gratis';

  @override
  String planTrialOverBody(String name) {
    return 'Todo lo que guardaste sigue aquí para verlo. Elige un plan para añadir más y para que $name vuelva a ponerse delante de tus apps.';
  }

  @override
  String get planYearly => 'Anual';

  @override
  String get planMonthly => 'Mensual';

  @override
  String planPerYear(String price) {
    return '$price al año';
  }

  @override
  String planPerMonth(String price) {
    return '$price al mes';
  }

  @override
  String planSave(int percent) {
    return 'Ahorra $percent%';
  }

  @override
  String get planContinueYearly => 'Continuar con el anual';

  @override
  String get planContinueMonthly => 'Continuar con el mensual';

  @override
  String get planRenewNote =>
      'Se renueva hasta que canceles. Cancela cuando quieras en la tienda.';

  @override
  String get planRestore => 'Restaurar compras';

  @override
  String get planRestoreNone => 'No se encontró ninguna compra en esta cuenta.';

  @override
  String get planStoreUnavailable => 'La tienda no está disponible ahora.';

  @override
  String get planFailed => 'La compra no se completó. No se cobró nada.';

  @override
  String get planSeePlans => 'Ver planes';

  @override
  String get quickNoticeTitle => 'Nota rápida';

  @override
  String get quickNoticeBody =>
      'Escribe «café 3 €» o «llamar a mamá mañana 9:00»';

  @override
  String get quickNoticeAction => 'Escribir';

  @override
  String get quickNoticeHint => 'Gasto o tarea';

  @override
  String get settingsQuickNotice => 'Nota rápida en las notificaciones';

  @override
  String get settingsQuickNoticeHint =>
      'Una línea fija y discreta para anotar un gasto o una tarea sin abrir la app.';

  @override
  String get chatQuickNoted => 'Anotado.';

  @override
  String get settingsGeneral => 'General';

  @override
  String get settingsLook => 'Aspecto';

  @override
  String get itemDay => 'Día';

  @override
  String get chatQuickKept =>
      'Ahora no tengo conexión. Lo he guardado y lo miraré en cuanto vuelva.';

  @override
  String levelOpens(int count) {
    return 'Aperturas al día: $count';
  }

  @override
  String get levelOpensNone => 'Aperturas al día: sin límite';

  @override
  String levelFirstWait(String time) {
    return 'Primera espera: $time';
  }

  @override
  String levelPasses(int count) {
    return 'Aperturas urgentes al día: $count';
  }

  @override
  String get levelWaitGrows => 'Cada apertura alarga la siguiente espera.';

  @override
  String dodgeRemoveWarning(String app) {
    return '$app salió de la lista. Si vuelve en menos de un día, tus esperas se duplican.';
  }

  @override
  String dodgeCaught(String app, int factor) {
    return '$app volvió a la lista tras una pausa. Esperas ×$factor durante 24 horas.';
  }

  @override
  String interceptPenalty(int factor) {
    return 'Esperas ×$factor por ahora: una app en pausa se quitó de la lista y se volvió a añadir.';
  }

  @override
  String get noticesTitle => 'Notificaciones';

  @override
  String get noticesEmpty => 'Nada nuevo.';

  @override
  String get noticesClear => 'Borrar todo';

  @override
  String noticeDodgeTitle(int factor) {
    return 'Esperas ×$factor';
  }

  @override
  String noticeDodgeBody(String app) {
    return '$app se quitó de la lista y se volvió a añadir. Las esperas serán más largas durante 24 horas.';
  }

  @override
  String get noticeQuickImportedTitle => 'Guardado desde la notificación';

  @override
  String get noticeQuickReviewedTitle => 'Líneas sin conexión revisadas';

  @override
  String noticeLines(int count) {
    return 'Líneas: $count';
  }

  @override
  String get appsHistory => 'Historial de la lista';

  @override
  String appsHistoryAdded(String app) {
    return '$app añadida';
  }

  @override
  String appsHistoryRemoved(String app) {
    return '$app quitada';
  }

  @override
  String appsHistoryCount(int count) {
    return 'Elementos en pausa cambiados a $count';
  }

  @override
  String get itemLate => 'Con retraso';

  @override
  String get todayDone => 'Hecho';

  @override
  String get appsGuardingNone => 'Aún no has elegido apps';

  @override
  String get appsGuardingHint =>
      'Activa las apps que te quitan tiempo. Aparecerán aquí; toca una para quitarla.';

  @override
  String get settingsSounds => 'Sonidos';

  @override
  String get planHeroTitle => 'Recupera tu tiempo de las redes sociales';

  @override
  String get planHeroPause =>
      'Una pausa antes de cada apertura, para que elijas en vez de dejarte llevar';

  @override
  String get planHeroLimit =>
      'Un límite diario de aperturas, con esperas que crecen cada vez';

  @override
  String get planHeroLevels =>
      'Cuatro niveles de exigencia, de suave a bloqueado';

  @override
  String get planStatWalks => 'veces que te alejaste';

  @override
  String get planStatQuiet => 'días sin deslizar';

  @override
  String get planAlso =>
      'También incluye: tareas, hábitos, gastos, calendario y notas.';

  @override
  String get chatErrorLimit =>
      'Por ahora se acabaron mis respuestas con IA. Las líneas con @ siguen funcionando.';

  @override
  String get chatErrorLimitPlans => 'Ver planes para tener más';

  @override
  String get chatErrorEmpty =>
      'No he conseguido responder. Prueba a decirlo de otra forma.';

  @override
  String get expenseNote => 'Qué fue';

  @override
  String get expenseAmount => 'Importe';

  @override
  String get planPending =>
      'Tu pago está pendiente de confirmación. Pro se abrirá solo cuando se complete.';

  @override
  String get planLoading => 'Obteniendo precios de la tienda…';

  @override
  String get planPricesFailed =>
      'No se pudieron cargar los precios. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get planRetry => 'Reintentar';

  @override
  String get planTerms => 'Términos';

  @override
  String get planPrivacy => 'Privacidad';

  @override
  String get planManage => 'Gestionar o cancelar tu plan';

  @override
  String planStartFree(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Empezar $n días gratis',
      one: 'Empezar 1 día gratis',
    );
    return '$_temp0';
  }

  @override
  String get planPopular => 'El más elegido';

  @override
  String planNoteTrial(int n, String date, String price) {
    return '$n días gratis. Primer cobro el $date: $price. Se renueva hasta que canceles. Cancela cuando quieras en la tienda.';
  }

  @override
  String planNoteNow(String price) {
    return 'Primer cobro hoy: $price. Se renueva hasta que canceles. Cancela cuando quieras en la tienda.';
  }

  @override
  String get planSoFar => 'Lo que has logrado hasta ahora';

  @override
  String get planStatDone => 'cosas hechas';

  @override
  String get planStatBlooms => 'días en flor';

  @override
  String obOfferTitleApps(String name, String apps) {
    return '$name te ayudará a pasar menos tiempo en $apps y a cumplir con tu día';
  }

  @override
  String obOfferTitle(String name) {
    return '$name te ayudará a pasar menos tiempo en el móvil y a cumplir con tu día';
  }

  @override
  String obOfferTwo(String first, String second) {
    return '$first y $second';
  }

  @override
  String get obOfferFree => 'Hoy: gratis';

  @override
  String obOfferCharge(String date) {
    return '$date: primer cobro';
  }

  @override
  String obOfferNote(int day) {
    return 'Día $day: un aviso en la app';
  }

  @override
  String obOfferChoose(int day) {
    return 'Día $day: eliges un plan o lo dejas';
  }

  @override
  String get alarmMissionTitle => 'Cómo apagarla';

  @override
  String get alarmMissionBody =>
      'Elige qué harás antes de que la alarma se calle. Si no te van los acertijos, elige lo fácil.';

  @override
  String get missionHold => 'Mantener pulsado';

  @override
  String missionHoldBody(int seconds) {
    return 'Mantén pulsado un botón grande durante $seconds segundos. Sin pensar nada.';
  }

  @override
  String get missionShake => 'Agitar el móvil';

  @override
  String missionShakeBody(int count) {
    return 'Agítalo $count veces.';
  }

  @override
  String get missionSteps => 'Caminar';

  @override
  String missionStepsBody(int count) {
    return 'Da $count pasos con el móvil en la mano.';
  }

  @override
  String get missionMatch => 'Emparejar imagen';

  @override
  String missionMatchBody(int count) {
    return 'Toca la imagen que sea igual, $count veces. Sin números ni palabras.';
  }

  @override
  String get missionMath => 'Cuentas';

  @override
  String missionMathBody(int count) {
    return 'Resuelve $count cuentas. Elige la dificultad.';
  }

  @override
  String get missionMathEasy => 'Fácil';

  @override
  String get missionMathMedium => 'Media';

  @override
  String get missionMathHard => 'Difícil';

  @override
  String get missionScan => 'Escanear código';

  @override
  String get missionScanBody =>
      'Escanea un código de barras o QR que hayas elegido, como el de tu pasta de dientes. Funciona sin internet.';

  @override
  String get missionScanChoose => 'Elegir código';

  @override
  String get missionScanChange => 'Cambiar código';

  @override
  String get missionScanSaved => 'Código guardado';

  @override
  String get missionScanPrompt =>
      'Apunta la cámara al código de barras o QR que quieras usar.';

  @override
  String get missionScanNoCamera =>
      'No se puede usar la cámara. Permítela en los ajustes del móvil o elige otra forma.';

  @override
  String get missionTry => 'Probar ahora';

  @override
  String get alarmHoldButton => 'Mantén para parar';

  @override
  String get alarmHoldHint =>
      'Mantén el dedo en el botón hasta que se llene el círculo';

  @override
  String get alarmShakeHint => 'Agita el móvil';

  @override
  String get alarmStepsHint => 'Levántate y camina';

  @override
  String get alarmMatchHint => 'Toca la imagen que sea igual';

  @override
  String get alarmScanHint => 'Escanea el código que elegiste';

  @override
  String get alarmScanWrong => 'Ese es otro código';

  @override
  String get alarmCantDo => 'Ahora no puedo hacerlo';

  @override
  String get alarmFallback => 'Cambiado a emparejar imágenes.';

  @override
  String get alarmEased => 'Lo hemos hecho un poco más fácil.';

  @override
  String alarmCount(int done, int total) {
    return '$done de $total';
  }

  @override
  String get alarmRepeatNote =>
      'En este iPhone la alarma te avisa varias veces seguidas en lugar de sonar sin fin.';

  @override
  String get settingsAlarmMission => 'Apagar alarmas';

  @override
  String get wakeTitle => 'Levantarse';

  @override
  String wakeStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días seguidos levantándote a tiempo',
      one: '1 día levantándote a tiempo',
      zero: 'Aún no hay días levantándote a tiempo',
    );
    return '$_temp0';
  }

  @override
  String get wakeEmpty => 'Aquí aparecerán las alarmas que atiendas.';

  @override
  String wakeUpIn(String time) {
    return 'En pie en $time';
  }

  @override
  String get wakeEmergency => 'Detenida por emergencia';

  @override
  String get obAlarmTitle => '¿Cómo quieres apagar las alarmas?';

  @override
  String get obAlarmBody =>
      'La alarma suena hasta que hagas una pequeña cosa. Elige lo que te vaya; puedes cambiarlo cuando quieras.';

  @override
  String get widgetSpendToday => 'Hoy';

  @override
  String get widgetSpendMonth => 'Este mes';

  @override
  String get widgetQuickExpense => 'Gasto';

  @override
  String get widgetQuickTodo => 'Tarea';

  @override
  String get widgetQuickVoice => 'Hablar';

  @override
  String journeyTitle(String name) {
    return 'Los viajes de $name';
  }

  @override
  String journeyHomeHint(String name) {
    return 'Termina la lista de hoy o haz florecer la planta y $name saldrá de viaje.';
  }

  @override
  String journeyDoneToday(String name) {
    return '$name ya ha salido hoy. Mañana habrá otro viaje.';
  }

  @override
  String journeyAway(String name, String time) {
    return '$name salió de paseo. Vuelve a las $time con una historia para ti';
  }

  @override
  String journeyBack(String name) {
    return '$name ha vuelto con una historia';
  }

  @override
  String get journeyHear => 'Escuchar la historia';

  @override
  String journeyFound(String name, String thing) {
    return '$name ha traído: $thing';
  }

  @override
  String get journeyJustListen => 'Solo escuchar';

  @override
  String get journeyStageBaby => 'Bebé';

  @override
  String get journeyStageSmall => 'Peque';

  @override
  String get journeyStageBig => 'Grandote';

  @override
  String get journeyStageGrown => 'Adulto';

  @override
  String journeyGrow(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count viajes más y $name crecerá',
      one: '1 viaje más y $name crecerá',
    );
    return '$_temp0';
  }

  @override
  String journeyGrownUp(String name) {
    return '$name ya ha crecido del todo';
  }

  @override
  String journeyTrips(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count viajes',
      one: '1 viaje',
      zero: 'Aún no hay viajes',
    );
    return '$_temp0';
  }

  @override
  String get traitCurious => 'Curioso';

  @override
  String get traitCalm => 'Tranquilo';

  @override
  String get traitPlayful => 'Juguetón';

  @override
  String get traitCaring => 'Cariñoso';

  @override
  String get traitBrave => 'Valiente';

  @override
  String get journeyCharacter => 'Carácter';

  @override
  String journeyCharacterEmpty(String name) {
    return 'Responde a las preguntas de $name y se irá formando su carácter.';
  }

  @override
  String journeyBook(int count, int total) {
    return 'Hallazgos · $count de $total';
  }

  @override
  String get journeyUnknown => 'Aún sin encontrar';

  @override
  String journeyEnergy(int count, int max) {
    return 'Comidas para el camino · $count de $max';
  }

  @override
  String journeyEnergyHint(String name) {
    return 'Con la tripa llena, $name llega más lejos y encuentra cosas más raras.';
  }

  @override
  String get tale0 =>
      'Seguí una fila de hormigas hasta su hormiguero. Cargan cosas diez veces más grandes que ellas y nunca se quejan.';

  @override
  String get tale1 =>
      'Me senté junto al estanque hasta que una rana se fió y se sentó conmigo. Ni una palabra. Fue perfecto.';

  @override
  String get tale2 =>
      'El viento me desorientó y me perdí un rato. Luego vi nuestra colina y todo volvió a estar bien.';

  @override
  String get tale3 =>
      'Encontré un caracol que iba por el mismo camino. Hicimos una carrera. No diré quién ganó.';

  @override
  String get tale4 =>
      'Llovió, así que esperé bajo una hoja grande y escuché. La lluvia suena distinta en cada hoja.';

  @override
  String get tale5 =>
      'Trepé a la roca más alta que encontré. Desde allí, un día entero parece pequeño y fácil de lograr.';

  @override
  String get tale6 =>
      'Un pájaro me enseñó tres notas de su canción. Practiqué todo el camino a casa.';

  @override
  String get tale7 =>
      'Encontré un sitio con la hierba tan suave que casi me duermo. Lo guardo para enseñártelo algún día.';

  @override
  String get tale8 =>
      'Ayudé a un escarabajo a ponerse de pie. Se fue sin dar las gracias, pero no pasa nada.';

  @override
  String get tale9 =>
      'Miré las nubes, y una se parecía muchísimo a ti cuando terminas tu lista.';

  @override
  String get tale10 =>
      'Crucé el arroyo saltando de piedra en piedra. La tercera se movía. Seguí igualmente.';

  @override
  String get tale11 =>
      'Caminé hasta que la luz se volvió dorada, y entonces solo quería volver a casa y contártelo.';

  @override
  String get find0 => 'Un canto de río pulido';

  @override
  String get find1 => 'Una pluma';

  @override
  String get find2 => 'Una bellota';

  @override
  String get find3 => 'Un trébol de cuatro hojas';

  @override
  String get find4 => 'Una concha';

  @override
  String get find5 => 'Una piña';

  @override
  String get find6 => 'Un botón rojo';

  @override
  String get find7 => 'Una flor seca';

  @override
  String get find8 => 'Un farolillo diminuto';

  @override
  String get find9 => 'Un mapa al que le falta una esquina';

  @override
  String get find10 => 'Una piedra con forma de estrella';

  @override
  String get find11 => 'Un tarro de niebla matutina';

  @override
  String get find12 => 'Una campanilla de plata';

  @override
  String get find13 => 'Una hoja convertida en piedra';

  @override
  String get find14 => 'Una brújula que señala a casa';

  @override
  String get find15 => 'Una canica con una galaxia dentro';

  @override
  String get ask0 =>
      'Si encuentras un camino desconocido, ¿lo sigues o te paras a mirar primero?';

  @override
  String get ask0a => 'Seguirlo';

  @override
  String get ask0b => 'Mirar antes';

  @override
  String get ask1 =>
      '¿Qué mejora un buen día: un juego tonto o hacer algo bonito por alguien?';

  @override
  String get ask1a => 'Un juego tonto';

  @override
  String get ask1b => 'Algo bonito';

  @override
  String get ask2 =>
      'Si algo te da un poco de miedo, ¿lo haces igual o esperas a sentirte listo?';

  @override
  String get ask2a => 'Lo hago igual';

  @override
  String get ask2b => 'Esperar un poco';

  @override
  String get ask3 =>
      'Con una hora libre, ¿aprenderías algo nuevo o solo jugarías?';

  @override
  String get ask3a => 'Aprender algo';

  @override
  String get ask3b => 'Solo jugar';

  @override
  String get ask4 =>
      'Un amigo tiene un mal día. ¿Te quedas a su lado o vas a arreglar lo que pasa?';

  @override
  String get ask4a => 'Quedarme cerca';

  @override
  String get ask4b => 'Arreglarlo';

  @override
  String get ask5 =>
      '¿Cómo te gustan las tardes: tranquilas o llenas de diversión?';

  @override
  String get ask5a => 'Tranquilas';

  @override
  String get ask5b => 'Divertidas';

  @override
  String get guardOffTitle => 'La pausa de apps se ha detenido';

  @override
  String get guardOffBody =>
      'El permiso se desactivó. Toca para volver a activarlo.';

  @override
  String get reminderNoPermission =>
      'Guardado, pero las notificaciones de esta app están desactivadas y el recordatorio no puede sonar. Actívalas en los ajustes del teléfono.';

  @override
  String get widgetGuardTitle => 'Redes sociales hoy';

  @override
  String get widgetGuardSaved => 'ahorrado';

  @override
  String get widgetGuardWaited => 'esperado';

  @override
  String get widgetGuardWalks => 'veces evitado';

  @override
  String get widgetGuardOpens => 'aperturas';

  @override
  String get widgetUnitMin => ' min';

  @override
  String get widgetUnitHour => ' h';

  @override
  String progressLess(String time) {
    return '$time menos que ayer a esta hora';
  }

  @override
  String progressMore(String time) {
    return '$time más que ayer a esta hora';
  }

  @override
  String get progressSame => 'Igual que ayer a esta hora';

  @override
  String get rewardNewOutfit => 'Atuendo nuevo';

  @override
  String get rewardNewHome => 'Casa nueva';

  @override
  String get rewardTreatsEarned => 'Premios ganados';

  @override
  String rewardGrew(String name) {
    return '$name ha crecido';
  }

  @override
  String rewardOutfitUse(String name) {
    return '$name puede ponérselo ahora mismo. Cámbialo cuando quieras en su cuarto.';
  }

  @override
  String rewardHomeUse(String name) {
    return 'Ahora está en el jardín de $name, también en la pantalla de inicio de la app.';
  }

  @override
  String rewardTreatsUse(String name) {
    return 'Los premios son la comida de $name. Bien alimentado, sale de viaje y crece.';
  }

  @override
  String rewardGrewUse(String name) {
    return 'Cada viaje hace a $name un poco más grande.';
  }

  @override
  String get rewardWear => 'Ponérselo ahora';

  @override
  String get rewardMoveIn => 'Mudarse';

  @override
  String rewardFeed(String name) {
    return 'Dar de comer a $name';
  }

  @override
  String get rewardNice => '¡Genial!';

  @override
  String get settingsLiveDay => 'Hoy en la Dynamic Island';

  @override
  String get settingsLiveDayHint =>
      'Mantiene lo que te queda hoy en la pantalla de bloqueo y en la Dynamic Island, con botones para anotar un gasto o añadir una tarea.';

  @override
  String liveFocusBody(String name) {
    return 'Deja el móvil. $name está vigilando.';
  }

  @override
  String get liveFocusDone => 'Sesión terminada';

  @override
  String shieldLimitReached(String count) {
    return 'Ya has usado las $count aperturas de hoy. Se volverá a abrir mañana.';
  }

  @override
  String get liveTick => 'Hecho';

  @override
  String journeyWidgetAway(String name) {
    return '$name está explorando';
  }

  @override
  String get alarmKitTitle => 'Hora de levantarse';

  @override
  String get alarmKitOpen => 'Apagar en Socius';

  @override
  String get alarmKitUsage =>
      'Socius hace sonar tus alarmas aunque el móvil esté en silencio o en un modo de concentración.';

  @override
  String get settingsDataTitle => 'Tus datos';

  @override
  String get settingsExport => 'Exportar mis datos';

  @override
  String get settingsExportHint =>
      'Un archivo con tu lista, notas, gastos y calendario, para guardarlo o llevarlo a otro sitio.';

  @override
  String get settingsDelete => 'Borrar todos mis datos';

  @override
  String get settingsDeleteHint =>
      'Elimina todo lo que esta app guarda en este teléfono.';

  @override
  String get settingsDeleteQuestion => '¿Borrar todo?';

  @override
  String get settingsDeleteBody =>
      'Tu lista, notas, gastos, calendario, jardín y compañero se eliminarán de este teléfono. No se puede deshacer. Esto no cancela un plan de pago.';

  @override
  String get settingsDeleteConfirm => 'Borrar todo';

  @override
  String get settingsDeleteDone =>
      'Todo se ha borrado. Cierra la app y vuelve a abrirla para empezar de cero.';

  @override
  String get settingsSupport => 'Contactar con soporte';

  @override
  String settingsVersion(String version) {
    return 'Versión $version';
  }

  @override
  String get expenseDeleted => 'Gasto eliminado';

  @override
  String get homeAllNotes => 'Todas las notas';

  @override
  String get notesSearchHint => 'Buscar notas';

  @override
  String get notesEmpty => 'Aún no hay notas.';

  @override
  String get notesNoMatch => 'No hay coincidencias.';

  @override
  String get noteDeleted => 'Nota eliminada';

  @override
  String get iconNames =>
      'Agua|Libro|Caminar|Correr|Calma|Dormir|Menos móvil|Comida|Huella|Conejo|Pájaro|Abeja|Hoja|Sol|Corazón|Estrella|Estudio|Escritura|Trabajo|Programación|Música|Arte|Bici|Gimnasio|Limpieza|Compras|Llamada|Medicina';

  @override
  String get blockWindows => 'Horas tranquilas';

  @override
  String get blockWindowsNeedApps =>
      'Elige primero al menos una app. Ahora mismo no hay nada que mantener cerrado.';

  @override
  String get blockWindowSleep => 'Hora de dormir';

  @override
  String get blockWindowWork => 'Horas de trabajo';

  @override
  String get blockWindowStudy => 'Hora de estudiar';

  @override
  String blockWindowSleepNow(String name) {
    return '$name está durmiendo';
  }

  @override
  String blockWindowWorkNow(String name) {
    return '$name está trabajando';
  }

  @override
  String blockWindowStudyNow(String name) {
    return '$name está estudiando';
  }

  @override
  String blockWindowUntil(String time) {
    return 'Tus apps en pausa vuelven a abrirse a las $time.';
  }

  @override
  String blockWindowFrom(String time) {
    return 'Desde las $time';
  }

  @override
  String blockWindowTo(String time) {
    return 'Hasta las $time';
  }

  @override
  String focusStopKeeps(String name) {
    return 'Estos minutos no cuentan. Lo que $name está haciendo queda a medias y espera a la próxima.';
  }

  @override
  String focusLeftKeeps(String name) {
    return 'Fuiste a otra app, así que estos minutos no cuentan. $name guarda lo que quedó a medias para la próxima.';
  }

  @override
  String craftDone(String name, String thing) {
    return '$name ha hecho esto: $thing. Un poco torcido. Mucho orgullo.';
  }

  @override
  String craftHalfDone(String thing) {
    return 'A medias: $thing';
  }

  @override
  String craftShelfTitle(String name) {
    return 'Hecho por $name';
  }

  @override
  String craftShelfHint(String name) {
    return '$name termina una cosa en cada sesión de concentración.';
  }

  @override
  String get craftUnknown => 'Aún sin hacer';

  @override
  String craftTimes(String thing, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hecho $count veces',
      one: 'hecho 1 vez',
    );
    return '$thing, $_temp0';
  }

  @override
  String get craftNames =>
      'taza|taza de té|manopla|jersey|bolso|paraguas|manta|sofá diminuto|lámpara|barco|campana|llavero|pastel|coche de juguete|cohete|reloj|cuaderno|medalla|casita para pájaros|robot';

  @override
  String get craftColours => 'rosa|amarillo|verde|azul';

  @override
  String get weekReportOpen => 'Un repaso a la semana pasada';

  @override
  String get weekReportTitle => 'La semana pasada';

  @override
  String weekReportPicture(String name) {
    return '$name en su pequeño mundo';
  }

  @override
  String weekReportWalked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count veces ibas a abrir una app en pausa y no lo hiciste.',
      one: 'Una vez ibas a abrir una app en pausa y no lo hiciste.',
    );
    return '$_temp0';
  }

  @override
  String weekReportMore(int count) {
    return '$count más que la semana anterior.';
  }

  @override
  String get weekReportSame => 'Igual que la semana anterior.';

  @override
  String weekReportLess(int count) {
    return 'La semana anterior fueron $count.';
  }

  @override
  String weekReportRegained(String time) {
    return '$time menos en apps en pausa que la semana anterior. Ese tiempo vuelve a ser tuyo.';
  }

  @override
  String weekReportTime(String time, String before) {
    return '$time en apps en pausa. La semana anterior: $before.';
  }

  @override
  String weekReportHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count horas',
      one: '1 hora',
    );
    return '$_temp0';
  }

  @override
  String weekReportMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutos',
      one: '1 minuto',
    );
    return '$_temp0';
  }

  @override
  String weekReportOpened(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Abriste apps en pausa $count veces.',
      one: 'Abriste una app en pausa una vez.',
    );
    return '$_temp0';
  }

  @override
  String weekReportOpenedMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Como mucho $minutes minutos en total.',
      one: 'Como mucho 1 minuto en total.',
    );
    return '$_temp0';
  }

  @override
  String weekReportBloomed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'La planta floreció $count días. Los he contado.',
      one: 'La planta floreció un día. La vi abrirse.',
    );
    return '$_temp0';
  }

  @override
  String weekReportDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Terminaste $count tareas.',
      one: 'Terminaste una tarea.',
    );
    return '$_temp0';
  }

  @override
  String weekReportFocused(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutos de concentración.',
      one: '1 minuto de concentración.',
    );
    return '$_temp0';
  }

  @override
  String get weekReportStepTurnBack =>
      'Esta semana, prueba a dar media vuelta una vez mientras esperas.';

  @override
  String weekReportStepPlant(int count) {
    return 'Con $count cositas en un día, la planta florece. Empieza por una.';
  }

  @override
  String get weekReportStepKeep =>
      'Elige algo que te funcionó la semana pasada y repítelo hoy.';

  @override
  String get weekReportOwn =>
      'He tejido una bufanda. Un extremo es más largo que el otro. Me gusta mucho.';

  @override
  String get weekReportQuiet => 'No tengo nada apuntado de la semana pasada.';

  @override
  String get weekReportQuietOwn =>
      'He hecho una taza. El asa está torcida, pero el agua no se sale.';

  @override
  String get weekReportQuietStep => 'Con una cosita basta por hoy.';

  @override
  String get weekCardOpen => 'Crear una imagen para compartir';

  @override
  String get weekCardShare => 'Compartir';

  @override
  String weekCardTitle(String name) {
    return 'Una semana con $name';
  }

  @override
  String get weekCardRegained => 'menos en apps en pausa';

  @override
  String weekCardWalked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'veces sin abrir',
      one: 'vez sin abrir',
    );
    return '$_temp0';
  }

  @override
  String weekCardBloomed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'días en flor',
      one: 'día en flor',
    );
    return '$_temp0';
  }

  @override
  String weekCardDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'tareas hechas',
      one: 'tarea hecha',
    );
    return '$_temp0';
  }

  @override
  String weekCardFocus(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'minutos de concentración',
      one: 'minuto de concentración',
    );
    return '$_temp0';
  }

  @override
  String obMatchTitle(String name) {
    return '$name podría encajar bien contigo';
  }

  @override
  String obMatchSleep(String name) {
    return '$name duerme de maravilla y querría acostarse temprano contigo.';
  }

  @override
  String obMatchMove(String name) {
    return '$name siempre se apunta a un paseo, ideal para moverse más.';
  }

  @override
  String obMatchLearn(String name) {
    return 'A $name todo le da curiosidad, ideal para leer y aprender.';
  }

  @override
  String obMatchFocus(String name) {
    return '$name sabe quedarse en silencio a tu lado mientras trabajas.';
  }

  @override
  String obMatchPeople(String name) {
    return 'A $name le gusta estar cerca de quienes quiere, como a ti.';
  }

  @override
  String obMatchRest(String name) {
    return '$name va con calma y nunca tiene prisa, buena compañía para descansar.';
  }

  @override
  String obMatchAnyone(String name) {
    return '$name es de trato fácil y se lleva bien con todo el mundo.';
  }

  @override
  String get obEggOthers => 'O elige otro huevo';

  @override
  String get obWorldLine =>
      'Una criaturita que vive en el paisaje de esta app. Conoce bien tu día, pero no todo lo de fuera.';

  @override
  String get obNameWhat => '¿Cómo quieres llamarme?';

  @override
  String get obTimeAsk => '¿Cuántas horas al día usas el móvil, más o menos?';

  @override
  String get obTimeBody => 'Basta con un cálculo aproximado.';

  @override
  String obTimeHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours horas',
      one: '1 hora',
    );
    return '$_temp0';
  }

  @override
  String obTimeYear(int days) {
    return 'En total son unos $days días completos al año, una estimación a partir de tu propio número.';
  }

  @override
  String get accBeanie => 'Gorro';

  @override
  String get accFlowerCrown => 'Corona de flores';

  @override
  String get accHeadphones => 'Auriculares';

  @override
  String get accBandana => 'Pañuelo';

  @override
  String get homeTreehouse => 'Casa del árbol';

  @override
  String get homeIgloo => 'Iglú';

  @override
  String get talesByKind =>
      'Me quedé una hora sin moverme junto a una roca. Un gorrión se posó en quien no era.|Encontré una pared calentita y tuve que tumbarme encima. Me llevó casi todo el viaje. Valió la pena.|Crucé el campo corriendo con las orejas al viento. Luego volví corriendo, porque fue genial.|Le di la mano a una colmena. Las abejas fueron educadas. Ahora guardo las distancias.|Salté desde un escalón y aleteé. Fue un vuelo corto, pero fue un vuelo.|Traje un palo a casa todo el camino. En la verja no cabía. Seguimos hablándolo.|Seguí unas huellas en silencio durante mucho rato. Eran mías.|Bajé la colina deslizándome de barriga. Abajo volví a subir andando, muy en serio.|Saludé a un pez y me contestó algo. Creo que era sobre el tiempo.|Floté sobre un pícnic y les di un poco de sombra. Alguien le dio las gracias al árbol.|Intenté asustar a una calabaza. Ni se movió. Muy valiente, esa calabaza.|Me colgué de una hoja para ver el mundo al revés. Es igual, solo que los patos parecen sorprendidos.';

  @override
  String get talesByStage =>
      'Hoy pasé más allá del molino, sin nadie que me acompañara. El camino sigue. Siempre me lo había preguntado.|Ya llego a la rama más baja. No había nada. Lo miré dos veces.|Había una barca vieja entre los juncos, así que subí a mandar el barco. Subió un pato, luego cuatro más. Acordamos un rumbo y nadie remó. Cuando bajó el sol dije que habíamos llegado, y todos bajaron muy satisfechos.|Conocí a un topo que cavaba hasta el mar. Está muy lejos, le dije. Me dijo que solo cava hasta la comida, cada día. Le ayudé un rato y llegamos hasta un nabo. Se puso contento. No contaba con un nabo.|Volví al estanque de mis primeros viajes. Lo recordaba enorme. Es bastante pequeño, y la rana ya es abuelo. Al principio no me reconoció. Luego se apartó un poco, como antes, y me senté.|Un erizo muy pequeño me preguntó cómo llegar al borde del bosque. Yo lo sabía, así que fuimos juntos, a su paso. Tardamos toda la tarde. Me explicó muchas cosas. Más o menos la mitad eran verdad.';

  @override
  String get situationTales =>
      'He tejido una bufanda. Un extremo es el doble de ancho que el otro. Me parece magnífica.|Estuve mucho rato saludando a alguien en un campo. Era un espantapájaros. Que quede entre tú y yo.|Me inventé un chiste. ¿Por qué el caracol llevaba una maleta? Se estaba mudando de casa. Aún no se ha reído ningún caracol.|Hice una taza de barro. Está torcida y gotea por la izquierda, así que bebo por la derecha. Funciona de maravilla.|Me pasé el día practicando el saludo al búho. Cuando llegó le dije “buen provecho”. No estaba comiendo.|Le di los buenos días a un arbusto cada día durante una semana, y además lo regué. Era un erizo. Tuvo mucha paciencia.';

  @override
  String get situationRecalls =>
      'Llevé la bufanda por el camino. El extremo ancho es para el viento.|Volví a pasar junto al espantapájaros. Esta vez solo saludé con la cabeza.|Le conté mi chiste de la maleta a otro caracol. Todavía lo está pensando.|Me llevé mi taza torcida. Ahora también gotea por la derecha. Bebo rápido.|Me encontré con el búho. Le dije buenas noches, muy correctamente. Luego me di contra una puerta.|Hoy el erizo me ha dado los buenos días primero. Yo llevaba la regadera. La costumbre.';

  @override
  String get situationOpen => 'En casa ha pasado una cosita';

  @override
  String get situationClose => 'Gracias por contármelo';

  @override
  String get journeyAbilities =>
      'Te cuenta sus viajes|De vez en cuando encuentra cosas de muy lejos sin haber comido|Cuenta historias más largas|Puede traer dos cosas';

  @override
  String journeyNextAbility(String stage, String ability) {
    return 'Lo siguiente ($stage): $ability';
  }

  @override
  String get tasteNames =>
      'las bayas|el pan caliente|la sopa de fideos|la miel|los encurtidos|las zanahorias|los estanques tranquilos|las colinas altas|las bibliotecas antiguas|los mercados llenos|los bosques profundos|la costa|la lluvia fina|la nieve recién caída|la niebla matinal|el viento fuerte|el sol calentito|los truenos';

  @override
  String get tasteTitle => 'Gustos y manías';

  @override
  String tasteLikes(String things) {
    return 'Le gusta: $things';
  }

  @override
  String tasteDislikes(String things) {
    return 'No le entusiasma: $things';
  }

  @override
  String tasteMore(String name) {
    return 'Viaje a viaje vas conociendo a $name.';
  }

  @override
  String get petSectionRoom => 'Habitación';

  @override
  String get restTitle => 'Unos días de descanso';

  @override
  String restBody(String name) {
    return 'Tu racha se queda como está y $name descansa en casa.';
  }

  @override
  String restLine(String name) {
    return '$name está descansando en casa. Tómate tu tiempo.';
  }

  @override
  String get restEnd => 'Ya estoy aquí';

  @override
  String get seasonTitle => 'Decoración de temporada';

  @override
  String get seasonBody => 'Un toque en el paisaje, distinto cada mes.';

  @override
  String get seasonLocked => 'Incluido en Pro.';

  @override
  String voiceSpeaking(String name) {
    return '$name está hablando. Toca para interrumpir';
  }

  @override
  String get voiceInterrupt => 'Interrumpir y hablar';

  @override
  String get alarmStopped => 'La alarma está apagada.';

  @override
  String get blockBreak => 'Desactivar el bloqueo un rato';

  @override
  String get blockBreakPick => 'Hasta…';

  @override
  String blockBreakOn(String time) {
    return 'Bloqueo desactivado hasta: $time';
  }

  @override
  String get blockBreakEnd => 'Volver a bloquear';

  @override
  String blockBreakLog(String time) {
    return 'Bloqueo desactivado: $time';
  }

  @override
  String get blockBreakEndLog => 'Bloqueo activado de nuevo';

  @override
  String get creditsTitle => 'Créditos de hoy';

  @override
  String creditsLeft(int count) {
    return 'Créditos que te quedan hoy: $count';
  }

  @override
  String get creditsUse => 'Cada mensaje del chat usa de 1 a 5 créditos.';

  @override
  String creditsRefill(String time) {
    return 'Se renuevan a las $time.';
  }

  @override
  String creditsPro(int count) {
    return 'Con Pro tienes $count al día.';
  }

  @override
  String get quickAddedSpending => 'Añadido a los gastos';

  @override
  String get quickAddedTodo => 'Añadido a tus tareas';

  @override
  String get quickFailed => 'No se ha añadido';

  @override
  String quickFailedBody(String text) {
    return 'No se ha podido leer «$text». Abre la app para revisarlo.';
  }

  @override
  String get quickNotYet => 'Aún no se ha añadido';

  @override
  String get quickNotYetBody =>
      'Tu nota está guardada. Abre la app para añadirla.';

  @override
  String get quickResultChannel => 'Resultado de la nota rápida';

  @override
  String get emergencyOutTitle => 'Hoy no quedan pases de emergencia';

  @override
  String get emergencyOutBody =>
      'A medianoche tendrás más. Si hoy de verdad necesitas tus apps, puedes desactivar el bloqueo un rato.';

  @override
  String get emergencyHowTo => 'Cómo desactivar el bloqueo';

  @override
  String get emergencyLast => 'Es el último de hoy.';

  @override
  String breakGuideChoose(String card) {
    return 'En «$card», elige cuánto tiempo.';
  }

  @override
  String get breakGuideEnds => 'El bloqueo vuelve solo cuando acaba el tiempo.';

  @override
  String get breakGuideOpen => 'Ir allí';

  @override
  String levelBreakWait(String time) {
    return 'Espera antes de desactivar el bloqueo: $time';
  }

  @override
  String get levelForGentle => 'Un toque suave, ideal para empezar';

  @override
  String get levelForBalanced => 'Una pausa suficiente para el día a día';

  @override
  String get levelForStrict => 'Para cuando abres apps sin pensar';

  @override
  String get levelForLocked => 'Para exámenes, entregas y descansos de verdad';

  @override
  String get breakAskTitle => '¿Desactivar el bloqueo?';

  @override
  String get breakAskBody =>
      'Respira primero. Podrás pulsar el botón cuando acabe el tiempo; deja abierta esta pantalla.';

  @override
  String get breakAskConfirm => 'Desactivar';

  @override
  String get petTabGarden => 'Jardín';

  @override
  String get petTabCloset => 'Armario';

  @override
  String petAbout(String name) {
    return 'Más sobre $name';
  }

  @override
  String get storyNew => 'Nuevo en el jardín';

  @override
  String storyBlooms(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Han florecido $count flores',
      one: 'Ha florecido 1 flor',
    );
    return '$_temp0';
  }

  @override
  String storyNext(int count, String what) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count flores más',
      one: '1 flor más',
    );
    return '$_temp0: $what';
  }

  @override
  String get storyBareTitle => 'Un terreno vacío';

  @override
  String storyBareText(String name) {
    return '$name acaba de llegar. Cada día que florece planta aquí una flor, para siempre.';
  }

  @override
  String get storyFirstTitle => 'La primera flor';

  @override
  String storyFirstText(String name) {
    return 'Está sola, y $name la mira cada mañana.';
  }

  @override
  String get storyButterflyTitle => 'Llegan las mariposas';

  @override
  String storyButterflyText(String name) {
    return 'Vieron las flores desde lejos. $name intenta contarlas.';
  }

  @override
  String get storyFenceTitle => 'Una pequeña valla';

  @override
  String storyFenceText(String name) {
    return 'La hizo $name, para que nadie pise las flores.';
  }

  @override
  String get storyLanternTitle => 'Un farol en el camino';

  @override
  String storyLanternText(String name) {
    return 'De noche el jardín ya tiene su propia luz. $name siempre encuentra el camino a casa.';
  }

  @override
  String get storyTreeTitle => 'El árbol en flor';

  @override
  String storyTreeText(String name) {
    return 'Lo que $name plantó el primer día es ahora el árbol más alto. Este jardín lo has hecho tú.';
  }

  @override
  String get billWeekly => 'Semanal';

  @override
  String get billMonthly => 'Mensual';

  @override
  String get billYearly => 'Anual';

  @override
  String get billRepeat => 'Repetir';

  @override
  String billPay(String name) {
    return 'Pagar $name';
  }

  @override
  String get billDeleteOne => 'Solo este';

  @override
  String get billStop => 'Dejar de repetir';

  @override
  String get billStopHint =>
      'También se borran los próximos pagos y sus tareas';

  @override
  String billStopped(String name) {
    return '$name ya no se repite';
  }

  @override
  String get muteTitle => 'Silenciar sus notificaciones';

  @override
  String get muteBody =>
      'Socius solo mira de qué app viene, nunca lo que dice.';

  @override
  String get widgetGuardSpent => 'Usado';

  @override
  String get noticesReadAll => 'Marcar todo como leído';

  @override
  String headsUpOne(String title, String time) {
    return '«$title» es a las $time. Aquí estoy si me necesitas.';
  }

  @override
  String headsUpTwo(String title, String time) {
    return 'Un avisito: «$title» a las $time. Aún tienes tiempo.';
  }

  @override
  String headsUpThree(String title, String time) {
    return '«$title» a las $time. ¿Nos vamos preparando?';
  }

  @override
  String get settingsHeadsUp => 'Un mensaje antes de cada cosa';

  @override
  String get settingsHeadsUpHint =>
      'Tu compañero te escribe 15 minutos antes de una tarea y una hora antes de un evento.';

  @override
  String aiOnNote(String name) {
    return '$name responde con Claude, una IA de Anthropic. Al continuar aceptas que tus mensajes y fotos de recibos se envíen allí, con las tareas, gastos, calendario y recuerdos necesarios para responder. Puedes desactivarlo en Ajustes.';
  }

  @override
  String aiConsentTitle(String name) {
    return '¿Dejas que $name lea tus mensajes?';
  }

  @override
  String aiConsentBody(String name) {
    return 'Para responder, $name usa Claude, una IA de Anthropic. Allí se envían tus mensajes y fotos de recibos, con lo necesario para responder: tareas, gastos, calendario y lo que pediste a $name que recordara. Puedes desactivarlo en Ajustes.';
  }

  @override
  String get aiConsentAllow => 'Permitir';

  @override
  String get settingsAiUse => 'Respuestas con IA';

  @override
  String get settingsAiUseHint =>
      'Los mensajes que no sé leer van a Claude de Anthropic con lo necesario para responder. Las líneas con @, nunca. Si lo apagas, la app sigue funcionando.';

  @override
  String get billOnce => 'Una vez';

  @override
  String billStarts(String date) {
    return 'Empieza: $date';
  }

  @override
  String billNext(String date) {
    return 'Próximo pago: $date';
  }

  @override
  String get howBlooms =>
      'Toma cuatro buenas decisiones en un día y su planta florece. Cada día da como mucho una flor.';

  @override
  String get treatsHowTitle => 'Cómo conseguir premios';

  @override
  String get goodItem => 'Termina algo de tu lista';

  @override
  String get goodWalk => 'Sal de una app en pausa';

  @override
  String get goodFocus => 'Termina una sesión de concentración';

  @override
  String get growToday => 'La planta de hoy';

  @override
  String growLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count buenas decisiones más y florece.',
      one: 'Una buena decisión más y florece.',
    );
    return '$_temp0';
  }

  @override
  String get growDone => 'Ya floreció. Mañana habrá otra semilla y otra flor.';

  @override
  String get growHow =>
      'Cada una es un paso. Un día da como mucho una flor, así que más días son más flores.';

  @override
  String get flowerUnknownTitle => 'Una flor que aún no conoces';

  @override
  String get flowerUnknownBody =>
      'La semilla de cada día esconde un tipo de flor. Haz que florezca y verás cuál. Algunas son más raras.';

  @override
  String get obPermTitle => 'Lo que tu compañero necesita';

  @override
  String get obPermBody =>
      'Puedes cambiarlo más tarde en los ajustes del teléfono.';

  @override
  String get permNotifyTitle => 'Recordatorios y alarmas';

  @override
  String get permNotifyBody =>
      'Sin notificaciones, el teléfono no puede recordarte nada de tu lista. Solo llega lo que tú configures.';

  @override
  String get permNotifyOff =>
      'Las notificaciones están desactivadas. Puedes activarlas en los ajustes del teléfono.';

  @override
  String get permAllow => 'Permitir';

  @override
  String get permGranted => 'Permitido';

  @override
  String get cutbackTitle => 'Un poco menos cada semana';

  @override
  String get cutbackIntro =>
      'Elige adónde quieres llegar. La meta baja un paso por semana y tu compañero sigue atento después. Es un plan para un hábito, no un tratamiento médico.';

  @override
  String get cutbackStart => 'Empezar hoy';

  @override
  String get cutbackNeedApps =>
      'Primero elige las apps que quieres usar menos.';

  @override
  String get cutbackRule =>
      '¿Unos días difíciles? El objetivo espera o retrocede un paso. Nunca empiezas de cero.';

  @override
  String get cutbackStop => 'Terminar el plan';

  @override
  String get cutbackStopBody =>
      'Se borrará tu progreso en este plan. Las apps siguen en pausa como ahora.';

  @override
  String get missionToday => 'Misión de hoy';

  @override
  String missionWithin(String goal) {
    return 'Como máximo $goal en las apps elegidas';
  }

  @override
  String missionLeft(String left) {
    return 'Quedan $left hoy';
  }

  @override
  String get missionOver =>
      'Superaste la meta de hoy. Pasa. Mañana hay una misión nueva.';

  @override
  String get missionDone => 'Hecho por hoy';

  @override
  String missionDaysDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count misiones hechas',
      one: '1 misión hecha',
    );
    return '$_temp0';
  }

  @override
  String get missionHow =>
      'Una misión al día. Se hace un poco más difícil con las semanas. No hace falta que los días sean seguidos.';

  @override
  String get giftNext => 'Próximo regalo';

  @override
  String giftAfter(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Llega tras $count misiones',
      one: 'Llega tras 1 misión',
    );
    return '$_temp0';
  }

  @override
  String get rewardMissionDone => 'Misión cumplida';

  @override
  String cutbackUsual(String time) {
    return 'En los últimos 7 días usaste estas apps unos $time al día.';
  }

  @override
  String get cutbackGuess =>
      '¿Cuánto usas estas apps en un día normal, más o menos?';

  @override
  String get cutbackGuessNote =>
      'Basta con una idea. Si te quedaste corto, se corrige a los tres días.';

  @override
  String get cutbackTarget => 'Adónde quieres llegar';

  @override
  String cutbackPerDay(String time) {
    return '$time al día';
  }

  @override
  String cutbackWeeks(int count, String goal) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Meta de hoy: $goal. Unas $count semanas para llegar.',
      one: 'Meta de hoy: $goal. Cerca de 1 semana para llegar.',
    );
    return '$_temp0';
  }

  @override
  String cutbackFromTo(String from, String to) {
    return 'De $from a $to al día';
  }

  @override
  String cutbackWeek(int week) {
    return 'Semana $week';
  }

  @override
  String get cutbackThen =>
      'Después lo mantienes ahí. Si vuelve a subir, la meta da un paso atrás y baja contigo otra vez.';

  @override
  String get cutbackDown =>
      'La semana pasada fue bien, así que la meta baja un paso.';

  @override
  String get cutbackStay =>
      'La semana pasada fue irregular, así que la meta se queda igual.';

  @override
  String get cutbackUp =>
      'La semana pasada fue difícil, así que la meta retrocedió un paso. No se pierde nada.';

  @override
  String get cutbackThere => 'Llegaste. Ahora toca mantenerlo.';

  @override
  String cutbackKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count semanas manteniéndolo. Tu compañero sigue contigo.',
      one: '1 semana manteniéndolo. Tu compañero sigue contigo.',
    );
    return '$_temp0';
  }

  @override
  String get cutbackChange => 'Cambiar la meta';

  @override
  String get cutbackRough =>
      'El iPhone solo indica aproximadamente cuánto se usan las apps; los minutos son aproximados.';

  @override
  String get commandSpendExample => '3 € café';

  @override
  String get commandTodoExample => 'llamar a mamá mañana 9:00';

  @override
  String get commandHabitExample => 'leer todos los días a las 21:00';

  @override
  String get commandEventExample => 'cumpleaños de mamá 12 de mayo';

  @override
  String get commandNoteExample => 'idea de regalo: bufanda azul';

  @override
  String get chatHelpIntro =>
      'Empieza con un signo y lo anoto al momento, sin IA:';

  @override
  String chatHelpOwn(String words) {
    return 'También vale $words.';
  }

  @override
  String chatNeedAmount(String example) {
    return '¿Cuánto fue? Así: $example';
  }

  @override
  String chatNeedDay(String example) {
    return '¿Qué día es? Así: $example';
  }

  @override
  String chatNeedWords(String example) {
    return 'Escríbelo detrás del signo: $example';
  }

  @override
  String chatUnread(String text) {
    return 'No pude leer «$text».';
  }

  @override
  String get quickAddedNote => 'Añadido a tus notas';

  @override
  String get quickEveryDay => 'cada día';

  @override
  String get chatHintSigns => 'Café 3 €, o escribe @';

  @override
  String get chatSigns => 'Lo que puedo anotar';
}
