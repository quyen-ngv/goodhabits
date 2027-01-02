// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Socius';

  @override
  String get todaySectionTitle => 'Hoje';

  @override
  String todayProgress(int done, int total) {
    return '$done de $total feitos';
  }

  @override
  String get emptyTodayTitle => 'Nada planejado ainda';

  @override
  String get emptyTodayBody =>
      'Adicione uma coisinha que você prefere fazer em vez de rolar a tela.';

  @override
  String get addItem => 'Adicionar';

  @override
  String get addItemHint => 'O que você quer fazer?';

  @override
  String get kindTodo => 'Tarefa';

  @override
  String get kindHabit => 'Hábito';

  @override
  String get habitRepeatsDaily => 'Todo dia';

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias seguidos',
      one: '1 dia seguido',
    );
    return '$_temp0';
  }

  @override
  String get delete => 'Excluir';

  @override
  String get itemDeleted => 'Excluído';

  @override
  String get loadError => 'Algo deu errado. Tente de novo.';

  @override
  String get retry => 'Tentar de novo';

  @override
  String get moodSleepy => 'Bora planejar uma coisinha pra hoje?';

  @override
  String get moodWaiting => 'Tô aqui. Qual primeiro?';

  @override
  String get moodHappy => 'Boa. Tá andando.';

  @override
  String get moodProud => 'Tudo feito. Você mandou bem hoje.';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get language => 'Idioma';

  @override
  String get languageSystem => 'Padrão do sistema';

  @override
  String get settingsApps => 'Apps pra usar menos';

  @override
  String get settingsCompanionName => 'Nome do companheiro';

  @override
  String get save => 'Salvar';

  @override
  String get next => 'Próximo';

  @override
  String get notNow => 'Agora não';

  @override
  String get getStarted => 'Começar';

  @override
  String get notesTitle => 'Notas';

  @override
  String get notesHint => 'Escreva uma nota rápida…';

  @override
  String get notesEmptyTitle => 'Nenhuma nota ainda';

  @override
  String get notesEmptyBody =>
      'Anote um pensamento pra ele parar de rodar na sua cabeça.';

  @override
  String get summaryTitle => 'Seu dia';

  @override
  String get summaryResistedLabel => 'Vezes que você não rolou a tela';

  @override
  String get summaryContinuedLabel => 'Vezes que rolou mesmo assim';

  @override
  String get reminderAdd => 'Adicionar lembrete';

  @override
  String reminderAt(String time) {
    return 'Lembrete às $time';
  }

  @override
  String get reminderRemove => 'Remover lembrete';

  @override
  String get reminderBody => 'Vamos fazer isso agora?';

  @override
  String get reminderChannelName => 'Lembretes';

  @override
  String get onboardingWelcomeTitle => 'Conheça seu companheiro';

  @override
  String get onboardingWelcomeBody =>
      'Ele te faz companhia enquanto você rola menos a tela e faz mais do que importa pra você.';

  @override
  String get onboardingNameLabel => 'Dê um nome';

  @override
  String get appsTitle => 'Quais apps você quer usar menos?';

  @override
  String get appsBody =>
      'Seu companheiro aparece quando você abrir esses apps.';

  @override
  String get appsNoneInstalled =>
      'Nenhum dos apps compatíveis está instalado neste celular.';

  @override
  String get blockerUnsupported =>
      'Ainda não dá pra aparecer na frente de apps neste aparelho.';

  @override
  String get permissionTitle => 'Deixe seu companheiro aparecer';

  @override
  String get permissionBody =>
      'Pra perceber quando você abre esses apps, o Socius precisa de duas permissões: acesso ao uso, pra saber qual app foi aberto, e sobrepor outros apps, pra mostrar a tela de pausa. Ele nunca lê o que está na sua tela, e nada sai do seu celular.';

  @override
  String get permissionSteps =>
      'Toque no botão, ache o Socius e ative. Volte e toque mais uma vez pra segunda permissão.';

  @override
  String get permissionOpenSettings => 'Abrir ajustes';

  @override
  String get permissionMissing =>
      'A permissão está desativada, então seu companheiro ainda não consegue aparecer.';

  @override
  String interceptTitle(String app) {
    return 'Antes de abrir o $app…';
  }

  @override
  String get interceptSuggest => 'Que tal uma destas em vez disso?';

  @override
  String get interceptNoSuggestions =>
      'Respire. Você quer mesmo rolar a tela agora?';

  @override
  String get interceptLeave => 'Deixa pra lá';

  @override
  String interceptContinue(String app, int minutes) {
    return 'Abrir $app por $minutes min';
  }

  @override
  String interceptWait(int seconds) {
    return 'Espere ${seconds}s';
  }

  @override
  String get gardenTitle => 'Seu jardim';

  @override
  String gardenBloomDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias com flor',
      one: '1 dia com flor',
      zero: 'Nenhuma flor ainda',
    );
    return '$_temp0';
  }

  @override
  String get flowerDaisy => 'Margarida';

  @override
  String get flowerCosmos => 'Cosmos';

  @override
  String get flowerTulip => 'Tulipa';

  @override
  String get flowerForgetMeNot => 'Miosótis';

  @override
  String get flowerSunflower => 'Girassol';

  @override
  String get flowerMoonflower => 'Flor-da-lua';

  @override
  String seedStepsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $count passos pra florescer',
      one: 'Falta 1 passo pra florescer',
    );
    return '$_temp0';
  }

  @override
  String get seedBloomed => 'Floresceu hoje';

  @override
  String get collectionTitle => 'Coleção';

  @override
  String collectionCount(int found, int total) {
    return '$found de $total';
  }

  @override
  String get greetingMorning => 'Bom dia';

  @override
  String get greetingDay => 'Boa tarde';

  @override
  String get greetingEvening => 'Boa noite';

  @override
  String get composerHint => 'Adicione tarefa ou hábito…';

  @override
  String get editItem => 'Editar';

  @override
  String get saveItem => 'Salvar';

  @override
  String get iconLabel => 'Ícone';

  @override
  String get ideasLabel => 'Ideias rápidas';

  @override
  String get presetWater => 'Beber água';

  @override
  String get presetRead => 'Ler 10 minutos';

  @override
  String get presetWalk => 'Dar uma caminhada';

  @override
  String get presetCalm => 'Respirar por 5 minutos';

  @override
  String get presetSleep => 'Na cama até as 23h';

  @override
  String get presetPhone => '30 minutos sem celular';

  @override
  String get appsChoose => 'Escolher apps';

  @override
  String appsChosenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count apps ou grupos escolhidos',
      one: '1 app ou grupo escolhido',
      zero: 'Nada escolhido ainda',
    );
    return '$_temp0';
  }

  @override
  String get appsSystemPickerBody =>
      'Seu iPhone vai pedir acesso ao Tempo de Uso e mostrar a própria lista. O Socius só sabe quantos você escolheu, nunca quais.';

  @override
  String get screenTimeDenied =>
      'O acesso ao Tempo de Uso está desativado, então seu companheiro ainda não consegue aparecer. Toque em Escolher apps de novo pra permitir.';

  @override
  String get interceptTitleGeneric => 'Antes de rolar a tela…';

  @override
  String interceptPassGranted(int minutes) {
    return 'Liberado por $minutes min. Volte pro app quando quiser.';
  }

  @override
  String get shieldSeeList => 'Ver minha lista';

  @override
  String get shieldOpenAnyway => 'Abrir assim mesmo';

  @override
  String shieldWaitHint(String seconds, String minutes) {
    return 'Respire. Toque de novo em ${seconds}s pra abrir por $minutes min.';
  }

  @override
  String get shieldNudgeTitle => 'Sua lista tá esperando';

  @override
  String get shieldNudgeBody => 'Mandou bem. Toque pra escolher algo de hoje.';

  @override
  String chatOpen(String name) {
    return 'Conversar com $name';
  }

  @override
  String get chatBack => 'Voltar pra hoje';

  @override
  String get chatSend => 'Enviar';

  @override
  String get chatClear => 'Limpar conversa';

  @override
  String chatEmptyTitle(String name) {
    return 'Oi, eu sou $name';
  }

  @override
  String get chatEmptyBody =>
      'Me diga o que anotar. Toque em uma para começar:';

  @override
  String get chatStarterPlan => 'Planejar meu dia';

  @override
  String get chatStarterUrge => 'Quero rolar a tela';

  @override
  String get chatStarterCheer => 'Como tô indo?';

  @override
  String chatThinking(String name) {
    return '$name está pensando';
  }

  @override
  String get chatErrorNetwork =>
      'Não consegui responder agora. Veja a conexão e tente de novo.';

  @override
  String get chatErrorKey =>
      'O servidor de IA recusou. Confira o endereço do servidor nos Ajustes.';

  @override
  String get chatOfflineReply =>
      'Não entendi essa. Digite @ para ver o que posso anotar, ou coloque na sua lista:';

  @override
  String get chatOfferAdd => 'Adicionar como tarefa';

  @override
  String chatActionAdded(String title) {
    return 'Adicionado: $title';
  }

  @override
  String chatActionDone(String title) {
    return 'Feito: $title';
  }

  @override
  String chatActionNote(String title) {
    return 'Nota salva: $title';
  }

  @override
  String get chatPlanEmpty =>
      'Sua lista tá vazia. Me conte uma coisinha que você prefere fazer em vez de rolar a tela e eu adiciono.';

  @override
  String get chatPlanIntro => 'Ainda falta fazer hoje:';

  @override
  String chatPlanFirst(String title) {
    return 'Comece por “$title”. Só os dois primeiros minutos.';
  }

  @override
  String get chatUrgeIntro =>
      'Essa vontade passa em poucos minutos. Solte o ar devagar, uma vez.';

  @override
  String chatUrgeTask(String title) {
    return 'Depois, dê dois minutos pra “$title”.';
  }

  @override
  String chatCheerLevel(int level, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'com uma sequência de $days dias',
      one: 'com uma sequência de 1 dia',
      zero: 'e hoje pode começar uma nova sequência',
    );
    return 'Você está no nível $level, $_temp0.';
  }

  @override
  String levelShort(int level) {
    return 'Nv $level';
  }

  @override
  String get levelRankSeed => 'Semente';

  @override
  String get levelRankSprout => 'Broto';

  @override
  String get levelRankBud => 'Botão';

  @override
  String get levelRankGardener => 'Jardineiro';

  @override
  String get levelRankKeeper => 'Guardião da floresta';

  @override
  String xpGain(int xp) {
    return '+$xp XP';
  }

  @override
  String levelUp(int level) {
    return 'Nível $level!';
  }

  @override
  String get settingsAiTitle => 'Companheiro com IA';

  @override
  String get settingsAiHelp =>
      'Seus dados ficam neste aparelho. Pra responder, suas mensagens e o que o companheiro precisa saber vão pra este servidor.';

  @override
  String petOpen(String name) {
    return 'Casa de $name';
  }

  @override
  String get petFeed => 'Alimentar';

  @override
  String petTreats(int count) {
    return 'Petiscos: $count';
  }

  @override
  String get petSectionCharacter => 'Personagem';

  @override
  String get petSectionOutfit => 'Visual';

  @override
  String get petSectionHome => 'Casa';

  @override
  String get petNone => 'Nada';

  @override
  String get petKindPebble => 'Pedrinha';

  @override
  String get petKindCat => 'Gato';

  @override
  String get petKindBunny => 'Coelho';

  @override
  String get petKindBear => 'Urso';

  @override
  String get petKindChick => 'Pintinho';

  @override
  String get accScarf => 'Cachecol';

  @override
  String get accBowTie => 'Gravata-borboleta';

  @override
  String get accGlasses => 'Óculos';

  @override
  String get accRibbon => 'Laço';

  @override
  String get accCrown => 'Coroa';

  @override
  String get accPartyHat => 'Chapéu de festa';

  @override
  String get homeTent => 'Barraca';

  @override
  String get homeMushroom => 'Casa cogumelo';

  @override
  String get homeCabin => 'Cabana';

  @override
  String missionItemsDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Termine $count coisas',
      one: 'Termine uma coisa',
    );
    return '$_temp0';
  }

  @override
  String rewardTreats(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count petiscos',
      one: '1 petisco',
    );
    return '$_temp0';
  }

  @override
  String interceptAttempt(int count) {
    return '$countª tentativa hoje';
  }

  @override
  String interceptLate(String name) {
    return 'Tá tarde. $name vai dormir, e você também podia.';
  }

  @override
  String get breatheIn => 'Inspire';

  @override
  String get breatheOut => 'Expire';

  @override
  String petSleeping(String name) {
    return '$name está dormindo. Até amanhã.';
  }

  @override
  String get appsSearch => 'Buscar apps';

  @override
  String get appsSectionTempting => 'Fáceis de perder tempo';

  @override
  String get appsSectionAll => 'Todos os outros apps';

  @override
  String appsGuarding(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vigiando $count apps',
      one: 'Vigiando 1 app',
    );
    return '$_temp0';
  }

  @override
  String get appsNoMatch => 'Nenhum app com esse nome.';

  @override
  String widgetOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $count coisas',
      one: 'Falta 1 coisa',
    );
    return '$_temp0';
  }

  @override
  String get widgetAllDone => 'Tudo feito por hoje';

  @override
  String get widgetEmpty => 'Nada planejado ainda';

  @override
  String get widgetAddHint => 'Toque pra adicionar uma coisinha.';

  @override
  String get widgetRest => 'Hora de descansar. O celular espera.';

  @override
  String widgetWalked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Saiu $count vezes hoje',
      one: 'Saiu uma vez hoje',
    );
    return '$_temp0';
  }

  @override
  String passTitle(String name) {
    return '$name está de olho na hora';
  }

  @override
  String passBody(String name) {
    return 'Quando o tempo acabar, $name volta.';
  }

  @override
  String get passChannel => 'Contagem após abrir assim mesmo';

  @override
  String get petKindPuppy => 'Cachorrinho';

  @override
  String get petKindFox => 'Raposa';

  @override
  String get petKindPenguin => 'Pinguim';

  @override
  String get petKindAxolotl => 'Axolote';

  @override
  String get petKindCloud => 'Nuvem';

  @override
  String get petKindGhost => 'Fantasma';

  @override
  String get petKindDrop => 'Gotinha';

  @override
  String get obEggTitle => 'Escolha um ovo';

  @override
  String get obEggBody =>
      'De cada um nasce um amigo diferente. Dá pra trocar quando quiser.';

  @override
  String get obEggCta => 'Chocar';

  @override
  String get obHatchTap => 'Toque no ovo';

  @override
  String obHatched(String kind) {
    return '$kind nasceu!';
  }

  @override
  String get obFocusAsk => 'Pra que você quer mais tempo?';

  @override
  String get obFocusBody => 'Escolha quantos quiser.';

  @override
  String get obAreaSleep => 'Dormir bem';

  @override
  String get obAreaMove => 'Mexer o corpo';

  @override
  String get obAreaLearn => 'Ler e aprender';

  @override
  String get obAreaFocus => 'Trabalhar com foco';

  @override
  String get obAreaPeople => 'Quem eu amo';

  @override
  String get obAreaRest => 'Descanso e calma';

  @override
  String get obPlanTitle => 'Um planinho pra começar';

  @override
  String get obPlanBody =>
      'Pequeno de propósito. Desmarque o que não quiser; dá pra mudar quando quiser.';

  @override
  String get obHabitWater => 'Beber um copo d’água';

  @override
  String get obHabitSleep => 'Largar o celular antes de dormir';

  @override
  String get obHabitMove => 'Caminhar 10 minutos';

  @override
  String get obHabitLearn => 'Ler 10 páginas';

  @override
  String get obHabitFocus => '25 minutos de foco no trabalho';

  @override
  String get obHabitPeople => 'Mandar mensagem pra quem amo';

  @override
  String get obHabitRest => 'Respirar devagar por um minuto';

  @override
  String obReadyTitle(String name) {
    return '$name está pronto';
  }

  @override
  String obReadyBody(String name) {
    return '$name nunca vai mandar notificações pra te puxar de volta. Só aparece quando você abre os apps que escolheu.';
  }

  @override
  String get settingsTheme => 'Aparência';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Escuro';

  @override
  String get settingsCompanion => 'Companheiro';

  @override
  String get settingsChangeLook => 'Personagem, visual e casa';

  @override
  String get settingsAiServer => 'Endereço do servidor';

  @override
  String memoriesTitle(String name) {
    return 'O que $name lembra';
  }

  @override
  String get memoriesEmpty =>
      'Nada ainda. O que você contar na conversa aparece aqui, e você pode apagar o que quiser.';

  @override
  String chatActionExpense(String title) {
    return 'Gasto anotado: $title';
  }

  @override
  String chatActionUpdated(String title) {
    return 'Alterado: $title';
  }

  @override
  String chatActionDeleted(String title) {
    return 'Excluído: $title';
  }

  @override
  String chatActionRemembered(String title) {
    return 'Vou lembrar: $title';
  }

  @override
  String chatActionForgot(String title) {
    return 'Esquecido: $title';
  }

  @override
  String get spendingTitle => 'Gastos';

  @override
  String get spendingToday => 'Gasto hoje';

  @override
  String get spendingHint => 'café 4,50';

  @override
  String get spendingAdd => 'Anotar gasto';

  @override
  String get spendingNeedAmount => 'Escreva o que foi e quanto';

  @override
  String get spendingEmptyTitle => 'Nada anotado este mês';

  @override
  String get spendingEmptyBody =>
      'Digite o que comprou e quanto, em uma linha.';

  @override
  String get catFood => 'Comida e bebida';

  @override
  String get catTransport => 'Transporte';

  @override
  String get catShopping => 'Compras';

  @override
  String get catBills => 'Contas';

  @override
  String get catFun => 'Lazer';

  @override
  String get catHealth => 'Saúde';

  @override
  String get catOther => 'Outros';

  @override
  String get walletTitle => 'Carteira';

  @override
  String get walletEmptyTitle => 'Sua carteira tá vazia';

  @override
  String get walletEmptyBody =>
      'Guarde aqui fotos de documentos, ingressos ou anotações e ache pelo nome.';

  @override
  String get walletCamera => 'Tirar foto';

  @override
  String get walletGallery => 'Escolher foto';

  @override
  String get walletNameLabel => 'Dê um nome à foto';

  @override
  String get walletNameHint => 'RG, frente';

  @override
  String get walletSearch => 'Buscar por nome';

  @override
  String get walletDeleteQuestion =>
      'Excluir esta foto da carteira? Não dá pra recuperar.';

  @override
  String get walletPrivate =>
      'As fotos ficam neste app, neste celular. Nunca são enviadas pra IA.';

  @override
  String get sectionToday => 'Hoje';

  @override
  String get tagTodo => 'Tarefa';

  @override
  String get voiceStart => 'Falar';

  @override
  String get voiceListening => 'Ouvindo…';

  @override
  String get voiceTapToSpeak => 'Toque no microfone pra falar';

  @override
  String get voiceAutoSend => 'Envia sozinho quando você para de falar';

  @override
  String get voiceStop => 'Parar de ouvir';

  @override
  String get voiceUnavailable =>
      'A entrada por voz não está disponível. Veja a permissão do microfone.';

  @override
  String get settingsCurrency => 'Moeda';

  @override
  String get settingsCalendar => 'Calendário';

  @override
  String get settingsLunar => 'Mostrar a data lunar';

  @override
  String lunarDate(int day, String month) {
    return '$day/$month lunar';
  }

  @override
  String lunarLeapMonth(int month) {
    return '$month (bissexto)';
  }

  @override
  String get expensePhotoAdd => 'Adicionar foto';

  @override
  String get expensePhotoRemove => 'Remover foto';

  @override
  String get expenseScan => 'Escanear conta';

  @override
  String get expenseScanning => 'Lendo a conta…';

  @override
  String get expenseScanFailed => 'Não deu pra ler o total. Digite você.';

  @override
  String get expenseScanNoServer =>
      'Pra escanear, precisa do companheiro com IA. Conecte nos Ajustes.';

  @override
  String get expenseScanError =>
      'Não deu pra falar com a IA. A foto continua anexada.';

  @override
  String get spendingDayEmpty => 'nenhum gasto';

  @override
  String get composerShortcuts => 'Atalhos';

  @override
  String get chatNewDay => 'Hoje · uma conversa nova começa a cada dia';

  @override
  String get voiceNoSpeech => 'Não ouvi nada. Tente de novo.';

  @override
  String get voiceNoPermission =>
      'O microfone não está permitido. Ative nos ajustes do celular.';

  @override
  String get voiceLanguage =>
      'Este celular ainda não reconhece voz neste idioma.';

  @override
  String get voiceNetwork => 'O reconhecimento de voz precisa de internet.';

  @override
  String get walletCardLocal => 'Só neste celular';

  @override
  String get settingsScene => 'Cenário';

  @override
  String get sceneAuto => 'Automático';

  @override
  String get sceneHills => 'Colinas verdes';

  @override
  String get sceneRice => 'Arrozais';

  @override
  String get sceneBeach => 'Praia';

  @override
  String get sceneMountains => 'Montanhas';

  @override
  String get sceneCity => 'Cidade';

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
      zero: 'Nenhuma foto ainda',
    );
    return '$_temp0';
  }

  @override
  String get summaryMinutesLabel => 'minutos abertos';

  @override
  String get alarmChip => 'Alarme';

  @override
  String get alarmBody => 'Toca até fazeres o que escolheste em baixo.';

  @override
  String get alarmChannelName => 'Alarmes';

  @override
  String get alarmDone => 'Você acordou. Mandou bem!';

  @override
  String get alarmContinue => 'Começar o dia';

  @override
  String get alarmWrong => 'Essa não. Tenta outra vez.';

  @override
  String get repeatEveryDay => 'Todo dia';

  @override
  String get repeatRestDays => 'Toque numa data pra folgar nela';

  @override
  String get focusTitle => 'Foco';

  @override
  String get focusStart => 'Começar';

  @override
  String get focusStop => 'Parar';

  @override
  String get focusStopQuestion => 'Parar esta sessão?';

  @override
  String get focusAgain => 'Mais uma';

  @override
  String get focusLeftTitle => 'A sessão acabou antes';

  @override
  String get focusPrinciple =>
      'Sair pra outro app por mais de 15 segundos encerra a sessão. Bloquear o celular pode. Os apps pausados ficam fechados até o tempo acabar.';

  @override
  String interceptWaitClock(String time) {
    return 'Espere $time';
  }

  @override
  String interceptMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String alarmHint(int count) {
    return '$count respostas certas param o alarme';
  }

  @override
  String repeatRestCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias de folga',
      one: '1 dia de folga',
    );
    return '$_temp0';
  }

  @override
  String focusMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String focusDoneTitle(int minutes) {
    return '$minutes minutos de foco, feito';
  }

  @override
  String focusToday(int sessions, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      sessions,
      locale: localeName,
      other: '$sessions sessões',
      one: '1 sessão',
    );
    return 'Hoje: $_temp0 · $minutes min';
  }

  @override
  String get awakeTitle => 'Já levantou?';

  @override
  String get awakeBody =>
      'Toque pra dizer que sim. Senão o alarme toca de novo em 2 minutos.';

  @override
  String get awakeAction => 'Levantei';

  @override
  String get alarmTest => 'Testar';

  @override
  String get alarmTestBanner => 'Só a experimentar · nada toca';

  @override
  String get alarmEmergency => 'Emergência: segure por 5 segundos';

  @override
  String get alarmAskLater =>
      'Em 5 minutos vou perguntar se você levantou mesmo.';

  @override
  String get settingsLimits => 'Limites e alarmes';

  @override
  String get settingsOpenLimit =>
      'Vezes por dia que dá pra abrir apps pausados';

  @override
  String get settingsOpenLimitOff => 'Sem limite';

  @override
  String get settingsAskAwake => 'Perguntar de novo após o alarme';

  @override
  String get settingsAskAwakeHint =>
      'Depois de 5 minutos: \"Já levantou?\" Sem resposta, o alarme toca mais uma vez.';

  @override
  String interceptTimeUp(int minutes) {
    return 'Seus $minutes minutos acabaram';
  }

  @override
  String interceptLimitReached(int count) {
    return 'Aberto $count vezes hoje, o limite que você definiu. Até amanhã.';
  }

  @override
  String get interceptFocusing => 'Em sessão de foco';

  @override
  String get interceptFocusTitle => 'Este app abre quando sua sessão acabar';

  @override
  String get interceptBackToFocus => 'Voltar ao foco';

  @override
  String get calendarTitle => 'Calendário';

  @override
  String get calendarAdd => 'Adicionar data pra lembrar';

  @override
  String get calendarUpcoming => 'Vem aí';

  @override
  String get calendarNothing =>
      'Nada aqui ainda. Toque em + pra adicionar uma data pra lembrar.';

  @override
  String get calendarNoJournal => 'Nada foi anotado neste dia.';

  @override
  String calendarSpent(String amount) {
    return 'Gasto: $amount';
  }

  @override
  String calendarFocus(int minutes) {
    return '$minutes min de foco';
  }

  @override
  String get eventTitleHint => 'O que é? Homenagem ao vovô, um aniversário…';

  @override
  String get eventSolar => 'Solar';

  @override
  String get eventLunar => 'Lunar';

  @override
  String get eventDay => 'Dia';

  @override
  String get eventMonth => 'Mês';

  @override
  String get eventYearly => 'Todo ano';

  @override
  String get eventRemind => 'Me lembrar';

  @override
  String get eventRemindOnDay => 'No dia';

  @override
  String eventRemindDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dias antes',
      one: '1 dia antes',
    );
    return '$_temp0';
  }

  @override
  String get eventTime => 'Hora';

  @override
  String get eventToday => 'Hoje';

  @override
  String get eventTomorrow => 'Amanhã';

  @override
  String eventInDays(int days) {
    return 'em $days dias';
  }

  @override
  String chatActionEvent(String label) {
    return 'No calendário: $label';
  }

  @override
  String interceptEmergency(int left) {
    String _temp0 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other: 'Emergência · restam $left hoje',
      one: 'Emergência · resta 1 hoje',
    );
    return '$_temp0';
  }

  @override
  String get interceptEmergencyTitle => 'Usar um passe de emergência?';

  @override
  String interceptEmergencyBody(int minutes, int left) {
    return 'Passes de emergência restantes hoje: $left. Abre na hora por $minutes minutos.';
  }

  @override
  String get interceptEmergencyConfirm => 'Abrir agora';

  @override
  String interceptOpenShort(int minutes) {
    return 'Abrir $minutes min';
  }

  @override
  String get interceptEmergencyAdvice =>
      'É urgente mesmo? Quase tudo pode esperar cinco minutos.|Cada atalho facilita o próximo. Tente não virar hábito.|Você criou essa pausa por um motivo. Só pule se precisar mesmo.|Você de amanhã ia preferir que você esperasse.|Essa porta é pra emergência de verdade, não pro tédio.|Tente esperar: passa mais rápido do que parece.';

  @override
  String get settingsStrictness => 'Rigidez';

  @override
  String settingsStrictnessHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count passes de emergência por dia abrem um app pausado na hora.',
      one: '1 passe de emergência por dia abre um app pausado na hora.',
      zero: 'Sem passe de emergência: toda abertura espera.',
    );
    return '$_temp0';
  }

  @override
  String get strictnessGentle => 'Leve';

  @override
  String get strictnessBalanced => 'Médio';

  @override
  String get strictnessStrict => 'Rígido';

  @override
  String get strictnessLocked => 'Travado';

  @override
  String get undo => 'Desfazer';

  @override
  String deleteQuestion(String title) {
    return 'Excluir “$title”?';
  }

  @override
  String eventDeleted(String title) {
    return '“$title” excluído';
  }

  @override
  String get calendarAddToDay => 'Adicionar a este dia';

  @override
  String get calendarHoldHint => 'Segure um dia pra adicionar algo';

  @override
  String get eventTitleLabel => 'Nome';

  @override
  String get eventYear => 'Ano';

  @override
  String get eventAllDay => 'Dia todo';

  @override
  String get eventOtherTime => 'Outro';

  @override
  String get eventPassed => 'Esse dia já passou';

  @override
  String get eventPresetMemorial => 'Homenagem';

  @override
  String get eventPresetBirthday => 'Aniversário';

  @override
  String get eventPresetAnniversary => 'Comemoração';

  @override
  String get eventPresetAppointment => 'Compromisso';

  @override
  String get walletScreenTitle => 'Carteira';

  @override
  String get walletMoneyTab => 'Dinheiro';

  @override
  String get walletPapersTab => 'Documentos';

  @override
  String get chatMenu => 'Menu da conversa';

  @override
  String get chatHistory => 'Conversas anteriores';

  @override
  String get chatHistoryEmpty =>
      'Nenhuma conversa anterior ainda. A conversa de cada dia fica guardada aqui a partir de amanhã.';

  @override
  String get chatSettings => 'Ajustes';

  @override
  String get walletEditPhoto => 'Cortar e girar';

  @override
  String get chatThinkingWords =>
      'Pensando|Matutando|Cozinhando|Refletindo|Coando ideias|Mexendo|Bolando|Fuçando|Apurando|Ligando os pontos';

  @override
  String get walletLocked => 'Documentos bloqueados';

  @override
  String get walletUnlock => 'Desbloquear';

  @override
  String get walletUnlockTitle => 'Desbloqueie seus documentos';

  @override
  String get voiceMute => 'Parar de ler em voz alta';

  @override
  String get voiceUnmute => 'Ler respostas em voz alta';

  @override
  String get tourDay => 'Seu dia';

  @override
  String get tourDayBody => 'Tarefas e pequenos hábitos numa lista só.';

  @override
  String get tourScroll => 'Role menos';

  @override
  String get tourScrollBody => 'Uma pausa antes dos apps que comem seu tempo.';

  @override
  String get tourMoney => 'Dinheiro e datas';

  @override
  String get tourMoneyBody =>
      'Anote o que gasta. Não perca nenhum dia importante.';

  @override
  String get tourChat => 'Uma linha basta';

  @override
  String get tourChatBody =>
      'Digite ou diga “café 8 reais” ou “ligar para a mãe 9h” e pronto.';

  @override
  String obTrialTitle(int days) {
    return '$days dias, tudo liberado';
  }

  @override
  String get obTrialBody => 'Sem cartão. Nada é cobrado sozinho.';

  @override
  String obTrialCta(int days) {
    return 'Começar meus $days dias grátis';
  }

  @override
  String obTrialThen(String price) {
    return 'Depois, a partir de $price por mês. Ver planos';
  }

  @override
  String get trialToday => 'Hoje';

  @override
  String get trialTodayBody => 'Tudo liberado.';

  @override
  String trialDay(int day) {
    return 'Dia $day';
  }

  @override
  String get trialNoteBody => 'Um aviso discreto no app. Sem notificação.';

  @override
  String get trialEndBody =>
      'Escolha um plano pra continuar, ou pare por aqui.';

  @override
  String get planTitle => 'Seu plano';

  @override
  String get planPro => 'Socius Pro';

  @override
  String get planProBody => 'Valeu! Tudo liberado.';

  @override
  String planTrialLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Restam $count dias grátis',
      one: 'Último dia grátis',
      zero: 'Os dias grátis acabaram',
    );
    return '$_temp0';
  }

  @override
  String get planTrialBody =>
      'Tudo fica liberado até lá. Escolha um plano quando quiser.';

  @override
  String get planTrialOver => 'Seus dias grátis acabaram';

  @override
  String planTrialOverBody(String name) {
    return 'Tudo o que guardou continua aqui para ver. Escolha um plano para adicionar mais e pôr $name de novo à frente das suas apps.';
  }

  @override
  String get planYearly => 'Anual';

  @override
  String get planMonthly => 'Mensal';

  @override
  String planPerYear(String price) {
    return '$price por ano';
  }

  @override
  String planPerMonth(String price) {
    return '$price por mês';
  }

  @override
  String planSave(int percent) {
    return 'Economize $percent%';
  }

  @override
  String get planContinueYearly => 'Continuar com o anual';

  @override
  String get planContinueMonthly => 'Continuar com o mensal';

  @override
  String get planRenewNote =>
      'Renova até você cancelar. Cancele quando quiser na loja.';

  @override
  String get planRestore => 'Restaurar compras';

  @override
  String get planRestoreNone => 'Nenhuma compra encontrada nesta conta.';

  @override
  String get planStoreUnavailable => 'A loja não está disponível agora.';

  @override
  String get planFailed => 'A compra não foi concluída. Nada foi cobrado.';

  @override
  String get planSeePlans => 'Ver planos';

  @override
  String get quickNoticeTitle => 'Nota rápida';

  @override
  String get quickNoticeBody =>
      'Digite “café 8 reais” ou “ligar para a mãe amanhã 9h”';

  @override
  String get quickNoticeAction => 'Escrever';

  @override
  String get quickNoticeHint => 'Gasto ou tarefa';

  @override
  String get settingsQuickNotice => 'Nota rápida nas notificações';

  @override
  String get settingsQuickNoticeHint =>
      'Uma linha fixa e discreta para anotar um gasto ou uma tarefa sem abrir o app.';

  @override
  String get chatQuickNoted => 'Anotado.';

  @override
  String get settingsGeneral => 'Geral';

  @override
  String get settingsLook => 'Aparência';

  @override
  String get itemDay => 'Dia';

  @override
  String get chatQuickKept =>
      'Não consigo me conectar agora. Guardei isto e vejo assim que voltar.';

  @override
  String levelOpens(int count) {
    return 'Aberturas por dia: $count';
  }

  @override
  String get levelOpensNone => 'Aberturas por dia: sem limite';

  @override
  String levelFirstWait(String time) {
    return 'Primeira espera: $time';
  }

  @override
  String levelPasses(int count) {
    return 'Aberturas urgentes por dia: $count';
  }

  @override
  String get levelWaitGrows => 'Cada abertura aumenta a próxima espera.';

  @override
  String dodgeRemoveWarning(String app) {
    return '$app saiu da lista. Se voltar em menos de um dia, suas esperas dobram.';
  }

  @override
  String dodgeCaught(String app, int factor) {
    return '$app voltou à lista depois de uma pausa. Esperas ×$factor por 24 horas.';
  }

  @override
  String interceptPenalty(int factor) {
    return 'Esperas ×$factor por enquanto: um app pausado foi tirado da lista e colocado de volta.';
  }

  @override
  String get noticesTitle => 'Notificações';

  @override
  String get noticesEmpty => 'Nada de novo.';

  @override
  String get noticesClear => 'Limpar tudo';

  @override
  String noticeDodgeTitle(int factor) {
    return 'Esperas ×$factor';
  }

  @override
  String noticeDodgeBody(String app) {
    return '$app foi tirado da lista e colocado de volta. As esperas ficam mais longas por 24 horas.';
  }

  @override
  String get noticeQuickImportedTitle => 'Salvo pela notificação';

  @override
  String get noticeQuickReviewedTitle => 'Linhas offline conferidas';

  @override
  String noticeLines(int count) {
    return 'Linhas: $count';
  }

  @override
  String get appsHistory => 'Histórico da lista';

  @override
  String appsHistoryAdded(String app) {
    return '$app adicionado';
  }

  @override
  String appsHistoryRemoved(String app) {
    return '$app removido';
  }

  @override
  String appsHistoryCount(int count) {
    return 'Itens pausados mudaram para $count';
  }

  @override
  String get itemLate => 'Atrasado';

  @override
  String get todayDone => 'Concluído';

  @override
  String get appsGuardingNone => 'Nenhum app escolhido ainda';

  @override
  String get appsGuardingHint =>
      'Ative os apps que tomam seu tempo. Eles aparecem aqui; toque em um para remover.';

  @override
  String get settingsSounds => 'Sons';

  @override
  String get planHeroTitle => 'Recupere seu tempo das redes sociais';

  @override
  String get planHeroPause =>
      'Uma pausa antes de cada abertura, para você escolher em vez de entrar no automático';

  @override
  String get planHeroLimit =>
      'Um limite diário de aberturas, com esperas que crescem a cada vez';

  @override
  String get planHeroLevels => 'Quatro níveis de rigor, do suave ao bloqueado';

  @override
  String get planStatWalks => 'vezes que você desistiu';

  @override
  String get planStatQuiet => 'dias sem rolar';

  @override
  String get planAlso =>
      'Também inclui: tarefas, hábitos, gastos, calendário e notas.';

  @override
  String get chatErrorLimit =>
      'Minhas respostas com IA acabaram por enquanto. Linhas com @ continuam funcionando.';

  @override
  String get chatErrorLimitPlans => 'Ver planos para ter mais';

  @override
  String get chatErrorEmpty =>
      'Não consegui responder. Tente dizer de outra forma.';

  @override
  String get expenseNote => 'O que foi';

  @override
  String get expenseAmount => 'Valor';

  @override
  String get planPending =>
      'O pagamento está à espera de confirmação. O Pro abre sozinho quando for concluído.';

  @override
  String get planLoading => 'A obter os preços da loja…';

  @override
  String get planPricesFailed =>
      'Não foi possível carregar os preços. Verifique a ligação e tente de novo.';

  @override
  String get planRetry => 'Tentar de novo';

  @override
  String get planTerms => 'Termos';

  @override
  String get planPrivacy => 'Privacidade';

  @override
  String get planManage => 'Gerir ou cancelar o plano';

  @override
  String planStartFree(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Começar $n dias grátis',
      one: 'Começar 1 dia grátis',
    );
    return '$_temp0';
  }

  @override
  String get planPopular => 'Mais popular';

  @override
  String planNoteTrial(int n, String date, String price) {
    return '$n dias grátis. Primeira cobrança em $date: $price. Renova até você cancelar. Cancele quando quiser na loja.';
  }

  @override
  String planNoteNow(String price) {
    return 'Primeira cobrança hoje: $price. Renova até você cancelar. Cancele quando quiser na loja.';
  }

  @override
  String get planSoFar => 'O que você já conquistou';

  @override
  String get planStatDone => 'coisas feitas';

  @override
  String get planStatBlooms => 'dias em flor';

  @override
  String obOfferTitleApps(String name, String apps) {
    return '$name vai ajudar você a passar menos tempo em $apps e a dar conta do seu dia';
  }

  @override
  String obOfferTitle(String name) {
    return '$name vai ajudar você a passar menos tempo no celular e a dar conta do seu dia';
  }

  @override
  String obOfferTwo(String first, String second) {
    return '$first e $second';
  }

  @override
  String get obOfferFree => 'Hoje: grátis';

  @override
  String obOfferCharge(String date) {
    return '$date: primeira cobrança';
  }

  @override
  String obOfferNote(int day) {
    return 'Dia $day: um aviso no app';
  }

  @override
  String obOfferChoose(int day) {
    return 'Dia $day: escolha um plano ou pare';
  }

  @override
  String get alarmMissionTitle => 'Como desligar';

  @override
  String get alarmMissionBody =>
      'Escolhe o que fazes antes de o alarme se calar. Se não gostas de desafios, escolhe o fácil.';

  @override
  String get missionHold => 'Manter premido';

  @override
  String missionHoldBody(int seconds) {
    return 'Mantém um botão grande premido durante $seconds segundos. Sem ter de pensar.';
  }

  @override
  String get missionShake => 'Agitar o telemóvel';

  @override
  String missionShakeBody(int count) {
    return 'Agita-o $count vezes.';
  }

  @override
  String get missionSteps => 'Andar';

  @override
  String missionStepsBody(int count) {
    return 'Dá $count passos com o telemóvel na mão.';
  }

  @override
  String get missionMatch => 'Encontrar a imagem';

  @override
  String missionMatchBody(int count) {
    return 'Toca na imagem igual, $count vezes. Sem números nem palavras.';
  }

  @override
  String get missionMath => 'Contas';

  @override
  String missionMathBody(int count) {
    return 'Resolve $count contas. Escolhe a dificuldade.';
  }

  @override
  String get missionMathEasy => 'Fácil';

  @override
  String get missionMathMedium => 'Médio';

  @override
  String get missionMathHard => 'Difícil';

  @override
  String get missionScan => 'Ler um código';

  @override
  String get missionScanBody =>
      'Lê um código de barras ou QR que escolheste, como o da pasta de dentes. Funciona sem internet.';

  @override
  String get missionScanChoose => 'Escolher o código';

  @override
  String get missionScanChange => 'Mudar o código';

  @override
  String get missionScanSaved => 'Código guardado';

  @override
  String get missionScanPrompt =>
      'Aponta a câmara para o código de barras ou QR que queres usar.';

  @override
  String get missionScanNoCamera =>
      'Não é possível usar a câmara. Permite-a nas definições do telemóvel ou escolhe outra forma.';

  @override
  String get missionTry => 'Experimentar';

  @override
  String get alarmHoldButton => 'Manter para parar';

  @override
  String get alarmHoldHint => 'Mantém o dedo no botão até o anel ficar cheio';

  @override
  String get alarmShakeHint => 'Agita o telemóvel';

  @override
  String get alarmStepsHint => 'Levanta-te e anda';

  @override
  String get alarmMatchHint => 'Toca na imagem igual';

  @override
  String get alarmScanHint => 'Lê o código que escolheste';

  @override
  String get alarmScanWrong => 'Esse é outro código';

  @override
  String get alarmCantDo => 'Agora não consigo';

  @override
  String get alarmFallback => 'Mudou para encontrar imagens.';

  @override
  String get alarmEased => 'Ficou um pouco mais fácil.';

  @override
  String alarmCount(int done, int total) {
    return '$done de $total';
  }

  @override
  String get alarmRepeatNote =>
      'Neste iPhone, o alarme avisa-te várias vezes seguidas em vez de tocar sem parar.';

  @override
  String get settingsAlarmMission => 'Desligar alarmes';

  @override
  String get wakeTitle => 'Levantar';

  @override
  String wakeStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias seguidos a levantar a horas',
      one: '1 dia a levantar a horas',
      zero: 'Ainda não há dias a levantar a horas',
    );
    return '$_temp0';
  }

  @override
  String get wakeEmpty => 'Os alarmes a que responderes aparecem aqui.';

  @override
  String wakeUpIn(String time) {
    return 'A pé em $time';
  }

  @override
  String get wakeEmergency => 'Parado por emergência';

  @override
  String get obAlarmTitle => 'Como queres desligar os alarmes?';

  @override
  String get obAlarmBody =>
      'O alarme toca até fazeres uma pequena coisa. Escolhe o que te convém; podes mudar quando quiseres.';

  @override
  String get widgetSpendToday => 'Hoje';

  @override
  String get widgetSpendMonth => 'Este mês';

  @override
  String get widgetQuickExpense => 'Despesa';

  @override
  String get widgetQuickTodo => 'Tarefa';

  @override
  String get widgetQuickVoice => 'Falar';

  @override
  String journeyTitle(String name) {
    return 'As viagens de $name';
  }

  @override
  String journeyHomeHint(String name) {
    return 'Acaba a lista de hoje ou faz a planta florescer e $name parte em viagem.';
  }

  @override
  String journeyDoneToday(String name) {
    return '$name já saiu hoje. Amanhã há outra viagem.';
  }

  @override
  String journeyAway(String name, String time) {
    return '$name foi passear. Volta às $time com uma história para você';
  }

  @override
  String journeyBack(String name) {
    return '$name voltou com uma história';
  }

  @override
  String get journeyHear => 'Ouvir a história';

  @override
  String journeyFound(String name, String thing) {
    return '$name trouxe: $thing';
  }

  @override
  String get journeyJustListen => 'Só ouvir';

  @override
  String get journeyStageBaby => 'Bebé';

  @override
  String get journeyStageSmall => 'Pequenino';

  @override
  String get journeyStageBig => 'Grandinho';

  @override
  String get journeyStageGrown => 'Adulto';

  @override
  String journeyGrow(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mais $count viagens e $name cresce',
      one: 'Mais 1 viagem e $name cresce',
    );
    return '$_temp0';
  }

  @override
  String journeyGrownUp(String name) {
    return '$name já cresceu tudo';
  }

  @override
  String journeyTrips(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count viagens',
      one: '1 viagem',
      zero: 'Ainda sem viagens',
    );
    return '$_temp0';
  }

  @override
  String get traitCurious => 'Curioso';

  @override
  String get traitCalm => 'Calmo';

  @override
  String get traitPlayful => 'Brincalhão';

  @override
  String get traitCaring => 'Atencioso';

  @override
  String get traitBrave => 'Corajoso';

  @override
  String get journeyCharacter => 'Personalidade';

  @override
  String journeyCharacterEmpty(String name) {
    return 'Responde às perguntas de $name e a sua personalidade ganha forma.';
  }

  @override
  String journeyBook(int count, int total) {
    return 'Achados · $count de $total';
  }

  @override
  String get journeyUnknown => 'Ainda por encontrar';

  @override
  String journeyEnergy(int count, int max) {
    return 'Refeições para o caminho · $count de $max';
  }

  @override
  String journeyEnergyHint(String name) {
    return 'Bem alimentado, $name vai mais longe e encontra coisas mais raras.';
  }

  @override
  String get tale0 =>
      'Segui uma fila de formigas até ao formigueiro. Carregam coisas dez vezes maiores do que elas e nunca se queixam.';

  @override
  String get tale1 =>
      'Sentei-me junto ao lago até uma rã confiar em mim e sentar-se também. Nem uma palavra. Foi perfeito.';

  @override
  String get tale2 =>
      'O vento virou-me ao contrário e perdi-me um bocado. Depois vi a nossa colina e ficou tudo bem.';

  @override
  String get tale3 =>
      'Encontrei um caracol que ia para o mesmo lado. Fizemos uma corrida. Não digo quem ganhou.';

  @override
  String get tale4 =>
      'Choveu, por isso esperei debaixo de uma folha grande a ouvir. A chuva soa diferente em cada folha.';

  @override
  String get tale5 =>
      'Subi à rocha mais alta que encontrei. Lá de cima, um dia inteiro parece pequeno e possível.';

  @override
  String get tale6 =>
      'Um pássaro ensinou-me três notas da sua canção. Pratiquei o caminho todo até casa.';

  @override
  String get tale7 =>
      'Encontrei um sítio com erva tão fofa que quase adormeci. Guardo-o para to mostrar um dia.';

  @override
  String get tale8 =>
      'Ajudei um escaravelho a pôr-se de pé. Foi-se embora sem agradecer, mas não faz mal.';

  @override
  String get tale9 =>
      'Estive a ver as nuvens, e uma era igualzinha a ti quando acabas a tua lista.';

  @override
  String get tale10 =>
      'Atravessei o ribeiro pelas pedras. A terceira abanava. Fui na mesma.';

  @override
  String get tale11 =>
      'Caminhei até a luz ficar dourada, e depois só queria voltar para casa e contar-te.';

  @override
  String get find0 => 'Um seixo liso do rio';

  @override
  String get find1 => 'Uma pena';

  @override
  String get find2 => 'Uma bolota';

  @override
  String get find3 => 'Um trevo de quatro folhas';

  @override
  String get find4 => 'Uma concha';

  @override
  String get find5 => 'Uma pinha';

  @override
  String get find6 => 'Um botão vermelho';

  @override
  String get find7 => 'Uma flor seca';

  @override
  String get find8 => 'Uma lanterna minúscula';

  @override
  String get find9 => 'Um mapa sem um dos cantos';

  @override
  String get find10 => 'Uma pedra em forma de estrela';

  @override
  String get find11 => 'Um frasco de névoa da manhã';

  @override
  String get find12 => 'Um sininho de prata';

  @override
  String get find13 => 'Uma folha transformada em pedra';

  @override
  String get find14 => 'Uma bússola que aponta para casa';

  @override
  String get find15 => 'Um berlinde com uma galáxia lá dentro';

  @override
  String get ask0 =>
      'Quando encontras um caminho desconhecido, segues ou paras para olhar primeiro?';

  @override
  String get ask0a => 'Seguir';

  @override
  String get ask0b => 'Parar e olhar';

  @override
  String get ask1 =>
      'O que torna um bom dia ainda melhor: um jogo tonto ou fazer algo bom por alguém?';

  @override
  String get ask1a => 'Um jogo tonto';

  @override
  String get ask1b => 'Algo bom';

  @override
  String get ask2 =>
      'Quando algo mete um bocadinho de medo, avanças na mesma ou esperas até te sentires bem?';

  @override
  String get ask2a => 'Avançar';

  @override
  String get ask2b => 'Esperar um pouco';

  @override
  String get ask3 => 'Com uma hora livre, aprendias algo novo ou só brincavas?';

  @override
  String get ask3a => 'Aprender algo';

  @override
  String get ask3b => 'Só brincar';

  @override
  String get ask4 =>
      'Um amigo está num dia mau. Ficas por perto ou vais resolver o problema?';

  @override
  String get ask4a => 'Ficar perto';

  @override
  String get ask4b => 'Ir resolver';

  @override
  String get ask5 =>
      'Como gostas dos teus serões: calmos ou cheios de diversão?';

  @override
  String get ask5a => 'Calmos';

  @override
  String get ask5b => 'Divertidos';

  @override
  String get guardOffTitle => 'A pausa das apps parou';

  @override
  String get guardOffBody =>
      'A permissão foi desligada. Toca para a voltar a ligar.';

  @override
  String get reminderNoPermission =>
      'Guardado, mas as notificações desta app estão desligadas e o lembrete não pode tocar. Liga-as nas definições do telemóvel.';

  @override
  String get widgetGuardTitle => 'Redes sociais hoje';

  @override
  String get widgetGuardSaved => 'poupado';

  @override
  String get widgetGuardWaited => 'esperado';

  @override
  String get widgetGuardWalks => 'desistências';

  @override
  String get widgetGuardOpens => 'aberturas';

  @override
  String get widgetUnitMin => ' min';

  @override
  String get widgetUnitHour => ' h';

  @override
  String progressLess(String time) {
    return '$time a menos que ontem a esta hora';
  }

  @override
  String progressMore(String time) {
    return '$time a mais que ontem a esta hora';
  }

  @override
  String get progressSame => 'Igual a ontem a esta hora';

  @override
  String get rewardNewOutfit => 'Novo visual';

  @override
  String get rewardNewHome => 'Casa nova';

  @override
  String get rewardTreatsEarned => 'Petiscos ganhos';

  @override
  String rewardGrew(String name) {
    return '$name cresceu';
  }

  @override
  String rewardOutfitUse(String name) {
    return '$name já pode usar. Troque quando quiser no quarto.';
  }

  @override
  String rewardHomeUse(String name) {
    return 'Agora fica no jardim de $name, na tela inicial do app também.';
  }

  @override
  String rewardTreatsUse(String name) {
    return 'Os petiscos são a comida de $name. Bem alimentado, sai em viagens e cresce.';
  }

  @override
  String rewardGrewUse(String name) {
    return 'Cada viagem deixa $name um pouco maior.';
  }

  @override
  String get rewardWear => 'Usar agora';

  @override
  String get rewardMoveIn => 'Mudar-se';

  @override
  String rewardFeed(String name) {
    return 'Alimentar $name';
  }

  @override
  String get rewardNice => 'Legal!';

  @override
  String get settingsLiveDay => 'Hoje na Dynamic Island';

  @override
  String get settingsLiveDayHint =>
      'Mantém o que te falta hoje no ecrã bloqueado e na Dynamic Island, com botões para anotar uma despesa ou adicionar uma tarefa.';

  @override
  String liveFocusBody(String name) {
    return 'Pousa o telemóvel. $name está de vigia.';
  }

  @override
  String get liveFocusDone => 'Sessão terminada';

  @override
  String shieldLimitReached(String count) {
    return 'Já usaste as $count aberturas de hoje. Volta a abrir amanhã.';
  }

  @override
  String get liveTick => 'Feito';

  @override
  String journeyWidgetAway(String name) {
    return '$name anda a explorar';
  }

  @override
  String get alarmKitTitle => 'Hora de levantar';

  @override
  String get alarmKitOpen => 'Desligar no Socius';

  @override
  String get alarmKitUsage =>
      'O Socius toca os teus alarmes mesmo com o telemóvel em silêncio ou num modo de concentração.';

  @override
  String get settingsDataTitle => 'Os teus dados';

  @override
  String get settingsExport => 'Exportar os meus dados';

  @override
  String get settingsExportHint =>
      'Um ficheiro com a tua lista, notas, despesas e calendário, para guardares ou levares para outro lado.';

  @override
  String get settingsDelete => 'Eliminar todos os meus dados';

  @override
  String get settingsDeleteHint =>
      'Remove tudo o que esta app guarda neste telemóvel.';

  @override
  String get settingsDeleteQuestion => 'Eliminar tudo?';

  @override
  String get settingsDeleteBody =>
      'A tua lista, notas, despesas, calendário, jardim e companheiro são removidos deste telemóvel. Não é possível anular. Um plano pago não é cancelado com isto.';

  @override
  String get settingsDeleteConfirm => 'Eliminar tudo';

  @override
  String get settingsDeleteDone =>
      'Está tudo eliminado. Fecha a app e volta a abri-la para começares de novo.';

  @override
  String get settingsSupport => 'Contactar o apoio';

  @override
  String settingsVersion(String version) {
    return 'Versão $version';
  }

  @override
  String get expenseDeleted => 'Despesa eliminada';

  @override
  String get homeAllNotes => 'Todas as notas';

  @override
  String get notesSearchHint => 'Pesquisar notas';

  @override
  String get notesEmpty => 'Ainda não há notas.';

  @override
  String get notesNoMatch => 'Nada corresponde.';

  @override
  String get noteDeleted => 'Nota eliminada';

  @override
  String get iconNames =>
      'Água|Livro|Caminhada|Corrida|Calma|Sono|Menos celular|Comida|Patinha|Coelho|Pássaro|Abelha|Folha|Sol|Coração|Estrela|Estudo|Escrita|Trabalho|Programação|Música|Arte|Bicicleta|Academia|Limpeza|Compras|Ligação|Remédio';

  @override
  String get blockWindows => 'Horas tranquilas';

  @override
  String get blockWindowsNeedApps =>
      'Escolha pelo menos um app primeiro. Por enquanto não há nada pra manter fechado.';

  @override
  String get blockWindowSleep => 'Hora de dormir';

  @override
  String get blockWindowWork => 'Horário de trabalho';

  @override
  String get blockWindowStudy => 'Hora de estudar';

  @override
  String blockWindowSleepNow(String name) {
    return '$name está dormindo';
  }

  @override
  String blockWindowWorkNow(String name) {
    return '$name está trabalhando';
  }

  @override
  String blockWindowStudyNow(String name) {
    return '$name está estudando';
  }

  @override
  String blockWindowUntil(String time) {
    return 'Seus apps pausados abrem de novo às $time.';
  }

  @override
  String blockWindowFrom(String time) {
    return 'Das $time';
  }

  @override
  String blockWindowTo(String time) {
    return 'Até $time';
  }

  @override
  String focusStopKeeps(String name) {
    return 'Esses minutos não contam. O que $name está fazendo fica pela metade e espera a próxima vez.';
  }

  @override
  String focusLeftKeeps(String name) {
    return 'Você foi pra outro app, então esses minutos não contam. $name guarda o que ficou pela metade pra próxima vez.';
  }

  @override
  String craftDone(String name, String thing) {
    return '$name fez isto: $thing. Meio torto. Orgulho enorme.';
  }

  @override
  String craftHalfDone(String thing) {
    return 'Pela metade: $thing';
  }

  @override
  String craftShelfTitle(String name) {
    return 'Feito por $name';
  }

  @override
  String craftShelfHint(String name) {
    return '$name termina uma coisa em cada sessão de foco.';
  }

  @override
  String get craftUnknown => 'Ainda não feito';

  @override
  String craftTimes(String thing, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'feito $count vezes',
      one: 'feito 1 vez',
    );
    return '$thing, $_temp0';
  }

  @override
  String get craftNames =>
      'caneca|xícara de chá|luva|suéter|bolsa|guarda-chuva|cobertor|sofazinho|abajur|barco|sino|chaveiro|bolo|carrinho de brinquedo|foguete|relógio|caderno|medalha|casinha de passarinho|robô';

  @override
  String get craftColours => 'rosa|amarelo|verde|azul';

  @override
  String get weekReportOpen => 'Relembrar a semana passada';

  @override
  String get weekReportTitle => 'Semana passada';

  @override
  String weekReportPicture(String name) {
    return '$name em seu mundinho';
  }

  @override
  String weekReportWalked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vezes você ia abrir um app pausado e não abriu.',
      one: 'Uma vez você ia abrir um app pausado e não abriu.',
    );
    return '$_temp0';
  }

  @override
  String weekReportMore(int count) {
    return '$count a mais que na semana anterior.';
  }

  @override
  String get weekReportSame => 'O mesmo que na semana anterior.';

  @override
  String weekReportLess(int count) {
    return 'Na semana anterior foram $count.';
  }

  @override
  String weekReportRegained(String time) {
    return '$time a menos nos apps pausados que na semana anterior. Esse tempo é seu de novo.';
  }

  @override
  String weekReportTime(String time, String before) {
    return '$time nos apps pausados. Na semana anterior: $before.';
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
      other: 'Você abriu apps pausados $count vezes.',
      one: 'Você abriu um app pausado uma vez.',
    );
    return '$_temp0';
  }

  @override
  String weekReportOpenedMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'No máximo $minutes minutos no total.',
      one: 'No máximo 1 minuto no total.',
    );
    return '$_temp0';
  }

  @override
  String weekReportBloomed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'A planta floresceu em $count dias. Eu contei.',
      one: 'A planta floresceu em um dia. Eu vi a flor abrir.',
    );
    return '$_temp0';
  }

  @override
  String weekReportDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Você terminou $count tarefas.',
      one: 'Você terminou uma tarefa.',
    );
    return '$_temp0';
  }

  @override
  String weekReportFocused(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutos de foco.',
      one: '1 minuto de foco.',
    );
    return '$_temp0';
  }

  @override
  String get weekReportStepTurnBack =>
      'Nesta semana, tente voltar atrás uma vez enquanto espera.';

  @override
  String weekReportStepPlant(int count) {
    return 'Com $count coisinhas num dia, a planta floresce. Comece por uma.';
  }

  @override
  String get weekReportStepKeep =>
      'Escolha uma coisa que deu certo na semana passada e faça de novo hoje.';

  @override
  String get weekReportOwn =>
      'Tricotei um cachecol. Uma ponta ficou maior que a outra. Gostei muito.';

  @override
  String get weekReportQuiet => 'Não tenho nada anotado da semana passada.';

  @override
  String get weekReportQuietOwn =>
      'Fiz uma xícara. A asa ficou torta, mas segura água.';

  @override
  String get weekReportQuietStep => 'Uma coisinha basta por hoje.';

  @override
  String get weekCardOpen => 'Criar imagem para compartilhar';

  @override
  String get weekCardShare => 'Compartilhar';

  @override
  String weekCardTitle(String name) {
    return 'Uma semana com $name';
  }

  @override
  String get weekCardRegained => 'a menos em apps pausados';

  @override
  String weekCardWalked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'vezes sem abrir',
      one: 'vez sem abrir',
    );
    return '$_temp0';
  }

  @override
  String weekCardBloomed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dias com flor',
      one: 'dia com flor',
    );
    return '$_temp0';
  }

  @override
  String weekCardDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'tarefas feitas',
      one: 'tarefa feita',
    );
    return '$_temp0';
  }

  @override
  String weekCardFocus(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'minutos de foco',
      one: 'minuto de foco',
    );
    return '$_temp0';
  }

  @override
  String obMatchTitle(String name) {
    return '$name pode combinar com você';
  }

  @override
  String obMatchSleep(String name) {
    return '$name dorme muito bem e adoraria ir pra cama cedo com você.';
  }

  @override
  String obMatchMove(String name) {
    return '$name sempre topa um passeio, ideal pra se mexer mais.';
  }

  @override
  String obMatchLearn(String name) {
    return '$name tem curiosidade por tudo, ideal pra ler e aprender.';
  }

  @override
  String obMatchFocus(String name) {
    return '$name sabe ficar quietinho ao seu lado enquanto você trabalha.';
  }

  @override
  String obMatchPeople(String name) {
    return '$name gosta de ficar perto de quem ama, assim como você.';
  }

  @override
  String obMatchRest(String name) {
    return '$name vai no seu ritmo e nunca tem pressa, boa companhia pra descansar.';
  }

  @override
  String obMatchAnyone(String name) {
    return '$name é de boa e se dá bem com todo mundo.';
  }

  @override
  String get obEggOthers => 'Ou escolha outro ovo';

  @override
  String get obWorldLine =>
      'Uma criaturinha que vive na paisagem deste app. Conhece bem o seu dia, mas não tudo lá de fora.';

  @override
  String get obNameWhat => 'Como você quer me chamar?';

  @override
  String get obTimeAsk =>
      'Mais ou menos quantas horas por dia você fica no celular?';

  @override
  String get obTimeBody => 'Um chute já serve.';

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
    return 'No total são uns $days dias inteiros por ano, uma estimativa a partir do seu próprio número.';
  }

  @override
  String get accBeanie => 'Gorro';

  @override
  String get accFlowerCrown => 'Coroa de flores';

  @override
  String get accHeadphones => 'Fones de ouvido';

  @override
  String get accBandana => 'Bandana';

  @override
  String get homeTreehouse => 'Casa na árvore';

  @override
  String get homeIgloo => 'Iglu';

  @override
  String get talesByKind =>
      'Fiquei uma hora sem me mexer ao lado de uma pedra. Um pardal pousou em quem não devia.|Achei um muro quentinho e tive que deitar nele. Levou quase a viagem toda. Valeu a pena.|Corri pelo campo inteiro com as orelhas voando. Depois voltei correndo, de tão bom que foi.|Dei um aperto de mão numa colmeia. As abelhas foram educadas. Agora mantenho distância.|Pulei de um degrau e bati as asas. Foi um voo curto, mas foi um voo.|Trouxe um graveto o caminho todo. No portão ele não passou. Ainda estamos conversando.|Segui umas pegadas bem quietinho por muito tempo. Eram minhas.|Desci o morro escorregando de barriga. Lá embaixo, subi de novo andando, com toda a seriedade.|Dei oi para um peixe e ele respondeu alguma coisa. Acho que era sobre o tempo.|Flutuei sobre um piquenique e fiz um pouco de sombra. Alguém agradeceu à árvore.|Tentei assustar uma abóbora. Ela nem se mexeu. Muito corajosa, essa abóbora.|Me pendurei numa folha para ver o mundo de cabeça para baixo. É igual, só os patos parecem surpresos.';

  @override
  String get talesByStage =>
      'Hoje passei do moinho, sem ninguém comigo. O caminho continua depois. Sempre quis saber.|Agora alcanço o galho mais baixo. Não tinha nada nele. Conferi duas vezes.|Tinha um barco velho no meio dos juncos, então subi para brincar de capitão. Um pato embarcou, depois mais quatro. Combinamos o rumo e ninguém remou. Quando o sol baixou, eu disse que tínhamos chegado, e todos desceram bem satisfeitos.|Conheci uma toupeira que cavava até o mar. É muito longe, eu disse. Ela contou que só cava até o almoço, todo dia. Ajudei um pouco e chegamos até um nabo. Ela ficou feliz. Não contava com um nabo.|Voltei ao laguinho das minhas primeiras viagens. Na minha lembrança ele era enorme. É bem pequeno, e o sapo agora é vovô. No começo ele não me reconheceu. Depois chegou um pouco para o lado, como antes, e eu sentei.|Um ouriço bem pequeno me perguntou o caminho até a beira da floresta. Eu sabia, então fomos juntos, no passo dele. Levou a tarde toda. Ele me explicou muita coisa. Mais ou menos metade era verdade.';

  @override
  String get situationTales =>
      'Tricotei um cachecol. Uma ponta é duas vezes mais larga que a outra. Acho magnífico.|Acenei um tempão para alguém num campo. Era um espantalho. Que fique entre nós.|Inventei uma piada. Por que o caracol levava uma mala? Estava de mudança. Nenhum caracol riu ainda.|Fiz uma caneca de barro. É torta e vaza do lado esquerdo, então bebo pelo direito. Funciona muito bem.|Passei o dia treinando como cumprimentar a coruja. Quando ela chegou, eu disse “bom apetite”. Ela não estava comendo.|Dei bom-dia para um arbusto todo dia por uma semana, e ainda reguei. Era um ouriço. Ele teve muita paciência.';

  @override
  String get situationRecalls =>
      'Usei meu cachecol no caminho. A ponta larga é para o vento.|Passei pelo espantalho de novo. Desta vez só acenei com a cabeça.|Contei minha piada da mala para outro caracol. Ele ainda está pensando.|Levei minha caneca torta. Agora vaza do lado direito também. Eu bebo rápido.|Encontrei a coruja. Disse boa noite, certinho. Depois dei de cara numa porta.|Hoje o ouriço deu bom-dia primeiro. Eu estava com o regador. Costume.';

  @override
  String get situationOpen => 'Aconteceu uma coisinha em casa';

  @override
  String get situationClose => 'Obrigado por me contar';

  @override
  String get journeyAbilities =>
      'Conta sobre as viagens|De vez em quando acha coisas de longe mesmo sem refeição|Conta histórias mais longas|Pode trazer duas coisas';

  @override
  String journeyNextAbility(String stage, String ability) {
    return 'A seguir ($stage): $ability';
  }

  @override
  String get tasteNames =>
      'frutinhas|pão quentinho|sopa de macarrão|mel|picles|cenouras|lagoas calmas|morros altos|bibliotecas antigas|mercados cheios|florestas fechadas|a praia|chuva fina|neve fresca|neblina da manhã|vento forte|sol quentinho|trovão';

  @override
  String get tasteTitle => 'Gostos e desgostos';

  @override
  String tasteLikes(String things) {
    return 'Gosta de: $things';
  }

  @override
  String tasteDislikes(String things) {
    return 'Não curte muito: $things';
  }

  @override
  String tasteMore(String name) {
    return 'A cada viagem você conhece $name um pouco mais.';
  }

  @override
  String get petSectionRoom => 'Quarto';

  @override
  String get restTitle => 'Alguns dias de folga';

  @override
  String restBody(String name) {
    return 'Sua sequência fica como está e $name descansa em casa.';
  }

  @override
  String restLine(String name) {
    return '$name está descansando em casa. Vá no seu tempo.';
  }

  @override
  String get restEnd => 'Voltei';

  @override
  String get seasonTitle => 'Decoração de temporada';

  @override
  String get seasonBody => 'Um toque no cenário, diferente a cada mês.';

  @override
  String get seasonLocked => 'Faz parte do Pro.';

  @override
  String voiceSpeaking(String name) {
    return '$name está falando. Toque para interromper';
  }

  @override
  String get voiceInterrupt => 'Interromper e falar';

  @override
  String get alarmStopped => 'O alarme está desligado.';

  @override
  String get blockBreak => 'Desligar o bloqueio por um tempo';

  @override
  String get blockBreakPick => 'Até…';

  @override
  String blockBreakOn(String time) {
    return 'Bloqueio desligado até $time';
  }

  @override
  String get blockBreakEnd => 'Bloquear de novo';

  @override
  String blockBreakLog(String time) {
    return 'Bloqueio desligado: $time';
  }

  @override
  String get blockBreakEndLog => 'Bloqueio ligado de novo';

  @override
  String get creditsTitle => 'Créditos de hoje';

  @override
  String creditsLeft(int count) {
    return 'Créditos restantes hoje: $count';
  }

  @override
  String get creditsUse => 'Cada mensagem do chat usa de 1 a 5 créditos.';

  @override
  String creditsRefill(String time) {
    return 'Eles se renovam às $time.';
  }

  @override
  String creditsPro(int count) {
    return 'Com o Pro são $count por dia.';
  }

  @override
  String get quickAddedSpending => 'Adicionado aos gastos';

  @override
  String get quickAddedTodo => 'Adicionado às suas tarefas';

  @override
  String get quickFailed => 'Não foi adicionado';

  @override
  String quickFailedBody(String text) {
    return 'Não deu para ler “$text”. Abra o app para conferir.';
  }

  @override
  String get quickNotYet => 'Ainda não foi adicionado';

  @override
  String get quickNotYetBody =>
      'Sua anotação está guardada. Abra o app para adicioná-la.';

  @override
  String get quickResultChannel => 'Resultado da nota rápida';

  @override
  String get emergencyOutTitle => 'Sem passes de emergência hoje';

  @override
  String get emergencyOutBody =>
      'À meia-noite você ganha mais. Se hoje precisar mesmo dos apps, dá pra desligar o bloqueio por um tempo.';

  @override
  String get emergencyHowTo => 'Como desligar o bloqueio';

  @override
  String get emergencyLast => 'Este é o último de hoje.';

  @override
  String breakGuideChoose(String card) {
    return 'Em “$card”, escolha por quanto tempo.';
  }

  @override
  String get breakGuideEnds =>
      'O bloqueio volta sozinho quando o tempo acabar.';

  @override
  String get breakGuideOpen => 'Ir pra lá';

  @override
  String levelBreakWait(String time) {
    return 'Espera antes de desligar o bloqueio: $time';
  }

  @override
  String get levelForGentle => 'Um toque leve, bom pra começar';

  @override
  String get levelForBalanced => 'Uma pausa na medida pro dia a dia';

  @override
  String get levelForStrict => 'Pra quando você abre apps sem pensar';

  @override
  String get levelForLocked => 'Pra provas, prazos e pausas de verdade';

  @override
  String get breakAskTitle => 'Desligar o bloqueio?';

  @override
  String get breakAskBody =>
      'Respire primeiro. O botão libera quando o tempo acabar; deixe esta tela aberta.';

  @override
  String get breakAskConfirm => 'Desligar';

  @override
  String get petTabGarden => 'Jardim';

  @override
  String get petTabCloset => 'Armário';

  @override
  String petAbout(String name) {
    return 'Mais sobre $name';
  }

  @override
  String get storyNew => 'Novidade no jardim';

  @override
  String storyBlooms(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count flores desabrocharam',
      one: '1 flor desabrochou',
    );
    return '$_temp0';
  }

  @override
  String storyNext(int count, String what) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mais $count flores',
      one: 'Mais 1 flor',
    );
    return '$_temp0: $what';
  }

  @override
  String get storyBareTitle => 'Um terreno vazio';

  @override
  String storyBareText(String name) {
    return '$name acabou de chegar. Cada dia que floresce planta uma flor aqui, para sempre.';
  }

  @override
  String get storyFirstTitle => 'A primeira flor';

  @override
  String storyFirstText(String name) {
    return 'Ela está sozinha, e $name olha para ela toda manhã.';
  }

  @override
  String get storyButterflyTitle => 'As borboletas chegaram';

  @override
  String storyButterflyText(String name) {
    return 'Elas viram as flores de longe. $name tenta contá-las.';
  }

  @override
  String get storyFenceTitle => 'Uma cerquinha';

  @override
  String storyFenceText(String name) {
    return 'Foi $name quem fez, para ninguém pisar nas flores.';
  }

  @override
  String get storyLanternTitle => 'Uma lanterna no caminho';

  @override
  String storyLanternText(String name) {
    return 'À noite o jardim agora tem luz própria. $name sempre acha o caminho de casa.';
  }

  @override
  String get storyTreeTitle => 'A árvore florida';

  @override
  String storyTreeText(String name) {
    return 'O que $name plantou no primeiro dia é hoje a árvore mais alta daqui. Este jardim foi você que fez.';
  }

  @override
  String get billWeekly => 'Semanal';

  @override
  String get billMonthly => 'Mensal';

  @override
  String get billYearly => 'Anual';

  @override
  String get billRepeat => 'Repetir';

  @override
  String billPay(String name) {
    return 'Pagar $name';
  }

  @override
  String get billDeleteOne => 'Só este';

  @override
  String get billStop => 'Parar de repetir';

  @override
  String get billStopHint =>
      'Os próximos pagamentos e suas tarefas também somem';

  @override
  String billStopped(String name) {
    return '$name não se repete mais';
  }

  @override
  String get muteTitle => 'Silenciar as notificações deles';

  @override
  String get muteBody =>
      'O Socius só vê de qual app ela vem, nunca o que ela diz.';

  @override
  String get widgetGuardSpent => 'Usado';

  @override
  String get noticesReadAll => 'Marcar tudo como lido';

  @override
  String headsUpOne(String title, String time) {
    return '“$title” é às $time. Estou aqui se precisar.';
  }

  @override
  String headsUpTwo(String title, String time) {
    return 'Só um lembrete: “$title” às $time. Ainda dá tempo.';
  }

  @override
  String headsUpThree(String title, String time) {
    return '“$title” às $time. Vamos nos preparar?';
  }

  @override
  String get settingsHeadsUp => 'Uma mensagem antes da hora';

  @override
  String get settingsHeadsUpHint =>
      'Seu companheiro escreve 15 minutos antes de uma tarefa e uma hora antes de um evento.';

  @override
  String aiOnNote(String name) {
    return '$name responde com o Claude, uma IA da Anthropic. Ao continuar, você aceita que suas mensagens e fotos de recibos sejam enviadas para lá, com as tarefas, gastos, calendário e lembranças necessários para responder. Você pode desativar isso nos Ajustes.';
  }

  @override
  String aiConsentTitle(String name) {
    return 'Deixar $name ler suas mensagens?';
  }

  @override
  String aiConsentBody(String name) {
    return 'Para responder, $name usa o Claude, uma IA da Anthropic. Suas mensagens e fotos de recibos são enviadas para lá, com o que é preciso para responder: tarefas, gastos, calendário e o que você pediu para $name lembrar. Você pode desativar isso nos Ajustes.';
  }

  @override
  String get aiConsentAllow => 'Permitir';

  @override
  String get settingsAiUse => 'Respostas com IA';

  @override
  String get settingsAiUseHint =>
      'As mensagens que não consigo ler vão para o Claude da Anthropic, com o necessário para responder. Linhas com @, nunca. Desligado, o app continua funcionando.';

  @override
  String get billOnce => 'Uma vez';

  @override
  String billStarts(String date) {
    return 'Começa: $date';
  }

  @override
  String billNext(String date) {
    return 'Próximo pagamento: $date';
  }

  @override
  String get howBlooms =>
      'Faça quatro boas escolhas em um dia e a planta dele floresce. Cada dia dá no máximo uma flor.';

  @override
  String get treatsHowTitle => 'Como ganhar petiscos';

  @override
  String get goodItem => 'Termine algo da sua lista';

  @override
  String get goodWalk => 'Saia de um app pausado';

  @override
  String get goodFocus => 'Termine uma sessão de foco';

  @override
  String get growToday => 'A planta de hoje';

  @override
  String growLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mais $count boas escolhas e ela floresce.',
      one: 'Mais uma boa escolha e ela floresce.',
    );
    return '$_temp0';
  }

  @override
  String get growDone =>
      'Ela floresceu. Amanhã tem outra semente e outra flor.';

  @override
  String get growHow =>
      'Cada uma vale um passo. Um dia dá no máximo uma flor, então mais dias são mais flores.';

  @override
  String get flowerUnknownTitle => 'Uma flor que você ainda não conhece';

  @override
  String get flowerUnknownBody =>
      'A semente de cada dia esconde um tipo de flor. Faça florescer e veja qual é. Algumas são mais raras.';

  @override
  String get obPermTitle => 'Do que seu companheiro precisa';

  @override
  String get obPermBody =>
      'Você pode mudar isso depois nos ajustes do celular.';

  @override
  String get permNotifyTitle => 'Lembretes e alarmes';

  @override
  String get permNotifyBody =>
      'Sem notificações, o celular não consegue lembrar você de nada da lista. Só chega o que você mesmo configurar.';

  @override
  String get permNotifyOff =>
      'As notificações estão desativadas. Você pode ativar nos ajustes do celular.';

  @override
  String get permAllow => 'Permitir';

  @override
  String get permGranted => 'Permitido';

  @override
  String get cutbackTitle => 'Um pouco menos a cada semana';

  @override
  String get cutbackIntro =>
      'Escolha aonde quer chegar. A meta desce um degrau por semana, e seu companheiro continua atento depois. É um plano para um hábito, não um tratamento médico.';

  @override
  String get cutbackStart => 'Começar hoje';

  @override
  String get cutbackNeedApps =>
      'Primeiro escolha os apps que você quer usar menos.';

  @override
  String get cutbackRule =>
      'Dias difíceis? A meta espera ou volta um passo. Você nunca começa do zero.';

  @override
  String get cutbackStop => 'Encerrar o plano';

  @override
  String get cutbackStopBody =>
      'Seu progresso neste plano será apagado. Os apps continuam pausados como estão.';

  @override
  String get missionToday => 'Missão de hoje';

  @override
  String missionWithin(String goal) {
    return 'No máximo $goal nos apps escolhidos';
  }

  @override
  String missionLeft(String left) {
    return 'Restam $left hoje';
  }

  @override
  String get missionOver =>
      'Passou da meta de hoje. Acontece. Amanhã há uma nova missão.';

  @override
  String get missionDone => 'Feito por hoje';

  @override
  String missionDaysDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count missões feitas',
      one: '1 missão feita',
    );
    return '$_temp0';
  }

  @override
  String get missionHow =>
      'Uma missão por dia. Fica um pouco mais difícil com as semanas. Os dias não precisam ser seguidos.';

  @override
  String get giftNext => 'Próximo presente';

  @override
  String giftAfter(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Chega depois de $count missões',
      one: 'Chega depois de 1 missão',
    );
    return '$_temp0';
  }

  @override
  String get rewardMissionDone => 'Missão cumprida';

  @override
  String cutbackUsual(String time) {
    return 'Nos últimos 7 dias você usou estes apps cerca de $time por dia.';
  }

  @override
  String get cutbackGuess =>
      'Quanto você usa estes apps num dia normal, mais ou menos?';

  @override
  String get cutbackGuessNote =>
      'Uma estimativa basta. Se for baixa demais, é corrigida após três dias.';

  @override
  String get cutbackTarget => 'Aonde você quer chegar';

  @override
  String cutbackPerDay(String time) {
    return '$time por dia';
  }

  @override
  String cutbackWeeks(int count, String goal) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Meta de hoje: $goal. Cerca de $count semanas para chegar.',
      one: 'Meta de hoje: $goal. Cerca de 1 semana para chegar.',
    );
    return '$_temp0';
  }

  @override
  String cutbackFromTo(String from, String to) {
    return 'De $from para $to por dia';
  }

  @override
  String cutbackWeek(int week) {
    return 'Semana $week';
  }

  @override
  String get cutbackThen =>
      'Depois é manter. Se voltar a subir, a meta recua um degrau e desce com você de novo.';

  @override
  String get cutbackDown =>
      'A semana passada foi boa, então a meta desceu um degrau.';

  @override
  String get cutbackStay =>
      'A semana passada foi irregular, então a meta fica igual.';

  @override
  String get cutbackUp =>
      'A semana passada foi difícil, então a meta recuou um degrau. Nada se perdeu.';

  @override
  String get cutbackThere => 'Você chegou. Agora é manter.';

  @override
  String cutbackKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mantido por $count semanas. Seu companheiro continua com você.',
      one: 'Mantido por 1 semana. Seu companheiro continua com você.',
    );
    return '$_temp0';
  }

  @override
  String get cutbackChange => 'Mudar a meta';

  @override
  String get cutbackRough =>
      'O iPhone só informa aproximadamente o tempo de uso; os minutos são aproximados.';

  @override
  String get commandSpendExample => '8 reais café';

  @override
  String get commandTodoExample => 'ligar para a mãe amanhã às 9';

  @override
  String get commandHabitExample => 'ler todos os dias às 21';

  @override
  String get commandEventExample => 'aniversário da mãe 12 de maio';

  @override
  String get commandNoteExample => 'ideia de presente: cachecol azul';

  @override
  String get chatHelpIntro => 'Comece com um sinal e eu anoto na hora, sem IA:';

  @override
  String chatHelpOwn(String words) {
    return '$words também funciona.';
  }

  @override
  String chatNeedAmount(String example) {
    return 'Quanto foi? Assim: $example';
  }

  @override
  String chatNeedDay(String example) {
    return 'Que dia é? Assim: $example';
  }

  @override
  String chatNeedWords(String example) {
    return 'Escreva depois do sinal: $example';
  }

  @override
  String chatUnread(String text) {
    return 'Não consegui ler “$text”.';
  }

  @override
  String get quickAddedNote => 'Adicionado às suas notas';

  @override
  String get quickEveryDay => 'todo dia';

  @override
  String get chatHintSigns => 'Café 8 reais, ou digite @';

  @override
  String get chatSigns => 'O que posso anotar';
}
