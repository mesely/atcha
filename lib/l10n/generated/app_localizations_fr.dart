// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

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
      other: 'jours ensemble',
      one: 'Le premier jour de votre histoire',
    );
    return '$_temp0';
  }

  @override
  String usDaysTogetherSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours ensemble',
      one: 'Le premier jour de votre histoire',
    );
    return '$_temp0';
  }

  @override
  String usHorizonDay(int number, String distance) {
    return 'Jour $number dans $distance';
  }

  @override
  String usHorizonYear(int number, String distance) {
    return 'Année $number dans $distance';
  }

  @override
  String usHorizonDayTomorrow(int number) {
    return 'Le jour $number, c’est demain';
  }

  @override
  String usHorizonYearTomorrow(int number) {
    return 'L’année $number, c’est demain';
  }

  @override
  String usDistanceDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '$count jour',
    );
    return '$_temp0';
  }

  @override
  String usDistanceWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count semaines',
      one: '$count semaine',
    );
    return '$_temp0';
  }

  @override
  String usDistanceMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mois',
    );
    return '$_temp0';
  }

  @override
  String get usSoloTitle => 'Cet espace est à vous deux.';

  @override
  String get usSoloMessage =>
      'Quand ta moitié vous aura rejoints, votre histoire se rassemblera ici.';

  @override
  String get usSoloAction => 'Invite ta moitié';

  @override
  String get timelineDailyQuestion => 'Question du jour';

  @override
  String get timelineToneLight => 'Léger';

  @override
  String get timelineToneDeep => 'Profond';

  @override
  String get timelineToneFlirty => 'Coquin';

  @override
  String get timelineGame => 'Jeu';

  @override
  String get timelineMemoryTrip => 'Voyage';

  @override
  String get timelineMemoryDate => 'Rendez-vous';

  @override
  String get timelineMemoryHome => 'Maison';

  @override
  String get timelineMemoryMilestone => 'Étape';

  @override
  String timelineMemoryByPartner(String name) {
    return 'Ajouté par $name';
  }

  @override
  String insightAnsweredTogether(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vous avez répondu à $count questions ensemble.',
      one: 'Vous avez répondu à $count question ensemble.',
    );
    return '$_temp0';
  }

  @override
  String insightTopPack(String pack) {
    return 'Vous avez surtout parlé de $pack.';
  }

  @override
  String insightSameChoice(int same, int total) {
    return 'Aux questions à choix, vous avez choisi la même chose $same fois sur $total.';
  }

  @override
  String insightMemoriesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vous avez ajouté $count souvenirs.',
      one: 'Vous avez ajouté $count souvenir.',
    );
    return '$_temp0';
  }

  @override
  String insightGamesCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vous avez terminé $count jeux.',
      one: 'Vous avez terminé $count jeu.',
    );
    return '$_temp0';
  }

  @override
  String milestoneOrdinal(int number) {
    return '$number';
  }

  @override
  String get milestoneStoryStartLabel => 'Jour un · votre histoire commence';

  @override
  String milestoneConnectedLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Jours depuis vos débuts sur Atcha HS',
      one: 'Jour un · vous avez rejoint Atcha HS ensemble',
    );
    return '$_temp0';
  }

  @override
  String get milestoneConnectedYearLabel =>
      'Vous avez rejoint Atcha HS ensemble';

  @override
  String get milestoneDayLabel => 'jours ensemble';

  @override
  String milestoneYearLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ans ensemble',
      one: 'an ensemble',
    );
    return '$_temp0';
  }

  @override
  String milestoneAnswersLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'questions répondues ensemble',
      one: 'question répondue ensemble',
    );
    return '$_temp0';
  }

  @override
  String get milestoneFirstAnswerNumeral => 'Première';

  @override
  String get milestoneFirstAnswerLabel => 'réponse ensemble';

  @override
  String milestoneOnThisDayNumeral(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Il y a $count ans',
      one: 'Il y a $count an',
    );
    return '$_temp0';
  }

  @override
  String get milestoneOnThisDayLabel => 'jour pour jour';

  @override
  String get commonRetry => 'Réessayer';

  @override
  String get commonCancel => 'Annuler';

  @override
  String get commonClose => 'Fermer';

  @override
  String get commonContinue => 'Continuer';

  @override
  String get commonDone => 'OK';

  @override
  String get commonLoading => 'Chargement';

  @override
  String get commonSkipForNow => 'Plus tard';

  @override
  String get navToday => 'Aujourd’hui';

  @override
  String get navPlay => 'Jouer';

  @override
  String get navUs => 'Nous';

  @override
  String get you => 'Toi';

  @override
  String get partnerFallbackName => 'Ta moitié';

  @override
  String get coupleMarkLabel => 'Profil et réglages';

  @override
  String get answerHidden => 'Réponse cachée';

  @override
  String get answerHiddenAnswered =>
      'Répondu ; s’ouvre quand vous aurez répondu tous les deux';

  @override
  String get revealCompleted => 'Réponses dévoilées';

  @override
  String get reactionMeToo => 'Moi aussi';

  @override
  String get statusSending => 'Envoi en cours';

  @override
  String get statusSent => 'Envoyé';

  @override
  String get statusWaiting => 'En attente de connexion';

  @override
  String get statusFailed => 'Échec de l’envoi';

  @override
  String get statusOffline =>
      'Hors ligne : ta réponse est enregistrée sur cet appareil';

  @override
  String get offlineBanner =>
      'Tu es hors ligne. Tes réponses sont enregistrées et partiront dès que tu seras reconnecté·e.';

  @override
  String stepProgress(int current, int total) {
    return 'Étape $current sur $total';
  }

  @override
  String progressOf(int current, int total) {
    return '$current sur $total';
  }

  @override
  String charactersRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Encore $count caractères',
      one: 'Encore $count caractère',
      zero: 'Limite de caractères atteinte',
    );
    return '$_temp0';
  }

  @override
  String get badgeNew => 'Nouveau';

  @override
  String countBadgeLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nouveaux',
      one: '$count nouveau',
    );
    return '$_temp0';
  }

  @override
  String scaleValueLabel(int value, int max) {
    return '$value sur $max';
  }

  @override
  String typeToConfirm(String word) {
    return 'Écris « $word » pour confirmer.';
  }

  @override
  String get sheetDragHandle => 'Glisse vers le bas pour fermer';

  @override
  String mediaTileMore(int count) {
    return '+$count';
  }

  @override
  String get errorTitle => 'Un problème est survenu';

  @override
  String get failureOffline => 'Pas de connexion. Réessaie une fois en ligne.';

  @override
  String get failureTimeout => 'C’était trop long. Réessaie dans un instant.';

  @override
  String get failureNotAuthenticated =>
      'Ta session a expiré. Reconnecte-toi, s’il te plaît.';

  @override
  String get failureAuthInvalidCredentials =>
      'E-mail ou mot de passe incorrect.';

  @override
  String get failureAuth => 'Connexion impossible. Réessaie dans un moment.';

  @override
  String get failureInviteInvalid =>
      'Cette invitation n’est plus valable. Tu peux demander un nouveau code.';

  @override
  String get failureInviteExpired =>
      'Cette invitation a expiré. Tu peux demander un nouveau code.';

  @override
  String get failureInviteOwn =>
      'C’est ton propre code d’invitation. Partage-le avec ta moitié.';

  @override
  String get failureInviteUnavailable =>
      'Ce code appartient à un autre couple.';

  @override
  String get failureAlreadyConnected => 'Tu es déjà en couple sur l’app.';

  @override
  String get failureAlreadyRevealed =>
      'Les réponses sont ouvertes et ne peuvent plus être modifiées.';

  @override
  String get failurePremiumRequired => 'Ceci se débloque avec Atcha+.';

  @override
  String get failureFreeLimitReached =>
      'Les manches gratuites du jour sont terminées. À demain !';

  @override
  String get failurePartnerRequired =>
      'Pour cela, ta moitié doit aussi vous rejoindre.';

  @override
  String get failureToneNotEnabled =>
      'Les questions coquines sont désactivées. Tu peux les activer dans les Réglages.';

  @override
  String get failureTooManyPhotos => 'Vous avez atteint la limite de photos.';

  @override
  String get failureRateLimited =>
      'On ralentit un peu. Réessaie dans quelques minutes.';

  @override
  String get failureNotFound => 'Introuvable.';

  @override
  String get failureInvalidAnswer =>
      'Cette réponse n’a pas pu être enregistrée. Vérifie-la, s’il te plaît.';

  @override
  String get failureInvalidName => 'Merci d’écrire un prénom valide.';

  @override
  String get failureInvalidDate => 'Merci de choisir une date valide.';

  @override
  String get failureNoContent => 'Rien de nouveau à afficher pour l’instant.';

  @override
  String get failureInvalidRequest => 'Impossible pour le moment.';

  @override
  String get failureUnknown => 'Un imprévu est survenu. Réessaie.';

  @override
  String get envMissingTitle => 'Configuration manquante';

  @override
  String get envMissingBody =>
      'Indique SUPABASE_URL et SUPABASE_ANON_KEY avec --dart-define.';

  @override
  String get welcomeTitle => 'Un peu plus proches, chaque jour.';

  @override
  String get welcomeStart => 'Commencer';

  @override
  String get welcomeHaveCode => 'J’ai un code d’invitation';

  @override
  String get authEmailTitle => 'Commençons par ton e-mail.';

  @override
  String get authEmailBody =>
      'On t’envoie un code de connexion à 6 chiffres. Pas de mot de passe, rien à retenir.';

  @override
  String get authEmailLabel => 'Ton adresse e-mail';

  @override
  String get authEmailHint => 'prenom@exemple.fr';

  @override
  String get authEmailInvalid =>
      'Cette adresse semble incomplète. Tu peux vérifier ?';

  @override
  String get authSendCode => 'Envoyer le code';

  @override
  String get authOrDivider => 'ou';

  @override
  String get authContinueApple => 'Continuer avec Apple';

  @override
  String get authContinueGoogle => 'Continuer avec Google';

  @override
  String get authPrivacyNote =>
      'Ton adresse ne sert qu’à te connecter. Vos réponses restent entre vous deux.';

  @override
  String get authRateLimited =>
      'Plusieurs codes ont été demandés en peu de temps. Réessaie dans une minute.';

  @override
  String get authProviderFailed =>
      'La connexion n’a pas abouti. Réessaie ou continue avec ton e-mail.';

  @override
  String get authCodeTitle => 'Regarde tes e-mails.';

  @override
  String get authCodeSentTo => 'On a envoyé un code à 6 chiffres à :';

  @override
  String get authCodeFieldLabel => 'Code de connexion à 6 chiffres';

  @override
  String get authCodeWrong =>
      'Ce code n’a pas fonctionné ou a expiré. Tu peux en demander un nouveau.';

  @override
  String get authVerify => 'Valider';

  @override
  String get authResend => 'Envoyer un nouveau code';

  @override
  String authResendIn(int seconds) {
    return 'Nouveau code dans $seconds s';
  }

  @override
  String get authCodeResent => 'On t’a envoyé un nouveau code.';

  @override
  String get authChangeEmail => 'Changer d’e-mail';

  @override
  String get authCodeSpamHint => 'Introuvable ? Jette un œil dans tes spams.';

  @override
  String get onboardingBack => 'Retour';

  @override
  String get onboardingNameTitle => 'Comment t’appelle-t-on ?';

  @override
  String get onboardingNameBody =>
      'Ton prénom suffit. C’est ainsi que ta moitié te verra.';

  @override
  String get onboardingNameHint => 'Ton prénom';

  @override
  String get onboardingUsTitle => 'Depuis quand êtes-vous ensemble ?';

  @override
  String get onboardingUsBody =>
      'Si tu veux, ajoute le jour où tout a commencé : on se souviendra de vos dates importantes. Vous seuls la voyez.';

  @override
  String get onboardingDateLabel => 'Date de début';

  @override
  String get onboardingDatePlaceholder => 'Choisir une date';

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
      other: '$countString jours',
      one: '$countString jour',
      zero: 'Aujourd’hui',
    );
    return '$_temp0';
  }

  @override
  String get onboardingDateSheetTitle => 'Quand est-ce que ça a commencé ?';

  @override
  String get onboardingLongDistance => 'Relation à distance';

  @override
  String get onboardingLongDistanceDetail =>
      'Si vous vivez dans des villes ou des pays différents.';

  @override
  String get onboardingLater => 'Plus tard';

  @override
  String get onboardingConnectTitle =>
      'Maintenant, connectons-vous tous les deux.';

  @override
  String get connectTitle => 'Te connecter à ta moitié';

  @override
  String get connectInviteBody =>
      'Envoie le lien à ta moitié, ou dis-lui simplement le code.';

  @override
  String get connectEnterBody =>
      'Saisis le code à 8 caractères que ta moitié t’a envoyé.';

  @override
  String connectCodeSemantics(String code) {
    return 'Code d’invitation $code';
  }

  @override
  String get connectCopied => 'Copié';

  @override
  String get connectShare => 'Partager le lien';

  @override
  String get connectShareAgain => 'Partager à nouveau';

  @override
  String get connectShareSubject => 'Une invitation sur Atcha HS';

  @override
  String connectShareMessage(String link, String code) {
    return 'Je t’ai laissé une question sur Atcha HS. Réponds aussi et nos réponses s’ouvriront ensemble : $link\nNotre code : $code';
  }

  @override
  String get connectRegenerate => 'Créer un nouveau code';

  @override
  String get connectRegenerated =>
      'Ton nouveau code est prêt. L’ancien ne fonctionne plus.';

  @override
  String get connectCancelInvite => 'Annuler l’invitation';

  @override
  String get connectCancelTitle => 'Annuler cette invitation ?';

  @override
  String get connectCancelBody =>
      'Personne ne pourra plus rejoindre avec ce code. Tu peux en créer un nouveau quand tu veux.';

  @override
  String get connectCancelKeep => 'La garder';

  @override
  String get connectCancelled => 'Invitation annulée.';

  @override
  String get connectNoInvite => 'Tu n’as pas d’invitation en cours.';

  @override
  String get connectCreate => 'Créer un code d’invitation';

  @override
  String get connectViewInvite => 'Voir l’invitation';

  @override
  String get connectCodeFieldLabel => 'Code d’invitation';

  @override
  String connectInvitedYou(String name) {
    return '$name t’a laissé une question.';
  }

  @override
  String get connectInvitedYouAnonymous => 'Quelqu’un t’a laissé une question.';

  @override
  String get connectJoinBody =>
      'Réponds aussi et vos deux réponses s’ouvriront ensemble. Ensuite, une nouvelle question vous attend chaque jour.';

  @override
  String get connectJoin => 'Rejoindre';

  @override
  String get connectOtherCode => 'Saisir un autre code';

  @override
  String get joinProblemInvalidTitle => 'Cette invitation n’est plus valable.';

  @override
  String get joinProblemInvalidBody => 'Tu peux demander un nouveau code.';

  @override
  String get joinProblemMalformedTitle => 'Ce n’est pas un code d’invitation.';

  @override
  String get joinProblemMalformedBody =>
      'Les codes ont 8 caractères et ne contiennent jamais 0, O, 1 ni I. Tu peux vérifier encore une fois ?';

  @override
  String get joinProblemExpiredTitle => 'Cette invitation a expiré.';

  @override
  String get joinAskNewCode => 'Tu peux demander un nouveau code à ta moitié.';

  @override
  String get joinProblemOwnTitle => 'C’est ta propre invitation.';

  @override
  String get joinProblemOwnBody =>
      'Envoie ce code à ta moitié. Vous serez connectés dès qu’elle vous aura rejoints.';

  @override
  String get joinProblemOwnAction => 'Afficher mon invitation';

  @override
  String get joinProblemConnectedTitle => 'Tu es déjà en couple sur l’app.';

  @override
  String get joinProblemConnectedBody =>
      'Pour accepter une nouvelle invitation, mets d’abord fin à ta connexion actuelle dans les Réglages.';

  @override
  String get joinProblemUnavailableTitle =>
      'Ce code appartient à un autre couple.';

  @override
  String get joinProblemRateLimitedTitle => 'Faisons une petite pause.';

  @override
  String get joinProblemRateLimitedBody =>
      'Beaucoup de codes ont été essayés en peu de temps. Réessaie un peu plus tard.';

  @override
  String get joinProblemOfflineTitle => 'Tu es hors ligne.';

  @override
  String get joinProblemOfflineBody => 'Réessaie une fois connecté·e.';

  @override
  String get joinBackToToday => 'Retour à Aujourd’hui';

  @override
  String get joinSignedOutTitle => 'Tu as reçu une invitation.';

  @override
  String get joinSignedOutBody =>
      'Connecte-toi d’abord. Tu verras ensuite qui t’a invité·e et tu pourras rejoindre en un geste.';

  @override
  String get joinSignIn => 'Se connecter';

  @override
  String get joinChecking => 'Vérification de l’invitation';

  @override
  String get connectedTitle => 'Vous êtes connectés.';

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
      other: 'Ensemble depuis $countString jours.',
      one: 'Ensemble depuis $countString jour.',
      zero: 'Votre histoire commence aujourd’hui.',
    );
    return '$_temp0';
  }

  @override
  String get connectedRestoredTitle => 'Votre ancien espace est de retour.';

  @override
  String get connectedRestoredBody =>
      'Tout ce que vous avez rassemblé est là où vous l’aviez laissé.';

  @override
  String connectedPairLabel(String you, String partner) {
    return '$you et $partner';
  }

  @override
  String get settingsTitle => 'Réglages';

  @override
  String get placeholderBody => 'Cette page est en préparation.';

  @override
  String get todayEyebrowToday => 'Aujourd’hui';

  @override
  String get answerToneLight => 'Léger';

  @override
  String get answerToneDeep => 'Profond';

  @override
  String get answerToneFlirty => 'Coquin';

  @override
  String get todayAnswer => 'Répondre';

  @override
  String get todaySoloAnsweredCopy =>
      'Ta réponse est enregistrée. Vous l’ouvrirez ensemble quand ta moitié vous aura rejoints.';

  @override
  String todayPartnerAnsweredCopy(String name) {
    return '$name a répondu. Dès que ta réponse arrive, les deux s’ouvrent ensemble.';
  }

  @override
  String todayAlmostCopy(String name) {
    return '$name a répondu. Dès que ta réponse arrive, les deux s’ouvrent ensemble.';
  }

  @override
  String get todayReveal => 'Ouvrir les réponses';

  @override
  String get todayReact => 'Réagir';

  @override
  String get todayReactedCopy =>
      'C’est tout pour aujourd’hui. Une nouvelle question demain.';

  @override
  String get todayInvite => 'Invite ta moitié';

  @override
  String get todayEmptyTitle => 'La question du jour arrive.';

  @override
  String get todayEmptyBody => 'Elle sera là dans un instant.';

  @override
  String answerPrivacy(String name) {
    return 'Ta réponse reste cachée jusqu’à ce que $name réponde aussi.';
  }

  @override
  String get answerPrivacySolo =>
      'Ta réponse reste cachée jusqu’à ce que ta moitié vous rejoigne et réponde.';

  @override
  String get answerTextHint => 'Écris ce qui te vient…';

  @override
  String get answerWhoMe => 'Moi';

  @override
  String get answerEdit => 'Modifier';

  @override
  String get answerSaveEdit => 'Enregistrer';

  @override
  String get answerDiscardTitle => 'Abandonner les modifications ?';

  @override
  String get answerDiscardBody =>
      'Tes modifications ne seront pas enregistrées ; ta réponse précédente reste telle quelle.';

  @override
  String get answerDiscardConfirm => 'Abandonner';

  @override
  String answerScale(int value, int steps) {
    return '$value/$steps';
  }

  @override
  String answerScaleWithLabel(int value, int steps, String label) {
    return '$value/$steps · $label';
  }

  @override
  String get revealAddNote => 'Ajouter une note';

  @override
  String get openTitle => 'Questions ouvertes';

  @override
  String get openSubtitle =>
      'Des 30 derniers jours : les questions que vous n’avez pas encore ouvertes ensemble.';

  @override
  String openStatusPartner(String name) {
    return '$name a répondu';
  }

  @override
  String get openStatusMine => 'Ta réponse est prête';

  @override
  String get openStatusNone => 'Pas encore de réponse';

  @override
  String get openEmptyTitle => 'Tout est ouvert.';

  @override
  String get openEmptyBody =>
      'Vous avez ouvert ensemble toutes les questions des 30 derniers jours.';

  @override
  String get answerNotFoundTitle => 'Impossible d’ouvrir cette question.';

  @override
  String get answerNotFoundBody =>
      'Le lien est peut-être ancien ou erroné. La question du jour t’attend.';

  @override
  String get todayViewAnswers => 'Voir les réponses';

  @override
  String quoted(String text) {
    return '« $text »';
  }

  @override
  String get playSoloTitle => 'Les jeux, c’est pour vous deux.';

  @override
  String get playSoloMessage =>
      'Quand ta moitié vous aura rejoints, vous pourrez jouer ensemble et voir à quel point vous vous connaissez.';

  @override
  String get playSoloAction => 'Invite ta moitié';

  @override
  String get playStart => 'Jouer';

  @override
  String playRoundSize(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count questions',
      one: '$count question',
    );
    return '$_temp0';
  }

  @override
  String get playLockedPremium => 'Atcha+';

  @override
  String playFreeNote(int count) {
    return 'Avec l’offre gratuite, vous pouvez jouer $count manches par jour.';
  }

  @override
  String get playLoadErrorTitle => 'Impossible de charger les jeux.';

  @override
  String get playModeMatch => 'Accord';

  @override
  String get playModeWho => 'Qui de nous deux';

  @override
  String get gamePackMixed => 'Mélangé';

  @override
  String get gamePackLockedHint => 'Avec Atcha+';

  @override
  String get gameStart => 'Commencer';

  @override
  String get gameFreeLimitAction => 'Voir Atcha+';

  @override
  String get gameInviteAction => 'Invite ta moitié';

  @override
  String get gameNotFoundTitle => 'Ce jeu n’existe plus.';

  @override
  String sessionProgress(int index, int total) {
    return '$index/$total';
  }

  @override
  String sessionProgressSemantics(int index, int total) {
    return 'Question $index sur $total';
  }

  @override
  String get sessionNext => 'Suivant';

  @override
  String get sessionSend => 'Envoyer';

  @override
  String get sessionPrivacy =>
      'Tes réponses restent cachées jusqu’à ce que vous ayez terminé tous les deux.';

  @override
  String get sessionWaitingTitle => 'Ta manche est terminée.';

  @override
  String sessionWaitingBody(String name) {
    return 'C’est au tour de $name. Ensuite, les résultats s’ouvriront pour vous deux.';
  }

  @override
  String sessionPartnerProgress(int done, int total, String name) {
    return '$name · $done/$total';
  }

  @override
  String get sessionBackToPlay => 'Retour à Jouer';

  @override
  String get sessionSending => 'Envoi en cours';

  @override
  String get sessionQueued =>
      'Sera envoyé dès que tu seras de nouveau en ligne';

  @override
  String get sessionPlayAgain => 'Encore une manche';

  @override
  String get sessionNotFoundTitle => 'Impossible d’ouvrir cette manche.';

  @override
  String get sessionNotFoundBody => 'Le lien est peut-être ancien ou erroné.';

  @override
  String get sessionLoadErrorTitle => 'Impossible de charger la manche.';

  @override
  String get commonBack => 'Retour';

  @override
  String get commonSave => 'Enregistrer';

  @override
  String get ideasTitle => 'Idées de rendez-vous';

  @override
  String get ideasLead =>
      'Des petites choses à faire ensemble. À vous de choisir où et quand.';

  @override
  String get ideasPlaceAll => 'Toutes';

  @override
  String get ideasSavedFilter => 'Enregistrées';

  @override
  String get ideasSave => 'Enregistrer';

  @override
  String get ideasSavedState => 'Enregistrée';

  @override
  String get ideasEmptyTitle => 'Aucune idée pour cette sélection.';

  @override
  String get ideasEmptyMessage => 'Retire un filtre pour en voir plus.';

  @override
  String get ideasClearFilters => 'Effacer les filtres';

  @override
  String get ideasSavedEmptyTitle =>
      'Vous n’avez encore enregistré aucune idée.';

  @override
  String get ideasSavedEmptyMessage =>
      'Enregistrez une idée qui vous plaît : vous la verrez tous les deux ici et dans Nous.';

  @override
  String get ideasLoadErrorTitle => 'Impossible de charger les idées.';

  @override
  String get ideasTagEvde => 'À la maison';

  @override
  String get ideasTagDisarida => 'Dehors';

  @override
  String get ideasTagUcretsiz => 'Gratuit';

  @override
  String get ideasTagDusukButce => 'Petit budget';

  @override
  String get ideasTagOrtaButce => 'Budget moyen';

  @override
  String get ideasTagKisa => 'Rapide';

  @override
  String get ideasTagSpontane => 'Spontané';

  @override
  String get ideasTagRomantik => 'Romantique';

  @override
  String get ideasTagEglenceli => 'Fun';

  @override
  String get ideasTagYemek => 'Cuisine';

  @override
  String get ideasTagKultur => 'Culture';

  @override
  String get ideasTagUzakMesafe => 'À distance';

  @override
  String get timelineIdeaSavedByMe => 'Enregistrée par toi';

  @override
  String timelineIdeaSavedByPartner(String name) {
    return 'Enregistrée par $name';
  }

  @override
  String get memoryNewTitle => 'Nouveau souvenir';

  @override
  String get memoryEditTitle => 'Modifier le souvenir';

  @override
  String get memoryFieldTitle => 'Titre';

  @override
  String get memoryTitleHint => 'Notre premier concert';

  @override
  String get memoryFieldDate => 'Quand';

  @override
  String get memoryDateSheetTitle => 'Quand était-ce ?';

  @override
  String get memoryFieldCategory => 'Quel genre de souvenir ?';

  @override
  String get memoryCategoryMoment => 'Moment';

  @override
  String get memoryCategoryOther => 'Autre';

  @override
  String get memoryFieldLocation => 'Lieu (facultatif)';

  @override
  String get memoryLocationHint => 'Au bord de la mer';

  @override
  String get memoryLocationNote =>
      'Seul ce que tu tapes est enregistré ; ta position n’est pas collectée.';

  @override
  String get memoryFieldBody => 'L’histoire (facultatif)';

  @override
  String get memoryBodyHint => 'Ce qui vous reste de ce jour-là…';

  @override
  String get memoryPhotosTitle => 'Photos';

  @override
  String memoryPhotosCount(int count, int max) {
    return '$count/$max';
  }

  @override
  String get memoryAddPhoto => 'Ajouter une photo';

  @override
  String get memoryRemovePhoto => 'Retirer la photo';

  @override
  String get memoryPhotoPrivacy =>
      'Les photos ne sont visibles que par vous deux. Avant l’envoi, on retire la position et les infos de l’appareil.';

  @override
  String get memoryPhotoUploading => 'Envoi en cours';

  @override
  String get memoryPhotoFailed => 'Échec de l’envoi';

  @override
  String get memoryPhotoRetry => 'Réessayer';

  @override
  String get memoryPhotoUnreadable =>
      'Impossible d’ouvrir cette photo. Essaie-en une autre.';

  @override
  String get memoryPhotoTooLarge => 'Cette photo est trop lourde.';

  @override
  String get memoryPhotoPermission =>
      'Atcha HS n’a pas accès à tes photos. Tu peux l’autoriser dans les réglages de ton téléphone.';

  @override
  String memoryPhotosPartialFail(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Souvenir enregistré ; $count photos n’ont pas pu être envoyées.',
      one: 'Souvenir enregistré ; $count photo n’a pas pu être envoyée.',
    );
    return '$_temp0';
  }

  @override
  String get memorySave => 'Enregistrer';

  @override
  String get memoryDone => 'Terminé';

  @override
  String get memorySaved => 'Souvenir enregistré.';

  @override
  String get memoryDiscardTitle => 'Abandonner les modifications ?';

  @override
  String get memoryDiscardBody =>
      'Les modifications non enregistrées seront perdues.';

  @override
  String get memoryDiscardConfirm => 'Abandonner';

  @override
  String get memoryDeleteTitle => 'Supprimer ce souvenir ?';

  @override
  String get memoryDeleteBody =>
      'Il sera supprimé pour vous deux, avec ses photos. C’est définitif.';

  @override
  String get memoryDeleteConfirm => 'Supprimer le souvenir';

  @override
  String get memoryEditAction => 'Modifier';

  @override
  String get memoryDeleteAction => 'Supprimer';

  @override
  String get memoryNotFoundTitle => 'Ce souvenir n’existe plus.';

  @override
  String get memoryNotFoundBody =>
      'Il a peut-être été supprimé ou appartient à un autre espace.';

  @override
  String get memoryLoadErrorTitle => 'Impossible de charger le souvenir.';

  @override
  String memoryPhotoOf(int index) {
    return 'Photo $index';
  }

  @override
  String get datesTitle => 'Dates importantes';

  @override
  String get datesAdd => 'Ajouter une date';

  @override
  String get datesEmptyTitle => 'Pas encore de dates.';

  @override
  String get datesEmptyMessage =>
      'Ajoutez vos anniversaires ou votre premier rendez-vous : à l’approche, vous verrez un petit rappel tout doux.';

  @override
  String get datesKindAnniversary => 'Anniversaire de couple';

  @override
  String get datesKindBirthday => 'Anniversaire';

  @override
  String get datesKindCustom => 'Jour spécial';

  @override
  String get datesEveryYear => 'Chaque année';

  @override
  String get datesOnce => 'Une fois';

  @override
  String get datesToday => 'Aujourd’hui';

  @override
  String get datesTomorrow => 'Demain';

  @override
  String datesInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dans $count jours',
      one: 'dans $count jour',
    );
    return '$_temp0';
  }

  @override
  String datesInWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dans $count semaines',
      one: 'dans $count semaine',
    );
    return '$_temp0';
  }

  @override
  String datesInMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dans $count mois',
    );
    return '$_temp0';
  }

  @override
  String get datesPast => 'Passé';

  @override
  String get datesSheetNew => 'Nouvelle date';

  @override
  String get datesSheetEdit => 'Modifier la date';

  @override
  String get datesFieldTitle => 'Nom';

  @override
  String get datesTitleHint => 'Notre premier rendez-vous';

  @override
  String get datesFieldDate => 'Date';

  @override
  String get datesRecurring => 'Répéter chaque année';

  @override
  String get datesDeleteTitle => 'Supprimer cette date ?';

  @override
  String get datesDeleteBody => 'Elle disparaît de la liste pour vous deux.';

  @override
  String get datesDeleteConfirm => 'Supprimer la date';

  @override
  String get datesLoadErrorTitle => 'Impossible de charger les dates.';

  @override
  String get usAddMemory => 'Ajouter un souvenir';

  @override
  String get usDatesLink => 'Dates importantes';

  @override
  String get datesStoryAnniversary => 'Votre anniversaire de couple';

  @override
  String datesStorySince(String date) {
    return 'Depuis le $date';
  }

  @override
  String get premiumEyebrow => 'Atcha+';

  @override
  String get premiumTitle => 'Encore plus de vous, ensemble.';

  @override
  String get premiumLead =>
      'Souvenirs, Discussion et le jeu de la semaine restent gratuits. Atcha+ ouvre les trois expériences d’Aujourd’hui et tout Explorer pour vous deux.';

  @override
  String get premiumPlansTitle => 'Choisis une offre';

  @override
  String get premiumMonthly => 'Mensuel';

  @override
  String get premiumYearly => 'Annuel';

  @override
  String get premiumContinue => 'Continuer';

  @override
  String get premiumRestore => 'Restaurer les achats';

  @override
  String get premiumTerms =>
      'L’abonnement se renouvelle à la fin de chaque période jusqu’à résiliation. Tu peux le résilier à tout moment dans les réglages de l’App Store ou de Google Play ; il reste actif jusqu’à la fin de la période.';

  @override
  String get premiumStoreUnavailable =>
      'Le store ne répond pas pour le moment. Réessaie dans un instant pour voir les prix.';

  @override
  String get premiumStoreUnavailableShort => 'Store indisponible';

  @override
  String get premiumPending =>
      'Ton paiement est en cours de traitement par le store. Atcha+ se débloquera tout seul une fois confirmé.';

  @override
  String get premiumReceiptInUse =>
      'L’abonnement de ce compte store appartient à un autre compte Atcha HS.';

  @override
  String get premiumInvalid =>
      'L’achat n’a pas pu être vérifié. Si tu as été débité·e, contacte le support.';

  @override
  String get premiumTryLater =>
      'Impossible de vérifier l’achat pour le moment. Si tu as été débité·e, pas d’inquiétude : on réessaiera automatiquement.';

  @override
  String get premiumUnknownError =>
      'L’achat n’a pas pu aboutir. Tu n’as pas été débité·e.';

  @override
  String get premiumNothingToRestore => 'Aucun abonnement à restaurer.';

  @override
  String get premiumActiveTitle => 'Atcha+ est actif.';

  @override
  String get premiumActiveByMe => 'Tu as activé Atcha+ pour vous deux.';

  @override
  String premiumActiveByPartner(String name) {
    return '$name a activé Atcha+ pour vous deux.';
  }

  @override
  String premiumRenews(String date) {
    return 'Renouvellement le $date.';
  }

  @override
  String premiumEnds(String date) {
    return 'Renouvellement désactivé ; actif jusqu’au $date.';
  }

  @override
  String get premiumManage => 'Gérer l’abonnement';

  @override
  String get premiumWelcome => 'Atcha+ est actif pour vous deux.';

  @override
  String get settingsName => 'Ton prénom';

  @override
  String get settingsNameSheet => 'Comment t’appelle-t-on ?';

  @override
  String get settingsStartDate => 'Le jour où vous vous êtes mis ensemble';

  @override
  String get settingsStartDateEmpty => 'Non renseignée';

  @override
  String get settingsLongDistance => 'À distance';

  @override
  String get settingsLongDistanceDetail =>
      'Met en avant les questions et idées pour les couples à distance.';

  @override
  String settingsConnectedWith(String name) {
    return 'Connecté·e avec $name';
  }

  @override
  String get settingsUnlink => 'Se déconnecter du couple';

  @override
  String get settingsUnlinkTitle => 'Tu es sur le point de te déconnecter';

  @override
  String get settingsUnlinkBody =>
      'Votre espace commun se ferme tout de suite pour vous deux : réponses, jeux, souvenirs et photos ne sont plus visibles. Si vous vous reconnectez tous les deux dans les 30 jours, tout revient ; ensuite, tout est supprimé définitivement.';

  @override
  String get settingsUnlinkExportFirst => 'Télécharger d’abord mes données';

  @override
  String get settingsUnlinkConfirmTitle => 'Se déconnecter maintenant ?';

  @override
  String get settingsUnlinkConfirmBody =>
      'Ta moitié perdra aussi l’accès à votre espace commun.';

  @override
  String get settingsUnlinkWord => 'déconnecter';

  @override
  String get settingsUnlinked => 'Déconnecté·e.';

  @override
  String get settingsSectionQuestions => 'Questions';

  @override
  String get settingsFlirty => 'Questions coquines';

  @override
  String get settingsSectionNotifications => 'Notifications';

  @override
  String get settingsPushAllow => 'Autoriser les notifications';

  @override
  String get settingsPushAllowDetail =>
      'On te prévient quand ta moitié répond ou t’écrit. Deux rappels par jour au maximum.';

  @override
  String get settingsPushDenied => 'Notifications désactivées';

  @override
  String get settingsPushDeniedDetail =>
      'Tu peux les activer pour Atcha HS dans les réglages de ton téléphone.';

  @override
  String get settingsPushUnavailable =>
      'Impossible de connecter les notifications';

  @override
  String get settingsPushUnavailableDetail =>
      'Vérifie ta connexion et réessaie. Tes préférences de notification restent enregistrées.';

  @override
  String get settingsNotifReminder => 'Rappels quotidiens';

  @override
  String get settingsPremium => 'Atcha+';

  @override
  String get settingsPremiumOn => 'Actif';

  @override
  String get settingsSectionData => 'Confidentialité et données';

  @override
  String get settingsExport => 'Télécharger mes données';

  @override
  String get settingsExportReady => 'Tes données sont prêtes.';

  @override
  String get settingsSignOut => 'Se déconnecter';

  @override
  String get settingsSignOutTitle => 'Se déconnecter ?';

  @override
  String get settingsSignOutBody =>
      'Rien n’est supprimé ; tout sera là quand tu te reconnecteras.';

  @override
  String get settingsDeleteAccount => 'Supprimer mon compte';

  @override
  String get settingsDeleteTitle => 'Supprimer ton compte ?';

  @override
  String get settingsDeleteBody =>
      'Ton compte et votre espace commun sont supprimés définitivement : réponses, jeux, souvenirs et photos. Ta moitié verra que l’espace a été fermé. Si tu as un abonnement, résilie-le séparément dans les réglages du store. C’est irréversible.';

  @override
  String get settingsDeleteWord => 'supprimer';

  @override
  String get settingsDeleteConfirm => 'Supprimer mon compte définitivement';

  @override
  String get pushPromptTitle => 'On te prévient quand ta moitié répond ?';

  @override
  String get pushPromptBody =>
      'Quand ta moitié répond ou t’écrit, et quand la question du jour est prête. Deux rappels par jour au maximum ; modifiable à tout moment dans les Réglages.';

  @override
  String get pushPromptAllow => 'Activer les notifications';

  @override
  String get pushPromptLater => 'Pas maintenant';

  @override
  String get commonSeeAll => 'Tout voir';

  @override
  String get faceQuestion => 'Question du jour';

  @override
  String get faceWouldYouRather => 'Tu préfères ?';

  @override
  String get faceCheckIn => 'Comment ça va ?';

  @override
  String get faceTinyChallenge => 'Mini-défi';

  @override
  String get faceMemory => 'Un souvenir';

  @override
  String get faceConversation => 'Discussion';

  @override
  String get faceActionPick => 'Fais ton choix';

  @override
  String get faceActionCheckIn => 'Indique où tu en es';

  @override
  String get faceActionChallenge => 'Fait, je raconte';

  @override
  String get faceActionMemory => 'Raconte';

  @override
  String get faceOr => 'ou';

  @override
  String get faceChallengeThen => 'Puis écris';

  @override
  String get faceConversationHint =>
      'Écrivez d’abord, puis parlez-en face à face.';

  @override
  String todayGreeting(String greeting, String name) {
    return '$greeting, $name';
  }

  @override
  String get todayGreetingMorning => 'Bonjour';

  @override
  String get todayGreetingDay => 'Bonjour';

  @override
  String get todayGreetingEvening => 'Bonsoir';

  @override
  String get todayGreetingNight => 'Bonne nuit';

  @override
  String get presenceNeither => 'Vous attend tous les deux';

  @override
  String presencePartnerAnswered(String name) {
    return '$name a répondu, à toi';
  }

  @override
  String presenceYouAnswered(String name) {
    return 'S’ouvre dès que $name répond';
  }

  @override
  String get presenceAlmost =>
      'La tienne arrive ; ensuite, les deux s’ouvrent ensemble';

  @override
  String get presenceBoth =>
      'Vous avez répondu tous les deux. Ouvrez-les ensemble.';

  @override
  String get presenceRevealed =>
      'Les réponses sont ouvertes. Laisse une réaction.';

  @override
  String get presenceSolo =>
      'Vous l’ouvrirez ensemble quand ta moitié vous aura rejoints';

  @override
  String get presenceSoloSealed =>
      'Scellée ; vous l’ouvrirez ensemble quand ta moitié vous aura rejoints';

  @override
  String get sealedYours => 'Ta réponse est scellée';

  @override
  String sealedTheirs(String name) {
    return '$name a scellé sa réponse';
  }

  @override
  String get voicesSame => 'Même choix';

  @override
  String get voicesDiffer => 'Choix différents';

  @override
  String get revealSave => 'Enregistrer';

  @override
  String get revealSaved => 'Enregistré';

  @override
  String get roundOr => 'ou';

  @override
  String roundPartnerNotStarted(String name) {
    return '$name n’a pas encore commencé';
  }

  @override
  String roundPartnerProgress(int done, int total, String name) {
    return '$name · $done/$total';
  }

  @override
  String roundPartnerDone(String name) {
    return '$name a terminé et t’attend';
  }

  @override
  String get roundStepYou => 'Ta réponse';

  @override
  String get roundTotHint =>
      'Touche ou glisse ; on passe à la suite dès que tu choisis';

  @override
  String get roundWhoHint => 'Choisis l’un de vous deux';

  @override
  String get roundFlagAsk => 'Pour toi, c’est quoi ?';

  @override
  String roundScenarioEyebrow(int index) {
    return 'Scénario $index';
  }

  @override
  String get roundScenarioYou => 'Que ferais-tu ?';

  @override
  String roundSealedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count réponses scellées',
      one: '$count réponse scellée',
    );
    return '$_temp0';
  }

  @override
  String get roundSealedNote =>
      'Elles s’ouvrent quand vous avez fini tous les deux.';

  @override
  String get deckOpen => 'Retourner la carte';

  @override
  String get deckNext => 'Carte suivante';

  @override
  String get deckToSummary => 'Qu’avons-nous découvert ?';

  @override
  String get scalePickHint => 'Choisis le point le plus proche de toi';

  @override
  String get scaleMiddle => 'Pile au milieu';

  @override
  String get answerSeal => 'Sceller et envoyer';

  @override
  String get lockedYourCopy => 'Ta réponse';

  @override
  String get readyMoment => 'Les deux enveloppes sont là.';

  @override
  String get readyLead =>
      'Vous avez répondu tous les deux. Ouvrez-les ensemble, au même moment si vous êtes côte à côte.';

  @override
  String get askTitle => 'Pose ta propre question';

  @override
  String get introHowTitle => 'Comment ça marche';

  @override
  String introWithPartner(String name) {
    return 'Avec $name';
  }

  @override
  String get introSecret =>
      'Ton choix reste caché ; ensuite, c’est au tour de ta moitié.';

  @override
  String get introTot1 =>
      'Manche rapide : touche ou glisse, et on passe à la suite.';

  @override
  String get introWho2 => 'Allez-vous désigner la même personne ?';

  @override
  String get introFlags2 => 'Rouge ou vert ? Plante ton drapeau.';

  @override
  String get gamePackMixedShort => 'Un peu de tout';

  @override
  String get introStepYouAnswer => 'Tu réponds';

  @override
  String get introStepYouPick => 'Tu choisis';

  @override
  String introStepThenPartner(String name) {
    return 'Puis $name';
  }

  @override
  String get introStepReveal => 'Ouvrez ensemble';

  @override
  String get askLead =>
      'Écris ce que tu as envie de savoir. Ouvrez les réponses une fois que vous avez répondu tous les deux.';

  @override
  String get askText => 'Réponse écrite';

  @override
  String get askChoice => 'Choix';

  @override
  String get askBinary => 'L’un ou l’autre';

  @override
  String askOption(int number) {
    return 'Option $number';
  }

  @override
  String get askAddOption => 'Ajouter une option';

  @override
  String get askRemoveOption => 'Retirer la dernière option';

  @override
  String get askSend => 'Envoyer la question';

  @override
  String get askRecent => 'Vos questions';

  @override
  String get askEmpty => 'La première question, c’est toi.';

  @override
  String get askInvalid =>
      'Vérifie ta question et les options. Chaque option doit être différente.';

  @override
  String get askPartnerRequired =>
      'Connecte-toi d’abord à ta moitié pour partager cette question.';

  @override
  String get askPremium => 'Poser vos propres questions fait partie d’Atcha+.';

  @override
  String get askExplorePremium => 'Voir Atcha+';

  @override
  String get askYourTurn => 'À toi';

  @override
  String get askWaiting => 'En attente de la réponse de ta moitié';

  @override
  String get askRevealed => 'Ouverte ensemble';

  @override
  String get savedTitle => 'Enregistrées';

  @override
  String get savedLead => 'Les réponses que vous voulez garder ensemble.';

  @override
  String get savedEmptyTitle => 'Une place pour vos préférées.';

  @override
  String get savedEmptyBody =>
      'Touche le marque-page sur une réponse ouverte. Vos deux réponses restent ensemble ici.';

  @override
  String get savedMore => 'Afficher plus';

  @override
  String get todayTogetherTitle => 'Un peu plus de nous';

  @override
  String get playHubGuidesTitle => 'Parcours';

  @override
  String get playHubGuidesSubtitle => 'Sans se presser, pas à pas, ensemble';

  @override
  String get playHubIdeasSubtitle => 'Des petites choses à faire ensemble';

  @override
  String playHubIdeasMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count idées',
      one: '+$count idée',
    );
    return '$_temp0';
  }

  @override
  String get playHubAskTitle => 'Pose ta propre question';

  @override
  String get playHubAskBody =>
      'Écris la question qui te trotte dans la tête. Elle s’ouvre quand vous avez répondu tous les deux.';

  @override
  String get playHubSoloEyebrow => 'D’abord, invite';

  @override
  String get guideCategoryConversation => 'Discussion';

  @override
  String get guideCategoryAppreciation => 'Gratitude';

  @override
  String get guideCategoryCommunication => 'Communication';

  @override
  String get guideCategoryTrust => 'Confiance';

  @override
  String get guideCategoryRepair => 'Réconciliation';

  @override
  String get guideCategoryRitual => 'Rituel';

  @override
  String guideMinutes(int count) {
    return '$count min';
  }

  @override
  String guideStepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count étapes',
      one: '$count étape',
    );
    return '$_temp0';
  }

  @override
  String get guideCompletedBadge => 'Terminé';

  @override
  String get guideInProgressBadge => 'En cours';

  @override
  String get guidesTitle => 'Parcours';

  @override
  String get guidesLead =>
      'De courtes discussions et de petits rituels à faire ensemble, sans se presser. Chacun dure 5 à 15 minutes.';

  @override
  String get guidesFeaturedEyebrow => 'Pour ce soir';

  @override
  String get guidesContinueEyebrow => 'Reprendre là où vous étiez';

  @override
  String get guidesLoadErrorTitle => 'Impossible de charger les parcours.';

  @override
  String get guidesEmptyTitle => 'Pas encore de parcours.';

  @override
  String get guidesEmptyMessage =>
      'Les nouveaux parcours apparaîtront ici au fur et à mesure.';

  @override
  String get guideStepsTitle => 'Étapes';

  @override
  String get guideStepRead => 'Lisez ensemble';

  @override
  String get guideStepTogether => 'Faites-le ensemble';

  @override
  String get guideStepAnswer => 'Répondez tous les deux';

  @override
  String get guideStepAnswerHint =>
      'Les réponses s’ouvrent une fois que vous avez écrit tous les deux.';

  @override
  String get guideStart => 'Commencer le parcours';

  @override
  String get guideContinue => 'Continuer';

  @override
  String get guideUnlock => 'Débloquer avec Atcha+';

  @override
  String get guideLockedNote =>
      'Les parcours se débloquent avec Atcha+ : de dire merci à l’après-dispute, tous.';

  @override
  String get guideToneTitle => 'Les questions coquines sont désactivées.';

  @override
  String get guideToneMessage =>
      'Ce parcours est masqué parce que l’un de vous l’a désactivé dans les Réglages. S’il est activé pour vous deux, il réapparaît.';

  @override
  String get guideToneAction => 'Aller aux Réglages';

  @override
  String get guideNotFoundTitle => 'Ce parcours n’existe plus.';

  @override
  String get guideLoadErrorTitle => 'Impossible de charger le parcours.';

  @override
  String get guideBackToGuides => 'Retour aux parcours';

  @override
  String guideSessionProgress(int index, int total) {
    return '$index/$total';
  }

  @override
  String guideSessionProgressSemantics(int index, int total) {
    return 'Étape $index sur $total';
  }

  @override
  String get guideReadEyebrow => 'Lisez';

  @override
  String get guideTogetherEyebrow => 'Ensemble';

  @override
  String get guideAnswerEyebrow => 'Juste ta réponse';

  @override
  String get guideNext => 'Suivant';

  @override
  String get guideFinish => 'Terminer';

  @override
  String get guideTimerStart => 'Lancer le minuteur';

  @override
  String get guideTimerPause => 'Pause';

  @override
  String get guideTimerResume => 'Reprendre';

  @override
  String get guideTimerDone => 'C’est l’heure';

  @override
  String guideTimerSemantics(String time) {
    return 'Temps restant $time';
  }

  @override
  String get guideSealedTitle => 'Ta réponse est scellée.';

  @override
  String guideSealedBody(String name) {
    return 'Quand $name répondra, vous la verrez tous les deux. En attendant, tu peux continuer.';
  }

  @override
  String get guideReadyTitle => 'Vous avez répondu tous les deux.';

  @override
  String get guideReadyBody =>
      'Ouvrez les réponses ensemble quand vous êtes prêts.';

  @override
  String get guideReveal => 'Ouvrir les réponses';

  @override
  String get guideSave => 'Enregistrer';

  @override
  String get guideSaved => 'Enregistré';

  @override
  String get guideDoneTitle => 'Vous l’avez terminé ensemble.';

  @override
  String guideDoneBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count réponses ouvertes ensemble. Ce que vous avez enregistré vous attend dans Nous.',
      one:
          '$count réponse ouverte ensemble. Ce que vous avez enregistré vous attend dans Nous.',
    );
    return '$_temp0';
  }

  @override
  String get guideWaitingTitle => 'Ta part est faite.';

  @override
  String guideWaitingBody(String name) {
    return 'Quand $name aura terminé, les réponses s’ouvriront pour vous deux.';
  }

  @override
  String guidePartnerProgress(String name, int done, int total) {
    return '$name · $done/$total';
  }

  @override
  String get guideBackToPlay => 'Retour à Jouer';

  @override
  String get guideAnswersTitle => 'Vos réponses';

  @override
  String get themesTitle => 'Thèmes';

  @override
  String get themesLead =>
      'Choisissez un thème et explorez-le de plus près avec des jeux et des parcours.';

  @override
  String get themesLoadErrorTitle => 'Impossible de charger les thèmes.';

  @override
  String get themePlayAsTitle => 'Jouez ce thème en';

  @override
  String get themeFullRound => 'Manche complète';

  @override
  String get themeShortRound => 'Manche courte';

  @override
  String get themeGuidesTitle => 'Parcours de ce thème';

  @override
  String get themeLockedTitle => 'Ce thème fait partie d’Atcha+.';

  @override
  String get themeLockedBody =>
      'Avec Atcha+, tous les thèmes, jeux et parcours s’ouvrent pour vous deux.';

  @override
  String get themeNotFoundTitle => 'Ce thème n’existe plus.';

  @override
  String get gameLimitTitle => 'C’est tout pour aujourd’hui.';

  @override
  String get ideasFeaturedEyebrow => 'Pour cette semaine';

  @override
  String get ideasShortShelf => 'Court et doux';

  @override
  String get ideasShortShelfSubtitle => 'Moins d’une heure';

  @override
  String get ideasSavedShelf => 'Vos idées enregistrées';

  @override
  String get ideasAllTitle => 'Toutes les idées';

  @override
  String ideasResultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count idées',
      one: '$count idée',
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
  String get ideasBudgetFree => 'Gratuit';

  @override
  String get ideasBudgetLow => 'Petit budget';

  @override
  String get ideasBudgetMid => 'Budget moyen';

  @override
  String ideasLockedTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count idées de plus avec Atcha+',
      one: 'Une idée de plus avec Atcha+',
    );
    return '$_temp0';
  }

  @override
  String get ideasLockedBody =>
      'Des escapades du week-end aux surprises à la maison.';

  @override
  String ideasSaveSemantics(String title) {
    return 'Enregistrer : $title';
  }

  @override
  String ideasUnsaveSemantics(String title) {
    return 'Enregistrée : $title. Touche pour retirer.';
  }

  @override
  String get ideasFiltersLabel => 'Filtres';

  @override
  String askFor(String name) {
    return 'Pour $name';
  }

  @override
  String get askFormatLabel => 'Comment allez-vous répondre ?';

  @override
  String get askLockedSample =>
      'Quand tu nous imagines vieillir ensemble, qu’est-ce qui te vient en premier ?';

  @override
  String get askAskedByYou => 'Ta question';

  @override
  String askAskedByPartner(String name) {
    return 'Question de $name';
  }

  @override
  String get askSoloLead =>
      'Quand ta moitié vous aura rejoints, les questions feront l’aller-retour entre vous deux.';

  @override
  String get memoriesTitle => 'Votre historique';

  @override
  String memoriesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count souvenirs',
      one: '$count souvenir',
    );
    return '$_temp0';
  }

  @override
  String memoriesPhotoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
      one: '$count photo',
    );
    return '$_temp0';
  }

  @override
  String get memoriesOnlyYou => 'Visibles par vous deux seulement';

  @override
  String get memoriesAdd => 'Ajouter un souvenir';

  @override
  String get memoriesEmptyTitle => 'Gardez ensemble votre premier souvenir.';

  @override
  String get memoriesEmptyBody =>
      'Une photo, quelques lignes, une petite journée. Tout ce que vous gardez ici n’est visible que par vous deux.';

  @override
  String get memoriesEmptyAction => 'Ajouter votre premier souvenir';

  @override
  String get memoriesLoadErrorTitle => 'Impossible de charger vos souvenirs.';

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
    return 'Photo $index sur $total';
  }

  @override
  String memoryStorySignature(String name) {
    return '— $name';
  }

  @override
  String get memoryOpenPhotos => 'Ouvrir les photos en plein écran';

  @override
  String usSinceDate(String date) {
    return 'Depuis le $date';
  }

  @override
  String get usUpcomingTitle => 'Bientôt';

  @override
  String get usDatesEmptyTitle => 'Des jours à ne pas oublier';

  @override
  String get usDatesEmptyBody =>
      'Ajoutez les anniversaires, votre anniversaire de couple et vos jours à vous. Ils apparaîtront ici à l’approche.';

  @override
  String get usDatesEmptyAction => 'Ajouter une date';

  @override
  String get usDateAdd => 'Nouvelle date';

  @override
  String usCountdownDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'jours',
      one: 'jour',
    );
    return '$_temp0';
  }

  @override
  String usCountdownMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'mois',
    );
    return '$_temp0';
  }

  @override
  String usCountdownSemantics(String title, String date, String distance) {
    return '$title, $date, $distance';
  }

  @override
  String get usMemoriesEmptyTitle => 'Votre premier souvenir vivra ici';

  @override
  String get usMemoriesEmptyBody =>
      'Une photo, un lieu, une phrase. Ce que vous gardez n’est visible que par vous deux.';

  @override
  String usInsightsAnsweredLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'questions répondues ensemble',
      one: 'question répondue ensemble',
    );
    return '$_temp0';
  }

  @override
  String get usInsightsEarly =>
      'Répondez encore à quelques questions ensemble et de petites notes sur vous deux apparaîtront ici.';

  @override
  String get timelineGuide => 'Parcours';

  @override
  String get timelineAsk => 'Votre propre question';

  @override
  String insightsMonthDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ce mois-ci, vous avez répondu tous les deux $count jours.',
      one: 'Ce mois-ci, vous avez répondu tous les deux $count jour.',
      zero: 'La première réponse commune du mois vous attend.',
    );
    return '$_temp0';
  }

  @override
  String insightsThemesThisMonth(String pack) {
    return 'Ce mois-ci, vous avez surtout parlé de $pack.';
  }

  @override
  String insightsLearnedSentence(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vous avez appris $count nouvelles choses l’un sur l’autre.',
      one: 'Vous avez appris $count nouvelle chose l’un sur l’autre.',
    );
    return '$_temp0';
  }

  @override
  String get savedUnsave => 'Retirer des enregistrées';

  @override
  String get savedRemoved => 'Retirée des enregistrées.';

  @override
  String get savedUndo => 'Annuler';

  @override
  String savedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count réponses',
      one: '$count réponse',
    );
    return '$_temp0';
  }

  @override
  String get savedOpen => 'Ouvrir les réponses';

  @override
  String get datesAnniversaryHint =>
      'La date de début se trouve dans les Réglages';

  @override
  String datesDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'jours',
      one: 'jour',
    );
    return '$_temp0';
  }

  @override
  String get datesFieldKind => 'Quel genre de jour ?';

  @override
  String get datesLater => 'Plus tard';

  @override
  String get datesNextUp => 'Prochain';

  @override
  String get datesPastSection => 'Passées';

  @override
  String get datesRecurringHint =>
      'Désactivé, on ne s’en souvient qu’une fois.';

  @override
  String get datesThisMonth => 'Ce mois-ci';

  @override
  String get datesTodayCheer => 'Aujourd’hui, c’est votre jour.';

  @override
  String datesYearCount(int count) {
    return 'Année $count';
  }

  @override
  String welcomePage(int page, int total) {
    return 'Histoire $page sur $total';
  }

  @override
  String get lockedWaitEyebrow => 'En attendant';

  @override
  String get lockedWaitPlayTitle => 'Un jeu à deux';

  @override
  String get lockedWaitPlayBody =>
      'Lance une petite manche ; ta moitié jouera quand ce sera son tour.';

  @override
  String get lockedWaitMemoryTitle => 'Ajoute un souvenir';

  @override
  String get lockedWaitMemoryBody =>
      'Qu’une photo d’aujourd’hui reste dans votre histoire.';

  @override
  String get premiumForBoth => 'Un seul abonnement, pour vous deux.';

  @override
  String premiumForBothDetail(String name) {
    return 'Rien de plus à payer pour $name.';
  }

  @override
  String get premiumForBothSolo =>
      'Quand ta moitié vous rejoindra, ce sera débloqué pour elle aussi.';

  @override
  String get premiumFeaturesTitle => 'Avec Atcha+';

  @override
  String get premiumFeatIdeas => 'Toutes les idées de rendez-vous';

  @override
  String get premiumFeatIdeasDetail => 'À la maison, dehors ou à distance';

  @override
  String get premiumMonthlyDetail => 'Renouvelé chaque mois';

  @override
  String get premiumYearlyDetail => 'Renouvelé une fois par an';

  @override
  String get premiumPendingTitle => 'En attente de validation';

  @override
  String get premiumErrorTitle => 'L’achat n’a pas abouti';

  @override
  String get premiumRestoreTitle => 'Aucun abonnement trouvé';

  @override
  String get premiumSuccessEyebrow => 'Bienvenue';

  @override
  String get premiumActiveUnlocked => 'Ouvert pour vous deux';

  @override
  String premiumActiveManagedBy(String name) {
    return '$name gère l’abonnement.';
  }

  @override
  String get settingsHeaderEdit => 'Modifier ton profil';

  @override
  String settingsCoupleNames(String you, String partner) {
    return '$you & $partner';
  }

  @override
  String get settingsSectionRelationship => 'Votre relation';

  @override
  String get settingsSectionAccount => 'Compte';

  @override
  String get settingsNotifSummaryAsk => 'Pas encore autorisées';

  @override
  String get settingsFlirtyExplain =>
      'Ton choix reste privé. Si l’un de vous les désactive, les questions coquines s’arrêtent pour vous deux.';

  @override
  String get settingsFlirtyYou => 'Toi';

  @override
  String get settingsFlirtyStateOn => 'Activées';

  @override
  String get settingsFlirtyStateOff => 'Désactivées';

  @override
  String get settingsFlirtyStateHidden => 'Privé';

  @override
  String get settingsLicenses => 'Licences et remerciements';

  @override
  String get settingsLicensesDetail => 'Polices, illustrations et open source';

  @override
  String get settingsPremiumTeaser =>
      'Les trois d’Aujourd’hui, tous les jeux et parcours';

  @override
  String get settingsPremiumActiveDetail => 'Ouvert pour vous deux';

  @override
  String get profileTitle => 'Ton profil';

  @override
  String get profileAddPhoto => 'Ajouter une photo';

  @override
  String get profileChangePhoto => 'Changer de photo';

  @override
  String get profileRemovePhoto => 'Retirer la photo';

  @override
  String profilePhotoPrivacy(String name) {
    return 'Seul·e $name peut voir ta photo.';
  }

  @override
  String get profilePhotoPrivacySolo => 'Seule ta moitié verra ta photo.';

  @override
  String get profilePhotoClean =>
      'La position et les autres infos cachées sont retirées de la photo avant l’envoi.';

  @override
  String get profileUploading => 'Envoi de la photo…';

  @override
  String get profilePhotoUpdated => 'Ta photo est à jour.';

  @override
  String get profilePhotoRemoved => 'Ta photo a été retirée.';

  @override
  String get profilePhotoDenied =>
      'Atcha HS n’a pas accès à tes photos. Tu peux l’autoriser dans les réglages de ton téléphone.';

  @override
  String get profilePhotoUnreadable =>
      'Impossible d’ouvrir cette photo. Essaie-en une autre.';

  @override
  String get profilePhotoTooLarge =>
      'Cette photo est trop lourde. Essaie-en une plus petite.';

  @override
  String get profileRemoveTitle => 'Retirer ta photo ?';

  @override
  String get profileRemoveBody => 'Ton initiale s’affichera à la place.';

  @override
  String get profileRemoveConfirm => 'Retirer';

  @override
  String get profilePhotoLabel => 'Ta photo de profil';

  @override
  String get profileEditPhotoLabel => 'Modifier ta photo';

  @override
  String get profileSectionAbout => 'À propos de toi';

  @override
  String get notifLead =>
      'Seulement ce qui compte pour vous deux. Le reste reste silencieux.';

  @override
  String get notifGrantedTitle => 'Activées sur ce téléphone';

  @override
  String get notifGrantedDetail =>
      'Choisis ci-dessous celles que tu veux recevoir.';

  @override
  String get notifDeniedNote =>
      'Ces choix attendent que tu autorises les notifications sur le téléphone.';

  @override
  String get pushPromptEyebrow => 'Réponses dévoilées';

  @override
  String get connectedNextEyebrow => 'Ce qui vous attend maintenant';

  @override
  String get connectedNextDaily =>
      'La question du jour vous attend tous les deux';

  @override
  String get connectedNextPlay => 'Les jeux à deux sont ouverts';

  @override
  String get connectedNextUs =>
      'Vos souvenirs et vos dates se rassembleront dans Nous';

  @override
  String get settingsSectionAppearance => 'Apparence';

  @override
  String get settingsThemeRed => 'Bordeaux';

  @override
  String get settingsThemeRedDetail => 'Vin du soir, rose et ivoire';

  @override
  String get settingsThemeYellow => 'Soleil';

  @override
  String get settingsThemeYellowDetail => 'Miel, pêche et crème';

  @override
  String get settingsThemeNote => 'Change seulement sur cet appareil.';

  @override
  String get legalPrivacy => 'Politique de confidentialité';

  @override
  String get legalTerms => 'Conditions d’utilisation';

  @override
  String get connectedSharedSpace => 'Vous partagez désormais le même espace.';

  @override
  String get authServerFailed =>
      'Impossible d’envoyer le code pour le moment. Réessaie dans quelques minutes.';

  @override
  String get gameStartMixed => 'Lancer en mélangé';

  @override
  String gameStartWithTheme(String theme) {
    return 'Lancer · $theme';
  }

  @override
  String get gameThemeOptional => 'Thème';

  @override
  String get premiumPrivateBeta => 'Accès bêta privé';

  @override
  String get navExplore => 'Explorer';

  @override
  String get navDiscuss => 'Parler';

  @override
  String get navTimeline => 'Historique';

  @override
  String reactionChipSemantics(String emoji, int count, String who) {
    return '$emoji, $count : $who';
  }

  @override
  String get reactionAdd => 'Ajouter une réaction';

  @override
  String get reactionPickerTitle => 'Choisis une réaction';

  @override
  String get reactionTypeHint => 'Tape n’importe quel autre emoji';

  @override
  String get reactionGroupLove => 'Amour';

  @override
  String get reactionGroupLaugh => 'Rires';

  @override
  String get reactionGroupFeel => 'Émotions';

  @override
  String get reactionGroupThink => 'Pensif';

  @override
  String get reactionGroupHands => 'Mains';

  @override
  String get reactionGroupParty => 'Fête';

  @override
  String get reactionGroupThings => 'Petites choses';

  @override
  String get discussNotFoundTitle => 'Cette discussion n’est plus là';

  @override
  String get discussNotFoundBody =>
      'Elle a peut-être été retirée ou ne fait plus partie de votre espace commun.';

  @override
  String get discussAnswerFirst =>
      'Réponds d’abord. Ensuite, tu verras ici vos deux réponses et votre discussion.';

  @override
  String get discussAnswerAction => 'Répondre';

  @override
  String get discussKindDaily => 'Question du jour';

  @override
  String get discussKindCustom => 'Votre question';

  @override
  String get discussKindGuide => 'Parcours';

  @override
  String get discussKindQuiz => 'Quiz';

  @override
  String get discussKindGame => 'Jeu';

  @override
  String discussPartnerPending(String name) {
    return '$name n’a pas encore répondu';
  }

  @override
  String get discussPartnerPendingShort => 'en attente';

  @override
  String get discussSame => 'Vous êtes sur la même longueur d’onde';

  @override
  String get discussDifferent => 'Choix différents';

  @override
  String get discussThreadEmpty => 'Personne n’a encore écrit. Lance-toi.';

  @override
  String get discussToday => 'Aujourd’hui';

  @override
  String get discussYesterday => 'Hier';

  @override
  String get discussThreadLabel => 'Discussion';

  @override
  String get discussRetry => 'Renvoyer';

  @override
  String get discussFailedRetry => 'Non envoyé · Réessayer';

  @override
  String get discussSending => 'Envoi…';

  @override
  String get discussSend => 'Envoyer';

  @override
  String get discussSaved => 'Enregistrées';

  @override
  String get discussSubtitle =>
      'Ce à quoi vous avez répondu ensemble, et ce que vous en avez dit.';

  @override
  String get discussFilterAll => 'Tout';

  @override
  String get discussFilterQuestions => 'Questions';

  @override
  String get discussFilterQuizzes => 'Quiz';

  @override
  String get discussFilterGames => 'Jeux';

  @override
  String get discussEmptyTitle => 'Rien ici pour l’instant';

  @override
  String get discussEmptyBody =>
      'Répondez à la question du jour : elle apparaîtra ici, prête à en parler.';

  @override
  String get discussEmptyFilteredBody => 'Rien de ce type pour l’instant.';

  @override
  String discussMessageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count messages',
      one: '$count message',
    );
    return '$_temp0';
  }

  @override
  String get todayQuizLabel => 'Quiz du jour';

  @override
  String get todayGameLabel => 'Jeu du jour';

  @override
  String todayRoundWaiting(String name) {
    return 'En attente de $name';
  }

  @override
  String get todayRoundDone => 'Résultats ouverts';

  @override
  String get todayRoundNeedsPartner =>
      'Quand ta moitié vous aura rejoints, un quiz et un jeu vous attendront ici chaque jour.';

  @override
  String get todayRoundNone =>
      'Rien n’a pu être préparé aujourd’hui. Il y a plus dans Explorer.';

  @override
  String get introSideBySide =>
      'Chacun répond pour soi ; à la fin, vous voyez tout côte à côte.';

  @override
  String get exploreQuizzesTitle => 'Quiz';

  @override
  String get exploreQuizzesSubtitle =>
      'Cinq questions chacun. À la fin, vos réponses côte à côte.';

  @override
  String get exploreGamesTitle => 'Jeux';

  @override
  String get exploreGamesSubtitle =>
      'Cinq choix rapides. Serez-vous du même côté ?';

  @override
  String get bizPremiumTitle => 'Atcha+';

  @override
  String get bizPremiumActive => 'Actif pour vous deux.';

  @override
  String get bizPremiumUpsell => 'Les trois d’Aujourd’hui, tout Explorer.';

  @override
  String get todayQuestionLabel => 'Question du jour';

  @override
  String get roundPrevious => 'Précédent';

  @override
  String get roundSkip => 'Passer';

  @override
  String get roundFinish => 'Terminer';

  @override
  String get roundSkippedTitle => 'Certaines questions sont sans réponse';

  @override
  String roundSkippedBody(int count) {
    return 'Tu as passé $count questions. Terminer quand même ?';
  }

  @override
  String get roundReturn => 'Revenir';

  @override
  String get memoryConversation => 'Parlez de ce souvenir';

  @override
  String get settingsNotifMessages => 'Messages';

  @override
  String get settingsNotifMemories => 'Souvenirs';

  @override
  String get settingsNotifReactions => 'Réactions';

  @override
  String get discussOlderMessages => 'Messages précédents';

  @override
  String get memoriesOlder => 'Souvenirs précédents';

  @override
  String get messageComposerHint => 'Écris un message…';

  @override
  String todayQuizInvitation(String topic) {
    return '$topic · Petites découvertes';
  }

  @override
  String todayGameInvitation(String topic) {
    return '$topic · Suis ton cœur';
  }

  @override
  String get settingsNotifReminderHour => 'Heure du rappel';

  @override
  String settingsNotifReminderAt(String hour) {
    return '$hour h';
  }

  @override
  String get waitingRoomTitle => 'Ta part est faite';

  @override
  String waitingRoomBody(String name) {
    return 'Quand $name vous rejoindra, vos réponses s’ouvriront ensemble. En attendant :';
  }

  @override
  String get waitingRoomBodyAnonymous =>
      'Quand ta moitié vous rejoindra, vos réponses s’ouvriront ensemble. En attendant :';

  @override
  String get waitingRoomAnswerFirst =>
      'Laisse d’abord ta réponse à la question du jour ; elle s’ouvrira avec celle de ta moitié quand elle vous rejoindra.';

  @override
  String get waitingRoomShare => 'Partager ton invitation';

  @override
  String get waitingRoomIdea => 'Enregistrer une idée de rendez-vous';

  @override
  String get waitingRoomDate =>
      'Ajouter votre date de début ou un jour spécial';

  @override
  String get dailySkip => 'Passer cette question';

  @override
  String get dailySkipTitle => 'On passe celle-ci ?';

  @override
  String get dailySkipBody =>
      'Une nouvelle question prend sa place pour vous deux. Vous pouvez passer une question par jour.';

  @override
  String get dailySkipAnother => 'Afficher une autre question';

  @override
  String get dailySkipNotForUs => 'Pas pour nous';

  @override
  String get dailySkipNotForUsDetail =>
      'Elle ne vous reviendra plus, et notre équipe contenu en sera informée.';

  @override
  String get failureAlreadyAnswered =>
      'Quelqu’un a déjà répondu à cette question, impossible de la passer.';

  @override
  String get failureSkipLimit =>
      'Vous avez déjà passé une question aujourd’hui. Une nouvelle arrive demain.';

  @override
  String get failureNotToday =>
      'Ce n’est plus la question du jour. Actualise la page.';

  @override
  String get failureQuestionChanged =>
      'La question du jour vient de changer. Reviens en arrière pour voir la nouvelle.';

  @override
  String get whyTitle => 'Pourquoi cette question ?';

  @override
  String whyConstructBody(String construct) {
    String _temp0 = intl.Intl.selectLogic(construct, {
      'curiosity':
          'Une petite question curieuse pour réapprendre à vous connaître.',
      'self_disclosure': 'Partager un petit morceau de toi ; quand c’est réciproque, ça peut rapprocher.',
      'responsiveness': 'Ce qui compte, c’est moins la réponse que la façon dont elle est accueillie : être écouté·e et compris·e.',
      'capitalization': 'Fêter ensemble une bonne chose rend les beaux moments plus visibles.',
      'appreciation':
          'Mettre des mots sur les petites attentions que tu remarques.',
      'self_expansion':
          'Imaginer ou essayer ensemble des choses nouvelles et excitantes.',
      'repair':
          'Parler de la façon dont vous vous retrouvez après une tension.',
      'shared_meaning': 'Parler de vos rêves, de vos rituels et de ce qui fait votre « nous ».',
      'family_boundaries':
          'Parler du « nous » que vous construisez entre deux familles.',
      'play': 'Rire et s’amuser ensemble fait aussi partie d’une relation.',
      'sexual_communication':
          'Pouvoir parler d’intimité avec aisance et respect.',
      'other':
          'Une petite question curieuse pour réapprendre à vous connaître.',
    });
    return '$_temp0';
  }

  @override
  String get whyNoEvidence =>
      'Nous n’avons pas relié cette question à une étude ; elle est là pour discuter et se faire plaisir.';

  @override
  String revealBridge(String followup) {
    String _temp0 = intl.Intl.selectLogic(followup, {
      'capitalize':
          'Savourez la bonne nouvelle : quel a été le meilleur moment ?',
      'validate': 'Avant de résoudre quoi que ce soit : dis en une phrase ce que tu as compris.',
      'curiosity': 'Curieux·se de savoir pourquoi ce choix ?',
      'action': 'Envie d’en faire un petit pas cette semaine ?',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get microUnderstood => 'Je te comprends';

  @override
  String get microDidntKnow => 'Je ne le savais pas';

  @override
  String get microCurious => 'Dis-m’en plus';

  @override
  String get microFeelsGood => 'Ça m’a fait du bien';

  @override
  String get microSent => 'Envoyé dans votre discussion';

  @override
  String get settingsSafety => 'Aide et sécurité';

  @override
  String get safetyLead =>
      'Atcha HS n’est ni une thérapie ni un service de conseil. Les questions servent à lancer des discussions ; elles ne notent pas votre relation et ne posent aucun diagnostic.';

  @override
  String get safetyProfessional =>
      'Pour ce qui est difficile, parler à un·e psychologue ou à un·e thérapeute de couple peut être une bonne étape.';

  @override
  String get premiumFreeTitle => 'Toujours gratuit';

  @override
  String get premiumFreeList =>
      'Une expérience d’Aujourd’hui chaque jour · Le jeu de la semaine · Discussion et toutes vos conversations · Souvenirs et photos · Il y a un an · Jours importants et vos plans · Notre année et la Capsule temporelle · Personnalisation, sécurité et réglages du compte · Export de tes données';

  @override
  String premiumYearlyRenewal(String price, String date) {
    return '$price au total, une fois par an. Si tu commences aujourd’hui, il se renouvelle le $date ; avec un essai gratuit, le premier paiement arrive après l’essai.';
  }

  @override
  String premiumMonthlyRenewal(String price, String date) {
    return '$price, une fois par mois. Si tu commences aujourd’hui, il se renouvelle le $date.';
  }

  @override
  String get ideasNoneTitle => 'Aucune idée à afficher pour l’instant.';

  @override
  String get ideasNoneMessage =>
      'Les idées arrivent bientôt. Reviens dans un petit moment.';

  @override
  String get ideasShelfError =>
      'Impossible de charger les idées de rendez-vous.';

  @override
  String get ideasShelfEmpty => 'Aucune idée de rendez-vous pour l’instant.';

  @override
  String get planMake => 'En faire un projet';

  @override
  String get planOpen => 'Ouvrir votre projet';

  @override
  String get planEditTitle => 'Votre projet';

  @override
  String get planEditLead =>
      'Tout est facultatif. Ajoutez ce que vous savez ; le reste peut attendre.';

  @override
  String get planVenueLabel => 'Lieu';

  @override
  String get planVenueHint => 'Ajoute un lieu : un café, un parc, à la maison…';

  @override
  String get planWhenLabel => 'Quand ?';

  @override
  String get planWhenDate => 'Choisir un jour';

  @override
  String get planWhenThisWeek => 'Cette semaine';

  @override
  String get planWhenThisWeekend => 'Ce week-end';

  @override
  String get planWhenNextWeek => 'La semaine prochaine';

  @override
  String get planDatePickerTitle => 'Quel jour ?';

  @override
  String get planPhotoLabel => 'Photo';

  @override
  String get planPhotoAdd => 'Ajouter une photo';

  @override
  String get planPhotoReplace => 'Remplacer';

  @override
  String get planPhotoRemove => 'Retirer';

  @override
  String get planPhotoSemantics => 'La photo de votre projet';

  @override
  String get planRemindLabel => 'Nous le rappeler la veille';

  @override
  String get planBroadNote =>
      'Choisissez le jour exact et on vous le rappellera la veille.';

  @override
  String get planSave => 'Enregistrer le projet';

  @override
  String get planEyebrow => 'Votre projet';

  @override
  String get planEdit => 'Modifier';

  @override
  String get planNoDetails =>
      'Enregistré, rien de plus pour l’instant. Ajoutez un jour, un lieu ou une photo si vous voulez.';

  @override
  String get planRemindOn => 'Rappel la veille';

  @override
  String get planRemindOff => 'Pas de rappel';

  @override
  String get planPast => 'La date de ce projet est passée.';

  @override
  String get planMissingNotice =>
      'Ce projet n’existe plus. Voici vos idées de rendez-vous.';

  @override
  String get planForget => 'Retirer le projet';

  @override
  String get planForgetConfirmTitle => 'Retirer ce projet ?';

  @override
  String get planForgetConfirmBody =>
      'L’idée quitte vos enregistrées ; le lieu, le jour et la photo que vous avez ajoutés sont supprimés.';

  @override
  String get planShelfTitle => 'Vos projets';

  @override
  String get togetherKindQuiz => 'Quiz';

  @override
  String get togetherKindGame => 'Jeu';

  @override
  String get togetherKindGuide => 'Parcours';

  @override
  String togetherPartnerStarted(String name) {
    return '$name a commencé · À toi';
  }

  @override
  String get togetherYouStarted => 'Reprends là où tu en étais';

  @override
  String togetherPartnerNext(String name) {
    return 'Tu as fini · Au tour de $name';
  }

  @override
  String get togetherResultsReady => 'Les réponses sont prêtes à être ouvertes';

  @override
  String togetherSemantics(String kind, String title, String status) {
    return '$kind : $title. $status';
  }

  @override
  String get guideHowTitle => 'Comment ça marche';

  @override
  String guideHowAnswers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Chacun répond seul à $count questions.',
      one: 'Chacun répond seul à une question.',
    );
    return '$_temp0 Les réponses s’ouvrent ensemble une fois que vous avez répondu tous les deux.';
  }

  @override
  String guideHowTogether(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count étapes à faire ensemble :',
      one: 'Une étape à faire ensemble :',
    );
    return '$_temp0 côte à côte ou en appel, en discutant.';
  }

  @override
  String guideHowTime(int minutes) {
    return 'Environ $minutes minutes au total. Faites une pause quand vous voulez et reprenez plus tard.';
  }

  @override
  String get guideHowDone =>
      'Le parcours est terminé quand vos deux réponses sont ouvertes, et il reste dans Parler.';

  @override
  String guideAnswerInstruction(String name) {
    return 'Écris ta propre réponse. $name ne peut pas encore la voir ; elle s’ouvre quand vous avez répondu tous les deux.';
  }

  @override
  String guidePartnerNotStarted(String name) {
    return '$name n’a pas encore commencé';
  }

  @override
  String guidePartnerAnswering(String name, int done, int total) {
    return '$name est en train de répondre · $done/$total';
  }

  @override
  String guidePartnerDone(String name) {
    return '$name a terminé ses réponses';
  }

  @override
  String get discussUnreadSemantics => 'Nouveau message';

  @override
  String get premiumFeatToday => 'Tout Aujourd’hui';

  @override
  String get premiumFeatTodayDetail =>
      'Question, quiz et jeu : les trois, chaque jour';

  @override
  String get premiumFeatExplore => 'Tout Explorer';

  @override
  String get premiumFeatExploreDetail =>
      'Tous les jeux, quiz et parcours, tes propres questions et les packs spéciaux';

  @override
  String get premiumFeatNew => 'Nouveaux contenus Atcha+';

  @override
  String get premiumFeatNewDetail =>
      'De nouveaux thèmes et parcours au fil de l’eau';

  @override
  String get atchaPlus => 'Atcha+';

  @override
  String get todayLockedStatus => 'Avec Atcha+';

  @override
  String todayLockedSemantics(String title) {
    return '$title. Nécessite Atcha+. Touche pour voir Atcha+.';
  }

  @override
  String get todayFreeNote =>
      'Une est ouverte pour vous aujourd’hui ; les trois avec Atcha+.';

  @override
  String get exploreLockedTitle => 'Explorer se débloque avec Atcha+';

  @override
  String get exploreLockedBody =>
      'Jeux, quiz, parcours et idées de rendez-vous s’ouvrent pour vous deux avec Atcha+. Vous pouvez jeter un œil ici.';

  @override
  String previewPaywallNote(String date) {
    return 'Votre accès de bienvenue de trois jours se termine le $date. Ensuite, une d’Aujourd’hui reste ouverte ; avec Atcha+, tout.';
  }

  @override
  String get previewTitle => 'Accès de bienvenue actif';

  @override
  String get personalizationTitle => 'Pour vous';

  @override
  String get personalizationLead =>
      'Quelques préférences facultatives. Vos choix à tous les deux orientent les suggestions, avec de la place pour d’autres thèmes.';

  @override
  String get personalizationStage => 'Votre relation en ce moment';

  @override
  String get personalizationOptional =>
      'Facultatif ; modifiable à tout moment.';

  @override
  String get stageDiscovering => 'On vient de commencer';

  @override
  String get stageEstablished => 'Ensemble depuis longtemps';

  @override
  String get stageCommitted => 'Fiancés / mariés';

  @override
  String get stageLongDistance => 'À distance';

  @override
  String get personalizationTopics => 'Les thèmes qui t’intriguent';

  @override
  String get personalizationTopicsNote =>
      'Jusqu’à six thèmes. Tes choix ne sont pas montrés un par un à ta moitié.';

  @override
  String get personalizationSaved => 'Préférences enregistrées.';

  @override
  String get memoryResurfacingTitle => 'Jour pour jour';

  @override
  String get memoryResurfacingLead =>
      'Des souvenirs de ce même jour, les années précédentes.';

  @override
  String get reportTitle => 'Signaler';

  @override
  String get reportLead =>
      'Ce signalement reste privé et n’envoie aucune notification à ta moitié. Ce n’est pas un service d’urgence.';

  @override
  String get reportReason => 'Pourquoi fais-tu ce signalement ?';

  @override
  String get reportHarassment => 'Insultes ou harcèlement';

  @override
  String get reportCoercion => 'Pression ou menaces';

  @override
  String get reportSexual => 'Contenu sexuel non désiré';

  @override
  String get reportSpam => 'Spam';

  @override
  String get reportOther => 'Autre raison';

  @override
  String get reportDetail => 'Tu veux ajouter quelque chose ? (Facultatif)';

  @override
  String get reportSubmit => 'Envoyer le signalement';

  @override
  String get reportSent =>
      'Ton signalement a bien été reçu. Ta moitié ne le verra pas.';

  @override
  String get legalAcceptanceTitle => 'Avant de commencer';

  @override
  String get legalAcceptanceAdult => 'J’ai 18 ans ou plus.';

  @override
  String get legalAcceptanceTerms => 'J’accepte les Conditions d’utilisation.';

  @override
  String get legalAcceptancePrivacy =>
      'Tu peux lire notre Politique de confidentialité. Cette confirmation n’est pas un consentement marketing.';

  @override
  String get legalAcceptanceContinue => 'Confirmer et continuer';

  @override
  String get inboxTitle => 'Notifications';

  @override
  String get inboxLead =>
      'Les dernières nouvelles de ta moitié et ce qui t’attend.';

  @override
  String get inboxEmptyTitle => 'Tu es à jour.';

  @override
  String get inboxEmptyBody =>
      'Quand ta moitié écrit, répond ou te fait un petit coucou, tu le verras ici.';

  @override
  String get inboxLoadError => 'Impossible de charger les notifications.';

  @override
  String get inboxMore => 'Afficher les plus anciennes';

  @override
  String get inboxBell => 'Notifications';

  @override
  String inboxBellUnread(int count) {
    return 'Notifications, $count non lues';
  }

  @override
  String get inboxUnavailable =>
      'Ceci n’existe plus ; ouverture de la rubrique.';

  @override
  String inboxMessageOne(String name) {
    return '$name t’a écrit';
  }

  @override
  String inboxMessageMany(String name, int count) {
    return '$name : $count nouveaux messages';
  }

  @override
  String inboxMemoryMessage(String name) {
    return '$name a commenté un souvenir';
  }

  @override
  String inboxMemoryAdded(String name) {
    return '$name a ajouté un souvenir';
  }

  @override
  String inboxAnswered(String name) {
    return '$name a répondu à la question du jour';
  }

  @override
  String get inboxRevealed => 'Vos réponses se sont ouvertes ensemble';

  @override
  String inboxReacted(String name) {
    return '$name a réagi à ta réponse';
  }

  @override
  String inboxAsked(String name) {
    return '$name t’a posé une question';
  }

  @override
  String inboxGameStarted(String name) {
    return '$name a lancé un jeu';
  }

  @override
  String inboxGameTurn(String name) {
    return '$name a fini son tour · À toi';
  }

  @override
  String get inboxGameResults => 'Les résultats du jeu sont ouverts';

  @override
  String inboxGuideStarted(String name) {
    return '$name a commencé un parcours';
  }

  @override
  String inboxGuideTurn(String name) {
    return '$name a fini ses étapes du parcours · À toi';
  }

  @override
  String get inboxGuideResults => 'Vos réponses du parcours sont ouvertes';

  @override
  String inboxNudge(String name) {
    return '$name t’a fait un petit coucou';
  }

  @override
  String inboxJoined(String name) {
    return '$name vous a rejoints · Vous êtes maintenant deux';
  }

  @override
  String inboxPremium(String name) {
    return '$name a activé Atcha+ pour vous deux';
  }

  @override
  String get inboxPlan => 'Votre projet approche';

  @override
  String get inboxDate => 'Un jour important approche';

  @override
  String get inboxOther => 'Il y a du nouveau';

  @override
  String get strengthenTitle =>
      'Comment cette activité aide-t-elle à renforcer votre relation ?';

  @override
  String settingsTogetherDays(String name, int days) {
    return 'Ensemble avec $name depuis $days jours.';
  }

  @override
  String get settingsSectionLegal => 'Mentions légales';

  @override
  String get settingsNotifEnabled => 'Recevoir des notifications';

  @override
  String get settingsNotifActivities => 'Activités';

  @override
  String get settingsNotifPlans => 'Projets et dates importantes';

  @override
  String get settingsUnlinkPartner => 'Te déconnecter de ta moitié';

  @override
  String get inboxWeeklyReport => 'Votre bilan de la semaine est prêt.';

  @override
  String memoryEditedBy(String name) {
    return 'modifié par $name';
  }

  @override
  String get strengthenDone => 'Compris';

  @override
  String askHintWith(String nameWith) {
    return 'Écris une question à laquelle répondre avec $nameWith.';
  }

  @override
  String get askHintHearts =>
      'Écris une phrase ; chacun lui donne de 1 à 5 cœurs.';

  @override
  String get askHintRank =>
      'Qu’allez-vous classer ? Écris-le, puis ajoute les éléments ci-dessous.';

  @override
  String get askKindQuestion => 'Question';

  @override
  String get askKindHearts => 'Combien de cœurs ?';

  @override
  String get askKindRank => 'Classer';

  @override
  String inboxDuelInvite(String name) {
    return '$name t’invite au Duel de la semaine';
  }

  @override
  String get todayExploreCta => 'D’autres jeux vous attendent dans Explorer';

  @override
  String get historyAnswerLabel => 'Réponse';

  @override
  String get duelDuelWeek => 'Duel de la semaine';

  @override
  String get duelDuelWeek2 => 'DUEL DE LA SEMAINE';

  @override
  String duelOptions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count options',
      one: '$count option',
    );
    return '$_temp0';
  }

  @override
  String get duelAreBothHere => 'Vous êtes là tous les deux';

  @override
  String duelJoinedWaitingFor(String partner) {
    return 'Tu es là · en attente de $partner';
  }

  @override
  String duelJoinedWaitingFor2(String partner) {
    return '$partner est là · t’attend';
  }

  @override
  String get duelWaitingForBoth => 'Vous attend tous les deux';

  @override
  String get duelDuelStartsWhenAre =>
      'Le duel commence quand vous êtes là tous les deux. Chaque manche avance quand vous choisissez le même côté.';

  @override
  String get duelAgree => 'Vous êtes d’accord';

  @override
  String duelDifferPickAgainUntil(String value, String partner, String value2) {
    return 'Choix différents : toi « $value », $partner « $value2 ». Rechoisissez jusqu’à être d’accord.';
  }

  @override
  String duelChoosing(String partner) {
    return '$partner est en train de choisir…';
  }

  @override
  String duelPickedTurn(String partner) {
    return '$partner a choisi, à toi';
  }

  @override
  String get duelBothPick => 'Choisissez tous les deux';

  @override
  String get duelLeaderStays => 'Le tenant reste';

  @override
  String duelLeaderWins(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count victoires',
      one: '$count victoire',
    );
    return 'Tenant · $_temp0';
  }

  @override
  String get duelLeader => 'Tenant';

  @override
  String get duelOr => 'ou';

  @override
  String get duelChallenger => 'Challenger';

  @override
  String get duelPick => 'Ton choix';

  @override
  String get duelSharedChampion => 'Votre champion commun';

  @override
  String get duelNewDuelArrivesOn => 'Un nouveau duel arrive lundi.';

  @override
  String get duelNewTopicEveryWeek =>
      'Un nouveau thème chaque semaine : éliminez ensemble et trouvez votre favori commun.';

  @override
  String duelNotificationSent(String partner, String partnerDative) {
    return 'Notification envoyée à $partner';
  }

  @override
  String duelInvite(String partner, String partnerAccusative) {
    return 'Inviter $partner';
  }

  @override
  String get soloText => 'Toi';

  @override
  String get soloPartner => 'Ta moitié';

  @override
  String get soloNoQuestionsYet => 'Pas encore de questions';

  @override
  String get soloNothingLeftForThis =>
      'Plus de questions de ce jeu pour un seul téléphone. Essayez-en un autre.';

  @override
  String get soloStart => 'Commencer';

  @override
  String get soloOnOnePhone => 'SUR UN SEUL TÉLÉPHONE';

  @override
  String get soloOneAnswersThenHands =>
      'L’un répond puis passe le téléphone à l’autre ; quand vous avez fini tous les deux, vos réponses s’ouvrent ensemble.';

  @override
  String get soloFirstPlayer => 'Joue en premier';

  @override
  String get soloSecondPlayer => 'Joue en second';

  @override
  String soloIAmReady(String second) {
    return 'C’est $second, c’est parti';
  }

  @override
  String soloHandPhone(String second, String secondDative) {
    return 'Passe le téléphone à $second';
  }

  @override
  String soloSAnswersStayClosed(String first, String firstGenitive) {
    return 'Les réponses de $first restent fermées jusqu’à ce que vous ayez fini tous les deux.';
  }

  @override
  String get soloNext => 'Suivant';

  @override
  String get soloFinish => 'Terminer';

  @override
  String soloSTurn(String player) {
    return 'AU TOUR DE $player';
  }

  @override
  String get soloDone => 'Terminé';

  @override
  String get soloAnswers => 'VOS RÉPONSES';

  @override
  String get soloOncePartnerLinksFrom =>
      'Quand ta moitié se connectera depuis son propre téléphone, les questions du jour, les réponses scellées et un Historique commun s’ouvriront. Cette manche y passera aussi.';

  @override
  String get soloInvitePartner => 'Invite ta moitié';

  @override
  String get soloPlayOnOnePhone => 'Jouez sur un seul téléphone';

  @override
  String get soloSideBySideTake =>
      'Côte à côte, chacun son tour ; ouvrez vos réponses ensemble.';

  @override
  String get checkinCloseness => 'Proximité';

  @override
  String get checkinSupport => 'Soutien';

  @override
  String get checkinTalking => 'Communication';

  @override
  String get checkinTimeTogether => 'Temps ensemble';

  @override
  String get checkinFun => 'Plaisir';

  @override
  String get checkinSaveMyHearts => 'Enregistrer mes cœurs';

  @override
  String get checkinOptionalFiveThemesFew =>
      'Facultatif : cinq thèmes, quelques cœurs chacun. Vous verrez ceux de l’autre une fois que vous aurez rempli tous les deux.';

  @override
  String get checkinFillIn => 'Remplir';

  @override
  String get checkinNotThisMonth => 'Pas ce mois-ci';

  @override
  String get checkinBothDone => 'Vous avez rempli tous les deux.';

  @override
  String get checkinHeartsAreSavedThey =>
      'Tes cœurs sont enregistrés. Ils s’ouvriront côte à côte quand ta moitié aura rempli les siens.';

  @override
  String get checkinChange => 'Modifier';

  @override
  String checkinLeftRightPartnerWorth(String topic) {
    return 'À gauche toi, à droite ta moitié. Ça vaut la peine d’en parler : « $topic ».';
  }

  @override
  String get heartsTapHearts => 'Touche les cœurs';

  @override
  String heartsHearts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cœurs',
      one: '$count cœur',
    );
    return '$_temp0';
  }

  @override
  String get heartsNoHearts => 'Aucun cœur';

  @override
  String get heartsNone => 'Aucun';

  @override
  String heartsText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cœurs',
      one: '$count cœur',
    );
    return '$_temp0';
  }

  @override
  String get heartsMostImportantAtTop => 'Le plus important en haut';

  @override
  String get heartsMoveUp => 'Monter';

  @override
  String get heartsMoveDown => 'Descendre';

  @override
  String get heartsThisMyOrder => 'Voilà mon classement';

  @override
  String get resultAnswersSideBySide => 'Vos réponses, côte à côte.';

  @override
  String get resultAnswersAreReady => 'Tes réponses sont prêtes.';

  @override
  String get resultFoundCommonGroundThis =>
      'Dans cette manche, vous étiez sur la même longueur d’onde.';

  @override
  String get resultDifferentPerspectivesCanOpen =>
      'Vos regards différents peuvent ouvrir une nouvelle discussion.';

  @override
  String get resultSomeAnswersMatchedOthers =>
      'Certaines réponses se rejoignent, d’autres vous laissent vous découvrir.';

  @override
  String get resultBothKnewIt => 'Vous aviez vu juste tous les deux';

  @override
  String get resultKnewIt => 'Tu avais vu juste';

  @override
  String resultKnewIt2(String partnerName) {
    return '$partnerName avait vu juste';
  }

  @override
  String get resultNeitherThisTime => 'Personne n’a trouvé cette fois';

  @override
  String get resultAnswer => 'Réponse';

  @override
  String get resultExactlySameOrder => 'Exactement le même ordre';

  @override
  String resultDifferMostOn(String apart) {
    return 'Là où vous divergez le plus : « $apart »';
  }

  @override
  String resultHeartsApartWorthTalking(int gap) {
    String _temp0 = intl.Intl.pluralLogic(
      gap,
      locale: localeName,
      other: '$gap cœurs d’écart',
      one: '$gap cœur d’écart',
    );
    return '$_temp0 : parlez-en';
  }

  @override
  String get resultSameNumberHearts => 'Autant de cœurs';

  @override
  String get resultClose => 'Très proches';

  @override
  String get personalSaved => 'Enregistré.';

  @override
  String get personalForTwoUs => 'Pour nous deux';

  @override
  String get personalNameForTwoOn =>
      'Un nom pour vous deux dans Nous. Vous le voyez tous les deux et pouvez le changer.';

  @override
  String get personalOurNickname => 'Notre surnom';

  @override
  String get personalEGTwoUs => 'Ex. : Nous deux';

  @override
  String get personalSaveForTwoUs => 'Enregistrer pour nous deux';

  @override
  String convoTyping(String name) {
    return '$name est en train d’écrire';
  }

  @override
  String get threadWhatSaidEachOther => 'Ce que vous vous êtes dit ce jour-là';

  @override
  String get weeklySharedAnswers => 'Réponses communes';

  @override
  String get weeklyGames => 'Jeux';

  @override
  String get weeklyJourneys => 'Parcours';

  @override
  String get weeklyColorsOurAnswers => 'Les couleurs de nos réponses';

  @override
  String weeklySameDifferentOpenAnswers(int same, int different, int openText) {
    return '$same identiques, $different différentes, $openText ouvertes';
  }

  @override
  String get weeklySame => 'Identiques';

  @override
  String get weeklyDifferent => 'Différentes';

  @override
  String get weeklyOpenAnswers => 'Ouvertes';

  @override
  String get weeklyCanTryAgain => 'Tu peux réessayer.';

  @override
  String get weeklyCouldNotLoadWeek => 'Impossible de charger votre semaine.';

  @override
  String get weeklyOurWeek => 'Notre semaine';

  @override
  String get weeklyTopics => 'Thèmes';

  @override
  String get weeklyDiscoveries => 'Découvertes';

  @override
  String get weeklyWeekTakesShapeHere =>
      'Votre semaine prendra forme ici une fois connectés.';

  @override
  String get weeklyOurPastWeeks => 'Nos semaines passées';

  @override
  String get weeklyWhenWeekEndsThis =>
      'À la fin de la semaine, ce petit bilan restera dans votre historique.';

  @override
  String get weeklyTopicsFromThisWeek => 'Thèmes de la semaine';

  @override
  String get weeklyNoTopicAnsweredBy =>
      'Pas encore de thème auquel vous avez répondu tous les deux cette semaine.';

  @override
  String get weeklyQuestions => 'Vos questions';

  @override
  String get weeklyRecentOpenEndedAnswers => 'Réponses ouvertes récentes';

  @override
  String get weeklyOpenQuestionsBothAnswer =>
      'Les questions ouvertes auxquelles vous répondez tous les deux apparaîtront ici.';

  @override
  String get usOurCalendar => 'Notre calendrier';

  @override
  String get calendarOurCalendar => 'Notre calendrier';

  @override
  String get calendarCouldNotLoadCalendar =>
      'Impossible de charger le calendrier';

  @override
  String get calendarPleaseTryAgain => 'Réessaie.';

  @override
  String get calendarConnectWithPartnerSee =>
      'Connecte-toi à ta moitié pour voir votre calendrier.';

  @override
  String calendarDayStreak(int streak) {
    String _temp0 = intl.Intl.pluralLogic(
      streak,
      locale: localeName,
      other: '$streak jours',
      one: '$streak jour',
    );
    return 'Votre rythme : $_temp0';
  }

  @override
  String get calendarPreviousMonth => 'Mois précédent';

  @override
  String get calendarNextMonth => 'Mois suivant';

  @override
  String get calendarDailyQuestionsCompletedActivity =>
      'Questions du jour terminées   · Activité';

  @override
  String get calendarNoActivitiesOnThis => 'Pas encore d’activité ce jour-là.';

  @override
  String get calendarLoadMore => 'Charger plus';

  @override
  String get calendarDailyQuestionsCompleted => ', questions du jour terminées';

  @override
  String get calendarAnsweredTogether => 'Répondu ensemble';

  @override
  String get calendarAddedMemory => 'Souvenir ajouté';

  @override
  String get calendarJourneyCompleted => 'Parcours terminé';

  @override
  String get calendarGameCompleted => 'Jeu terminé';

  @override
  String get calendarRetry => 'Réessayer';

  @override
  String get calendarTodayDone => 'Les questions du jour sont terminées';

  @override
  String get calendarRhythmContinues =>
      'Votre rythme continue · aujourd’hui, c’est la suite';

  @override
  String get calendarRhythmStart => 'Aujourd’hui peut lancer un nouveau rythme';

  @override
  String get weeklyNoDistributionSaved =>
      'Aucune répartition enregistrée pour cette semaine passée.';

  @override
  String get weeklyNoSharedAnswersYet => 'Pas encore de réponses communes.';

  @override
  String get weeklyTitleThisWeek => 'Notre semaine';

  @override
  String get weeklyTitlePastWeek => 'Notre semaine ensemble';

  @override
  String historyAnswersAlikeDifferent(int structured, int same, int different) {
    String _temp0 = intl.Intl.pluralLogic(
      structured,
      locale: localeName,
      other: 'Sur $structured réponses',
      one: 'Sur $structured réponse',
    );
    return '$_temp0, $same identiques et $different différentes.';
  }

  @override
  String historyOpenedAnswersTogether(int answered) {
    String _temp0 = intl.Intl.pluralLogic(
      answered,
      locale: localeName,
      other: 'Vous avez ouvert $answered réponses ensemble.',
      one: 'Vous avez ouvert $answered réponse ensemble.',
    );
    return '$_temp0';
  }

  @override
  String historyWhatLearned(String text) {
    return 'Ce que tu as appris : $text';
  }

  @override
  String get historyQuestionDay => 'Question du jour';

  @override
  String historyOnePhoneAlike(int same, int different) {
    return 'Un seul téléphone · $same identiques, $different différentes';
  }

  @override
  String historyHowWas(String title) {
    return 'Comment c’était, « $title » ?';
  }

  @override
  String get historyAddMemory => 'Ajouter un souvenir';

  @override
  String get historyNotNow => 'Pas maintenant';

  @override
  String historyLearnedAbout(String partnerName) {
    return 'Ce que tu as appris sur $partnerName';
  }

  @override
  String get nudgeCouldNotSendRight => 'Impossible d’envoyer pour le moment.';

  @override
  String get nudgeNudged => 'Coucou envoyé';

  @override
  String get nudgePartnerSActivityNotifications =>
      'Les notifications d’activité de ta moitié sont désactivées.';

  @override
  String get nudgeCanNudgeAgainTomorrow =>
      'C’est tout pour aujourd’hui. Tu pourras refaire un coucou demain.';

  @override
  String get nudgeCanNudgeAgainLater =>
      'Tu pourras refaire un coucou un peu plus tard.';

  @override
  String get nudgeNudge => 'Faire un coucou';

  @override
  String get themesAll => 'Tous';

  @override
  String get themesQuestions => 'Questions';

  @override
  String get themesGames => 'Jeux';

  @override
  String get themesNoTopicsInThis => 'Aucun thème pour ce filtre.';

  @override
  String get gameStartOurQuiz => 'Lancer notre quiz';

  @override
  String get discussConversations => 'Vos discussions';

  @override
  String todayHLeft(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Encore $hours heures',
      one: 'Encore $hours heure',
    );
    return '$_temp0';
  }

  @override
  String get settingsTopicsPreferences => 'Thèmes et préférences';

  @override
  String get settingsSupport => 'Aide';

  @override
  String get settingsThanks => 'Merci';

  @override
  String get settingsSupportReveal =>
      'Vos réponses s’ouvrent l’une à l’autre une fois que vous avez répondu tous les deux. Ouvrir une activité ne compte pas comme y répondre.';

  @override
  String get settingsSupportControls =>
      'Gère l’autorisation des notifications et l’heure des rappels dans la rubrique notifications des Réglages. « Télécharger mes données » te donne une copie de ce que tu as partagé.';

  @override
  String get settingsThanksBody =>
      'Merci aux couples qui font grandir Atcha avec nous, et aux contributeurs open source.';

  @override
  String get settingsOpenSystemSettings => 'Ouvrir les réglages';

  @override
  String get personalHomeScreenWidget => 'Widget de l’écran d’accueil';

  @override
  String get personalThisWeek => 'Cette semaine';

  @override
  String get personalOurDays => 'Nos jours';

  @override
  String get memoryEditorNoPlans =>
      'Vous n’avez pas encore de projet enregistré.';

  @override
  String get memoryEditorPlanPhotoFailed =>
      'Les infos du projet ont été reprises, mais pas la photo. Réessaie ou choisis une photo.';

  @override
  String get timeJustNow => 'À l’instant';

  @override
  String timeMinutesAgo(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Il y a $minutes min',
      one: 'Il y a $minutes min',
    );
    return '$_temp0';
  }

  @override
  String get timeYesterday => 'Hier';

  @override
  String timeHoursAgo(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Il y a $hours h',
      one: 'Il y a $hours h',
    );
    return '$_temp0';
  }

  @override
  String timeDaysAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Il y a $days jours',
      one: 'Il y a $days jour',
    );
    return '$_temp0';
  }

  @override
  String get todaySummaryAllDone =>
      'Aujourd’hui, vous avez fait les trois ensemble.';

  @override
  String todaySummaryWaitingFor(String name) {
    return 'Ta part est faite ; on attend $name.';
  }

  @override
  String get todaySummaryPartnerFallback => 'ta moitié';

  @override
  String get todaySummaryQuestion => 'La question du jour vous attend.';

  @override
  String get todaySummaryQuiz => 'Le quiz du jour vous attend.';

  @override
  String get todaySummaryGame => 'Le jeu vous attend.';

  @override
  String get todaySummaryQuizAndGame => 'Le quiz et le jeu vous attendent.';

  @override
  String get todaySummaryQuestionAndQuiz =>
      'La question et le quiz du jour vous attendent.';

  @override
  String get todaySummaryQuestionAndGame =>
      'La question du jour et le jeu vous attendent.';

  @override
  String get settingsLanguage => 'Langue';

  @override
  String get settingsLanguageSystem => 'Langue du système';

  @override
  String get settingsLanguageSelected => 'Sélectionnée';

  @override
  String get localReminderBody =>
      'Un petit moment pour les questions du jour ?';

  @override
  String get widgetStateBoth => 'Vous avez répondu tous les deux';

  @override
  String get widgetStateMine => 'Tu as répondu';

  @override
  String get widgetStatePartner => 'À toi';

  @override
  String get widgetStateOpen => 'Vous attend';

  @override
  String get widgetOpen => 'Ouvrir';

  @override
  String get widgetOpenSpace => 'Ouvrez votre espace privé';

  @override
  String widgetWeekLine(
    String answers,
    String games,
    String same,
    String different,
  ) {
    return 'Cette semaine · réponses : $answers · manches : $games\npareilles : $same · différentes : $different';
  }

  @override
  String widgetWeekShort(String answers) {
    return 'Cette semaine · réponses : $answers';
  }

  @override
  String widgetDaysTogether(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours ensemble',
      one: '1 jour ensemble',
    );
    return '$_temp0';
  }

  @override
  String widgetActionLine(String name, String action) {
    return '$name · $action';
  }

  @override
  String get widgetActionMessage => 'Nouveau message';

  @override
  String get widgetActionAnswered => 'A répondu à une question';

  @override
  String get widgetActionGame => 'A joué une manche';

  @override
  String get widgetActionJourney => 'A avancé dans un parcours';

  @override
  String get widgetActionMemory => 'A ajouté un souvenir';

  @override
  String get widgetActionNudge => 'T’a fait un petit signe';

  @override
  String get widgetActionReveal => 'Vos réponses sont prêtes';

  @override
  String get widgetActionDefault => 'Votre espace commun vous attend';

  @override
  String get widgetJustNow => 'À l’instant';

  @override
  String widgetMinutesAgo(String n) {
    return 'il y a $n min';
  }

  @override
  String widgetHoursAgo(String n) {
    return 'il y a $n h';
  }

  @override
  String get widgetYesterday => 'Hier';

  @override
  String widgetDaysAgo(String n) {
    return 'il y a $n j';
  }

  @override
  String get rhythmTitle => 'Notre rythme';

  @override
  String rhythmDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cette semaine, vous avez répondu ensemble $count jours',
      one: 'Cette semaine, vous avez répondu ensemble 1 jour',
    );
    return '$_temp0';
  }

  @override
  String get rhythmFresh => 'Votre semaine commence à peine.';

  @override
  String rhythmDayMet(String day) {
    return '$day : réponses ensemble';
  }

  @override
  String rhythmDayQuiet(String day) {
    return '$day : calme';
  }

  @override
  String get personalizationEffect =>
      'Ces choix orientent un peu la question du jour, les manches de quiz et de jeu d’Aujourd’hui et l’ordre des thèmes dans Explorer. Vos deux choix comptent autant, et certains jours restent les mêmes pour tout le monde. Pas d’IA, pas de suivi.';

  @override
  String personalizationTopicCount(int count) {
    return '$count/6 choisis';
  }

  @override
  String get albumsTitle => 'Albums';

  @override
  String get albumAll => 'Tout';

  @override
  String get albumFirstYear => 'Notre première année';

  @override
  String albumYear(int year) {
    return 'Année $year ensemble';
  }

  @override
  String get albumTrips => 'Voyages';

  @override
  String get albumDates => 'Rendez-vous';

  @override
  String get albumHome => 'Chez nous';

  @override
  String get albumMilestones => 'Grandes étapes';

  @override
  String get albumEveryday => 'Au quotidien';

  @override
  String get albumOlderHint =>
      'Charge les souvenirs plus anciens en bas pour les voir ici aussi.';

  @override
  String rewindTitle(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: 'Votre anniversaire : $years ans',
      one: 'Votre anniversaire : 1 an',
    );
    return '$_temp0';
  }

  @override
  String rewindBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Cette année, vous avez gardé $count souvenirs. Revivez-les ensemble.',
      one: 'Cette année, vous avez gardé 1 souvenir. Revivez-le ensemble.',
      zero: 'Il n’est pas trop tard pour ajouter le premier souvenir de cette année.',
    );
    return '$_temp0';
  }

  @override
  String get rewindAction => 'Revoir l’année';

  @override
  String get discussReply => 'Répondre';

  @override
  String discussReplyingTo(String name) {
    return 'Réponse à $name';
  }

  @override
  String get discussCancelReply => 'Annuler la réponse';

  @override
  String get discussQuotedPhoto => 'Photo';

  @override
  String discussQuoteSemantics(String name, String text) {
    return 'En réponse à $name : $text';
  }

  @override
  String get discussReplyHint =>
      'Glisse un message vers la droite pour répondre ; appui long pour plus d’options.';

  @override
  String todayUnreadMessages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nouveaux messages',
      one: '1 nouveau message',
    );
    return '$_temp0';
  }

  @override
  String get todayInviteStart =>
      'Trois petites choses vous attendent aujourd’hui.';

  @override
  String get duelBothChose => 'Vous l’avez choisi tous les deux';

  @override
  String duelChampionRounds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'A gardé sa place $count manches',
      one: 'A gardé sa place 1 manche',
    );
    return '$_temp0';
  }

  @override
  String get duelRunnersUp => 'Juste derrière';

  @override
  String get checkinTitle => 'Comment allons-nous ce mois-ci ?';

  @override
  String get checkinSkipped =>
      'Tu as passé ce mois-ci. Tu peux encore le remplir.';

  @override
  String get checkinFillAnyway => 'Remplir quand même';

  @override
  String checkinPartnerDoneYourTurn(String partner) {
    return '$partner a rempli le sien. Avec le tien, ils s’ouvrent côte à côte.';
  }

  @override
  String get discussCopy => 'Copier';

  @override
  String get discussCopied => 'Copié';

  @override
  String get discussEdit => 'Modifier';

  @override
  String get discussDelete => 'Supprimer';

  @override
  String get discussDeleteTitle => 'Supprimer ce message ?';

  @override
  String get discussDeleteBody =>
      'Il sera supprimé pour vous deux. C’est définitif.';

  @override
  String get discussEditing => 'Modification de ton message';

  @override
  String get discussCancelEdit => 'Arrêter la modification';

  @override
  String get discussEdited => 'modifié';

  @override
  String get discussMessageActions => 'Message';

  @override
  String get weeklyAuctionName => 'La vente aux enchères de la semaine';

  @override
  String get weeklyEntryAuctionLine =>
      'Cette semaine : composez une équipe avec le même budget, puis votez pour la meilleure.';

  @override
  String get weeklyEmpty =>
      'La liste de cette semaine n’est pas prête. Revenez dans un instant.';

  @override
  String get weeklyAnswerSealed => 'Ta réponse est scellée';

  @override
  String weeklyWaitingFor(String name) {
    return '$name n’a pas encore répondu. Vous verrez tout ensemble quand vous aurez répondu tous les deux.';
  }

  @override
  String weeklyPartnerAnswered(String name) {
    return '$name a répondu. À toi.';
  }

  @override
  String weeklyPoints(int points) {
    return '$points points';
  }

  @override
  String weeklyAuctionBudget(int left, int total) {
    return 'Points restants : $left / $total';
  }

  @override
  String weeklyAuctionPicked(int n, int max) {
    return '$n / $max choisis';
  }

  @override
  String get weeklyAuctionConfirm => 'Valider mon équipe';

  @override
  String get weeklyAuctionOverBudget => 'Ton choix dépasse le budget.';

  @override
  String weeklyRosterOf(String name) {
    return 'L’équipe de $name';
  }

  @override
  String get weeklyAuctionVoteTitle => 'Quelle équipe est la meilleure ?';

  @override
  String weeklyAuctionVoted(String name) {
    return 'Tu as voté. Le résultat s’affiche quand $name aura voté aussi.';
  }

  @override
  String weeklyAuctionWinner(String name) {
    return 'Équipe gagnante : $name';
  }

  @override
  String get weeklyAuctionSplit =>
      'Les votes sont partagés. Ce débat, c’est à vous de le trancher.';

  @override
  String weeklySource(String name, String license) {
    return 'Source : $name · $license';
  }

  @override
  String get weeklyNextWeek => 'La semaine prochaine, le jeu suivant arrive.';

  @override
  String get failureOverBudget => 'Ton choix dépasse le budget.';

  @override
  String get capsuleEyebrow => 'Pour vous deux';

  @override
  String get capsuleTitle => 'Capsule temporelle';

  @override
  String get capsuleLead =>
      'Une lettre pour vous dans le futur : jusqu’à 1 000 caractères et une photo. Une fois scellée, personne ne peut la lire, pas même vous. Le jour venu, vous l’ouvrez ensemble et elle devient un souvenir.';

  @override
  String get capsuleWrite => 'Préparer une capsule';

  @override
  String get capsuleBodyLabel => 'À vous dans le futur';

  @override
  String get capsuleBodyHint =>
      'Qu’aimerais-tu qu’il se soit passé quand tu liras ceci ?';

  @override
  String get capsulePhotoAdd => 'Ajouter une photo (facultatif)';

  @override
  String get capsulePhotoRemove => 'Retirer la photo';

  @override
  String get capsuleOpensLabel => 'Quand doit-elle s’ouvrir ?';

  @override
  String capsulePresetMonths(int n) {
    return 'Dans $n mois';
  }

  @override
  String get capsulePresetYear => 'Dans 1 an';

  @override
  String get capsulePresetAnniversary => 'À notre anniversaire';

  @override
  String get capsulePresetPick => 'Choisir une date';

  @override
  String get capsuleDatePickerTitle => 'Date d’ouverture';

  @override
  String capsuleOpensOn(String date) {
    return 'S’ouvre le $date';
  }

  @override
  String get capsuleSealButton => 'Sceller';

  @override
  String get capsuleSealConfirmTitle => 'Sceller cette capsule ?';

  @override
  String capsuleSealConfirmBody(String date) {
    return 'Personne ne pourra la lire avant le $date, toi non plus. Une fois scellée, elle ne peut plus être modifiée, seulement supprimée.';
  }

  @override
  String get capsuleSealed => 'Scellée';

  @override
  String capsuleDaysLeft(int n) {
    return 'Encore $n jours';
  }

  @override
  String get capsuleHasPhoto => 'avec une photo';

  @override
  String capsulePartnerSealed(String name, String date) {
    return '$name a aussi scellé une capsule. S’ouvre le $date';
  }

  @override
  String capsulePartnerReady(String name) {
    return 'La capsule de $name s’ouvre aujourd’hui.';
  }

  @override
  String get capsuleReadyTitle => 'Prête à être ouverte';

  @override
  String get capsuleReadyBody =>
      'Le jour de ta capsule est arrivé. Ouvrez-la ensemble.';

  @override
  String get capsuleOpenMine => 'Ouvrir ma capsule';

  @override
  String capsuleOpenPartner(String name) {
    return 'Ouvrir la capsule de $name';
  }

  @override
  String get capsuleDelete => 'Supprimer la capsule';

  @override
  String get capsuleDeleteConfirmTitle => 'Supprimer cette capsule ?';

  @override
  String get capsuleDeleteConfirmBody =>
      'Son contenu est supprimé définitivement. C’est irréversible.';

  @override
  String get capsuleOpenedTitle => 'Capsules ouvertes';

  @override
  String get capsuleOpenedMine => 'Ta capsule';

  @override
  String capsuleOpenedPartner(String name) {
    return 'La capsule de $name';
  }

  @override
  String get capsuleOpenedDetail => 'Dans Souvenirs';

  @override
  String get capsuleMemoryTitle => 'Capsule temporelle';

  @override
  String get bizCapsuleTitle => 'Capsule temporelle';

  @override
  String get bizCapsuleDetail => 'Une lettre pour vous dans le futur';

  @override
  String bizCapsuleSealedDetail(int n) {
    return 'Scellée · encore $n jours';
  }

  @override
  String get bizCapsuleReadyDetail => 'Prête à être ouverte';

  @override
  String get inboxCapsule => 'Votre capsule temporelle s’ouvre aujourd’hui.';

  @override
  String get failureCapsuleExists => 'Tu as déjà une capsule scellée.';

  @override
  String get yearTitle => 'Notre année';

  @override
  String get yearEyebrow => 'Le bilan de l’année';

  @override
  String yearHeading(int year) {
    return 'Notre $year';
  }

  @override
  String get yearEmpty =>
      'Rien à montrer pour cette année pour l’instant. Cela se remplit à mesure que vous répondez et jouez.';

  @override
  String yearDaysTogether(int n) {
    return '$n jours ensemble';
  }

  @override
  String yearDaysThisYear(int n) {
    return '$n d’entre eux cette année';
  }

  @override
  String get yearAnswersEyebrow => 'Réponses';

  @override
  String get yearAnswersLine => 'réponses à vous deux';

  @override
  String yearRounds(int n) {
    return '$n questions, quiz et jeux ouverts';
  }

  @override
  String get yearGamesEyebrow => 'Jeux';

  @override
  String yearTopGame(int n) {
    return 'votre jeu favori, $n fois';
  }

  @override
  String yearWeeklyGames(int n) {
    return '$n jeux de la semaine terminés';
  }

  @override
  String get yearMemoriesEyebrow => 'Souvenirs';

  @override
  String get yearMemoriesLine => 'souvenirs gardés';

  @override
  String yearPhotos(int n) {
    return 'avec $n photos';
  }

  @override
  String get yearRhythmEyebrow => 'Votre rythme';

  @override
  String get yearStreakLine => 'jours d’affilée, votre plus longue série';

  @override
  String yearActiveDays(int n) {
    return '$n jours différents';
  }

  @override
  String yearBusiestDay(String weekday) {
    return 'surtout le $weekday';
  }

  @override
  String yearBusiestMonth(String month) {
    return 'mois le plus actif : $month';
  }

  @override
  String get yearShare => 'Partager cette carte';

  @override
  String get yearShareText => 'Notre année avec Atcha HS';

  @override
  String get yearSharePrivacy =>
      'L’image partagée ne contient que les chiffres de cette carte : ni noms, ni réponses, ni photos.';

  @override
  String get yearToCapsule => 'Laisser une capsule pour l’an prochain';

  @override
  String get bizYearTitle => 'Notre année';

  @override
  String bizYearDetail(int year) {
    return 'Votre bilan $year est prêt';
  }

  @override
  String settingsVersion(String version) {
    return 'Atcha HS $version';
  }

  @override
  String get settingsIntimate => 'Pack intimité (18+)';

  @override
  String get settingsIntimateDetail =>
      'Des questions délicates sur le désir et l’intimité. Il n’apparaît que si vous l’activez tous les deux ; tu ne vois jamais le choix de l’autre.';

  @override
  String get settingsIntimateWaiting =>
      'Ton côté est activé. Le pack apparaît quand ton partenaire l’active aussi.';

  @override
  String get settingsIntimateMutual =>
      'Vous l’avez activé tous les deux. Le pack apparaît dans Explorer et Aujourd’hui ; désactive-le et il disparaît aussitôt.';

  @override
  String get premiumFreeToday =>
      'Une expérience d’Aujourd’hui chaque jour : question, quiz ou jeu';

  @override
  String get premiumFreeWeekly =>
      'Haftanın oyunu: düello, sıralama ve açık artırma';

  @override
  String get premiumFreeTalk => 'Discussion et toutes vos conversations';

  @override
  String get premiumFreeMemories => 'Souvenirs et photos, Il y a un an';

  @override
  String get premiumFreeDays => 'Jours importants et vos plans';

  @override
  String get premiumFreeUs => 'Notre année et la Capsule temporelle';

  @override
  String get premiumFreeYou =>
      'Personnalisation, sécurité, réglages du compte et export de tes données';

  @override
  String get authReviewSignIn => 'Connexion pour l’examen du magasin';

  @override
  String get authReviewTitle => 'Connexion pour l’examen du magasin';

  @override
  String authReviewBody(String email) {
    return 'Réservé aux deux comptes de démonstration des examinateurs. Saisis la phrase secrète d’examen pour $email.';
  }

  @override
  String get authReviewPassphrase => 'Phrase secrète d’examen';

  @override
  String get authReviewContinue => 'Se connecter';

  @override
  String get todaySummaryBrowse => 'Voici le programme du jour.';

  @override
  String presenceHere(Object name) {
    return '$name est là';
  }

  @override
  String get presenceOnThis => 'Vous êtes là en même temps';

  @override
  String get togetherOpen => 'Ouvrir ensemble';

  @override
  String get togetherOpenHint =>
      'Vous êtes là en même temps : ça s’ouvre sur vos deux écrans à la fois.';

  @override
  String togetherOpenedBy(Object name) {
    return '$name l’a ouvert';
  }

  @override
  String get settingsPresenceTitle => 'Montrer quand je suis là';

  @override
  String get settingsPresenceBody =>
      'Quand Atcha est ouvert, ta moitié voit que tu es là ; si tu le désactives, tu ne la verras pas non plus. Aucune heure ni historique n’est gardé.';

  @override
  String get noteAdd => 'Ajouter une note';

  @override
  String get noteEdit => 'Modifier la note';

  @override
  String get noteSheetTitle => 'Une note sur ta réponse';

  @override
  String get noteHint => 'Pourquoi celle-ci ? Un moment qu’elle te rappelle ?';

  @override
  String noteSealed(Object name) {
    return 'Ta note reste scellée jusqu’à ce que $name réponde aussi.';
  }

  @override
  String noteVisible(Object name) {
    return 'Les réponses sont ouvertes : $name voit ta note tout de suite.';
  }

  @override
  String get noteRemove => 'Retirer la note';

  @override
  String noteSemantics(Object note) {
    return 'Note : $note';
  }

  @override
  String get noteAdded => 'Note ajoutée';

  @override
  String get talkTonight => 'On en parle ce soir';

  @override
  String get talkTonightSaved => 'Gardé pour ce soir';

  @override
  String get talkTonightTitle => 'À se dire ce soir';

  @override
  String talkTonightByPartner(Object name) {
    return 'Gardé par $name';
  }

  @override
  String get talkTonightByMe => 'Gardé par toi';

  @override
  String get talkDone => 'On en a parlé';

  @override
  String get talkDoneState => 'Vous en avez parlé';

  @override
  String get talkLimit => 'Vous pouvez garder jusqu’à trois sujets.';

  @override
  String get failureNotRevealed => 'Ça s’ouvre quand vous aurez répondu.';

  @override
  String get localTonightBody =>
      'Vous avez gardé un sujet pour en parler ce soir.';

  @override
  String get todayFocusReady => 'Vous avez répondu';

  @override
  String get todayFocusQuestionOpen => 'Vos réponses s’ouvrent ensemble';

  @override
  String todayPartnerWaitingOnYou(Object name) {
    return '$name a répondu, à toi';
  }

  @override
  String todayRoundPartnerProgress(String name, int done, int total) {
    return '$name : $done/$total répondues';
  }

  @override
  String todayRoundYourProgress(int done, int total) {
    return 'Toi : $done/$total';
  }

  @override
  String get todayOpenConversation => 'Ouvrir la conversation';

  @override
  String get todayClosureTitle => 'La conversation du jour';

  @override
  String get todayClosureBody =>
      'Les trois sont faits. Le meilleur arrive : parler de vos réponses.';

  @override
  String get deepAnniversaryTitle => 'Votre anniversaire approche';

  @override
  String get deepAnniversaryBody =>
      'Écrivez une capsule temporelle pour plus tard et ouvrez-la le jour venu.';

  @override
  String get deepYearTitle => 'Notre année';

  @override
  String get deepYearBody => 'Ce que vous avez répondu et vécu cette année.';

  @override
  String get deepTimeTitle => 'Un moment à deux ?';

  @override
  String get deepTimeBody =>
      'Un jeu plus long, un parcours ou un plan de rendez-vous.';

  @override
  String get exploreLead =>
      'Pour après les trois du jour, ou quand vous avez du temps à deux.';

  @override
  String get exploreQuickTitle => 'Un petit moment';

  @override
  String get exploreQuickSubtitle => 'Cinq questions, quelques minutes.';

  @override
  String exploreAllGames(int count) {
    return 'Tous les jeux ($count)';
  }

  @override
  String get exploreFewerGames => 'Afficher moins';

  @override
  String get exploreDeepTitle => 'Quand vous avez du temps à deux';

  @override
  String get exploreDeepSubtitle => 'Pour une soirée ou un week-end.';

  @override
  String get exploreCapsuleTitle => 'Capsule temporelle';

  @override
  String get exploreCapsuleBody => 'Une lettre à votre futur.';

  @override
  String get exploreAskTitle => 'Pose ta propre question';

  @override
  String get exploreAskBody => 'S’ouvre quand vous avez répondu tous les deux.';

  @override
  String get konusTurnTitle => 'À toi';

  @override
  String get konusTonightTitle => 'Ce soir';

  @override
  String get konusAllTitle => 'Toutes les conversations';

  @override
  String get konusFilterUnread => 'Non lus';

  @override
  String konusRowYou(Object text) {
    return 'Toi : $text';
  }

  @override
  String konusRowPartner(Object name, Object text) {
    return '$name : $text';
  }

  @override
  String konusRowPartnerNote(Object name) {
    return '$name a ajouté une note';
  }

  @override
  String get konusRowNoMessages => 'Pas encore de messages';

  @override
  String get settingsReminderAuto => 'À mon heure habituelle';

  @override
  String get settingsReminderAutoHint =>
      'Vers l’heure où tu réponds d’habitude, une fois par jour au plus.';

  @override
  String get konusStartersTitle => 'Lance la conversation';

  @override
  String get konusStarterWhy => 'Pourquoi ça ?';

  @override
  String get konusStarterDidntKnow => 'Je ne savais pas.';

  @override
  String get konusStarterRemind => 'Ça me rappelle quelque chose…';

  @override
  String get bizHistoryTitle => 'Historique';

  @override
  String get bizHistoryDetail =>
      'Vos souvenirs, vos réponses et ce dont vous avez parlé.';

  @override
  String get todayClosureTomorrow =>
      'Demain, une nouvelle question vous attend.';

  @override
  String get exploreHeroEyebrow => 'Pour ce soir';

  @override
  String weeklyInsightAnswers(int answers) {
    String _temp0 = intl.Intl.pluralLogic(
      answers,
      locale: localeName,
      other: 'Cette semaine, vous avez répondu ensemble à $answers questions.',
      one: 'Cette semaine, vous avez répondu ensemble à 1 question.',
    );
    return '$_temp0';
  }

  @override
  String weeklyInsightSame(int same) {
    String _temp0 = intl.Intl.pluralLogic(
      same,
      locale: localeName,
      other: 'Sur $same d’entre elles, vous pensiez pareil.',
      one: 'Sur 1 d’entre elles, vous pensiez pareil.',
    );
    return '$_temp0';
  }

  @override
  String weeklyInsightPlay(int games) {
    String _temp0 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: 'Cette semaine, vous avez fait $games jeux ensemble.',
      one: 'Cette semaine, vous avez fait 1 jeu ensemble.',
    );
    return '$_temp0';
  }

  @override
  String get usCalendarDetail =>
      'Votre rythme, vos dates importantes et vos projets';

  @override
  String get discussNewMessages => 'Nouveaux messages';

  @override
  String get discussJumpLatest => 'Aller au dernier message';

  @override
  String get profilePickCharacter => 'Ou choisis un personnage';

  @override
  String profileUseCharacter(String name) {
    return 'Utiliser le personnage $name';
  }

  @override
  String get reactionGroupSpicy => 'Coquin';

  @override
  String get reactionMore => 'Tous les emojis';

  @override
  String get bondStageCuriosity => 'Curiosité';

  @override
  String get bondStageCloseness => 'Proximité';

  @override
  String get bondStageTrust => 'Confiance';

  @override
  String get bondStageSecureBase => 'Base sécurisante';

  @override
  String get bondStageDeepBond => 'Lien profond';

  @override
  String bondStageLine(String stage) {
    return 'Étape : $stage';
  }

  @override
  String bondNextLine(int n, String stage) {
    return 'Encore $n questions pour atteindre $stage';
  }

  @override
  String get bondDeepest => 'Vous êtes à l’étape la plus profonde ici';

  @override
  String get bondHeroEyebrow => 'Votre prochaine étape';

  @override
  String get bondPlayNow => 'Jouer maintenant';

  @override
  String get bondAnother => 'Un autre thème';

  @override
  String bondPlaying(String game, int n) {
    return '$game · $n questions';
  }

  @override
  String get bondKeepGoing => 'Continuez';

  @override
  String bondNextTopic(String topic) {
    return 'Ensuite : $topic';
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
