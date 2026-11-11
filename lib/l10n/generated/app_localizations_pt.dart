// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appName => 'Atcha HS';

  @override
  String usCoupleNames(String me, String partner) {
    return '$me & $partner';
  }

  @override
  String usDaysTogetherLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dias juntos',
      one: 'O primeiro dia da história de vocês',
    );
    return '$_temp0';
  }

  @override
  String usDaysTogetherSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias juntos',
      one: 'O primeiro dia da história de vocês',
    );
    return '$_temp0';
  }

  @override
  String usHorizonDay(int number, String distance) {
    return 'Dia $number em $distance';
  }

  @override
  String usHorizonYear(int number, String distance) {
    return 'Ano $number em $distance';
  }

  @override
  String usHorizonDayTomorrow(int number) {
    return 'O dia $number é amanhã';
  }

  @override
  String usHorizonYearTomorrow(int number) {
    return 'O ano $number é amanhã';
  }

  @override
  String usDistanceDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '$count dia',
    );
    return '$_temp0';
  }

  @override
  String usDistanceWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count semanas',
      one: '$count semana',
    );
    return '$_temp0';
  }

  @override
  String usDistanceMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count meses',
      one: '$count mês',
    );
    return '$_temp0';
  }

  @override
  String get usSoloTitle => 'Este espaço é de vocês dois.';

  @override
  String get usSoloMessage =>
      'Quando seu par entrar, a história de vocês vai ficando guardada aqui.';

  @override
  String get usSoloAction => 'Convide seu par';

  @override
  String get timelineDailyQuestion => 'Pergunta do dia';

  @override
  String get timelineToneLight => 'Leve';

  @override
  String get timelineToneDeep => 'Profunda';

  @override
  String get timelineToneFlirty => 'Flerte';

  @override
  String get timelineGame => 'Jogo';

  @override
  String get timelineMemoryTrip => 'Viagem';

  @override
  String get timelineMemoryDate => 'Encontro';

  @override
  String get timelineMemoryHome => 'Casa';

  @override
  String get timelineMemoryMilestone => 'Marco';

  @override
  String timelineMemoryByPartner(String name) {
    return 'Adicionado por $name';
  }

  @override
  String insightAnsweredTogether(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vocês responderam $count perguntas juntos.',
      one: 'Vocês responderam $count pergunta juntos.',
    );
    return '$_temp0';
  }

  @override
  String insightTopPack(String pack) {
    return 'O assunto em que vocês mais conversaram foi $pack.';
  }

  @override
  String insightSameChoice(int same, int total) {
    return 'Nas perguntas de escolha, vocês escolheram a mesma coisa $same de $total vezes.';
  }

  @override
  String insightMemoriesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vocês adicionaram $count lembranças.',
      one: 'Vocês adicionaram $count lembrança.',
    );
    return '$_temp0';
  }

  @override
  String insightGamesCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vocês terminaram $count jogos.',
      one: 'Vocês terminaram $count jogo.',
    );
    return '$_temp0';
  }

  @override
  String milestoneOrdinal(int number) {
    return '$numberº';
  }

  @override
  String get milestoneStoryStartLabel => 'Dia um · a história de vocês começou';

  @override
  String milestoneConnectedLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dias desde que vocês entraram no Atcha HS',
      one: 'Dia um · vocês entraram juntos no Atcha HS',
    );
    return '$_temp0';
  }

  @override
  String get milestoneConnectedYearLabel => 'Vocês entraram juntos no Atcha HS';

  @override
  String get milestoneDayLabel => 'dias juntos';

  @override
  String milestoneYearLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'anos juntos',
      one: 'ano juntos',
    );
    return '$_temp0';
  }

  @override
  String milestoneAnswersLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'perguntas respondidas juntos',
      one: 'pergunta respondida juntos',
    );
    return '$_temp0';
  }

  @override
  String get milestoneFirstAnswerNumeral => 'Primeira';

  @override
  String get milestoneFirstAnswerLabel => 'resposta juntos';

  @override
  String milestoneOnThisDayNumeral(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Há $count anos',
      one: 'Há $count ano',
    );
    return '$_temp0';
  }

  @override
  String get milestoneOnThisDayLabel => 'neste mesmo dia';

  @override
  String get commonRetry => 'Tentar de novo';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonClose => 'Fechar';

  @override
  String get commonContinue => 'Continuar';

  @override
  String get commonDone => 'Pronto';

  @override
  String get commonLoading => 'Carregando';

  @override
  String get commonSkipForNow => 'Agora não';

  @override
  String get navToday => 'Hoje';

  @override
  String get navPlay => 'Jogar';

  @override
  String get navUs => 'Nós';

  @override
  String get you => 'Você';

  @override
  String get partnerFallbackName => 'Seu par';

  @override
  String get coupleMarkLabel => 'Perfil e configurações';

  @override
  String get answerHidden => 'Resposta escondida';

  @override
  String get answerHiddenAnswered =>
      'Respondida; abre quando vocês dois responderem';

  @override
  String get revealCompleted => 'Respostas reveladas';

  @override
  String get reactionMeToo => 'Eu também';

  @override
  String get statusSending => 'Enviando';

  @override
  String get statusSent => 'Enviado';

  @override
  String get statusWaiting => 'Aguardando conexão';

  @override
  String get statusFailed => 'Não foi possível enviar';

  @override
  String get statusOffline =>
      'Sem conexão; sua resposta está salva neste aparelho';

  @override
  String get offlineBanner =>
      'Você está sem conexão. Suas respostas estão salvas e serão enviadas quando você voltar a se conectar.';

  @override
  String stepProgress(int current, int total) {
    return 'Etapa $current de $total';
  }

  @override
  String progressOf(int current, int total) {
    return '$current de $total';
  }

  @override
  String charactersRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $count caracteres',
      one: 'Falta $count caractere',
      zero: 'Você chegou ao limite de caracteres',
    );
    return '$_temp0';
  }

  @override
  String get badgeNew => 'Novo';

  @override
  String countBadgeLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count novos',
      one: '$count novo',
    );
    return '$_temp0';
  }

  @override
  String scaleValueLabel(int value, int max) {
    return '$value de $max';
  }

  @override
  String typeToConfirm(String word) {
    return 'Digite “$word” para confirmar.';
  }

  @override
  String get sheetDragHandle => 'Deslize para baixo para fechar';

  @override
  String mediaTileMore(int count) {
    return '+$count';
  }

  @override
  String get errorTitle => 'Algo deu errado';

  @override
  String get failureOffline =>
      'Sem conexão. Tente de novo quando estiver on-line.';

  @override
  String get failureTimeout => 'Demorou demais. Tente de novo daqui a pouco.';

  @override
  String get failureNotAuthenticated =>
      'Sua sessão terminou. Entre de novo, por favor.';

  @override
  String get failureAuthInvalidCredentials => 'E-mail ou senha incorretos.';

  @override
  String get failureAuth =>
      'Não foi possível entrar. Tente de novo daqui a pouco.';

  @override
  String get failureInviteInvalid =>
      'Este convite não é mais válido. Você pode pedir um código novo.';

  @override
  String get failureInviteExpired =>
      'Este convite expirou. Você pode pedir um código novo.';

  @override
  String get failureInviteOwn =>
      'Este é o seu próprio código de convite. Compartilhe com seu par.';

  @override
  String get failureInviteUnavailable => 'Este código é de outro casal.';

  @override
  String get failureAlreadyConnected => 'Você já está conectado a um par.';

  @override
  String get failureAlreadyRevealed =>
      'As respostas já foram abertas e não podem mais ser alteradas.';

  @override
  String get failurePremiumRequired => 'Isto é liberado com o Atcha+.';

  @override
  String get failureFreeLimitReached =>
      'As rodadas grátis de hoje acabaram. Até amanhã.';

  @override
  String get failurePartnerRequired =>
      'Para isso, seu par também precisa entrar.';

  @override
  String get failureToneNotEnabled =>
      'As perguntas de flerte estão desativadas. Você pode ativá-las nas Configurações.';

  @override
  String get failureTooManyPhotos => 'Vocês chegaram ao limite de fotos.';

  @override
  String get failureRateLimited =>
      'Vamos com calma. Tente de novo em alguns minutos.';

  @override
  String get failureNotFound => 'Não encontramos o que você procura.';

  @override
  String get failureInvalidAnswer =>
      'Não foi possível salvar esta resposta. Confira, por favor.';

  @override
  String get failureInvalidName => 'Digite um nome válido, por favor.';

  @override
  String get failureInvalidDate => 'Escolha uma data válida, por favor.';

  @override
  String get failureNoContent => 'No momento não há nada novo para mostrar.';

  @override
  String get failureInvalidRequest => 'Isso não pode ser feito agora.';

  @override
  String get failureUnknown => 'Aconteceu algo inesperado. Tente de novo.';

  @override
  String get envMissingTitle => 'Configuração ausente';

  @override
  String get envMissingBody =>
      'Informe SUPABASE_URL e SUPABASE_ANON_KEY com --dart-define.';

  @override
  String get welcomeTitle => 'Um pouco mais perto, todo dia.';

  @override
  String get welcomeStart => 'Começar';

  @override
  String get welcomeHaveCode => 'Tenho um código de convite';

  @override
  String get authEmailTitle => 'Vamos começar pelo seu e-mail.';

  @override
  String get authEmailBody =>
      'Vamos enviar um código de acesso de 6 dígitos. Sem senha, nada para lembrar.';

  @override
  String get authEmailLabel => 'Seu e-mail';

  @override
  String get authEmailHint => 'nome@exemplo.com';

  @override
  String get authEmailInvalid =>
      'Parece que falta algo neste endereço. Pode conferir de novo?';

  @override
  String get authSendCode => 'Enviar código';

  @override
  String get authOrDivider => 'ou';

  @override
  String get authContinueApple => 'Continuar com a Apple';

  @override
  String get authContinueGoogle => 'Continuar com o Google';

  @override
  String get authPrivacyNote =>
      'Usamos seu e-mail só para você entrar. As respostas ficam entre vocês dois.';

  @override
  String get authRateLimited =>
      'Vários códigos foram pedidos em pouco tempo. Tente de novo em um minuto.';

  @override
  String get authProviderFailed =>
      'O login não foi concluído. Tente de novo ou continue com seu e-mail.';

  @override
  String get authCodeTitle => 'Confira seu e-mail.';

  @override
  String get authCodeSentTo => 'Enviamos um código de 6 dígitos para:';

  @override
  String get authCodeFieldLabel => 'Código de acesso de 6 dígitos';

  @override
  String get authCodeWrong =>
      'Esse código não funcionou ou expirou. Você pode pedir outro.';

  @override
  String get authVerify => 'Verificar';

  @override
  String get authResend => 'Enviar um código novo';

  @override
  String authResendIn(int seconds) {
    return 'Novo código em $seconds s';
  }

  @override
  String get authCodeResent => 'Enviamos um código novo.';

  @override
  String get authChangeEmail => 'Trocar e-mail';

  @override
  String get authCodeSpamHint => 'Não achou? Dê uma olhada na pasta de spam.';

  @override
  String get onboardingBack => 'Voltar';

  @override
  String get onboardingNameTitle => 'Como podemos te chamar?';

  @override
  String get onboardingNameBody =>
      'Seu primeiro nome basta. É assim que seu par vai te ver.';

  @override
  String get onboardingNameHint => 'Seu nome';

  @override
  String get onboardingUsTitle => 'Há quanto tempo vocês estão juntos?';

  @override
  String get onboardingUsBody =>
      'Se quiser, adicione o dia em que tudo começou e a gente lembra das datas especiais de vocês. Só vocês dois veem isso.';

  @override
  String get onboardingDateLabel => 'Data de início';

  @override
  String get onboardingDatePlaceholder => 'Escolha uma data';

  @override
  String onboardingDateValue(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String onboardingDaysTogether(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString dias',
      one: '$countString dia',
      zero: 'Hoje',
    );
    return '$_temp0';
  }

  @override
  String get onboardingDateSheetTitle => 'Quando começou?';

  @override
  String get onboardingLongDistance => 'Relacionamento a distância';

  @override
  String get onboardingLongDistanceDetail =>
      'Se vocês moram em cidades ou países diferentes.';

  @override
  String get onboardingLater => 'Depois';

  @override
  String get onboardingConnectTitle => 'Agora vamos conectar vocês dois.';

  @override
  String get connectTitle => 'Conecte-se com seu par';

  @override
  String get connectInviteBody =>
      'Envie o link para seu par ou diga o código para ele ou ela.';

  @override
  String get connectEnterBody =>
      'Digite o código de 8 caracteres que seu par enviou.';

  @override
  String connectCodeSemantics(String code) {
    return 'Código de convite $code';
  }

  @override
  String get connectCopied => 'Copiado';

  @override
  String get connectShare => 'Compartilhar o link';

  @override
  String get connectShareAgain => 'Compartilhar de novo';

  @override
  String get connectShareSubject => 'Um convite para o Atcha HS';

  @override
  String connectShareMessage(String link, String code) {
    return 'Deixei uma pergunta para você no Atcha HS. Responda também e as nossas respostas abrem juntas: $link\nNosso código: $code';
  }

  @override
  String get connectRegenerate => 'Criar um código novo';

  @override
  String get connectRegenerated =>
      'Seu novo código está pronto. O anterior não funciona mais.';

  @override
  String get connectCancelInvite => 'Cancelar convite';

  @override
  String get connectCancelTitle => 'Cancelar este convite?';

  @override
  String get connectCancelBody =>
      'Ninguém vai conseguir entrar com este código. Você pode criar outro quando quiser.';

  @override
  String get connectCancelKeep => 'Manter';

  @override
  String get connectCancelled => 'Convite cancelado.';

  @override
  String get connectNoInvite =>
      'No momento você não tem nenhum convite aberto.';

  @override
  String get connectCreate => 'Criar um código de convite';

  @override
  String get connectViewInvite => 'Ver convite';

  @override
  String get connectCodeFieldLabel => 'Código de convite';

  @override
  String connectInvitedYou(String name) {
    return '$name deixou uma pergunta para você.';
  }

  @override
  String get connectInvitedYouAnonymous =>
      'Alguém deixou uma pergunta para você.';

  @override
  String get connectJoinBody =>
      'Responda também e as duas respostas abrem juntas. Depois, todo dia uma pergunta nova espera por vocês.';

  @override
  String get connectJoin => 'Entrar';

  @override
  String get connectOtherCode => 'Digitar outro código';

  @override
  String get joinProblemInvalidTitle => 'Este convite não é mais válido.';

  @override
  String get joinProblemInvalidBody => 'Você pode pedir um código novo.';

  @override
  String get joinProblemMalformedTitle => 'Isso não é um código de convite.';

  @override
  String get joinProblemMalformedBody =>
      'Os códigos têm 8 caracteres e nunca têm 0, O, 1 ou I. Pode conferir mais uma vez?';

  @override
  String get joinProblemExpiredTitle => 'Este convite expirou.';

  @override
  String get joinAskNewCode => 'Você pode pedir um código novo ao seu par.';

  @override
  String get joinProblemOwnTitle => 'Este é o seu próprio convite.';

  @override
  String get joinProblemOwnBody =>
      'Envie este código para seu par. Vocês ficam conectados assim que ele ou ela entrar.';

  @override
  String get joinProblemOwnAction => 'Mostrar meu convite';

  @override
  String get joinProblemConnectedTitle => 'Você já está conectado a um par.';

  @override
  String get joinProblemConnectedBody =>
      'Para aceitar um novo convite, primeiro encerre sua conexão atual nas Configurações.';

  @override
  String get joinProblemUnavailableTitle => 'Este código é de outro casal.';

  @override
  String get joinProblemRateLimitedTitle => 'Vamos fazer uma pausa curta.';

  @override
  String get joinProblemRateLimitedBody =>
      'Vários códigos foram testados em pouco tempo. Tente de novo daqui a pouco.';

  @override
  String get joinProblemOfflineTitle => 'Você está sem conexão.';

  @override
  String get joinProblemOfflineBody =>
      'Tente de novo quando estiver conectado.';

  @override
  String get joinBackToToday => 'Voltar para Hoje';

  @override
  String get joinSignedOutTitle => 'Você recebeu um convite.';

  @override
  String get joinSignedOutBody =>
      'Entre primeiro. Depois você vê quem te convidou e entra com um toque.';

  @override
  String get joinSignIn => 'Entrar';

  @override
  String get joinChecking => 'Conferindo o convite';

  @override
  String get connectedTitle => 'Vocês estão conectados.';

  @override
  String connectedOn(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String connectedDaysTogether(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Juntos há $countString dias.',
      one: 'Juntos há $countString dia.',
      zero: 'A história de vocês começa hoje.',
    );
    return '$_temp0';
  }

  @override
  String get connectedRestoredTitle => 'O espaço de vocês voltou.';

  @override
  String get connectedRestoredBody =>
      'Tudo o que vocês guardaram juntos está onde vocês deixaram.';

  @override
  String connectedPairLabel(String you, String partner) {
    return '$you e $partner';
  }

  @override
  String get settingsTitle => 'Configurações';

  @override
  String get placeholderBody => 'Esta página está sendo preparada.';

  @override
  String get todayEyebrowToday => 'Hoje';

  @override
  String get answerToneLight => 'Leve';

  @override
  String get answerToneDeep => 'Profunda';

  @override
  String get answerToneFlirty => 'Flerte';

  @override
  String get todayAnswer => 'Responder';

  @override
  String get todaySoloAnsweredCopy =>
      'Sua resposta está guardada. Vocês vão abrir juntos quando seu par entrar.';

  @override
  String todayPartnerAnsweredCopy(String name) {
    return '$name respondeu. Quando a sua chegar, as duas abrem juntas.';
  }

  @override
  String todayAlmostCopy(String name) {
    return '$name respondeu. Assim que sua resposta chegar, as duas abrem juntas.';
  }

  @override
  String get todayReveal => 'Abrir as respostas';

  @override
  String get todayReact => 'Reagir';

  @override
  String get todayReactedCopy =>
      'Por hoje é só. Amanhã chega uma pergunta nova.';

  @override
  String get todayInvite => 'Convide seu par';

  @override
  String get todayEmptyTitle => 'A pergunta de hoje está a caminho.';

  @override
  String get todayEmptyBody => 'Daqui a pouco ela aparece aqui.';

  @override
  String answerPrivacy(String name) {
    return 'Sua resposta fica escondida até $name responder também.';
  }

  @override
  String get answerPrivacySolo =>
      'Sua resposta fica escondida até seu par entrar e responder.';

  @override
  String get answerTextHint => 'Escreva o que vier à cabeça…';

  @override
  String get answerWhoMe => 'Eu';

  @override
  String get answerEdit => 'Editar';

  @override
  String get answerSaveEdit => 'Salvar';

  @override
  String get answerDiscardTitle => 'Descartar as alterações?';

  @override
  String get answerDiscardBody =>
      'O que você editou não será salvo; sua resposta anterior continua como estava.';

  @override
  String get answerDiscardConfirm => 'Descartar alterações';

  @override
  String answerScale(int value, int steps) {
    return '$value/$steps';
  }

  @override
  String answerScaleWithLabel(int value, int steps, String label) {
    return '$value/$steps · $label';
  }

  @override
  String get revealAddNote => 'Adicionar uma nota';

  @override
  String get openTitle => 'Perguntas em aberto';

  @override
  String get openSubtitle =>
      'Dos últimos 30 dias: perguntas que vocês ainda não abriram juntos.';

  @override
  String openStatusPartner(String name) {
    return '$name respondeu';
  }

  @override
  String get openStatusMine => 'Sua resposta está pronta';

  @override
  String get openStatusNone => 'Ainda sem respostas';

  @override
  String get openEmptyTitle => 'Tudo aberto.';

  @override
  String get openEmptyBody =>
      'Vocês abriram juntos todas as perguntas dos últimos 30 dias.';

  @override
  String get answerNotFoundTitle => 'Esta pergunta não pode ser aberta.';

  @override
  String get answerNotFoundBody =>
      'O link pode estar antigo ou com erro. A pergunta de hoje está te esperando.';

  @override
  String get todayViewAnswers => 'Ver as respostas';

  @override
  String quoted(String text) {
    return '“$text”';
  }

  @override
  String get playSoloTitle => 'Os jogos são para vocês dois.';

  @override
  String get playSoloMessage =>
      'Quando seu par entrar, vocês podem jogar juntos e ver o quanto se conhecem.';

  @override
  String get playSoloAction => 'Convide seu par';

  @override
  String get playStart => 'Jogar';

  @override
  String playRoundSize(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count perguntas',
      one: '$count pergunta',
    );
    return '$_temp0';
  }

  @override
  String get playLockedPremium => 'Atcha+';

  @override
  String playFreeNote(int count) {
    return 'No plano grátis vocês podem jogar $count rodadas por dia.';
  }

  @override
  String get playLoadErrorTitle => 'Não foi possível carregar os jogos.';

  @override
  String get playModeMatch => 'Combinação';

  @override
  String get playModeWho => 'Quem de nós';

  @override
  String get gamePackMixed => 'Variado';

  @override
  String get gamePackLockedHint => 'Liberado com o Atcha+';

  @override
  String get gameStart => 'Começar';

  @override
  String get gameFreeLimitAction => 'Ver o Atcha+';

  @override
  String get gameInviteAction => 'Convide seu par';

  @override
  String get gameNotFoundTitle => 'Este jogo não está mais disponível.';

  @override
  String sessionProgress(int index, int total) {
    return '$index/$total';
  }

  @override
  String sessionProgressSemantics(int index, int total) {
    return 'Pergunta $index de $total';
  }

  @override
  String get sessionNext => 'Próxima';

  @override
  String get sessionSend => 'Enviar';

  @override
  String get sessionPrivacy =>
      'Suas respostas ficam escondidas até vocês dois terminarem.';

  @override
  String get sessionWaitingTitle => 'Sua rodada acabou.';

  @override
  String sessionWaitingBody(String name) {
    return 'Agora é a vez de $name. Quando jogar também, os resultados abrem para vocês dois.';
  }

  @override
  String sessionPartnerProgress(int done, int total, String name) {
    return '$name · $done/$total';
  }

  @override
  String get sessionBackToPlay => 'Voltar para Jogar';

  @override
  String get sessionSending => 'Enviando';

  @override
  String get sessionQueued =>
      'Vai ser enviado quando você voltar a ficar on-line';

  @override
  String get sessionPlayAgain => 'Mais uma rodada';

  @override
  String get sessionNotFoundTitle => 'Esta rodada não pode ser aberta.';

  @override
  String get sessionNotFoundBody => 'O link pode estar antigo ou com erro.';

  @override
  String get sessionLoadErrorTitle => 'Não foi possível carregar a rodada.';

  @override
  String get commonBack => 'Voltar';

  @override
  String get commonSave => 'Salvar';

  @override
  String get ideasTitle => 'Ideias de encontro';

  @override
  String get ideasLead =>
      'Coisinhas para fazer juntos. Vocês escolhem onde e quando.';

  @override
  String get ideasPlaceAll => 'Todas';

  @override
  String get ideasSavedFilter => 'Salvas';

  @override
  String get ideasSave => 'Salvar';

  @override
  String get ideasSavedState => 'Salva';

  @override
  String get ideasEmptyTitle => 'Nenhuma ideia com essa seleção.';

  @override
  String get ideasEmptyMessage => 'Tire um filtro para ver mais.';

  @override
  String get ideasClearFilters => 'Limpar filtros';

  @override
  String get ideasSavedEmptyTitle => 'Vocês ainda não salvaram nenhuma ideia.';

  @override
  String get ideasSavedEmptyMessage =>
      'Salvem uma ideia de que gostarem; vocês dois vão vê-la aqui e em Nós.';

  @override
  String get ideasLoadErrorTitle => 'Não foi possível carregar as ideias.';

  @override
  String get ideasTagEvde => 'Em casa';

  @override
  String get ideasTagDisarida => 'Na rua';

  @override
  String get ideasTagUcretsiz => 'Grátis';

  @override
  String get ideasTagDusukButce => 'Baixo custo';

  @override
  String get ideasTagOrtaButce => 'Custo médio';

  @override
  String get ideasTagKisa => 'Rápida';

  @override
  String get ideasTagSpontane => 'Espontânea';

  @override
  String get ideasTagRomantik => 'Romântica';

  @override
  String get ideasTagEglenceli => 'Divertida';

  @override
  String get ideasTagYemek => 'Comida';

  @override
  String get ideasTagKultur => 'Cultura';

  @override
  String get ideasTagUzakMesafe => 'A distância';

  @override
  String get timelineIdeaSavedByMe => 'Você salvou';

  @override
  String timelineIdeaSavedByPartner(String name) {
    return '$name salvou';
  }

  @override
  String get memoryNewTitle => 'Nova lembrança';

  @override
  String get memoryEditTitle => 'Editar lembrança';

  @override
  String get memoryFieldTitle => 'Título';

  @override
  String get memoryTitleHint => 'Nosso primeiro show';

  @override
  String get memoryFieldDate => 'Quando';

  @override
  String get memoryDateSheetTitle => 'Quando aconteceu?';

  @override
  String get memoryFieldCategory => 'Que tipo de lembrança é?';

  @override
  String get memoryCategoryMoment => 'Momento';

  @override
  String get memoryCategoryOther => 'Outro';

  @override
  String get memoryFieldLocation => 'Lugar (opcional)';

  @override
  String get memoryLocationHint => 'Na beira da praia';

  @override
  String get memoryLocationNote =>
      'Só fica salvo o que você digitar; não coletamos sua localização.';

  @override
  String get memoryFieldBody => 'A história (opcional)';

  @override
  String get memoryBodyHint => 'O que ficou daquele dia…';

  @override
  String get memoryPhotosTitle => 'Fotos';

  @override
  String memoryPhotosCount(int count, int max) {
    return '$count/$max';
  }

  @override
  String get memoryAddPhoto => 'Adicionar foto';

  @override
  String get memoryRemovePhoto => 'Remover foto';

  @override
  String get memoryPhotoPrivacy =>
      'As fotos só aparecem para vocês dois. Antes do envio, tiramos a localização e os dados do aparelho.';

  @override
  String get memoryPhotoUploading => 'Enviando';

  @override
  String get memoryPhotoFailed => 'Não foi possível enviar';

  @override
  String get memoryPhotoRetry => 'Tentar de novo';

  @override
  String get memoryPhotoUnreadable =>
      'Não foi possível abrir esta foto. Tente outra.';

  @override
  String get memoryPhotoTooLarge => 'Esta foto é grande demais.';

  @override
  String get memoryPhotoPermission =>
      'O Atcha HS não tem acesso às suas fotos. Você pode permitir nas configurações do celular.';

  @override
  String memoryPhotosPartialFail(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Lembrança salva; $count fotos não foram enviadas.',
      one: 'Lembrança salva; $count foto não foi enviada.',
    );
    return '$_temp0';
  }

  @override
  String get memorySave => 'Salvar';

  @override
  String get memoryDone => 'Pronto';

  @override
  String get memorySaved => 'Lembrança salva.';

  @override
  String get memoryDiscardTitle => 'Descartar as alterações?';

  @override
  String get memoryDiscardBody =>
      'As alterações que você não salvou serão perdidas.';

  @override
  String get memoryDiscardConfirm => 'Descartar';

  @override
  String get memoryDeleteTitle => 'Apagar esta lembrança?';

  @override
  String get memoryDeleteBody =>
      'Ela é apagada para vocês dois, com as fotos. Não dá para desfazer.';

  @override
  String get memoryDeleteConfirm => 'Apagar lembrança';

  @override
  String get memoryEditAction => 'Editar';

  @override
  String get memoryDeleteAction => 'Apagar';

  @override
  String get memoryNotFoundTitle => 'Esta lembrança não existe mais.';

  @override
  String get memoryNotFoundBody =>
      'Ela pode ter sido apagada ou ser de outro espaço.';

  @override
  String get memoryLoadErrorTitle => 'Não foi possível carregar a lembrança.';

  @override
  String memoryPhotoOf(int index) {
    return 'Foto $index';
  }

  @override
  String get datesTitle => 'Datas importantes';

  @override
  String get datesAdd => 'Adicionar uma data';

  @override
  String get datesEmptyTitle => 'Ainda não há datas.';

  @override
  String get datesEmptyMessage =>
      'Adicionem aniversários ou o primeiro encontro; quando chegarem perto, vocês veem um lembrete tranquilo.';

  @override
  String get datesKindAnniversary => 'Aniversário de namoro';

  @override
  String get datesKindBirthday => 'Aniversário';

  @override
  String get datesKindCustom => 'Dia especial';

  @override
  String get datesEveryYear => 'Todo ano';

  @override
  String get datesOnce => 'Uma vez';

  @override
  String get datesToday => 'Hoje';

  @override
  String get datesTomorrow => 'Amanhã';

  @override
  String datesInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'em $count dias',
      one: 'em $count dia',
    );
    return '$_temp0';
  }

  @override
  String datesInWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'em $count semanas',
      one: 'em $count semana',
    );
    return '$_temp0';
  }

  @override
  String datesInMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'em $count meses',
      one: 'em $count mês',
    );
    return '$_temp0';
  }

  @override
  String get datesPast => 'Já passou';

  @override
  String get datesSheetNew => 'Nova data';

  @override
  String get datesSheetEdit => 'Editar data';

  @override
  String get datesFieldTitle => 'Nome';

  @override
  String get datesTitleHint => 'Nosso primeiro encontro';

  @override
  String get datesFieldDate => 'Data';

  @override
  String get datesRecurring => 'Repetir todo ano';

  @override
  String get datesDeleteTitle => 'Apagar esta data?';

  @override
  String get datesDeleteBody => 'Ela sai da lista de vocês dois.';

  @override
  String get datesDeleteConfirm => 'Apagar data';

  @override
  String get datesLoadErrorTitle => 'Não foi possível carregar as datas.';

  @override
  String get usAddMemory => 'Adicionar uma lembrança';

  @override
  String get usDatesLink => 'Datas importantes';

  @override
  String get datesStoryAnniversary => 'O aniversário de vocês';

  @override
  String datesStorySince(String date) {
    return 'Desde $date';
  }

  @override
  String get premiumEyebrow => 'Atcha+';

  @override
  String get premiumTitle => 'Mais de vocês, juntos.';

  @override
  String get premiumLead =>
      'Memórias, Conversa e o jogo da semana são sempre grátis. O Atcha+ abre as três experiências de Hoje e todo o Explorar para os dois.';

  @override
  String get premiumPlansTitle => 'Escolha um plano';

  @override
  String get premiumMonthly => 'Mensal';

  @override
  String get premiumYearly => 'Anual';

  @override
  String get premiumContinue => 'Continuar';

  @override
  String get premiumRestore => 'Restaurar compras';

  @override
  String get premiumTerms =>
      'A assinatura é renovada no fim de cada período até ser cancelada. Cancele quando quiser nas configurações da App Store ou do Google Play; ela continua ativa até o fim do período.';

  @override
  String get premiumStoreUnavailable =>
      'A loja não está respondendo agora. Tente de novo daqui a pouco para ver os preços.';

  @override
  String get premiumStoreUnavailableShort => 'Loja indisponível';

  @override
  String get premiumPending =>
      'A loja está processando seu pagamento. O Atcha+ é liberado sozinho assim que for confirmado.';

  @override
  String get premiumReceiptInUse =>
      'A assinatura desta conta da loja pertence a outra conta do Atcha HS.';

  @override
  String get premiumInvalid =>
      'Não foi possível verificar a compra. Se houve cobrança, fale com o suporte.';

  @override
  String get premiumTryLater =>
      'No momento não dá para verificar a compra. Se houve cobrança, fique tranquilo: vamos tentar de novo automaticamente.';

  @override
  String get premiumUnknownError =>
      'Não foi possível concluir a compra. Nada foi cobrado.';

  @override
  String get premiumNothingToRestore =>
      'Nenhuma assinatura encontrada para restaurar.';

  @override
  String get premiumActiveTitle => 'O Atcha+ está ativo.';

  @override
  String get premiumActiveByMe => 'Você ativou o Atcha+ para vocês dois.';

  @override
  String premiumActiveByPartner(String name) {
    return '$name ativou o Atcha+ para vocês dois.';
  }

  @override
  String premiumRenews(String date) {
    return 'Renova em $date.';
  }

  @override
  String premiumEnds(String date) {
    return 'Renovação desativada; ativo até $date.';
  }

  @override
  String get premiumManage => 'Gerenciar assinatura';

  @override
  String get premiumWelcome => 'O Atcha+ está ativo para vocês dois.';

  @override
  String get settingsName => 'Seu nome';

  @override
  String get settingsNameSheet => 'Como podemos te chamar?';

  @override
  String get settingsStartDate => 'O dia em que vocês ficaram juntos';

  @override
  String get settingsStartDateEmpty => 'Não definido';

  @override
  String get settingsLongDistance => 'A distância';

  @override
  String get settingsLongDistanceDetail =>
      'Mostra primeiro perguntas e ideias para casais a distância.';

  @override
  String settingsConnectedWith(String name) {
    return 'Conectado com $name';
  }

  @override
  String get settingsUnlink => 'Desconectar';

  @override
  String get settingsUnlinkTitle => 'Você está prestes a se desconectar';

  @override
  String get settingsUnlinkBody =>
      'O espaço de vocês fecha na hora para os dois: respostas, jogos, lembranças e fotos deixam de aparecer. Se vocês dois se reconectarem em até 30 dias, tudo volta; depois disso, é apagado de vez.';

  @override
  String get settingsUnlinkExportFirst => 'Baixar meus dados primeiro';

  @override
  String get settingsUnlinkConfirmTitle => 'Desconectar agora?';

  @override
  String get settingsUnlinkConfirmBody =>
      'Seu par também vai perder o acesso ao espaço compartilhado.';

  @override
  String get settingsUnlinkWord => 'desconectar';

  @override
  String get settingsUnlinked => 'Desconectado.';

  @override
  String get settingsSectionQuestions => 'Perguntas';

  @override
  String get settingsFlirty => 'Perguntas de flerte';

  @override
  String get settingsSectionNotifications => 'Notificações';

  @override
  String get settingsPushAllow => 'Permitir notificações';

  @override
  String get settingsPushAllowDetail =>
      'Avisamos quando seu par responder ou te escrever. No máximo dois lembretes por dia.';

  @override
  String get settingsPushDenied => 'Notificações desativadas';

  @override
  String get settingsPushDeniedDetail =>
      'Você pode ativá-las para o Atcha HS nas configurações do celular.';

  @override
  String get settingsPushUnavailable =>
      'Não foi possível conectar as notificações';

  @override
  String get settingsPushUnavailableDetail =>
      'Confira sua conexão e tente de novo. Suas preferências de notificação continuam salvas.';

  @override
  String get settingsNotifReminder => 'Lembretes diários';

  @override
  String get settingsPremium => 'Atcha+';

  @override
  String get settingsPremiumOn => 'Ativo';

  @override
  String get settingsSectionData => 'Privacidade e dados';

  @override
  String get settingsExport => 'Baixar meus dados';

  @override
  String get settingsExportReady => 'Seus dados estão prontos.';

  @override
  String get settingsSignOut => 'Sair';

  @override
  String get settingsSignOutTitle => 'Sair da conta?';

  @override
  String get settingsSignOutBody =>
      'Nada é apagado; tudo estará aqui quando você entrar de novo.';

  @override
  String get settingsDeleteAccount => 'Excluir minha conta';

  @override
  String get settingsDeleteTitle => 'Excluir sua conta?';

  @override
  String get settingsDeleteBody =>
      'Sua conta e o espaço de vocês são excluídos de vez: respostas, jogos, lembranças e fotos. Seu par vai ver que o espaço foi fechado. Se você tiver uma assinatura, cancele separadamente nas configurações da loja. Isso não pode ser desfeito.';

  @override
  String get settingsDeleteWord => 'excluir';

  @override
  String get settingsDeleteConfirm => 'Excluir minha conta de vez';

  @override
  String get pushPromptTitle => 'Quer saber quando seu par responder?';

  @override
  String get pushPromptBody =>
      'Quando seu par responder ou te escrever, e quando a pergunta de hoje estiver pronta. No máximo dois lembretes por dia; mude quando quiser nas Configurações.';

  @override
  String get pushPromptAllow => 'Ativar notificações';

  @override
  String get pushPromptLater => 'Agora não';

  @override
  String get commonSeeAll => 'Ver tudo';

  @override
  String get faceQuestion => 'Pergunta de hoje';

  @override
  String get faceWouldYouRather => 'O que você prefere?';

  @override
  String get faceCheckIn => 'Como você está?';

  @override
  String get faceTinyChallenge => 'Mini desafio';

  @override
  String get faceMemory => 'Uma lembrança';

  @override
  String get faceConversation => 'Conversa';

  @override
  String get faceActionPick => 'Escolha';

  @override
  String get faceActionCheckIn => 'Marque onde você está';

  @override
  String get faceActionChallenge => 'Fiz, deixa eu contar';

  @override
  String get faceActionMemory => 'Conte';

  @override
  String get faceOr => 'ou';

  @override
  String get faceChallengeThen => 'Depois escreva';

  @override
  String get faceConversationHint =>
      'Primeiro escrevam, depois conversem pessoalmente.';

  @override
  String todayGreeting(String greeting, String name) {
    return '$greeting, $name';
  }

  @override
  String get todayGreetingMorning => 'Bom dia';

  @override
  String get todayGreetingDay => 'Boa tarde';

  @override
  String get todayGreetingEvening => 'Boa noite';

  @override
  String get todayGreetingNight => 'Boa noite';

  @override
  String get presenceNeither => 'Esperando vocês dois';

  @override
  String presencePartnerAnswered(String name) {
    return '$name respondeu, sua vez';
  }

  @override
  String presenceYouAnswered(String name) {
    return 'Abrem juntas quando $name responder';
  }

  @override
  String get presenceAlmost =>
      'A sua está a caminho; depois as duas abrem juntas';

  @override
  String get presenceBoth => 'Vocês dois responderam. Abram juntos.';

  @override
  String get presenceRevealed =>
      'As respostas estão abertas. Deixe uma reação.';

  @override
  String get presenceSolo => 'Vocês vão abrir juntos quando seu par entrar';

  @override
  String get presenceSoloSealed =>
      'Lacrada; vocês vão abrir juntos quando seu par entrar';

  @override
  String get sealedYours => 'Sua resposta está lacrada';

  @override
  String sealedTheirs(String name) {
    return '$name lacrou a resposta';
  }

  @override
  String get voicesSame => 'Vocês escolheram igual';

  @override
  String get voicesDiffer => 'Vocês escolheram diferente';

  @override
  String get revealSave => 'Salvar';

  @override
  String get revealSaved => 'Salvo';

  @override
  String get roundOr => 'ou';

  @override
  String roundPartnerNotStarted(String name) {
    return '$name ainda não começou';
  }

  @override
  String roundPartnerProgress(int done, int total, String name) {
    return '$name · $done/$total';
  }

  @override
  String roundPartnerDone(String name) {
    return '$name terminou e está te esperando';
  }

  @override
  String get roundStepYou => 'Sua resposta';

  @override
  String get roundTotHint =>
      'Toque ou deslize; ao escolher, passa para a próxima';

  @override
  String get roundWhoHint => 'Escolha um de vocês';

  @override
  String get roundFlagAsk => 'Para você, isso é o quê?';

  @override
  String roundScenarioEyebrow(int index) {
    return 'Cenário $index';
  }

  @override
  String get roundScenarioYou => 'O que você faria?';

  @override
  String roundSealedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count respostas lacradas',
      one: '$count resposta lacrada',
    );
    return '$_temp0';
  }

  @override
  String get roundSealedNote => 'Abrem quando vocês dois terminarem.';

  @override
  String get deckOpen => 'Abrir a carta';

  @override
  String get deckNext => 'Próxima carta';

  @override
  String get deckToSummary => 'O que a gente descobriu?';

  @override
  String get scalePickHint => 'Escolha o ponto mais perto de você';

  @override
  String get scaleMiddle => 'Bem no meio';

  @override
  String get answerSeal => 'Lacrar e enviar';

  @override
  String get lockedYourCopy => 'Sua resposta';

  @override
  String get readyMoment => 'Os dois envelopes chegaram.';

  @override
  String get readyLead =>
      'Vocês dois responderam. Abram juntos; se estiverem lado a lado, no mesmo instante.';

  @override
  String get askTitle => 'Faça sua própria pergunta';

  @override
  String get introHowTitle => 'Como funciona';

  @override
  String introWithPartner(String name) {
    return 'Junto com $name';
  }

  @override
  String get introSecret =>
      'Sua escolha fica escondida; depois é a vez do seu par.';

  @override
  String get introTot1 =>
      'Rodada rápida: toque ou deslize e passa para a próxima.';

  @override
  String get introWho2 => 'Será que vocês vão apontar a mesma pessoa?';

  @override
  String get introFlags2 => 'Vermelho ou verde? Finque sua bandeira.';

  @override
  String get gamePackMixedShort => 'Um pouco de tudo';

  @override
  String get introStepYouAnswer => 'Você responde';

  @override
  String get introStepYouPick => 'Você escolhe';

  @override
  String introStepThenPartner(String name) {
    return 'Depois $name';
  }

  @override
  String get introStepReveal => 'Abram juntos';

  @override
  String get askLead =>
      'Escreva o que você tem curiosidade de saber. Abram as respostas depois que os dois responderem.';

  @override
  String get askText => 'Resposta escrita';

  @override
  String get askChoice => 'Opções';

  @override
  String get askBinary => 'Uma das duas';

  @override
  String askOption(int number) {
    return 'Opção $number';
  }

  @override
  String get askAddOption => 'Adicionar opção';

  @override
  String get askRemoveOption => 'Remover a última opção';

  @override
  String get askSend => 'Enviar pergunta';

  @override
  String get askRecent => 'As perguntas de vocês';

  @override
  String get askEmpty => 'Que a primeira pergunta seja sua.';

  @override
  String get askInvalid =>
      'Confira a pergunta e as opções. Cada opção precisa ser diferente.';

  @override
  String get askPartnerRequired =>
      'Conecte-se primeiro com seu par para compartilhar esta pergunta.';

  @override
  String get askPremium => 'Fazer suas próprias perguntas vem com o Atcha+.';

  @override
  String get askExplorePremium => 'Ver o Atcha+';

  @override
  String get askYourTurn => 'Sua vez';

  @override
  String get askWaiting => 'Esperando a resposta do seu par';

  @override
  String get askRevealed => 'Aberta junto';

  @override
  String get savedTitle => 'Salvas';

  @override
  String get savedLead => 'As respostas que vocês querem guardar juntos.';

  @override
  String get savedEmptyTitle => 'Um lugar para as favoritas.';

  @override
  String get savedEmptyBody =>
      'Toque no marcador de uma resposta aberta. As respostas de vocês dois ficam juntas aqui.';

  @override
  String get savedMore => 'Mostrar mais';

  @override
  String get todayTogetherTitle => 'Um pouco mais de nós';

  @override
  String get playHubGuidesTitle => 'Jornadas';

  @override
  String get playHubGuidesSubtitle => 'Sem pressa, passo a passo, juntos';

  @override
  String get playHubIdeasSubtitle => 'Coisinhas para fazer juntos';

  @override
  String playHubIdeasMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count ideias',
      one: '+$count ideia',
    );
    return '$_temp0';
  }

  @override
  String get playHubAskTitle => 'Faça sua própria pergunta';

  @override
  String get playHubAskBody =>
      'Escreva a pergunta que está na sua cabeça. Ela abre quando vocês dois responderem.';

  @override
  String get playHubSoloEyebrow => 'Primeiro, convide';

  @override
  String get guideCategoryConversation => 'Conversa';

  @override
  String get guideCategoryAppreciation => 'Gratidão';

  @override
  String get guideCategoryCommunication => 'Comunicação';

  @override
  String get guideCategoryTrust => 'Confiança';

  @override
  String get guideCategoryRepair => 'Reconciliação';

  @override
  String get guideCategoryRitual => 'Ritual';

  @override
  String guideMinutes(int count) {
    return '$count min';
  }

  @override
  String guideStepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count etapas',
      one: '$count etapa',
    );
    return '$_temp0';
  }

  @override
  String get guideCompletedBadge => 'Concluída';

  @override
  String get guideInProgressBadge => 'Em andamento';

  @override
  String get guidesTitle => 'Jornadas';

  @override
  String get guidesLead =>
      'Conversas curtas e pequenos rituais para fazer juntos, sem pressa. Cada uma leva de 5 a 15 minutos.';

  @override
  String get guidesFeaturedEyebrow => 'Para esta noite';

  @override
  String get guidesContinueEyebrow => 'De onde vocês pararam';

  @override
  String get guidesLoadErrorTitle => 'Não foi possível carregar as jornadas.';

  @override
  String get guidesEmptyTitle => 'Ainda não há jornadas.';

  @override
  String get guidesEmptyMessage =>
      'As novas jornadas aparecem aqui conforme forem adicionadas.';

  @override
  String get guideStepsTitle => 'Etapas';

  @override
  String get guideStepRead => 'Leiam juntos';

  @override
  String get guideStepTogether => 'Façam juntos';

  @override
  String get guideStepAnswer => 'Os dois respondem';

  @override
  String get guideStepAnswerHint =>
      'As respostas abrem quando os dois tiverem escrito.';

  @override
  String get guideStart => 'Começar a jornada';

  @override
  String get guideContinue => 'Continuar';

  @override
  String get guideUnlock => 'Liberar com o Atcha+';

  @override
  String get guideLockedNote =>
      'As jornadas são liberadas com o Atcha+: de agradecer até depois de uma briga, todas elas.';

  @override
  String get guideToneTitle =>
      'As perguntas de flerte estão desativadas agora.';

  @override
  String get guideToneMessage =>
      'Esta jornada está escondida porque um de vocês desativou nas Configurações. Se os dois deixarem ativado, ela volta a aparecer.';

  @override
  String get guideToneAction => 'Ir para Configurações';

  @override
  String get guideNotFoundTitle => 'Esta jornada não está mais aqui.';

  @override
  String get guideLoadErrorTitle => 'Não foi possível carregar a jornada.';

  @override
  String get guideBackToGuides => 'Voltar para as jornadas';

  @override
  String guideSessionProgress(int index, int total) {
    return '$index/$total';
  }

  @override
  String guideSessionProgressSemantics(int index, int total) {
    return 'Etapa $index de $total';
  }

  @override
  String get guideReadEyebrow => 'Leiam';

  @override
  String get guideTogetherEyebrow => 'Juntos';

  @override
  String get guideAnswerEyebrow => 'Só a sua resposta';

  @override
  String get guideNext => 'Próxima';

  @override
  String get guideFinish => 'Concluir';

  @override
  String get guideTimerStart => 'Iniciar o timer';

  @override
  String get guideTimerPause => 'Pausar';

  @override
  String get guideTimerResume => 'Retomar';

  @override
  String get guideTimerDone => 'O tempo acabou';

  @override
  String guideTimerSemantics(String time) {
    return 'Tempo restante $time';
  }

  @override
  String get guideSealedTitle => 'Sua resposta está lacrada.';

  @override
  String guideSealedBody(String name) {
    return 'Quando $name responder, vocês dois vão ver. Enquanto isso, você pode continuar.';
  }

  @override
  String get guideReadyTitle => 'Vocês dois responderam.';

  @override
  String get guideReadyBody =>
      'Abram as respostas juntos quando estiverem prontos.';

  @override
  String get guideReveal => 'Abrir as respostas';

  @override
  String get guideSave => 'Salvar';

  @override
  String get guideSaved => 'Salvo';

  @override
  String get guideDoneTitle => 'Vocês concluíram juntos.';

  @override
  String guideDoneBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count respostas abertas juntos. O que vocês salvaram espera em Nós.',
      one: '$count resposta aberta juntos. O que vocês salvaram espera em Nós.',
    );
    return '$_temp0';
  }

  @override
  String get guideWaitingTitle => 'Sua parte está pronta.';

  @override
  String guideWaitingBody(String name) {
    return 'Quando $name terminar, as respostas abrem para vocês dois.';
  }

  @override
  String guidePartnerProgress(String name, int done, int total) {
    return '$name · $done/$total';
  }

  @override
  String get guideBackToPlay => 'Voltar para Jogar';

  @override
  String get guideAnswersTitle => 'As respostas de vocês';

  @override
  String get themesTitle => 'Temas';

  @override
  String get themesLead =>
      'Escolham um tema e olhem mais de perto com jogos e jornadas.';

  @override
  String get themesLoadErrorTitle => 'Não foi possível carregar os temas.';

  @override
  String get themePlayAsTitle => 'Jogue este tema assim';

  @override
  String get themeFullRound => 'Rodada completa';

  @override
  String get themeShortRound => 'Rodada curta';

  @override
  String get themeGuidesTitle => 'Jornadas deste tema';

  @override
  String get themeLockedTitle => 'Este tema está no Atcha+.';

  @override
  String get themeLockedBody =>
      'Com o Atcha+, todos os temas, jogos e jornadas são liberados para vocês dois.';

  @override
  String get themeNotFoundTitle => 'Este tema não está mais aqui.';

  @override
  String get gameLimitTitle => 'Por hoje é só.';

  @override
  String get ideasFeaturedEyebrow => 'Para esta semana';

  @override
  String get ideasShortShelf => 'Curtinhas e gostosas';

  @override
  String get ideasShortShelfSubtitle => 'Menos de uma hora';

  @override
  String get ideasSavedShelf => 'As ideias salvas de vocês';

  @override
  String get ideasAllTitle => 'Todas as ideias';

  @override
  String ideasResultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ideias',
      one: '$count ideia',
    );
    return '$_temp0';
  }

  @override
  String ideasMinutes(int count) {
    return '$count min';
  }

  @override
  String ideasHours(int count) {
    return '$count h';
  }

  @override
  String get ideasBudgetFree => 'Grátis';

  @override
  String get ideasBudgetLow => 'Baixo custo';

  @override
  String get ideasBudgetMid => 'Custo médio';

  @override
  String ideasLockedTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mais $count ideias com o Atcha+',
      one: 'Mais uma ideia com o Atcha+',
    );
    return '$_temp0';
  }

  @override
  String get ideasLockedBody =>
      'De escapadas de fim de semana a surpresas em casa.';

  @override
  String ideasSaveSemantics(String title) {
    return 'Salvar: $title';
  }

  @override
  String ideasUnsaveSemantics(String title) {
    return 'Salva: $title. Toque para remover.';
  }

  @override
  String get ideasFiltersLabel => 'Filtros';

  @override
  String askFor(String name) {
    return 'Para $name';
  }

  @override
  String get askFormatLabel => 'Como vocês vão responder?';

  @override
  String get askLockedSample =>
      'Quando você imagina a gente envelhecendo juntos, o que vem primeiro à cabeça?';

  @override
  String get askAskedByYou => 'Você perguntou';

  @override
  String askAskedByPartner(String name) {
    return '$name perguntou';
  }

  @override
  String get askSoloLead =>
      'Quando seu par entrar, as perguntas vão e vêm entre vocês dois.';

  @override
  String get memoriesTitle => 'O histórico de vocês';

  @override
  String memoriesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lembranças',
      one: '$count lembrança',
    );
    return '$_temp0';
  }

  @override
  String memoriesPhotoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fotos',
      one: '$count foto',
    );
    return '$_temp0';
  }

  @override
  String get memoriesOnlyYou => 'Só vocês dois podem ver';

  @override
  String get memoriesAdd => 'Adicionar uma lembrança';

  @override
  String get memoriesEmptyTitle => 'Guardem juntos a primeira lembrança.';

  @override
  String get memoriesEmptyBody =>
      'Uma foto, algumas linhas, um dia pequeno. Tudo o que vocês guardarem aqui só vocês dois veem.';

  @override
  String get memoriesEmptyAction => 'Adicionar a primeira lembrança';

  @override
  String get memoriesLoadErrorTitle =>
      'Não foi possível carregar as lembranças.';

  @override
  String memoriesTileLabel(String title, String date) {
    return '$title, $date';
  }

  @override
  String memoryViewerCounter(int index, int total) {
    return '$index / $total';
  }

  @override
  String memoryViewerPhotoLabel(int index, int total) {
    return 'Foto $index de $total';
  }

  @override
  String memoryStorySignature(String name) {
    return '— $name';
  }

  @override
  String get memoryOpenPhotos => 'Ver as fotos em tela cheia';

  @override
  String usSinceDate(String date) {
    return 'Desde $date';
  }

  @override
  String get usUpcomingTitle => 'Em breve';

  @override
  String get usDatesEmptyTitle => 'Dias que merecem ser lembrados';

  @override
  String get usDatesEmptyBody =>
      'Adicionem aniversários, o aniversário de namoro e os dias que são de vocês. Eles aparecem aqui quando estiverem chegando.';

  @override
  String get usDatesEmptyAction => 'Adicionar uma data';

  @override
  String get usDateAdd => 'Nova data';

  @override
  String usCountdownDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dias',
      one: 'dia',
    );
    return '$_temp0';
  }

  @override
  String usCountdownMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'meses',
      one: 'mês',
    );
    return '$_temp0';
  }

  @override
  String usCountdownSemantics(String title, String date, String distance) {
    return '$title, $date, $distance';
  }

  @override
  String get usMemoriesEmptyTitle =>
      'A primeira lembrança de vocês vai morar aqui';

  @override
  String get usMemoriesEmptyBody =>
      'Uma foto, um lugar, uma frase. O que vocês guardarem só vocês dois veem.';

  @override
  String usInsightsAnsweredLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'perguntas respondidas juntos',
      one: 'pergunta respondida juntos',
    );
    return '$_temp0';
  }

  @override
  String get usInsightsEarly =>
      'Respondam mais algumas perguntas juntos e aqui vão aparecer notinhas sobre vocês dois.';

  @override
  String get timelineGuide => 'Jornada';

  @override
  String get timelineAsk => 'A pergunta de vocês';

  @override
  String insightsMonthDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Este mês vocês dois responderam em $count dias.',
      one: 'Este mês vocês dois responderam em $count dia.',
      zero: 'A primeira resposta conjunta do mês está esperando vocês.',
    );
    return '$_temp0';
  }

  @override
  String insightsThemesThisMonth(String pack) {
    return 'Este mês vocês conversaram mais sobre $pack.';
  }

  @override
  String insightsLearnedSentence(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vocês descobriram $count coisas novas um sobre o outro.',
      one: 'Vocês descobriram $count coisa nova um sobre o outro.',
    );
    return '$_temp0';
  }

  @override
  String get savedUnsave => 'Remover das salvas';

  @override
  String get savedRemoved => 'Removida das salvas.';

  @override
  String get savedUndo => 'Desfazer';

  @override
  String savedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count respostas',
      one: '$count resposta',
    );
    return '$_temp0';
  }

  @override
  String get savedOpen => 'Abrir as respostas';

  @override
  String get datesAnniversaryHint => 'A data de início fica nas Configurações';

  @override
  String datesDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dias',
      one: 'dia',
    );
    return '$_temp0';
  }

  @override
  String get datesFieldKind => 'Que tipo de dia é?';

  @override
  String get datesLater => 'Mais adiante';

  @override
  String get datesNextUp => 'A seguir';

  @override
  String get datesPastSection => 'Passadas';

  @override
  String get datesRecurringHint => 'Desativado, é lembrado só uma vez.';

  @override
  String get datesThisMonth => 'Este mês';

  @override
  String get datesTodayCheer => 'Hoje é o dia de vocês.';

  @override
  String datesYearCount(int count) {
    return 'Ano $count';
  }

  @override
  String welcomePage(int page, int total) {
    return 'História $page de $total';
  }

  @override
  String get lockedWaitEyebrow => 'Enquanto espera';

  @override
  String get lockedWaitPlayTitle => 'Um jogo juntos';

  @override
  String get lockedWaitPlayBody =>
      'Comece uma rodada curta; seu par joga quando for a vez dele.';

  @override
  String get lockedWaitMemoryTitle => 'Adicione uma lembrança';

  @override
  String get lockedWaitMemoryBody =>
      'Que uma foto de hoje fique na história de vocês.';

  @override
  String get premiumForBoth => 'Uma assinatura, para vocês dois.';

  @override
  String premiumForBothDetail(String name) {
    return 'Nada a mais para pagar por $name.';
  }

  @override
  String get premiumForBothSolo =>
      'Quando seu par entrar, é liberado para ele também.';

  @override
  String get premiumFeaturesTitle => 'Com o Atcha+';

  @override
  String get premiumFeatIdeas => 'Todas as ideias de encontro';

  @override
  String get premiumFeatIdeasDetail => 'Em casa, na rua ou a distância';

  @override
  String get premiumMonthlyDetail => 'Renova todo mês';

  @override
  String get premiumYearlyDetail => 'Renova uma vez por ano';

  @override
  String get premiumPendingTitle => 'Aguardando aprovação';

  @override
  String get premiumErrorTitle => 'A compra não foi concluída';

  @override
  String get premiumRestoreTitle => 'Nenhuma assinatura encontrada';

  @override
  String get premiumSuccessEyebrow => 'Boas-vindas';

  @override
  String get premiumActiveUnlocked => 'Liberado para vocês dois';

  @override
  String premiumActiveManagedBy(String name) {
    return '$name gerencia a assinatura.';
  }

  @override
  String get settingsHeaderEdit => 'Editar seu perfil';

  @override
  String settingsCoupleNames(String you, String partner) {
    return '$you & $partner';
  }

  @override
  String get settingsSectionRelationship => 'O relacionamento de vocês';

  @override
  String get settingsSectionAccount => 'Conta';

  @override
  String get settingsNotifSummaryAsk => 'Ainda sem permissão';

  @override
  String get settingsFlirtyExplain =>
      'Sua escolha é privada. Se um de vocês desativar, as perguntas de flerte param para os dois.';

  @override
  String get settingsFlirtyYou => 'Você';

  @override
  String get settingsFlirtyStateOn => 'Ativadas';

  @override
  String get settingsFlirtyStateOff => 'Desativadas';

  @override
  String get settingsFlirtyStateHidden => 'Privado';

  @override
  String get settingsLicenses => 'Licenças e créditos';

  @override
  String get settingsLicensesDetail => 'Fontes, ilustrações e código aberto';

  @override
  String get settingsPremiumTeaser =>
      'As três de Hoje, todos os jogos e jornadas';

  @override
  String get settingsPremiumActiveDetail => 'Liberado para vocês dois';

  @override
  String get profileTitle => 'Seu perfil';

  @override
  String get profileAddPhoto => 'Adicionar uma foto';

  @override
  String get profileChangePhoto => 'Trocar foto';

  @override
  String get profileRemovePhoto => 'Remover foto';

  @override
  String profilePhotoPrivacy(String name) {
    return 'Só $name pode ver sua foto.';
  }

  @override
  String get profilePhotoPrivacySolo => 'Só seu par vai ver sua foto.';

  @override
  String get profilePhotoClean =>
      'Antes do envio, tiramos da foto a localização e outros dados escondidos.';

  @override
  String get profileUploading => 'Enviando foto…';

  @override
  String get profilePhotoUpdated => 'Sua foto foi atualizada.';

  @override
  String get profilePhotoRemoved => 'Sua foto foi removida.';

  @override
  String get profilePhotoDenied =>
      'O Atcha HS não tem acesso às suas fotos. Você pode permitir nas configurações do celular.';

  @override
  String get profilePhotoUnreadable =>
      'Não foi possível abrir esta foto. Tente outra.';

  @override
  String get profilePhotoTooLarge =>
      'Esta foto é grande demais. Tente uma menor.';

  @override
  String get profileRemoveTitle => 'Remover sua foto?';

  @override
  String get profileRemoveBody => 'No lugar dela aparece sua inicial.';

  @override
  String get profileRemoveConfirm => 'Remover';

  @override
  String get profilePhotoLabel => 'Sua foto de perfil';

  @override
  String get profileEditPhotoLabel => 'Editar sua foto';

  @override
  String get profileSectionAbout => 'Sobre você';

  @override
  String get notifLead =>
      'Só o que importa para vocês dois. O resto fica em silêncio.';

  @override
  String get notifGrantedTitle => 'Ativadas neste celular';

  @override
  String get notifGrantedDetail => 'Escolha abaixo quais você quer receber.';

  @override
  String get notifDeniedNote =>
      'Essas escolhas ficam esperando até você permitir as notificações no celular.';

  @override
  String get pushPromptEyebrow => 'Respostas reveladas';

  @override
  String get connectedNextEyebrow => 'O que espera vocês agora';

  @override
  String get connectedNextDaily =>
      'A pergunta de hoje está esperando vocês dois';

  @override
  String get connectedNextPlay => 'Os jogos para jogar juntos foram liberados';

  @override
  String get connectedNextUs =>
      'As lembranças e datas de vocês vão se juntar em Nós';

  @override
  String get settingsSectionAppearance => 'Aparência';

  @override
  String get settingsThemeRed => 'Bordô';

  @override
  String get settingsThemeRedDetail => 'Vinho da noite, rosa e marfim';

  @override
  String get settingsThemeYellow => 'Sol';

  @override
  String get settingsThemeYellowDetail => 'Mel, pêssego e creme';

  @override
  String get settingsThemeNote => 'Muda só neste aparelho.';

  @override
  String get legalPrivacy => 'Política de Privacidade';

  @override
  String get legalTerms => 'Termos de Uso';

  @override
  String get connectedSharedSpace => 'Agora vocês dividem um só espaço.';

  @override
  String get authServerFailed =>
      'Não conseguimos enviar o código agora. Tente de novo em alguns minutos.';

  @override
  String get gameStartMixed => 'Começar variado';

  @override
  String gameStartWithTheme(String theme) {
    return 'Começar · $theme';
  }

  @override
  String get gameThemeOptional => 'Tema';

  @override
  String get premiumPrivateBeta => 'Acesso ao beta privado';

  @override
  String get navExplore => 'Explorar';

  @override
  String get navDiscuss => 'Conversar';

  @override
  String get navTimeline => 'Histórico';

  @override
  String reactionChipSemantics(String emoji, int count, String who) {
    return '$emoji, $count: $who';
  }

  @override
  String get reactionAdd => 'Adicionar uma reação';

  @override
  String get reactionPickerTitle => 'Escolha uma reação';

  @override
  String get reactionTypeHint => 'Digite qualquer outro emoji';

  @override
  String get reactionGroupLove => 'Amor';

  @override
  String get reactionGroupLaugh => 'Risadas';

  @override
  String get reactionGroupFeel => 'Sentimentos';

  @override
  String get reactionGroupThink => 'Pensativo';

  @override
  String get reactionGroupHands => 'Mãos';

  @override
  String get reactionGroupParty => 'Comemorar';

  @override
  String get reactionGroupThings => 'Coisinhas';

  @override
  String get discussNotFoundTitle => 'Esta conversa não está mais aqui';

  @override
  String get discussNotFoundBody =>
      'Ela pode ter sido removida ou não estar mais no espaço de vocês.';

  @override
  String get discussAnswerFirst =>
      'Responda primeiro. Depois você vê as duas respostas e a conversa de vocês aqui.';

  @override
  String get discussAnswerAction => 'Responder';

  @override
  String get discussKindDaily => 'Pergunta do dia';

  @override
  String get discussKindCustom => 'A pergunta de vocês';

  @override
  String get discussKindGuide => 'Jornada';

  @override
  String get discussKindQuiz => 'Quiz';

  @override
  String get discussKindGame => 'Jogo';

  @override
  String discussPartnerPending(String name) {
    return '$name ainda não respondeu';
  }

  @override
  String get discussPartnerPendingShort => 'aguardando';

  @override
  String get discussSame => 'Vocês escolheram igual';

  @override
  String get discussDifferent => 'Vocês escolheram diferente';

  @override
  String get discussThreadEmpty =>
      'Ninguém escreveu ainda. Diga você a primeira palavra.';

  @override
  String get discussToday => 'Hoje';

  @override
  String get discussYesterday => 'Ontem';

  @override
  String get discussThreadLabel => 'Conversa';

  @override
  String get discussRetry => 'Enviar de novo';

  @override
  String get discussFailedRetry => 'Não enviado · Tentar de novo';

  @override
  String get discussSending => 'Enviando…';

  @override
  String get discussSend => 'Enviar';

  @override
  String get discussSaved => 'Salvas';

  @override
  String get discussSubtitle =>
      'O que vocês responderam juntos e o que conversaram sobre isso.';

  @override
  String get discussFilterAll => 'Tudo';

  @override
  String get discussFilterQuestions => 'Perguntas';

  @override
  String get discussFilterQuizzes => 'Quizzes';

  @override
  String get discussFilterGames => 'Jogos';

  @override
  String get discussEmptyTitle => 'Ainda não tem nada aqui';

  @override
  String get discussEmptyBody =>
      'Respondam a pergunta de hoje e ela aparece aqui, pronta para a conversa.';

  @override
  String get discussEmptyFilteredBody => 'Ainda não há nada deste tipo.';

  @override
  String discussMessageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mensagens',
      one: '$count mensagem',
    );
    return '$_temp0';
  }

  @override
  String get todayQuizLabel => 'Quiz de hoje';

  @override
  String get todayGameLabel => 'Jogo de hoje';

  @override
  String todayRoundWaiting(String name) {
    return 'Esperando $name';
  }

  @override
  String get todayRoundDone => 'Resultados abertos';

  @override
  String get todayRoundNeedsPartner =>
      'Quando seu par entrar, todo dia um quiz e um jogo vão esperar vocês aqui.';

  @override
  String get todayRoundNone =>
      'Não deu para preparar hoje. Tem mais em Explorar.';

  @override
  String get introSideBySide =>
      'Cada um responde por si; no fim, vejam lado a lado.';

  @override
  String get exploreQuizzesTitle => 'Quizzes';

  @override
  String get exploreQuizzesSubtitle =>
      'Cinco perguntas cada. No fim, vejam as respostas lado a lado.';

  @override
  String get exploreGamesTitle => 'Jogos';

  @override
  String get exploreGamesSubtitle =>
      'Cinco escolhas rápidas. Será que vocês estão do mesmo lado?';

  @override
  String get bizPremiumTitle => 'Atcha+';

  @override
  String get bizPremiumActive => 'Liberado para vocês dois.';

  @override
  String get bizPremiumUpsell => 'As três de Hoje, todo o Explorar.';

  @override
  String get todayQuestionLabel => 'Pergunta do dia';

  @override
  String get roundPrevious => 'Anterior';

  @override
  String get roundSkip => 'Pular';

  @override
  String get roundFinish => 'Concluir';

  @override
  String get roundSkippedTitle => 'Algumas perguntas ficaram sem resposta';

  @override
  String roundSkippedBody(int count) {
    return 'Você pulou $count perguntas. Concluir mesmo assim?';
  }

  @override
  String get roundReturn => 'Voltar';

  @override
  String get memoryConversation => 'Conversem sobre esta lembrança';

  @override
  String get settingsNotifMessages => 'Mensagens';

  @override
  String get settingsNotifMemories => 'Lembranças';

  @override
  String get settingsNotifReactions => 'Reações';

  @override
  String get discussOlderMessages => 'Mensagens anteriores';

  @override
  String get memoriesOlder => 'Lembranças anteriores';

  @override
  String get messageComposerHint => 'Escreva uma mensagem…';

  @override
  String todayQuizInvitation(String topic) {
    return '$topic · Pequenas descobertas';
  }

  @override
  String todayGameInvitation(String topic) {
    return '$topic · Vá pelo coração';
  }

  @override
  String get settingsNotifReminderHour => 'Horário do lembrete';

  @override
  String settingsNotifReminderAt(String hour) {
    return '${hour}h';
  }

  @override
  String get waitingRoomTitle => 'Sua parte está pronta';

  @override
  String waitingRoomBody(String name) {
    return 'Quando $name entrar, as respostas de vocês abrem juntas. Enquanto isso:';
  }

  @override
  String get waitingRoomBodyAnonymous =>
      'Quando seu par entrar, as respostas de vocês abrem juntas. Enquanto isso:';

  @override
  String get waitingRoomAnswerFirst =>
      'Deixe primeiro sua resposta à pergunta de hoje; ela abre junto com a do seu par quando ele entrar.';

  @override
  String get waitingRoomShare => 'Compartilhe seu convite';

  @override
  String get waitingRoomIdea => 'Salve uma ideia de encontro';

  @override
  String get waitingRoomDate =>
      'Adicione a data de início de vocês ou um dia especial';

  @override
  String get dailySkip => 'Pular esta pergunta';

  @override
  String get dailySkipTitle => 'Pular esta?';

  @override
  String get dailySkipBody =>
      'Outra pergunta entra no lugar para vocês dois. Vocês podem pular uma pergunta por dia.';

  @override
  String get dailySkipAnother => 'Mostrar outra pergunta';

  @override
  String get dailySkipNotForUs => 'Não é a nossa cara';

  @override
  String get dailySkipNotForUsDetail =>
      'Ela não volta para vocês, e nosso time de conteúdo vai ver isso.';

  @override
  String get failureAlreadyAnswered =>
      'Alguém já respondeu esta pergunta, então não dá para pular.';

  @override
  String get failureSkipLimit =>
      'Vocês já pularam uma pergunta hoje. Amanhã chega uma nova.';

  @override
  String get failureNotToday =>
      'Esta não é mais a pergunta de hoje. Atualize a página.';

  @override
  String get failureQuestionChanged =>
      'A pergunta de hoje acabou de mudar. Volte para ver a nova.';

  @override
  String get whyTitle => 'Por que esta pergunta?';

  @override
  String whyConstructBody(String construct) {
    String _temp0 = intl.Intl.selectLogic(construct, {
      'curiosity': 'Uma perguntinha curiosa para vocês se conhecerem de novo.',
      'self_disclosure': 'Dividir um pedacinho de você; quando é dos dois lados, pode aproximar.',
      'responsiveness': 'O que importa não é tanto a resposta, e sim como ela é recebida: ser ouvido e compreendido.',
      'capitalization':
          'Celebrar juntos algo bom deixa os bons momentos mais visíveis.',
      'appreciation':
          'Colocar em palavras as pequenas gentilezas que você percebe.',
      'self_expansion':
          'Imaginar ou experimentar juntos coisas novas e empolgantes.',
      'repair':
          'Conversar sobre como vocês se reencontram depois de uma tensão.',
      'shared_meaning': 'Conversar sobre os sonhos, os rituais e o que faz de vocês um “nós”.',
      'family_boundaries':
          'Conversar sobre o “nós” que vocês constroem entre duas famílias.',
      'play': 'Rir e se divertir juntos também faz parte de um relacionamento.',
      'sexual_communication':
          'Conseguir falar de intimidade com leveza e respeito.',
      'other': 'Uma perguntinha curiosa para vocês se conhecerem de novo.',
    });
    return '$_temp0';
  }

  @override
  String get whyNoEvidence =>
      'Não ligamos esta pergunta a uma pesquisa; ela está aqui para conversar e curtir.';

  @override
  String revealBridge(String followup) {
    String _temp0 = intl.Intl.selectLogic(followup, {
      'capitalize': 'Celebrem a notícia boa: qual foi a melhor parte?',
      'validate': 'Antes de resolver qualquer coisa: diga em uma frase o que você entendeu.',
      'curiosity': 'Ficou curioso para saber por que essa escolha?',
      'action': 'Querem transformar isso em um pequeno passo nesta semana?',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get microUnderstood => 'Te entendo';

  @override
  String get microDidntKnow => 'Eu não sabia disso';

  @override
  String get microCurious => 'Me conta mais';

  @override
  String get microFeelsGood => 'Isso me fez bem';

  @override
  String get microSent => 'Enviado para a conversa';

  @override
  String get settingsSafety => 'Ajuda e segurança';

  @override
  String get safetyLead =>
      'O Atcha HS não é terapia nem aconselhamento. As perguntas servem para começar conversas; elas não dão nota nem diagnosticam o relacionamento.';

  @override
  String get safetyProfessional =>
      'Para o que está difícil, conversar com um psicólogo ou uma terapeuta de casal pode ser um bom passo.';

  @override
  String get premiumFreeTitle => 'Sempre grátis';

  @override
  String get premiumFreeList =>
      'Uma experiência de Hoje por dia · O jogo da semana · Conversa e todas as suas conversas · Memórias e fotos · Neste dia · Dias importantes e seus planos · Nosso ano e a Cápsula do tempo · Personalização, segurança e configurações da conta · Exportar seus dados';

  @override
  String premiumYearlyRenewal(String price, String date) {
    return '$price no total, uma vez por ano. Começando hoje, renova em $date; com teste grátis, o primeiro pagamento vem depois do teste.';
  }

  @override
  String premiumMonthlyRenewal(String price, String date) {
    return '$price, uma vez por mês. Começando hoje, renova em $date.';
  }

  @override
  String get ideasNoneTitle => 'Nenhuma ideia para mostrar agora.';

  @override
  String get ideasNoneMessage =>
      'As ideias chegam aqui em breve. Volte daqui a pouco.';

  @override
  String get ideasShelfError =>
      'Não foi possível carregar as ideias de encontro.';

  @override
  String get ideasShelfEmpty => 'Nenhuma ideia de encontro para mostrar agora.';

  @override
  String get planMake => 'Fazer um plano';

  @override
  String get planOpen => 'Abrir o plano';

  @override
  String get planEditTitle => 'O plano de vocês';

  @override
  String get planEditLead =>
      'Tudo opcional. Adicionem o que já sabem; o resto pode esperar.';

  @override
  String get planVenueLabel => 'Lugar';

  @override
  String get planVenueHint => 'Adicione um lugar: um café, um parque, em casa…';

  @override
  String get planWhenLabel => 'Quando?';

  @override
  String get planWhenDate => 'Escolher um dia';

  @override
  String get planWhenThisWeek => 'Esta semana';

  @override
  String get planWhenThisWeekend => 'Este fim de semana';

  @override
  String get planWhenNextWeek => 'Semana que vem';

  @override
  String get planDatePickerTitle => 'Qual dia?';

  @override
  String get planPhotoLabel => 'Foto';

  @override
  String get planPhotoAdd => 'Adicionar uma foto';

  @override
  String get planPhotoReplace => 'Trocar';

  @override
  String get planPhotoRemove => 'Remover';

  @override
  String get planPhotoSemantics => 'A foto do plano de vocês';

  @override
  String get planRemindLabel => 'Lembrar no dia anterior';

  @override
  String get planBroadNote =>
      'Escolham o dia certinho e a gente lembra no dia anterior.';

  @override
  String get planSave => 'Salvar o plano';

  @override
  String get planEyebrow => 'O plano de vocês';

  @override
  String get planEdit => 'Editar';

  @override
  String get planNoDetails =>
      'Salvo, nada mais por enquanto. Se quiserem, adicionem um dia, um lugar ou uma foto.';

  @override
  String get planRemindOn => 'Lembrete no dia anterior';

  @override
  String get planRemindOff => 'Sem lembrete';

  @override
  String get planPast => 'A data deste plano já passou.';

  @override
  String get planMissingNotice =>
      'Esse plano não existe mais. Aqui estão as ideias de encontro de vocês.';

  @override
  String get planForget => 'Remover o plano';

  @override
  String get planForgetConfirmTitle => 'Remover este plano?';

  @override
  String get planForgetConfirmBody =>
      'A ideia sai das salvas; o lugar, o dia e a foto que vocês adicionaram são apagados.';

  @override
  String get planShelfTitle => 'Os planos de vocês';

  @override
  String get togetherKindQuiz => 'Quiz';

  @override
  String get togetherKindGame => 'Jogo';

  @override
  String get togetherKindGuide => 'Jornada';

  @override
  String togetherPartnerStarted(String name) {
    return '$name começou · Sua vez';
  }

  @override
  String get togetherYouStarted => 'Continue de onde parou';

  @override
  String togetherPartnerNext(String name) {
    return 'Você terminou · Agora é $name';
  }

  @override
  String get togetherResultsReady => 'As respostas estão prontas para abrir';

  @override
  String togetherSemantics(String kind, String title, String status) {
    return '$kind: $title. $status';
  }

  @override
  String get guideHowTitle => 'Como funciona';

  @override
  String guideHowAnswers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cada um responde $count perguntas por conta própria.',
      one: 'Cada um responde uma pergunta por conta própria.',
    );
    return '$_temp0 As respostas abrem juntas quando os dois tiverem respondido.';
  }

  @override
  String guideHowTogether(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count etapas vocês fazem juntos:',
      one: 'Uma etapa vocês fazem juntos:',
    );
    return '$_temp0 lado a lado ou numa ligação, conversando.';
  }

  @override
  String guideHowTime(int minutes) {
    return 'Cerca de $minutes minutos no total. Pausem quando quiserem e continuem depois.';
  }

  @override
  String get guideHowDone =>
      'Fica concluída quando as respostas dos dois abrem, e continua em Conversar.';

  @override
  String guideAnswerInstruction(String name) {
    return 'Escreva sua própria resposta. $name ainda não pode ver; ela abre quando os dois tiverem respondido.';
  }

  @override
  String guidePartnerNotStarted(String name) {
    return '$name ainda não começou';
  }

  @override
  String guidePartnerAnswering(String name, int done, int total) {
    return '$name está respondendo · $done/$total';
  }

  @override
  String guidePartnerDone(String name) {
    return '$name terminou as respostas';
  }

  @override
  String get discussUnreadSemantics => 'Mensagem nova';

  @override
  String get premiumFeatToday => 'Todo o Hoje';

  @override
  String get premiumFeatTodayDetail =>
      'Pergunta, quiz e jogo: os três, todo dia';

  @override
  String get premiumFeatExplore => 'Todo o Explorar';

  @override
  String get premiumFeatExploreDetail =>
      'Todos os jogos, quizzes e jornadas, suas próprias perguntas e os pacotes especiais';

  @override
  String get premiumFeatNew => 'Novos conteúdos do Atcha+';

  @override
  String get premiumFeatNewDetail =>
      'Novos temas e jornadas conforme forem chegando';

  @override
  String get atchaPlus => 'Atcha+';

  @override
  String get todayLockedStatus => 'Liberado com o Atcha+';

  @override
  String todayLockedSemantics(String title) {
    return '$title. Precisa do Atcha+. Toque para ver o Atcha+.';
  }

  @override
  String get todayFreeNote =>
      'Hoje uma está liberada para vocês; as três com o Atcha+.';

  @override
  String get exploreLockedTitle => 'O Explorar é liberado com o Atcha+';

  @override
  String get exploreLockedBody =>
      'Jogos, quizzes, jornadas e ideias de encontro são liberados para vocês dois com o Atcha+. Deem uma olhada por aqui.';

  @override
  String previewPaywallNote(String date) {
    return 'O acesso de boas-vindas de três dias termina em $date. Depois, uma do Hoje continua liberada; com o Atcha+, tudo.';
  }

  @override
  String get previewTitle => 'Acesso de boas-vindas ativo';

  @override
  String get personalizationTitle => 'Para vocês';

  @override
  String get personalizationLead =>
      'Algumas preferências opcionais. As escolhas dos dois orientam as sugestões, e sobra espaço para outros temas.';

  @override
  String get personalizationStage => 'O relacionamento de vocês agora';

  @override
  String get personalizationOptional => 'Opcional; mude quando quiser.';

  @override
  String get stageDiscovering => 'Acabamos de começar';

  @override
  String get stageEstablished => 'Estamos juntos há bastante tempo';

  @override
  String get stageCommitted => 'Noivos / casados';

  @override
  String get stageLongDistance => 'A distância';

  @override
  String get personalizationTopics => 'Temas que te deixam curioso';

  @override
  String get personalizationTopicsNote =>
      'Até seis temas. Suas escolhas não são mostradas uma a uma para seu par.';

  @override
  String get personalizationSaved => 'Preferências salvas.';

  @override
  String get memoryResurfacingTitle => 'Neste mesmo dia';

  @override
  String get memoryResurfacingLead =>
      'Lembranças deste mesmo dia em anos anteriores.';

  @override
  String get reportTitle => 'Denunciar';

  @override
  String get reportLead =>
      'Esta denúncia é privada e não envia nenhuma notificação para seu par. Não é um serviço de emergência.';

  @override
  String get reportReason => 'Por que você está denunciando?';

  @override
  String get reportHarassment => 'Ofensas ou assédio';

  @override
  String get reportCoercion => 'Pressão ou ameaças';

  @override
  String get reportSexual => 'Conteúdo sexual indesejado';

  @override
  String get reportSpam => 'Spam';

  @override
  String get reportOther => 'Outro motivo';

  @override
  String get reportDetail => 'Quer acrescentar algo? (Opcional)';

  @override
  String get reportSubmit => 'Enviar denúncia';

  @override
  String get reportSent =>
      'Recebemos sua denúncia. Ela não será mostrada ao seu par.';

  @override
  String get legalAcceptanceTitle => 'Antes de começar';

  @override
  String get legalAcceptanceAdult => 'Tenho 18 anos ou mais.';

  @override
  String get legalAcceptanceTerms => 'Aceito os Termos de Uso.';

  @override
  String get legalAcceptancePrivacy =>
      'Você pode ler nossa Política de Privacidade. Esta confirmação não é um consentimento de marketing.';

  @override
  String get legalAcceptanceContinue => 'Confirmar e continuar';

  @override
  String get inboxTitle => 'Notificações';

  @override
  String get inboxLead =>
      'As últimas do seu par e o que está esperando por você.';

  @override
  String get inboxEmptyTitle => 'Tudo em dia.';

  @override
  String get inboxEmptyBody =>
      'Quando seu par escrever, responder ou te cutucar, você vê aqui.';

  @override
  String get inboxLoadError => 'Não foi possível carregar as notificações.';

  @override
  String get inboxMore => 'Mostrar anteriores';

  @override
  String get inboxBell => 'Notificações';

  @override
  String inboxBellUnread(int count) {
    return 'Notificações, $count não lidas';
  }

  @override
  String get inboxUnavailable => 'Isso não existe mais; abrindo a seção.';

  @override
  String inboxMessageOne(String name) {
    return '$name te escreveu';
  }

  @override
  String inboxMessageMany(String name, int count) {
    return '$name: $count mensagens novas';
  }

  @override
  String inboxMemoryMessage(String name) {
    return '$name comentou uma lembrança';
  }

  @override
  String inboxMemoryAdded(String name) {
    return '$name adicionou uma lembrança';
  }

  @override
  String inboxAnswered(String name) {
    return '$name respondeu a pergunta de hoje';
  }

  @override
  String get inboxRevealed => 'As respostas de vocês abriram juntas';

  @override
  String inboxReacted(String name) {
    return '$name reagiu à sua resposta';
  }

  @override
  String inboxAsked(String name) {
    return '$name te fez uma pergunta';
  }

  @override
  String inboxGameStarted(String name) {
    return '$name começou um jogo';
  }

  @override
  String inboxGameTurn(String name) {
    return '$name terminou a vez · Sua vez';
  }

  @override
  String get inboxGameResults => 'Os resultados do jogo estão abertos';

  @override
  String inboxGuideStarted(String name) {
    return '$name começou uma jornada';
  }

  @override
  String inboxGuideTurn(String name) {
    return '$name terminou as etapas da jornada · Sua vez';
  }

  @override
  String get inboxGuideResults => 'As respostas da jornada estão abertas';

  @override
  String inboxNudge(String name) {
    return '$name te cutucou';
  }

  @override
  String inboxJoined(String name) {
    return '$name entrou · Agora são vocês dois';
  }

  @override
  String inboxPremium(String name) {
    return '$name ativou o Atcha+ para vocês dois';
  }

  @override
  String get inboxPlan => 'O plano de vocês está chegando';

  @override
  String get inboxDate => 'Um dia importante está chegando';

  @override
  String get inboxOther => 'Tem novidade';

  @override
  String get strengthenTitle =>
      'Como esta atividade ajuda a fortalecer o relacionamento de vocês?';

  @override
  String settingsTogetherDays(String name, int days) {
    return 'Juntos com $name há $days dias.';
  }

  @override
  String get settingsSectionLegal => 'Jurídico';

  @override
  String get settingsNotifEnabled => 'Receber notificações';

  @override
  String get settingsNotifActivities => 'Atividades';

  @override
  String get settingsNotifPlans => 'Planos e datas importantes';

  @override
  String get settingsUnlinkPartner => 'Desconectar do seu par';

  @override
  String get inboxWeeklyReport => 'O resumo semanal de vocês está pronto.';

  @override
  String memoryEditedBy(String name) {
    return 'editado por $name';
  }

  @override
  String get strengthenDone => 'Entendi';

  @override
  String askHintWith(String nameWith) {
    return 'Escreva uma pergunta para responder junto com $nameWith.';
  }

  @override
  String get askHintHearts =>
      'Escreva uma frase; cada um dá de 1 a 5 corações.';

  @override
  String get askHintRank =>
      'O que vocês vão ordenar? Escreva e adicione os itens abaixo.';

  @override
  String get askKindQuestion => 'Pergunta';

  @override
  String get askKindHearts => 'Quantos corações?';

  @override
  String get askKindRank => 'Ordene';

  @override
  String inboxDuelInvite(String name) {
    return '$name te chamou para o Duelo da semana';
  }

  @override
  String get todayExploreCta => 'Mais jogos esperam vocês no Explorar';

  @override
  String get historyAnswerLabel => 'Resposta';

  @override
  String get duelDuelWeek => 'Duelo da semana';

  @override
  String get duelDuelWeek2 => 'DUELO DA SEMANA';

  @override
  String duelOptions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count opções',
      one: '$count opção',
    );
    return '$_temp0';
  }

  @override
  String get duelAreBothHere => 'Vocês dois estão aqui';

  @override
  String duelJoinedWaitingFor(String partner) {
    return 'Você entrou · esperando $partner';
  }

  @override
  String duelJoinedWaitingFor2(String partner) {
    return '$partner entrou · esperando você';
  }

  @override
  String get duelWaitingForBoth => 'Esperando vocês dois';

  @override
  String get duelDuelStartsWhenAre =>
      'O duelo começa quando vocês dois estiverem aqui. Cada rodada avança quando os dois escolhem o mesmo lado.';

  @override
  String get duelAgree => 'Vocês concordam';

  @override
  String duelDifferPickAgainUntil(String value, String partner, String value2) {
    return 'Vocês escolheram diferente: você “$value”, $partner “$value2”. Escolham de novo até concordar.';
  }

  @override
  String duelChoosing(String partner) {
    return '$partner está escolhendo…';
  }

  @override
  String duelPickedTurn(String partner) {
    return '$partner escolheu, sua vez';
  }

  @override
  String get duelBothPick => 'Os dois escolhem';

  @override
  String get duelLeaderStays => 'O líder fica';

  @override
  String duelLeaderWins(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vitórias',
      one: '$count vitória',
    );
    return 'Líder · $_temp0';
  }

  @override
  String get duelLeader => 'Líder';

  @override
  String get duelOr => 'ou';

  @override
  String get duelChallenger => 'Desafiante';

  @override
  String get duelPick => 'Sua escolha';

  @override
  String get duelSharedChampion => 'O campeão de vocês';

  @override
  String get duelNewDuelArrivesOn => 'Um novo duelo chega na segunda.';

  @override
  String get duelNewTopicEveryWeek =>
      'Um tema novo toda semana: eliminem as opções juntos e achem o favorito de vocês.';

  @override
  String duelNotificationSent(String partner, String partnerDative) {
    return 'Notificação enviada para $partner';
  }

  @override
  String duelInvite(String partner, String partnerAccusative) {
    return 'Convidar $partner';
  }

  @override
  String get soloText => 'Você';

  @override
  String get soloPartner => 'Seu par';

  @override
  String get soloNoQuestionsYet => 'Ainda não há perguntas';

  @override
  String get soloNothingLeftForThis =>
      'Não sobrou pergunta deste jogo para um celular só. Tentem outro.';

  @override
  String get soloStart => 'Começar';

  @override
  String get soloOnOnePhone => 'NUM CELULAR SÓ';

  @override
  String get soloOneAnswersThenHands =>
      'Um responde e passa o celular para o outro; quando os dois terminarem, as respostas abrem juntas.';

  @override
  String get soloFirstPlayer => 'Joga primeiro';

  @override
  String get soloSecondPlayer => 'Joga depois';

  @override
  String soloIAmReady(String second) {
    return 'Sou $second: vamos lá!';
  }

  @override
  String soloHandPhone(String second, String secondDative) {
    return 'Passe o celular para $second';
  }

  @override
  String soloSAnswersStayClosed(String first, String firstGenitive) {
    return 'As respostas de $first ficam fechadas até vocês dois terminarem.';
  }

  @override
  String get soloNext => 'Próxima';

  @override
  String get soloFinish => 'Concluir';

  @override
  String soloSTurn(String player) {
    return 'VEZ DE $player';
  }

  @override
  String get soloDone => 'Pronto';

  @override
  String get soloAnswers => 'AS RESPOSTAS DE VOCÊS';

  @override
  String get soloOncePartnerLinksFrom =>
      'Quando seu par se conectar pelo próprio celular, liberam as perguntas diárias, as respostas lacradas e um Histórico compartilhado. Esta rodada vai para lá também.';

  @override
  String get soloInvitePartner => 'Convide seu par';

  @override
  String get soloPlayOnOnePhone => 'Joguem num celular só';

  @override
  String get soloSideBySideTake =>
      'Lado a lado, um de cada vez; abram as respostas juntos.';

  @override
  String get checkinCloseness => 'Proximidade';

  @override
  String get checkinSupport => 'Apoio';

  @override
  String get checkinTalking => 'Comunicação';

  @override
  String get checkinTimeTogether => 'Tempo juntos';

  @override
  String get checkinFun => 'Diversão';

  @override
  String get checkinSaveMyHearts => 'Salvar meus corações';

  @override
  String get checkinOptionalFiveThemesFew =>
      'Opcional: cinco temas, alguns corações em cada. Vocês veem os do outro quando os dois tiverem preenchido.';

  @override
  String get checkinFillIn => 'Preencher';

  @override
  String get checkinNotThisMonth => 'Este mês não';

  @override
  String get checkinBothDone => 'Vocês dois preencheram.';

  @override
  String get checkinHeartsAreSavedThey =>
      'Seus corações foram salvos. Eles abrem lado a lado quando seu par preencher os dele.';

  @override
  String get checkinChange => 'Mudar';

  @override
  String checkinLeftRightPartnerWorth(String topic) {
    return 'À esquerda você, à direita seu par. Vale conversar sobre: “$topic”.';
  }

  @override
  String get heartsTapHearts => 'Toque nos corações';

  @override
  String heartsHearts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count corações',
      one: '$count coração',
    );
    return '$_temp0';
  }

  @override
  String get heartsNoHearts => 'Nenhum coração';

  @override
  String get heartsNone => 'Nenhum';

  @override
  String heartsText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count corações',
      one: '$count coração',
    );
    return '$_temp0';
  }

  @override
  String get heartsMostImportantAtTop => 'O mais importante no topo';

  @override
  String get heartsMoveUp => 'Subir';

  @override
  String get heartsMoveDown => 'Descer';

  @override
  String get heartsThisMyOrder => 'Esta é a minha ordem';

  @override
  String get resultAnswersSideBySide => 'As respostas de vocês, lado a lado.';

  @override
  String get resultAnswersAreReady => 'Suas respostas estão prontas.';

  @override
  String get resultFoundCommonGroundThis =>
      'Nesta rodada vocês pensaram igual em tudo.';

  @override
  String get resultDifferentPerspectivesCanOpen =>
      'Olhares diferentes podem abrir uma nova conversa.';

  @override
  String get resultSomeAnswersMatchedOthers =>
      'Em algumas respostas vocês combinaram; em outras, podem se descobrir.';

  @override
  String get resultBothKnewIt => 'Vocês dois acertaram';

  @override
  String get resultKnewIt => 'Você acertou';

  @override
  String resultKnewIt2(String partnerName) {
    return '$partnerName acertou';
  }

  @override
  String get resultNeitherThisTime => 'Desta vez nenhum dos dois acertou';

  @override
  String get resultAnswer => 'Resposta';

  @override
  String get resultExactlySameOrder => 'Exatamente a mesma ordem';

  @override
  String resultDifferMostOn(String apart) {
    return 'Onde vocês mais diferem: “$apart”';
  }

  @override
  String resultHeartsApartWorthTalking(int gap) {
    String _temp0 = intl.Intl.pluralLogic(
      gap,
      locale: localeName,
      other: '$gap corações de diferença',
      one: '$gap coração de diferença',
    );
    return '$_temp0: vale conversar';
  }

  @override
  String get resultSameNumberHearts => 'Os mesmos corações';

  @override
  String get resultClose => 'Bem perto';

  @override
  String get personalSaved => 'Salvo.';

  @override
  String get personalForTwoUs => 'Para nós dois';

  @override
  String get personalNameForTwoOn =>
      'Um nome para vocês dois em Nós. Os dois veem e podem mudar.';

  @override
  String get personalOurNickname => 'Nosso apelido';

  @override
  String get personalEGTwoUs => 'Ex.: Nós dois';

  @override
  String get personalSaveForTwoUs => 'Salvar para nós dois';

  @override
  String convoTyping(String name) {
    return '$name está digitando';
  }

  @override
  String get threadWhatSaidEachOther => 'O que vocês se disseram naquele dia';

  @override
  String get weeklySharedAnswers => 'Respostas em comum';

  @override
  String get weeklyGames => 'Jogos';

  @override
  String get weeklyJourneys => 'Jornadas';

  @override
  String get weeklyColorsOurAnswers => 'As cores das nossas respostas';

  @override
  String weeklySameDifferentOpenAnswers(int same, int different, int openText) {
    return '$same iguais, $different diferentes, $openText abertas';
  }

  @override
  String get weeklySame => 'Iguais';

  @override
  String get weeklyDifferent => 'Diferentes';

  @override
  String get weeklyOpenAnswers => 'Abertas';

  @override
  String get weeklyCanTryAgain => 'Você pode tentar de novo.';

  @override
  String get weeklyCouldNotLoadWeek =>
      'Não foi possível carregar a semana de vocês.';

  @override
  String get weeklyOurWeek => 'Nossa semana';

  @override
  String get weeklyTopics => 'Temas';

  @override
  String get weeklyDiscoveries => 'Descobertas';

  @override
  String get weeklyWeekTakesShapeHere =>
      'A semana de vocês ganha forma aqui quando vocês se conectarem.';

  @override
  String get weeklyOurPastWeeks => 'Nossas semanas passadas';

  @override
  String get weeklyWhenWeekEndsThis =>
      'Quando a semana acabar, este resumo fica no histórico de vocês.';

  @override
  String get weeklyTopicsFromThisWeek => 'Temas desta semana';

  @override
  String get weeklyNoTopicAnsweredBy =>
      'Ainda não há tema que vocês dois tenham respondido nesta semana.';

  @override
  String get weeklyQuestions => 'As perguntas de vocês';

  @override
  String get weeklyRecentOpenEndedAnswers => 'Respostas abertas recentes';

  @override
  String get weeklyOpenQuestionsBothAnswer =>
      'As perguntas abertas que vocês dois responderem vão aparecer aqui.';

  @override
  String get usOurCalendar => 'Nosso calendário';

  @override
  String get calendarOurCalendar => 'Nosso calendário';

  @override
  String get calendarCouldNotLoadCalendar =>
      'Não foi possível carregar o calendário';

  @override
  String get calendarPleaseTryAgain => 'Tente de novo.';

  @override
  String get calendarConnectWithPartnerSee =>
      'Conecte-se com seu par para ver o calendário de vocês.';

  @override
  String calendarDayStreak(int streak) {
    String _temp0 = intl.Intl.pluralLogic(
      streak,
      locale: localeName,
      other: '$streak dias',
      one: '$streak dia',
    );
    return 'O ritmo de vocês: $_temp0';
  }

  @override
  String get calendarPreviousMonth => 'Mês anterior';

  @override
  String get calendarNextMonth => 'Próximo mês';

  @override
  String get calendarDailyQuestionsCompletedActivity =>
      'Perguntas do dia concluídas   · Atividade';

  @override
  String get calendarNoActivitiesOnThis => 'Ainda não há atividades neste dia.';

  @override
  String get calendarLoadMore => 'Carregar mais';

  @override
  String get calendarDailyQuestionsCompleted => ', perguntas do dia concluídas';

  @override
  String get calendarAnsweredTogether => 'Respondemos juntos';

  @override
  String get calendarAddedMemory => 'Adicionamos uma lembrança';

  @override
  String get calendarJourneyCompleted => 'Jornada concluída';

  @override
  String get calendarGameCompleted => 'Jogo concluído';

  @override
  String get calendarRetry => 'Tentar de novo';

  @override
  String get calendarTodayDone => 'As perguntas de hoje estão concluídas';

  @override
  String get calendarRhythmContinues =>
      'O ritmo de vocês continua · hoje é o próximo';

  @override
  String get calendarRhythmStart => 'Hoje pode começar um novo ritmo';

  @override
  String get weeklyNoDistributionSaved =>
      'Esta semana passada não tem distribuição salva.';

  @override
  String get weeklyNoSharedAnswersYet => 'Ainda não há respostas em comum.';

  @override
  String get weeklyTitleThisWeek => 'Nossa semana';

  @override
  String get weeklyTitlePastWeek => 'Nossa semana juntos';

  @override
  String historyAnswersAlikeDifferent(int structured, int same, int different) {
    String _temp0 = intl.Intl.pluralLogic(
      structured,
      locale: localeName,
      other: 'De $structured respostas',
      one: 'De $structured resposta',
    );
    return '$_temp0, $same iguais e $different diferentes.';
  }

  @override
  String historyOpenedAnswersTogether(int answered) {
    String _temp0 = intl.Intl.pluralLogic(
      answered,
      locale: localeName,
      other: 'Vocês abriram $answered respostas juntos.',
      one: 'Vocês abriram $answered resposta juntos.',
    );
    return '$_temp0';
  }

  @override
  String historyWhatLearned(String text) {
    return 'O que você descobriu: $text';
  }

  @override
  String get historyQuestionDay => 'Pergunta do dia';

  @override
  String historyOnePhoneAlike(int same, int different) {
    return 'Num celular só · $same iguais, $different diferentes';
  }

  @override
  String historyHowWas(String title) {
    return 'Como foi “$title”?';
  }

  @override
  String get historyAddMemory => 'Adicionar uma lembrança';

  @override
  String get historyNotNow => 'Agora não';

  @override
  String historyLearnedAbout(String partnerName) {
    return 'O que você descobriu sobre $partnerName';
  }

  @override
  String get nudgeCouldNotSendRight => 'Não foi possível enviar agora.';

  @override
  String get nudgeNudged => 'Cutucada enviada';

  @override
  String get nudgePartnerSActivityNotifications =>
      'As notificações de atividade do seu par estão desativadas.';

  @override
  String get nudgeCanNudgeAgainTomorrow =>
      'Por hoje chega. Amanhã você pode cutucar de novo.';

  @override
  String get nudgeCanNudgeAgainLater =>
      'Daqui a pouco você pode cutucar de novo.';

  @override
  String get nudgeNudge => 'Cutucar';

  @override
  String get themesAll => 'Todos';

  @override
  String get themesQuestions => 'Perguntas';

  @override
  String get themesGames => 'Jogos';

  @override
  String get themesNoTopicsInThis => 'Nenhum tema com este filtro.';

  @override
  String get gameStartOurQuiz => 'Começar nosso quiz';

  @override
  String get discussConversations => 'As conversas de vocês';

  @override
  String todayHLeft(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Faltam $hours horas',
      one: 'Falta $hours hora',
    );
    return '$_temp0';
  }

  @override
  String get settingsTopicsPreferences => 'Temas e preferências';

  @override
  String get settingsSupport => 'Ajuda';

  @override
  String get settingsThanks => 'Agradecimentos';

  @override
  String get settingsSupportReveal =>
      'As respostas de vocês abrem para o outro quando os dois tiverem respondido. Abrir uma atividade não conta como responder.';

  @override
  String get settingsSupportControls =>
      'Gerencie a permissão de notificações e o horário dos lembretes na seção de notificações das Configurações. Em “Baixar meus dados” você recebe uma cópia do que compartilhou.';

  @override
  String get settingsThanksBody =>
      'Obrigado aos casais que fazem o Atcha crescer com a gente e a quem contribui com código aberto.';

  @override
  String get settingsOpenSystemSettings => 'Abrir configurações';

  @override
  String get personalHomeScreenWidget => 'Widget da tela inicial';

  @override
  String get personalThisWeek => 'Esta semana';

  @override
  String get personalOurDays => 'Nossos dias';

  @override
  String get memoryEditorNoPlans => 'Vocês ainda não têm planos salvos.';

  @override
  String get memoryEditorPlanPhotoFailed =>
      'Os dados do plano vieram, mas a foto não. Tente de novo ou escolha uma foto.';

  @override
  String get timeJustNow => 'Agora mesmo';

  @override
  String timeMinutesAgo(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Há $minutes min',
      one: 'Há $minutes min',
    );
    return '$_temp0';
  }

  @override
  String get timeYesterday => 'Ontem';

  @override
  String timeHoursAgo(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Há $hours horas',
      one: 'Há $hours hora',
    );
    return '$_temp0';
  }

  @override
  String timeDaysAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Há $days dias',
      one: 'Há $days dia',
    );
    return '$_temp0';
  }

  @override
  String get todaySummaryAllDone => 'Hoje vocês fizeram as três coisas juntos.';

  @override
  String todaySummaryWaitingFor(String name) {
    return 'Sua parte está pronta; falta $name.';
  }

  @override
  String get todaySummaryPartnerFallback => 'seu par';

  @override
  String get todaySummaryQuestion => 'A pergunta de hoje está esperando vocês.';

  @override
  String get todaySummaryQuiz => 'O quiz de hoje está esperando vocês.';

  @override
  String get todaySummaryGame => 'O jogo está esperando vocês.';

  @override
  String get todaySummaryQuizAndGame =>
      'O quiz e o jogo estão esperando por vocês.';

  @override
  String get todaySummaryQuestionAndQuiz =>
      'A pergunta e o quiz de hoje esperam vocês.';

  @override
  String get todaySummaryQuestionAndGame =>
      'A pergunta de hoje e o jogo esperam vocês.';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsLanguageSystem => 'Padrão do sistema';

  @override
  String get settingsLanguageSelected => 'Selecionado';

  @override
  String get localReminderBody => 'Um tempinho para as perguntas de hoje?';

  @override
  String get widgetStateBoth => 'Os dois responderam';

  @override
  String get widgetStateMine => 'Você respondeu';

  @override
  String get widgetStatePartner => 'Sua vez';

  @override
  String get widgetStateOpen => 'Esperando vocês';

  @override
  String get widgetOpen => 'Abrir';

  @override
  String get widgetOpenSpace => 'Abram o espaço de vocês';

  @override
  String widgetWeekLine(
    String answers,
    String games,
    String same,
    String different,
  ) {
    return 'Esta semana · respostas: $answers · rodadas: $games\niguais: $same · diferentes: $different';
  }

  @override
  String widgetWeekShort(String answers) {
    return 'Esta semana · respostas: $answers';
  }

  @override
  String widgetDaysTogether(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dias juntos',
      one: '1 dia juntos',
    );
    return '$_temp0';
  }

  @override
  String widgetActionLine(String name, String action) {
    return '$name · $action';
  }

  @override
  String get widgetActionMessage => 'Nova mensagem';

  @override
  String get widgetActionAnswered => 'Respondeu uma pergunta';

  @override
  String get widgetActionGame => 'Jogou uma rodada';

  @override
  String get widgetActionJourney => 'Avançou numa jornada';

  @override
  String get widgetActionMemory => 'Adicionou uma lembrança';

  @override
  String get widgetActionNudge => 'Te cutucou';

  @override
  String get widgetActionReveal => 'As respostas de vocês estão prontas';

  @override
  String get widgetActionDefault => 'O espaço de vocês está esperando';

  @override
  String get widgetJustNow => 'Agora há pouco';

  @override
  String widgetMinutesAgo(String n) {
    return 'há $n min';
  }

  @override
  String widgetHoursAgo(String n) {
    return 'há $n h';
  }

  @override
  String get widgetYesterday => 'Ontem';

  @override
  String widgetDaysAgo(String n) {
    return 'há $n d';
  }

  @override
  String get rhythmTitle => 'Nosso ritmo';

  @override
  String rhythmDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Esta semana vocês responderam juntos em $count dias',
      one: 'Esta semana vocês responderam juntos em 1 dia',
    );
    return '$_temp0';
  }

  @override
  String get rhythmFresh => 'A semana de vocês está só começando.';

  @override
  String rhythmDayMet(String day) {
    return '$day: responderam juntos';
  }

  @override
  String rhythmDayQuiet(String day) {
    return '$day: tranquilo';
  }

  @override
  String get personalizationEffect =>
      'Essas escolhas influenciam um pouco a pergunta do dia, as rodadas de quiz e jogo de Hoje e a ordem dos temas em Explorar. As escolhas de vocês dois contam igual, e alguns dias ficam iguais para todo mundo. Sem IA, sem rastreamento.';

  @override
  String personalizationTopicCount(int count) {
    return '$count/6 escolhidos';
  }

  @override
  String get albumsTitle => 'Álbuns';

  @override
  String get albumAll => 'Tudo';

  @override
  String get albumFirstYear => 'Nosso primeiro ano';

  @override
  String albumYear(int year) {
    return 'Ano $year juntos';
  }

  @override
  String get albumTrips => 'Viagens';

  @override
  String get albumDates => 'Encontros';

  @override
  String get albumHome => 'Nosso lar';

  @override
  String get albumMilestones => 'Marcos';

  @override
  String get albumEveryday => 'Dia a dia';

  @override
  String get albumOlderHint =>
      'Carregue lembranças mais antigas abaixo para vê-las aqui também.';

  @override
  String rewindTitle(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: 'Aniversário de vocês: $years anos',
      one: 'Aniversário de vocês: 1 ano',
    );
    return '$_temp0';
  }

  @override
  String rewindBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Neste ano vocês guardaram $count lembranças. Revejam juntos.',
      one: 'Neste ano vocês guardaram 1 lembrança. Revejam juntos.',
      zero: 'Nunca é tarde para adicionar a primeira lembrança deste ano.',
    );
    return '$_temp0';
  }

  @override
  String get rewindAction => 'Rever o ano';

  @override
  String get discussReply => 'Responder';

  @override
  String discussReplyingTo(String name) {
    return 'Respondendo a $name';
  }

  @override
  String get discussCancelReply => 'Cancelar resposta';

  @override
  String get discussQuotedPhoto => 'Foto';

  @override
  String discussQuoteSemantics(String name, String text) {
    return 'Em resposta a $name: $text';
  }

  @override
  String get discussReplyHint =>
      'Deslize uma mensagem para a direita para responder; toque e segure para mais.';

  @override
  String todayUnreadMessages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mensagens novas',
      one: '1 mensagem nova',
    );
    return '$_temp0';
  }

  @override
  String get todayInviteStart => 'Hoje tem três coisinhas esperando por vocês.';

  @override
  String get duelBothChose => 'Vocês dois escolheram isto';

  @override
  String duelChampionRounds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Manteve o lugar por $count rodadas',
      one: 'Manteve o lugar por 1 rodada',
    );
    return '$_temp0';
  }

  @override
  String get duelRunnersUp => 'Logo atrás';

  @override
  String get checkinTitle => 'Como estamos este mês?';

  @override
  String get checkinSkipped => 'Você pulou este mês. Ainda dá para preencher.';

  @override
  String get checkinFillAnyway => 'Preencher mesmo assim';

  @override
  String checkinPartnerDoneYourTurn(String partner) {
    return '$partner já preencheu. Com o seu, os dois abrem lado a lado.';
  }

  @override
  String get discussCopy => 'Copiar';

  @override
  String get discussCopied => 'Copiado';

  @override
  String get discussEdit => 'Editar';

  @override
  String get discussDelete => 'Apagar';

  @override
  String get discussDeleteTitle => 'Apagar esta mensagem?';

  @override
  String get discussDeleteBody =>
      'Ela é apagada para vocês dois. Não dá para desfazer.';

  @override
  String get discussEditing => 'Editando sua mensagem';

  @override
  String get discussCancelEdit => 'Parar de editar';

  @override
  String get discussEdited => 'editada';

  @override
  String get discussMessageActions => 'Mensagem';

  @override
  String get weeklyAuctionName => 'O leilão da semana';

  @override
  String get weeklyEntryAuctionLine =>
      'Nesta semana: montem uma escalação com o mesmo orçamento e votem em qual é melhor.';

  @override
  String get weeklyEmpty =>
      'A lista desta semana ainda não está pronta. Olhem de novo daqui a pouco.';

  @override
  String get weeklyAnswerSealed => 'Sua resposta está selada';

  @override
  String weeklyWaitingFor(String name) {
    return '$name ainda não respondeu. Vocês veem tudo juntos quando os dois responderem.';
  }

  @override
  String weeklyPartnerAnswered(String name) {
    return '$name já respondeu. Sua vez.';
  }

  @override
  String weeklyPoints(int points) {
    return '$points pontos';
  }

  @override
  String weeklyAuctionBudget(int left, int total) {
    return 'Pontos restantes: $left / $total';
  }

  @override
  String weeklyAuctionPicked(int n, int max) {
    return '$n / $max escolhidos';
  }

  @override
  String get weeklyAuctionConfirm => 'Fechar minha escalação';

  @override
  String get weeklyAuctionOverBudget =>
      'O que você escolheu passa do orçamento.';

  @override
  String weeklyRosterOf(String name) {
    return 'A escalação de $name';
  }

  @override
  String get weeklyAuctionVoteTitle => 'Qual escalação é melhor?';

  @override
  String weeklyAuctionVoted(String name) {
    return 'Você votou. O resultado aparece quando $name também votar.';
  }

  @override
  String weeklyAuctionWinner(String name) {
    return 'Escalação vencedora: $name';
  }

  @override
  String get weeklyAuctionSplit =>
      'Os votos se dividiram. Essa discussão fica com vocês.';

  @override
  String weeklySource(String name, String license) {
    return 'Fonte: $name · $license';
  }

  @override
  String get weeklyNextWeek => 'Na semana que vem chega o próximo jogo.';

  @override
  String get failureOverBudget => 'O que você escolheu passa do orçamento.';

  @override
  String get capsuleEyebrow => 'Para vocês dois';

  @override
  String get capsuleTitle => 'Cápsula do tempo';

  @override
  String get capsuleLead =>
      'Uma carta para vocês no futuro: até 1.000 caracteres e uma foto. Depois de selada, ninguém pode ler, nem vocês. Quando chegar o dia, vocês abrem juntos e ela vira uma memória.';

  @override
  String get capsuleWrite => 'Preparar uma cápsula';

  @override
  String get capsuleBodyLabel => 'Para vocês no futuro';

  @override
  String get capsuleBodyHint =>
      'O que você gostaria que tivesse acontecido quando ler isto?';

  @override
  String get capsulePhotoAdd => 'Adicionar uma foto (opcional)';

  @override
  String get capsulePhotoRemove => 'Remover a foto';

  @override
  String get capsuleOpensLabel => 'Quando deve abrir?';

  @override
  String capsulePresetMonths(int n) {
    return 'Daqui a $n meses';
  }

  @override
  String get capsulePresetYear => 'Daqui a 1 ano';

  @override
  String get capsulePresetAnniversary => 'No nosso aniversário';

  @override
  String get capsulePresetPick => 'Escolher data';

  @override
  String get capsuleDatePickerTitle => 'Data de abertura';

  @override
  String capsuleOpensOn(String date) {
    return 'Abre em $date';
  }

  @override
  String get capsuleSealButton => 'Selar';

  @override
  String get capsuleSealConfirmTitle => 'Selar esta cápsula?';

  @override
  String capsuleSealConfirmBody(String date) {
    return 'Ninguém poderá ler até $date, nem você. Depois de selada, não pode ser editada, só apagada.';
  }

  @override
  String get capsuleSealed => 'Selada';

  @override
  String capsuleDaysLeft(int n) {
    return 'Faltam $n dias';
  }

  @override
  String get capsuleHasPhoto => 'tem uma foto';

  @override
  String capsulePartnerSealed(String name, String date) {
    return '$name também selou uma cápsula. Abre em $date';
  }

  @override
  String capsulePartnerReady(String name) {
    return 'A cápsula de $name abre hoje.';
  }

  @override
  String get capsuleReadyTitle => 'Pronta para abrir';

  @override
  String get capsuleReadyBody => 'Chegou o dia da sua cápsula. Abram juntos.';

  @override
  String get capsuleOpenMine => 'Abrir minha cápsula';

  @override
  String capsuleOpenPartner(String name) {
    return 'Abrir a cápsula de $name';
  }

  @override
  String get capsuleDelete => 'Apagar a cápsula';

  @override
  String get capsuleDeleteConfirmTitle => 'Apagar esta cápsula?';

  @override
  String get capsuleDeleteConfirmBody =>
      'O que está dentro é apagado para sempre. Não dá para desfazer.';

  @override
  String get capsuleOpenedTitle => 'Cápsulas abertas';

  @override
  String get capsuleOpenedMine => 'Sua cápsula';

  @override
  String capsuleOpenedPartner(String name) {
    return 'A cápsula de $name';
  }

  @override
  String get capsuleOpenedDetail => 'Nas Memórias';

  @override
  String get capsuleMemoryTitle => 'Cápsula do tempo';

  @override
  String get bizCapsuleTitle => 'Cápsula do tempo';

  @override
  String get bizCapsuleDetail => 'Uma carta para vocês no futuro';

  @override
  String bizCapsuleSealedDetail(int n) {
    return 'Selada · faltam $n dias';
  }

  @override
  String get bizCapsuleReadyDetail => 'Pronta para abrir';

  @override
  String get inboxCapsule => 'A cápsula do tempo de vocês abre hoje.';

  @override
  String get failureCapsuleExists => 'Você já tem uma cápsula selada.';

  @override
  String get yearTitle => 'Nosso ano';

  @override
  String get yearEyebrow => 'O resumo do ano';

  @override
  String yearHeading(int year) {
    return 'Nosso $year';
  }

  @override
  String get yearEmpty =>
      'Ainda não há nada deste ano para mostrar. Vai se formando conforme vocês respondem e jogam.';

  @override
  String yearDaysTogether(int n) {
    return '$n dias juntos';
  }

  @override
  String yearDaysThisYear(int n) {
    return '$n deles neste ano';
  }

  @override
  String get yearAnswersEyebrow => 'Respostas';

  @override
  String get yearAnswersLine => 'respostas entre vocês dois';

  @override
  String yearRounds(int n) {
    return '$n perguntas, quizzes e jogos abertos';
  }

  @override
  String get yearGamesEyebrow => 'Jogos';

  @override
  String yearTopGame(int n) {
    return 'o mais jogado, $n vezes';
  }

  @override
  String yearWeeklyGames(int n) {
    return '$n jogos semanais concluídos';
  }

  @override
  String get yearMemoriesEyebrow => 'Memórias';

  @override
  String get yearMemoriesLine => 'memórias guardadas';

  @override
  String yearPhotos(int n) {
    return 'com $n fotos';
  }

  @override
  String get yearRhythmEyebrow => 'O ritmo de vocês';

  @override
  String get yearStreakLine => 'dias seguidos, a maior sequência de vocês';

  @override
  String yearActiveDays(int n) {
    return '$n dias diferentes';
  }

  @override
  String yearBusiestDay(String weekday) {
    return 'principalmente às ${weekday}s';
  }

  @override
  String yearBusiestMonth(String month) {
    return 'mês mais ativo: $month';
  }

  @override
  String get yearShare => 'Compartilhar este cartão';

  @override
  String get yearShareText => 'Nosso ano, com o Atcha HS';

  @override
  String get yearSharePrivacy =>
      'A imagem que você compartilha tem só os números deste cartão: sem nomes, respostas nem fotos.';

  @override
  String get yearToCapsule => 'Deixar uma cápsula para o ano que vem';

  @override
  String get bizYearTitle => 'Nosso ano';

  @override
  String bizYearDetail(int year) {
    return 'O resumo de $year já está pronto';
  }

  @override
  String settingsVersion(String version) {
    return 'Atcha HS $version';
  }

  @override
  String get settingsIntimate => 'Pacote de intimidade (18+)';

  @override
  String get settingsIntimateDetail =>
      'Perguntas delicadas sobre desejo e intimidade. Aparece só se os dois ativarem; você nunca vê a escolha do outro.';

  @override
  String get settingsIntimateWaiting =>
      'O seu lado está ativado. O pacote aparece quando seu parceiro também ativar.';

  @override
  String get settingsIntimateMutual =>
      'Os dois ativaram. O pacote aparece em Explorar e Hoje; se você desativar, some na hora.';

  @override
  String get premiumFreeToday =>
      'Uma experiência de Hoje por dia: pergunta, quiz ou jogo';

  @override
  String get premiumFreeWeekly =>
      'Haftanın oyunu: düello, sıralama ve açık artırma';

  @override
  String get premiumFreeTalk => 'Conversa e todas as suas conversas';

  @override
  String get premiumFreeMemories => 'Memórias e fotos, Neste dia';

  @override
  String get premiumFreeDays => 'Dias importantes e seus planos';

  @override
  String get premiumFreeUs => 'Nosso ano e a Cápsula do tempo';

  @override
  String get premiumFreeYou =>
      'Personalização, segurança, configurações da conta e exportar seus dados';

  @override
  String get authReviewSignIn => 'Login de revisão da loja';

  @override
  String get authReviewTitle => 'Login de revisão da loja';

  @override
  String authReviewBody(String email) {
    return 'Só para as duas contas de demonstração dos revisores. Digite a senha de revisão para $email.';
  }

  @override
  String get authReviewPassphrase => 'Senha de revisão';

  @override
  String get authReviewContinue => 'Entrar';

  @override
  String get todaySummaryBrowse => 'Aqui está o de hoje.';

  @override
  String presenceHere(Object name) {
    return '$name está aqui';
  }

  @override
  String get presenceOnThis => 'Vocês estão aqui agora mesmo';

  @override
  String get togetherOpen => 'Abrir ao mesmo tempo';

  @override
  String get togetherOpenHint =>
      'Vocês estão aqui: abre nas duas telas ao mesmo tempo.';

  @override
  String togetherOpenedBy(Object name) {
    return '$name abriu';
  }

  @override
  String get settingsPresenceTitle => 'Mostrar quando estou aqui';

  @override
  String get settingsPresenceBody =>
      'Enquanto o Atcha está aberto, seu par vê que você está aqui; se desligar, você também não verá. Nenhum horário ou histórico é guardado.';

  @override
  String get noteAdd => 'Adicionar uma nota';

  @override
  String get noteEdit => 'Editar nota';

  @override
  String get noteSheetTitle => 'Uma nota na sua resposta';

  @override
  String get noteHint => 'Por que essa? Um momento que ela lembra?';

  @override
  String noteSealed(Object name) {
    return 'Sua nota fica fechada até $name responder também.';
  }

  @override
  String noteVisible(Object name) {
    return 'As respostas já estão abertas: $name vê sua nota na hora.';
  }

  @override
  String get noteRemove => 'Remover nota';

  @override
  String noteSemantics(Object note) {
    return 'Nota: $note';
  }

  @override
  String get noteAdded => 'Nota adicionada';

  @override
  String get talkTonight => 'Vamos conversar hoje à noite';

  @override
  String get talkTonightSaved => 'Guardado para hoje à noite';

  @override
  String get talkTonightTitle => 'Vamos conversar hoje à noite';

  @override
  String talkTonightByPartner(Object name) {
    return '$name guardou';
  }

  @override
  String get talkTonightByMe => 'Você guardou';

  @override
  String get talkDone => 'Já conversamos';

  @override
  String get talkDoneState => 'Vocês já conversaram sobre isso';

  @override
  String get talkLimit => 'Vocês podem guardar até três assuntos.';

  @override
  String get failureNotRevealed => 'Isso abre quando vocês responderem.';

  @override
  String get localTonightBody =>
      'Vocês guardaram um assunto para conversar hoje à noite.';

  @override
  String get todayFocusReady => 'Vocês já responderam';

  @override
  String get todayFocusQuestionOpen => 'As respostas de vocês abrem juntas';

  @override
  String todayPartnerWaitingOnYou(Object name) {
    return '$name respondeu: sua vez';
  }

  @override
  String todayRoundPartnerProgress(String name, int done, int total) {
    return '$name respondeu $done/$total';
  }

  @override
  String todayRoundYourProgress(int done, int total) {
    return 'Você: $done/$total';
  }

  @override
  String get todayOpenConversation => 'Abrir a conversa';

  @override
  String get todayClosureTitle => 'A conversa de hoje';

  @override
  String get todayClosureBody =>
      'Vocês terminaram os três. Agora vem a melhor parte: conversar sobre as respostas.';

  @override
  String get deepAnniversaryTitle => 'O aniversário de vocês está chegando';

  @override
  String get deepAnniversaryBody =>
      'Escrevam uma cápsula do tempo para o futuro e abram quando chegar o dia.';

  @override
  String get deepYearTitle => 'Nosso ano';

  @override
  String get deepYearBody => 'O que vocês responderam e viveram este ano.';

  @override
  String get deepTimeTitle => 'Têm um tempinho pra vocês?';

  @override
  String get deepTimeBody =>
      'Um jogo mais longo, uma jornada ou um plano de encontro.';

  @override
  String get exploreLead =>
      'Para quando os três de hoje acabarem ou vocês tiverem um tempo.';

  @override
  String get exploreQuickTitle => 'Algo rápido';

  @override
  String get exploreQuickSubtitle => 'Cinco perguntas, poucos minutos.';

  @override
  String exploreAllGames(int count) {
    return 'Todos os jogos ($count)';
  }

  @override
  String get exploreFewerGames => 'Mostrar menos';

  @override
  String get exploreDeepTitle => 'Quando tiverem um tempo pra vocês';

  @override
  String get exploreDeepSubtitle => 'Para uma noite ou um fim de semana.';

  @override
  String get exploreCapsuleTitle => 'Cápsula do tempo';

  @override
  String get exploreCapsuleBody => 'Uma carta para o futuro de vocês.';

  @override
  String get exploreAskTitle => 'Faça sua própria pergunta';

  @override
  String get exploreAskBody => 'Abre quando os dois responderem.';

  @override
  String get konusTurnTitle => 'Sua vez';

  @override
  String get konusTonightTitle => 'Hoje à noite';

  @override
  String get konusAllTitle => 'Todas as conversas';

  @override
  String get konusFilterUnread => 'Não lidas';

  @override
  String konusRowYou(Object text) {
    return 'Você: $text';
  }

  @override
  String konusRowPartner(Object name, Object text) {
    return '$name: $text';
  }

  @override
  String konusRowPartnerNote(Object name) {
    return '$name adicionou uma nota';
  }

  @override
  String get konusRowNoMessages => 'Ainda sem mensagens';

  @override
  String get settingsReminderAuto => 'No meu horário de sempre';

  @override
  String get settingsReminderAutoHint =>
      'Perto do horário em que você costuma responder, no máximo uma vez por dia.';

  @override
  String get konusStartersTitle => 'Comece a conversa';

  @override
  String get konusStarterWhy => 'Por que essa?';

  @override
  String get konusStarterDidntKnow => 'Eu não sabia disso.';

  @override
  String get konusStarterRemind => 'Isso me lembrou uma coisa…';

  @override
  String get bizHistoryTitle => 'Histórico';

  @override
  String get bizHistoryDetail =>
      'Suas lembranças, as respostas que vocês deram e o que conversaram.';

  @override
  String get todayClosureTomorrow =>
      'Amanhã uma nova pergunta espera por vocês.';

  @override
  String get exploreHeroEyebrow => 'Para esta noite';

  @override
  String weeklyInsightAnswers(int answers) {
    String _temp0 = intl.Intl.pluralLogic(
      answers,
      locale: localeName,
      other: 'Nesta semana vocês responderam $answers perguntas juntos.',
      one: 'Nesta semana vocês responderam 1 pergunta juntos.',
    );
    return '$_temp0';
  }

  @override
  String weeklyInsightSame(int same) {
    String _temp0 = intl.Intl.pluralLogic(
      same,
      locale: localeName,
      other: 'Em $same delas vocês pensaram igual.',
      one: 'Em 1 delas vocês pensaram igual.',
    );
    return '$_temp0';
  }

  @override
  String weeklyInsightPlay(int games) {
    String _temp0 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: 'Nesta semana vocês jogaram $games jogos juntos.',
      one: 'Nesta semana vocês jogaram 1 jogo juntos.',
    );
    return '$_temp0';
  }

  @override
  String get usCalendarDetail => 'O ritmo de vocês, datas importantes e planos';

  @override
  String get discussNewMessages => 'Mensagens novas';

  @override
  String get discussJumpLatest => 'Ir para a mensagem mais recente';

  @override
  String get profilePickCharacter => 'Ou escolha um personagem';

  @override
  String profileUseCharacter(String name) {
    return 'Usar o personagem $name';
  }

  @override
  String get reactionGroupSpicy => 'Picante';

  @override
  String get reactionMore => 'Todos os emojis';

  @override
  String get bondStageCuriosity => 'Curiosidade';

  @override
  String get bondStageCloseness => 'Proximidade';

  @override
  String get bondStageTrust => 'Confiança';

  @override
  String get bondStageSecureBase => 'Base segura';

  @override
  String get bondStageDeepBond => 'Vínculo profundo';

  @override
  String bondStageLine(String stage) {
    return 'Etapa: $stage';
  }

  @override
  String bondNextLine(int n, String stage) {
    return 'Faltam $n perguntas para chegar a $stage';
  }

  @override
  String get bondDeepest => 'Vocês estão na etapa mais profunda deste tema';

  @override
  String get bondHeroEyebrow => 'O próximo passo';

  @override
  String get bondPlayNow => 'Jogar agora';

  @override
  String get bondAnother => 'Outro tema';

  @override
  String bondPlaying(String game, int n) {
    return '$game · $n perguntas';
  }

  @override
  String get bondKeepGoing => 'Continuem';

  @override
  String bondNextTopic(String topic) {
    return 'A seguir: $topic';
  }

  @override
  String bondCoverSemantics(String stage, String topic) {
    return '$topic, $stage';
  }

  @override
  String journeyProgress(int done, int total) {
    return '$done/$total';
  }

  @override
  String journeyProgressSemantics(int done, int total) {
    return 'Devam ediyor. Yanıtlanan soru: $done, toplam: $total';
  }

  @override
  String get guideHowIntro =>
      'Yolculuk, bir konuya tek soruyla değil, birkaç adımla birlikte bakmaktır.';

  @override
  String get bondWhy => 'Neden bu?';

  @override
  String get bondWhyTitle => 'Bu konuyu neden önerdik?';

  @override
  String get bondWhyLead =>
      'Bir not ya da puan değil; yalnızca Atcha\'da birlikte yaptıklarınıza bakıyoruz.';

  @override
  String bondWhyKinTitle(String topic) {
    return 'Az önce $topic konusuna baktınız';
  }

  @override
  String get bondWhyKinDetail => 'Bu konu ona yakın duruyor.';

  @override
  String get bondWhyNearTitle => 'Bir sonraki aşamaya yakınsınız';

  @override
  String get bondWhyStartedTitle => 'Bu konuya başlamıştınız';

  @override
  String bondWhyStartedDetail(String stage) {
    return 'Şu an $stage aşamasındasınız.';
  }

  @override
  String get bondWhyFreshTitle => 'Bu konuya henüz bakmadınız';

  @override
  String get bondWhyFreshDetail =>
      'Yeni bir konuyla başlamak da iyi gelebilir.';

  @override
  String get bondWhyDeepestTitle => 'Bu konuda en derin aşamadasınız';

  @override
  String get bondWhyDeepestDetail => 'İsterseniz yine de dönüp bakabilirsiniz.';

  @override
  String get bondWhyVarietyTitle => 'Öneri gün içinde değişir';

  @override
  String get bondWhyVarietyDetail =>
      'Aklınıza yatmadıysa başka bir konuya geçebilirsiniz.';

  @override
  String get bondWhyClose => 'Anladım';

  @override
  String get themesQuizzes => 'Quiz\'ler';

  @override
  String get bondStarsNote =>
      'Yıldızlar, bu konuda birlikte ne kadar yol aldığınızı gösterir; bir not değildir.';

  @override
  String get weeklyRankingName => 'Haftanın Sıralama Oyunu';

  @override
  String get weeklyEntryRankingLine =>
      'Bu hafta bir listeyi doğru sıraya dizmek ister misiniz? Sonra sonucu birlikte görürsünüz.';

  @override
  String get weeklyRankingHint =>
      'Sürükleyerek ya da oklarla sıralayabilirsiniz. En üstte, sizce listenin başında olan yer alsın.';

  @override
  String weeklyRankingExact(int count) {
    return '$count tanesi tam yerinde';
  }

  @override
  String get weeklyRankingTruth => 'Gerçek sıra';

  @override
  String roundsAbout(String partnerName) {
    return '$partnerName hakkında';
  }

  @override
  String todayRoundSize(int count) {
    return '$count kart';
  }

  @override
  String get todayAnswerKept => 'Cevabın saklandı';

  @override
  String get talkSheetTitle => 'Konuşalım mı?';

  @override
  String talkSheetLead(String name) {
    return 'Bir konu yazabilir ya da bir saat seçebilirsin. $name de görür.';
  }

  @override
  String get talkFieldTopic => 'Konu';

  @override
  String get talkFieldTime => 'Zaman';

  @override
  String get talkTopicHint => 'Örn. Hafta sonunu konuşalım';

  @override
  String get talkWhenTonight => 'Bu akşam';

  @override
  String get talkWhenTomorrow => 'Yarın';

  @override
  String get talkWhenPick => 'Saat seç';

  @override
  String get talkSave => 'Kaydet';

  @override
  String get talkAddSemantics => 'Konuşmak istediğin bir şey ekle';

  @override
  String get talkLaterChip => 'Sonra konuşalım mı?';

  @override
  String get talkLaterSaved => 'Sonraya ayrıldı';

  @override
  String get talkCardTonight => 'Bu akşam';

  @override
  String get talkCardToday => 'Bugün';

  @override
  String get talkCardTomorrow => 'Yarın';

  @override
  String get talkCardWanted => 'Konuşmak istediğiniz';

  @override
  String get talkCardBackTo => 'Sonra dönelim dediğiniz';

  @override
  String talkAtQuestion(String at) {
    return '$at konuşalım mı?';
  }

  @override
  String get talkRemove => 'Kaldır';

  @override
  String get talkSaveFailed => 'Kaydedilemedi. Bir daha dener misin?';

  @override
  String inboxTalkTopic(String name) {
    return '$name konuşmak istediği bir konu bıraktı';
  }

  @override
  String get convoGuideLater =>
      'Bütün adımları bitirince burada konuşabilirsiniz.';

  @override
  String get bondInvite =>
      'Birbirinizi bu konuda biraz daha tanımak ister misiniz?';

  @override
  String get monthlyTitle => 'Bu Ay Biz';

  @override
  String get monthlyEntryEyebrow => 'Bu Ay Biz';

  @override
  String get monthlyEntryInviteBody =>
      'Sekiz kısa adım; önce ayrı ayrı, sonra birlikte. İsterseniz bir adımı atlayabilirsiniz.';

  @override
  String get monthlyEntryStart => 'Başlayalım';

  @override
  String get monthlyEntryResumeTitle =>
      'Kaldığınız yerden <i>devam</i> edebilirsiniz';

  @override
  String get monthlyEntryResumeBody => 'Cevaplarınız kaydedildi; acele yok.';

  @override
  String get monthlyEntryResume => 'Devam edelim';

  @override
  String get monthlyEntryWaitingTitle => 'Cevaplarınız <i>kapalı zarfta</i>';

  @override
  String monthlyEntryWaitingBody(String partner) {
    return '$partner de bitirince birlikte açarsınız.';
  }

  @override
  String get monthlyEntryOpenedTitle => 'Cevaplar <i>açıldı</i>';

  @override
  String get monthlyEntryOpenedBody => 'Aynı ayı iki bakıştan gördünüz.';

  @override
  String get monthlyEntryOpened => 'Cevaplara bakalım';

  @override
  String get monthlyEntryTalkTitle => 'Birlikte <i>konuşmak</i> ister misiniz?';

  @override
  String get monthlyEntryTalkBody =>
      'Hazır olduğunuzda buradan devam edebilirsiniz.';

  @override
  String monthlyEntryQuiet(String monthTo) {
    return '$monthTo dönüp bakmak için biraz daha vaktiniz var';
  }

  @override
  String get monthlyEntryNotNow => 'Bu ay değil';

  @override
  String monthlyIntroTitle(String month) {
    return '$month nasıl <i>geçti?</i>';
  }

  @override
  String get monthlyIntroBody =>
      'Her soruyu önce kendi başınıza yanıtlarsınız. Sonunda ikiniz birlikte açarsınız.';

  @override
  String monthlyIntroOpenUntil(String dateTo) {
    return '$dateTo kadar açık.';
  }

  @override
  String get monthlyIntroStart => 'Başlayalım';

  @override
  String get monthlyIntroLater => 'Sonra devam ederim';

  @override
  String get monthlyIntroWhy => 'Neden bu?';

  @override
  String get monthlyWhyTitle => 'Neden bunu soruyoruz?';

  @override
  String get monthlyWhyHonest =>
      'Araştırmaya dayalı bir fikir; klinik bir ölçek ya da terapi değil.';

  @override
  String get monthlyWhyIntro =>
      'Bu Ay Biz, ayı birlikte hatırlamanız, birbirinizi dinlemeniz ve gelecek ay için küçük bir şey bulmanız için. Puan vermez, kimseyi kıyaslamaz; yalnızca ikinizin sözcükleri kalır.';

  @override
  String get monthlyWhyClose => 'Anladım';

  @override
  String get monthlyChapterAnswers => 'Cevaplar';

  @override
  String get monthlyChapterEnvelope => 'Kapalı zarf';

  @override
  String get monthlyChapterOpening => 'Açılış';

  @override
  String get monthlyChapterTalk => 'Konuşma';

  @override
  String get monthlyChapterSeal => 'Mühür';

  @override
  String monthlyPathStep(int n, int total, String chapter) {
    return '$chapter · $n / $total';
  }

  @override
  String monthlyPathSemantics(String chapter) {
    return 'Bu Ay Biz yolu: $chapter';
  }

  @override
  String get monthlyHeartHint =>
      'Doğru ya da yanlış yok; yalnızca bu ay nasıl hissettiğiniz.';

  @override
  String get monthlyWordHint => 'Tek bir kelime';

  @override
  String get monthlyTextHint => 'Birkaç kelime yeter';

  @override
  String get monthlyStarLabel => 'Bunu konuşmak isterim';

  @override
  String get monthlyPrivateLabel => 'Yalnızca bende kalsın';

  @override
  String get monthlyPrivateHint => 'Cevabınız açılışta görünmez.';

  @override
  String get monthlySkip => 'Bu soruyu atla';

  @override
  String get monthlyNext => 'Devam';

  @override
  String get monthlySend => 'Gönder';

  @override
  String get monthlyStartersLabel =>
      'İsterseniz bunlardan biriyle başlayabilirsiniz:';

  @override
  String get monthlyStarter1 => 'Bana çay yaptı';

  @override
  String get monthlyStarter2 => 'Beni güldürdü';

  @override
  String get monthlyStarter3 => 'Beni dinledi';

  @override
  String get monthlyStarter4 => 'Bir şey fark etti';

  @override
  String get monthlyWaitTitle => 'Cevaplarınız <i>kapalı zarfta</i>';

  @override
  String monthlyWaitBody(String partner) {
    return '$partner de bitirince ikiniz birlikte açarsınız. Acele yok.';
  }

  @override
  String monthlyWaitPartner(String partner) {
    return '$partner yanıtlıyor';
  }

  @override
  String monthlyWaitSteps(int done, int total) {
    return '$done / $total adım';
  }

  @override
  String get monthlyWaitLater => 'Sonra bakarım';

  @override
  String get monthlyRevealTitle => 'Cevaplar açıldı';

  @override
  String get monthlyGroupWord => 'Tek kelime';

  @override
  String get monthlyGroupAppreciation => 'Takdir';

  @override
  String get monthlyGroupMoment => 'En güzel an';

  @override
  String get monthlyGroupPositions => 'İki bakış';

  @override
  String get monthlyGroupStress => 'Sizi yoranlar';

  @override
  String get monthlyGroupOther => 'Bu ayın başka yanları';

  @override
  String get monthlyVantageNear => 'Burada yakın duruyorsunuz.';

  @override
  String get monthlyVantageApart => 'Burada farklı yerlerde duruyorsunuz.';

  @override
  String get monthlyVantageHint =>
      '“Senin tarafında nasıldı?” diye sorabilirsiniz.';

  @override
  String get monthlySameChoice => 'İkiniz de aynısını seçtiniz.';

  @override
  String monthlyStarredBy(String name) {
    return '$name bunu konuşmak istiyor';
  }

  @override
  String get monthlyRevealNext => 'Bir konu seçin';

  @override
  String get monthlyRevealEmpty =>
      'Bu ay yan yana açılan cevap yok. İsterseniz yine de birlikte bir şey konuşabilirsiniz.';

  @override
  String get monthlyYou => 'Sen';

  @override
  String get monthlyTopicEyebrow => 'Birlikte';

  @override
  String get monthlyTopicTitle =>
      'Bu ay üzerine <i>konuşmak</i> ister misiniz?';

  @override
  String get monthlyTopicLead =>
      'Cevaplarınızdan birkaç öneri; hiçbirini seçmeyebilirsiniz.';

  @override
  String get monthlyReasonStarred => 'İşaretlediğiniz bir şey';

  @override
  String get monthlyReasonApart => 'Burada farklı yerlerde duruyorsunuz';

  @override
  String get monthlyReasonTogether => 'Burada yakın duruyorsunuz';

  @override
  String get monthlyReasonMonth => 'Bu ayın cevaplarından';

  @override
  String get monthlyTopicConfirm => 'Bunu konuşalım';

  @override
  String get monthlyTopicNone => 'Bu ay konuşmayalım';

  @override
  String get monthlyTopicEmpty =>
      'Bu ay için önerilecek bir konu yok. İsterseniz yine de oturup sohbet edebilirsiniz.';

  @override
  String get monthlyTopicContinue => 'Devam';

  @override
  String get monthlyPauseEyebrow => 'Birlikte zaman';

  @override
  String get monthlyPauseTitle =>
      'Bir yere <i>oturup</i> konuşmak ister misiniz?';

  @override
  String get monthlyPauseLead => 'Çözmek gerekmiyor. Birbirinizi duymak yeter.';

  @override
  String monthlyPauseTopic(String topic) {
    return 'Konu: $topic';
  }

  @override
  String get monthlyPauseNoTopic =>
      'Bu ay bir konu seçmediniz. İsterseniz serbestçe sohbet edebilirsiniz.';

  @override
  String get monthlyPauseStarters => 'Buradan başlayabilirsiniz';

  @override
  String get monthlyPauseDone => 'Konuştuk';

  @override
  String get monthlyPauseLater => 'Sonra';

  @override
  String get monthlyAfterTitle => 'Konuştuktan <i>sonra</i>';

  @override
  String get monthlyAfterLead =>
      'İsterseniz küçük bir dilek ve küçük bir niyet bırakabilirsiniz. İkisi de boş kalabilir.';

  @override
  String get monthlyAfterWish => 'Küçük bir dilek';

  @override
  String get monthlyAfterWishHint => 'Eğer … olursa, … yaparız.';

  @override
  String get monthlyAfterOffer => 'Küçük bir niyet';

  @override
  String get monthlyAfterOfferHint =>
      'Önümüzdeki ay onun için yapmak istediğim küçük bir şey';

  @override
  String get monthlyAfterShare => 'Kartpostala eklensin';

  @override
  String get monthlyAfterShareHint => 'Kapatırsanız yalnızca sizde kalır.';

  @override
  String get monthlyAfterContinue => 'Kartpostala geç';

  @override
  String get monthlyCardEyebrow => 'Bu ayın kartpostalı';

  @override
  String monthlyCardTitle(String month) {
    return '$month <i>sizinle</i> geçti';
  }

  @override
  String monthlyCardMonth(String month) {
    return '$month kartpostalı';
  }

  @override
  String get monthlyCardKeep => 'Saklayın';

  @override
  String get monthlyCardShare => 'Paylaşın';

  @override
  String get monthlyCardPrivate =>
      'Kelimeleriniz ve ayın bir sahnesi. Yalnızca ikinizin görebileceği bir yerde saklanır.';

  @override
  String get monthlyCardShareNote =>
      'Paylaşırsanız yalnızca kartpostalda görünen sözcükler gider.';

  @override
  String get monthlyCardPromise => 'Söz';

  @override
  String monthlyCardTopic(String topic) {
    return 'Konuştuğunuz: $topic';
  }

  @override
  String monthlyCardShareText(String month) {
    return '$month kartpostalımız';
  }

  @override
  String get monthlySealNone => 'Konuştuktan sonra mühürlenir.';

  @override
  String get monthlySealHalf =>
      'Mührünüzün yarısı hazır. Mühür, ikiniz de konuştuğunuzu söylediğinizde tamamlanır.';

  @override
  String get monthlySealFull => 'Mühürlendi.';

  @override
  String monthlySealSemantics(String state) {
    return 'Mühür: $state';
  }

  @override
  String get monthlySealStateNone => 'boş';

  @override
  String get monthlySealStateHalf => 'yarım';

  @override
  String get monthlySealStateFull => 'tam';

  @override
  String get monthlySumWords => 'Bu ayı şöyle gördünüz';

  @override
  String get monthlySumApart => 'Burada farklı yerlerde durmuş olabilirsiniz';

  @override
  String get monthlySumMoment => 'En sevdiğiniz ortak an';

  @override
  String get monthlySumContinue => 'Devam etmek istediğiniz';

  @override
  String get monthlySumReturn => 'Yeniden dönmek istediğiniz';

  @override
  String get monthlyBizEyebrow => 'Bu ay';

  @override
  String monthlyBizSealedTitle(String month) {
    return '$month kartpostalınız <i>hazır</i>';
  }

  @override
  String get monthlyBizSealedBody => 'Birlikte baktığınız bir ay daha.';

  @override
  String monthlyBizHalfTitle(String month) {
    return '$month kartpostalınız <i>hazır</i>';
  }

  @override
  String get monthlyBizHalfBody =>
      'Mühür, ikiniz de konuştuğunuzda tamamlanır.';

  @override
  String monthlyBizOpenTitle(String month) {
    return '$month kartpostalınız <i>açıldı</i>';
  }

  @override
  String get monthlyBizOpenBody => 'Konuştuğunuzda mühürlenir.';

  @override
  String get monthlyBizDeck => 'Kartpostallarımız';

  @override
  String get monthlyBizDeckAll => 'Tümü';

  @override
  String get monthlyBizMementosTitle => 'Hatıralarımız';

  @override
  String get monthlyBizMementosDetail =>
      'Kartpostallar, tamamladığınız yolculuklar ve özel günler.';

  @override
  String get monthlyMementosTitle => 'Hatıralarımız';

  @override
  String get monthlyMementosLead =>
      'Birlikte biriktirdiğiniz kartpostallar, yolculuklar ve özel günler.';

  @override
  String get monthlyMementosEmptyTitle => 'Hatıralarınız burada birikecek';

  @override
  String get monthlyMementosEmptyBody =>
      'Bir ayı birlikte değerlendirdiğinizde ya da bir yolculuğu tamamladığınızda burada saklanır.';

  @override
  String get monthlyMementoJourney => 'Yolculuğu tamamladınız';

  @override
  String get monthlyMementoJourneyBody => 'Birlikte tamamladınız.';

  @override
  String get monthlyMementoSealHalf => 'Mührün yarısı hazır';

  @override
  String get monthlyMementoSealOpen => 'Konuştuğunuzda mühürlenir';

  @override
  String get monthlyErrorTitle => 'Bu Ay Biz açılamadı';

  @override
  String get monthlyNeedPartnerTitle => 'Bu Ay Biz ikiniz için';

  @override
  String get monthlyNeedPartnerBody =>
      'Partneriniz bağlandığında ayı birlikte değerlendirebilirsiniz.';

  @override
  String get monthlyClosedNote => 'Bu Ay Biz, her ayın son günlerinde açılır.';

  @override
  String get monthlyClosedAction => 'Tamam';

  @override
  String get monthlySavedToast => 'Kartpostal Biz’de saklandı';

  @override
  String get talkMoreSemantics => 'Seçenekler';

  @override
  String get monthlyWaitPrivate =>
      'Cevaplarınız yalnızca ikiniz de bitirince açılır';

  @override
  String get weeklyQuietWeek => 'Bu haftanın ilk ortak anı burada görünecek.';

  @override
  String get monthlyBizIdleTitle =>
      'Her ayın son günlerinde birlikte <i>dönüp bakabilirsiniz</i>';

  @override
  String get monthlyBizIdleBody =>
      'Cevaplarınızdan ve iki kelimenizden bir kartpostal çıkar.';

  @override
  String get memoriesSubtitle => 'Birlikte biriktirdikleriniz.';

  @override
  String get memoriesPromptEyebrow => 'Bir an ekleyin';

  @override
  String get memoriesEmptyHeadline =>
      'İlk anınızı birlikte <i>saklamak</i> ister misiniz?';

  @override
  String get konusLead => 'Cevaplarınızın üzerine, kendi hızınızda.';

  @override
  String get konusEmptyTitle => 'Henüz konuşmadınız';

  @override
  String get konusEmptyBody =>
      'Bir cevabı açtığınızda, üzerine konuşmak için burada bir yer olur.';

  @override
  String get konusEmptyAction => 'Günün sorusuna git';

  @override
  String konusPickedByPartner(String name) {
    return '$name bu saati seçti';
  }

  @override
  String get konusPickedByMe => 'Bu saati siz seçtiniz';

  @override
  String get konusThreadMore => 'Seçenekler';

  @override
  String get konusThreadBack => 'Geri';

  @override
  String get konusSendSemantics => 'Gönder';

  @override
  String get konusSavedLink => 'Kaydettiğiniz cevaplar';

  @override
  String get konusFilterEmpty => 'Bu türden bir konuşmanız henüz yok.';

  @override
  String get welcomeAtTitle1 => 'İkiniz için,\n<i>sakin</i> bir yer';

  @override
  String get welcomeAtBody1 =>
      'Her gün küçük bir soru. Cevaplarınız ikiniz de bitirince açılır.';

  @override
  String get welcomeAtTitle2 => 'Önce <i>kendi</i>\ncevabınız';

  @override
  String get welcomeAtBody2 =>
      'Siz yazarken eşiniz göremez. Cevabınız mühürlü kalır.';

  @override
  String get welcomeAtTitle3 => 'Sonra <i>birlikte</i>\naçılır';

  @override
  String get welcomeAtBody3 =>
      'İkiniz de yazınca cevaplar aynı anda açılır. Gülmek, şaşırmak, konuşmak size kalmış.';

  @override
  String get welcomeAtTitle4 => 'Hikâyeniz\n<i>birikir</i>';

  @override
  String get welcomeAtBody4 =>
      'Cevaplar, anılar ve önemli günler ikinize ait tek bir yerde toplanır.';

  @override
  String get welcomeAtStart => 'Başlayalım';

  @override
  String get welcomeAtHaveAccount => 'Zaten hesabım var';

  @override
  String get authCodeEyebrow => 'Giriş kodunuz';

  @override
  String get onboardingNameLabel => 'Adınız';

  @override
  String get onboardingInviteBody =>
      'Bir bağlantı paylaşın; o da katılınca sorular başlar. Beklerken tek başınıza da başlayabilirsiniz.';

  @override
  String get connectEnterTitle => 'Davet <i>kodunuzu</i> girin';

  @override
  String get connectLinkEyebrow => 'Davet bağlantınız';

  @override
  String get connectCopyLink => 'Bağlantıyı kopyala';

  @override
  String connectValidUntilShort(String date) {
    return 'Son gün: $date';
  }

  @override
  String get connectSkipAlone => 'Önce tek başıma bakayım';

  @override
  String get connectHaveCode => 'Davet kodum var';

  @override
  String get connectShowInvite => 'Eşimi ben davet edeyim';

  @override
  String get connectInviterEyebrow => 'Davet eden';

  @override
  String get exploreSearchLabel => 'Ara';

  @override
  String get exploreSearchHint => 'Konu, oyun, yolculuk ya da buluşma fikri';

  @override
  String get exploreSearchEmpty => 'Buna uyan bir şey bulamadık.';

  @override
  String get exploreSearchTopics => 'Konular';

  @override
  String get exploreSearchGames => 'Oyunlar';

  @override
  String get exploreSearchJourneys => 'Yolculuklar';

  @override
  String get exploreSearchIdeas => 'Buluşma fikirleri';

  @override
  String get exploreTimeQuestion =>
      'Bugün birbiriniz için ne kadar vaktiniz var?';

  @override
  String get exploreTimeEvening => 'Bir akşam';

  @override
  String exploreTimeSemantics(String label) {
    return 'Bugünkü vakit: $label';
  }

  @override
  String get exploreQuickMeta => 'Üç dört soru, birkaç dakika';

  @override
  String get exploreQuickMore => 'Tüm oyunlar';

  @override
  String get exploreTogetherTitle => 'Birlikte';

  @override
  String get exploreTogetherLead => 'Acele etmeden; canınız isteyince.';

  @override
  String exploreIdeaHours(String hours) {
    return '$hours saat';
  }

  @override
  String exploreIdeaMinutes(int count) {
    return '$count dk';
  }

  @override
  String bondRemaining(int n) {
    return 'Birbirinizi bu konuda tanımak için $n soru kaldı.';
  }

  @override
  String get bondLess => 'Daha az göster';

  @override
  String get bondWhySheetTitle => 'Size bunu <i>önerdik</i>';

  @override
  String get bondWhyTimeTitle => 'Seçtiğiniz süreye uygun';

  @override
  String bondWhyTimeDetail(int n) {
    return 'Bu tur yaklaşık $n dakika sürer.';
  }

  @override
  String get bondStarsCaption =>
      'Birlikte ne kadar yol aldığınızı gösterir; bir not değildir.';

  @override
  String bondStagesSemantics(String stages) {
    return 'Aşamalar: $stages';
  }

  @override
  String get themeEyebrow => 'Konu';

  @override
  String get themeMoreLabel => 'Diğer';

  @override
  String get themesFilterTitle => 'Neye bakmak istersiniz?';

  @override
  String get themesFilterLabel => 'Filtre';

  @override
  String resultHeadlineSome(String total, String same) {
    return '$total sorunun <i>$same</i>\naynı yerdeydiniz';
  }

  @override
  String resultHeadlineAll(String total) {
    return '<i>Hepsinde</i> aynı yerdeydiniz;\nnedenleri de aynı mı?';
  }

  @override
  String get resultHeadlineNone => 'Bu turda <i>farklı yerlerdeydiniz</i>';

  @override
  String get resultHeadlineOneSame => 'Bu soruda <i>aynı yerdeydiniz</i>';

  @override
  String get resultHeadlineOneDiff => 'Bu soruda <i>farklı yerlerdeydiniz</i>';

  @override
  String get resultHeadlineWaiting => 'Senin cevapların <i>hazır</i>';

  @override
  String get resultHeadlineOpen => 'İkinizin cevapları <i>yan yana</i>';

  @override
  String get resultLead =>
      'Bu bir uyum puanı değil. Farklı cevaplar, birbirinizi tanımanın en kısa yolu.';

  @override
  String get resultLater => 'Sonra';

  @override
  String get resultMarkSame => 'Aynı yerdeydiniz';

  @override
  String get resultMarkDifferent => 'Farklı yerdeydiniz';

  @override
  String resultNoteFrom(String name, String note) {
    return '$name: $note';
  }

  @override
  String get answerHint =>
      'Birkaç cümle yeter; istersen tek bir kelime de olur.';

  @override
  String get answerLater => 'Sonra devam ederim';

  @override
  String get answerMoreWhy => 'Bu soru neden burada?';

  @override
  String get answerSealedTitle => 'Cevabınız <i>kapalı zarfta</i>';

  @override
  String answerSealedBody(String name) {
    return '$name cevaplayınca ikiniz birlikte açarsınız. Acele yok.';
  }

  @override
  String get answerSealedPanelTitle => 'Senin cevabın mühürlendi';

  @override
  String get answerSealedPanelBody => 'Yalnızca ikiniz açabilirsiniz';

  @override
  String get answerReadyTitle => 'İki zarf da <i>hazır</i>';

  @override
  String get revealStarterWhy => 'Neden bunu seçtin?';

  @override
  String get revealStarterRemind => 'Bana bir şey hatırlattı';

  @override
  String get revealReactHeart => 'Kalp bırak';

  @override
  String get revealReactHand => 'Eller havada';

  @override
  String get revealReactBulb => 'Aklımda kaldı';

  @override
  String get revealReactTalk => 'Konuşalım';

  @override
  String get revealReactMore => 'Başka bir tepki';

  @override
  String revealReactPartner(String name) {
    return '$name bu tepkiyi bıraktı';
  }

  @override
  String get monthlyEntryMinutes => 'Yaklaşık 6 dakika';

  @override
  String get monthlyTodayTitleReady => 'Bu Ay Biz hazır';

  @override
  String get monthlyTodayTitle => 'Bu Ay Biz';

  @override
  String get monthlyTodayMetaReady => '6 dk · ayrı ayrı';

  @override
  String get monthlyTodayMetaContinue => 'Kaldığınız yerden';

  @override
  String get monthlyTodayMetaOpened => 'Birlikte bakabilirsiniz';

  @override
  String get monthlyTodayMetaTalk => 'Konuşma sizi bekliyor';

  @override
  String get monthlyEyebrowWord => 'Tek kelime';

  @override
  String monthlyWordTitle(String month) {
    return '$month tek kelimeyle <i>anlatsan?</i>';
  }

  @override
  String get monthlyWordNote => 'Sonra kartpostalınıza birlikte yazılır.';

  @override
  String get monthlyScaleNone => 'Cevabınız';

  @override
  String get monthlySealedNote =>
      'Bu cevap yalnızca ikiniz de bitirince açılır.';

  @override
  String get monthlyWhyShort => 'Neden bunu soruyoruz?';

  @override
  String get monthlyRevealStar => 'Aynı ayı iki <i>bakıştan</i> gördünüz';

  @override
  String get monthlyRevealSame => 'İkiniz de aynı <i>kelimeyi</i> seçtiniz';

  @override
  String get monthlyPrevCards => 'Önceki kartpostallar';

  @override
  String get monthlyDeckLead =>
      'Her ayın bir sahnesi ve iki kelime. Yukarı kaydırarak eskilere dönebilirsiniz.';

  @override
  String get monthlyDeckEmpty =>
      'Kartpostallarınız burada üst üste birikecek. İlkini bir ayı birlikte değerlendirdiğinizde alırsınız.';

  @override
  String get yearBookTitle => 'Bizim <i>yılımız</i>';

  @override
  String get yearBookLead =>
      'Yılın sonunda kartpostallarınız küçük bir kitapta toplanır.';

  @override
  String yearBookCount(int n) {
    return '$n kartpostal';
  }

  @override
  String get yearBookOpen => 'Aralık’ta tamamlanır';

  @override
  String get yearBookClosed => 'Yıl tamamlandı';

  @override
  String get yearBookPreview => 'Önizleyin';

  @override
  String get yearBookEmpty =>
      'Kartpostallarınız burada toplanacak. İlkini bir ayı birlikte değerlendirdiğinizde alırsınız.';

  @override
  String get yearBookFigures => 'Yılın rakamları';

  @override
  String get yearBookPreviewEyebrow => 'Kitap önizlemesi';

  @override
  String yearBookPage(int n, int total) {
    return 'Sayfa $n / $total';
  }

  @override
  String get yearBookPreviewNote =>
      'Yalnızca uygulamada, ikinizin görebileceği bir yerde durur.';

  @override
  String get yearBookCover => 'Kapak';

  @override
  String get jestEyebrow => 'Küçük bir jest';

  @override
  String get jestTitle => 'Bugün <i>küçük</i> bir şey?';

  @override
  String get jestPaperEyebrow => 'İsterseniz';

  @override
  String jestFromWish(String name) {
    return '$name bunu kartpostalınıza yazmıştı.';
  }

  @override
  String jestFromOffer(String name) {
    return '$name bunu sizin için yapmak istemişti.';
  }

  @override
  String get jestDone => 'Yaptım';

  @override
  String get jestOther => 'Başka bir fikir';

  @override
  String get jestNotToday => 'Bugün olmasın';

  @override
  String get jestDoneTitle => 'Bugünlük <i>bu kadar</i> yeter';

  @override
  String get jestDoneBody => 'Bunu yalnızca siz bilirsiniz.';

  @override
  String get jestEmptyTitle => 'Bugün için bir <i>istek</i> yok';

  @override
  String get jestEmptyBody =>
      'Bir ayı birlikte değerlendirdiğinizde, yazdığınız küçük istekler burada görünür.';

  @override
  String get jestTodayTitle => 'Küçük bir jest';

  @override
  String get jestTodayMeta => 'İsterseniz · bir dakika';

  @override
  String get jestClose => 'Tamam';

  @override
  String calBoardStreak(int streak) {
    return 'Ritminiz: <i>$streak</i> gün';
  }

  @override
  String get paywallBoardTitle => 'Birlikte <i>daha fazlası</i>.';

  @override
  String get paywallBoardActiveTitle => 'Atcha+ <i>açık</i>.';

  @override
  String get capsuleBoardTitle => 'Zaman <i>kapsülü</i>';

  @override
  String get monthlyTalkStarter1 => 'Bu ay en çok hangi anımız aklında kaldı?';

  @override
  String get monthlyTalkStarter2 =>
      'Birbirimize daha çok vakit ayırmak için küçük bir şey ne olur?';

  @override
  String get monthlyTalkStarter3 => 'Seni en çok hangi anda yakın hissettim?';

  @override
  String get monthlyWhySheetTitle => 'Bunu <i>neden</i> soruyoruz?';

  @override
  String bizCoupleNames(String me, String partner) {
    return '$me <i>&</i> $partner';
  }

  @override
  String todayGreetingName(String greeting, String name) {
    return '$greeting, <i>$name</i>';
  }

  @override
  String get todayHeadWaiting => 'Cevabın <i>zarfta</i>';

  @override
  String todayHeadWaitingBody(String name) {
    return '$name de cevaplayınca ikiniz birlikte açarsınız. Acele yok.';
  }

  @override
  String todayHeadPartner(String name) {
    return '<i>$name</i> cevapladı';
  }

  @override
  String get todayHeadPartnerBody => 'Sıra sende. İstediğin zaman.';

  @override
  String get todayHeadReady => 'İkiniz de <i>cevapladınız</i>';

  @override
  String get todayHeadReadyBody => 'Birlikte açmaya hazır. Acele yok.';

  @override
  String get todayInviteCaption => 'Cevaplarınız ikiniz de bitirince açılır';

  @override
  String get todayNext => 'Bugünün devamı';

  @override
  String get todayDoneList => 'Bugün tamamladıklarınız';

  @override
  String get todaySealedTitle => 'Senin cevabın mühürlendi';

  @override
  String get todaySealedBody => 'Yalnızca ikiniz açabilirsiniz';

  @override
  String get todayStartersEyebrow => 'Konuşmaya bir yerden başlamak için';

  @override
  String get todayStarterRemind => 'Bu bana bir şey hatırlattı';

  @override
  String get settingsGroupForYou => 'Sizin için';

  @override
  String get settingsGroupData => 'Verileriniz';

  @override
  String get settingsGroupHelp => 'Yardım';

  @override
  String get settingsGroupPrefs => 'Tercihleriniz';

  @override
  String get settingsHelpRow => 'Destek ve geri bildirim';

  @override
  String get settingsSafetyRow => 'Güvenlik ve bildirme';

  @override
  String get settingsStateOn => 'Açık';

  @override
  String get settingsStateOff => 'Kapalı';

  @override
  String settingsReminderValue(String part, String time) {
    return '$part $time';
  }

  @override
  String get settingsDayMorning => 'Sabah';

  @override
  String get settingsDayAfternoon => 'Öğleden sonra';

  @override
  String get settingsDayEvening => 'Akşam';

  @override
  String get askHeadline => 'Hangi <i>soruyu</i> sormak istersiniz?';

  @override
  String get exploreTimeBusyTitle => 'Bugün yoğunum';

  @override
  String get exploreTimeBusyBody => 'Kısa, hafif bir şey yeter';

  @override
  String get exploreTimeBalancedTitle => 'Dengeli bir gün';

  @override
  String get exploreTimeBalancedBody => 'Birkaç dakikamızı ayırabiliriz';

  @override
  String get exploreTimeFreeTitle => 'Bugün tamamen partnerimin olabilirim';

  @override
  String get exploreTimeFreeBody => 'Uzun, derin bir şey olsun';

  @override
  String get exploreJourneysDetail => 'Birlikte, adım adım. Canınız isteyince';

  @override
  String get exploreIdeasDetail => 'Buluşma ve gün fikirleri. İsterseniz bakın';

  @override
  String get guidesDoneSection => 'Tamamladıklarınız';

  @override
  String get deckQuizTitle => 'Quizler';

  @override
  String get deckGamesTitle => 'Oyunlar';

  @override
  String get deckJourneysTitle => 'Yolculuklar';

  @override
  String deckCount(int count) {
    return '$count seçenek';
  }

  @override
  String get deckRandomStart => 'Rastgele başla';

  @override
  String deckNextUp(String name) {
    return 'Bu sefer: $name';
  }

  @override
  String get deckChoose => 'Kendim seçeyim';

  @override
  String get deckChooseTitle => 'Hangisini oynayalım?';

  @override
  String get deckChooseJourney => 'Hangi yolculuk?';

  @override
  String celebrateStreakDays(int count) {
    return '$count gün üst üste';
  }

  @override
  String get celebrateStreakFirst => 'Seriniz bugün başladı';

  @override
  String get celebrateWellDone => 'Bugün de birlikteydiniz';

  @override
  String celebrateLevelUp(String stage) {
    return 'Yeni yıldız: $stage';
  }

  @override
  String celebrateLevelUpTopic(String topic) {
    return '$topic konusunda';
  }

  @override
  String get celebrateContinue => 'Devam';

  @override
  String celebrateSemantics(String line) {
    return 'Tebrikler. $line';
  }

  @override
  String get celebrateStreakUnit => 'gün üst üste';

  @override
  String get explorePlacesTitle => 'Yolculuklar ve buluşma fikirleri';

  @override
  String get explorePlacesButton => 'Yolculuklar ve buluşma fikirleri';

  @override
  String get exploreSuggestEyebrow => 'Size bir öneri';

  @override
  String get exploreSuggestResumeEyebrow => 'Kaldığınız yer';

  @override
  String get exploreSuggestStart => 'Başlayalım';

  @override
  String get exploreSuggestIdea => 'Bir göz atalım';

  @override
  String get explorePlacesEmpty => 'Burada henüz bir şey yok.';

  @override
  String get explorePlacesOther => 'Diğer fikirler';

  @override
  String get answerDepthIdle => 'Yazdıkça yıldızlar dolar';

  @override
  String answerDepthStars(int count) {
    return '$count yıldızlı cevap';
  }

  @override
  String get answerDepthSemantics => 'Cevabın ne kadar dolu olduğu';

  @override
  String get flowBridgeEyebrow => 'Isınma tamam';

  @override
  String get flowBridgeTitle => 'Sırada <i>günün sorusu</i>';

  @override
  String get flowBridgeBody =>
      'Isınma cevapların mühürlendi. İstersen şimdi günün sorusuna geçebilirsin; cevaplarınız ikiniz de bitirince birlikte açılır.';

  @override
  String get flowBridgeNext => 'Soruya geç';

  @override
  String get flowBridgeLater => 'Sonra';

  @override
  String get todayFlowEyebrow => 'Bugünün turu';

  @override
  String todayFlowMeta(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count adım · acele yok',
    );
    return '$_temp0';
  }

  @override
  String todayFlowWarmup(String game) {
    return 'Isınma · $game';
  }

  @override
  String get todayFlowQuestion => 'Günün sorusu';

  @override
  String get todayFlowReveal => 'Birlikte açılış';

  @override
  String get todayFlowRevealWaiting => 'İkiniz de bitirince açılır';

  @override
  String get todayFlowRevealReady => 'Açılmaya hazır';

  @override
  String get todayFlowStart => 'Isınmayla başla';

  @override
  String get todayFlowToQuestion => 'Soruya geç';

  @override
  String get todayFlowBackToWarmup => 'Isınmaya dön';

  @override
  String get todayFlowClosureBody =>
      'Turu birlikte bitirdiniz. Asıl güzel kısım şimdi: cevaplarınız üzerine konuşmak.';

  @override
  String get todayRevealEyebrow => 'Günün sorusu · açıldı';

  @override
  String get todayEncore => 'İsterseniz bir tur daha';

  @override
  String todayThemeLine(String theme) {
    return 'Bugün $theme günü.';
  }

  @override
  String get todayThemeMon => 'destek';

  @override
  String get todayThemeTue => 'merak';

  @override
  String get todayThemeWed => 'oyun';

  @override
  String get todayThemeThu => 'takdir';

  @override
  String get todayThemeFri => 'iyi haber';

  @override
  String get todayThemeSat => 'yenilik';

  @override
  String get todayThemeSun => 'anlam';

  @override
  String todayTomorrow(String theme) {
    return 'Yarın <i>$theme</i> günü. Yeni bir tur sizi bekliyor.';
  }

  @override
  String get todayWeekDays => 'P,S,Ç,P,C,C,P';

  @override
  String todayWeekSemantics(String days) {
    return 'Bu hafta birlikte bir şey yaptığınız günler: $days';
  }

  @override
  String get todayWeekSemanticsNone => 'Bu hafta yeni başlıyor.';

  @override
  String get todayFlowShortWarmup => 'Isınma';

  @override
  String get todayFlowShortQuestion => 'Soru';

  @override
  String get todayFlowShortReveal => 'Açılış';

  @override
  String get echoEyebrow => 'Sözlerinizden';

  @override
  String get echoOpen => 'Bu konuşmayı yeniden aç';

  @override
  String get echoLead =>
      'Bir zamanlar böyle demiştiniz. Bugün olsa ne derdiniz?';

  @override
  String weeklyInsightDifferent(int different) {
    String _temp0 = intl.Intl.pluralLogic(
      different,
      locale: localeName,
      other:
          '$different tanesinde farklı yerdeydiniz; en güzel sohbetler orada.',
    );
    return '$_temp0';
  }

  @override
  String exploreContinueTitle(String topic) {
    return 'Bugünün sorusu $topic konusundandı';
  }

  @override
  String get exploreContinueMeta => 'Bu konuda bir tur daha ister misiniz?';

  @override
  String get todayFullTitle => 'Bugün <i>tam gün</i>';

  @override
  String get todayFullBody =>
      'Üçünü de birlikte yaptınız. Bugün ikiniz için güzel bir gündü.';

  @override
  String get todayCountedBody =>
      'Bugün birlikte bir şey yaptınız, ritminiz sürüyor. Gerisi isterseniz burada.';

  @override
  String todayRhythm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ritminiz: $count gün',
    );
    return '$_temp0';
  }

  @override
  String get togetherEyebrow => 'Bu akşam birlikte';

  @override
  String togetherMinutes(int minutes) {
    return '$minutes dk';
  }

  @override
  String get togetherAtHome => 'evde';

  @override
  String get togetherOutside => 'dışarıda';

  @override
  String get togetherRemote => 'uzaktan da olur';

  @override
  String get togetherAnywhere => 'her yerde';

  @override
  String get togetherDone => 'Yaptık';

  @override
  String get togetherSwap => 'Başka bir fikir';

  @override
  String get togetherDidLine =>
      'Yaptınız. Bugün birlikte bir şey daha biriktirdiniz.';

  @override
  String get togetherPhoto => 'Fotoğrafını Geçmiş\'e ekle';

  @override
  String get togetherUndo => 'Geri al';

  @override
  String get todayFlowShortTogether => 'Bu akşam';

  @override
  String todayFlowTogether(String title) {
    return 'Bu akşam · $title';
  }

  @override
  String get togetherDoneShort => 'Yaptınız';

  @override
  String todayFlowQuestionSealed(String name) {
    return 'Senin cevabın mühürlendi · $name bekleniyor';
  }

  @override
  String get todayFlowWarmupOptional => 'Isınmayı bitir, istersen';

  @override
  String todayMonthDays(int count) {
    return 'Bu ay birlikte $count gün';
  }

  @override
  String get togetherOnCall => 'telefonda da olur';

  @override
  String get flagHintRed => 'Olmaz';

  @override
  String get flagHintGrey => 'Duruma göre';

  @override
  String get flagHintGreen => 'Çok iyi';

  @override
  String get stageLivesApart => 'Ayrı evlerde yaşıyoruz';

  @override
  String todayThemeTonight(String theme, String title) {
    return 'Bugün $theme günü. Bu akşam: $title.';
  }

  @override
  String get todayFlowSeeTonight => 'Bu arada bu akşama göz at';

  @override
  String get todayFlowShortJourney => 'Yolculuk';

  @override
  String todayFlowJourney(String title) {
    return 'Yolculuk · $title';
  }

  @override
  String get todayFlowSeeJourney => 'Bu arada yolculuk adımına göz at';

  @override
  String todayTopicLine(String topic) {
    return 'Bugünün konusu: $topic';
  }

  @override
  String get todayJourneyEyebrow => 'Yolculuktan bir adım';

  @override
  String get todayJourneyStart => 'Adıma geç';

  @override
  String todayJourneyFresh(int minutes) {
    return '$minutes dk · tek soru';
  }

  @override
  String get todayJourneyOpened => 'Birlikte açtınız';

  @override
  String todayJourneyPartner(String name) {
    return '$name cevapladı · sıra sende';
  }

  @override
  String get quizTitle => 'Haftanın Quizi';

  @override
  String get quizUnavailable =>
      'Bu haftanın quizi henüz hazır değil. Biraz sonra yeniden bakabilirsiniz.';

  @override
  String get quizAnother => 'Bir quiz daha';

  @override
  String quizPartnerReady(String name) {
    return '$name hazır';
  }

  @override
  String quizArrived(String name) {
    return '$name geldi';
  }

  @override
  String quizMeta(int size, int total) {
    return '$size seçenek · $total eşleşme';
  }

  @override
  String quizProgress(int played, int total) {
    return '$played/$total eşleşme';
  }

  @override
  String get quizFinal => 'Final';

  @override
  String get quizSemi => 'Yarı final';

  @override
  String get quizQuarter => 'Çeyrek final';

  @override
  String quizLast(int size) {
    return 'Son $size';
  }

  @override
  String get quizStatusReady => 'Hazır';

  @override
  String get quizStatusHere => 'Burada';

  @override
  String get quizStatusInvited => 'Davet gitti';

  @override
  String get quizStatusAway => 'Henüz gelmedi';

  @override
  String get quizHow =>
      'Her eşleşmede iki seçenek var. İkiniz aynısını seçince o seçenek bir sonraki tura geçer; ayrı düşerseniz biraz konuşup birlikte karar verirsiniz.';

  @override
  String get quizReady => 'Hazırım';

  @override
  String quizReadyWaiting(String name) {
    return 'Sen hazırsın; $name hazır olunca başlıyor.';
  }

  @override
  String get quizApart =>
      'Ayrı düştünüz. Biraz konuşunca biriniz fikrini değiştirebilir; isterseniz yazı tura da olur.';

  @override
  String quizWaitingPick(String name) {
    return '$name henüz seçmedi…';
  }

  @override
  String quizPartnerPicked(String name) {
    return '$name seçimini yaptı. Sıra sende.';
  }

  @override
  String get quizPickHint =>
      'Hangisi sizin için daha önemli? Seçtiğin kartta yüzün belirir.';

  @override
  String get quizVs => 'ya da';

  @override
  String get quizChampionEyebrow => 'Bu haftanın kazananı';

  @override
  String get quizChampionBody =>
      'İkinizin birlikte seçtiği. Neden bu olduğunu konuşmak ister misiniz?';

  @override
  String get quizEntryAgain =>
      'Bu haftanın quizi bitti. Bir tane daha ister misiniz?';

  @override
  String quizEntryDone(String champion) {
    return 'Bu haftanın kazananı: $champion. Bir tane daha?';
  }

  @override
  String get quizEntryContinue =>
      'Yarım kalan quiziniz kaldığı yerden devam ediyor.';

  @override
  String get quizEntryLine =>
      'İki seçenek, tek kazanan. Her turu ikiniz birlikte seçiyorsunuz.';

  @override
  String quizInvitedBy(String name) {
    return '$name seni Haftanın Quizi’ne çağırıyor';
  }

  @override
  String get quizJoin => 'Geliyorum';

  @override
  String inboxQuizInvite(String name) {
    return '$name seni Haftanın Quizi’ne çağırdı';
  }

  @override
  String get capsuleNudgeTitle =>
      'Bunu bir zaman kapsülüne koymak ister misin?';

  @override
  String get capsuleNudgeQuiz =>
      'Bu haftanın seçimini kapsülü açtığınız gün okumak çok tatlı olur.';

  @override
  String get capsuleNudgeBody =>
      'Az önce paylaştıklarınız tazeyken gelecekteki ikinize birkaç satır yazmaya ne dersin?';

  @override
  String capsuleNudgeTopic(String title) {
    return 'Konu önerisi: $title';
  }

  @override
  String get capsuleNudgeButton => 'Kapsüle yazayım';

  @override
  String get capsuleTopicLabel => 'Ne hakkında yazmak istersin?';

  @override
  String get capsuleTopicOwn => 'Kendi konum';

  @override
  String get capsuleTopicOwnHint => 'Konun ne olsun?';

  @override
  String get todayTomorrowTopic =>
      'Yarın <i>yeni bir konu</i>. Yeni bir tur sizi bekliyor.';

  @override
  String get quizCoin => 'Yazı tura atalım';

  @override
  String get capsuleMomentQuizTitle => 'Haftanın Quizi’nden';

  @override
  String capsuleMomentQuizPrompt(String champion) {
    return 'Bu hafta quizde birlikte “$champion” seçtik; bunu açtığımızda…';
  }

  @override
  String get todayQuizWaiting => 'Haftanın Quizi bu hafta sizi bekliyor';

  @override
  String get todayQuizWaitingCta => 'Quize göz at';

  @override
  String get quizReactionSerious => 'Ciddi misin?';

  @override
  String get quizReactionConvince => 'İkna et beni';

  @override
  String get quizReactionYours => 'Tamam, seninki olsun';

  @override
  String quizReactionFrom(String name, String text) {
    return '$name: $text';
  }

  @override
  String get quizReactionSent => 'Gönderildi';

  @override
  String get quizApartHint =>
      'Ayrı yerlerdeyseniz telefonda konuşarak oynamak çok daha keyifli.';

  @override
  String todayFlowWarmupContinue(int done, int total) {
    return 'Isınmayı bitir · $done/$total';
  }

  @override
  String get todayNextJourney => 'Sırada: yolculuktan bir adım';

  @override
  String get settingsSceneFigures => 'Sahnelerde Hilo & Selo';

  @override
  String get settingsSceneFiguresDetail =>
      'Kapalıyken sahnelerde bir çift yerine küçük kâğıt nesneler görünür. Yalnızca bu telefonda.';

  @override
  String get quizChampionCoin =>
      'Finali yazı tura seçti. Sizce doğru mu seçti?';

  @override
  String get boardTitle => 'Atchapoly';

  @override
  String get boardEntryLine =>
      'İkiniz için bir masa oyunu: zar, kart ve biraz cesaret.';

  @override
  String get boardLockedLineMine =>
      'Yetişkinler için; Yakınlık paketi ikinizde de açık olunca başlar.';

  @override
  String boardLockedLinePartner(String name) {
    return 'Senin tarafın açık; $name da Yakınlık paketini açınca başlar.';
  }

  @override
  String get boardLockedTitle => 'Atchapoly 18+';

  @override
  String get boardLockedBodyMine =>
      'Oyunda yakın kartlar ve pozisyon çizimleri var. Ayarlar’daki “Yakınlık paketi (18+)” ikinizde de açık olunca buradan başlar.';

  @override
  String boardLockedBodyPartner(String name) {
    return 'Senin tarafın açık. $name da Ayarlar’dan “Yakınlık paketi (18+)”i açınca oyun buradan başlar.';
  }

  @override
  String get boardLockedSettings => 'Ayarlara git';

  @override
  String get boardIntro =>
      'Zar atılır, taş ilerler. Her karede iki seçenek çıkar; biri seçilir, yapılır, puanı yazılır.';

  @override
  String get boardLength => 'Ne kadar sürsün?';

  @override
  String get boardLengthShort => 'Kısa · 20 puan';

  @override
  String get boardLengthMid => 'Orta · 30 puan';

  @override
  String get boardLengthLong => 'Uzun · 45 puan';

  @override
  String get boardOpen => 'Oyunu kur';

  @override
  String get boardConsent => 'Pas her zaman var; oyun istendiği an biter.';

  @override
  String get boardTurnNow => 'Sıra sende';

  @override
  String boardAlev(int alev, int target) {
    return '$alev/$target puan';
  }

  @override
  String get boardLobbyLine => 'İkiniz de hazır olunca başlıyor.';

  @override
  String get boardReadyYes => 'hazır';

  @override
  String get boardReadyNo => 'bekleniyor';

  @override
  String get boardReady => 'Hazırım';

  @override
  String get boardNotReady => 'Hazır değilim';

  @override
  String boardInvite(String name) {
    return '$name oyuna çağır';
  }

  @override
  String get boardInviteSent => 'Davet gitti';

  @override
  String boardInvitedBy(String name) {
    return '$name seni Atchapoly’ye çağırıyor';
  }

  @override
  String get boardRoll => 'Zarı at';

  @override
  String boardWaitingRoll(String name) {
    return 'Sıra $name için';
  }

  @override
  String boardWaitingResolve(String name) {
    return '$name seçiyor…';
  }

  @override
  String boardGained(String name, int gain) {
    return '$name +$gain puan';
  }

  @override
  String boardAgainLine(String name) {
    return '$name bir kez daha atıyor';
  }

  @override
  String get boardDeckAtes => 'Ateş kartı';

  @override
  String get boardDeckSoru => 'Soru kartı';

  @override
  String get boardDeckCesaret => 'Cesaret kartı';

  @override
  String get boardDeckPoz => 'Yakın poz';

  @override
  String get boardCage => 'Kafes';

  @override
  String boardCageWait(String name) {
    return '$name Kafes’te: bir çift atarsa çıkar, değilse bir tur daha bekler.';
  }

  @override
  String get boardFirstEyebrow => 'İlk zar';

  @override
  String boardFirst(String name) {
    return 'Oyun başladı. İlk zar $name için.';
  }

  @override
  String boardMovedBack(int steps) {
    return '$steps kare geri gittin';
  }

  @override
  String boardMovedForward(int steps) {
    return '$steps kare ileri gittin';
  }

  @override
  String boardStartBonus(int bonus) {
    return 'Başlangıç’tan geçtin: +$bonus puan';
  }

  @override
  String boardMinutes(int minutes) {
    return '$minutes dakika';
  }

  @override
  String get boardAltLabel => 'İçkisiz';

  @override
  String get boardDone => 'Yaptık';

  @override
  String boardSip(int sip) {
    return 'Yerine $sip yudum';
  }

  @override
  String get boardSkip => 'Pas';

  @override
  String get boardOk => 'Devam';

  @override
  String boardWinner(String name) {
    return '$name kazandı';
  }

  @override
  String get boardFinalCard => 'Final kartı';

  @override
  String get boardNewGame => 'Yeni oyun';

  @override
  String get boardLeaveTitle => 'Oyunu bitir?';

  @override
  String get boardLeaveBody =>
      'Oyun ikiniz için de biter. İstediğiniz zaman yenisini kurabilirsiniz.';

  @override
  String get boardLeaveConfirm => 'Bitir';

  @override
  String get boardJoin => 'Geliyorum';

  @override
  String get boardMinimize => 'Tahtaya bak';

  @override
  String boardOpenCard(String label) {
    return 'Seçeneklere dön · $label';
  }

  @override
  String get boardYourTurn => 'Sıra sende';

  @override
  String boardTurnOf(String name) {
    return 'Sıra $name için';
  }

  @override
  String get boardTheirTurn => 'Sırası';

  @override
  String get boardChoose => 'Hangisi?';

  @override
  String boardPoints(int points) {
    return '+$points puan';
  }

  @override
  String get boardPickedDone => 'Yaptık';

  @override
  String get boardPickFirst => 'Önce bir seçenek';

  @override
  String get boardOptionDare => 'Cesaret';

  @override
  String get boardTileStart => 'BAŞLA';

  @override
  String get boardTileCage => 'KAFES';

  @override
  String get boardTileRest => 'MOLA';

  @override
  String get boardTileGoCage => 'KAFESE';

  @override
  String get boardTileAtes => 'ATEŞ';

  @override
  String get boardTileSoru => 'SORU';

  @override
  String get boardTileCesaret => 'CESARET';

  @override
  String get boardTilePoz => 'POZ';

  @override
  String get boardTileTask => 'GÖREV';

  @override
  String get boardTileAgain => 'TEKRAR';

  @override
  String get boardTileSwap => 'DEĞİŞ';

  @override
  String boardTileBack(int steps) {
    return 'GERİ $steps';
  }

  @override
  String boardTileForward(int steps) {
    return 'İLERİ $steps';
  }

  @override
  String boardPozLabel(int n) {
    return 'Pozisyon $n';
  }
}

/// The translations for Portuguese, as used in Brazil (`pt_BR`).
class AppLocalizationsPtBr extends AppLocalizationsPt {
  AppLocalizationsPtBr() : super('pt_BR');

  @override
  String get exploreQuickSubtitle => 'Cinco perguntas, poucos minutos.';

  @override
  String get exploreDeepSubtitle => 'Para uma noite ou um fim de semana.';

  @override
  String get exploreCapsuleBody => 'Uma carta para o futuro de vocês.';

  @override
  String get exploreAskBody => 'Abre quando os dois responderem.';

  @override
  String get exploreHeroEyebrow => 'Para esta noite';

  @override
  String weeklyInsightAnswers(int answers) {
    String _temp0 = intl.Intl.pluralLogic(
      answers,
      locale: localeName,
      other: 'Nesta semana vocês responderam $answers perguntas juntos.',
      one: 'Nesta semana vocês responderam 1 pergunta juntos.',
    );
    return '$_temp0';
  }

  @override
  String weeklyInsightSame(int same) {
    String _temp0 = intl.Intl.pluralLogic(
      same,
      locale: localeName,
      other: 'Em $same delas vocês pensaram igual.',
      one: 'Em 1 delas vocês pensaram igual.',
    );
    return '$_temp0';
  }

  @override
  String weeklyInsightPlay(int games) {
    String _temp0 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: 'Nesta semana vocês jogaram $games jogos juntos.',
      one: 'Nesta semana vocês jogaram 1 jogo juntos.',
    );
    return '$_temp0';
  }

  @override
  String get usCalendarDetail => 'O ritmo de vocês, datas importantes e planos';

  @override
  String get discussNewMessages => 'Mensagens novas';

  @override
  String get discussJumpLatest => 'Ir para a mensagem mais recente';

  @override
  String get profilePickCharacter => 'Ou escolha um personagem';

  @override
  String profileUseCharacter(String name) {
    return 'Usar o personagem $name';
  }

  @override
  String get reactionGroupSpicy => 'Picante';

  @override
  String get reactionMore => 'Todos os emojis';

  @override
  String get bondStageCuriosity => 'Curiosidade';

  @override
  String get bondStageCloseness => 'Proximidade';

  @override
  String get bondStageTrust => 'Confiança';

  @override
  String get bondStageSecureBase => 'Base segura';

  @override
  String get bondStageDeepBond => 'Vínculo profundo';

  @override
  String bondStageLine(String stage) {
    return 'Etapa: $stage';
  }

  @override
  String bondNextLine(int n, String stage) {
    return 'Faltam $n perguntas para chegar a $stage';
  }

  @override
  String get bondDeepest => 'Vocês estão na etapa mais profunda deste tema';

  @override
  String get bondHeroEyebrow => 'O próximo passo';

  @override
  String get bondPlayNow => 'Jogar agora';

  @override
  String get bondAnother => 'Outro tema';

  @override
  String bondPlaying(String game, int n) {
    return '$game · $n perguntas';
  }

  @override
  String get bondKeepGoing => 'Continuem';

  @override
  String bondNextTopic(String topic) {
    return 'A seguir: $topic';
  }

  @override
  String bondCoverSemantics(String stage, String topic) {
    return '$topic, $stage';
  }
}
