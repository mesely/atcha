// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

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
      other: 'Tage zusammen',
      one: 'Der erste Tag eurer Geschichte',
    );
    return '$_temp0';
  }

  @override
  String usDaysTogetherSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage zusammen',
      one: 'Der erste Tag eurer Geschichte',
    );
    return '$_temp0';
  }

  @override
  String usHorizonDay(int number, String distance) {
    return 'Tag $number in $distance';
  }

  @override
  String usHorizonYear(int number, String distance) {
    return 'Jahr $number in $distance';
  }

  @override
  String usHorizonDayTomorrow(int number) {
    return 'Tag $number ist morgen';
  }

  @override
  String usHorizonYearTomorrow(int number) {
    return 'Jahr $number ist morgen';
  }

  @override
  String usDistanceDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tagen',
      one: '$count Tag',
    );
    return '$_temp0';
  }

  @override
  String usDistanceWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Wochen',
      one: '$count Woche',
    );
    return '$_temp0';
  }

  @override
  String usDistanceMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Monaten',
      one: '$count Monat',
    );
    return '$_temp0';
  }

  @override
  String get usSoloTitle => 'Dieser Ort gehört euch beiden.';

  @override
  String get usSoloMessage =>
      'Sobald dein Schatz dabei ist, sammelt sich eure Geschichte hier.';

  @override
  String get usSoloAction => 'Lade deinen Schatz ein';

  @override
  String get timelineDailyQuestion => 'Frage des Tages';

  @override
  String get timelineToneLight => 'Leicht';

  @override
  String get timelineToneDeep => 'Tief';

  @override
  String get timelineToneFlirty => 'Flirty';

  @override
  String get timelineGame => 'Spiel';

  @override
  String get timelineMemoryTrip => 'Reise';

  @override
  String get timelineMemoryDate => 'Date';

  @override
  String get timelineMemoryHome => 'Zuhause';

  @override
  String get timelineMemoryMilestone => 'Meilenstein';

  @override
  String timelineMemoryByPartner(String name) {
    return 'Von $name hinzugefügt';
  }

  @override
  String insightAnsweredTogether(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ihr habt $count Fragen gemeinsam beantwortet.',
      one: 'Ihr habt $count Frage gemeinsam beantwortet.',
    );
    return '$_temp0';
  }

  @override
  String insightTopPack(String pack) {
    return 'Am meisten habt ihr über $pack gesprochen.';
  }

  @override
  String insightSameChoice(int same, int total) {
    return 'Bei Auswahlfragen habt ihr $same von $total Mal dasselbe gewählt.';
  }

  @override
  String insightMemoriesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ihr habt $count Erinnerungen hinzugefügt.',
      one: 'Ihr habt $count Erinnerung hinzugefügt.',
    );
    return '$_temp0';
  }

  @override
  String insightGamesCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ihr habt $count Spiele beendet.',
      one: 'Ihr habt $count Spiel beendet.',
    );
    return '$_temp0';
  }

  @override
  String milestoneOrdinal(int number) {
    return '$number.';
  }

  @override
  String get milestoneStoryStartLabel => 'Tag eins · eure Geschichte beginnt';

  @override
  String milestoneConnectedLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tage seit eurem Start bei Atcha HS',
      one: 'Tag eins · ihr seid gemeinsam bei Atcha HS',
    );
    return '$_temp0';
  }

  @override
  String get milestoneConnectedYearLabel => 'Ihr seid gemeinsam bei Atcha HS';

  @override
  String get milestoneDayLabel => 'Tage zusammen';

  @override
  String milestoneYearLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Jahre zusammen',
      one: 'Jahr zusammen',
    );
    return '$_temp0';
  }

  @override
  String milestoneAnswersLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'gemeinsam beantwortete Fragen',
      one: 'gemeinsam beantwortete Frage',
    );
    return '$_temp0';
  }

  @override
  String get milestoneFirstAnswerNumeral => 'Erste';

  @override
  String get milestoneFirstAnswerLabel => 'gemeinsame Antwort';

  @override
  String milestoneOnThisDayNumeral(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vor $count Jahren',
      one: 'Vor $count Jahr',
    );
    return '$_temp0';
  }

  @override
  String get milestoneOnThisDayLabel => 'an diesem Tag';

  @override
  String get commonRetry => 'Erneut versuchen';

  @override
  String get commonCancel => 'Abbrechen';

  @override
  String get commonClose => 'Schließen';

  @override
  String get commonContinue => 'Weiter';

  @override
  String get commonDone => 'Fertig';

  @override
  String get commonLoading => 'Wird geladen';

  @override
  String get commonSkipForNow => 'Später';

  @override
  String get navToday => 'Heute';

  @override
  String get navPlay => 'Spielen';

  @override
  String get navUs => 'Wir';

  @override
  String get you => 'Du';

  @override
  String get partnerFallbackName => 'Dein Schatz';

  @override
  String get coupleMarkLabel => 'Profil und Einstellungen';

  @override
  String get answerHidden => 'Antwort verborgen';

  @override
  String get answerHiddenAnswered =>
      'Beantwortet; öffnet sich, wenn ihr beide geantwortet habt';

  @override
  String get revealCompleted => 'Antworten aufgedeckt';

  @override
  String get reactionMeToo => 'Ich auch';

  @override
  String get statusSending => 'Wird gesendet';

  @override
  String get statusSent => 'Gesendet';

  @override
  String get statusWaiting => 'Warte auf Verbindung';

  @override
  String get statusFailed => 'Senden fehlgeschlagen';

  @override
  String get statusOffline =>
      'Offline – deine Antwort ist auf diesem Gerät gespeichert';

  @override
  String get offlineBanner =>
      'Du bist offline. Deine Antworten sind gespeichert und werden gesendet, sobald du wieder verbunden bist.';

  @override
  String stepProgress(int current, int total) {
    return 'Schritt $current von $total';
  }

  @override
  String progressOf(int current, int total) {
    return '$current von $total';
  }

  @override
  String charactersRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch $count Zeichen',
      one: 'Noch 1 Zeichen',
      zero: 'Zeichenlimit erreicht',
    );
    return '$_temp0';
  }

  @override
  String get badgeNew => 'Neu';

  @override
  String countBadgeLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count neu',
    );
    return '$_temp0';
  }

  @override
  String scaleValueLabel(int value, int max) {
    return '$value von $max';
  }

  @override
  String typeToConfirm(String word) {
    return 'Gib „$word“ ein, um zu bestätigen.';
  }

  @override
  String get sheetDragHandle => 'Zum Schließen nach unten wischen';

  @override
  String mediaTileMore(int count) {
    return '+$count';
  }

  @override
  String get errorTitle => 'Da ist etwas schiefgelaufen';

  @override
  String get failureOffline =>
      'Keine Verbindung. Versuch es noch mal, sobald du online bist.';

  @override
  String get failureTimeout =>
      'Das hat zu lange gedauert. Versuch es gleich noch mal.';

  @override
  String get failureNotAuthenticated =>
      'Deine Sitzung ist abgelaufen. Bitte melde dich erneut an.';

  @override
  String get failureAuthInvalidCredentials =>
      'E-Mail oder Passwort ist falsch.';

  @override
  String get failureAuth =>
      'Anmeldung fehlgeschlagen. Versuch es gleich noch mal.';

  @override
  String get failureInviteInvalid =>
      'Diese Einladung gilt nicht mehr. Du kannst nach einem neuen Code fragen.';

  @override
  String get failureInviteExpired =>
      'Diese Einladung ist abgelaufen. Du kannst nach einem neuen Code fragen.';

  @override
  String get failureInviteOwn =>
      'Das ist dein eigener Einladungscode. Teile ihn mit deinem Schatz.';

  @override
  String get failureInviteUnavailable =>
      'Dieser Code gehört einem anderen Paar.';

  @override
  String get failureAlreadyConnected => 'Du bist schon mit jemandem verbunden.';

  @override
  String get failureAlreadyRevealed =>
      'Die Antworten sind schon offen und lassen sich nicht mehr ändern.';

  @override
  String get failurePremiumRequired => 'Das gibt es mit Atcha+.';

  @override
  String get failureFreeLimitReached =>
      'Die kostenlosen Runden für heute sind vorbei. Bis morgen!';

  @override
  String get failurePartnerRequired =>
      'Dafür muss dein Schatz auch dabei sein.';

  @override
  String get failureToneNotEnabled =>
      'Flirty-Fragen sind gerade aus. Du kannst sie in den Einstellungen einschalten.';

  @override
  String get failureTooManyPhotos => 'Ihr habt das Fotolimit erreicht.';

  @override
  String get failureRateLimited =>
      'Mal langsam. Versuch es in ein paar Minuten noch mal.';

  @override
  String get failureNotFound => 'Das konnten wir nicht finden.';

  @override
  String get failureInvalidAnswer =>
      'Diese Antwort konnte nicht gespeichert werden. Bitte prüf sie.';

  @override
  String get failureInvalidName => 'Bitte gib einen gültigen Namen ein.';

  @override
  String get failureInvalidDate => 'Bitte wähle ein gültiges Datum.';

  @override
  String get failureNoContent => 'Gerade gibt es nichts Neues.';

  @override
  String get failureInvalidRequest => 'Das geht gerade nicht.';

  @override
  String get failureUnknown =>
      'Etwas Unerwartetes ist passiert. Versuch es noch mal.';

  @override
  String get envMissingTitle => 'Konfiguration fehlt';

  @override
  String get envMissingBody =>
      'Gib SUPABASE_URL und SUPABASE_ANON_KEY mit --dart-define an.';

  @override
  String get welcomeTitle => 'Jeden Tag ein bisschen näher.';

  @override
  String get welcomeStart => 'Los geht’s';

  @override
  String get welcomeHaveCode => 'Ich habe einen Einladungscode';

  @override
  String get authEmailTitle => 'Fangen wir mit deiner E-Mail an.';

  @override
  String get authEmailBody =>
      'Wir schicken dir einen 6-stelligen Anmeldecode. Kein Passwort, nichts zum Merken.';

  @override
  String get authEmailLabel => 'Deine E-Mail-Adresse';

  @override
  String get authEmailHint => 'name@beispiel.de';

  @override
  String get authEmailInvalid =>
      'Die Adresse sieht unvollständig aus. Schaust du noch mal drüber?';

  @override
  String get authSendCode => 'Code senden';

  @override
  String get authOrDivider => 'oder';

  @override
  String get authContinueApple => 'Weiter mit Apple';

  @override
  String get authContinueGoogle => 'Weiter mit Google';

  @override
  String get authPrivacyNote =>
      'Wir nutzen deine Adresse nur für die Anmeldung. Eure Antworten bleiben unter euch.';

  @override
  String get authRateLimited =>
      'In kurzer Zeit wurden mehrere Codes angefordert. Versuch es in einer Minute noch mal.';

  @override
  String get authProviderFailed =>
      'Die Anmeldung wurde nicht abgeschlossen. Versuch es noch mal oder mach mit deiner E-Mail weiter.';

  @override
  String get authCodeTitle => 'Schau in dein Postfach.';

  @override
  String get authCodeSentTo => 'Wir haben einen 6-stelligen Code geschickt an:';

  @override
  String get authCodeFieldLabel => '6-stelliger Anmeldecode';

  @override
  String get authCodeWrong =>
      'Der Code passt nicht oder ist abgelaufen. Du kannst einen neuen anfordern.';

  @override
  String get authVerify => 'Bestätigen';

  @override
  String get authResend => 'Neuen Code senden';

  @override
  String authResendIn(int seconds) {
    return 'Neuer Code in $seconds s';
  }

  @override
  String get authCodeResent => 'Wir haben dir einen neuen Code geschickt.';

  @override
  String get authChangeEmail => 'E-Mail ändern';

  @override
  String get authCodeSpamHint =>
      'Nicht gefunden? Schau auch im Spam-Ordner nach.';

  @override
  String get onboardingBack => 'Zurück';

  @override
  String get onboardingNameTitle => 'Wie dürfen wir dich nennen?';

  @override
  String get onboardingNameBody =>
      'Dein Vorname reicht. So sieht dich dein Schatz.';

  @override
  String get onboardingNameHint => 'Dein Vorname';

  @override
  String get onboardingUsTitle => 'Seit wann seid ihr zusammen?';

  @override
  String get onboardingUsBody =>
      'Wenn du magst, trag den Tag ein, an dem alles begann – wir denken dann an eure besonderen Tage. Nur ihr beide seht ihn.';

  @override
  String get onboardingDateLabel => 'Startdatum';

  @override
  String get onboardingDatePlaceholder => 'Datum wählen';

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
      other: '$countString Tage',
      one: '1 Tag',
      zero: 'Heute',
    );
    return '$_temp0';
  }

  @override
  String get onboardingDateSheetTitle => 'Wann hat es begonnen?';

  @override
  String get onboardingLongDistance => 'Fernbeziehung';

  @override
  String get onboardingLongDistanceDetail =>
      'Wenn ihr in verschiedenen Städten oder Ländern lebt.';

  @override
  String get onboardingLater => 'Später';

  @override
  String get onboardingConnectTitle => 'Jetzt verbinden wir euch beide.';

  @override
  String get connectTitle => 'Mit deinem Schatz verbinden';

  @override
  String get connectInviteBody =>
      'Schick deinem Schatz den Link oder sag einfach den Code.';

  @override
  String get connectEnterBody =>
      'Gib den 8-stelligen Code ein, den du bekommen hast.';

  @override
  String connectCodeSemantics(String code) {
    return 'Einladungscode $code';
  }

  @override
  String get connectCopied => 'Kopiert';

  @override
  String get connectShare => 'Link teilen';

  @override
  String get connectShareAgain => 'Erneut teilen';

  @override
  String get connectShareSubject => 'Eine Einladung zu Atcha HS';

  @override
  String connectShareMessage(String link, String code) {
    return 'Ich habe dir bei Atcha HS eine Frage hinterlassen. Beantworte sie auch, dann öffnen sich unsere Antworten zusammen: $link\nUnser Code: $code';
  }

  @override
  String get connectRegenerate => 'Neuen Code erstellen';

  @override
  String get connectRegenerated =>
      'Dein neuer Code ist bereit. Der alte funktioniert nicht mehr.';

  @override
  String get connectCancelInvite => 'Einladung zurückziehen';

  @override
  String get connectCancelTitle => 'Einladung zurückziehen?';

  @override
  String get connectCancelBody =>
      'Mit diesem Code kann niemand mehr beitreten. Du kannst jederzeit einen neuen erstellen.';

  @override
  String get connectCancelKeep => 'Behalten';

  @override
  String get connectCancelled => 'Einladung zurückgezogen.';

  @override
  String get connectNoInvite => 'Du hast gerade keine offene Einladung.';

  @override
  String get connectCreate => 'Einladungscode erstellen';

  @override
  String get connectViewInvite => 'Einladung ansehen';

  @override
  String get connectCodeFieldLabel => 'Einladungscode';

  @override
  String connectInvitedYou(String name) {
    return '$name hat dir eine Frage hinterlassen.';
  }

  @override
  String get connectInvitedYouAnonymous =>
      'Jemand hat dir eine Frage hinterlassen.';

  @override
  String get connectJoinBody =>
      'Beantworte sie auch, dann öffnen sich beide Antworten zusammen. Danach wartet jeden Tag eine neue Frage auf euch.';

  @override
  String get connectJoin => 'Beitreten';

  @override
  String get connectOtherCode => 'Anderen Code eingeben';

  @override
  String get joinProblemInvalidTitle => 'Diese Einladung gilt nicht mehr.';

  @override
  String get joinProblemInvalidBody =>
      'Du kannst nach einem neuen Code fragen.';

  @override
  String get joinProblemMalformedTitle => 'Das ist kein Einladungscode.';

  @override
  String get joinProblemMalformedBody =>
      'Codes haben 8 Zeichen und enthalten nie 0, O, 1 oder I. Prüfst du ihn noch einmal?';

  @override
  String get joinProblemExpiredTitle => 'Diese Einladung ist abgelaufen.';

  @override
  String get joinAskNewCode =>
      'Du kannst deinen Schatz nach einem neuen Code fragen.';

  @override
  String get joinProblemOwnTitle => 'Das ist deine eigene Einladung.';

  @override
  String get joinProblemOwnBody =>
      'Schick diesen Code deinem Schatz. Ihr seid verbunden, sobald er oder sie beitritt.';

  @override
  String get joinProblemOwnAction => 'Meine Einladung zeigen';

  @override
  String get joinProblemConnectedTitle =>
      'Du bist schon mit jemandem verbunden.';

  @override
  String get joinProblemConnectedBody =>
      'Um eine neue Einladung anzunehmen, beende zuerst deine aktuelle Verbindung in den Einstellungen.';

  @override
  String get joinProblemUnavailableTitle =>
      'Dieser Code gehört einem anderen Paar.';

  @override
  String get joinProblemRateLimitedTitle => 'Lass uns kurz Pause machen.';

  @override
  String get joinProblemRateLimitedBody =>
      'In kurzer Zeit wurden viele Codes ausprobiert. Versuch es etwas später noch mal.';

  @override
  String get joinProblemOfflineTitle => 'Du bist offline.';

  @override
  String get joinProblemOfflineBody =>
      'Versuch es noch mal, sobald du verbunden bist.';

  @override
  String get joinBackToToday => 'Zurück zu Heute';

  @override
  String get joinSignedOutTitle => 'Du wurdest eingeladen.';

  @override
  String get joinSignedOutBody =>
      'Melde dich zuerst an. Dann siehst du, wer dich eingeladen hat, und trittst mit einem Tipp bei.';

  @override
  String get joinSignIn => 'Anmelden';

  @override
  String get joinChecking => 'Einladung wird geprüft';

  @override
  String get connectedTitle => 'Ihr seid verbunden.';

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
      other: 'Seit $countString Tagen zusammen.',
      one: 'Seit 1 Tag zusammen.',
      zero: 'Eure Geschichte beginnt heute.',
    );
    return '$_temp0';
  }

  @override
  String get connectedRestoredTitle => 'Euer alter Ort ist wieder da.';

  @override
  String get connectedRestoredBody =>
      'Alles, was ihr gesammelt habt, ist noch genau da, wo ihr es gelassen habt.';

  @override
  String connectedPairLabel(String you, String partner) {
    return '$you und $partner';
  }

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get placeholderBody => 'Diese Seite ist noch in Arbeit.';

  @override
  String get todayEyebrowToday => 'Heute';

  @override
  String get answerToneLight => 'Leicht';

  @override
  String get answerToneDeep => 'Tief';

  @override
  String get answerToneFlirty => 'Flirty';

  @override
  String get todayAnswer => 'Antworten';

  @override
  String get todaySoloAnsweredCopy =>
      'Deine Antwort ist gespeichert. Ihr öffnet sie zusammen, sobald dein Schatz dabei ist.';

  @override
  String todayPartnerAnsweredCopy(String name) {
    return '$name hat geantwortet. Sobald deine Antwort da ist, öffnen sich beide zusammen.';
  }

  @override
  String todayAlmostCopy(String name) {
    return '$name hat geantwortet. Sobald deine Antwort ankommt, öffnen sich beide zusammen.';
  }

  @override
  String get todayReveal => 'Antworten öffnen';

  @override
  String get todayReact => 'Reagieren';

  @override
  String get todayReactedCopy =>
      'Das war’s für heute. Morgen kommt eine neue Frage.';

  @override
  String get todayInvite => 'Lade deinen Schatz ein';

  @override
  String get todayEmptyTitle => 'Die Frage des Tages ist unterwegs.';

  @override
  String get todayEmptyBody => 'Gleich ist sie da.';

  @override
  String answerPrivacy(String name) {
    return 'Deine Antwort bleibt verborgen, bis auch $name geantwortet hat.';
  }

  @override
  String get answerPrivacySolo =>
      'Deine Antwort bleibt verborgen, bis dein Schatz dabei ist und antwortet.';

  @override
  String get answerTextHint => 'Schreib, was dir einfällt…';

  @override
  String get answerWhoMe => 'Ich';

  @override
  String get answerEdit => 'Bearbeiten';

  @override
  String get answerSaveEdit => 'Speichern';

  @override
  String get answerDiscardTitle => 'Änderungen verwerfen?';

  @override
  String get answerDiscardBody =>
      'Deine Änderungen werden nicht gespeichert; deine bisherige Antwort bleibt, wie sie war.';

  @override
  String get answerDiscardConfirm => 'Änderungen verwerfen';

  @override
  String answerScale(int value, int steps) {
    return '$value/$steps';
  }

  @override
  String answerScaleWithLabel(int value, int steps, String label) {
    return '$value/$steps · $label';
  }

  @override
  String get revealAddNote => 'Notiz hinzufügen';

  @override
  String get openTitle => 'Offene Fragen';

  @override
  String get openSubtitle =>
      'Aus den letzten 30 Tagen: Fragen, die ihr noch nicht zusammen geöffnet habt.';

  @override
  String openStatusPartner(String name) {
    return '$name hat geantwortet';
  }

  @override
  String get openStatusMine => 'Deine Antwort ist da';

  @override
  String get openStatusNone => 'Noch keine Antworten';

  @override
  String get openEmptyTitle => 'Alles geöffnet.';

  @override
  String get openEmptyBody =>
      'Ihr habt alle Fragen der letzten 30 Tage zusammen geöffnet.';

  @override
  String get answerNotFoundTitle => 'Diese Frage lässt sich nicht öffnen.';

  @override
  String get answerNotFoundBody =>
      'Der Link ist vielleicht alt oder fehlerhaft. Die Frage des Tages wartet auf dich.';

  @override
  String get todayViewAnswers => 'Antworten ansehen';

  @override
  String quoted(String text) {
    return '„$text“';
  }

  @override
  String get playSoloTitle => 'Spiele sind für euch beide.';

  @override
  String get playSoloMessage =>
      'Sobald dein Schatz dabei ist, könnt ihr zusammen spielen und sehen, wie gut ihr euch kennt.';

  @override
  String get playSoloAction => 'Lade deinen Schatz ein';

  @override
  String get playStart => 'Spielen';

  @override
  String playRoundSize(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Fragen',
      one: '1 Frage',
    );
    return '$_temp0';
  }

  @override
  String get playLockedPremium => 'Atcha+';

  @override
  String playFreeNote(int count) {
    return 'Im kostenlosen Plan könnt ihr $count Runden am Tag spielen.';
  }

  @override
  String get playLoadErrorTitle => 'Die Spiele konnten nicht geladen werden.';

  @override
  String get playModeMatch => 'Übereinstimmung';

  @override
  String get playModeWho => 'Wer von uns';

  @override
  String get gamePackMixed => 'Gemischt';

  @override
  String get gamePackLockedHint => 'Mit Atcha+';

  @override
  String get gameStart => 'Starten';

  @override
  String get gameFreeLimitAction => 'Atcha+ ansehen';

  @override
  String get gameInviteAction => 'Lade deinen Schatz ein';

  @override
  String get gameNotFoundTitle => 'Dieses Spiel gibt es nicht mehr.';

  @override
  String sessionProgress(int index, int total) {
    return '$index/$total';
  }

  @override
  String sessionProgressSemantics(int index, int total) {
    return 'Frage $index von $total';
  }

  @override
  String get sessionNext => 'Weiter';

  @override
  String get sessionSend => 'Senden';

  @override
  String get sessionPrivacy =>
      'Deine Antworten bleiben verborgen, bis ihr beide fertig seid.';

  @override
  String get sessionWaitingTitle => 'Deine Runde ist fertig.';

  @override
  String sessionWaitingBody(String name) {
    return 'Jetzt ist $name dran. Danach öffnen sich die Ergebnisse für euch beide.';
  }

  @override
  String sessionPartnerProgress(int done, int total, String name) {
    return '$name · $done/$total';
  }

  @override
  String get sessionBackToPlay => 'Zurück zu Spielen';

  @override
  String get sessionSending => 'Wird gesendet';

  @override
  String get sessionQueued => 'Wird gesendet, sobald du wieder online bist';

  @override
  String get sessionPlayAgain => 'Noch eine Runde';

  @override
  String get sessionNotFoundTitle => 'Diese Runde lässt sich nicht öffnen.';

  @override
  String get sessionNotFoundBody =>
      'Der Link ist vielleicht alt oder fehlerhaft.';

  @override
  String get sessionLoadErrorTitle => 'Die Runde konnte nicht geladen werden.';

  @override
  String get commonBack => 'Zurück';

  @override
  String get commonSave => 'Speichern';

  @override
  String get ideasTitle => 'Date-Ideen';

  @override
  String get ideasLead =>
      'Kleine Dinge für euch zwei. Wo und wann, entscheidet ihr.';

  @override
  String get ideasPlaceAll => 'Alle';

  @override
  String get ideasSavedFilter => 'Gespeichert';

  @override
  String get ideasSave => 'Speichern';

  @override
  String get ideasSavedState => 'Gespeichert';

  @override
  String get ideasEmptyTitle => 'Keine Ideen mit dieser Auswahl.';

  @override
  String get ideasEmptyMessage => 'Entferne einen Filter, um mehr zu sehen.';

  @override
  String get ideasClearFilters => 'Filter zurücksetzen';

  @override
  String get ideasSavedEmptyTitle => 'Ihr habt noch keine Idee gespeichert.';

  @override
  String get ideasSavedEmptyMessage =>
      'Speichert eine Idee, die euch gefällt – ihr seht sie beide hier und unter Wir.';

  @override
  String get ideasLoadErrorTitle => 'Die Ideen konnten nicht geladen werden.';

  @override
  String get ideasTagEvde => 'Zu Hause';

  @override
  String get ideasTagDisarida => 'Draußen';

  @override
  String get ideasTagUcretsiz => 'Kostenlos';

  @override
  String get ideasTagDusukButce => 'Kleines Budget';

  @override
  String get ideasTagOrtaButce => 'Mittleres Budget';

  @override
  String get ideasTagKisa => 'Kurz';

  @override
  String get ideasTagSpontane => 'Spontan';

  @override
  String get ideasTagRomantik => 'Romantisch';

  @override
  String get ideasTagEglenceli => 'Lustig';

  @override
  String get ideasTagYemek => 'Essen';

  @override
  String get ideasTagKultur => 'Kultur';

  @override
  String get ideasTagUzakMesafe => 'Fernbeziehung';

  @override
  String get timelineIdeaSavedByMe => 'Von dir gespeichert';

  @override
  String timelineIdeaSavedByPartner(String name) {
    return 'Von $name gespeichert';
  }

  @override
  String get memoryNewTitle => 'Neue Erinnerung';

  @override
  String get memoryEditTitle => 'Erinnerung bearbeiten';

  @override
  String get memoryFieldTitle => 'Titel';

  @override
  String get memoryTitleHint => 'Unser erstes Konzert';

  @override
  String get memoryFieldDate => 'Wann';

  @override
  String get memoryDateSheetTitle => 'Wann war das?';

  @override
  String get memoryFieldCategory => 'Was für eine Erinnerung?';

  @override
  String get memoryCategoryMoment => 'Moment';

  @override
  String get memoryCategoryOther => 'Sonstiges';

  @override
  String get memoryFieldLocation => 'Ort (optional)';

  @override
  String get memoryLocationHint => 'Am See';

  @override
  String get memoryLocationNote =>
      'Gespeichert wird nur, was du eintippst; dein Standort wird nicht erfasst.';

  @override
  String get memoryFieldBody => 'Die Geschichte (optional)';

  @override
  String get memoryBodyHint => 'Was euch von diesem Tag geblieben ist…';

  @override
  String get memoryPhotosTitle => 'Fotos';

  @override
  String memoryPhotosCount(int count, int max) {
    return '$count/$max';
  }

  @override
  String get memoryAddPhoto => 'Foto hinzufügen';

  @override
  String get memoryRemovePhoto => 'Foto entfernen';

  @override
  String get memoryPhotoPrivacy =>
      'Fotos seht nur ihr beide. Vor dem Hochladen entfernen wir Standort- und Gerätedaten.';

  @override
  String get memoryPhotoUploading => 'Wird hochgeladen';

  @override
  String get memoryPhotoFailed => 'Hochladen fehlgeschlagen';

  @override
  String get memoryPhotoRetry => 'Erneut versuchen';

  @override
  String get memoryPhotoUnreadable =>
      'Dieses Foto ließ sich nicht öffnen. Probier ein anderes.';

  @override
  String get memoryPhotoTooLarge => 'Dieses Foto ist zu groß.';

  @override
  String get memoryPhotoPermission =>
      'Atcha HS hat keinen Zugriff auf deine Fotos. Du kannst ihn in den Einstellungen deines Handys erlauben.';

  @override
  String memoryPhotosPartialFail(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Erinnerung gespeichert; $count Fotos konnten nicht hochgeladen werden.',
      one: 'Erinnerung gespeichert; 1 Foto konnte nicht hochgeladen werden.',
    );
    return '$_temp0';
  }

  @override
  String get memorySave => 'Speichern';

  @override
  String get memoryDone => 'Fertig';

  @override
  String get memorySaved => 'Erinnerung gespeichert.';

  @override
  String get memoryDiscardTitle => 'Änderungen verwerfen?';

  @override
  String get memoryDiscardBody =>
      'Nicht gespeicherte Änderungen gehen verloren.';

  @override
  String get memoryDiscardConfirm => 'Verwerfen';

  @override
  String get memoryDeleteTitle => 'Diese Erinnerung löschen?';

  @override
  String get memoryDeleteBody =>
      'Sie wird für euch beide gelöscht, mitsamt Fotos. Das lässt sich nicht rückgängig machen.';

  @override
  String get memoryDeleteConfirm => 'Erinnerung löschen';

  @override
  String get memoryEditAction => 'Bearbeiten';

  @override
  String get memoryDeleteAction => 'Löschen';

  @override
  String get memoryNotFoundTitle => 'Diese Erinnerung gibt es nicht mehr.';

  @override
  String get memoryNotFoundBody =>
      'Sie wurde vielleicht gelöscht oder gehört zu einem anderen Bereich.';

  @override
  String get memoryLoadErrorTitle =>
      'Die Erinnerung konnte nicht geladen werden.';

  @override
  String memoryPhotoOf(int index) {
    return 'Foto $index';
  }

  @override
  String get datesTitle => 'Wichtige Tage';

  @override
  String get datesAdd => 'Tag hinzufügen';

  @override
  String get datesEmptyTitle => 'Noch keine Tage.';

  @override
  String get datesEmptyMessage =>
      'Tragt Geburtstage oder euer erstes Date ein – wenn sie näher rücken, seht ihr einen ruhigen Hinweis.';

  @override
  String get datesKindAnniversary => 'Jahrestag';

  @override
  String get datesKindBirthday => 'Geburtstag';

  @override
  String get datesKindCustom => 'Besonderer Tag';

  @override
  String get datesEveryYear => 'Jedes Jahr';

  @override
  String get datesOnce => 'Einmalig';

  @override
  String get datesToday => 'Heute';

  @override
  String get datesTomorrow => 'Morgen';

  @override
  String datesInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'in $count Tagen',
      one: 'in 1 Tag',
    );
    return '$_temp0';
  }

  @override
  String datesInWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'in $count Wochen',
      one: 'in 1 Woche',
    );
    return '$_temp0';
  }

  @override
  String datesInMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'in $count Monaten',
      one: 'in 1 Monat',
    );
    return '$_temp0';
  }

  @override
  String get datesPast => 'Vorbei';

  @override
  String get datesSheetNew => 'Neuer Tag';

  @override
  String get datesSheetEdit => 'Tag bearbeiten';

  @override
  String get datesFieldTitle => 'Name';

  @override
  String get datesTitleHint => 'Unser erstes Date';

  @override
  String get datesFieldDate => 'Datum';

  @override
  String get datesRecurring => 'Jedes Jahr wiederholen';

  @override
  String get datesDeleteTitle => 'Diesen Tag löschen?';

  @override
  String get datesDeleteBody => 'Er verschwindet für euch beide aus der Liste.';

  @override
  String get datesDeleteConfirm => 'Tag löschen';

  @override
  String get datesLoadErrorTitle => 'Die Tage konnten nicht geladen werden.';

  @override
  String get usAddMemory => 'Erinnerung hinzufügen';

  @override
  String get usDatesLink => 'Wichtige Tage';

  @override
  String get datesStoryAnniversary => 'Euer Jahrestag';

  @override
  String datesStorySince(String date) {
    return 'Seit $date';
  }

  @override
  String get premiumEyebrow => 'Atcha+';

  @override
  String get premiumTitle => 'Mehr von euch, zusammen.';

  @override
  String get premiumLead =>
      'Erinnerungen, Gespräche und das Wochenspiel bleiben immer kostenlos. Atcha+ öffnet alle drei Erlebnisse von Heute und ganz Entdecken für euch beide.';

  @override
  String get premiumPlansTitle => 'Wähle einen Plan';

  @override
  String get premiumMonthly => 'Monatlich';

  @override
  String get premiumYearly => 'Jährlich';

  @override
  String get premiumContinue => 'Weiter';

  @override
  String get premiumRestore => 'Käufe wiederherstellen';

  @override
  String get premiumTerms =>
      'Das Abo verlängert sich am Ende jedes Zeitraums, bis du es kündigst. Kündigen kannst du jederzeit in den Einstellungen von App Store oder Google Play; es bleibt bis zum Ende des Zeitraums aktiv.';

  @override
  String get premiumStoreUnavailable =>
      'Der Store antwortet gerade nicht. Versuch es gleich noch mal, um die Preise zu sehen.';

  @override
  String get premiumStoreUnavailableShort => 'Store nicht erreichbar';

  @override
  String get premiumPending =>
      'Deine Zahlung wird vom Store bearbeitet. Atcha+ öffnet sich automatisch, sobald sie bestätigt ist.';

  @override
  String get premiumReceiptInUse =>
      'Das Abo dieses Store-Kontos gehört zu einem anderen Atcha-HS-Konto.';

  @override
  String get premiumInvalid =>
      'Der Kauf konnte nicht bestätigt werden. Falls dir etwas berechnet wurde, wende dich an den Support.';

  @override
  String get premiumTryLater =>
      'Der Kauf lässt sich gerade nicht bestätigen. Falls dir etwas berechnet wurde, keine Sorge: Wir versuchen es automatisch erneut.';

  @override
  String get premiumUnknownError =>
      'Der Kauf konnte nicht abgeschlossen werden. Dir wurde nichts berechnet.';

  @override
  String get premiumNothingToRestore =>
      'Kein Abo zum Wiederherstellen gefunden.';

  @override
  String get premiumActiveTitle => 'Atcha+ ist aktiv.';

  @override
  String get premiumActiveByMe => 'Du hast Atcha+ für euch beide aktiviert.';

  @override
  String premiumActiveByPartner(String name) {
    return '$name hat Atcha+ für euch beide aktiviert.';
  }

  @override
  String premiumRenews(String date) {
    return 'Verlängert sich am $date.';
  }

  @override
  String premiumEnds(String date) {
    return 'Verlängerung aus; aktiv bis $date.';
  }

  @override
  String get premiumManage => 'Abo verwalten';

  @override
  String get premiumWelcome => 'Atcha+ ist für euch beide aktiv.';

  @override
  String get settingsName => 'Dein Name';

  @override
  String get settingsNameSheet => 'Wie dürfen wir dich nennen?';

  @override
  String get settingsStartDate => 'Der Tag, an dem ihr zusammengekommen seid';

  @override
  String get settingsStartDateEmpty => 'Nicht festgelegt';

  @override
  String get settingsLongDistance => 'Fernbeziehung';

  @override
  String get settingsLongDistanceDetail =>
      'Zeigt Fragen und Ideen für Fernbeziehungen zuerst.';

  @override
  String settingsConnectedWith(String name) {
    return 'Verbunden mit $name';
  }

  @override
  String get settingsUnlink => 'Verbindung lösen';

  @override
  String get settingsUnlinkTitle => 'Du bist dabei, die Verbindung zu lösen';

  @override
  String get settingsUnlinkBody =>
      'Euer gemeinsamer Bereich schließt sich sofort für euch beide: Antworten, Spiele, Erinnerungen und Fotos sind nicht mehr sichtbar. Verbindet ihr beide euch innerhalb von 30 Tagen wieder, kommt alles zurück; danach wird es endgültig gelöscht.';

  @override
  String get settingsUnlinkExportFirst => 'Zuerst meine Daten herunterladen';

  @override
  String get settingsUnlinkConfirmTitle => 'Verbindung jetzt lösen?';

  @override
  String get settingsUnlinkConfirmBody =>
      'Auch dein Schatz verliert den Zugang zu eurem gemeinsamen Bereich.';

  @override
  String get settingsUnlinkWord => 'lösen';

  @override
  String get settingsUnlinked => 'Verbindung gelöst.';

  @override
  String get settingsSectionQuestions => 'Fragen';

  @override
  String get settingsFlirty => 'Flirty-Fragen';

  @override
  String get settingsSectionNotifications => 'Mitteilungen';

  @override
  String get settingsPushAllow => 'Mitteilungen erlauben';

  @override
  String get settingsPushAllowDetail =>
      'Wir sagen dir Bescheid, wenn dein Schatz antwortet oder schreibt. Höchstens zwei Erinnerungen am Tag.';

  @override
  String get settingsPushDenied => 'Mitteilungen sind aus';

  @override
  String get settingsPushDeniedDetail =>
      'Du kannst sie für Atcha HS in den Einstellungen deines Handys einschalten.';

  @override
  String get settingsPushUnavailable =>
      'Mitteilungen konnten nicht verbunden werden';

  @override
  String get settingsPushUnavailableDetail =>
      'Prüf deine Verbindung und versuch es noch mal. Deine Mitteilungseinstellungen bleiben gespeichert.';

  @override
  String get settingsNotifReminder => 'Tägliche Erinnerungen';

  @override
  String get settingsPremium => 'Atcha+';

  @override
  String get settingsPremiumOn => 'Aktiv';

  @override
  String get settingsSectionData => 'Datenschutz und Daten';

  @override
  String get settingsExport => 'Meine Daten herunterladen';

  @override
  String get settingsExportReady => 'Deine Daten sind bereit.';

  @override
  String get settingsSignOut => 'Abmelden';

  @override
  String get settingsSignOutTitle => 'Abmelden?';

  @override
  String get settingsSignOutBody =>
      'Nichts wird gelöscht; alles ist wieder da, wenn du dich anmeldest.';

  @override
  String get settingsDeleteAccount => 'Mein Konto löschen';

  @override
  String get settingsDeleteTitle => 'Konto löschen?';

  @override
  String get settingsDeleteBody =>
      'Dein Konto und euer gemeinsamer Bereich werden endgültig gelöscht: Antworten, Spiele, Erinnerungen und Fotos. Dein Schatz sieht, dass der Bereich geschlossen wurde. Ein Abo musst du separat in den Store-Einstellungen kündigen. Das lässt sich nicht rückgängig machen.';

  @override
  String get settingsDeleteWord => 'löschen';

  @override
  String get settingsDeleteConfirm => 'Mein Konto endgültig löschen';

  @override
  String get pushPromptTitle =>
      'Sollen wir dir Bescheid sagen, wenn dein Schatz antwortet?';

  @override
  String get pushPromptBody =>
      'Wenn dein Schatz antwortet oder schreibt und wenn die Frage des Tages bereit ist. Höchstens zwei Erinnerungen am Tag; jederzeit in den Einstellungen änderbar.';

  @override
  String get pushPromptAllow => 'Mitteilungen einschalten';

  @override
  String get pushPromptLater => 'Jetzt nicht';

  @override
  String get commonSeeAll => 'Alle ansehen';

  @override
  String get faceQuestion => 'Frage des Tages';

  @override
  String get faceWouldYouRather => 'Was wäre dir lieber?';

  @override
  String get faceCheckIn => 'Wie geht’s dir?';

  @override
  String get faceTinyChallenge => 'Mini-Challenge';

  @override
  String get faceMemory => 'Eine Erinnerung';

  @override
  String get faceConversation => 'Gespräch';

  @override
  String get faceActionPick => 'Triff deine Wahl';

  @override
  String get faceActionCheckIn => 'Zeig, wo du stehst';

  @override
  String get faceActionChallenge => 'Erledigt, ich erzähl’s';

  @override
  String get faceActionMemory => 'Erzähl davon';

  @override
  String get faceOr => 'oder';

  @override
  String get faceChallengeThen => 'Dann aufschreiben';

  @override
  String get faceConversationHint =>
      'Erst schreiben, dann persönlich darüber reden.';

  @override
  String todayGreeting(String greeting, String name) {
    return '$greeting, $name';
  }

  @override
  String get todayGreetingMorning => 'Guten Morgen';

  @override
  String get todayGreetingDay => 'Guten Tag';

  @override
  String get todayGreetingEvening => 'Guten Abend';

  @override
  String get todayGreetingNight => 'Gute Nacht';

  @override
  String get presenceNeither => 'Wartet auf euch beide';

  @override
  String presencePartnerAnswered(String name) {
    return '$name hat geantwortet, du bist dran';
  }

  @override
  String presenceYouAnswered(String name) {
    return 'Öffnet sich gemeinsam, sobald $name antwortet';
  }

  @override
  String get presenceAlmost =>
      'Deine ist unterwegs; dann öffnen sich beide zusammen';

  @override
  String get presenceBoth => 'Ihr habt beide geantwortet. Öffnet sie zusammen.';

  @override
  String get presenceRevealed =>
      'Die Antworten sind offen. Hinterlass eine Reaktion.';

  @override
  String get presenceSolo =>
      'Ihr öffnet sie zusammen, sobald dein Schatz dabei ist';

  @override
  String get presenceSoloSealed =>
      'Versiegelt; ihr öffnet sie zusammen, sobald dein Schatz dabei ist';

  @override
  String get sealedYours => 'Deine Antwort ist versiegelt';

  @override
  String sealedTheirs(String name) {
    return '$name hat die Antwort versiegelt';
  }

  @override
  String get voicesSame => 'Gleiche Wahl';

  @override
  String get voicesDiffer => 'Unterschiedlich gewählt';

  @override
  String get revealSave => 'Speichern';

  @override
  String get revealSaved => 'Gespeichert';

  @override
  String get roundOr => 'oder';

  @override
  String roundPartnerNotStarted(String name) {
    return '$name hat noch nicht angefangen';
  }

  @override
  String roundPartnerProgress(int done, int total, String name) {
    return '$name · $done/$total';
  }

  @override
  String roundPartnerDone(String name) {
    return '$name ist fertig und wartet auf dich';
  }

  @override
  String get roundStepYou => 'Deine Antwort';

  @override
  String get roundTotHint => 'Tippen oder wischen; nach der Wahl geht’s weiter';

  @override
  String get roundWhoHint => 'Wähl einen von euch';

  @override
  String get roundFlagAsk => 'Was ist das für dich?';

  @override
  String roundScenarioEyebrow(int index) {
    return 'Szenario $index';
  }

  @override
  String get roundScenarioYou => 'Was würdest du tun?';

  @override
  String roundSealedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Antworten versiegelt',
      one: '1 Antwort versiegelt',
    );
    return '$_temp0';
  }

  @override
  String get roundSealedNote => 'Sie öffnen sich, wenn ihr beide fertig seid.';

  @override
  String get deckOpen => 'Karte aufdecken';

  @override
  String get deckNext => 'Nächste Karte';

  @override
  String get deckToSummary => 'Was haben wir entdeckt?';

  @override
  String get scalePickHint => 'Wähl den Punkt, der dir am nächsten ist';

  @override
  String get scaleMiddle => 'Genau in der Mitte';

  @override
  String get answerSeal => 'Versiegeln und senden';

  @override
  String get lockedYourCopy => 'Deine Antwort';

  @override
  String get readyMoment => 'Beide Umschläge sind da.';

  @override
  String get readyLead =>
      'Ihr habt beide geantwortet. Öffnet sie zusammen – wenn ihr nebeneinander seid, im selben Moment.';

  @override
  String get askTitle => 'Stell deine eigene Frage';

  @override
  String get introHowTitle => 'So geht’s';

  @override
  String introWithPartner(String name) {
    return 'Zusammen mit $name';
  }

  @override
  String get introSecret =>
      'Deine Wahl bleibt verborgen; dann ist dein Schatz dran.';

  @override
  String get introTot1 =>
      'Schnelle Runde: tippen oder wischen, und weiter geht’s.';

  @override
  String get introWho2 => 'Zeigt ihr beide auf dieselbe Person?';

  @override
  String get introFlags2 => 'Rot oder grün? Setz deine Flagge.';

  @override
  String get gamePackMixedShort => 'Von allem etwas';

  @override
  String get introStepYouAnswer => 'Du antwortest';

  @override
  String get introStepYouPick => 'Du wählst';

  @override
  String introStepThenPartner(String name) {
    return 'Dann $name';
  }

  @override
  String get introStepReveal => 'Gemeinsam öffnen';

  @override
  String get askLead =>
      'Schreib, was du gern wissen möchtest. Öffnet die Antworten, wenn ihr beide geantwortet habt.';

  @override
  String get askText => 'Schriftliche Antwort';

  @override
  String get askChoice => 'Auswahl';

  @override
  String get askBinary => 'Eins von zwei';

  @override
  String askOption(int number) {
    return 'Option $number';
  }

  @override
  String get askAddOption => 'Option hinzufügen';

  @override
  String get askRemoveOption => 'Letzte Option entfernen';

  @override
  String get askSend => 'Frage senden';

  @override
  String get askRecent => 'Eure Fragen';

  @override
  String get askEmpty => 'Die erste Frage kommt von dir.';

  @override
  String get askInvalid =>
      'Prüf deine Frage und die Optionen. Jede Option muss anders sein.';

  @override
  String get askPartnerRequired =>
      'Verbinde dich zuerst mit deinem Schatz, um diese Frage zu teilen.';

  @override
  String get askPremium => 'Eigene Fragen stellen gehört zu Atcha+.';

  @override
  String get askExplorePremium => 'Atcha+ ansehen';

  @override
  String get askYourTurn => 'Du bist dran';

  @override
  String get askWaiting => 'Wartet auf die Antwort deines Schatzes';

  @override
  String get askRevealed => 'Gemeinsam geöffnet';

  @override
  String get savedTitle => 'Gespeichert';

  @override
  String get savedLead => 'Antworten, die ihr zusammen aufheben wollt.';

  @override
  String get savedEmptyTitle => 'Ein Ort für eure Lieblinge.';

  @override
  String get savedEmptyBody =>
      'Tipp bei einer geöffneten Antwort auf das Lesezeichen. Eure beiden Antworten bleiben hier zusammen.';

  @override
  String get savedMore => 'Mehr anzeigen';

  @override
  String get todayTogetherTitle => 'Ein bisschen mehr wir';

  @override
  String get playHubGuidesTitle => 'Wege';

  @override
  String get playHubGuidesSubtitle => 'In Ruhe, Schritt für Schritt, zusammen';

  @override
  String get playHubIdeasSubtitle => 'Kleine Dinge für euch zwei';

  @override
  String playHubIdeasMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count Ideen',
      one: '+1 Idee',
    );
    return '$_temp0';
  }

  @override
  String get playHubAskTitle => 'Stell deine eigene Frage';

  @override
  String get playHubAskBody =>
      'Schreib die Frage auf, die dich beschäftigt. Sie öffnet sich, wenn ihr beide geantwortet habt.';

  @override
  String get playHubSoloEyebrow => 'Erst einladen';

  @override
  String get guideCategoryConversation => 'Gespräch';

  @override
  String get guideCategoryAppreciation => 'Wertschätzung';

  @override
  String get guideCategoryCommunication => 'Kommunikation';

  @override
  String get guideCategoryTrust => 'Vertrauen';

  @override
  String get guideCategoryRepair => 'Versöhnung';

  @override
  String get guideCategoryRitual => 'Ritual';

  @override
  String guideMinutes(int count) {
    return '$count Min.';
  }

  @override
  String guideStepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Schritte',
      one: '1 Schritt',
    );
    return '$_temp0';
  }

  @override
  String get guideCompletedBadge => 'Geschafft';

  @override
  String get guideInProgressBadge => 'Läuft';

  @override
  String get guidesTitle => 'Wege';

  @override
  String get guidesLead =>
      'Kurze Gespräche und kleine Rituale für euch zwei, ganz in Ruhe. Jeder Weg dauert 5–15 Minuten.';

  @override
  String get guidesFeaturedEyebrow => 'Für heute Abend';

  @override
  String get guidesContinueEyebrow => 'Da weitermachen, wo ihr wart';

  @override
  String get guidesLoadErrorTitle => 'Die Wege konnten nicht geladen werden.';

  @override
  String get guidesEmptyTitle => 'Noch keine Wege.';

  @override
  String get guidesEmptyMessage =>
      'Neue Wege erscheinen hier, sobald sie dazukommen.';

  @override
  String get guideStepsTitle => 'Schritte';

  @override
  String get guideStepRead => 'Gemeinsam lesen';

  @override
  String get guideStepTogether => 'Gemeinsam machen';

  @override
  String get guideStepAnswer => 'Ihr beide antwortet';

  @override
  String get guideStepAnswerHint =>
      'Die Antworten öffnen sich, wenn ihr beide geschrieben habt.';

  @override
  String get guideStart => 'Weg starten';

  @override
  String get guideContinue => 'Weiter';

  @override
  String get guideUnlock => 'Mit Atcha+ öffnen';

  @override
  String get guideLockedNote =>
      'Die Wege öffnen sich mit Atcha+: vom Dankesagen bis zur Zeit nach einem Streit – alle.';

  @override
  String get guideToneTitle => 'Flirty-Fragen sind gerade aus.';

  @override
  String get guideToneMessage =>
      'Dieser Weg ist verborgen, weil eine*r von euch Flirty-Inhalte in den Einstellungen ausgeschaltet hat. Habt ihr sie beide an, erscheint er wieder.';

  @override
  String get guideToneAction => 'Zu den Einstellungen';

  @override
  String get guideNotFoundTitle => 'Diesen Weg gibt es nicht mehr.';

  @override
  String get guideLoadErrorTitle => 'Der Weg konnte nicht geladen werden.';

  @override
  String get guideBackToGuides => 'Zurück zu den Wegen';

  @override
  String guideSessionProgress(int index, int total) {
    return '$index/$total';
  }

  @override
  String guideSessionProgressSemantics(int index, int total) {
    return 'Schritt $index von $total';
  }

  @override
  String get guideReadEyebrow => 'Lesen';

  @override
  String get guideTogetherEyebrow => 'Gemeinsam';

  @override
  String get guideAnswerEyebrow => 'Nur deine Antwort';

  @override
  String get guideNext => 'Weiter';

  @override
  String get guideFinish => 'Abschließen';

  @override
  String get guideTimerStart => 'Timer starten';

  @override
  String get guideTimerPause => 'Pause';

  @override
  String get guideTimerResume => 'Fortsetzen';

  @override
  String get guideTimerDone => 'Zeit ist um';

  @override
  String guideTimerSemantics(String time) {
    return 'Verbleibende Zeit $time';
  }

  @override
  String get guideSealedTitle => 'Deine Antwort ist versiegelt.';

  @override
  String guideSealedBody(String name) {
    return 'Sobald $name antwortet, seht ihr sie beide. Du kannst inzwischen weitermachen.';
  }

  @override
  String get guideReadyTitle => 'Ihr habt beide geantwortet.';

  @override
  String get guideReadyBody =>
      'Öffnet die Antworten zusammen, wenn ihr so weit seid.';

  @override
  String get guideReveal => 'Antworten öffnen';

  @override
  String get guideSave => 'Speichern';

  @override
  String get guideSaved => 'Gespeichert';

  @override
  String get guideDoneTitle => 'Ihr habt es zusammen geschafft.';

  @override
  String guideDoneBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Antworten gemeinsam geöffnet. Was ihr gespeichert habt, wartet unter Wir.',
      one: '1 Antwort gemeinsam geöffnet. Was ihr gespeichert habt, wartet unter Wir.',
    );
    return '$_temp0';
  }

  @override
  String get guideWaitingTitle => 'Dein Teil ist fertig.';

  @override
  String guideWaitingBody(String name) {
    return 'Sobald $name fertig ist, öffnen sich die Antworten für euch beide.';
  }

  @override
  String guidePartnerProgress(String name, int done, int total) {
    return '$name · $done/$total';
  }

  @override
  String get guideBackToPlay => 'Zurück zu Spielen';

  @override
  String get guideAnswersTitle => 'Eure Antworten';

  @override
  String get themesTitle => 'Themen';

  @override
  String get themesLead =>
      'Wählt ein Thema und schaut es euch mit Spielen und Wegen genauer an.';

  @override
  String get themesLoadErrorTitle => 'Die Themen konnten nicht geladen werden.';

  @override
  String get themePlayAsTitle => 'Spielt dieses Thema als';

  @override
  String get themeFullRound => 'Ganze Runde';

  @override
  String get themeShortRound => 'Kurze Runde';

  @override
  String get themeGuidesTitle => 'Wege zu diesem Thema';

  @override
  String get themeLockedTitle => 'Dieses Thema ist Teil von Atcha+.';

  @override
  String get themeLockedBody =>
      'Mit Atcha+ öffnen sich alle Themen, Spiele und Wege für euch beide.';

  @override
  String get themeNotFoundTitle => 'Dieses Thema gibt es nicht mehr.';

  @override
  String get gameLimitTitle => 'Das war’s für heute.';

  @override
  String get ideasFeaturedEyebrow => 'Für diese Woche';

  @override
  String get ideasShortShelf => 'Kurz und schön';

  @override
  String get ideasShortShelfSubtitle => 'Unter einer Stunde';

  @override
  String get ideasSavedShelf => 'Eure gespeicherten Ideen';

  @override
  String get ideasAllTitle => 'Alle Ideen';

  @override
  String ideasResultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Ideen',
      one: '1 Idee',
    );
    return '$_temp0';
  }

  @override
  String ideasMinutes(int count) {
    return '$count Min.';
  }

  @override
  String ideasHours(int count) {
    return '$count Std.';
  }

  @override
  String get ideasBudgetFree => 'Kostenlos';

  @override
  String get ideasBudgetLow => 'Kleines Budget';

  @override
  String get ideasBudgetMid => 'Mittleres Budget';

  @override
  String ideasLockedTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weitere Ideen mit Atcha+',
      one: 'Noch eine Idee mit Atcha+',
    );
    return '$_temp0';
  }

  @override
  String get ideasLockedBody =>
      'Vom Wochenendausflug bis zur Überraschung zu Hause.';

  @override
  String ideasSaveSemantics(String title) {
    return 'Speichern: $title';
  }

  @override
  String ideasUnsaveSemantics(String title) {
    return 'Gespeichert: $title. Zum Entfernen tippen.';
  }

  @override
  String get ideasFiltersLabel => 'Filter';

  @override
  String askFor(String name) {
    return 'Für $name';
  }

  @override
  String get askFormatLabel => 'Wie wollt ihr antworten?';

  @override
  String get askLockedSample =>
      'Wenn du dir vorstellst, wie wir zusammen alt werden – woran denkst du zuerst?';

  @override
  String get askAskedByYou => 'Deine Frage';

  @override
  String askAskedByPartner(String name) {
    return 'Frage von $name';
  }

  @override
  String get askSoloLead =>
      'Sobald dein Schatz dabei ist, gehen Fragen zwischen euch beiden hin und her.';

  @override
  String get memoriesTitle => 'Euer Verlauf';

  @override
  String memoriesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Erinnerungen',
      one: '1 Erinnerung',
    );
    return '$_temp0';
  }

  @override
  String memoriesPhotoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Fotos',
      one: '1 Foto',
    );
    return '$_temp0';
  }

  @override
  String get memoriesOnlyYou => 'Nur ihr beide könnt sie sehen';

  @override
  String get memoriesAdd => 'Erinnerung hinzufügen';

  @override
  String get memoriesEmptyTitle =>
      'Bewahrt eure erste Erinnerung zusammen auf.';

  @override
  String get memoriesEmptyBody =>
      'Ein Foto, ein paar Zeilen, ein kleiner Tag. Alles, was ihr hier aufbewahrt, seht nur ihr beide.';

  @override
  String get memoriesEmptyAction => 'Erste Erinnerung hinzufügen';

  @override
  String get memoriesLoadErrorTitle =>
      'Eure Erinnerungen konnten nicht geladen werden.';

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
    return 'Foto $index von $total';
  }

  @override
  String memoryStorySignature(String name) {
    return '– $name';
  }

  @override
  String get memoryOpenPhotos => 'Fotos im Vollbild öffnen';

  @override
  String usSinceDate(String date) {
    return 'Seit $date';
  }

  @override
  String get usUpcomingTitle => 'Demnächst';

  @override
  String get usDatesEmptyTitle => 'Tage, die man nicht vergisst';

  @override
  String get usDatesEmptyBody =>
      'Tragt Geburtstage, euren Jahrestag und eure ganz eigenen Tage ein. Sie erscheinen hier, wenn sie näher rücken.';

  @override
  String get usDatesEmptyAction => 'Datum hinzufügen';

  @override
  String get usDateAdd => 'Neues Datum';

  @override
  String usCountdownDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tage',
      one: 'Tag',
    );
    return '$_temp0';
  }

  @override
  String usCountdownMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Monate',
      one: 'Monat',
    );
    return '$_temp0';
  }

  @override
  String usCountdownSemantics(String title, String date, String distance) {
    return '$title, $date, $distance';
  }

  @override
  String get usMemoriesEmptyTitle => 'Hier wohnt bald eure erste Erinnerung';

  @override
  String get usMemoriesEmptyBody =>
      'Ein Foto, ein Ort, ein Satz. Was ihr aufbewahrt, seht nur ihr beide.';

  @override
  String usInsightsAnsweredLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'gemeinsam beantwortete Fragen',
      one: 'gemeinsam beantwortete Frage',
    );
    return '$_temp0';
  }

  @override
  String get usInsightsEarly =>
      'Beantwortet noch ein paar Fragen zusammen, dann erscheinen hier kleine Notizen über euch zwei.';

  @override
  String get timelineGuide => 'Weg';

  @override
  String get timelineAsk => 'Eure eigene Frage';

  @override
  String insightsMonthDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Diesen Monat habt ihr an $count Tagen beide geantwortet.',
      one: 'Diesen Monat habt ihr an 1 Tag beide geantwortet.',
      zero: 'Die erste gemeinsame Antwort des Monats wartet auf euch.',
    );
    return '$_temp0';
  }

  @override
  String insightsThemesThisMonth(String pack) {
    return 'Diesen Monat habt ihr am meisten über $pack gesprochen.';
  }

  @override
  String insightsLearnedSentence(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ihr habt $count neue Dinge übereinander erfahren.',
      one: 'Ihr habt 1 neue Sache übereinander erfahren.',
    );
    return '$_temp0';
  }

  @override
  String get savedUnsave => 'Aus Gespeichert entfernen';

  @override
  String get savedRemoved => 'Aus Gespeichert entfernt.';

  @override
  String get savedUndo => 'Rückgängig';

  @override
  String savedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Antworten',
      one: '1 Antwort',
    );
    return '$_temp0';
  }

  @override
  String get savedOpen => 'Antworten öffnen';

  @override
  String get datesAnniversaryHint =>
      'Das Startdatum findest du in den Einstellungen';

  @override
  String datesDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tage',
      one: 'Tag',
    );
    return '$_temp0';
  }

  @override
  String get datesFieldKind => 'Was für ein Tag?';

  @override
  String get datesLater => 'Später';

  @override
  String get datesNextUp => 'Als Nächstes';

  @override
  String get datesPastSection => 'Vergangen';

  @override
  String get datesRecurringHint => 'Wenn aus, wird nur einmal daran erinnert.';

  @override
  String get datesThisMonth => 'Diesen Monat';

  @override
  String get datesTodayCheer => 'Heute ist euer Tag.';

  @override
  String datesYearCount(int count) {
    return 'Jahr $count';
  }

  @override
  String welcomePage(int page, int total) {
    return 'Geschichte $page von $total';
  }

  @override
  String get lockedWaitEyebrow => 'Während du wartest';

  @override
  String get lockedWaitPlayTitle => 'Ein gemeinsames Spiel';

  @override
  String get lockedWaitPlayBody =>
      'Starte eine kurze Runde; dein Schatz spielt, wenn er oder sie dran ist.';

  @override
  String get lockedWaitMemoryTitle => 'Erinnerung hinzufügen';

  @override
  String get lockedWaitMemoryBody =>
      'Lass ein Foto von heute in eurer Geschichte bleiben.';

  @override
  String get premiumForBoth => 'Eine Mitgliedschaft, für euch beide.';

  @override
  String premiumForBothDetail(String name) {
    return 'Für $name zahlst du nichts extra.';
  }

  @override
  String get premiumForBothSolo =>
      'Sobald dein Schatz dabei ist, gilt es auch für ihn oder sie.';

  @override
  String get premiumFeaturesTitle => 'Mit Atcha+';

  @override
  String get premiumFeatIdeas => 'Alle Date-Ideen';

  @override
  String get premiumFeatIdeasDetail => 'Zu Hause, draußen oder auf Distanz';

  @override
  String get premiumMonthlyDetail => 'Verlängert sich monatlich';

  @override
  String get premiumYearlyDetail => 'Verlängert sich einmal im Jahr';

  @override
  String get premiumPendingTitle => 'Warte auf Bestätigung';

  @override
  String get premiumErrorTitle => 'Der Kauf wurde nicht abgeschlossen';

  @override
  String get premiumRestoreTitle => 'Kein Abo gefunden';

  @override
  String get premiumSuccessEyebrow => 'Willkommen';

  @override
  String get premiumActiveUnlocked => 'Für euch beide offen';

  @override
  String premiumActiveManagedBy(String name) {
    return '$name verwaltet das Abo.';
  }

  @override
  String get settingsHeaderEdit => 'Profil bearbeiten';

  @override
  String settingsCoupleNames(String you, String partner) {
    return '$you & $partner';
  }

  @override
  String get settingsSectionRelationship => 'Eure Beziehung';

  @override
  String get settingsSectionAccount => 'Konto';

  @override
  String get settingsNotifSummaryAsk => 'Noch nicht erlaubt';

  @override
  String get settingsFlirtyExplain =>
      'Deine Wahl bleibt privat. Schaltet eine*r von euch sie aus, pausieren Flirty-Fragen für euch beide.';

  @override
  String get settingsFlirtyYou => 'Du';

  @override
  String get settingsFlirtyStateOn => 'An';

  @override
  String get settingsFlirtyStateOff => 'Aus';

  @override
  String get settingsFlirtyStateHidden => 'Privat';

  @override
  String get settingsLicenses => 'Lizenzen und Danksagungen';

  @override
  String get settingsLicensesDetail =>
      'Schriften, Illustrationen und Open Source';

  @override
  String get settingsPremiumTeaser =>
      'Alle drei von Heute, alle Spiele und Wege';

  @override
  String get settingsPremiumActiveDetail => 'Für euch beide offen';

  @override
  String get profileTitle => 'Dein Profil';

  @override
  String get profileAddPhoto => 'Foto hinzufügen';

  @override
  String get profileChangePhoto => 'Foto ändern';

  @override
  String get profileRemovePhoto => 'Foto entfernen';

  @override
  String profilePhotoPrivacy(String name) {
    return 'Nur $name kann dein Foto sehen.';
  }

  @override
  String get profilePhotoPrivacySolo => 'Nur dein Schatz wird dein Foto sehen.';

  @override
  String get profilePhotoClean =>
      'Standort und andere versteckte Angaben werden vor dem Hochladen aus dem Foto entfernt.';

  @override
  String get profileUploading => 'Foto wird hochgeladen…';

  @override
  String get profilePhotoUpdated => 'Dein Foto ist aktualisiert.';

  @override
  String get profilePhotoRemoved => 'Dein Foto wurde entfernt.';

  @override
  String get profilePhotoDenied =>
      'Atcha HS kommt nicht an deine Fotos. Du kannst den Zugriff in den Einstellungen deines Handys erlauben.';

  @override
  String get profilePhotoUnreadable =>
      'Dieses Foto ließ sich nicht öffnen. Probier ein anderes.';

  @override
  String get profilePhotoTooLarge =>
      'Dieses Foto ist zu groß. Probier ein kleineres.';

  @override
  String get profileRemoveTitle => 'Foto entfernen?';

  @override
  String get profileRemoveBody =>
      'Stattdessen erscheint dein Anfangsbuchstabe.';

  @override
  String get profileRemoveConfirm => 'Entfernen';

  @override
  String get profilePhotoLabel => 'Dein Profilfoto';

  @override
  String get profileEditPhotoLabel => 'Foto bearbeiten';

  @override
  String get profileSectionAbout => 'Über dich';

  @override
  String get notifLead =>
      'Nur was euch beiden wichtig ist. Alles andere bleibt still.';

  @override
  String get notifGrantedTitle => 'Auf diesem Handy an';

  @override
  String get notifGrantedDetail => 'Wähl unten, welche ankommen sollen.';

  @override
  String get notifDeniedNote =>
      'Diese Auswahl wartet, bis du Mitteilungen auf dem Handy erlaubst.';

  @override
  String get pushPromptEyebrow => 'Antworten aufgedeckt';

  @override
  String get connectedNextEyebrow => 'Was jetzt auf euch wartet';

  @override
  String get connectedNextDaily => 'Die Frage des Tages wartet auf euch beide';

  @override
  String get connectedNextPlay => 'Spiele für euch zwei sind offen';

  @override
  String get connectedNextUs =>
      'Eure Erinnerungen und Tage sammeln sich unter Wir';

  @override
  String get settingsSectionAppearance => 'Darstellung';

  @override
  String get settingsThemeRed => 'Bordeaux';

  @override
  String get settingsThemeRedDetail => 'Nachtwein, Rose und Elfenbein';

  @override
  String get settingsThemeYellow => 'Sonne';

  @override
  String get settingsThemeYellowDetail => 'Honig, Pfirsich und Creme';

  @override
  String get settingsThemeNote => 'Ändert sich nur auf diesem Gerät.';

  @override
  String get legalPrivacy => 'Datenschutzerklärung';

  @override
  String get legalTerms => 'Nutzungsbedingungen';

  @override
  String get connectedSharedSpace => 'Jetzt teilt ihr einen Ort.';

  @override
  String get authServerFailed =>
      'Wir konnten den Code gerade nicht senden. Versuch es in ein paar Minuten noch mal.';

  @override
  String get gameStartMixed => 'Gemischt starten';

  @override
  String gameStartWithTheme(String theme) {
    return 'Starten · $theme';
  }

  @override
  String get gameThemeOptional => 'Thema';

  @override
  String get premiumPrivateBeta => 'Private Beta';

  @override
  String get navExplore => 'Entdecken';

  @override
  String get navDiscuss => 'Reden';

  @override
  String get navTimeline => 'Verlauf';

  @override
  String reactionChipSemantics(String emoji, int count, String who) {
    return '$emoji, $count: $who';
  }

  @override
  String get reactionAdd => 'Reaktion hinzufügen';

  @override
  String get reactionPickerTitle => 'Wähl eine Reaktion';

  @override
  String get reactionTypeHint => 'Tipp ein anderes Emoji ein';

  @override
  String get reactionGroupLove => 'Liebe';

  @override
  String get reactionGroupLaugh => 'Lachen';

  @override
  String get reactionGroupFeel => 'Gefühle';

  @override
  String get reactionGroupThink => 'Nachdenklich';

  @override
  String get reactionGroupHands => 'Hände';

  @override
  String get reactionGroupParty => 'Feiern';

  @override
  String get reactionGroupThings => 'Kleinigkeiten';

  @override
  String get discussNotFoundTitle => 'Dieses Gespräch ist nicht mehr hier';

  @override
  String get discussNotFoundBody =>
      'Es wurde vielleicht entfernt oder ist nicht mehr in eurem gemeinsamen Bereich.';

  @override
  String get discussAnswerFirst =>
      'Antworte zuerst. Dann siehst du hier beide Antworten und euer Gespräch.';

  @override
  String get discussAnswerAction => 'Antworten';

  @override
  String get discussKindDaily => 'Frage des Tages';

  @override
  String get discussKindCustom => 'Eure Frage';

  @override
  String get discussKindGuide => 'Weg';

  @override
  String get discussKindQuiz => 'Quiz';

  @override
  String get discussKindGame => 'Spiel';

  @override
  String discussPartnerPending(String name) {
    return '$name hat noch nicht geantwortet';
  }

  @override
  String get discussPartnerPendingShort => 'wartet';

  @override
  String get discussSame => 'Ihr seid euch einig';

  @override
  String get discussDifferent => 'Unterschiedlich gewählt';

  @override
  String get discussThreadEmpty =>
      'Noch hat niemand geschrieben. Mach du den Anfang.';

  @override
  String get discussToday => 'Heute';

  @override
  String get discussYesterday => 'Gestern';

  @override
  String get discussThreadLabel => 'Gespräch';

  @override
  String get discussRetry => 'Erneut senden';

  @override
  String get discussFailedRetry => 'Nicht gesendet · Erneut versuchen';

  @override
  String get discussSending => 'Wird gesendet…';

  @override
  String get discussSend => 'Senden';

  @override
  String get discussSaved => 'Gespeichert';

  @override
  String get discussSubtitle =>
      'Was ihr zusammen beantwortet habt und was ihr darüber gesagt habt.';

  @override
  String get discussFilterAll => 'Alle';

  @override
  String get discussFilterQuestions => 'Fragen';

  @override
  String get discussFilterQuizzes => 'Quizze';

  @override
  String get discussFilterGames => 'Spiele';

  @override
  String get discussEmptyTitle => 'Hier ist noch nichts';

  @override
  String get discussEmptyBody =>
      'Beantwortet die Frage des Tages, dann taucht sie hier auf – bereit zum Reden.';

  @override
  String get discussEmptyFilteredBody => 'Davon gibt es noch nichts.';

  @override
  String discussMessageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Nachrichten',
      one: '1 Nachricht',
    );
    return '$_temp0';
  }

  @override
  String get todayQuizLabel => 'Quiz des Tages';

  @override
  String get todayGameLabel => 'Spiel des Tages';

  @override
  String todayRoundWaiting(String name) {
    return 'Wartet auf $name';
  }

  @override
  String get todayRoundDone => 'Ergebnisse offen';

  @override
  String get todayRoundNeedsPartner =>
      'Sobald dein Schatz dabei ist, warten hier jeden Tag ein Quiz und ein Spiel auf euch.';

  @override
  String get todayRoundNone =>
      'Heute ließ sich nichts vorbereiten. Unter Entdecken gibt es mehr.';

  @override
  String get introSideBySide =>
      'Jede*r antwortet für sich; am Ende seht ihr alles nebeneinander.';

  @override
  String get exploreQuizzesTitle => 'Quizze';

  @override
  String get exploreQuizzesSubtitle =>
      'Je fünf Fragen. Am Ende seht ihr eure Antworten nebeneinander.';

  @override
  String get exploreGamesTitle => 'Spiele';

  @override
  String get exploreGamesSubtitle =>
      'Fünf schnelle Entscheidungen. Steht ihr auf derselben Seite?';

  @override
  String get bizPremiumTitle => 'Atcha+';

  @override
  String get bizPremiumActive => 'Für euch beide aktiv.';

  @override
  String get bizPremiumUpsell => 'Alle drei von Heute, ganz Entdecken.';

  @override
  String get todayQuestionLabel => 'Frage des Tages';

  @override
  String get roundPrevious => 'Zurück';

  @override
  String get roundSkip => 'Überspringen';

  @override
  String get roundFinish => 'Abschließen';

  @override
  String get roundSkippedTitle => 'Einige Fragen sind offen';

  @override
  String roundSkippedBody(int count) {
    return 'Du hast $count Fragen übersprungen. Trotzdem abschließen?';
  }

  @override
  String get roundReturn => 'Zurückgehen';

  @override
  String get memoryConversation => 'Redet über diese Erinnerung';

  @override
  String get settingsNotifMessages => 'Nachrichten';

  @override
  String get settingsNotifMemories => 'Erinnerungen';

  @override
  String get settingsNotifReactions => 'Reaktionen';

  @override
  String get discussOlderMessages => 'Ältere Nachrichten';

  @override
  String get memoriesOlder => 'Ältere Erinnerungen';

  @override
  String get messageComposerHint => 'Nachricht schreiben…';

  @override
  String todayQuizInvitation(String topic) {
    return '$topic · Kleine Entdeckungen';
  }

  @override
  String todayGameInvitation(String topic) {
    return '$topic · Hör auf dein Herz';
  }

  @override
  String get settingsNotifReminderHour => 'Uhrzeit der Erinnerung';

  @override
  String settingsNotifReminderAt(String hour) {
    return '$hour:00 Uhr';
  }

  @override
  String get waitingRoomTitle => 'Dein Teil ist fertig';

  @override
  String waitingRoomBody(String name) {
    return 'Sobald $name dabei ist, öffnen sich eure Antworten zusammen. Bis dahin:';
  }

  @override
  String get waitingRoomBodyAnonymous =>
      'Sobald dein Schatz dabei ist, öffnen sich eure Antworten zusammen. Bis dahin:';

  @override
  String get waitingRoomAnswerFirst =>
      'Hinterlass zuerst deine Antwort auf die Frage des Tages; sie öffnet sich zusammen mit der deines Schatzes, sobald er oder sie dabei ist.';

  @override
  String get waitingRoomShare => 'Einladung teilen';

  @override
  String get waitingRoomIdea => 'Eine Date-Idee speichern';

  @override
  String get waitingRoomDate =>
      'Euer Startdatum oder einen besonderen Tag eintragen';

  @override
  String get dailySkip => 'Diese Frage überspringen';

  @override
  String get dailySkipTitle => 'Diese überspringen?';

  @override
  String get dailySkipBody =>
      'Eine neue Frage kommt für euch beide an ihre Stelle. Ihr könnt eine Frage pro Tag überspringen.';

  @override
  String get dailySkipAnother => 'Andere Frage zeigen';

  @override
  String get dailySkipNotForUs => 'Nicht unser Ding';

  @override
  String get dailySkipNotForUsDetail =>
      'Sie kommt nicht wieder zu euch, und unser Content-Team bekommt es mit.';

  @override
  String get failureAlreadyAnswered =>
      'Auf diese Frage wurde schon geantwortet, daher lässt sie sich nicht überspringen.';

  @override
  String get failureSkipLimit =>
      'Ihr habt heute schon eine Frage übersprungen. Morgen kommt eine neue.';

  @override
  String get failureNotToday =>
      'Das ist nicht mehr die Frage des Tages. Aktualisiere die Seite.';

  @override
  String get failureQuestionChanged =>
      'Die Frage des Tages hat sich gerade geändert. Geh zurück, um die neue zu sehen.';

  @override
  String get whyTitle => 'Warum diese Frage?';

  @override
  String whyConstructBody(String construct) {
    String _temp0 = intl.Intl.selectLogic(construct, {
      'curiosity': 'Eine kleine, neugierige Frage, um euch neu kennenzulernen.',
      'self_disclosure': 'Ein Stück von dir teilen; wenn es von beiden Seiten kommt, kann es Nähe schaffen.',
      'responsiveness': 'Wichtig ist weniger die Antwort als die Art, wie sie ankommt: gehört und verstanden werden.',
      'capitalization':
          'Etwas Schönes gemeinsam feiern macht die guten Momente sichtbarer.',
      'appreciation':
          'Die kleinen Aufmerksamkeiten, die dir auffallen, in Worte fassen.',
      'self_expansion':
          'Gemeinsam Neues und Aufregendes erträumen oder ausprobieren.',
      'repair':
          'Darüber reden, wie ihr nach einer Spannung wieder zueinanderfindet.',
      'shared_meaning': 'Über eure Träume, Rituale und das, was euch zu einem „Wir“ macht, reden.',
      'family_boundaries':
          'Über das „Wir“ reden, das ihr zwischen zwei Familien baut.',
      'play': 'Zusammen lachen und Spaß haben gehört auch zu einer Beziehung.',
      'sexual_communication':
          'Entspannt und respektvoll über Nähe und Intimität reden können.',
      'other': 'Eine kleine, neugierige Frage, um euch neu kennenzulernen.',
    });
    return '$_temp0';
  }

  @override
  String get whyNoEvidence =>
      'Diese Frage haben wir nicht an eine Studie geknüpft; sie ist zum Reden und für den Spaß da.';

  @override
  String revealBridge(String followup) {
    String _temp0 = intl.Intl.selectLogic(followup, {
      'capitalize': 'Feiert die gute Nachricht: Was war das Schönste daran?',
      'validate':
          'Bevor ihr etwas löst: Sag in einem Satz, was du verstanden hast.',
      'curiosity': 'Neugierig, warum das gewählt wurde?',
      'action': 'Wollt ihr daraus diese Woche einen kleinen Schritt machen?',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get microUnderstood => 'Ich verstehe dich';

  @override
  String get microDidntKnow => 'Das wusste ich nicht';

  @override
  String get microCurious => 'Erzähl mehr';

  @override
  String get microFeelsGood => 'Das tat gut';

  @override
  String get microSent => 'Ins Gespräch gesendet';

  @override
  String get settingsSafety => 'Hilfe und Sicherheit';

  @override
  String get safetyLead =>
      'Atcha HS ist keine Therapie und keine Beratung. Die Fragen sollen Gespräche anstoßen; sie bewerten oder diagnostizieren eure Beziehung nicht.';

  @override
  String get safetyProfessional =>
      'Bei Dingen, die dich belasten, kann ein Gespräch mit einer Psychologin oder einem Paartherapeuten ein guter Schritt sein.';

  @override
  String get premiumFreeTitle => 'Immer kostenlos';

  @override
  String get premiumFreeList =>
      'Jeden Tag ein Erlebnis aus Heute · Das Wochenspiel · Gespräche und alle Unterhaltungen · Erinnerungen und Fotos · An diesem Tag · Wichtige Tage und eure Pläne · Unser Jahr und die Zeitkapsel · Personalisierung, Sicherheit und Kontoeinstellungen · Datenexport';

  @override
  String premiumYearlyRenewal(String price, String date) {
    return '$price insgesamt, einmal im Jahr. Startest du heute, verlängert es sich am $date; mit Gratis-Testphase kommt die erste Zahlung nach dem Test.';
  }

  @override
  String premiumMonthlyRenewal(String price, String date) {
    return '$price, einmal im Monat. Startest du heute, verlängert es sich am $date.';
  }

  @override
  String get ideasNoneTitle => 'Gerade gibt es keine Ideen.';

  @override
  String get ideasNoneMessage =>
      'Die Ideen sind gleich da. Schau später noch mal vorbei.';

  @override
  String get ideasShelfError => 'Die Date-Ideen konnten nicht geladen werden.';

  @override
  String get ideasShelfEmpty => 'Gerade gibt es keine Date-Ideen.';

  @override
  String get planMake => 'Einen Plan machen';

  @override
  String get planOpen => 'Euren Plan öffnen';

  @override
  String get planEditTitle => 'Euer Plan';

  @override
  String get planEditLead =>
      'Alles optional. Tragt ein, was ihr wisst; der Rest kann warten.';

  @override
  String get planVenueLabel => 'Ort';

  @override
  String get planVenueHint => 'Ort hinzufügen: ein Café, ein Park, zu Hause…';

  @override
  String get planWhenLabel => 'Wann?';

  @override
  String get planWhenDate => 'Tag wählen';

  @override
  String get planWhenThisWeek => 'Diese Woche';

  @override
  String get planWhenThisWeekend => 'Dieses Wochenende';

  @override
  String get planWhenNextWeek => 'Nächste Woche';

  @override
  String get planDatePickerTitle => 'Welcher Tag?';

  @override
  String get planPhotoLabel => 'Foto';

  @override
  String get planPhotoAdd => 'Foto hinzufügen';

  @override
  String get planPhotoReplace => 'Ersetzen';

  @override
  String get planPhotoRemove => 'Entfernen';

  @override
  String get planPhotoSemantics => 'Das Foto eures Plans';

  @override
  String get planRemindLabel => 'Am Tag vorher erinnern';

  @override
  String get planBroadNote =>
      'Wählt den genauen Tag, dann erinnern wir euch am Tag vorher.';

  @override
  String get planSave => 'Plan speichern';

  @override
  String get planEyebrow => 'Euer Plan';

  @override
  String get planEdit => 'Bearbeiten';

  @override
  String get planNoDetails =>
      'Gespeichert, sonst noch nichts. Fügt gern einen Tag, einen Ort oder ein Foto hinzu.';

  @override
  String get planRemindOn => 'Erinnerung am Tag vorher';

  @override
  String get planRemindOff => 'Keine Erinnerung';

  @override
  String get planPast => 'Die Zeit für diesen Plan ist vorbei.';

  @override
  String get planMissingNotice =>
      'Diesen Plan gibt es nicht mehr. Hier sind eure Date-Ideen.';

  @override
  String get planForget => 'Plan entfernen';

  @override
  String get planForgetConfirmTitle => 'Diesen Plan entfernen?';

  @override
  String get planForgetConfirmBody =>
      'Die Idee verschwindet aus euren gespeicherten; Ort, Tag und Foto, die ihr hinzugefügt habt, werden gelöscht.';

  @override
  String get planShelfTitle => 'Eure Pläne';

  @override
  String get togetherKindQuiz => 'Quiz';

  @override
  String get togetherKindGame => 'Spiel';

  @override
  String get togetherKindGuide => 'Weg';

  @override
  String togetherPartnerStarted(String name) {
    return '$name hat angefangen · Du bist dran';
  }

  @override
  String get togetherYouStarted => 'Mach da weiter, wo du warst';

  @override
  String togetherPartnerNext(String name) {
    return 'Du bist fertig · Jetzt $name';
  }

  @override
  String get togetherResultsReady => 'Die Antworten können geöffnet werden';

  @override
  String togetherSemantics(String kind, String title, String status) {
    return '$kind: $title. $status';
  }

  @override
  String get guideHowTitle => 'So funktioniert’s';

  @override
  String guideHowAnswers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Jede*r beantwortet $count Fragen für sich.',
      one: 'Jede*r beantwortet eine Frage für sich.',
    );
    return '$_temp0 Die Antworten öffnen sich zusammen, wenn ihr beide fertig seid.';
  }

  @override
  String guideHowTogether(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Schritte macht ihr zusammen:',
      one: 'Einen Schritt macht ihr zusammen:',
    );
    return '$_temp0 nebeneinander oder im Anruf, im Gespräch.';
  }

  @override
  String guideHowTime(int minutes) {
    return 'Insgesamt etwa $minutes Minuten. Ihr könnt jederzeit pausieren und später weitermachen.';
  }

  @override
  String get guideHowDone =>
      'Abgeschlossen ist der Weg, wenn eure beiden Antworten offen sind; danach bleibt er unter Reden.';

  @override
  String guideAnswerInstruction(String name) {
    return 'Schreib deine eigene Antwort. $name kann sie noch nicht sehen; sie öffnet sich, wenn ihr beide geantwortet habt.';
  }

  @override
  String guidePartnerNotStarted(String name) {
    return '$name hat noch nicht angefangen';
  }

  @override
  String guidePartnerAnswering(String name, int done, int total) {
    return '$name antwortet gerade · $done/$total';
  }

  @override
  String guidePartnerDone(String name) {
    return '$name ist mit den Antworten fertig';
  }

  @override
  String get discussUnreadSemantics => 'Neue Nachricht';

  @override
  String get premiumFeatToday => 'Ganz Heute';

  @override
  String get premiumFeatTodayDetail =>
      'Frage, Quiz und Spiel – alle drei, jeden Tag';

  @override
  String get premiumFeatExplore => 'Ganz Entdecken';

  @override
  String get premiumFeatExploreDetail =>
      'Alle Spiele, Quizze und Reisen, eigene Fragen und die besonderen Pakete';

  @override
  String get premiumFeatNew => 'Neue Atcha+-Inhalte';

  @override
  String get premiumFeatNewDetail => 'Neue Themen und Wege, sobald sie kommen';

  @override
  String get atchaPlus => 'Atcha+';

  @override
  String get todayLockedStatus => 'Mit Atcha+';

  @override
  String todayLockedSemantics(String title) {
    return '$title. Braucht Atcha+. Tippen, um Atcha+ anzusehen.';
  }

  @override
  String get todayFreeNote =>
      'Heute ist eins für euch offen; alle drei mit Atcha+.';

  @override
  String get exploreLockedTitle => 'Entdecken öffnet sich mit Atcha+';

  @override
  String get exploreLockedBody =>
      'Spiele, Quizze, Wege und Date-Ideen öffnen sich mit Atcha+ für euch beide. Schaut euch hier ruhig um.';

  @override
  String previewPaywallNote(String date) {
    return 'Euer dreitägiger Willkommenszugang endet am $date. Danach bleibt eins von Heute offen; mit Atcha+ alles.';
  }

  @override
  String get previewTitle => 'Willkommenszugang aktiv';

  @override
  String get personalizationTitle => 'Für euch';

  @override
  String get personalizationLead =>
      'Ein paar optionale Vorlieben. Eure beiden Auswahlen lenken die Vorschläge, und es bleibt Platz für anderes.';

  @override
  String get personalizationStage => 'Eure Beziehung gerade';

  @override
  String get personalizationOptional => 'Optional; jederzeit änderbar.';

  @override
  String get stageDiscovering => 'Wir haben gerade angefangen';

  @override
  String get stageEstablished => 'Wir sind schon lange zusammen';

  @override
  String get stageCommitted => 'Verlobt / verheiratet';

  @override
  String get stageLongDistance => 'Fernbeziehung';

  @override
  String get personalizationTopics => 'Themen, die dich neugierig machen';

  @override
  String get personalizationTopicsNote =>
      'Bis zu sechs Themen. Deine einzelnen Auswahlen sieht dein Schatz nicht.';

  @override
  String get personalizationSaved => 'Vorlieben gespeichert.';

  @override
  String get memoryResurfacingTitle => 'An diesem Tag';

  @override
  String get memoryResurfacingLead =>
      'Erinnerungen von genau diesem Tag aus früheren Jahren.';

  @override
  String get reportTitle => 'Melden';

  @override
  String get reportLead =>
      'Diese Meldung bleibt privat; dein Schatz bekommt keine Mitteilung. Das ist kein Notdienst.';

  @override
  String get reportReason => 'Warum meldest du das?';

  @override
  String get reportHarassment => 'Beleidigung oder Belästigung';

  @override
  String get reportCoercion => 'Druck oder Drohungen';

  @override
  String get reportSexual => 'Unerwünschte sexuelle Inhalte';

  @override
  String get reportSpam => 'Spam';

  @override
  String get reportOther => 'Anderer Grund';

  @override
  String get reportDetail => 'Möchtest du etwas ergänzen? (Optional)';

  @override
  String get reportSubmit => 'Meldung senden';

  @override
  String get reportSent =>
      'Deine Meldung ist angekommen. Dein Schatz sieht sie nicht.';

  @override
  String get legalAcceptanceTitle => 'Bevor es losgeht';

  @override
  String get legalAcceptanceAdult => 'Ich bin 18 Jahre oder älter.';

  @override
  String get legalAcceptanceTerms => 'Ich akzeptiere die Nutzungsbedingungen.';

  @override
  String get legalAcceptancePrivacy =>
      'Du kannst unsere Datenschutzerklärung lesen. Diese Bestätigung ist keine Einwilligung in Werbung.';

  @override
  String get legalAcceptanceContinue => 'Bestätigen und weiter';

  @override
  String get inboxTitle => 'Mitteilungen';

  @override
  String get inboxLead =>
      'Das Neueste von deinem Schatz und was auf dich wartet.';

  @override
  String get inboxEmptyTitle => 'Alles erledigt.';

  @override
  String get inboxEmptyBody =>
      'Wenn dein Schatz schreibt, antwortet oder dich anstupst, siehst du es hier.';

  @override
  String get inboxLoadError => 'Mitteilungen konnten nicht geladen werden.';

  @override
  String get inboxMore => 'Ältere anzeigen';

  @override
  String get inboxBell => 'Mitteilungen';

  @override
  String inboxBellUnread(int count) {
    return 'Mitteilungen, $count ungelesen';
  }

  @override
  String get inboxUnavailable =>
      'Das gibt es nicht mehr; der Bereich wird geöffnet.';

  @override
  String inboxMessageOne(String name) {
    return '$name hat dir geschrieben';
  }

  @override
  String inboxMessageMany(String name, int count) {
    return '$name: $count neue Nachrichten';
  }

  @override
  String inboxMemoryMessage(String name) {
    return '$name hat eine Erinnerung kommentiert';
  }

  @override
  String inboxMemoryAdded(String name) {
    return '$name hat eine Erinnerung hinzugefügt';
  }

  @override
  String inboxAnswered(String name) {
    return '$name hat die Frage des Tages beantwortet';
  }

  @override
  String get inboxRevealed => 'Eure Antworten haben sich zusammen geöffnet';

  @override
  String inboxReacted(String name) {
    return '$name hat auf deine Antwort reagiert';
  }

  @override
  String inboxAsked(String name) {
    return '$name hat dir eine Frage gestellt';
  }

  @override
  String inboxGameStarted(String name) {
    return '$name hat ein Spiel gestartet';
  }

  @override
  String inboxGameTurn(String name) {
    return '$name ist mit der Runde fertig · Du bist dran';
  }

  @override
  String get inboxGameResults => 'Die Ergebnisse des Spiels sind offen';

  @override
  String inboxGuideStarted(String name) {
    return '$name hat einen Weg begonnen';
  }

  @override
  String inboxGuideTurn(String name) {
    return '$name hat die eigenen Schritte geschafft · Du bist dran';
  }

  @override
  String get inboxGuideResults => 'Eure Antworten auf dem Weg sind offen';

  @override
  String inboxNudge(String name) {
    return '$name hat dich angestupst';
  }

  @override
  String inboxJoined(String name) {
    return '$name ist dabei · Jetzt seid ihr zu zweit';
  }

  @override
  String inboxPremium(String name) {
    return '$name hat Atcha+ für euch beide aktiviert';
  }

  @override
  String get inboxPlan => 'Euer Plan rückt näher';

  @override
  String get inboxDate => 'Ein wichtiger Tag rückt näher';

  @override
  String get inboxOther => 'Es gibt etwas Neues';

  @override
  String get strengthenTitle => 'Wie stärkt diese Aktivität eure Beziehung?';

  @override
  String settingsTogetherDays(String name, int days) {
    return 'Seit $days Tagen mit $name zusammen.';
  }

  @override
  String get settingsSectionLegal => 'Rechtliches';

  @override
  String get settingsNotifEnabled => 'Mitteilungen erhalten';

  @override
  String get settingsNotifActivities => 'Aktivitäten';

  @override
  String get settingsNotifPlans => 'Pläne und wichtige Tage';

  @override
  String get settingsUnlinkPartner => 'Verbindung zu deinem Schatz lösen';

  @override
  String get inboxWeeklyReport => 'Euer Wochenrückblick ist da.';

  @override
  String memoryEditedBy(String name) {
    return 'bearbeitet von $name';
  }

  @override
  String get strengthenDone => 'Verstanden';

  @override
  String askHintWith(String nameWith) {
    return 'Schreib eine Frage, die du zusammen mit $nameWith beantworten möchtest.';
  }

  @override
  String get askHintHearts => 'Schreib einen Satz; jede*r gibt ihm 1–5 Herzen.';

  @override
  String get askHintRank =>
      'Was wollt ihr ordnen? Schreib es auf und füg die Punkte unten hinzu.';

  @override
  String get askKindQuestion => 'Frage';

  @override
  String get askKindHearts => 'Wie viele Herzen?';

  @override
  String get askKindRank => 'Sortieren';

  @override
  String inboxDuelInvite(String name) {
    return '$name hat dich zum Duell der Woche eingeladen';
  }

  @override
  String get todayExploreCta => 'Mehr Spiele warten unter Entdecken';

  @override
  String get historyAnswerLabel => 'Antwort';

  @override
  String get duelDuelWeek => 'Duell der Woche';

  @override
  String get duelDuelWeek2 => 'DUELL DER WOCHE';

  @override
  String duelOptions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Optionen',
      one: '1 Option',
    );
    return '$_temp0';
  }

  @override
  String get duelAreBothHere => 'Ihr seid beide da';

  @override
  String duelJoinedWaitingFor(String partner) {
    return 'Du bist dabei · wartet auf $partner';
  }

  @override
  String duelJoinedWaitingFor2(String partner) {
    return '$partner ist dabei · wartet auf dich';
  }

  @override
  String get duelWaitingForBoth => 'Wartet auf euch beide';

  @override
  String get duelDuelStartsWhenAre =>
      'Das Duell beginnt, wenn ihr beide da seid. Jede Runde geht weiter, wenn ihr beide dieselbe Seite wählt.';

  @override
  String get duelAgree => 'Ihr seid euch einig';

  @override
  String duelDifferPickAgainUntil(String value, String partner, String value2) {
    return 'Ihr habt unterschiedlich gewählt: du „$value“, $partner „$value2“. Wählt noch mal, bis ihr euch einig seid.';
  }

  @override
  String duelChoosing(String partner) {
    return '$partner wählt gerade…';
  }

  @override
  String duelPickedTurn(String partner) {
    return '$partner hat gewählt, du bist dran';
  }

  @override
  String get duelBothPick => 'Wählt beide';

  @override
  String get duelLeaderStays => 'Die Führung bleibt';

  @override
  String duelLeaderWins(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Siege',
      one: '1 Sieg',
    );
    return 'Führung · $_temp0';
  }

  @override
  String get duelLeader => 'Führung';

  @override
  String get duelOr => 'oder';

  @override
  String get duelChallenger => 'Herausforderer';

  @override
  String get duelPick => 'Deine Wahl';

  @override
  String get duelSharedChampion => 'Euer gemeinsamer Sieger';

  @override
  String get duelNewDuelArrivesOn => 'Am Montag kommt ein neues Duell.';

  @override
  String get duelNewTopicEveryWeek =>
      'Jede Woche ein neues Thema: Sortiert gemeinsam aus und findet euren gemeinsamen Favoriten.';

  @override
  String duelNotificationSent(String partner, String partnerDative) {
    return 'Mitteilung an $partner gesendet';
  }

  @override
  String duelInvite(String partner, String partnerAccusative) {
    return '$partner einladen';
  }

  @override
  String get soloText => 'Du';

  @override
  String get soloPartner => 'Dein Schatz';

  @override
  String get soloNoQuestionsYet => 'Noch keine Fragen';

  @override
  String get soloNothingLeftForThis =>
      'Für dieses Spiel gibt es auf einem Handy nichts mehr. Probiert ein anderes.';

  @override
  String get soloStart => 'Los';

  @override
  String get soloOnOnePhone => 'AUF EINEM HANDY';

  @override
  String get soloOneAnswersThenHands =>
      'Eine*r antwortet und gibt das Handy weiter; wenn ihr beide fertig seid, öffnen sich eure Antworten zusammen.';

  @override
  String get soloFirstPlayer => 'Spielt zuerst';

  @override
  String get soloSecondPlayer => 'Spielt danach';

  @override
  String soloIAmReady(String second) {
    return 'Ich bin $second – los geht’s';
  }

  @override
  String soloHandPhone(String second, String secondDative) {
    return 'Gib das Handy an $second';
  }

  @override
  String soloSAnswersStayClosed(String first, String firstGenitive) {
    return 'Die Antworten von $first bleiben zu, bis ihr beide fertig seid.';
  }

  @override
  String get soloNext => 'Weiter';

  @override
  String get soloFinish => 'Abschließen';

  @override
  String soloSTurn(String player) {
    return '$player IST DRAN';
  }

  @override
  String get soloDone => 'Fertig';

  @override
  String get soloAnswers => 'EURE ANTWORTEN';

  @override
  String get soloOncePartnerLinksFrom =>
      'Sobald sich dein Schatz mit dem eigenen Handy verbindet, öffnen sich tägliche Fragen, versiegelte Antworten und ein gemeinsamer Verlauf. Diese Runde wandert auch dorthin.';

  @override
  String get soloInvitePartner => 'Lade deinen Schatz ein';

  @override
  String get soloPlayOnOnePhone => 'Spielt auf einem Handy';

  @override
  String get soloSideBySideTake =>
      'Nebeneinander, abwechselnd; öffnet eure Antworten zusammen.';

  @override
  String get checkinCloseness => 'Nähe';

  @override
  String get checkinSupport => 'Rückhalt';

  @override
  String get checkinTalking => 'Reden';

  @override
  String get checkinTimeTogether => 'Zeit zusammen';

  @override
  String get checkinFun => 'Spaß';

  @override
  String get checkinSaveMyHearts => 'Meine Herzen speichern';

  @override
  String get checkinOptionalFiveThemesFew =>
      'Optional: fünf Themen, jeweils ein paar Herzen. Ihr seht die des anderen, wenn ihr beide ausgefüllt habt.';

  @override
  String get checkinFillIn => 'Ausfüllen';

  @override
  String get checkinNotThisMonth => 'Diesen Monat nicht';

  @override
  String get checkinBothDone => 'Ihr habt beide ausgefüllt.';

  @override
  String get checkinHeartsAreSavedThey =>
      'Deine Herzen sind gespeichert. Sie öffnen sich nebeneinander, sobald dein Schatz ausgefüllt hat.';

  @override
  String get checkinChange => 'Ändern';

  @override
  String checkinLeftRightPartnerWorth(String topic) {
    return 'Links du, rechts dein Schatz. Darüber lohnt es sich zu reden: „$topic“.';
  }

  @override
  String get heartsTapHearts => 'Tipp auf die Herzen';

  @override
  String heartsHearts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Herzen',
      one: '1 Herz',
    );
    return '$_temp0';
  }

  @override
  String get heartsNoHearts => 'Keine Herzen';

  @override
  String get heartsNone => 'Keins';

  @override
  String heartsText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Herzen',
      one: '1 Herz',
    );
    return '$_temp0';
  }

  @override
  String get heartsMostImportantAtTop => 'Das Wichtigste nach oben';

  @override
  String get heartsMoveUp => 'Nach oben';

  @override
  String get heartsMoveDown => 'Nach unten';

  @override
  String get heartsThisMyOrder => 'Das ist meine Reihenfolge';

  @override
  String get resultAnswersSideBySide => 'Eure Antworten nebeneinander.';

  @override
  String get resultAnswersAreReady => 'Deine Antworten sind fertig.';

  @override
  String get resultFoundCommonGroundThis =>
      'In dieser Runde wart ihr euch durchweg einig.';

  @override
  String get resultDifferentPerspectivesCanOpen =>
      'Unterschiedliche Blickwinkel können ein neues Gespräch öffnen.';

  @override
  String get resultSomeAnswersMatchedOthers =>
      'Manche Antworten passen zusammen, bei anderen könnt ihr euch neu entdecken.';

  @override
  String get resultBothKnewIt => 'Ihr lagt beide richtig';

  @override
  String get resultKnewIt => 'Du lagst richtig';

  @override
  String resultKnewIt2(String partnerName) {
    return '$partnerName lag richtig';
  }

  @override
  String get resultNeitherThisTime => 'Diesmal lag keine*r richtig';

  @override
  String get resultAnswer => 'Antwort';

  @override
  String get resultExactlySameOrder => 'Genau dieselbe Reihenfolge';

  @override
  String resultDifferMostOn(String apart) {
    return 'Am weitesten auseinander bei „$apart“';
  }

  @override
  String resultHeartsApartWorthTalking(int gap) {
    String _temp0 = intl.Intl.pluralLogic(
      gap,
      locale: localeName,
      other: '$gap Herzen Unterschied',
      one: '1 Herz Unterschied',
    );
    return '$_temp0: Redet darüber';
  }

  @override
  String get resultSameNumberHearts => 'Gleich viele Herzen';

  @override
  String get resultClose => 'Ganz nah beieinander';

  @override
  String get personalSaved => 'Gespeichert.';

  @override
  String get personalForTwoUs => 'Für uns zwei';

  @override
  String get personalNameForTwoOn =>
      'Ein Name für euch zwei unter Wir. Ihr seht ihn beide und könnt ihn ändern.';

  @override
  String get personalOurNickname => 'Unser Spitzname';

  @override
  String get personalEGTwoUs => 'z. B. Wir zwei';

  @override
  String get personalSaveForTwoUs => 'Für uns zwei speichern';

  @override
  String convoTyping(String name) {
    return '$name schreibt';
  }

  @override
  String get threadWhatSaidEachOther =>
      'Was ihr euch an dem Tag geschrieben habt';

  @override
  String get weeklySharedAnswers => 'Gemeinsame Antworten';

  @override
  String get weeklyGames => 'Spiele';

  @override
  String get weeklyJourneys => 'Wege';

  @override
  String get weeklyColorsOurAnswers => 'Die Farben unserer Antworten';

  @override
  String weeklySameDifferentOpenAnswers(int same, int different, int openText) {
    return '$same gleich, $different unterschiedlich, $openText offen';
  }

  @override
  String get weeklySame => 'Gleich';

  @override
  String get weeklyDifferent => 'Unterschiedlich';

  @override
  String get weeklyOpenAnswers => 'Offen';

  @override
  String get weeklyCanTryAgain => 'Du kannst es noch mal versuchen.';

  @override
  String get weeklyCouldNotLoadWeek =>
      'Eure Woche konnte nicht geladen werden.';

  @override
  String get weeklyOurWeek => 'Unsere Woche';

  @override
  String get weeklyTopics => 'Themen';

  @override
  String get weeklyDiscoveries => 'Entdeckungen';

  @override
  String get weeklyWeekTakesShapeHere =>
      'Sobald ihr verbunden seid, nimmt eure Woche hier Gestalt an.';

  @override
  String get weeklyOurPastWeeks => 'Unsere vergangenen Wochen';

  @override
  String get weeklyWhenWeekEndsThis =>
      'Wenn die Woche endet, bleibt dieser kleine Rückblick in eurem Verlauf.';

  @override
  String get weeklyTopicsFromThisWeek => 'Themen dieser Woche';

  @override
  String get weeklyNoTopicAnsweredBy =>
      'Diese Woche gibt es noch kein Thema, das ihr beide beantwortet habt.';

  @override
  String get weeklyQuestions => 'Eure Fragen';

  @override
  String get weeklyRecentOpenEndedAnswers => 'Neueste offene Antworten';

  @override
  String get weeklyOpenQuestionsBothAnswer =>
      'Offene Fragen, die ihr beide beantwortet, erscheinen hier.';

  @override
  String get usOurCalendar => 'Unser Kalender';

  @override
  String get calendarOurCalendar => 'Unser Kalender';

  @override
  String get calendarCouldNotLoadCalendar =>
      'Kalender konnte nicht geladen werden';

  @override
  String get calendarPleaseTryAgain => 'Bitte versuch es noch mal.';

  @override
  String get calendarConnectWithPartnerSee =>
      'Verbinde dich mit deinem Schatz, um euren Kalender zu sehen.';

  @override
  String calendarDayStreak(int streak) {
    String _temp0 = intl.Intl.pluralLogic(
      streak,
      locale: localeName,
      other: '$streak Tage',
      one: '1 Tag',
    );
    return 'Euer Rhythmus: $_temp0';
  }

  @override
  String get calendarPreviousMonth => 'Vorheriger Monat';

  @override
  String get calendarNextMonth => 'Nächster Monat';

  @override
  String get calendarDailyQuestionsCompletedActivity =>
      'Tagesfragen erledigt   · Aktivität';

  @override
  String get calendarNoActivitiesOnThis =>
      'An diesem Tag gibt es noch keine Aktivität.';

  @override
  String get calendarLoadMore => 'Mehr laden';

  @override
  String get calendarDailyQuestionsCompleted => ', Tagesfragen erledigt';

  @override
  String get calendarAnsweredTogether => 'Zusammen beantwortet';

  @override
  String get calendarAddedMemory => 'Erinnerung hinzugefügt';

  @override
  String get calendarJourneyCompleted => 'Weg abgeschlossen';

  @override
  String get calendarGameCompleted => 'Spiel abgeschlossen';

  @override
  String get calendarRetry => 'Erneut versuchen';

  @override
  String get calendarTodayDone => 'Die Fragen von heute sind erledigt';

  @override
  String get calendarRhythmContinues => 'Euer Rhythmus läuft · heute ist dran';

  @override
  String get calendarRhythmStart => 'Heute kann ein neuer Rhythmus beginnen';

  @override
  String get weeklyNoDistributionSaved =>
      'Für diese vergangene Woche ist keine Verteilung gespeichert.';

  @override
  String get weeklyNoSharedAnswersYet => 'Noch keine gemeinsamen Antworten.';

  @override
  String get weeklyTitleThisWeek => 'Unsere Woche';

  @override
  String get weeklyTitlePastWeek => 'Unsere gemeinsame Woche';

  @override
  String historyAnswersAlikeDifferent(int structured, int same, int different) {
    String _temp0 = intl.Intl.pluralLogic(
      structured,
      locale: localeName,
      other: 'Von $structured Antworten',
      one: 'Von 1 Antwort',
    );
    return '$_temp0: $same gleich und $different unterschiedlich.';
  }

  @override
  String historyOpenedAnswersTogether(int answered) {
    String _temp0 = intl.Intl.pluralLogic(
      answered,
      locale: localeName,
      other: 'Ihr habt $answered Antworten zusammen geöffnet.',
      one: 'Ihr habt 1 Antwort zusammen geöffnet.',
    );
    return '$_temp0';
  }

  @override
  String historyWhatLearned(String text) {
    return 'Was du erfahren hast: $text';
  }

  @override
  String get historyQuestionDay => 'Frage des Tages';

  @override
  String historyOnePhoneAlike(int same, int different) {
    return 'Ein Handy · $same gleich, $different unterschiedlich';
  }

  @override
  String historyHowWas(String title) {
    return 'Wie war „$title“?';
  }

  @override
  String get historyAddMemory => 'Erinnerung hinzufügen';

  @override
  String get historyNotNow => 'Jetzt nicht';

  @override
  String historyLearnedAbout(String partnerName) {
    return 'Was du über $partnerName erfahren hast';
  }

  @override
  String get nudgeCouldNotSendRight => 'Konnte gerade nicht gesendet werden.';

  @override
  String get nudgeNudged => 'Angestupst';

  @override
  String get nudgePartnerSActivityNotifications =>
      'Die Aktivitätsmitteilungen deines Schatzes sind aus.';

  @override
  String get nudgeCanNudgeAgainTomorrow =>
      'Für heute reicht’s. Morgen kannst du wieder anstupsen.';

  @override
  String get nudgeCanNudgeAgainLater => 'Gleich kannst du wieder anstupsen.';

  @override
  String get nudgeNudge => 'Anstupsen';

  @override
  String get themesAll => 'Alle';

  @override
  String get themesQuestions => 'Fragen';

  @override
  String get themesGames => 'Spiele';

  @override
  String get themesNoTopicsInThis => 'Keine Themen für diesen Filter.';

  @override
  String get gameStartOurQuiz => 'Unser Quiz starten';

  @override
  String get discussConversations => 'Eure Gespräche';

  @override
  String todayHLeft(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Noch $hours Stunden',
      one: 'Noch 1 Stunde',
    );
    return '$_temp0';
  }

  @override
  String get settingsTopicsPreferences => 'Themen und Vorlieben';

  @override
  String get settingsSupport => 'Hilfe';

  @override
  String get settingsThanks => 'Danke';

  @override
  String get settingsSupportReveal =>
      'Eure Antworten öffnen sich füreinander, wenn ihr beide geantwortet habt. Eine Aktivität zu öffnen zählt nicht als Antwort.';

  @override
  String get settingsSupportControls =>
      'Mitteilungsberechtigung und Uhrzeit der Erinnerungen verwaltest du im Mitteilungsbereich der Einstellungen. Mit „Meine Daten herunterladen“ bekommst du eine Kopie dessen, was du geteilt hast.';

  @override
  String get settingsThanksBody =>
      'Danke an die Paare, die Atcha mit uns wachsen lassen, und an alle Open-Source-Mitwirkenden.';

  @override
  String get settingsOpenSystemSettings => 'Einstellungen öffnen';

  @override
  String get personalHomeScreenWidget => 'Widget für den Startbildschirm';

  @override
  String get personalThisWeek => 'Diese Woche';

  @override
  String get personalOurDays => 'Unsere Tage';

  @override
  String get memoryEditorNoPlans => 'Ihr habt noch keine gespeicherten Pläne.';

  @override
  String get memoryEditorPlanPhotoFailed =>
      'Die Angaben des Plans sind übernommen, das Foto nicht. Versuch es noch mal oder wähl ein Foto.';

  @override
  String get timeJustNow => 'Gerade eben';

  @override
  String timeMinutesAgo(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Vor $minutes Min.',
      one: 'Vor 1 Min.',
    );
    return '$_temp0';
  }

  @override
  String get timeYesterday => 'Gestern';

  @override
  String timeHoursAgo(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Vor $hours Std.',
      one: 'Vor 1 Std.',
    );
    return '$_temp0';
  }

  @override
  String timeDaysAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Vor $days Tagen',
      one: 'Vor 1 Tag',
    );
    return '$_temp0';
  }

  @override
  String get todaySummaryAllDone =>
      'Heute habt ihr alle drei zusammen geschafft.';

  @override
  String todaySummaryWaitingFor(String name) {
    return 'Dein Teil ist fertig; jetzt fehlt noch $name.';
  }

  @override
  String get todaySummaryPartnerFallback => 'dein Schatz';

  @override
  String get todaySummaryQuestion => 'Die Frage des Tages wartet auf euch.';

  @override
  String get todaySummaryQuiz => 'Das Quiz des Tages wartet auf euch.';

  @override
  String get todaySummaryGame => 'Das Spiel wartet auf euch.';

  @override
  String get todaySummaryQuizAndGame => 'Quiz und Spiel warten auf euch.';

  @override
  String get todaySummaryQuestionAndQuiz =>
      'Frage und Quiz des Tages warten auf euch.';

  @override
  String get todaySummaryQuestionAndGame =>
      'Frage des Tages und Spiel warten auf euch.';

  @override
  String get settingsLanguage => 'Sprache';

  @override
  String get settingsLanguageSystem => 'Systemstandard';

  @override
  String get settingsLanguageSelected => 'Ausgewählt';

  @override
  String get localReminderBody =>
      'Ein kleiner Moment für die Fragen von heute?';

  @override
  String get widgetStateBoth => 'Beide haben geantwortet';

  @override
  String get widgetStateMine => 'Du hast geantwortet';

  @override
  String get widgetStatePartner => 'Du bist dran';

  @override
  String get widgetStateOpen => 'Wartet auf euch';

  @override
  String get widgetOpen => 'Öffnen';

  @override
  String get widgetOpenSpace => 'Öffnet euren privaten Raum';

  @override
  String widgetWeekLine(
    String answers,
    String games,
    String same,
    String different,
  ) {
    return 'Diese Woche · Antworten: $answers · Runden: $games\ngleich: $same · verschieden: $different';
  }

  @override
  String widgetWeekShort(String answers) {
    return 'Diese Woche · Antworten: $answers';
  }

  @override
  String widgetDaysTogether(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Tage zusammen',
      one: '1 Tag zusammen',
    );
    return '$_temp0';
  }

  @override
  String widgetActionLine(String name, String action) {
    return '$name · $action';
  }

  @override
  String get widgetActionMessage => 'Neue Nachricht';

  @override
  String get widgetActionAnswered => 'Frage beantwortet';

  @override
  String get widgetActionGame => 'Runde gespielt';

  @override
  String get widgetActionJourney => 'Weg fortgesetzt';

  @override
  String get widgetActionMemory => 'Erinnerung hinzugefügt';

  @override
  String get widgetActionNudge => 'Hat dich angestupst';

  @override
  String get widgetActionReveal => 'Eure Antworten sind da';

  @override
  String get widgetActionDefault => 'Euer gemeinsamer Raum wartet';

  @override
  String get widgetJustNow => 'Gerade eben';

  @override
  String widgetMinutesAgo(String n) {
    return 'vor $n Min.';
  }

  @override
  String widgetHoursAgo(String n) {
    return 'vor $n Std.';
  }

  @override
  String get widgetYesterday => 'Gestern';

  @override
  String widgetDaysAgo(String n) {
    return 'vor $n T.';
  }

  @override
  String get rhythmTitle => 'Unser Rhythmus';

  @override
  String rhythmDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Diese Woche habt ihr an $count Tagen gemeinsam geantwortet',
      one: 'Diese Woche habt ihr an 1 Tag gemeinsam geantwortet',
    );
    return '$_temp0';
  }

  @override
  String get rhythmFresh => 'Eure Woche fängt gerade erst an.';

  @override
  String rhythmDayMet(String day) {
    return '$day: gemeinsam geantwortet';
  }

  @override
  String rhythmDayQuiet(String day) {
    return '$day: ruhig';
  }

  @override
  String get personalizationEffect =>
      'Diese Auswahl beeinflusst leicht die Frage des Tages, die Quiz- und Spielrunden unter Heute und die Reihenfolge der Themen unter Entdecken. Eure beiden Auswahlen zählen gleich, und manche Tage bleiben für alle gleich. Keine KI, kein Tracking.';

  @override
  String personalizationTopicCount(int count) {
    return '$count/6 gewählt';
  }

  @override
  String get albumsTitle => 'Alben';

  @override
  String get albumAll => 'Alle';

  @override
  String get albumFirstYear => 'Unser erstes Jahr';

  @override
  String albumYear(int year) {
    return 'Unser Jahr $year';
  }

  @override
  String get albumTrips => 'Reisen';

  @override
  String get albumDates => 'Dates';

  @override
  String get albumHome => 'Zuhause';

  @override
  String get albumMilestones => 'Meilensteine';

  @override
  String get albumEveryday => 'Alltag';

  @override
  String get albumOlderHint =>
      'Lade unten ältere Erinnerungen, um sie auch hier zu sehen.';

  @override
  String rewindTitle(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: 'Euer Jahrestag: $years Jahre',
      one: 'Euer Jahrestag: 1 Jahr',
    );
    return '$_temp0';
  }

  @override
  String rewindBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Dieses Jahr habt ihr $count Erinnerungen gesammelt. Spult gemeinsam zurück.',
      one: 'Dieses Jahr habt ihr 1 Erinnerung gesammelt. Spult gemeinsam zurück.',
      zero: 'Es ist nicht zu spät für die erste Erinnerung dieses Jahres.',
    );
    return '$_temp0';
  }

  @override
  String get rewindAction => 'Das Jahr zurückspulen';

  @override
  String get discussReply => 'Antworten';

  @override
  String discussReplyingTo(String name) {
    return 'Antwort an $name';
  }

  @override
  String get discussCancelReply => 'Antwort abbrechen';

  @override
  String get discussQuotedPhoto => 'Foto';

  @override
  String discussQuoteSemantics(String name, String text) {
    return 'Antwort auf $name: $text';
  }

  @override
  String get discussReplyHint =>
      'Wische eine Nachricht nach rechts, um zu antworten; halte sie gedrückt für mehr.';

  @override
  String todayUnreadMessages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count neue Nachrichten',
      one: '1 neue Nachricht',
    );
    return '$_temp0';
  }

  @override
  String get todayInviteStart => 'Heute warten drei kleine Dinge auf euch.';

  @override
  String get duelBothChose => 'Ihr habt beide das gewählt';

  @override
  String duelChampionRounds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hat sich $count Runden gehalten',
      one: 'Hat sich 1 Runde gehalten',
    );
    return '$_temp0';
  }

  @override
  String get duelRunnersUp => 'Knapp dahinter';

  @override
  String get checkinTitle => 'Wie geht es uns diesen Monat?';

  @override
  String get checkinSkipped =>
      'Du hast diesen Monat ausgelassen. Du kannst ihn trotzdem ausfüllen.';

  @override
  String get checkinFillAnyway => 'Trotzdem ausfüllen';

  @override
  String checkinPartnerDoneYourTurn(String partner) {
    return '$partner hat ausgefüllt. Mit deinem öffnen sich beide nebeneinander.';
  }

  @override
  String get discussCopy => 'Kopieren';

  @override
  String get discussCopied => 'Kopiert';

  @override
  String get discussEdit => 'Bearbeiten';

  @override
  String get discussDelete => 'Löschen';

  @override
  String get discussDeleteTitle => 'Diese Nachricht löschen?';

  @override
  String get discussDeleteBody =>
      'Sie wird für euch beide gelöscht. Das lässt sich nicht rückgängig machen.';

  @override
  String get discussEditing => 'Du bearbeitest deine Nachricht';

  @override
  String get discussCancelEdit => 'Bearbeiten beenden';

  @override
  String get discussEdited => 'bearbeitet';

  @override
  String get discussMessageActions => 'Nachricht';

  @override
  String get weeklyAuctionName => 'Die Auktion der Woche';

  @override
  String get weeklyEntryAuctionLine =>
      'Diese Woche: Stellt mit demselben Budget ein Team zusammen und stimmt ab, welches besser ist.';

  @override
  String get weeklyEmpty =>
      'Die Liste dieser Woche ist noch nicht fertig. Schaut gleich noch einmal nach.';

  @override
  String get weeklyAnswerSealed => 'Deine Antwort ist versiegelt';

  @override
  String weeklyWaitingFor(String name) {
    return '$name hat noch nicht geantwortet. Ihr seht alles gemeinsam, sobald ihr beide geantwortet habt.';
  }

  @override
  String weeklyPartnerAnswered(String name) {
    return '$name hat geantwortet. Du bist dran.';
  }

  @override
  String weeklyPoints(int points) {
    return '$points Punkte';
  }

  @override
  String weeklyAuctionBudget(int left, int total) {
    return 'Übrige Punkte: $left / $total';
  }

  @override
  String weeklyAuctionPicked(int n, int max) {
    return '$n / $max gewählt';
  }

  @override
  String get weeklyAuctionConfirm => 'Mein Team festlegen';

  @override
  String get weeklyAuctionOverBudget => 'Deine Auswahl übersteigt das Budget.';

  @override
  String weeklyRosterOf(String name) {
    return '${name}s Team';
  }

  @override
  String get weeklyAuctionVoteTitle => 'Welches Team ist besser?';

  @override
  String weeklyAuctionVoted(String name) {
    return 'Du hast abgestimmt. Das Ergebnis erscheint, sobald auch $name abgestimmt hat.';
  }

  @override
  String weeklyAuctionWinner(String name) {
    return 'Siegerteam: $name';
  }

  @override
  String get weeklyAuctionSplit =>
      'Die Stimmen sind geteilt. Diese Debatte klärt ihr unter euch.';

  @override
  String weeklySource(String name, String license) {
    return 'Quelle: $name · $license';
  }

  @override
  String get weeklyNextWeek => 'Nächste Woche kommt das nächste Spiel.';

  @override
  String get failureOverBudget => 'Deine Auswahl übersteigt das Budget.';

  @override
  String get capsuleEyebrow => 'Für euch beide';

  @override
  String get capsuleTitle => 'Zeitkapsel';

  @override
  String get capsuleLead =>
      'Ein Brief an euer zukünftiges Ich: bis zu 1.000 Zeichen und ein Foto. Einmal versiegelt, kann ihn niemand lesen, auch ihr nicht. Wenn der Tag kommt, öffnet ihr ihn gemeinsam und er wird zur Erinnerung.';

  @override
  String get capsuleWrite => 'Eine Kapsel vorbereiten';

  @override
  String get capsuleBodyLabel => 'An euer zukünftiges Ich';

  @override
  String get capsuleBodyHint => 'Was soll passiert sein, wenn du das liest?';

  @override
  String get capsulePhotoAdd => 'Foto hinzufügen (optional)';

  @override
  String get capsulePhotoRemove => 'Foto entfernen';

  @override
  String get capsuleOpensLabel => 'Wann soll sie sich öffnen?';

  @override
  String capsulePresetMonths(int n) {
    return 'In $n Monaten';
  }

  @override
  String get capsulePresetYear => 'In 1 Jahr';

  @override
  String get capsulePresetAnniversary => 'An unserem Jahrestag';

  @override
  String get capsulePresetPick => 'Datum wählen';

  @override
  String get capsuleDatePickerTitle => 'Öffnungsdatum';

  @override
  String capsuleOpensOn(String date) {
    return 'Öffnet sich am $date';
  }

  @override
  String get capsuleSealButton => 'Versiegeln';

  @override
  String get capsuleSealConfirmTitle => 'Diese Kapsel versiegeln?';

  @override
  String capsuleSealConfirmBody(String date) {
    return 'Bis zum $date kann sie niemand lesen, auch du nicht. Einmal versiegelt, lässt sie sich nicht mehr bearbeiten, nur löschen.';
  }

  @override
  String get capsuleSealed => 'Versiegelt';

  @override
  String capsuleDaysLeft(int n) {
    return 'Noch $n Tage';
  }

  @override
  String get capsuleHasPhoto => 'mit einem Foto';

  @override
  String capsulePartnerSealed(String name, String date) {
    return '$name hat auch eine Kapsel versiegelt. Öffnet sich am $date';
  }

  @override
  String capsulePartnerReady(String name) {
    return 'Die Kapsel von $name öffnet sich heute.';
  }

  @override
  String get capsuleReadyTitle => 'Bereit zum Öffnen';

  @override
  String get capsuleReadyBody =>
      'Der Tag deiner Kapsel ist da. Öffnet sie gemeinsam.';

  @override
  String get capsuleOpenMine => 'Meine Kapsel öffnen';

  @override
  String capsuleOpenPartner(String name) {
    return 'Kapsel von $name öffnen';
  }

  @override
  String get capsuleDelete => 'Kapsel löschen';

  @override
  String get capsuleDeleteConfirmTitle => 'Diese Kapsel löschen?';

  @override
  String get capsuleDeleteConfirmBody =>
      'Der Inhalt wird endgültig gelöscht. Das lässt sich nicht rückgängig machen.';

  @override
  String get capsuleOpenedTitle => 'Geöffnete Kapseln';

  @override
  String get capsuleOpenedMine => 'Deine Kapsel';

  @override
  String capsuleOpenedPartner(String name) {
    return 'Die Kapsel von $name';
  }

  @override
  String get capsuleOpenedDetail => 'In den Erinnerungen';

  @override
  String get capsuleMemoryTitle => 'Zeitkapsel';

  @override
  String get bizCapsuleTitle => 'Zeitkapsel';

  @override
  String get bizCapsuleDetail => 'Ein Brief an euer zukünftiges Ich';

  @override
  String bizCapsuleSealedDetail(int n) {
    return 'Versiegelt · noch $n Tage';
  }

  @override
  String get bizCapsuleReadyDetail => 'Bereit zum Öffnen';

  @override
  String get inboxCapsule => 'Eure Zeitkapsel öffnet sich heute.';

  @override
  String get failureCapsuleExists => 'Du hast bereits eine versiegelte Kapsel.';

  @override
  String get yearTitle => 'Unser Jahr';

  @override
  String get yearEyebrow => 'Euer Jahresrückblick';

  @override
  String yearHeading(int year) {
    return 'Unser $year';
  }

  @override
  String get yearEmpty =>
      'Aus diesem Jahr gibt es noch nichts zu zeigen. Es füllt sich, während ihr antwortet und spielt.';

  @override
  String yearDaysTogether(int n) {
    return '$n Tage zusammen';
  }

  @override
  String yearDaysThisYear(int n) {
    return '$n davon in diesem Jahr';
  }

  @override
  String get yearAnswersEyebrow => 'Antworten';

  @override
  String get yearAnswersLine => 'Antworten von euch beiden';

  @override
  String yearRounds(int n) {
    return '$n Fragen, Quizze und Spiele geöffnet';
  }

  @override
  String get yearGamesEyebrow => 'Spiele';

  @override
  String yearTopGame(int n) {
    return 'euer meistgespieltes, $n-mal';
  }

  @override
  String yearWeeklyGames(int n) {
    return '$n Wochenspiele abgeschlossen';
  }

  @override
  String get yearMemoriesEyebrow => 'Erinnerungen';

  @override
  String get yearMemoriesLine => 'Erinnerungen gesammelt';

  @override
  String yearPhotos(int n) {
    return 'mit $n Fotos';
  }

  @override
  String get yearRhythmEyebrow => 'Euer Rhythmus';

  @override
  String get yearStreakLine => 'Tage am Stück, eure längste Serie';

  @override
  String yearActiveDays(int n) {
    return '$n verschiedene Tage';
  }

  @override
  String yearBusiestDay(String weekday) {
    return 'meist am $weekday';
  }

  @override
  String yearBusiestMonth(String month) {
    return 'aktivster Monat: $month';
  }

  @override
  String get yearShare => 'Diese Karte teilen';

  @override
  String get yearShareText => 'Unser Jahr mit Atcha HS';

  @override
  String get yearSharePrivacy =>
      'Das geteilte Bild enthält nur die Zahlen dieser Karte: keine Namen, Antworten oder Fotos.';

  @override
  String get yearToCapsule => 'Eine Kapsel für nächstes Jahr hinterlassen';

  @override
  String get bizYearTitle => 'Unser Jahr';

  @override
  String bizYearDetail(int year) {
    return 'Euer Rückblick auf $year ist da';
  }

  @override
  String settingsVersion(String version) {
    return 'Atcha HS $version';
  }

  @override
  String get settingsIntimate => 'Nähe-Paket (18+)';

  @override
  String get settingsIntimateDetail =>
      'Behutsame Fragen zu Verlangen und Nähe. Es erscheint nur, wenn ihr beide es einschaltet; die Wahl des anderen siehst du nie.';

  @override
  String get settingsIntimateWaiting =>
      'Deine Seite ist an. Das Paket erscheint, sobald auch dein Partner es einschaltet.';

  @override
  String get settingsIntimateMutual =>
      'Ihr habt es beide eingeschaltet. Das Paket erscheint in Entdecken und Heute; schaltest du es aus, verschwindet es sofort.';

  @override
  String get premiumFreeToday =>
      'Jeden Tag ein Erlebnis aus Heute: Frage, Quiz oder Spiel';

  @override
  String get premiumFreeWeekly =>
      'Haftanın oyunu: düello, sıralama ve açık artırma';

  @override
  String get premiumFreeTalk => 'Gespräche und alle eure Unterhaltungen';

  @override
  String get premiumFreeMemories => 'Erinnerungen und Fotos, An diesem Tag';

  @override
  String get premiumFreeDays => 'Wichtige Tage und eure Pläne';

  @override
  String get premiumFreeUs => 'Unser Jahr und die Zeitkapsel';

  @override
  String get premiumFreeYou =>
      'Personalisierung, Sicherheit, Kontoeinstellungen und Datenexport';

  @override
  String get authReviewSignIn => 'Anmeldung für Store-Prüfer';

  @override
  String get authReviewTitle => 'Anmeldung für Store-Prüfer';

  @override
  String authReviewBody(String email) {
    return 'Nur für die beiden Demokonten der Store-Prüfer. Gib die Prüf-Passphrase für $email ein.';
  }

  @override
  String get authReviewPassphrase => 'Prüf-Passphrase';

  @override
  String get authReviewContinue => 'Anmelden';

  @override
  String get todaySummaryBrowse => 'Das steht heute an.';

  @override
  String presenceHere(Object name) {
    return '$name ist da';
  }

  @override
  String get presenceOnThis => 'Ihr seid gerade beide hier';

  @override
  String get togetherOpen => 'Gemeinsam öffnen';

  @override
  String get togetherOpenHint =>
      'Ihr seid beide da: Es öffnet sich auf beiden Bildschirmen gleichzeitig.';

  @override
  String togetherOpenedBy(Object name) {
    return '$name hat es geöffnet';
  }

  @override
  String get settingsPresenceTitle => 'Zeigen, wenn ich da bin';

  @override
  String get settingsPresenceBody =>
      'Solange Atcha offen ist, sieht dein Herzensmensch, dass du da bist; schaltest du es aus, siehst du es umgekehrt auch nicht. Zeiten oder Verläufe werden nicht gespeichert.';

  @override
  String get noteAdd => 'Notiz hinzufügen';

  @override
  String get noteEdit => 'Notiz bearbeiten';

  @override
  String get noteSheetTitle => 'Eine Notiz zu deiner Antwort';

  @override
  String get noteHint =>
      'Warum genau das? Ein Moment, an den es dich erinnert?';

  @override
  String noteSealed(Object name) {
    return 'Deine Notiz bleibt verschlossen, bis $name auch antwortet.';
  }

  @override
  String noteVisible(Object name) {
    return 'Die Antworten sind offen: $name sieht deine Notiz sofort.';
  }

  @override
  String get noteRemove => 'Notiz entfernen';

  @override
  String noteSemantics(Object note) {
    return 'Notiz: $note';
  }

  @override
  String get noteAdded => 'Notiz hinzugefügt';

  @override
  String get talkTonight => 'Heute Abend drüber reden';

  @override
  String get talkTonightSaved => 'Für heute Abend gemerkt';

  @override
  String get talkTonightTitle => 'Heute Abend reden';

  @override
  String talkTonightByPartner(Object name) {
    return 'Von $name gemerkt';
  }

  @override
  String get talkTonightByMe => 'Von dir gemerkt';

  @override
  String get talkDone => 'Haben wir besprochen';

  @override
  String get talkDoneState => 'Ihr habt darüber gesprochen';

  @override
  String get talkLimit => 'Ihr könnt bis zu drei Themen merken.';

  @override
  String get failureNotRevealed =>
      'Das öffnet sich, sobald ihr beide geantwortet habt.';

  @override
  String get localTonightBody =>
      'Ihr habt euch ein Thema für heute Abend gemerkt.';

  @override
  String get todayFocusReady => 'Ihr habt beide geantwortet';

  @override
  String get todayFocusQuestionOpen => 'Eure Antworten öffnen sich gemeinsam';

  @override
  String todayPartnerWaitingOnYou(Object name) {
    return '$name hat geantwortet, du bist dran';
  }

  @override
  String todayRoundPartnerProgress(String name, int done, int total) {
    return '$name: $done/$total beantwortet';
  }

  @override
  String todayRoundYourProgress(int done, int total) {
    return 'Du: $done/$total';
  }

  @override
  String get todayOpenConversation => 'Gespräch öffnen';

  @override
  String get todayClosureTitle => 'Das Gespräch von heute';

  @override
  String get todayClosureBody =>
      'Alle drei geschafft. Jetzt kommt das Schönste: über eure Antworten reden.';

  @override
  String get deepAnniversaryTitle => 'Euer Jahrestag ist bald';

  @override
  String get deepAnniversaryBody =>
      'Schreibt eine Zeitkapsel an euer zukünftiges Ich und öffnet sie gemeinsam.';

  @override
  String get deepYearTitle => 'Unser Jahr';

  @override
  String get deepYearBody => 'Was ihr dieses Jahr beantwortet und erlebt habt.';

  @override
  String get deepTimeTitle => 'Habt ihr gerade Zeit füreinander?';

  @override
  String get deepTimeBody => 'Ein längeres Spiel, ein Weg oder ein Date-Plan.';

  @override
  String get exploreLead => 'Für danach, oder wenn ihr Zeit füreinander habt.';

  @override
  String get exploreQuickTitle => 'Etwas Kurzes';

  @override
  String get exploreQuickSubtitle => 'Fünf Fragen, ein paar Minuten.';

  @override
  String exploreAllGames(int count) {
    return 'Alle Spiele ($count)';
  }

  @override
  String get exploreFewerGames => 'Weniger anzeigen';

  @override
  String get exploreDeepTitle => 'Wenn ihr Zeit füreinander habt';

  @override
  String get exploreDeepSubtitle => 'Für einen Abend oder ein Wochenende.';

  @override
  String get exploreCapsuleTitle => 'Zeitkapsel';

  @override
  String get exploreCapsuleBody => 'Ein Brief an eure Zukunft.';

  @override
  String get exploreAskTitle => 'Stell deine eigene Frage';

  @override
  String get exploreAskBody => 'Öffnet sich, wenn ihr beide antwortet.';

  @override
  String get konusTurnTitle => 'Du bist dran';

  @override
  String get konusTonightTitle => 'Heute Abend';

  @override
  String get konusAllTitle => 'Alle Gespräche';

  @override
  String get konusFilterUnread => 'Ungelesen';

  @override
  String konusRowYou(Object text) {
    return 'Du: $text';
  }

  @override
  String konusRowPartner(Object name, Object text) {
    return '$name: $text';
  }

  @override
  String konusRowPartnerNote(Object name) {
    return '$name hat eine Notiz hinzugefügt';
  }

  @override
  String get konusRowNoMessages => 'Noch keine Nachrichten';

  @override
  String get settingsReminderAuto => 'Zu meiner üblichen Zeit';

  @override
  String get settingsReminderAutoHint =>
      'Ungefähr dann, wenn du sonst antwortest, höchstens einmal am Tag.';

  @override
  String get konusStartersTitle => 'Fang das Gespräch an';

  @override
  String get konusStarterWhy => 'Warum genau das?';

  @override
  String get konusStarterDidntKnow => 'Das wusste ich nicht.';

  @override
  String get konusStarterRemind => 'Das erinnert mich an etwas …';

  @override
  String get bizHistoryTitle => 'Verlauf';

  @override
  String get bizHistoryDetail =>
      'Eure Erinnerungen, eure gemeinsamen Antworten und worüber ihr gesprochen habt.';

  @override
  String get todayClosureTomorrow => 'Morgen wartet eine neue Frage auf euch.';

  @override
  String get exploreHeroEyebrow => 'Für heute Abend';

  @override
  String weeklyInsightAnswers(int answers) {
    String _temp0 = intl.Intl.pluralLogic(
      answers,
      locale: localeName,
      other: 'Diese Woche habt ihr $answers Fragen gemeinsam beantwortet.',
      one: 'Diese Woche habt ihr 1 Frage gemeinsam beantwortet.',
    );
    return '$_temp0';
  }

  @override
  String weeklyInsightSame(int same) {
    String _temp0 = intl.Intl.pluralLogic(
      same,
      locale: localeName,
      other: 'Bei $same davon wart ihr einer Meinung.',
      one: 'Bei 1 davon wart ihr einer Meinung.',
    );
    return '$_temp0';
  }

  @override
  String weeklyInsightPlay(int games) {
    String _temp0 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: 'Diese Woche habt ihr $games Spiele zusammen gespielt.',
      one: 'Diese Woche habt ihr 1 Spiel zusammen gespielt.',
    );
    return '$_temp0';
  }

  @override
  String get usCalendarDetail => 'Euer Rhythmus, wichtige Tage und Pläne';

  @override
  String get discussNewMessages => 'Neue Nachrichten';

  @override
  String get discussJumpLatest => 'Zur neuesten Nachricht';

  @override
  String get profilePickCharacter => 'Oder wähle eine Figur';

  @override
  String profileUseCharacter(String name) {
    return 'Figur $name verwenden';
  }

  @override
  String get reactionGroupSpicy => 'Heiß';

  @override
  String get reactionMore => 'Alle Emojis';

  @override
  String get bondStageCuriosity => 'Neugier';

  @override
  String get bondStageCloseness => 'Nähe';

  @override
  String get bondStageTrust => 'Vertrauen';

  @override
  String get bondStageSecureBase => 'Sicherer Hafen';

  @override
  String get bondStageDeepBond => 'Tiefe Bindung';

  @override
  String bondStageLine(String stage) {
    return 'Stufe: $stage';
  }

  @override
  String bondNextLine(int n, String stage) {
    return 'Noch $n Fragen bis $stage';
  }

  @override
  String get bondDeepest => 'Ihr seid hier auf der tiefsten Stufe';

  @override
  String get bondHeroEyebrow => 'Euer nächster Schritt';

  @override
  String get bondPlayNow => 'Jetzt spielen';

  @override
  String get bondAnother => 'Anderes Thema';

  @override
  String bondPlaying(String game, int n) {
    return '$game · $n Fragen';
  }

  @override
  String get bondKeepGoing => 'Macht weiter';

  @override
  String bondNextTopic(String topic) {
    return 'Als Nächstes: $topic';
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
