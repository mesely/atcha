// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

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
      other: 'días juntos',
      one: 'El primer día de su historia',
    );
    return '$_temp0';
  }

  @override
  String usDaysTogetherSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días juntos',
      one: 'El primer día de su historia',
    );
    return '$_temp0';
  }

  @override
  String usHorizonDay(int number, String distance) {
    return 'Día $number en $distance';
  }

  @override
  String usHorizonYear(int number, String distance) {
    return 'Año $number en $distance';
  }

  @override
  String usHorizonDayTomorrow(int number) {
    return 'El día $number es mañana';
  }

  @override
  String usHorizonYearTomorrow(int number) {
    return 'El año $number es mañana';
  }

  @override
  String usDistanceDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '$count día',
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
      one: '$count mes',
    );
    return '$_temp0';
  }

  @override
  String get usSoloTitle => 'Este espacio es para ustedes dos.';

  @override
  String get usSoloMessage =>
      'Cuando tu pareja se una, su historia se irá guardando aquí.';

  @override
  String get usSoloAction => 'Invita a tu pareja';

  @override
  String get timelineDailyQuestion => 'Pregunta del día';

  @override
  String get timelineToneLight => 'Ligera';

  @override
  String get timelineToneDeep => 'Profunda';

  @override
  String get timelineToneFlirty => 'Coqueta';

  @override
  String get timelineGame => 'Juego';

  @override
  String get timelineMemoryTrip => 'Viaje';

  @override
  String get timelineMemoryDate => 'Cita';

  @override
  String get timelineMemoryHome => 'Casa';

  @override
  String get timelineMemoryMilestone => 'Momento clave';

  @override
  String timelineMemoryByPartner(String name) {
    return 'Lo añadió $name';
  }

  @override
  String insightAnsweredTogether(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Respondieron $count preguntas juntos.',
      one: 'Respondieron $count pregunta juntos.',
    );
    return '$_temp0';
  }

  @override
  String insightTopPack(String pack) {
    return 'Lo que más hablaron fue $pack.';
  }

  @override
  String insightSameChoice(int same, int total) {
    return 'En las preguntas de opción eligieron lo mismo $same de $total veces.';
  }

  @override
  String insightMemoriesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Añadieron $count recuerdos.',
      one: 'Añadieron $count recuerdo.',
    );
    return '$_temp0';
  }

  @override
  String insightGamesCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Terminaron $count juegos.',
      one: 'Terminaron $count juego.',
    );
    return '$_temp0';
  }

  @override
  String milestoneOrdinal(int number) {
    return '$number';
  }

  @override
  String get milestoneStoryStartLabel => 'Día uno · empezó su historia';

  @override
  String milestoneConnectedLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Días desde que se unieron a Atcha HS',
      one: 'Día uno · se unieron a Atcha HS',
    );
    return '$_temp0';
  }

  @override
  String get milestoneConnectedYearLabel => 'Se unieron a Atcha HS';

  @override
  String get milestoneDayLabel => 'días juntos';

  @override
  String milestoneYearLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'años juntos',
      one: 'año juntos',
    );
    return '$_temp0';
  }

  @override
  String milestoneAnswersLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'preguntas respondidas juntos',
      one: 'pregunta respondida juntos',
    );
    return '$_temp0';
  }

  @override
  String get milestoneFirstAnswerNumeral => 'Primera';

  @override
  String get milestoneFirstAnswerLabel => 'respuesta juntos';

  @override
  String milestoneOnThisDayNumeral(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hace $count años',
      one: 'Hace $count año',
    );
    return '$_temp0';
  }

  @override
  String get milestoneOnThisDayLabel => 'un día como hoy';

  @override
  String get commonRetry => 'Reintentar';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonClose => 'Cerrar';

  @override
  String get commonContinue => 'Continuar';

  @override
  String get commonDone => 'Listo';

  @override
  String get commonLoading => 'Cargando';

  @override
  String get commonSkipForNow => 'Ahora no';

  @override
  String get navToday => 'Hoy';

  @override
  String get navPlay => 'Jugar';

  @override
  String get navUs => 'Nosotros';

  @override
  String get you => 'Tú';

  @override
  String get partnerFallbackName => 'Tu pareja';

  @override
  String get coupleMarkLabel => 'Perfil y ajustes';

  @override
  String get answerHidden => 'Respuesta oculta';

  @override
  String get answerHiddenAnswered =>
      'Respondida; se abre cuando respondan los dos';

  @override
  String get revealCompleted => 'Respuestas reveladas';

  @override
  String get reactionMeToo => 'Yo también';

  @override
  String get statusSending => 'Enviando';

  @override
  String get statusSent => 'Enviado';

  @override
  String get statusWaiting => 'Esperando conexión';

  @override
  String get statusFailed => 'No se pudo enviar';

  @override
  String get statusOffline =>
      'Sin conexión; tu respuesta está guardada en este dispositivo';

  @override
  String get offlineBanner =>
      'Estás sin conexión. Tus respuestas están guardadas y se enviarán cuando vuelvas a conectarte.';

  @override
  String stepProgress(int current, int total) {
    return 'Paso $current de $total';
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
      other: 'Quedan $count caracteres',
      one: 'Queda 1 carácter',
      zero: 'Llegaste al límite de caracteres',
    );
    return '$_temp0';
  }

  @override
  String get badgeNew => 'Nuevo';

  @override
  String countBadgeLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nuevos',
      one: '$count nuevo',
    );
    return '$_temp0';
  }

  @override
  String scaleValueLabel(int value, int max) {
    return '$value de $max';
  }

  @override
  String typeToConfirm(String word) {
    return 'Escribe “$word” para confirmar.';
  }

  @override
  String get sheetDragHandle => 'Desliza hacia abajo para cerrar';

  @override
  String mediaTileMore(int count) {
    return '+$count';
  }

  @override
  String get errorTitle => 'Algo salió mal';

  @override
  String get failureOffline =>
      'Sin conexión. Inténtalo de nuevo cuando estés en línea.';

  @override
  String get failureTimeout =>
      'Tardó demasiado. Inténtalo de nuevo en un momento.';

  @override
  String get failureNotAuthenticated =>
      'Tu sesión terminó. Vuelve a iniciar sesión.';

  @override
  String get failureAuthInvalidCredentials =>
      'El correo o la contraseña no son correctos.';

  @override
  String get failureAuth =>
      'No pudimos iniciar sesión. Inténtalo de nuevo en un rato.';

  @override
  String get failureInviteInvalid =>
      'Esta invitación ya no es válida. Puedes pedir un código nuevo.';

  @override
  String get failureInviteExpired =>
      'Esta invitación caducó. Puedes pedir un código nuevo.';

  @override
  String get failureInviteOwn =>
      'Este es tu propio código de invitación. Compártelo con tu pareja.';

  @override
  String get failureInviteUnavailable => 'Este código es de otra pareja.';

  @override
  String get failureAlreadyConnected => 'Ya estás conectado con una pareja.';

  @override
  String get failureAlreadyRevealed =>
      'Las respuestas ya se abrieron y no se pueden cambiar.';

  @override
  String get failurePremiumRequired => 'Esto se abre con Atcha+.';

  @override
  String get failureFreeLimitReached =>
      'Ya usaron las rondas gratis de hoy. Nos vemos mañana.';

  @override
  String get failurePartnerRequired =>
      'Para esto, tu pareja también tiene que unirse.';

  @override
  String get failureToneNotEnabled =>
      'Las preguntas coquetas están desactivadas. Puedes activarlas en Ajustes.';

  @override
  String get failureTooManyPhotos => 'Llegaron al límite de fotos.';

  @override
  String get failureRateLimited =>
      'Vamos más despacio. Inténtalo de nuevo en unos minutos.';

  @override
  String get failureNotFound => 'No encontramos lo que buscas.';

  @override
  String get failureInvalidAnswer =>
      'No se pudo guardar esta respuesta. Revísala, por favor.';

  @override
  String get failureInvalidName => 'Escribe un nombre válido, por favor.';

  @override
  String get failureInvalidDate => 'Elige una fecha válida, por favor.';

  @override
  String get failureNoContent => 'Ahora mismo no hay nada nuevo que mostrar.';

  @override
  String get failureInvalidRequest => 'Esto no se puede hacer ahora mismo.';

  @override
  String get failureUnknown => 'Pasó algo inesperado. Inténtalo de nuevo.';

  @override
  String get envMissingTitle => 'Falta configuración';

  @override
  String get envMissingBody =>
      'Indica SUPABASE_URL y SUPABASE_ANON_KEY con --dart-define.';

  @override
  String get welcomeTitle => 'Un poco más cerca, cada día.';

  @override
  String get welcomeStart => 'Empezar';

  @override
  String get welcomeHaveCode => 'Tengo un código de invitación';

  @override
  String get authEmailTitle => 'Empecemos con tu correo.';

  @override
  String get authEmailBody =>
      'Te enviaremos un código de acceso de 6 dígitos. Sin contraseña, nada que recordar.';

  @override
  String get authEmailLabel => 'Tu correo electrónico';

  @override
  String get authEmailHint => 'nombre@ejemplo.com';

  @override
  String get authEmailInvalid =>
      'Parece que falta algo en esta dirección. ¿La revisas otra vez?';

  @override
  String get authSendCode => 'Enviar código';

  @override
  String get authOrDivider => 'o';

  @override
  String get authContinueApple => 'Continuar con Apple';

  @override
  String get authContinueGoogle => 'Continuar con Google';

  @override
  String get authPrivacyNote =>
      'Usamos tu correo solo para que inicies sesión. Sus respuestas quedan entre ustedes dos.';

  @override
  String get authRateLimited =>
      'Se pidieron varios códigos en poco tiempo. Inténtalo de nuevo en un minuto.';

  @override
  String get authProviderFailed =>
      'El inicio de sesión no terminó. Puedes intentarlo de nuevo o seguir con tu correo.';

  @override
  String get authCodeTitle => 'Revisa tu correo.';

  @override
  String get authCodeSentTo => 'Enviamos un código de 6 dígitos a:';

  @override
  String get authCodeFieldLabel => 'Código de acceso de 6 dígitos';

  @override
  String get authCodeWrong =>
      'Ese código no funcionó o caducó. Puedes pedir uno nuevo.';

  @override
  String get authVerify => 'Verificar';

  @override
  String get authResend => 'Enviar un código nuevo';

  @override
  String authResendIn(int seconds) {
    return 'Nuevo código en $seconds s';
  }

  @override
  String get authCodeResent => 'Te enviamos un código nuevo.';

  @override
  String get authChangeEmail => 'Cambiar correo';

  @override
  String get authCodeSpamHint =>
      '¿No lo encuentras? Mira también en la carpeta de spam.';

  @override
  String get onboardingBack => 'Atrás';

  @override
  String get onboardingNameTitle => '¿Cómo te llamamos?';

  @override
  String get onboardingNameBody =>
      'Con tu nombre basta. Así te verá tu pareja.';

  @override
  String get onboardingNameHint => 'Tu nombre';

  @override
  String get onboardingUsTitle => '¿Desde cuándo están juntos?';

  @override
  String get onboardingUsBody =>
      'Si quieres, añade el día en que empezó todo y recordaremos sus fechas especiales. Solo ustedes dos pueden verlo.';

  @override
  String get onboardingDateLabel => 'Fecha de inicio';

  @override
  String get onboardingDatePlaceholder => 'Elige una fecha';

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
      other: '$countString días',
      one: '1 día',
      zero: 'Hoy',
    );
    return '$_temp0';
  }

  @override
  String get onboardingDateSheetTitle => '¿Cuándo empezó?';

  @override
  String get onboardingLongDistance => 'Relación a distancia';

  @override
  String get onboardingLongDistanceDetail =>
      'Si viven en ciudades o países distintos.';

  @override
  String get onboardingLater => 'Más tarde';

  @override
  String get onboardingConnectTitle => 'Ahora conectemos a los dos.';

  @override
  String get connectTitle => 'Conéctate con tu pareja';

  @override
  String get connectInviteBody =>
      'Envía el enlace a tu pareja o dile el código.';

  @override
  String get connectEnterBody =>
      'Escribe el código de 8 caracteres que te envió tu pareja.';

  @override
  String connectCodeSemantics(String code) {
    return 'Código de invitación $code';
  }

  @override
  String get connectCopied => 'Copiado';

  @override
  String get connectShare => 'Compartir el enlace';

  @override
  String get connectShareAgain => 'Compartir de nuevo';

  @override
  String get connectShareSubject => 'Una invitación a Atcha HS';

  @override
  String connectShareMessage(String link, String code) {
    return 'Te dejé una pregunta en Atcha HS. Respóndela tú también y nuestras respuestas se abrirán juntas: $link\nNuestro código: $code';
  }

  @override
  String get connectRegenerate => 'Crear un código nuevo';

  @override
  String get connectRegenerated =>
      'Tu código nuevo está listo. El anterior ya no funciona.';

  @override
  String get connectCancelInvite => 'Cancelar invitación';

  @override
  String get connectCancelTitle => '¿Cancelar esta invitación?';

  @override
  String get connectCancelBody =>
      'Nadie podrá unirse con este código. Puedes crear uno nuevo cuando quieras.';

  @override
  String get connectCancelKeep => 'Mantenerla';

  @override
  String get connectCancelled => 'Invitación cancelada.';

  @override
  String get connectNoInvite => 'Ahora no tienes ninguna invitación abierta.';

  @override
  String get connectCreate => 'Crear un código de invitación';

  @override
  String get connectViewInvite => 'Ver invitación';

  @override
  String get connectCodeFieldLabel => 'Código de invitación';

  @override
  String connectInvitedYou(String name) {
    return '$name te dejó una pregunta.';
  }

  @override
  String get connectInvitedYouAnonymous => 'Alguien te dejó una pregunta.';

  @override
  String get connectJoinBody =>
      'Respóndela tú también y las dos respuestas se abrirán juntas. Después, cada día les espera una pregunta nueva.';

  @override
  String get connectJoin => 'Unirme';

  @override
  String get connectOtherCode => 'Ingresar otro código';

  @override
  String get joinProblemInvalidTitle => 'Esta invitación ya no es válida.';

  @override
  String get joinProblemInvalidBody => 'Puedes pedir un código nuevo.';

  @override
  String get joinProblemMalformedTitle => 'Eso no es un código de invitación.';

  @override
  String get joinProblemMalformedBody =>
      'Los códigos tienen 8 caracteres y nunca llevan 0, O, 1 ni I. ¿Lo revisas una vez más?';

  @override
  String get joinProblemExpiredTitle => 'Esta invitación caducó.';

  @override
  String get joinAskNewCode => 'Puedes pedirle un código nuevo a tu pareja.';

  @override
  String get joinProblemOwnTitle => 'Esta es tu propia invitación.';

  @override
  String get joinProblemOwnBody =>
      'Envía este código a tu pareja. Quedarán conectados en cuanto se una.';

  @override
  String get joinProblemOwnAction => 'Mostrar mi invitación';

  @override
  String get joinProblemConnectedTitle => 'Ya estás conectado con una pareja.';

  @override
  String get joinProblemConnectedBody =>
      'Para aceptar una invitación nueva, primero termina tu conexión actual en Ajustes.';

  @override
  String get joinProblemUnavailableTitle => 'Este código es de otra pareja.';

  @override
  String get joinProblemRateLimitedTitle => 'Hagamos una pausa breve.';

  @override
  String get joinProblemRateLimitedBody =>
      'Se probaron varios códigos en poco tiempo. Puedes intentarlo de nuevo un poco más tarde.';

  @override
  String get joinProblemOfflineTitle => 'Estás sin conexión.';

  @override
  String get joinProblemOfflineBody =>
      'Inténtalo de nuevo cuando tengas conexión.';

  @override
  String get joinBackToToday => 'Volver a Hoy';

  @override
  String get joinSignedOutTitle => 'Te invitaron.';

  @override
  String get joinSignedOutBody =>
      'Primero inicia sesión. Luego verás quién te invitó y podrás unirte con un toque.';

  @override
  String get joinSignIn => 'Iniciar sesión';

  @override
  String get joinChecking => 'Revisando la invitación';

  @override
  String get connectedTitle => 'Ya están conectados.';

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
      other: 'Juntos desde hace $countString días.',
      one: 'Juntos desde hace 1 día.',
      zero: 'Su historia empieza hoy.',
    );
    return '$_temp0';
  }

  @override
  String get connectedRestoredTitle => 'Su espacio de antes volvió.';

  @override
  String get connectedRestoredBody =>
      'Todo lo que guardaron juntos está donde lo dejaron.';

  @override
  String connectedPairLabel(String you, String partner) {
    return '$you y $partner';
  }

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get placeholderBody => 'Estamos preparando esta página.';

  @override
  String get todayEyebrowToday => 'Hoy';

  @override
  String get answerToneLight => 'Ligera';

  @override
  String get answerToneDeep => 'Profunda';

  @override
  String get answerToneFlirty => 'Coqueta';

  @override
  String get todayAnswer => 'Responder';

  @override
  String get todaySoloAnsweredCopy =>
      'Tu respuesta está guardada. La abrirán juntos cuando tu pareja se una.';

  @override
  String todayPartnerAnsweredCopy(String name) {
    return '$name ya respondió. Cuando llegue la tuya, se abren las dos juntas.';
  }

  @override
  String todayAlmostCopy(String name) {
    return '$name ya respondió. Cuando llegue tu respuesta, se abren las dos juntas.';
  }

  @override
  String get todayReveal => 'Abrir las respuestas';

  @override
  String get todayReact => 'Reaccionar';

  @override
  String get todayReactedCopy =>
      'Eso es todo por hoy. Mañana llega una pregunta nueva.';

  @override
  String get todayInvite => 'Invita a tu pareja';

  @override
  String get todayEmptyTitle => 'La pregunta de hoy está en camino.';

  @override
  String get todayEmptyBody => 'Estará aquí en un momento.';

  @override
  String answerPrivacy(String name) {
    return 'Tu respuesta queda oculta hasta que $name también responda.';
  }

  @override
  String get answerPrivacySolo =>
      'Tu respuesta queda oculta hasta que tu pareja se una y responda.';

  @override
  String get answerTextHint => 'Escribe lo que se te ocurra…';

  @override
  String get answerWhoMe => 'Yo';

  @override
  String get answerEdit => 'Editar';

  @override
  String get answerSaveEdit => 'Guardar';

  @override
  String get answerDiscardTitle => '¿Descartar los cambios?';

  @override
  String get answerDiscardBody =>
      'Lo que editaste no se guardará; tu respuesta anterior se queda como estaba.';

  @override
  String get answerDiscardConfirm => 'Descartar cambios';

  @override
  String answerScale(int value, int steps) {
    return '$value/$steps';
  }

  @override
  String answerScaleWithLabel(int value, int steps, String label) {
    return '$value/$steps · $label';
  }

  @override
  String get revealAddNote => 'Añadir una nota';

  @override
  String get openTitle => 'Preguntas abiertas';

  @override
  String get openSubtitle =>
      'De los últimos 30 días: preguntas que aún no abrieron juntos.';

  @override
  String openStatusPartner(String name) {
    return '$name respondió';
  }

  @override
  String get openStatusMine => 'Tu respuesta está lista';

  @override
  String get openStatusNone => 'Aún sin respuestas';

  @override
  String get openEmptyTitle => 'Todo abierto.';

  @override
  String get openEmptyBody =>
      'Abrieron juntos todas las preguntas de los últimos 30 días.';

  @override
  String get answerNotFoundTitle => 'Esta pregunta no se puede abrir.';

  @override
  String get answerNotFoundBody =>
      'Puede que el enlace sea viejo o tenga un error. La pregunta de hoy te espera.';

  @override
  String get todayViewAnswers => 'Ver las respuestas';

  @override
  String quoted(String text) {
    return '“$text”';
  }

  @override
  String get playSoloTitle => 'Los juegos son para ustedes dos.';

  @override
  String get playSoloMessage =>
      'Cuando tu pareja se una, podrán jugar juntos y ver cuánto se conocen.';

  @override
  String get playSoloAction => 'Invita a tu pareja';

  @override
  String get playStart => 'Jugar';

  @override
  String playRoundSize(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count preguntas',
      one: '1 pregunta',
    );
    return '$_temp0';
  }

  @override
  String get playLockedPremium => 'Atcha+';

  @override
  String playFreeNote(int count) {
    return 'En el plan gratis pueden jugar $count rondas al día.';
  }

  @override
  String get playLoadErrorTitle => 'No se pudieron cargar los juegos.';

  @override
  String get playModeMatch => 'Coincidencia';

  @override
  String get playModeWho => '¿Quién de los dos?';

  @override
  String get gamePackMixed => 'Variado';

  @override
  String get gamePackLockedHint => 'Se abre con Atcha+';

  @override
  String get gameStart => 'Empezar';

  @override
  String get gameFreeLimitAction => 'Ver Atcha+';

  @override
  String get gameInviteAction => 'Invita a tu pareja';

  @override
  String get gameNotFoundTitle => 'Este juego ya no está disponible.';

  @override
  String sessionProgress(int index, int total) {
    return '$index/$total';
  }

  @override
  String sessionProgressSemantics(int index, int total) {
    return 'Pregunta $index de $total';
  }

  @override
  String get sessionNext => 'Siguiente';

  @override
  String get sessionSend => 'Enviar';

  @override
  String get sessionPrivacy =>
      'Tus respuestas quedan ocultas hasta que terminen los dos.';

  @override
  String get sessionWaitingTitle => 'Terminaste tu ronda.';

  @override
  String sessionWaitingBody(String name) {
    return 'Ahora le toca a $name. Cuando también juegue, los resultados se abrirán para los dos.';
  }

  @override
  String sessionPartnerProgress(int done, int total, String name) {
    return '$name · $done/$total';
  }

  @override
  String get sessionBackToPlay => 'Volver a Jugar';

  @override
  String get sessionSending => 'Enviando';

  @override
  String get sessionQueued => 'Se enviará cuando vuelvas a tener conexión';

  @override
  String get sessionPlayAgain => 'Otra ronda';

  @override
  String get sessionNotFoundTitle => 'Esta ronda no se puede abrir.';

  @override
  String get sessionNotFoundBody =>
      'Puede que el enlace sea viejo o tenga un error.';

  @override
  String get sessionLoadErrorTitle => 'No se pudo cargar la ronda.';

  @override
  String get commonBack => 'Atrás';

  @override
  String get commonSave => 'Guardar';

  @override
  String get ideasTitle => 'Ideas para citas';

  @override
  String get ideasLead =>
      'Cosas pequeñas para hacer juntos. Ustedes eligen dónde y cuándo.';

  @override
  String get ideasPlaceAll => 'Todas';

  @override
  String get ideasSavedFilter => 'Guardadas';

  @override
  String get ideasSave => 'Guardar';

  @override
  String get ideasSavedState => 'Guardada';

  @override
  String get ideasEmptyTitle => 'No hay ideas con esta selección.';

  @override
  String get ideasEmptyMessage => 'Quita un filtro para ver más.';

  @override
  String get ideasClearFilters => 'Quitar filtros';

  @override
  String get ideasSavedEmptyTitle => 'Aún no guardaron ninguna idea.';

  @override
  String get ideasSavedEmptyMessage =>
      'Guarden una idea que les guste; la verán los dos aquí y en Nosotros.';

  @override
  String get ideasLoadErrorTitle => 'No se pudieron cargar las ideas.';

  @override
  String get ideasTagEvde => 'En casa';

  @override
  String get ideasTagDisarida => 'Afuera';

  @override
  String get ideasTagUcretsiz => 'Gratis';

  @override
  String get ideasTagDusukButce => 'Poco presupuesto';

  @override
  String get ideasTagOrtaButce => 'Presupuesto medio';

  @override
  String get ideasTagKisa => 'Rápida';

  @override
  String get ideasTagSpontane => 'Espontánea';

  @override
  String get ideasTagRomantik => 'Romántica';

  @override
  String get ideasTagEglenceli => 'Divertida';

  @override
  String get ideasTagYemek => 'Comida';

  @override
  String get ideasTagKultur => 'Cultura';

  @override
  String get ideasTagUzakMesafe => 'A distancia';

  @override
  String get timelineIdeaSavedByMe => 'La guardaste tú';

  @override
  String timelineIdeaSavedByPartner(String name) {
    return 'La guardó $name';
  }

  @override
  String get memoryNewTitle => 'Nuevo recuerdo';

  @override
  String get memoryEditTitle => 'Editar recuerdo';

  @override
  String get memoryFieldTitle => 'Título';

  @override
  String get memoryTitleHint => 'Nuestro primer concierto';

  @override
  String get memoryFieldDate => 'Cuándo';

  @override
  String get memoryDateSheetTitle => '¿Cuándo pasó?';

  @override
  String get memoryFieldCategory => '¿Qué tipo de recuerdo es?';

  @override
  String get memoryCategoryMoment => 'Momento';

  @override
  String get memoryCategoryOther => 'Otro';

  @override
  String get memoryFieldLocation => 'Lugar (opcional)';

  @override
  String get memoryLocationHint => 'Junto al mar';

  @override
  String get memoryLocationNote =>
      'Solo se guarda lo que escribes; no recopilamos tu ubicación.';

  @override
  String get memoryFieldBody => 'La historia (opcional)';

  @override
  String get memoryBodyHint => 'Lo que les quedó de ese día…';

  @override
  String get memoryPhotosTitle => 'Fotos';

  @override
  String memoryPhotosCount(int count, int max) {
    return '$count/$max';
  }

  @override
  String get memoryAddPhoto => 'Añadir foto';

  @override
  String get memoryRemovePhoto => 'Quitar foto';

  @override
  String get memoryPhotoPrivacy =>
      'Las fotos solo las ven ustedes dos. Antes de subirlas, quitamos la ubicación y los datos del dispositivo.';

  @override
  String get memoryPhotoUploading => 'Subiendo';

  @override
  String get memoryPhotoFailed => 'No se pudo subir';

  @override
  String get memoryPhotoRetry => 'Reintentar';

  @override
  String get memoryPhotoUnreadable =>
      'No se pudo abrir esta foto. Prueba con otra.';

  @override
  String get memoryPhotoTooLarge => 'Esta foto es demasiado grande.';

  @override
  String get memoryPhotoPermission =>
      'Atcha HS no tiene acceso a tus fotos. Puedes permitirlo en los Ajustes del teléfono.';

  @override
  String memoryPhotosPartialFail(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Recuerdo guardado; $count fotos no se pudieron subir.',
      one: 'Recuerdo guardado; 1 foto no se pudo subir.',
    );
    return '$_temp0';
  }

  @override
  String get memorySave => 'Guardar';

  @override
  String get memoryDone => 'Listo';

  @override
  String get memorySaved => 'Recuerdo guardado.';

  @override
  String get memoryDiscardTitle => '¿Descartar los cambios?';

  @override
  String get memoryDiscardBody => 'Se perderán los cambios que no guardaste.';

  @override
  String get memoryDiscardConfirm => 'Descartar';

  @override
  String get memoryDeleteTitle => '¿Borrar este recuerdo?';

  @override
  String get memoryDeleteBody =>
      'Se borra para los dos, con sus fotos. No se puede deshacer.';

  @override
  String get memoryDeleteConfirm => 'Borrar recuerdo';

  @override
  String get memoryEditAction => 'Editar';

  @override
  String get memoryDeleteAction => 'Borrar';

  @override
  String get memoryNotFoundTitle => 'Este recuerdo ya no existe.';

  @override
  String get memoryNotFoundBody =>
      'Puede que se haya borrado o que sea de otro espacio.';

  @override
  String get memoryLoadErrorTitle => 'No se pudo cargar el recuerdo.';

  @override
  String memoryPhotoOf(int index) {
    return 'Foto $index';
  }

  @override
  String get datesTitle => 'Fechas importantes';

  @override
  String get datesAdd => 'Añadir una fecha';

  @override
  String get datesEmptyTitle => 'Aún no hay fechas.';

  @override
  String get datesEmptyMessage =>
      'Añadan cumpleaños o su primera cita; cuando se acerquen, verán un aviso tranquilo.';

  @override
  String get datesKindAnniversary => 'Aniversario';

  @override
  String get datesKindBirthday => 'Cumpleaños';

  @override
  String get datesKindCustom => 'Día especial';

  @override
  String get datesEveryYear => 'Cada año';

  @override
  String get datesOnce => 'Una vez';

  @override
  String get datesToday => 'Hoy';

  @override
  String get datesTomorrow => 'Mañana';

  @override
  String datesInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'en $count días',
      one: 'en 1 día',
    );
    return '$_temp0';
  }

  @override
  String datesInWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'en $count semanas',
      one: 'en 1 semana',
    );
    return '$_temp0';
  }

  @override
  String datesInMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'en $count meses',
      one: 'en 1 mes',
    );
    return '$_temp0';
  }

  @override
  String get datesPast => 'Ya pasó';

  @override
  String get datesSheetNew => 'Nueva fecha';

  @override
  String get datesSheetEdit => 'Editar fecha';

  @override
  String get datesFieldTitle => 'Nombre';

  @override
  String get datesTitleHint => 'Nuestra primera cita';

  @override
  String get datesFieldDate => 'Fecha';

  @override
  String get datesRecurring => 'Repetir cada año';

  @override
  String get datesDeleteTitle => '¿Borrar esta fecha?';

  @override
  String get datesDeleteBody => 'Se quita de la lista para los dos.';

  @override
  String get datesDeleteConfirm => 'Borrar fecha';

  @override
  String get datesLoadErrorTitle => 'No se pudieron cargar las fechas.';

  @override
  String get usAddMemory => 'Añadir un recuerdo';

  @override
  String get usDatesLink => 'Fechas importantes';

  @override
  String get datesStoryAnniversary => 'Su aniversario';

  @override
  String datesStorySince(String date) {
    return 'Desde el $date';
  }

  @override
  String get premiumEyebrow => 'Atcha+';

  @override
  String get premiumTitle => 'Más de lo suyo, juntos.';

  @override
  String get premiumLead =>
      'Recuerdos, Charla y el juego de la semana son siempre gratis. Atcha+ abre las tres experiencias de Hoy y todo Explorar para los dos.';

  @override
  String get premiumPlansTitle => 'Elige un plan';

  @override
  String get premiumMonthly => 'Mensual';

  @override
  String get premiumYearly => 'Anual';

  @override
  String get premiumContinue => 'Continuar';

  @override
  String get premiumRestore => 'Restaurar compras';

  @override
  String get premiumTerms =>
      'La suscripción se renueva al final de cada periodo hasta que la canceles. Puedes cancelarla cuando quieras en los ajustes de App Store o Google Play; sigue activa hasta que termine el periodo.';

  @override
  String get premiumStoreUnavailable =>
      'La tienda no responde en este momento. Inténtalo de nuevo en un rato para ver los precios.';

  @override
  String get premiumStoreUnavailableShort => 'Tienda no disponible';

  @override
  String get premiumPending =>
      'La tienda está procesando tu pago. Atcha+ se abrirá solo cuando se confirme.';

  @override
  String get premiumReceiptInUse =>
      'La suscripción de esta cuenta de la tienda pertenece a otra cuenta de Atcha HS.';

  @override
  String get premiumInvalid =>
      'No pudimos verificar la compra. Si se te cobró, contacta con soporte.';

  @override
  String get premiumTryLater =>
      'Ahora mismo no podemos verificar la compra. Si se te cobró, no te preocupes: lo volveremos a intentar automáticamente.';

  @override
  String get premiumUnknownError =>
      'No se pudo completar la compra. No se te cobró nada.';

  @override
  String get premiumNothingToRestore =>
      'No encontramos ninguna suscripción para restaurar.';

  @override
  String get premiumActiveTitle => 'Atcha+ está activo.';

  @override
  String get premiumActiveByMe => 'Activaste Atcha+ para los dos.';

  @override
  String premiumActiveByPartner(String name) {
    return '$name activó Atcha+ para los dos.';
  }

  @override
  String premiumRenews(String date) {
    return 'Se renueva el $date.';
  }

  @override
  String premiumEnds(String date) {
    return 'Renovación desactivada; activo hasta el $date.';
  }

  @override
  String get premiumManage => 'Gestionar suscripción';

  @override
  String get premiumWelcome => 'Atcha+ está activo para los dos.';

  @override
  String get settingsName => 'Tu nombre';

  @override
  String get settingsNameSheet => '¿Cómo te llamamos?';

  @override
  String get settingsStartDate => 'El día en que empezaron';

  @override
  String get settingsStartDateEmpty => 'Sin definir';

  @override
  String get settingsLongDistance => 'A distancia';

  @override
  String get settingsLongDistanceDetail =>
      'Muestra primero preguntas e ideas para parejas a distancia.';

  @override
  String settingsConnectedWith(String name) {
    return 'Conectado con $name';
  }

  @override
  String get settingsUnlink => 'Desvincular';

  @override
  String get settingsUnlinkTitle => 'Estás por desvincularte';

  @override
  String get settingsUnlinkBody =>
      'Su espacio compartido se cierra para los dos de inmediato: respuestas, juegos, recuerdos y fotos dejan de verse. Si ustedes dos vuelven a conectarse en 30 días, todo regresa; después se borra para siempre.';

  @override
  String get settingsUnlinkExportFirst => 'Primero descargar mis datos';

  @override
  String get settingsUnlinkConfirmTitle => '¿Desvincular ahora?';

  @override
  String get settingsUnlinkConfirmBody =>
      'Tu pareja también perderá el acceso al espacio compartido.';

  @override
  String get settingsUnlinkWord => 'desvincular';

  @override
  String get settingsUnlinked => 'Desvinculado.';

  @override
  String get settingsSectionQuestions => 'Preguntas';

  @override
  String get settingsFlirty => 'Preguntas coquetas';

  @override
  String get settingsSectionNotifications => 'Notificaciones';

  @override
  String get settingsPushAllow => 'Permitir notificaciones';

  @override
  String get settingsPushAllowDetail =>
      'Te avisamos cuando tu pareja responde o te escribe. Como mucho, dos recordatorios al día.';

  @override
  String get settingsPushDenied => 'Notificaciones desactivadas';

  @override
  String get settingsPushDeniedDetail =>
      'Puedes activarlas para Atcha HS en los ajustes del teléfono.';

  @override
  String get settingsPushUnavailable =>
      'No se pudieron conectar las notificaciones';

  @override
  String get settingsPushUnavailableDetail =>
      'Revisa tu conexión e inténtalo de nuevo. Tus preferencias de notificación siguen guardadas.';

  @override
  String get settingsNotifReminder => 'Recordatorios diarios';

  @override
  String get settingsPremium => 'Atcha+';

  @override
  String get settingsPremiumOn => 'Activo';

  @override
  String get settingsSectionData => 'Privacidad y datos';

  @override
  String get settingsExport => 'Descargar mis datos';

  @override
  String get settingsExportReady => 'Tus datos están listos.';

  @override
  String get settingsSignOut => 'Cerrar sesión';

  @override
  String get settingsSignOutTitle => '¿Cerrar sesión?';

  @override
  String get settingsSignOutBody =>
      'No se borra nada; todo seguirá aquí cuando vuelvas a entrar.';

  @override
  String get settingsDeleteAccount => 'Eliminar mi cuenta';

  @override
  String get settingsDeleteTitle => '¿Eliminar tu cuenta?';

  @override
  String get settingsDeleteBody =>
      'Tu cuenta y su espacio compartido se eliminan para siempre: respuestas, juegos, recuerdos y fotos. Tu pareja verá que el espacio se cerró. Si tienes una suscripción, cancélala aparte en los ajustes de la tienda. Esto no se puede deshacer.';

  @override
  String get settingsDeleteWord => 'eliminar';

  @override
  String get settingsDeleteConfirm => 'Eliminar mi cuenta para siempre';

  @override
  String get pushPromptTitle => '¿Te avisamos cuando tu pareja responda?';

  @override
  String get pushPromptBody =>
      'Cuando tu pareja responda o te escriba, y cuando la pregunta de hoy esté lista. Como mucho, dos recordatorios al día; cámbialo cuando quieras en Ajustes.';

  @override
  String get pushPromptAllow => 'Activar notificaciones';

  @override
  String get pushPromptLater => 'Ahora no';

  @override
  String get commonSeeAll => 'Ver todo';

  @override
  String get faceQuestion => 'Pregunta de hoy';

  @override
  String get faceWouldYouRather => '¿Qué prefieres?';

  @override
  String get faceCheckIn => '¿Cómo estás?';

  @override
  String get faceTinyChallenge => 'Mini reto';

  @override
  String get faceMemory => 'Un recuerdo';

  @override
  String get faceConversation => 'Conversación';

  @override
  String get faceActionPick => 'Elige';

  @override
  String get faceActionCheckIn => 'Marca dónde estás';

  @override
  String get faceActionChallenge => 'Hecho, déjame contarlo';

  @override
  String get faceActionMemory => 'Cuéntalo';

  @override
  String get faceOr => 'o';

  @override
  String get faceChallengeThen => 'Luego escribe';

  @override
  String get faceConversationHint =>
      'Primero escriban, luego háblenlo en persona.';

  @override
  String todayGreeting(String greeting, String name) {
    return '$greeting, $name';
  }

  @override
  String get todayGreetingMorning => 'Buenos días';

  @override
  String get todayGreetingDay => 'Buenas tardes';

  @override
  String get todayGreetingEvening => 'Buenas tardes';

  @override
  String get todayGreetingNight => 'Buenas noches';

  @override
  String get presenceNeither => 'Los espera a los dos';

  @override
  String presencePartnerAnswered(String name) {
    return '$name respondió, te toca';
  }

  @override
  String presenceYouAnswered(String name) {
    return 'Se abren juntas cuando $name responda';
  }

  @override
  String get presenceAlmost => 'La tuya va en camino; luego se abren juntas';

  @override
  String get presenceBoth => 'Los dos respondieron. Ábranlas juntos.';

  @override
  String get presenceRevealed =>
      'Las respuestas están abiertas. Deja una reacción.';

  @override
  String get presenceSolo => 'La abrirán juntos cuando tu pareja se una';

  @override
  String get presenceSoloSealed =>
      'Sellada; la abrirán juntos cuando tu pareja se una';

  @override
  String get sealedYours => 'Tu respuesta está sellada';

  @override
  String sealedTheirs(String name) {
    return '$name selló su respuesta';
  }

  @override
  String get voicesSame => 'Eligieron lo mismo';

  @override
  String get voicesDiffer => 'Eligieron distinto';

  @override
  String get revealSave => 'Guardar';

  @override
  String get revealSaved => 'Guardado';

  @override
  String get roundOr => 'o';

  @override
  String roundPartnerNotStarted(String name) {
    return '$name aún no empezó';
  }

  @override
  String roundPartnerProgress(int done, int total, String name) {
    return '$name · $done/$total';
  }

  @override
  String roundPartnerDone(String name) {
    return '$name terminó y te espera';
  }

  @override
  String get roundStepYou => 'Tu respuesta';

  @override
  String get roundTotHint => 'Toca o desliza; al elegir pasa a la siguiente';

  @override
  String get roundWhoHint => 'Elige a uno de los dos';

  @override
  String get roundFlagAsk => '¿Qué es para ti?';

  @override
  String roundScenarioEyebrow(int index) {
    return 'Escenario $index';
  }

  @override
  String get roundScenarioYou => '¿Qué harías tú?';

  @override
  String roundSealedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count respuestas selladas',
      one: '1 respuesta sellada',
    );
    return '$_temp0';
  }

  @override
  String get roundSealedNote => 'Se abren cuando terminen los dos.';

  @override
  String get deckOpen => 'Abrir la carta';

  @override
  String get deckNext => 'Siguiente carta';

  @override
  String get deckToSummary => '¿Qué descubrimos?';

  @override
  String get scalePickHint => 'Elige el punto más cercano a ti';

  @override
  String get scaleMiddle => 'Justo en el medio';

  @override
  String get answerSeal => 'Sellar y enviar';

  @override
  String get lockedYourCopy => 'Tu respuesta';

  @override
  String get readyMoment => 'Los dos sobres están listos.';

  @override
  String get readyLead =>
      'Los dos respondieron. Ábranlas juntos; si están lado a lado, al mismo tiempo.';

  @override
  String get askTitle => 'Haz tu propia pregunta';

  @override
  String get introHowTitle => 'Cómo se juega';

  @override
  String introWithPartner(String name) {
    return 'Junto con $name';
  }

  @override
  String get introSecret =>
      'Tu elección queda oculta; luego le toca a tu pareja.';

  @override
  String get introTot1 => 'Ronda rápida: toca o desliza y pasa a la siguiente.';

  @override
  String get introWho2 => '¿Señalarán a la misma persona?';

  @override
  String get introFlags2 => '¿Roja o verde? Planta tu bandera.';

  @override
  String get gamePackMixedShort => 'Un poco de todo';

  @override
  String get introStepYouAnswer => 'Tú respondes';

  @override
  String get introStepYouPick => 'Tú eliges';

  @override
  String introStepThenPartner(String name) {
    return 'Luego $name';
  }

  @override
  String get introStepReveal => 'Abran juntos';

  @override
  String get askLead =>
      'Escribe lo que tienes curiosidad por saber. Abran las respuestas cuando los dos hayan respondido.';

  @override
  String get askText => 'Respuesta escrita';

  @override
  String get askChoice => 'Opciones';

  @override
  String get askBinary => 'Una de dos';

  @override
  String askOption(int number) {
    return 'Opción $number';
  }

  @override
  String get askAddOption => 'Añadir opción';

  @override
  String get askRemoveOption => 'Quitar la última opción';

  @override
  String get askSend => 'Enviar pregunta';

  @override
  String get askRecent => 'Sus preguntas';

  @override
  String get askEmpty => 'Que la primera pregunta sea tuya.';

  @override
  String get askInvalid =>
      'Revisa tu pregunta y las opciones. Cada opción debe ser distinta.';

  @override
  String get askPartnerRequired =>
      'Conéctate primero con tu pareja para compartir esta pregunta.';

  @override
  String get askPremium => 'Hacer sus propias preguntas viene con Atcha+.';

  @override
  String get askExplorePremium => 'Ver Atcha+';

  @override
  String get askYourTurn => 'Te toca';

  @override
  String get askWaiting => 'Esperando la respuesta de tu pareja';

  @override
  String get askRevealed => 'Abierta juntos';

  @override
  String get savedTitle => 'Guardadas';

  @override
  String get savedLead => 'Las respuestas que quieren conservar juntos.';

  @override
  String get savedEmptyTitle => 'Un lugar para sus favoritas.';

  @override
  String get savedEmptyBody =>
      'Toca el marcador en una respuesta abierta. Las respuestas de los dos se quedan juntas aquí.';

  @override
  String get savedMore => 'Mostrar más';

  @override
  String get todayTogetherTitle => 'Un poco más de nosotros';

  @override
  String get playHubGuidesTitle => 'Recorridos';

  @override
  String get playHubGuidesSubtitle => 'Sin prisa, paso a paso, juntos';

  @override
  String get playHubIdeasSubtitle => 'Cositas para hacer juntos';

  @override
  String playHubIdeasMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count ideas',
      one: '+1 idea',
    );
    return '$_temp0';
  }

  @override
  String get playHubAskTitle => 'Haz tu propia pregunta';

  @override
  String get playHubAskBody =>
      'Escribe la pregunta que tienes en mente. Se abre cuando los dos hayan respondido.';

  @override
  String get playHubSoloEyebrow => 'Primero, invita';

  @override
  String get guideCategoryConversation => 'Conversación';

  @override
  String get guideCategoryAppreciation => 'Gratitud';

  @override
  String get guideCategoryCommunication => 'Comunicación';

  @override
  String get guideCategoryTrust => 'Confianza';

  @override
  String get guideCategoryRepair => 'Reconciliación';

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
      other: '$count pasos',
      one: '1 paso',
    );
    return '$_temp0';
  }

  @override
  String get guideCompletedBadge => 'Completado';

  @override
  String get guideInProgressBadge => 'En curso';

  @override
  String get guidesTitle => 'Recorridos';

  @override
  String get guidesLead =>
      'Conversaciones breves y pequeños rituales para hacer juntos, sin prisa. Cada uno dura de 5 a 15 minutos.';

  @override
  String get guidesFeaturedEyebrow => 'Para esta noche';

  @override
  String get guidesContinueEyebrow => 'Donde lo dejaron';

  @override
  String get guidesLoadErrorTitle => 'No se pudieron cargar los recorridos.';

  @override
  String get guidesEmptyTitle => 'Aún no hay recorridos.';

  @override
  String get guidesEmptyMessage =>
      'Los nuevos recorridos aparecerán aquí a medida que se añadan.';

  @override
  String get guideStepsTitle => 'Pasos';

  @override
  String get guideStepRead => 'Léanlo juntos';

  @override
  String get guideStepTogether => 'Háganlo juntos';

  @override
  String get guideStepAnswer => 'Respondan los dos';

  @override
  String get guideStepAnswerHint =>
      'Las respuestas se abren cuando los dos hayan escrito.';

  @override
  String get guideStart => 'Empezar el recorrido';

  @override
  String get guideContinue => 'Continuar';

  @override
  String get guideUnlock => 'Abrir con Atcha+';

  @override
  String get guideLockedNote =>
      'Los recorridos se abren con Atcha+: desde dar las gracias hasta después de una discusión, todos.';

  @override
  String get guideToneTitle =>
      'Las preguntas coquetas están desactivadas ahora.';

  @override
  String get guideToneMessage =>
      'Este recorrido está oculto porque uno de los dos lo desactivó en Ajustes. Si los dos lo tienen activado, vuelve a aparecer.';

  @override
  String get guideToneAction => 'Ir a Ajustes';

  @override
  String get guideNotFoundTitle => 'Este recorrido ya no está.';

  @override
  String get guideLoadErrorTitle => 'No se pudo cargar el recorrido.';

  @override
  String get guideBackToGuides => 'Volver a los recorridos';

  @override
  String guideSessionProgress(int index, int total) {
    return '$index/$total';
  }

  @override
  String guideSessionProgressSemantics(int index, int total) {
    return 'Paso $index de $total';
  }

  @override
  String get guideReadEyebrow => 'Lean';

  @override
  String get guideTogetherEyebrow => 'Juntos';

  @override
  String get guideAnswerEyebrow => 'Solo tu respuesta';

  @override
  String get guideNext => 'Siguiente';

  @override
  String get guideFinish => 'Terminar';

  @override
  String get guideTimerStart => 'Iniciar el temporizador';

  @override
  String get guideTimerPause => 'Pausar';

  @override
  String get guideTimerResume => 'Seguir';

  @override
  String get guideTimerDone => 'Se acabó el tiempo';

  @override
  String guideTimerSemantics(String time) {
    return 'Tiempo restante $time';
  }

  @override
  String get guideSealedTitle => 'Tu respuesta está sellada.';

  @override
  String guideSealedBody(String name) {
    return 'Cuando $name responda, la verán los dos. Mientras tanto, puedes seguir.';
  }

  @override
  String get guideReadyTitle => 'Los dos respondieron.';

  @override
  String get guideReadyBody =>
      'Abran las respuestas juntos cuando estén listos.';

  @override
  String get guideReveal => 'Abrir las respuestas';

  @override
  String get guideSave => 'Guardar';

  @override
  String get guideSaved => 'Guardado';

  @override
  String get guideDoneTitle => 'Lo terminaron juntos.';

  @override
  String guideDoneBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count respuestas abiertas juntos. Lo que guardaron los espera en Nosotros.',
      one: '1 respuesta abierta juntos. Lo que guardaron los espera en Nosotros.',
    );
    return '$_temp0';
  }

  @override
  String get guideWaitingTitle => 'Tu parte está lista.';

  @override
  String guideWaitingBody(String name) {
    return 'Cuando $name termine, las respuestas se abren para los dos.';
  }

  @override
  String guidePartnerProgress(String name, int done, int total) {
    return '$name · $done/$total';
  }

  @override
  String get guideBackToPlay => 'Volver a Jugar';

  @override
  String get guideAnswersTitle => 'Sus respuestas';

  @override
  String get themesTitle => 'Temas';

  @override
  String get themesLead =>
      'Elijan un tema y mírenlo más de cerca con juegos y recorridos.';

  @override
  String get themesLoadErrorTitle => 'No se pudieron cargar los temas.';

  @override
  String get themePlayAsTitle => 'Jueguen este tema así';

  @override
  String get themeFullRound => 'Ronda completa';

  @override
  String get themeShortRound => 'Ronda corta';

  @override
  String get themeGuidesTitle => 'Recorridos de este tema';

  @override
  String get themeLockedTitle => 'Este tema está en Atcha+.';

  @override
  String get themeLockedBody =>
      'Con Atcha+, todos los temas, juegos y recorridos se abren para los dos.';

  @override
  String get themeNotFoundTitle => 'Este tema ya no está.';

  @override
  String get gameLimitTitle => 'Eso es todo por hoy.';

  @override
  String get ideasFeaturedEyebrow => 'Para esta semana';

  @override
  String get ideasShortShelf => 'Cortas y lindas';

  @override
  String get ideasShortShelfSubtitle => 'Menos de una hora';

  @override
  String get ideasSavedShelf => 'Sus ideas guardadas';

  @override
  String get ideasAllTitle => 'Todas las ideas';

  @override
  String ideasResultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ideas',
      one: '1 idea',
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
  String get ideasBudgetFree => 'Gratis';

  @override
  String get ideasBudgetLow => 'Poco presupuesto';

  @override
  String get ideasBudgetMid => 'Presupuesto medio';

  @override
  String ideasLockedTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ideas más con Atcha+',
      one: 'Una idea más con Atcha+',
    );
    return '$_temp0';
  }

  @override
  String get ideasLockedBody =>
      'Desde escapadas de fin de semana hasta sorpresas en casa.';

  @override
  String ideasSaveSemantics(String title) {
    return 'Guardar: $title';
  }

  @override
  String ideasUnsaveSemantics(String title) {
    return 'Guardada: $title. Toca para quitarla.';
  }

  @override
  String get ideasFiltersLabel => 'Filtros';

  @override
  String askFor(String name) {
    return 'Para $name';
  }

  @override
  String get askFormatLabel => '¿Cómo van a responder?';

  @override
  String get askLockedSample =>
      'Cuando te imaginas que envejecemos juntos, ¿qué es lo primero que se te viene a la mente?';

  @override
  String get askAskedByYou => 'Tú preguntaste';

  @override
  String askAskedByPartner(String name) {
    return 'Preguntó $name';
  }

  @override
  String get askSoloLead =>
      'Cuando tu pareja se una, las preguntas irán y vendrán entre ustedes dos.';

  @override
  String get memoriesTitle => 'Su historial';

  @override
  String memoriesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recuerdos',
      one: '1 recuerdo',
    );
    return '$_temp0';
  }

  @override
  String memoriesPhotoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fotos',
      one: '1 foto',
    );
    return '$_temp0';
  }

  @override
  String get memoriesOnlyYou => 'Solo ustedes dos pueden verlos';

  @override
  String get memoriesAdd => 'Añadir un recuerdo';

  @override
  String get memoriesEmptyTitle => 'Guarden juntos su primer recuerdo.';

  @override
  String get memoriesEmptyBody =>
      'Una foto, unas líneas, un día pequeño. Todo lo que guarden aquí lo ven solo ustedes dos.';

  @override
  String get memoriesEmptyAction => 'Añadir el primer recuerdo';

  @override
  String get memoriesLoadErrorTitle => 'No se pudieron cargar sus recuerdos.';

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
  String get memoryOpenPhotos => 'Ver las fotos en pantalla completa';

  @override
  String usSinceDate(String date) {
    return 'Desde el $date';
  }

  @override
  String get usUpcomingTitle => 'Próximamente';

  @override
  String get usDatesEmptyTitle => 'Días que vale la pena recordar';

  @override
  String get usDatesEmptyBody =>
      'Añadan cumpleaños, su aniversario y los días que son suyos. Aparecerán aquí cuando se acerquen.';

  @override
  String get usDatesEmptyAction => 'Añadir una fecha';

  @override
  String get usDateAdd => 'Nueva fecha';

  @override
  String usCountdownDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'días',
      one: 'día',
    );
    return '$_temp0';
  }

  @override
  String usCountdownMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'meses',
      one: 'mes',
    );
    return '$_temp0';
  }

  @override
  String usCountdownSemantics(String title, String date, String distance) {
    return '$title, $date, $distance';
  }

  @override
  String get usMemoriesEmptyTitle => 'Aquí vivirá su primer recuerdo';

  @override
  String get usMemoriesEmptyBody =>
      'Una foto, un lugar, una frase. Lo que guarden lo ven solo ustedes dos.';

  @override
  String usInsightsAnsweredLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'preguntas respondidas juntos',
      one: 'pregunta respondida juntos',
    );
    return '$_temp0';
  }

  @override
  String get usInsightsEarly =>
      'Respondan juntos algunas preguntas más y aquí aparecerán notas sobre ustedes dos.';

  @override
  String get timelineGuide => 'Recorrido';

  @override
  String get timelineAsk => 'Su propia pregunta';

  @override
  String insightsMonthDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Este mes respondieron los dos $count días.',
      one: 'Este mes respondieron los dos 1 día.',
      zero: 'La primera respuesta compartida del mes los espera.',
    );
    return '$_temp0';
  }

  @override
  String insightsThemesThisMonth(String pack) {
    return 'Este mes hablaron sobre todo de $pack.';
  }

  @override
  String insightsLearnedSentence(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Aprendieron $count cosas nuevas el uno del otro.',
      one: 'Aprendieron 1 cosa nueva el uno del otro.',
    );
    return '$_temp0';
  }

  @override
  String get savedUnsave => 'Quitar de guardadas';

  @override
  String get savedRemoved => 'Quitada de guardadas.';

  @override
  String get savedUndo => 'Deshacer';

  @override
  String savedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count respuestas',
      one: '1 respuesta',
    );
    return '$_temp0';
  }

  @override
  String get savedOpen => 'Abrir las respuestas';

  @override
  String get datesAnniversaryHint => 'La fecha de inicio está en Ajustes';

  @override
  String datesDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'días',
      one: 'día',
    );
    return '$_temp0';
  }

  @override
  String get datesFieldKind => '¿Qué tipo de día es?';

  @override
  String get datesLater => 'Más adelante';

  @override
  String get datesNextUp => 'Lo próximo';

  @override
  String get datesPastSection => 'Pasadas';

  @override
  String get datesRecurringHint =>
      'Si está desactivado, se recuerda una sola vez.';

  @override
  String get datesThisMonth => 'Este mes';

  @override
  String get datesTodayCheer => 'Hoy es su día.';

  @override
  String datesYearCount(int count) {
    return 'Año $count';
  }

  @override
  String welcomePage(int page, int total) {
    return 'Historia $page de $total';
  }

  @override
  String get lockedWaitEyebrow => 'Mientras esperas';

  @override
  String get lockedWaitPlayTitle => 'Un juego juntos';

  @override
  String get lockedWaitPlayBody =>
      'Empieza una ronda corta; tu pareja juega cuando le toque.';

  @override
  String get lockedWaitMemoryTitle => 'Añade un recuerdo';

  @override
  String get lockedWaitMemoryBody =>
      'Que una foto de hoy se quede en su historia.';

  @override
  String get premiumForBoth => 'Una sola suscripción, para los dos.';

  @override
  String premiumForBothDetail(String name) {
    return 'No hay que pagar nada extra por $name.';
  }

  @override
  String get premiumForBothSolo =>
      'Cuando tu pareja se una, también se abrirá para ella.';

  @override
  String get premiumFeaturesTitle => 'Con Atcha+';

  @override
  String get premiumFeatIdeas => 'Todas las ideas para citas';

  @override
  String get premiumFeatIdeasDetail => 'En casa, afuera o a distancia';

  @override
  String get premiumMonthlyDetail => 'Se renueva cada mes';

  @override
  String get premiumYearlyDetail => 'Se renueva una vez al año';

  @override
  String get premiumPendingTitle => 'Esperando aprobación';

  @override
  String get premiumErrorTitle => 'La compra no se completó';

  @override
  String get premiumRestoreTitle => 'No encontramos ninguna suscripción';

  @override
  String get premiumSuccessEyebrow => 'Bienvenidos';

  @override
  String get premiumActiveUnlocked => 'Abierto para los dos';

  @override
  String premiumActiveManagedBy(String name) {
    return '$name gestiona la suscripción.';
  }

  @override
  String get settingsHeaderEdit => 'Editar tu perfil';

  @override
  String settingsCoupleNames(String you, String partner) {
    return '$you & $partner';
  }

  @override
  String get settingsSectionRelationship => 'Su relación';

  @override
  String get settingsSectionAccount => 'Cuenta';

  @override
  String get settingsNotifSummaryAsk => 'Aún sin permiso';

  @override
  String get settingsFlirtyExplain =>
      'Tu elección es privada. Si uno de los dos la desactiva, las preguntas coquetas se detienen para ambos.';

  @override
  String get settingsFlirtyYou => 'Tú';

  @override
  String get settingsFlirtyStateOn => 'Activadas';

  @override
  String get settingsFlirtyStateOff => 'Desactivadas';

  @override
  String get settingsFlirtyStateHidden => 'Privado';

  @override
  String get settingsLicenses => 'Licencias y créditos';

  @override
  String get settingsLicensesDetail =>
      'Tipografías, ilustraciones y código abierto';

  @override
  String get settingsPremiumTeaser =>
      'Las tres de Hoy, todos los juegos y recorridos';

  @override
  String get settingsPremiumActiveDetail => 'Abierto para los dos';

  @override
  String get profileTitle => 'Tu perfil';

  @override
  String get profileAddPhoto => 'Añadir una foto';

  @override
  String get profileChangePhoto => 'Cambiar foto';

  @override
  String get profileRemovePhoto => 'Quitar foto';

  @override
  String profilePhotoPrivacy(String name) {
    return 'Solo $name puede ver tu foto.';
  }

  @override
  String get profilePhotoPrivacySolo => 'Solo tu pareja verá tu foto.';

  @override
  String get profilePhotoClean =>
      'Antes de subirla, quitamos de la foto la ubicación y otros datos ocultos.';

  @override
  String get profileUploading => 'Subiendo foto…';

  @override
  String get profilePhotoUpdated => 'Tu foto se actualizó.';

  @override
  String get profilePhotoRemoved => 'Tu foto se quitó.';

  @override
  String get profilePhotoDenied =>
      'Atcha HS no tiene acceso a tus fotos. Puedes permitirlo en los ajustes del teléfono.';

  @override
  String get profilePhotoUnreadable =>
      'No se pudo abrir esta foto. Prueba con otra.';

  @override
  String get profilePhotoTooLarge =>
      'Esta foto es demasiado grande. Prueba con una más pequeña.';

  @override
  String get profileRemoveTitle => '¿Quitar tu foto?';

  @override
  String get profileRemoveBody => 'En su lugar se verá tu inicial.';

  @override
  String get profileRemoveConfirm => 'Quitar';

  @override
  String get profilePhotoLabel => 'Tu foto de perfil';

  @override
  String get profileEditPhotoLabel => 'Editar tu foto';

  @override
  String get profileSectionAbout => 'Sobre ti';

  @override
  String get notifLead =>
      'Solo lo que importa a ustedes dos. Todo lo demás se queda en silencio.';

  @override
  String get notifGrantedTitle => 'Activadas en este teléfono';

  @override
  String get notifGrantedDetail => 'Elige abajo cuáles quieres recibir.';

  @override
  String get notifDeniedNote =>
      'Estas opciones esperan hasta que permitas las notificaciones en el teléfono.';

  @override
  String get pushPromptEyebrow => 'Respuestas reveladas';

  @override
  String get connectedNextEyebrow => 'Lo que les espera ahora';

  @override
  String get connectedNextDaily => 'La pregunta de hoy los espera a los dos';

  @override
  String get connectedNextPlay => 'Ya pueden jugar juntos';

  @override
  String get connectedNextUs =>
      'Sus recuerdos y fechas se irán juntando en Nosotros';

  @override
  String get settingsSectionAppearance => 'Apariencia';

  @override
  String get settingsThemeRed => 'Burdeos';

  @override
  String get settingsThemeRedDetail => 'Vino de noche, rosa y marfil';

  @override
  String get settingsThemeYellow => 'Sol';

  @override
  String get settingsThemeYellowDetail => 'Miel, durazno y crema';

  @override
  String get settingsThemeNote => 'Cambia solo en este dispositivo.';

  @override
  String get legalPrivacy => 'Política de privacidad';

  @override
  String get legalTerms => 'Condiciones de uso';

  @override
  String get connectedSharedSpace => 'Ahora comparten un mismo espacio.';

  @override
  String get authServerFailed =>
      'No pudimos enviar el código ahora. Inténtalo de nuevo en unos minutos.';

  @override
  String get gameStartMixed => 'Empezar variado';

  @override
  String gameStartWithTheme(String theme) {
    return 'Empezar · $theme';
  }

  @override
  String get gameThemeOptional => 'Tema';

  @override
  String get premiumPrivateBeta => 'Acceso a beta privada';

  @override
  String get navExplore => 'Explorar';

  @override
  String get navDiscuss => 'Hablar';

  @override
  String get navTimeline => 'Historial';

  @override
  String reactionChipSemantics(String emoji, int count, String who) {
    return '$emoji, $count: $who';
  }

  @override
  String get reactionAdd => 'Añadir una reacción';

  @override
  String get reactionPickerTitle => 'Elige una reacción';

  @override
  String get reactionTypeHint => 'Escribe cualquier otro emoji';

  @override
  String get reactionGroupLove => 'Amor';

  @override
  String get reactionGroupLaugh => 'Risas';

  @override
  String get reactionGroupFeel => 'Sentimientos';

  @override
  String get reactionGroupThink => 'Pensativo';

  @override
  String get reactionGroupHands => 'Manos';

  @override
  String get reactionGroupParty => 'Celebrar';

  @override
  String get reactionGroupThings => 'Cositas';

  @override
  String get discussNotFoundTitle => 'Esta conversación ya no está aquí';

  @override
  String get discussNotFoundBody =>
      'Puede que se haya quitado o que ya no esté en su espacio compartido.';

  @override
  String get discussAnswerFirst =>
      'Primero responde. Después verás las dos respuestas y su conversación aquí.';

  @override
  String get discussAnswerAction => 'Responder';

  @override
  String get discussKindDaily => 'Pregunta del día';

  @override
  String get discussKindCustom => 'Su pregunta';

  @override
  String get discussKindGuide => 'Recorrido';

  @override
  String get discussKindQuiz => 'Quiz';

  @override
  String get discussKindGame => 'Juego';

  @override
  String discussPartnerPending(String name) {
    return '$name aún no respondió';
  }

  @override
  String get discussPartnerPendingShort => 'esperando';

  @override
  String get discussSame => 'Eligieron lo mismo';

  @override
  String get discussDifferent => 'Eligieron distinto';

  @override
  String get discussThreadEmpty =>
      'Nadie escribió todavía. Di tú la primera palabra.';

  @override
  String get discussToday => 'Hoy';

  @override
  String get discussYesterday => 'Ayer';

  @override
  String get discussThreadLabel => 'Conversación';

  @override
  String get discussRetry => 'Volver a enviar';

  @override
  String get discussFailedRetry => 'No enviado · Reintentar';

  @override
  String get discussSending => 'Enviando…';

  @override
  String get discussSend => 'Enviar';

  @override
  String get discussSaved => 'Guardadas';

  @override
  String get discussSubtitle =>
      'Lo que respondieron juntos y lo que hablaron sobre eso.';

  @override
  String get discussFilterAll => 'Todo';

  @override
  String get discussFilterQuestions => 'Preguntas';

  @override
  String get discussFilterQuizzes => 'Quizzes';

  @override
  String get discussFilterGames => 'Juegos';

  @override
  String get discussEmptyTitle => 'Aquí todavía no hay nada';

  @override
  String get discussEmptyBody =>
      'Respondan la pregunta de hoy y aparecerá aquí, lista para hablarla.';

  @override
  String get discussEmptyFilteredBody => 'Aún no hay nada de este tipo.';

  @override
  String discussMessageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mensajes',
      one: '1 mensaje',
    );
    return '$_temp0';
  }

  @override
  String get todayQuizLabel => 'Quiz de hoy';

  @override
  String get todayGameLabel => 'Juego de hoy';

  @override
  String todayRoundWaiting(String name) {
    return 'Esperando a $name';
  }

  @override
  String get todayRoundDone => 'Resultados abiertos';

  @override
  String get todayRoundNeedsPartner =>
      'Cuando tu pareja se una, cada día los esperará aquí un quiz y un juego.';

  @override
  String get todayRoundNone => 'Hoy no se pudo preparar. Hay más en Explorar.';

  @override
  String get introSideBySide =>
      'Cada uno responde por sí mismo; al final, véanlas lado a lado.';

  @override
  String get exploreQuizzesTitle => 'Quizzes';

  @override
  String get exploreQuizzesSubtitle =>
      'Cinco preguntas cada uno. Al final, vean sus respuestas lado a lado.';

  @override
  String get exploreGamesTitle => 'Juegos';

  @override
  String get exploreGamesSubtitle =>
      'Cinco elecciones rápidas. ¿Estarán del mismo lado?';

  @override
  String get bizPremiumTitle => 'Atcha+';

  @override
  String get bizPremiumActive => 'Activo para los dos.';

  @override
  String get bizPremiumUpsell => 'Las tres de Hoy, todo Explorar.';

  @override
  String get todayQuestionLabel => 'Pregunta del día';

  @override
  String get roundPrevious => 'Anterior';

  @override
  String get roundSkip => 'Saltar';

  @override
  String get roundFinish => 'Terminar';

  @override
  String get roundSkippedTitle => 'Hay preguntas sin responder';

  @override
  String roundSkippedBody(int count) {
    return 'Dejaste $count preguntas sin responder. ¿Terminamos igual?';
  }

  @override
  String get roundReturn => 'Volver';

  @override
  String get memoryConversation => 'Hablen sobre este recuerdo';

  @override
  String get settingsNotifMessages => 'Mensajes';

  @override
  String get settingsNotifMemories => 'Recuerdos';

  @override
  String get settingsNotifReactions => 'Reacciones';

  @override
  String get discussOlderMessages => 'Mensajes anteriores';

  @override
  String get memoriesOlder => 'Recuerdos anteriores';

  @override
  String get messageComposerHint => 'Escribe un mensaje…';

  @override
  String todayQuizInvitation(String topic) {
    return '$topic · Pequeños descubrimientos';
  }

  @override
  String todayGameInvitation(String topic) {
    return '$topic · Sigue tu corazón';
  }

  @override
  String get settingsNotifReminderHour => 'Hora del recordatorio';

  @override
  String settingsNotifReminderAt(String hour) {
    return '$hour:00';
  }

  @override
  String get waitingRoomTitle => 'Tu parte está lista';

  @override
  String waitingRoomBody(String name) {
    return 'Cuando $name se una, sus respuestas se abrirán juntas. Mientras tanto:';
  }

  @override
  String get waitingRoomBodyAnonymous =>
      'Cuando tu pareja se una, sus respuestas se abrirán juntas. Mientras tanto:';

  @override
  String get waitingRoomAnswerFirst =>
      'Deja primero tu respuesta a la pregunta de hoy; se abrirá junto con la de tu pareja cuando se una.';

  @override
  String get waitingRoomShare => 'Comparte tu invitación';

  @override
  String get waitingRoomIdea => 'Guarda una idea para una cita';

  @override
  String get waitingRoomDate =>
      'Añade la fecha en que empezaron o un día especial';

  @override
  String get dailySkip => 'Saltar esta pregunta';

  @override
  String get dailySkipTitle => '¿Saltamos esta?';

  @override
  String get dailySkipBody =>
      'Otra pregunta ocupa su lugar para los dos. Pueden saltar una pregunta al día.';

  @override
  String get dailySkipAnother => 'Mostrar otra pregunta';

  @override
  String get dailySkipNotForUs => 'No va con nosotros';

  @override
  String get dailySkipNotForUsDetail =>
      'No volverá a aparecerles, y nuestro equipo de contenido lo verá.';

  @override
  String get failureAlreadyAnswered =>
      'Alguien ya respondió esta pregunta, así que no se puede saltar.';

  @override
  String get failureSkipLimit =>
      'Hoy ya saltaron una pregunta. Mañana llega una nueva.';

  @override
  String get failureNotToday =>
      'Esta ya no es la pregunta de hoy. Actualiza la página.';

  @override
  String get failureQuestionChanged =>
      'La pregunta de hoy acaba de cambiar. Vuelve para ver la nueva.';

  @override
  String get whyTitle => '¿Por qué esta pregunta?';

  @override
  String whyConstructBody(String construct) {
    String _temp0 = intl.Intl.selectLogic(construct, {
      'curiosity': 'Una pregunta pequeña y curiosa para volver a conocerse.',
      'self_disclosure': 'Compartir un pedacito de ti; cuando va en ambos sentidos, puede acercarlos.',
      'responsiveness': 'Lo importante no es tanto la respuesta como la forma en que se recibe: sentirse escuchado y comprendido.',
      'capitalization':
          'Celebrar juntos algo bueno hace más visibles los buenos momentos.',
      'appreciation':
          'Poner en palabras los pequeños gestos amables que notas.',
      'self_expansion': 'Imaginar o probar juntos cosas nuevas y emocionantes.',
      'repair': 'Hablar de cómo vuelven a encontrarse después de una tensión.',
      'shared_meaning': 'Hablar de sus sueños, sus rituales y lo que los hace ser “nosotros”.',
      'family_boundaries':
          'Hablar del “nosotros” que construyen entre dos familias.',
      'play': 'Reír y divertirse juntos también es parte de una relación.',
      'sexual_communication':
          'Poder hablar de intimidad con tranquilidad y respeto.',
      'other': 'Una pregunta pequeña y curiosa para volver a conocerse.',
    });
    return '$_temp0';
  }

  @override
  String get whyNoEvidence =>
      'No vinculamos esta pregunta con una investigación; está aquí para conversar y pasarla bien.';

  @override
  String revealBridge(String followup) {
    String _temp0 = intl.Intl.selectLogic(followup, {
      'capitalize': 'Celebren la buena noticia: ¿qué fue lo mejor?',
      'validate': 'Antes de resolver nada: di en una frase lo que entendiste.',
      'curiosity': '¿Te da curiosidad por qué eligió eso?',
      'action': '¿Quieren convertir esto en un pequeño paso esta semana?',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get microUnderstood => 'Te entiendo';

  @override
  String get microDidntKnow => 'No lo sabía';

  @override
  String get microCurious => 'Cuéntame más';

  @override
  String get microFeelsGood => 'Me hizo bien';

  @override
  String get microSent => 'Enviado a su conversación';

  @override
  String get settingsSafety => 'Ayuda y seguridad';

  @override
  String get safetyLead =>
      'Atcha HS no es terapia ni asesoramiento. Las preguntas sirven para empezar conversaciones; no puntúan ni diagnostican su relación.';

  @override
  String get safetyProfessional =>
      'Para lo que te resulta difícil, hablar con un psicólogo o una terapeuta de pareja puede ser un buen paso.';

  @override
  String get premiumFreeTitle => 'Siempre gratis';

  @override
  String get premiumFreeList =>
      'Una experiencia de Hoy cada día · El juego de la semana · Charla y todas sus conversaciones · Recuerdos y fotos · Tal día como hoy · Días importantes y sus planes · Nuestro año y la Cápsula del tiempo · Personalización, seguridad y ajustes de cuenta · Exportar tus datos';

  @override
  String premiumYearlyRenewal(String price, String date) {
    return '$price en total, una vez al año. Si empiezas hoy, se renueva el $date; con prueba gratuita, el primer pago llega al terminar la prueba.';
  }

  @override
  String premiumMonthlyRenewal(String price, String date) {
    return '$price, una vez al mes. Si empiezas hoy, se renueva el $date.';
  }

  @override
  String get ideasNoneTitle => 'Ahora no hay ideas para mostrar.';

  @override
  String get ideasNoneMessage =>
      'Las ideas estarán aquí pronto. Vuelve a mirar en un rato.';

  @override
  String get ideasShelfError => 'No se pudieron cargar las ideas para citas.';

  @override
  String get ideasShelfEmpty => 'Ahora no hay ideas para citas.';

  @override
  String get planMake => 'Hacer un plan';

  @override
  String get planOpen => 'Abrir su plan';

  @override
  String get planEditTitle => 'Su plan';

  @override
  String get planEditLead =>
      'Todo es opcional. Añadan lo que sepan; el resto puede esperar.';

  @override
  String get planVenueLabel => 'Lugar';

  @override
  String get planVenueHint => 'Añade un lugar: un café, un parque, en casa…';

  @override
  String get planWhenLabel => '¿Cuándo?';

  @override
  String get planWhenDate => 'Elegir un día';

  @override
  String get planWhenThisWeek => 'Esta semana';

  @override
  String get planWhenThisWeekend => 'Este fin de semana';

  @override
  String get planWhenNextWeek => 'La próxima semana';

  @override
  String get planDatePickerTitle => '¿Qué día?';

  @override
  String get planPhotoLabel => 'Foto';

  @override
  String get planPhotoAdd => 'Añadir una foto';

  @override
  String get planPhotoReplace => 'Cambiar';

  @override
  String get planPhotoRemove => 'Quitar';

  @override
  String get planPhotoSemantics => 'La foto de su plan';

  @override
  String get planRemindLabel => 'Recordarnos el día antes';

  @override
  String get planBroadNote =>
      'Elijan el día exacto y les avisaremos el día antes.';

  @override
  String get planSave => 'Guardar el plan';

  @override
  String get planEyebrow => 'Su plan';

  @override
  String get planEdit => 'Editar';

  @override
  String get planNoDetails =>
      'Guardado, nada más por ahora. Si quieren, añadan un día, un lugar o una foto.';

  @override
  String get planRemindOn => 'Recordatorio el día antes';

  @override
  String get planRemindOff => 'Sin recordatorio';

  @override
  String get planPast => 'La fecha de este plan ya pasó.';

  @override
  String get planMissingNotice =>
      'Ese plan ya no existe. Aquí están sus ideas para citas.';

  @override
  String get planForget => 'Quitar el plan';

  @override
  String get planForgetConfirmTitle => '¿Quitar este plan?';

  @override
  String get planForgetConfirmBody =>
      'La idea sale de sus guardadas; se borran el lugar, el día y la foto que añadieron.';

  @override
  String get planShelfTitle => 'Sus planes';

  @override
  String get togetherKindQuiz => 'Quiz';

  @override
  String get togetherKindGame => 'Juego';

  @override
  String get togetherKindGuide => 'Recorrido';

  @override
  String togetherPartnerStarted(String name) {
    return '$name lo empezó · Te toca';
  }

  @override
  String get togetherYouStarted => 'Sigue donde lo dejaste';

  @override
  String togetherPartnerNext(String name) {
    return 'Terminaste · Ahora $name';
  }

  @override
  String get togetherResultsReady => 'Las respuestas están listas para abrirse';

  @override
  String togetherSemantics(String kind, String title, String status) {
    return '$kind: $title. $status';
  }

  @override
  String get guideHowTitle => 'Cómo funciona';

  @override
  String guideHowAnswers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cada uno responde $count preguntas por su cuenta.',
      one: 'Cada uno responde una pregunta por su cuenta.',
    );
    return '$_temp0 Las respuestas se abren juntas cuando hayan respondido los dos.';
  }

  @override
  String guideHowTogether(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pasos los hacen juntos:',
      one: 'Un paso lo hacen juntos:',
    );
    return '$_temp0 lado a lado o en una llamada, conversando.';
  }

  @override
  String guideHowTime(int minutes) {
    return 'Unos $minutes minutos en total. Pueden pausar cuando quieran y seguir después.';
  }

  @override
  String get guideHowDone =>
      'Se completa cuando se abren las respuestas de los dos, y queda en Hablar.';

  @override
  String guideAnswerInstruction(String name) {
    return 'Escribe tu propia respuesta. $name aún no puede verla; se abre cuando hayan respondido los dos.';
  }

  @override
  String guidePartnerNotStarted(String name) {
    return '$name aún no empezó';
  }

  @override
  String guidePartnerAnswering(String name, int done, int total) {
    return '$name está respondiendo · $done/$total';
  }

  @override
  String guidePartnerDone(String name) {
    return '$name terminó sus respuestas';
  }

  @override
  String get discussUnreadSemantics => 'Mensaje nuevo';

  @override
  String get premiumFeatToday => 'Todo Hoy';

  @override
  String get premiumFeatTodayDetail =>
      'Pregunta, quiz y juego: las tres, cada día';

  @override
  String get premiumFeatExplore => 'Todo Explorar';

  @override
  String get premiumFeatExploreDetail =>
      'Todos los juegos, quizzes y viajes, tus propias preguntas y los packs especiales';

  @override
  String get premiumFeatNew => 'Nuevo contenido de Atcha+';

  @override
  String get premiumFeatNewDetail =>
      'Nuevos temas y recorridos a medida que lleguen';

  @override
  String get atchaPlus => 'Atcha+';

  @override
  String get todayLockedStatus => 'Se abre con Atcha+';

  @override
  String todayLockedSemantics(String title) {
    return '$title. Requiere Atcha+. Toca para ver Atcha+.';
  }

  @override
  String get todayFreeNote => 'Hoy tienen una abierta; las tres con Atcha+.';

  @override
  String get exploreLockedTitle => 'Explorar se abre con Atcha+';

  @override
  String get exploreLockedBody =>
      'Juegos, quizzes, recorridos e ideas para citas se abren para los dos con Atcha+. Pueden echar un vistazo aquí.';

  @override
  String previewPaywallNote(String date) {
    return 'Su acceso de bienvenida de tres días termina el $date. Después queda abierta una de Hoy; con Atcha+, todo.';
  }

  @override
  String get previewTitle => 'Acceso de bienvenida activo';

  @override
  String get personalizationTitle => 'Para ustedes';

  @override
  String get personalizationLead =>
      'Algunas preferencias opcionales. Las elecciones de los dos orientan las sugerencias, y queda espacio para otros temas.';

  @override
  String get personalizationStage => 'Su relación ahora';

  @override
  String get personalizationOptional => 'Opcional; cámbialo cuando quieras.';

  @override
  String get stageDiscovering => 'Recién empezamos';

  @override
  String get stageEstablished => 'Llevamos mucho tiempo juntos';

  @override
  String get stageCommitted => 'Comprometidos / casados';

  @override
  String get stageLongDistance => 'A distancia';

  @override
  String get personalizationTopics => 'Temas que te dan curiosidad';

  @override
  String get personalizationTopicsNote =>
      'Hasta seis temas. Tus elecciones no se le muestran a tu pareja una por una.';

  @override
  String get personalizationSaved => 'Preferencias guardadas.';

  @override
  String get memoryResurfacingTitle => 'Un día como hoy';

  @override
  String get memoryResurfacingLead =>
      'Recuerdos de este mismo día en años anteriores.';

  @override
  String get reportTitle => 'Reportar';

  @override
  String get reportLead =>
      'Este reporte es privado y no envía ninguna notificación a tu pareja. No es un servicio de emergencias.';

  @override
  String get reportReason => '¿Por qué lo reportas?';

  @override
  String get reportHarassment => 'Insultos o acoso';

  @override
  String get reportCoercion => 'Presión o amenazas';

  @override
  String get reportSexual => 'Contenido sexual no deseado';

  @override
  String get reportSpam => 'Spam';

  @override
  String get reportOther => 'Otro motivo';

  @override
  String get reportDetail => '¿Quieres añadir algo? (Opcional)';

  @override
  String get reportSubmit => 'Enviar reporte';

  @override
  String get reportSent =>
      'Recibimos tu reporte. No se le mostrará a tu pareja.';

  @override
  String get legalAcceptanceTitle => 'Antes de empezar';

  @override
  String get legalAcceptanceAdult => 'Tengo 18 años o más.';

  @override
  String get legalAcceptanceTerms => 'Acepto las Condiciones de uso.';

  @override
  String get legalAcceptancePrivacy =>
      'Puedes leer nuestra Política de privacidad. Esta confirmación no es un consentimiento de marketing.';

  @override
  String get legalAcceptanceContinue => 'Confirmar y continuar';

  @override
  String get inboxTitle => 'Notificaciones';

  @override
  String get inboxLead => 'Lo último de tu pareja y lo que te está esperando.';

  @override
  String get inboxEmptyTitle => 'Estás al día.';

  @override
  String get inboxEmptyBody =>
      'Cuando tu pareja escriba, responda o te dé un toque, lo verás aquí.';

  @override
  String get inboxLoadError => 'No se pudieron cargar las notificaciones.';

  @override
  String get inboxMore => 'Mostrar anteriores';

  @override
  String get inboxBell => 'Notificaciones';

  @override
  String inboxBellUnread(int count) {
    return 'Notificaciones, $count sin leer';
  }

  @override
  String get inboxUnavailable => 'Esto ya no existe; abrimos su sección.';

  @override
  String inboxMessageOne(String name) {
    return '$name te escribió';
  }

  @override
  String inboxMessageMany(String name, int count) {
    return '$name: $count mensajes nuevos';
  }

  @override
  String inboxMemoryMessage(String name) {
    return '$name comentó un recuerdo';
  }

  @override
  String inboxMemoryAdded(String name) {
    return '$name añadió un recuerdo';
  }

  @override
  String inboxAnswered(String name) {
    return '$name respondió la pregunta de hoy';
  }

  @override
  String get inboxRevealed => 'Sus respuestas se abrieron juntas';

  @override
  String inboxReacted(String name) {
    return '$name reaccionó a tu respuesta';
  }

  @override
  String inboxAsked(String name) {
    return '$name te hizo una pregunta';
  }

  @override
  String inboxGameStarted(String name) {
    return '$name empezó un juego';
  }

  @override
  String inboxGameTurn(String name) {
    return '$name terminó su turno · Te toca';
  }

  @override
  String get inboxGameResults => 'Los resultados del juego están abiertos';

  @override
  String inboxGuideStarted(String name) {
    return '$name empezó un recorrido';
  }

  @override
  String inboxGuideTurn(String name) {
    return '$name terminó sus pasos del recorrido · Te toca';
  }

  @override
  String get inboxGuideResults => 'Las respuestas del recorrido están abiertas';

  @override
  String inboxNudge(String name) {
    return '$name te dio un toque';
  }

  @override
  String inboxJoined(String name) {
    return '$name se unió · Ya son dos';
  }

  @override
  String inboxPremium(String name) {
    return '$name activó Atcha+ para los dos';
  }

  @override
  String get inboxPlan => 'Se acerca su plan';

  @override
  String get inboxDate => 'Se acerca un día importante';

  @override
  String get inboxOther => 'Hay algo nuevo';

  @override
  String get strengthenTitle =>
      '¿Cómo ayuda esta actividad a fortalecer su relación?';

  @override
  String settingsTogetherDays(String name, int days) {
    return '$days días juntos con $name.';
  }

  @override
  String get settingsSectionLegal => 'Legal';

  @override
  String get settingsNotifEnabled => 'Recibir notificaciones';

  @override
  String get settingsNotifActivities => 'Actividades';

  @override
  String get settingsNotifPlans => 'Planes y fechas importantes';

  @override
  String get settingsUnlinkPartner => 'Desvincularte de tu pareja';

  @override
  String get inboxWeeklyReport => 'Su resumen semanal está listo.';

  @override
  String memoryEditedBy(String name) {
    return 'editado por $name';
  }

  @override
  String get strengthenDone => 'Entendido';

  @override
  String askHintWith(String nameWith) {
    return 'Escribe una pregunta para responder junto con $nameWith.';
  }

  @override
  String get askHintHearts =>
      'Escribe una frase; cada uno le da de 1 a 5 corazones.';

  @override
  String get askHintRank =>
      '¿Qué van a ordenar? Escríbelo y añade los elementos abajo.';

  @override
  String get askKindQuestion => 'Pregunta';

  @override
  String get askKindHearts => '¿Cuántos corazones?';

  @override
  String get askKindRank => 'Ordena';

  @override
  String inboxDuelInvite(String name) {
    return '$name te invitó al Duelo de la semana';
  }

  @override
  String get todayExploreCta => 'Hay más juegos esperándolos en Explorar';

  @override
  String get historyAnswerLabel => 'Respuesta';

  @override
  String get duelDuelWeek => 'Duelo de la semana';

  @override
  String get duelDuelWeek2 => 'DUELO DE LA SEMANA';

  @override
  String duelOptions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count opciones',
      one: '1 opción',
    );
    return '$_temp0';
  }

  @override
  String get duelAreBothHere => 'Los dos están aquí';

  @override
  String duelJoinedWaitingFor(String partner) {
    return 'Te uniste · esperando a $partner';
  }

  @override
  String duelJoinedWaitingFor2(String partner) {
    return '$partner se unió · te espera';
  }

  @override
  String get duelWaitingForBoth => 'Esperando a los dos';

  @override
  String get duelDuelStartsWhenAre =>
      'El duelo empieza cuando estén los dos. Cada ronda avanza cuando eligen el mismo lado.';

  @override
  String get duelAgree => 'Coinciden';

  @override
  String duelDifferPickAgainUntil(String value, String partner, String value2) {
    return 'Eligieron distinto: tú “$value”, $partner “$value2”. Vuelvan a elegir hasta coincidir.';
  }

  @override
  String duelChoosing(String partner) {
    return '$partner está eligiendo…';
  }

  @override
  String duelPickedTurn(String partner) {
    return '$partner ya eligió, te toca';
  }

  @override
  String get duelBothPick => 'Elijan los dos';

  @override
  String get duelLeaderStays => 'El líder se queda';

  @override
  String duelLeaderWins(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count victorias',
      one: '1 victoria',
    );
    return 'Líder · $_temp0';
  }

  @override
  String get duelLeader => 'Líder';

  @override
  String get duelOr => 'o';

  @override
  String get duelChallenger => 'Retador';

  @override
  String get duelPick => 'Tu elección';

  @override
  String get duelSharedChampion => 'Su campeón compartido';

  @override
  String get duelNewDuelArrivesOn => 'El lunes llega un duelo nuevo.';

  @override
  String get duelNewTopicEveryWeek =>
      'Un tema nuevo cada semana: descarten opciones juntos y encuentren su favorito compartido.';

  @override
  String duelNotificationSent(String partner, String partnerDative) {
    return 'Notificación enviada a $partner';
  }

  @override
  String duelInvite(String partner, String partnerAccusative) {
    return 'Invitar a $partner';
  }

  @override
  String get soloText => 'Tú';

  @override
  String get soloPartner => 'Tu pareja';

  @override
  String get soloNoQuestionsYet => 'Aún no hay preguntas';

  @override
  String get soloNothingLeftForThis =>
      'No quedan preguntas de este juego para un solo teléfono. Prueben otro.';

  @override
  String get soloStart => 'Empezar';

  @override
  String get soloOnOnePhone => 'EN UN SOLO TELÉFONO';

  @override
  String get soloOneAnswersThenHands =>
      'Uno responde y le pasa el teléfono al otro; cuando terminen los dos, sus respuestas se abren juntas.';

  @override
  String get soloFirstPlayer => 'Juega primero';

  @override
  String get soloSecondPlayer => 'Juega segundo';

  @override
  String soloIAmReady(String second) {
    return 'Soy $second: ¡vamos!';
  }

  @override
  String soloHandPhone(String second, String secondDative) {
    return 'Pásale el teléfono a $second';
  }

  @override
  String soloSAnswersStayClosed(String first, String firstGenitive) {
    return 'Las respuestas de $first quedan cerradas hasta que terminen los dos.';
  }

  @override
  String get soloNext => 'Siguiente';

  @override
  String get soloFinish => 'Terminar';

  @override
  String soloSTurn(String player) {
    return 'TURNO DE $player';
  }

  @override
  String get soloDone => 'Listo';

  @override
  String get soloAnswers => 'SUS RESPUESTAS';

  @override
  String get soloOncePartnerLinksFrom =>
      'Cuando tu pareja se conecte desde su propio teléfono, se abren las preguntas diarias, las respuestas selladas y un Historial compartido. Esta ronda también pasará allí.';

  @override
  String get soloInvitePartner => 'Invita a tu pareja';

  @override
  String get soloPlayOnOnePhone => 'Jueguen en un solo teléfono';

  @override
  String get soloSideBySideTake =>
      'Lado a lado, por turnos; abran sus respuestas juntos.';

  @override
  String get checkinCloseness => 'Cercanía';

  @override
  String get checkinSupport => 'Apoyo';

  @override
  String get checkinTalking => 'Comunicación';

  @override
  String get checkinTimeTogether => 'Tiempo juntos';

  @override
  String get checkinFun => 'Diversión';

  @override
  String get checkinSaveMyHearts => 'Guardar mis corazones';

  @override
  String get checkinOptionalFiveThemesFew =>
      'Opcional: cinco temas, unos corazones cada uno. Verán los del otro cuando los dos lo hayan completado.';

  @override
  String get checkinFillIn => 'Completar';

  @override
  String get checkinNotThisMonth => 'Este mes no';

  @override
  String get checkinBothDone => 'Los dos lo completaron.';

  @override
  String get checkinHeartsAreSavedThey =>
      'Tus corazones están guardados. Se abrirán lado a lado cuando tu pareja complete los suyos.';

  @override
  String get checkinChange => 'Cambiar';

  @override
  String checkinLeftRightPartnerWorth(String topic) {
    return 'A la izquierda tú, a la derecha tu pareja. Vale la pena hablar de: “$topic”.';
  }

  @override
  String get heartsTapHearts => 'Toca los corazones';

  @override
  String heartsHearts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count corazones',
      one: '1 corazón',
    );
    return '$_temp0';
  }

  @override
  String get heartsNoHearts => 'Sin corazones';

  @override
  String get heartsNone => 'Nada';

  @override
  String heartsText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count corazones',
      one: '1 corazón',
    );
    return '$_temp0';
  }

  @override
  String get heartsMostImportantAtTop => 'Lo más importante arriba';

  @override
  String get heartsMoveUp => 'Subir';

  @override
  String get heartsMoveDown => 'Bajar';

  @override
  String get heartsThisMyOrder => 'Este es mi orden';

  @override
  String get resultAnswersSideBySide => 'Sus respuestas, lado a lado.';

  @override
  String get resultAnswersAreReady => 'Tus respuestas están listas.';

  @override
  String get resultFoundCommonGroundThis =>
      'En esta ronda pensaron igual en todo.';

  @override
  String get resultDifferentPerspectivesCanOpen =>
      'Sus miradas distintas pueden abrir una nueva conversación.';

  @override
  String get resultSomeAnswersMatchedOthers =>
      'En algunas respuestas coincidieron; en otras pueden descubrirse.';

  @override
  String get resultBothKnewIt => 'Los dos acertaron';

  @override
  String get resultKnewIt => 'Acertaste';

  @override
  String resultKnewIt2(String partnerName) {
    return '$partnerName acertó';
  }

  @override
  String get resultNeitherThisTime => 'Esta vez ninguno acertó';

  @override
  String get resultAnswer => 'Respuesta';

  @override
  String get resultExactlySameOrder => 'Exactamente el mismo orden';

  @override
  String resultDifferMostOn(String apart) {
    return 'Donde más difieren: “$apart”';
  }

  @override
  String resultHeartsApartWorthTalking(int gap) {
    String _temp0 = intl.Intl.pluralLogic(
      gap,
      locale: localeName,
      other: '$gap corazones de diferencia',
      one: '1 corazón de diferencia',
    );
    return '$_temp0: vale la pena hablarlo';
  }

  @override
  String get resultSameNumberHearts => 'Los mismos corazones';

  @override
  String get resultClose => 'Muy cerca';

  @override
  String get personalSaved => 'Guardado.';

  @override
  String get personalForTwoUs => 'Para nosotros dos';

  @override
  String get personalNameForTwoOn =>
      'Un nombre para ustedes dos en Nosotros. Los dos lo ven y pueden cambiarlo.';

  @override
  String get personalOurNickname => 'Nuestro apodo';

  @override
  String get personalEGTwoUs => 'Ej.: Nosotros dos';

  @override
  String get personalSaveForTwoUs => 'Guardar para los dos';

  @override
  String convoTyping(String name) {
    return '$name está escribiendo';
  }

  @override
  String get threadWhatSaidEachOther => 'Lo que se dijeron ese día';

  @override
  String get weeklySharedAnswers => 'Respuestas compartidas';

  @override
  String get weeklyGames => 'Juegos';

  @override
  String get weeklyJourneys => 'Recorridos';

  @override
  String get weeklyColorsOurAnswers => 'Los colores de nuestras respuestas';

  @override
  String weeklySameDifferentOpenAnswers(int same, int different, int openText) {
    return '$same iguales, $different distintas, $openText abiertas';
  }

  @override
  String get weeklySame => 'Iguales';

  @override
  String get weeklyDifferent => 'Distintas';

  @override
  String get weeklyOpenAnswers => 'Abiertas';

  @override
  String get weeklyCanTryAgain => 'Puedes intentarlo de nuevo.';

  @override
  String get weeklyCouldNotLoadWeek => 'No se pudo cargar su semana.';

  @override
  String get weeklyOurWeek => 'Nuestra semana';

  @override
  String get weeklyTopics => 'Temas';

  @override
  String get weeklyDiscoveries => 'Descubrimientos';

  @override
  String get weeklyWeekTakesShapeHere =>
      'Su semana tomará forma aquí cuando se conecten.';

  @override
  String get weeklyOurPastWeeks => 'Nuestras semanas pasadas';

  @override
  String get weeklyWhenWeekEndsThis =>
      'Cuando termine la semana, este pequeño resumen quedará en su historial.';

  @override
  String get weeklyTopicsFromThisWeek => 'Temas de esta semana';

  @override
  String get weeklyNoTopicAnsweredBy =>
      'Esta semana aún no hay un tema que hayan respondido los dos.';

  @override
  String get weeklyQuestions => 'Sus preguntas';

  @override
  String get weeklyRecentOpenEndedAnswers => 'Respuestas abiertas recientes';

  @override
  String get weeklyOpenQuestionsBothAnswer =>
      'Las preguntas abiertas que respondan los dos aparecerán aquí.';

  @override
  String get usOurCalendar => 'Nuestro calendario';

  @override
  String get calendarOurCalendar => 'Nuestro calendario';

  @override
  String get calendarCouldNotLoadCalendar => 'No se pudo cargar el calendario';

  @override
  String get calendarPleaseTryAgain => 'Inténtalo de nuevo.';

  @override
  String get calendarConnectWithPartnerSee =>
      'Conéctate con tu pareja para ver su calendario.';

  @override
  String calendarDayStreak(int streak) {
    String _temp0 = intl.Intl.pluralLogic(
      streak,
      locale: localeName,
      other: '$streak días',
      one: '1 día',
    );
    return 'Su ritmo: $_temp0';
  }

  @override
  String get calendarPreviousMonth => 'Mes anterior';

  @override
  String get calendarNextMonth => 'Mes siguiente';

  @override
  String get calendarDailyQuestionsCompletedActivity =>
      'Preguntas del día completadas   · Actividad';

  @override
  String get calendarNoActivitiesOnThis => 'Aún no hay actividades este día.';

  @override
  String get calendarLoadMore => 'Cargar más';

  @override
  String get calendarDailyQuestionsCompleted =>
      ', preguntas del día completadas';

  @override
  String get calendarAnsweredTogether => 'Respondimos juntos';

  @override
  String get calendarAddedMemory => 'Añadimos un recuerdo';

  @override
  String get calendarJourneyCompleted => 'Recorrido completado';

  @override
  String get calendarGameCompleted => 'Juego completado';

  @override
  String get calendarRetry => 'Reintentar';

  @override
  String get calendarTodayDone => 'Las preguntas de hoy están completas';

  @override
  String get calendarRhythmContinues => 'Su ritmo sigue · hoy es el siguiente';

  @override
  String get calendarRhythmStart => 'Hoy puede empezar un nuevo ritmo';

  @override
  String get weeklyNoDistributionSaved =>
      'Esta semana pasada no tiene distribución guardada.';

  @override
  String get weeklyNoSharedAnswersYet => 'Aún no hay respuestas compartidas.';

  @override
  String get weeklyTitleThisWeek => 'Nuestra semana';

  @override
  String get weeklyTitlePastWeek => 'Nuestra semana juntos';

  @override
  String historyAnswersAlikeDifferent(int structured, int same, int different) {
    String _temp0 = intl.Intl.pluralLogic(
      structured,
      locale: localeName,
      other: 'De $structured respuestas',
      one: 'De 1 respuesta',
    );
    return '$_temp0, $same iguales y $different distintas.';
  }

  @override
  String historyOpenedAnswersTogether(int answered) {
    String _temp0 = intl.Intl.pluralLogic(
      answered,
      locale: localeName,
      other: 'Abrieron $answered respuestas juntos.',
      one: 'Abrieron 1 respuesta juntos.',
    );
    return '$_temp0';
  }

  @override
  String historyWhatLearned(String text) {
    return 'Lo que aprendiste: $text';
  }

  @override
  String get historyQuestionDay => 'Pregunta del día';

  @override
  String historyOnePhoneAlike(int same, int different) {
    return 'Un solo teléfono · $same iguales, $different distintas';
  }

  @override
  String historyHowWas(String title) {
    return '¿Qué tal estuvo “$title”?';
  }

  @override
  String get historyAddMemory => 'Añadir un recuerdo';

  @override
  String get historyNotNow => 'Ahora no';

  @override
  String historyLearnedAbout(String partnerName) {
    return 'Lo que aprendiste sobre $partnerName';
  }

  @override
  String get nudgeCouldNotSendRight => 'No se pudo enviar ahora.';

  @override
  String get nudgeNudged => 'Toque enviado';

  @override
  String get nudgePartnerSActivityNotifications =>
      'Tu pareja tiene desactivadas las notificaciones de actividades.';

  @override
  String get nudgeCanNudgeAgainTomorrow =>
      'Por hoy es suficiente. Mañana puedes volver a dar un toque.';

  @override
  String get nudgeCanNudgeAgainLater =>
      'Puedes volver a dar un toque en un rato.';

  @override
  String get nudgeNudge => 'Dar un toque';

  @override
  String get themesAll => 'Todos';

  @override
  String get themesQuestions => 'Preguntas';

  @override
  String get themesGames => 'Juegos';

  @override
  String get themesNoTopicsInThis => 'No hay temas con este filtro.';

  @override
  String get gameStartOurQuiz => 'Empezar nuestro quiz';

  @override
  String get discussConversations => 'Sus conversaciones';

  @override
  String todayHLeft(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Quedan $hours horas',
      one: 'Queda 1 hora',
    );
    return '$_temp0';
  }

  @override
  String get settingsTopicsPreferences => 'Temas y preferencias';

  @override
  String get settingsSupport => 'Ayuda';

  @override
  String get settingsThanks => 'Gracias';

  @override
  String get settingsSupportReveal =>
      'Sus respuestas se abren para el otro cuando los dos hayan respondido. Abrir una actividad no cuenta como responderla.';

  @override
  String get settingsSupportControls =>
      'Gestiona el permiso de notificaciones y la hora de los recordatorios en la sección de notificaciones de Ajustes. Con “Descargar mis datos” obtienes una copia de lo que compartiste.';

  @override
  String get settingsThanksBody =>
      'Gracias a las parejas que hacen crecer Atcha con nosotros y a quienes contribuyen al código abierto.';

  @override
  String get settingsOpenSystemSettings => 'Abrir ajustes';

  @override
  String get personalHomeScreenWidget => 'Widget de la pantalla de inicio';

  @override
  String get personalThisWeek => 'Esta semana';

  @override
  String get personalOurDays => 'Nuestros días';

  @override
  String get memoryEditorNoPlans => 'Aún no tienen planes guardados.';

  @override
  String get memoryEditorPlanPhotoFailed =>
      'Los datos del plan se trajeron, pero la foto no. Inténtalo de nuevo o elige una foto.';

  @override
  String get timeJustNow => 'Ahora mismo';

  @override
  String timeMinutesAgo(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Hace $minutes min',
      one: 'Hace 1 min',
    );
    return '$_temp0';
  }

  @override
  String get timeYesterday => 'Ayer';

  @override
  String timeHoursAgo(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Hace $hours horas',
      one: 'Hace 1 hora',
    );
    return '$_temp0';
  }

  @override
  String timeDaysAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Hace $days días',
      one: 'Hace 1 día',
    );
    return '$_temp0';
  }

  @override
  String get todaySummaryAllDone => 'Hoy hicieron las tres cosas juntos.';

  @override
  String todaySummaryWaitingFor(String name) {
    return 'Tu parte está lista; falta $name.';
  }

  @override
  String get todaySummaryPartnerFallback => 'tu pareja';

  @override
  String get todaySummaryQuestion => 'La pregunta de hoy los espera.';

  @override
  String get todaySummaryQuiz => 'El quiz de hoy los espera.';

  @override
  String get todaySummaryGame => 'El juego los espera.';

  @override
  String get todaySummaryQuizAndGame => 'El quiz y el juego los esperan.';

  @override
  String get todaySummaryQuestionAndQuiz =>
      'La pregunta y el quiz de hoy los esperan.';

  @override
  String get todaySummaryQuestionAndGame =>
      'La pregunta de hoy y el juego los esperan.';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsLanguageSystem => 'Predeterminado del sistema';

  @override
  String get settingsLanguageSelected => 'Seleccionado';

  @override
  String get localReminderBody => '¿Un momentito para las preguntas de hoy?';

  @override
  String get widgetStateBoth => 'Respondieron los dos';

  @override
  String get widgetStateMine => 'Ya respondiste';

  @override
  String get widgetStatePartner => 'Te toca';

  @override
  String get widgetStateOpen => 'Los espera';

  @override
  String get widgetOpen => 'Abrir';

  @override
  String get widgetOpenSpace => 'Abran su espacio privado';

  @override
  String widgetWeekLine(
    String answers,
    String games,
    String same,
    String different,
  ) {
    return 'Esta semana · respuestas: $answers · rondas: $games\niguales: $same · distintas: $different';
  }

  @override
  String widgetWeekShort(String answers) {
    return 'Esta semana · respuestas: $answers';
  }

  @override
  String widgetDaysTogether(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days días juntos',
      one: '1 día juntos',
    );
    return '$_temp0';
  }

  @override
  String widgetActionLine(String name, String action) {
    return '$name · $action';
  }

  @override
  String get widgetActionMessage => 'Mensaje nuevo';

  @override
  String get widgetActionAnswered => 'Respondió una pregunta';

  @override
  String get widgetActionGame => 'Jugó una ronda';

  @override
  String get widgetActionJourney => 'Avanzó en un recorrido';

  @override
  String get widgetActionMemory => 'Añadió un recuerdo';

  @override
  String get widgetActionNudge => 'Te dio un toque';

  @override
  String get widgetActionReveal => 'Sus respuestas ya están listas';

  @override
  String get widgetActionDefault => 'Su espacio compartido los espera';

  @override
  String get widgetJustNow => 'Ahora mismo';

  @override
  String widgetMinutesAgo(String n) {
    return 'hace $n min';
  }

  @override
  String widgetHoursAgo(String n) {
    return 'hace $n h';
  }

  @override
  String get widgetYesterday => 'Ayer';

  @override
  String widgetDaysAgo(String n) {
    return 'hace $n d';
  }

  @override
  String get rhythmTitle => 'Nuestro ritmo';

  @override
  String rhythmDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Esta semana respondieron juntos $count días',
      one: 'Esta semana respondieron juntos 1 día',
    );
    return '$_temp0';
  }

  @override
  String get rhythmFresh => 'Su semana apenas empieza.';

  @override
  String rhythmDayMet(String day) {
    return '$day: respondieron juntos';
  }

  @override
  String rhythmDayQuiet(String day) {
    return '$day: tranquilo';
  }

  @override
  String get personalizationEffect =>
      'Estas elecciones influyen un poco en la pregunta del día, en las rondas de quiz y juego de Hoy y en el orden de los temas en Explorar. Las elecciones de los dos cuentan igual y algunos días son iguales para todos. Sin IA y sin rastreo.';

  @override
  String personalizationTopicCount(int count) {
    return '$count/6 elegidos';
  }

  @override
  String get albumsTitle => 'Álbumes';

  @override
  String get albumAll => 'Todo';

  @override
  String get albumFirstYear => 'Nuestro primer año';

  @override
  String albumYear(int year) {
    return 'Año $year juntos';
  }

  @override
  String get albumTrips => 'Viajes';

  @override
  String get albumDates => 'Citas';

  @override
  String get albumHome => 'Nuestro hogar';

  @override
  String get albumMilestones => 'Momentos clave';

  @override
  String get albumEveryday => 'Día a día';

  @override
  String get albumOlderHint =>
      'Carga recuerdos más antiguos abajo para verlos aquí también.';

  @override
  String rewindTitle(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: 'Su aniversario: $years años',
      one: 'Su aniversario: 1 año',
    );
    return '$_temp0';
  }

  @override
  String rewindBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Este año guardaron $count recuerdos. Rebobínenlos juntos.',
      one: 'Este año guardaron 1 recuerdo. Rebobínenlo juntos.',
      zero: 'Nunca es tarde para añadir el primer recuerdo de este año.',
    );
    return '$_temp0';
  }

  @override
  String get rewindAction => 'Rebobinar el año';

  @override
  String get discussReply => 'Responder';

  @override
  String discussReplyingTo(String name) {
    return 'Respondiendo a $name';
  }

  @override
  String get discussCancelReply => 'Cancelar respuesta';

  @override
  String get discussQuotedPhoto => 'Foto';

  @override
  String discussQuoteSemantics(String name, String text) {
    return 'En respuesta a $name: $text';
  }

  @override
  String get discussReplyHint =>
      'Desliza un mensaje a la derecha para responder; mantenlo pulsado para más.';

  @override
  String todayUnreadMessages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mensajes nuevos',
      one: '1 mensaje nuevo',
    );
    return '$_temp0';
  }

  @override
  String get todayInviteStart => 'Hoy los esperan tres cositas.';

  @override
  String get duelBothChose => 'Los dos eligieron esto';

  @override
  String duelChampionRounds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mantuvo su lugar $count rondas',
      one: 'Mantuvo su lugar 1 ronda',
    );
    return '$_temp0';
  }

  @override
  String get duelRunnersUp => 'Muy cerca';

  @override
  String get checkinTitle => '¿Cómo estamos este mes?';

  @override
  String get checkinSkipped => 'Saltaste este mes. Todavía puedes completarlo.';

  @override
  String get checkinFillAnyway => 'Completar igualmente';

  @override
  String checkinPartnerDoneYourTurn(String partner) {
    return '$partner ya lo completó. Con el tuyo se abren lado a lado.';
  }

  @override
  String get discussCopy => 'Copiar';

  @override
  String get discussCopied => 'Copiado';

  @override
  String get discussEdit => 'Editar';

  @override
  String get discussDelete => 'Eliminar';

  @override
  String get discussDeleteTitle => '¿Eliminar este mensaje?';

  @override
  String get discussDeleteBody =>
      'Se elimina para los dos. No se puede deshacer.';

  @override
  String get discussEditing => 'Editando tu mensaje';

  @override
  String get discussCancelEdit => 'Dejar de editar';

  @override
  String get discussEdited => 'editado';

  @override
  String get discussMessageActions => 'Mensaje';

  @override
  String get weeklyAuctionName => 'La subasta de la semana';

  @override
  String get weeklyEntryAuctionLine =>
      'Esta semana: armen un equipo con el mismo presupuesto y voten cuál es mejor.';

  @override
  String get weeklyEmpty =>
      'La lista de esta semana aún no está lista. Vuelvan a mirar en un momento.';

  @override
  String get weeklyAnswerSealed => 'Tu respuesta está sellada';

  @override
  String weeklyWaitingFor(String name) {
    return '$name aún no ha respondido. Lo verán todo juntos cuando respondan los dos.';
  }

  @override
  String weeklyPartnerAnswered(String name) {
    return '$name ya respondió. Te toca.';
  }

  @override
  String weeklyPoints(int points) {
    return '$points puntos';
  }

  @override
  String weeklyAuctionBudget(int left, int total) {
    return 'Puntos restantes: $left / $total';
  }

  @override
  String weeklyAuctionPicked(int n, int max) {
    return '$n / $max elegidos';
  }

  @override
  String get weeklyAuctionConfirm => 'Fijar mi equipo';

  @override
  String get weeklyAuctionOverBudget =>
      'Lo que elegiste supera el presupuesto.';

  @override
  String weeklyRosterOf(String name) {
    return 'El equipo de $name';
  }

  @override
  String get weeklyAuctionVoteTitle => '¿Qué equipo es mejor?';

  @override
  String weeklyAuctionVoted(String name) {
    return 'Ya votaste. El resultado aparece cuando $name también vote.';
  }

  @override
  String weeklyAuctionWinner(String name) {
    return 'Equipo ganador: $name';
  }

  @override
  String get weeklyAuctionSplit =>
      'Los votos se dividieron. Ese debate lo resuelven ustedes.';

  @override
  String weeklySource(String name, String license) {
    return 'Fuente: $name · $license';
  }

  @override
  String get weeklyNextWeek => 'La semana que viene llega el siguiente juego.';

  @override
  String get failureOverBudget => 'Lo que elegiste supera el presupuesto.';

  @override
  String get capsuleEyebrow => 'Para los dos';

  @override
  String get capsuleTitle => 'Cápsula del tiempo';

  @override
  String get capsuleLead =>
      'Una carta para su yo del futuro: hasta 1.000 caracteres y una foto. Una vez sellada, nadie puede leerla, ni siquiera ustedes. Cuando llegue el día la abren juntos y pasa a Recuerdos.';

  @override
  String get capsuleWrite => 'Preparar una cápsula';

  @override
  String get capsuleBodyLabel => 'Para su yo del futuro';

  @override
  String get capsuleBodyHint =>
      '¿Qué te gustaría que hubiera pasado cuando leas esto?';

  @override
  String get capsulePhotoAdd => 'Añadir una foto (opcional)';

  @override
  String get capsulePhotoRemove => 'Quitar la foto';

  @override
  String get capsuleOpensLabel => '¿Cuándo debe abrirse?';

  @override
  String capsulePresetMonths(int n) {
    return 'Dentro de $n meses';
  }

  @override
  String get capsulePresetYear => 'Dentro de 1 año';

  @override
  String get capsulePresetAnniversary => 'En nuestro aniversario';

  @override
  String get capsulePresetPick => 'Elegir fecha';

  @override
  String get capsuleDatePickerTitle => 'Fecha de apertura';

  @override
  String capsuleOpensOn(String date) {
    return 'Se abre el $date';
  }

  @override
  String get capsuleSealButton => 'Sellar';

  @override
  String get capsuleSealConfirmTitle => '¿Sellar esta cápsula?';

  @override
  String capsuleSealConfirmBody(String date) {
    return 'Nadie podrá leerla hasta el $date, tú tampoco. Una vez sellada no se puede editar, solo borrar.';
  }

  @override
  String get capsuleSealed => 'Sellada';

  @override
  String capsuleDaysLeft(int n) {
    return 'Faltan $n días';
  }

  @override
  String get capsuleHasPhoto => 'tiene una foto';

  @override
  String capsulePartnerSealed(String name, String date) {
    return '$name también selló una cápsula. Se abre el $date';
  }

  @override
  String capsulePartnerReady(String name) {
    return 'La cápsula de $name se abre hoy.';
  }

  @override
  String get capsuleReadyTitle => 'Lista para abrir';

  @override
  String get capsuleReadyBody => 'Llegó el día de tu cápsula. Ábranla juntos.';

  @override
  String get capsuleOpenMine => 'Abrir mi cápsula';

  @override
  String capsuleOpenPartner(String name) {
    return 'Abrir la cápsula de $name';
  }

  @override
  String get capsuleDelete => 'Borrar la cápsula';

  @override
  String get capsuleDeleteConfirmTitle => '¿Borrar esta cápsula?';

  @override
  String get capsuleDeleteConfirmBody =>
      'Lo que hay dentro se borra para siempre. No se puede deshacer.';

  @override
  String get capsuleOpenedTitle => 'Cápsulas abiertas';

  @override
  String get capsuleOpenedMine => 'Tu cápsula';

  @override
  String capsuleOpenedPartner(String name) {
    return 'La cápsula de $name';
  }

  @override
  String get capsuleOpenedDetail => 'En Recuerdos';

  @override
  String get capsuleMemoryTitle => 'Cápsula del tiempo';

  @override
  String get bizCapsuleTitle => 'Cápsula del tiempo';

  @override
  String get bizCapsuleDetail => 'Una carta para su yo del futuro';

  @override
  String bizCapsuleSealedDetail(int n) {
    return 'Sellada · faltan $n días';
  }

  @override
  String get bizCapsuleReadyDetail => 'Lista para abrir';

  @override
  String get inboxCapsule => 'Su cápsula del tiempo se abre hoy.';

  @override
  String get failureCapsuleExists => 'Ya tienes una cápsula sellada.';

  @override
  String get yearTitle => 'Nuestro año';

  @override
  String get yearEyebrow => 'El resumen del año';

  @override
  String yearHeading(int year) {
    return 'Nuestro $year';
  }

  @override
  String get yearEmpty =>
      'Aún no hay nada de este año que mostrar. Se va llenando a medida que responden y juegan.';

  @override
  String yearDaysTogether(int n) {
    return '$n días juntos';
  }

  @override
  String yearDaysThisYear(int n) {
    return '$n de ellos este año';
  }

  @override
  String get yearAnswersEyebrow => 'Respuestas';

  @override
  String get yearAnswersLine => 'respuestas entre los dos';

  @override
  String yearRounds(int n) {
    return '$n preguntas, quizzes y juegos abiertos';
  }

  @override
  String get yearGamesEyebrow => 'Juegos';

  @override
  String yearTopGame(int n) {
    return 'el que más jugaron, $n veces';
  }

  @override
  String yearWeeklyGames(int n) {
    return '$n juegos semanales terminados';
  }

  @override
  String get yearMemoriesEyebrow => 'Recuerdos';

  @override
  String get yearMemoriesLine => 'recuerdos guardados';

  @override
  String yearPhotos(int n) {
    return 'con $n fotos';
  }

  @override
  String get yearRhythmEyebrow => 'Su ritmo';

  @override
  String get yearStreakLine => 'días seguidos, su racha más larga';

  @override
  String yearActiveDays(int n) {
    return '$n días distintos';
  }

  @override
  String yearBusiestDay(String weekday) {
    return 'sobre todo los $weekday';
  }

  @override
  String yearBusiestMonth(String month) {
    return 'mes más activo: $month';
  }

  @override
  String get yearShare => 'Compartir esta tarjeta';

  @override
  String get yearShareText => 'Nuestro año, con Atcha HS';

  @override
  String get yearSharePrivacy =>
      'La imagen que compartes solo contiene las cifras de esta tarjeta: sin nombres, respuestas ni fotos.';

  @override
  String get yearToCapsule => 'Dejar una cápsula para el año que viene';

  @override
  String get bizYearTitle => 'Nuestro año';

  @override
  String bizYearDetail(int year) {
    return 'El resumen de $year ya está listo';
  }

  @override
  String settingsVersion(String version) {
    return 'Atcha HS $version';
  }

  @override
  String get settingsIntimate => 'Pack de cercanía (18+)';

  @override
  String get settingsIntimateDetail =>
      'Preguntas delicadas sobre deseo y cercanía. Aparece solo si los dos lo activan; nunca ves la elección del otro.';

  @override
  String get settingsIntimateWaiting =>
      'Tu parte está activada. El pack aparece cuando tu pareja también lo active.';

  @override
  String get settingsIntimateMutual =>
      'Los dos lo activaron. El pack aparece en Explorar y Hoy; si lo desactivas, desaparece al instante.';

  @override
  String get premiumFreeToday =>
      'Una experiencia de Hoy cada día: pregunta, quiz o juego';

  @override
  String get premiumFreeWeekly =>
      'Haftanın oyunu: düello, sıralama ve açık artırma';

  @override
  String get premiumFreeTalk => 'Charla y todas sus conversaciones';

  @override
  String get premiumFreeMemories => 'Recuerdos y fotos, Tal día como hoy';

  @override
  String get premiumFreeDays => 'Días importantes y sus planes';

  @override
  String get premiumFreeUs => 'Nuestro año y la Cápsula del tiempo';

  @override
  String get premiumFreeYou =>
      'Personalización, seguridad, ajustes de cuenta y exportar tus datos';

  @override
  String get authReviewSignIn => 'Acceso de revisión de la tienda';

  @override
  String get authReviewTitle => 'Acceso de revisión de la tienda';

  @override
  String authReviewBody(String email) {
    return 'Solo para las dos cuentas de demostración de los revisores. Introduce la contraseña de revisión para $email.';
  }

  @override
  String get authReviewPassphrase => 'Contraseña de revisión';

  @override
  String get authReviewContinue => 'Entrar';

  @override
  String get todaySummaryBrowse => 'Esto es lo de hoy.';

  @override
  String presenceHere(Object name) {
    return '$name está aquí';
  }

  @override
  String get presenceOnThis => 'Ahora mismo están aquí a la vez';

  @override
  String get togetherOpen => 'Abrir a la vez';

  @override
  String get togetherOpenHint =>
      'Están aquí a la vez: se abre en las dos pantallas al mismo tiempo.';

  @override
  String togetherOpenedBy(Object name) {
    return '$name lo abrió';
  }

  @override
  String get settingsPresenceTitle => 'Mostrar cuando estoy aquí';

  @override
  String get settingsPresenceBody =>
      'Mientras Atcha está abierta, tu pareja ve que estás aquí; si lo apagas, tú tampoco la verás. No se guardan horas ni historial.';

  @override
  String get noteAdd => 'Añadir una nota';

  @override
  String get noteEdit => 'Editar nota';

  @override
  String get noteSheetTitle => 'Una nota a tu respuesta';

  @override
  String get noteHint => '¿Por qué esta? ¿Un momento que te recuerda?';

  @override
  String noteSealed(Object name) {
    return 'Tu nota queda cerrada hasta que $name también responda.';
  }

  @override
  String noteVisible(Object name) {
    return 'Las respuestas ya están abiertas: $name verá tu nota enseguida.';
  }

  @override
  String get noteRemove => 'Quitar nota';

  @override
  String noteSemantics(Object note) {
    return 'Nota: $note';
  }

  @override
  String get noteAdded => 'Nota añadida';

  @override
  String get talkTonight => 'Hablemos esta noche';

  @override
  String get talkTonightSaved => 'Guardado para esta noche';

  @override
  String get talkTonightTitle => 'Hablemos esta noche';

  @override
  String talkTonightByPartner(Object name) {
    return 'Lo guardó $name';
  }

  @override
  String get talkTonightByMe => 'Lo guardaste tú';

  @override
  String get talkDone => 'Ya lo hablamos';

  @override
  String get talkDoneState => 'Ya lo hablaron';

  @override
  String get talkLimit => 'Pueden guardar hasta tres temas.';

  @override
  String get failureNotRevealed => 'Esto se abre cuando hayan respondido.';

  @override
  String get localTonightBody => 'Guardaron algo para hablar esta noche.';

  @override
  String get todayFocusReady => 'Ya respondieron';

  @override
  String get todayFocusQuestionOpen => 'Sus respuestas se abren a la vez';

  @override
  String todayPartnerWaitingOnYou(Object name) {
    return '$name respondió: te toca';
  }

  @override
  String todayRoundPartnerProgress(String name, int done, int total) {
    return '$name respondió $done/$total';
  }

  @override
  String todayRoundYourProgress(int done, int total) {
    return 'Tú: $done/$total';
  }

  @override
  String get todayOpenConversation => 'Abrir la conversación';

  @override
  String get todayClosureTitle => 'La conversación de hoy';

  @override
  String get todayClosureBody =>
      'Terminaron los tres. Ahora viene lo mejor: hablar de sus respuestas.';

  @override
  String get deepAnniversaryTitle => 'Se acerca su aniversario';

  @override
  String get deepAnniversaryBody =>
      'Escriban una cápsula del tiempo para el futuro y ábranla cuando llegue el día.';

  @override
  String get deepYearTitle => 'Nuestro año';

  @override
  String get deepYearBody => 'Lo que respondieron y vivieron este año.';

  @override
  String get deepTimeTitle => '¿Tienen un rato para ustedes?';

  @override
  String get deepTimeBody =>
      'Un juego más largo, un recorrido o un plan de cita.';

  @override
  String get exploreLead =>
      'Para cuando terminen los tres de hoy o tengan tiempo para ustedes.';

  @override
  String get exploreQuickTitle => 'Algo rápido';

  @override
  String get exploreQuickSubtitle => 'Cinco preguntas, unos minutos.';

  @override
  String exploreAllGames(int count) {
    return 'Todos los juegos ($count)';
  }

  @override
  String get exploreFewerGames => 'Mostrar menos';

  @override
  String get exploreDeepTitle => 'Cuando tengan tiempo para ustedes';

  @override
  String get exploreDeepSubtitle => 'Para una tarde o un fin de semana.';

  @override
  String get exploreCapsuleTitle => 'Cápsula del tiempo';

  @override
  String get exploreCapsuleBody => 'Una carta a su futuro.';

  @override
  String get exploreAskTitle => 'Haz tu propia pregunta';

  @override
  String get exploreAskBody => 'Se abre cuando ambos respondan.';

  @override
  String get konusTurnTitle => 'Te toca';

  @override
  String get konusTonightTitle => 'Esta noche';

  @override
  String get konusAllTitle => 'Todas las conversaciones';

  @override
  String get konusFilterUnread => 'Sin leer';

  @override
  String konusRowYou(Object text) {
    return 'Tú: $text';
  }

  @override
  String konusRowPartner(Object name, Object text) {
    return '$name: $text';
  }

  @override
  String konusRowPartnerNote(Object name) {
    return '$name añadió una nota';
  }

  @override
  String get konusRowNoMessages => 'Aún no hay mensajes';

  @override
  String get settingsReminderAuto => 'A mi hora de siempre';

  @override
  String get settingsReminderAutoHint =>
      'Cerca de la hora en que sueles responder, como mucho una vez al día.';

  @override
  String get konusStartersTitle => 'Empieza la conversación';

  @override
  String get konusStarterWhy => '¿Por qué esa?';

  @override
  String get konusStarterDidntKnow => 'No lo sabía.';

  @override
  String get konusStarterRemind => 'Eso me recuerda algo…';

  @override
  String get bizHistoryTitle => 'Historial';

  @override
  String get bizHistoryDetail =>
      'Sus recuerdos, las respuestas que compartieron y lo que hablaron.';

  @override
  String get todayClosureTomorrow => 'Mañana os espera una pregunta nueva.';

  @override
  String get exploreHeroEyebrow => 'Para esta noche';

  @override
  String weeklyInsightAnswers(int answers) {
    String _temp0 = intl.Intl.pluralLogic(
      answers,
      locale: localeName,
      other: 'Esta semana respondieron $answers preguntas juntos.',
      one: 'Esta semana respondieron 1 pregunta juntos.',
    );
    return '$_temp0';
  }

  @override
  String weeklyInsightSame(int same) {
    String _temp0 = intl.Intl.pluralLogic(
      same,
      locale: localeName,
      other: 'En $same de ellas pensaron lo mismo.',
      one: 'En 1 de ellas pensaron lo mismo.',
    );
    return '$_temp0';
  }

  @override
  String weeklyInsightPlay(int games) {
    String _temp0 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: 'Esta semana jugaron $games juegos juntos.',
      one: 'Esta semana jugaron 1 juego juntos.',
    );
    return '$_temp0';
  }

  @override
  String get usCalendarDetail => 'Su ritmo, fechas importantes y planes';

  @override
  String get discussNewMessages => 'Mensajes nuevos';

  @override
  String get discussJumpLatest => 'Ir al mensaje más reciente';

  @override
  String get profilePickCharacter => 'O elige un personaje';

  @override
  String profileUseCharacter(String name) {
    return 'Usar el personaje $name';
  }

  @override
  String get reactionGroupSpicy => 'Picante';

  @override
  String get reactionMore => 'Todos los emojis';

  @override
  String get bondStageCuriosity => 'Curiosidad';

  @override
  String get bondStageCloseness => 'Cercanía';

  @override
  String get bondStageTrust => 'Confianza';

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
    return 'Faltan $n preguntas para llegar a $stage';
  }

  @override
  String get bondDeepest => 'Están en la etapa más profunda de este tema';

  @override
  String get bondHeroEyebrow => 'Su próximo paso';

  @override
  String get bondPlayNow => 'Jugar ya';

  @override
  String get bondAnother => 'Otro tema';

  @override
  String bondPlaying(String game, int n) {
    return '$game · $n preguntas';
  }

  @override
  String get bondKeepGoing => 'Sigan';

  @override
  String bondNextTopic(String topic) {
    return 'Siguiente: $topic';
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
