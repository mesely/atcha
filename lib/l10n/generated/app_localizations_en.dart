// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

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
      other: 'days together',
      one: 'The first day of your story',
    );
    return '$_temp0';
  }

  @override
  String usDaysTogetherSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days together',
      one: 'The first day of your story',
    );
    return '$_temp0';
  }

  @override
  String usHorizonDay(int number, String distance) {
    return 'Day $number in $distance';
  }

  @override
  String usHorizonYear(int number, String distance) {
    return 'Year $number in $distance';
  }

  @override
  String usHorizonDayTomorrow(int number) {
    return 'Day $number is tomorrow';
  }

  @override
  String usHorizonYearTomorrow(int number) {
    return 'Year $number is tomorrow';
  }

  @override
  String usDistanceDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '$count day',
    );
    return '$_temp0';
  }

  @override
  String usDistanceWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weeks',
      one: '$count week',
    );
    return '$_temp0';
  }

  @override
  String usDistanceMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months',
      one: '$count month',
    );
    return '$_temp0';
  }

  @override
  String get usSoloTitle => 'This space is for the two of you.';

  @override
  String get usSoloMessage =>
      'When your partner joins, your story will gather here.';

  @override
  String get usSoloAction => 'Invite your partner';

  @override
  String get timelineDailyQuestion => 'Question of the day';

  @override
  String get timelineToneLight => 'Light';

  @override
  String get timelineToneDeep => 'Deep';

  @override
  String get timelineToneFlirty => 'Flirty';

  @override
  String get timelineGame => 'Game';

  @override
  String get timelineMemoryTrip => 'Trip';

  @override
  String get timelineMemoryDate => 'Date';

  @override
  String get timelineMemoryHome => 'Home';

  @override
  String get timelineMemoryMilestone => 'Milestone';

  @override
  String timelineMemoryByPartner(String name) {
    return 'Added by $name';
  }

  @override
  String insightAnsweredTogether(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You answered $count questions together.',
      one: 'You answered $count question together.',
    );
    return '$_temp0';
  }

  @override
  String insightTopPack(String pack) {
    return 'You talked most about $pack.';
  }

  @override
  String insightSameChoice(int same, int total) {
    return 'On choice questions you picked the same thing $same of $total times.';
  }

  @override
  String insightMemoriesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You added $count memories.',
      one: 'You added $count memory.',
    );
    return '$_temp0';
  }

  @override
  String insightGamesCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You finished $count games.',
      one: 'You finished $count game.',
    );
    return '$_temp0';
  }

  @override
  String milestoneOrdinal(int number) {
    return '$number';
  }

  @override
  String get milestoneStoryStartLabel => 'Day one · your story began';

  @override
  String milestoneConnectedLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Days in · you joined Atcha HS together',
      one: 'Day one · you joined Atcha HS together',
    );
    return '$_temp0';
  }

  @override
  String get milestoneConnectedYearLabel => 'You joined Atcha HS together';

  @override
  String get milestoneDayLabel => 'days together';

  @override
  String milestoneYearLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'years together',
      one: 'year together',
    );
    return '$_temp0';
  }

  @override
  String milestoneAnswersLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'questions answered together',
      one: 'question answered together',
    );
    return '$_temp0';
  }

  @override
  String get milestoneFirstAnswerNumeral => 'First';

  @override
  String get milestoneFirstAnswerLabel => 'answer together';

  @override
  String milestoneOnThisDayNumeral(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years',
      one: '$count year',
    );
    return '$_temp0';
  }

  @override
  String get milestoneOnThisDayLabel => 'ago today';

  @override
  String get commonRetry => 'Try again';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonClose => 'Close';

  @override
  String get commonContinue => 'Continue';

  @override
  String get commonDone => 'Done';

  @override
  String get commonLoading => 'Loading';

  @override
  String get commonSkipForNow => 'Skip for now';

  @override
  String get navToday => 'Today';

  @override
  String get navPlay => 'Play';

  @override
  String get navUs => 'Us';

  @override
  String get you => 'You';

  @override
  String get partnerFallbackName => 'Your partner';

  @override
  String get coupleMarkLabel => 'Profile and settings';

  @override
  String get answerHidden => 'Answer hidden';

  @override
  String get answerHiddenAnswered =>
      'Answered, opens when you both have answered';

  @override
  String get revealCompleted => 'Answers revealed';

  @override
  String get reactionMeToo => 'Me too';

  @override
  String get statusSending => 'Sending';

  @override
  String get statusSent => 'Sent';

  @override
  String get statusWaiting => 'Waiting for connection';

  @override
  String get statusFailed => 'Couldn\'t send';

  @override
  String get statusOffline => 'Offline, your answer is saved on this device';

  @override
  String get offlineBanner =>
      'You\'re offline. Your answers are saved and will be sent when you reconnect.';

  @override
  String stepProgress(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String progressOf(int current, int total) {
    return '$current of $total';
  }

  @override
  String charactersRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count characters left',
      one: '1 character left',
      zero: 'Character limit reached',
    );
    return '$_temp0';
  }

  @override
  String get badgeNew => 'New';

  @override
  String countBadgeLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new',
    );
    return '$_temp0';
  }

  @override
  String scaleValueLabel(int value, int max) {
    return '$value of $max';
  }

  @override
  String typeToConfirm(String word) {
    return 'Type “$word” to confirm.';
  }

  @override
  String get sheetDragHandle => 'Swipe down to close';

  @override
  String mediaTileMore(int count) {
    return '+$count';
  }

  @override
  String get errorTitle => 'Something went wrong';

  @override
  String get failureOffline => 'No connection. Try again once you\'re online.';

  @override
  String get failureTimeout => 'That took too long. Try again in a moment.';

  @override
  String get failureNotAuthenticated =>
      'Your session has ended. Please sign in again.';

  @override
  String get failureAuthInvalidCredentials => 'Email or password is incorrect.';

  @override
  String get failureAuth => 'Couldn\'t sign in. Try again shortly.';

  @override
  String get failureInviteInvalid =>
      'This invite is no longer valid. You can ask for a new code.';

  @override
  String get failureInviteExpired =>
      'This invite has expired. You can ask for a new code.';

  @override
  String get failureInviteOwn =>
      'This is your own invite code. Share it with your partner.';

  @override
  String get failureInviteUnavailable => 'This code belongs to another couple.';

  @override
  String get failureAlreadyConnected => 'You\'re already part of a couple.';

  @override
  String get failureAlreadyRevealed =>
      'The answers are open and can\'t be changed now.';

  @override
  String get failurePremiumRequired => 'This opens with Atcha+.';

  @override
  String get failureFreeLimitReached =>
      'That\'s today\'s free rounds. See you tomorrow.';

  @override
  String get failurePartnerRequired => 'Your partner needs to join for this.';

  @override
  String get failureToneNotEnabled =>
      'You both need to opt in to this kind of question.';

  @override
  String get failureTooManyPhotos => 'You\'ve reached the photo limit.';

  @override
  String get failureRateLimited =>
      'Let\'s slow down. Try again in a few minutes.';

  @override
  String get failureNotFound => 'We couldn\'t find that.';

  @override
  String get failureInvalidAnswer =>
      'This answer couldn\'t be saved. Please check it.';

  @override
  String get failureInvalidName => 'Please enter a valid name.';

  @override
  String get failureInvalidDate => 'Please choose a valid date.';

  @override
  String get failureNoContent => 'There\'s nothing new to show right now.';

  @override
  String get failureInvalidRequest => 'This can\'t be done right now.';

  @override
  String get failureUnknown => 'Something unexpected happened. Try again.';

  @override
  String get envMissingTitle => 'Configuration missing';

  @override
  String get envMissingBody =>
      'Provide SUPABASE_URL and SUPABASE_ANON_KEY with --dart-define.';

  @override
  String get welcomeTitle => 'A little closer, every day.';

  @override
  String get welcomeStart => 'Get started';

  @override
  String get welcomeHaveCode => 'I have an invite code';

  @override
  String get authEmailTitle => 'Let\'s begin with your <i>email</i>';

  @override
  String get authEmailBody =>
      'We will send you a 6-digit sign-in code. No password, nothing to remember.';

  @override
  String get authEmailLabel => 'Your email address';

  @override
  String get authEmailHint => 'name@example.com';

  @override
  String get authEmailInvalid =>
      'This address looks incomplete. Would you take another look?';

  @override
  String get authSendCode => 'Send code';

  @override
  String get authOrDivider => 'or';

  @override
  String get authContinueApple => 'Continue with Apple';

  @override
  String get authContinueGoogle => 'Continue with Google';

  @override
  String get authPrivacyNote =>
      'We only use your address to sign you in. Your answers stay between the two of you.';

  @override
  String get authRateLimited =>
      'A code was requested a few times in a short while. You can try again in a minute.';

  @override
  String get authProviderFailed =>
      'Sign-in did not complete. You can try again or continue with your email.';

  @override
  String get authCodeTitle => 'Your code is <i>on its way</i>';

  @override
  String get authCodeSentTo => 'We sent a 6-digit code to:';

  @override
  String get authCodeFieldLabel => '6-digit sign-in code';

  @override
  String get authCodeWrong =>
      'That code did not match or has expired. You can ask for a new one.';

  @override
  String get authVerify => 'Verify';

  @override
  String get authResend => 'Send a new code';

  @override
  String authResendIn(int seconds) {
    return 'New code in ${seconds}s';
  }

  @override
  String get authCodeResent => 'We sent a new code.';

  @override
  String get authChangeEmail => 'Change email';

  @override
  String get authCodeSpamHint =>
      'If it has not arrived, the spam folder is worth a look.';

  @override
  String get onboardingBack => 'Back';

  @override
  String get onboardingNameTitle => 'What should we <i>call</i> you?';

  @override
  String get onboardingNameBody =>
      'Your first name is enough. Your partner will see you by it.';

  @override
  String get onboardingNameHint => 'Your name';

  @override
  String get onboardingUsTitle => 'How long have you been <i>together</i>?';

  @override
  String get onboardingUsBody =>
      'If you like, add the day you began and we will remember your special days. Only the two of you see this date.';

  @override
  String get onboardingDateLabel => 'The day you began';

  @override
  String get onboardingDatePlaceholder => 'Choose a date';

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
      other: '$countString days',
      one: '1 day',
      zero: 'Today',
    );
    return '$_temp0';
  }

  @override
  String get onboardingDateSheetTitle => 'When did it begin?';

  @override
  String get onboardingLongDistance => 'Long-distance relationship';

  @override
  String get onboardingLongDistanceDetail =>
      'If you live in different cities or countries.';

  @override
  String get onboardingLater => 'I will add it later';

  @override
  String get onboardingConnectTitle => '<i>Invite</i> your partner';

  @override
  String get connectTitle => '<i>Invite</i> your partner';

  @override
  String get connectInviteBody =>
      'Share the link; you will see it here as soon as your partner joins.';

  @override
  String get connectEnterBody => 'Type the 8-character code your partner sent.';

  @override
  String connectCodeSemantics(String code) {
    return 'Invite code $code';
  }

  @override
  String get connectCopied => 'Copied';

  @override
  String get connectShare => 'Share the link';

  @override
  String get connectShareAgain => 'Share again';

  @override
  String get connectShareSubject => 'An invite to Atcha HS';

  @override
  String connectShareMessage(String link, String code) {
    return 'I left you a question on Atcha HS. Answer it too and both of ours open together: $link\nOur code: $code';
  }

  @override
  String get connectRegenerate => 'Create a new link';

  @override
  String get connectRegenerated =>
      'Your new link is ready. The old one no longer works.';

  @override
  String get connectCancelInvite => 'Cancel invite';

  @override
  String get connectCancelTitle => 'Cancel this invite?';

  @override
  String get connectCancelBody =>
      'No one can join with this link any more. You can create a new one whenever you like.';

  @override
  String get connectCancelKeep => 'Keep it';

  @override
  String get connectCancelled => 'Invite cancelled.';

  @override
  String get connectNoInvite => 'You have no open invite right now.';

  @override
  String get connectCreate => 'Create an invite link';

  @override
  String get connectViewInvite => 'View invite';

  @override
  String get connectCodeFieldLabel => 'Invite code';

  @override
  String connectInvitedYou(String name) {
    return '<i>$name</i> left you a question.';
  }

  @override
  String get connectInvitedYouAnonymous => 'A question was left for you.';

  @override
  String get connectJoinBody =>
      'Once you answer too, both of your answers open together. After that a new question waits for you every day.';

  @override
  String get connectJoin => 'Join';

  @override
  String get connectOtherCode => 'Enter a different code';

  @override
  String get joinProblemInvalidTitle => 'This invite is no longer valid.';

  @override
  String get joinProblemInvalidBody => 'You can ask for a new code.';

  @override
  String get joinProblemMalformedTitle => 'That isn\'t an invite code.';

  @override
  String get joinProblemMalformedBody =>
      'Codes have 8 characters and never contain 0, O, 1 or I. Would you check the code once more?';

  @override
  String get joinProblemExpiredTitle => 'This invite has expired.';

  @override
  String get joinAskNewCode => 'You can ask your partner for a new code.';

  @override
  String get joinProblemOwnTitle => 'This is your own invite.';

  @override
  String get joinProblemOwnBody =>
      'Send this link to your partner; you will be connected once they join.';

  @override
  String get joinProblemOwnAction => 'Show my invite';

  @override
  String get joinProblemConnectedTitle => 'You are already connected.';

  @override
  String get joinProblemConnectedBody =>
      'To join a new invite, first end the current connection in Settings.';

  @override
  String get joinProblemUnavailableTitle =>
      'This code belongs to another couple.';

  @override
  String get joinProblemRateLimitedTitle => 'Let\'s take a short break.';

  @override
  String get joinProblemRateLimitedBody =>
      'Many codes were tried in a short while. You can try again in a little while.';

  @override
  String get joinProblemOfflineTitle => 'You\'re offline.';

  @override
  String get joinProblemOfflineBody => 'You can try again once you are online.';

  @override
  String get joinBackToToday => 'Back to Today';

  @override
  String get joinSignedOutTitle => 'You came with an <i>invitation</i>';

  @override
  String get joinSignedOutBody =>
      'Sign in first. Then you can see who invited you and join with one tap.';

  @override
  String get joinSignIn => 'Sign in';

  @override
  String get joinChecking => 'Checking the invite';

  @override
  String get connectedTitle => 'You are <i>connected</i>.';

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
      other: 'Together for $countString days.',
      one: 'Together for 1 day.',
      zero: 'Your story starts today.',
    );
    return '$_temp0';
  }

  @override
  String get connectedRestoredTitle => 'Your old space is <i>back</i>';

  @override
  String get connectedRestoredBody =>
      'Everything you collected together is right where you left it.';

  @override
  String connectedPairLabel(String you, String partner) {
    return '$you and $partner';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get placeholderBody => 'This page is being prepared.';

  @override
  String get todayEyebrowToday => 'Today';

  @override
  String get answerToneLight => 'Light';

  @override
  String get answerToneDeep => 'Deep';

  @override
  String get answerToneFlirty => 'Flirty';

  @override
  String get todayAnswer => 'Answer';

  @override
  String get todaySoloAnsweredCopy =>
      'Your answer is saved. You\'ll open it together once your partner joins.';

  @override
  String todayPartnerAnsweredCopy(String name) {
    return '$name answered. Once yours is in, both open together.';
  }

  @override
  String todayAlmostCopy(String name) {
    return '$name answered. Once your answer arrives, both open together.';
  }

  @override
  String get todayReveal => 'Open the answers';

  @override
  String get todayReact => 'React';

  @override
  String get todayReactedCopy =>
      'Today\'s page is complete. A new question tomorrow.';

  @override
  String get todayInvite => 'Invite your partner';

  @override
  String get todayEmptyTitle => 'Today\'s question is on its way.';

  @override
  String get todayEmptyBody => 'It will be here shortly.';

  @override
  String answerPrivacy(String name) {
    return 'Your answer stays hidden until $name answers too.';
  }

  @override
  String get answerPrivacySolo =>
      'Your answer stays hidden until your partner joins and answers.';

  @override
  String get answerTextHint => 'Write what comes to mind…';

  @override
  String get answerWhoMe => 'Me';

  @override
  String get answerEdit => 'Edit';

  @override
  String get answerSaveEdit => 'Save';

  @override
  String get answerDiscardTitle => 'Discard your changes?';

  @override
  String get answerDiscardBody =>
      'Your edits won\'t be saved; your previous answer stays as it was.';

  @override
  String get answerDiscardConfirm => 'Discard changes';

  @override
  String answerScale(int value, int steps) {
    return '$value/$steps';
  }

  @override
  String answerScaleWithLabel(int value, int steps, String label) {
    return '$value/$steps · $label';
  }

  @override
  String get revealAddNote => 'Add a note';

  @override
  String get openTitle => 'Open questions';

  @override
  String get openSubtitle =>
      'From the last 30 days: questions you haven\'t opened together yet.';

  @override
  String openStatusPartner(String name) {
    return '$name answered';
  }

  @override
  String get openStatusMine => 'Your answer is in';

  @override
  String get openStatusNone => 'No answers yet';

  @override
  String get openEmptyTitle => 'All opened.';

  @override
  String get openEmptyBody =>
      'You\'ve opened every question from the last 30 days together.';

  @override
  String get answerNotFoundTitle => 'This question can\'t be opened.';

  @override
  String get answerNotFoundBody =>
      'The link may be old or broken. Today\'s question is waiting for you.';

  @override
  String get todayViewAnswers => 'See the answers';

  @override
  String quoted(String text) {
    return '“$text”';
  }

  @override
  String get playSoloTitle => 'Games are for the two of you.';

  @override
  String get playSoloMessage =>
      'Once your partner joins, you can play together and see how well you know each other.';

  @override
  String get playSoloAction => 'Invite your partner';

  @override
  String get playStart => 'Play';

  @override
  String playRoundSize(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count questions',
      one: '1 question',
    );
    return '$_temp0';
  }

  @override
  String get playLockedPremium => 'Atcha+';

  @override
  String playFreeNote(int count) {
    return 'On the free plan you can play $count rounds a day.';
  }

  @override
  String get playLoadErrorTitle => 'Couldn\'t load the games.';

  @override
  String get playModeMatch => 'Match';

  @override
  String get playModeWho => 'Which of us';

  @override
  String get gamePackMixed => 'Mixed';

  @override
  String get gamePackLockedHint => 'Opens with Atcha+';

  @override
  String get gameStart => 'Start';

  @override
  String get gameFreeLimitAction => 'See Atcha+';

  @override
  String get gameInviteAction => 'Invite your partner';

  @override
  String get gameNotFoundTitle => 'This game is no longer available.';

  @override
  String sessionProgress(int index, int total) {
    return '$index/$total';
  }

  @override
  String sessionProgressSemantics(int index, int total) {
    return 'Question $index of $total';
  }

  @override
  String get sessionNext => 'Next';

  @override
  String get sessionSend => 'Send';

  @override
  String get sessionPrivacy =>
      'Your answers stay hidden until you\'ve both finished.';

  @override
  String get sessionWaitingTitle => 'Your round is done.';

  @override
  String sessionWaitingBody(String name) {
    return 'It\'s $name\'s turn. When they play too, the results open for both of you.';
  }

  @override
  String sessionPartnerProgress(int done, int total, String name) {
    return '$name · $done/$total';
  }

  @override
  String get sessionBackToPlay => 'Back to Play';

  @override
  String get sessionSending => 'Sending';

  @override
  String get sessionQueued => 'Will be sent when you\'re back online';

  @override
  String get sessionPlayAgain => 'Another round';

  @override
  String get sessionNotFoundTitle => 'This round can\'t be opened.';

  @override
  String get sessionNotFoundBody => 'The link may be old or broken.';

  @override
  String get sessionLoadErrorTitle => 'Couldn\'t load the round.';

  @override
  String get commonBack => 'Back';

  @override
  String get commonSave => 'Save';

  @override
  String get ideasTitle => 'Date ideas';

  @override
  String get ideasLead =>
      'Small things to do together. You choose where and when.';

  @override
  String get ideasPlaceAll => 'All';

  @override
  String get ideasSavedFilter => 'Saved';

  @override
  String get ideasSave => 'Save';

  @override
  String get ideasSavedState => 'Saved';

  @override
  String get ideasEmptyTitle => 'No ideas match.';

  @override
  String get ideasEmptyMessage => 'Remove a filter to see more.';

  @override
  String get ideasClearFilters => 'Clear filters';

  @override
  String get ideasSavedEmptyTitle => 'You haven\'t saved any ideas yet.';

  @override
  String get ideasSavedEmptyMessage =>
      'Save an idea you like; you\'ll both see it here and in Us.';

  @override
  String get ideasLoadErrorTitle => 'Couldn\'t load the ideas.';

  @override
  String get ideasTagEvde => 'At home';

  @override
  String get ideasTagDisarida => 'Outside';

  @override
  String get ideasTagUcretsiz => 'Free';

  @override
  String get ideasTagDusukButce => 'Low budget';

  @override
  String get ideasTagOrtaButce => 'Mid budget';

  @override
  String get ideasTagKisa => 'Short';

  @override
  String get ideasTagSpontane => 'Spontaneous';

  @override
  String get ideasTagRomantik => 'Romantic';

  @override
  String get ideasTagEglenceli => 'Fun';

  @override
  String get ideasTagYemek => 'Food';

  @override
  String get ideasTagKultur => 'Culture';

  @override
  String get ideasTagUzakMesafe => 'Long distance';

  @override
  String get timelineIdeaSavedByMe => 'You saved it';

  @override
  String timelineIdeaSavedByPartner(String name) {
    return '$name saved it';
  }

  @override
  String get memoryNewTitle => 'New memory';

  @override
  String get memoryEditTitle => 'Edit memory';

  @override
  String get memoryFieldTitle => 'Title';

  @override
  String get memoryTitleHint => 'Our first concert';

  @override
  String get memoryFieldDate => 'When';

  @override
  String get memoryDateSheetTitle => 'When did it happen?';

  @override
  String get memoryFieldCategory => 'What kind of memory?';

  @override
  String get memoryCategoryMoment => 'Moment';

  @override
  String get memoryCategoryOther => 'Other';

  @override
  String get memoryFieldLocation => 'Place (optional)';

  @override
  String get memoryLocationHint => 'By the seaside';

  @override
  String get memoryLocationNote =>
      'Only what you type is kept; no location data is collected.';

  @override
  String get memoryFieldBody => 'The story (optional)';

  @override
  String get memoryBodyHint => 'What stayed with you from that day…';

  @override
  String get memoryPhotosTitle => 'Photos';

  @override
  String memoryPhotosCount(int count, int max) {
    return '$count/$max';
  }

  @override
  String get memoryAddPhoto => 'Add photo';

  @override
  String get memoryRemovePhoto => 'Remove photo';

  @override
  String get memoryPhotoPrivacy =>
      'Photos are visible only to the two of you. Location and device details are removed before upload.';

  @override
  String get memoryPhotoUploading => 'Uploading';

  @override
  String get memoryPhotoFailed => 'Couldn\'t upload';

  @override
  String get memoryPhotoRetry => 'Try again';

  @override
  String get memoryPhotoUnreadable =>
      'This photo couldn\'t be opened. Try another one.';

  @override
  String get memoryPhotoTooLarge => 'This photo is too large.';

  @override
  String get memoryPhotoPermission =>
      'Atcha HS can\'t access your photos. You can allow it in Settings.';

  @override
  String memoryPhotosPartialFail(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Memory saved; $count photos couldn\'t upload.',
      one: 'Memory saved; 1 photo couldn\'t upload.',
    );
    return '$_temp0';
  }

  @override
  String get memorySave => 'Save';

  @override
  String get memoryDone => 'Done';

  @override
  String get memorySaved => 'Memory saved.';

  @override
  String get memoryDiscardTitle => 'Discard changes?';

  @override
  String get memoryDiscardBody => 'Changes you haven\'t saved will be lost.';

  @override
  String get memoryDiscardConfirm => 'Discard';

  @override
  String get memoryDeleteTitle => 'Delete this memory?';

  @override
  String get memoryDeleteBody =>
      'It\'s deleted for both of you, with its photos. This can\'t be undone.';

  @override
  String get memoryDeleteConfirm => 'Delete memory';

  @override
  String get memoryEditAction => 'Edit';

  @override
  String get memoryDeleteAction => 'Delete';

  @override
  String get memoryNotFoundTitle => 'This memory is gone.';

  @override
  String get memoryNotFoundBody =>
      'It may have been deleted or belong to another space.';

  @override
  String get memoryLoadErrorTitle => 'Couldn\'t load the memory.';

  @override
  String memoryPhotoOf(int index) {
    return 'Photo $index';
  }

  @override
  String get datesTitle => 'Important dates';

  @override
  String get datesAdd => 'Add a date';

  @override
  String get datesEmptyTitle => 'No dates yet.';

  @override
  String get datesEmptyMessage =>
      'Add birthdays or your first date; you\'ll see a quiet note as they come up.';

  @override
  String get datesKindAnniversary => 'Anniversary';

  @override
  String get datesKindBirthday => 'Birthday';

  @override
  String get datesKindCustom => 'Special day';

  @override
  String get datesEveryYear => 'Every year';

  @override
  String get datesOnce => 'Once';

  @override
  String get datesToday => 'Today';

  @override
  String get datesTomorrow => 'Tomorrow';

  @override
  String datesInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'in $count days',
      one: 'in 1 day',
    );
    return '$_temp0';
  }

  @override
  String datesInWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'in $count weeks',
      one: 'in 1 week',
    );
    return '$_temp0';
  }

  @override
  String datesInMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'in $count months',
      one: 'in 1 month',
    );
    return '$_temp0';
  }

  @override
  String get datesPast => 'Past';

  @override
  String get datesSheetNew => 'New date';

  @override
  String get datesSheetEdit => 'Edit date';

  @override
  String get datesFieldTitle => 'Name';

  @override
  String get datesTitleHint => 'Our first date';

  @override
  String get datesFieldDate => 'Date';

  @override
  String get datesRecurring => 'Repeat every year';

  @override
  String get datesDeleteTitle => 'Delete this date?';

  @override
  String get datesDeleteBody => 'It\'s removed for both of you.';

  @override
  String get datesDeleteConfirm => 'Delete date';

  @override
  String get datesLoadErrorTitle => 'Couldn\'t load the dates.';

  @override
  String get usAddMemory => 'Add a memory';

  @override
  String get usDatesLink => 'Important dates';

  @override
  String get datesStoryAnniversary => 'Your anniversary';

  @override
  String datesStorySince(String date) {
    return 'Since $date';
  }

  @override
  String get premiumEyebrow => 'Atcha+';

  @override
  String get premiumTitle => 'More of it, together.';

  @override
  String get premiumLead =>
      'Memories, Talk and the weekly game are always free. Atcha+ opens all three of Today and all of Explore for both of you.';

  @override
  String get premiumPlansTitle => 'Choose a plan';

  @override
  String get premiumMonthly => 'Monthly';

  @override
  String get premiumYearly => 'Yearly';

  @override
  String get premiumContinue => 'Continue';

  @override
  String get premiumRestore => 'Restore purchases';

  @override
  String get premiumTerms =>
      'The subscription renews at the end of each period until cancelled. Cancel any time in App Store or Google Play settings; it stays on until the period ends.';

  @override
  String get premiumStoreUnavailable =>
      'The store isn\'t responding right now. Try again shortly to see prices.';

  @override
  String get premiumStoreUnavailableShort => 'Store unavailable';

  @override
  String get premiumPending =>
      'Your payment is being processed by the store. Atcha+ will open by itself once it\'s confirmed.';

  @override
  String get premiumReceiptInUse =>
      'The subscription on this store account belongs to another Atcha HS account.';

  @override
  String get premiumInvalid =>
      'The purchase couldn\'t be verified. If you were charged, contact support.';

  @override
  String get premiumTryLater =>
      'The purchase can\'t be verified right now. If you were charged, don\'t worry; it will be retried automatically.';

  @override
  String get premiumUnknownError =>
      'The purchase couldn\'t be completed. You weren\'t charged.';

  @override
  String get premiumNothingToRestore => 'No subscription found to restore.';

  @override
  String get premiumActiveTitle => 'Atcha+ is on.';

  @override
  String get premiumActiveByMe => 'You opened Atcha+ for both of you.';

  @override
  String premiumActiveByPartner(String name) {
    return '$name opened Atcha+ for both of you.';
  }

  @override
  String premiumRenews(String date) {
    return 'Renews on $date.';
  }

  @override
  String premiumEnds(String date) {
    return 'Renewal is off; on until $date.';
  }

  @override
  String get premiumManage => 'Manage subscription';

  @override
  String get premiumWelcome => 'Atcha+ is open for both of you.';

  @override
  String get settingsName => 'Your name';

  @override
  String get settingsNameSheet => 'What should we call you?';

  @override
  String get settingsStartDate => 'The day you got together';

  @override
  String get settingsStartDateEmpty => 'Not set';

  @override
  String get settingsLongDistance => 'Long distance';

  @override
  String get settingsLongDistanceDetail =>
      'Brings long-distance questions and ideas forward.';

  @override
  String settingsConnectedWith(String name) {
    return 'Connected with $name';
  }

  @override
  String get settingsUnlink => 'Unlink';

  @override
  String get settingsUnlinkTitle => 'You\'re about to unlink';

  @override
  String get settingsUnlinkBody =>
      'Your shared space closes for both of you right away: answers, games, memories and photos are no longer visible. If the same two of you reconnect within 30 days, everything comes back; after that it is deleted for good.';

  @override
  String get settingsUnlinkExportFirst => 'Download my data first';

  @override
  String get settingsUnlinkConfirmTitle => 'Unlink now?';

  @override
  String get settingsUnlinkConfirmBody =>
      'Your partner will lose access to the shared space too.';

  @override
  String get settingsUnlinkWord => 'unlink';

  @override
  String get settingsUnlinked => 'Unlinked.';

  @override
  String get settingsSectionQuestions => 'Questions';

  @override
  String get settingsFlirty => 'Flirty questions';

  @override
  String get settingsSectionNotifications => 'Notifications';

  @override
  String get settingsPushAllow => 'Allow notifications';

  @override
  String get settingsPushAllowDetail =>
      'We tell you when your partner answers or writes. At most two reminders a day.';

  @override
  String get settingsPushDenied => 'Notifications are off';

  @override
  String get settingsPushDeniedDetail =>
      'You can turn them on for Atcha HS in your phone\'s settings.';

  @override
  String get settingsPushUnavailable => 'Notifications could not connect';

  @override
  String get settingsPushUnavailableDetail =>
      'Check your connection and try again. Your notification preferences stay saved.';

  @override
  String get settingsNotifReminder => 'Daily reminders';

  @override
  String get settingsPremium => 'Atcha+';

  @override
  String get settingsPremiumOn => 'On';

  @override
  String get settingsSectionData => 'Privacy and data';

  @override
  String get settingsExport => 'Export my data';

  @override
  String get settingsExportReady => 'Your data is ready.';

  @override
  String get settingsSignOut => 'Sign out';

  @override
  String get settingsSignOutTitle => 'Sign out?';

  @override
  String get settingsSignOutBody =>
      'Nothing is deleted; everything is here when you sign back in.';

  @override
  String get settingsDeleteAccount => 'Delete account';

  @override
  String get settingsDeleteTitle => 'Delete your account?';

  @override
  String get settingsDeleteBody =>
      'Your account and your shared space are deleted for good: answers, games, memories and photos. Your partner will see the space was closed. If you have a subscription, cancel it separately in your store settings. This can\'t be undone.';

  @override
  String get settingsDeleteWord => 'delete';

  @override
  String get settingsDeleteConfirm => 'Delete my account for good';

  @override
  String get pushPromptTitle => 'Should we tell you when your partner answers?';

  @override
  String get pushPromptBody =>
      'When your partner answers or writes, and when today\'s question is ready. At most two reminders a day; change it any time in Settings.';

  @override
  String get pushPromptAllow => 'Turn on notifications';

  @override
  String get pushPromptLater => 'Not now';

  @override
  String get commonSeeAll => 'See all';

  @override
  String get faceQuestion => 'Today\'s question';

  @override
  String get faceWouldYouRather => 'Would you rather';

  @override
  String get faceCheckIn => 'Check-in';

  @override
  String get faceTinyChallenge => 'Tiny challenge';

  @override
  String get faceMemory => 'A memory';

  @override
  String get faceConversation => 'Conversation';

  @override
  String get faceActionPick => 'Make your pick';

  @override
  String get faceActionCheckIn => 'Mark where you are';

  @override
  String get faceActionChallenge => 'Done, let me write';

  @override
  String get faceActionMemory => 'Tell it';

  @override
  String get faceOr => 'or';

  @override
  String get faceChallengeThen => 'Then write';

  @override
  String get faceConversationHint => 'Write first, then talk it through.';

  @override
  String todayGreeting(String greeting, String name) {
    return '$greeting, $name';
  }

  @override
  String get todayGreetingMorning => 'Good morning';

  @override
  String get todayGreetingDay => 'Good afternoon';

  @override
  String get todayGreetingEvening => 'Good evening';

  @override
  String get todayGreetingNight => 'Good night';

  @override
  String get presenceNeither => 'Waiting for you both';

  @override
  String presencePartnerAnswered(String name) {
    return '$name answered, your turn';
  }

  @override
  String presenceYouAnswered(String name) {
    return 'Opens together once $name answers';
  }

  @override
  String get presenceAlmost => 'Yours is on its way; then both open together';

  @override
  String get presenceBoth => 'You both answered. Open them together.';

  @override
  String get presenceRevealed => 'The answers are open. Leave a reaction.';

  @override
  String get presenceSolo => 'You\'ll open it together once your partner joins';

  @override
  String get presenceSoloSealed =>
      'Sealed; you\'ll open it together once your partner joins';

  @override
  String get sealedYours => 'Your answer is sealed';

  @override
  String sealedTheirs(String name) {
    return '$name sealed their answer';
  }

  @override
  String get voicesSame => 'Same page';

  @override
  String get voicesDiffer => 'You chose differently';

  @override
  String get revealSave => 'Save';

  @override
  String get revealSaved => 'Saved';

  @override
  String get roundOr => 'or';

  @override
  String roundPartnerNotStarted(String name) {
    return '$name hasn\'t started yet';
  }

  @override
  String roundPartnerProgress(int done, int total, String name) {
    return '$name · $done/$total';
  }

  @override
  String roundPartnerDone(String name) {
    return '$name is done and waiting for you';
  }

  @override
  String get roundStepYou => 'Your answer';

  @override
  String get roundTotHint => 'Tap or swipe; it moves on once you pick';

  @override
  String get roundWhoHint => 'Pick one of you';

  @override
  String get roundFlagAsk => 'Which is it to you?';

  @override
  String roundScenarioEyebrow(int index) {
    return 'Scenario $index';
  }

  @override
  String get roundScenarioYou => 'What would you do?';

  @override
  String roundSealedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count answers sealed',
      one: '1 answer sealed',
    );
    return '$_temp0';
  }

  @override
  String get roundSealedNote => 'They open when you\'ve both finished.';

  @override
  String get deckOpen => 'Open the card';

  @override
  String get deckNext => 'Next card';

  @override
  String get deckToSummary => 'What did we find?';

  @override
  String get scalePickHint => 'Pick the spot closest to you';

  @override
  String get scaleMiddle => 'Right in the middle';

  @override
  String get answerSeal => 'Send';

  @override
  String get lockedYourCopy => 'Your answer';

  @override
  String get readyMoment => 'Both envelopes are in.';

  @override
  String get readyLead =>
      'You both answered. Open them together, at the same moment if you\'re side by side.';

  @override
  String get askTitle => 'Ask your own question';

  @override
  String get introHowTitle => 'How it works';

  @override
  String introWithPartner(String name) {
    return 'Together with $name';
  }

  @override
  String get introSecret =>
      'Your pick stays hidden; then it\'s your partner\'s turn.';

  @override
  String get introTot1 => 'Quick round: tap or swipe, and it moves on.';

  @override
  String get introWho2 => 'Will you both point at the same person?';

  @override
  String get introFlags2 => 'Red or green? Plant your flag.';

  @override
  String get gamePackMixedShort => 'A bit of everything';

  @override
  String get introStepYouAnswer => 'You answer';

  @override
  String get introStepYouPick => 'You pick';

  @override
  String introStepThenPartner(String name) {
    return 'Then $name';
  }

  @override
  String get introStepReveal => 'Open together';

  @override
  String get askLead => 'It opens once you have both answered.';

  @override
  String get askText => 'Written answer';

  @override
  String get askChoice => 'Choices';

  @override
  String get askBinary => 'Either one';

  @override
  String askOption(int number) {
    return 'Option $number';
  }

  @override
  String get askAddOption => 'Add option';

  @override
  String get askRemoveOption => 'Remove last option';

  @override
  String get askSend => 'Send question';

  @override
  String get askRecent => 'Your questions';

  @override
  String get askEmpty => 'Let the first question be yours.';

  @override
  String get askInvalid =>
      'Check your question and options. Each option must be different.';

  @override
  String get askPartnerRequired =>
      'Connect with your partner first to share this question.';

  @override
  String get askPremium => 'Asking your own questions comes with Atcha+.';

  @override
  String get askExplorePremium => 'See Atcha+';

  @override
  String get askYourTurn => 'Your turn';

  @override
  String get askWaiting => 'Waiting for your partner';

  @override
  String get askRevealed => 'Opened together';

  @override
  String get savedTitle => 'Saved answers';

  @override
  String get savedLead => 'Answers you want to keep together.';

  @override
  String get savedEmptyTitle => 'A place for your favourites.';

  @override
  String get savedEmptyBody =>
      'Tap the bookmark on an opened answer. Both your answers stay together here.';

  @override
  String get savedMore => 'Show more';

  @override
  String get todayTogetherTitle => 'A little more us';

  @override
  String get playHubGuidesTitle => 'Journeys';

  @override
  String get playHubGuidesSubtitle =>
      'A topic in a few steps, together. Pause and carry on later.';

  @override
  String get playHubIdeasSubtitle => 'Little things to do together';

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
  String get playHubAskTitle => 'Ask your own question';

  @override
  String get playHubAskBody =>
      'Write the question on your mind. It opens once you\'ve both answered.';

  @override
  String get playHubSoloEyebrow => 'Invite first';

  @override
  String get guideCategoryConversation => 'Conversation';

  @override
  String get guideCategoryAppreciation => 'Appreciation';

  @override
  String get guideCategoryCommunication => 'Communication';

  @override
  String get guideCategoryTrust => 'Trust';

  @override
  String get guideCategoryRepair => 'Repair';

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
      other: '$count steps',
      one: '1 step',
    );
    return '$_temp0';
  }

  @override
  String get guideCompletedBadge => 'Done';

  @override
  String get guideInProgressBadge => 'In progress';

  @override
  String get guidesTitle => 'Journeys';

  @override
  String get guidesLead =>
      'You look at a topic in a few steps together, not a single question. Pause wherever you like; in the end your answers sit side by side.';

  @override
  String get guidesFeaturedEyebrow => 'For tonight';

  @override
  String get guidesContinueEyebrow => 'Pick up where you left off';

  @override
  String get guidesLoadErrorTitle => 'Journeys couldn\'t load.';

  @override
  String get guidesEmptyTitle => 'No journeys yet.';

  @override
  String get guidesEmptyMessage =>
      'New journeys will show up here as they\'re added.';

  @override
  String get guideStepsTitle => 'Steps';

  @override
  String get guideStepRead => 'Read together';

  @override
  String get guideStepTogether => 'Do it together';

  @override
  String get guideStepAnswer => 'You both answer';

  @override
  String get guideStepAnswerHint => 'Answers open once you\'ve both written.';

  @override
  String get guideStart => 'Start the journey';

  @override
  String get guideContinue => 'Continue';

  @override
  String get guideUnlock => 'Open with Atcha+';

  @override
  String get guideLockedNote =>
      'Journeys open with Atcha+: from saying thank you to after an argument, all of them.';

  @override
  String get guideToneTitle => 'This journey waits for both of you to opt in.';

  @override
  String get guideToneMessage =>
      'Flirty content shows once you\'ve both turned it on in Settings. Until then, it\'s shown to neither of you.';

  @override
  String get guideToneAction => 'Go to Settings';

  @override
  String get guideNotFoundTitle => 'This journey is no longer here.';

  @override
  String get guideLoadErrorTitle => 'The journey couldn\'t load.';

  @override
  String get guideBackToGuides => 'Back to journeys';

  @override
  String guideSessionProgress(int index, int total) {
    return '$index/$total';
  }

  @override
  String guideSessionProgressSemantics(int index, int total) {
    return 'Step $index of $total';
  }

  @override
  String get guideReadEyebrow => 'Read';

  @override
  String get guideTogetherEyebrow => 'Together';

  @override
  String get guideAnswerEyebrow => 'Just your answer';

  @override
  String get guideNext => 'Next';

  @override
  String get guideFinish => 'Finish';

  @override
  String get guideTimerStart => 'Start the timer';

  @override
  String get guideTimerPause => 'Pause';

  @override
  String get guideTimerResume => 'Resume';

  @override
  String get guideTimerDone => 'Time\'s up';

  @override
  String guideTimerSemantics(String time) {
    return 'Time left $time';
  }

  @override
  String get guideSealedTitle => 'Your answer is <i>sealed.</i>';

  @override
  String guideSealedBody(String name) {
    return 'When $name answers, you\'ll both see it. You can keep going meanwhile.';
  }

  @override
  String get guideReadyTitle => 'You\'ve both <i>answered.</i>';

  @override
  String get guideReadyBody =>
      'When you\'re ready, you can open the answers together.';

  @override
  String get guideReveal => 'Open the answers';

  @override
  String get guideSave => 'Save';

  @override
  String get guideSaved => 'Saved';

  @override
  String get guideDoneTitle => 'You finished it <i>together.</i>';

  @override
  String guideDoneBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count answers opened together. What you saved waits for you in Us.',
      one: '1 answer opened together. What you saved waits for you in Us.',
    );
    return '$_temp0';
  }

  @override
  String get guideWaitingTitle => 'Your part is <i>done.</i>';

  @override
  String guideWaitingBody(String name) {
    return 'Once $name finishes, the answers open for you both.';
  }

  @override
  String guidePartnerProgress(String name, int done, int total) {
    return '$name · $done/$total';
  }

  @override
  String get guideBackToPlay => 'Back to Explore';

  @override
  String get guideAnswersTitle => 'Your answers';

  @override
  String get themesTitle => 'Topics';

  @override
  String get themesLead =>
      'Pick a topic if you like and look closer with games and journeys. The stars show how far you have come together; they are not a grade.';

  @override
  String get themesLoadErrorTitle => 'Topics couldn\'t load.';

  @override
  String get themePlayAsTitle => 'How would you like to play this topic?';

  @override
  String get themeFullRound => 'Full round';

  @override
  String get themeShortRound => 'Short round';

  @override
  String get themeGuidesTitle => 'Journeys on this topic';

  @override
  String get themeLockedTitle => 'This topic is in Atcha+.';

  @override
  String get themeLockedBody =>
      'With Atcha+, every topic, game and journey opens for both of you.';

  @override
  String get themeNotFoundTitle => 'This topic is no longer here.';

  @override
  String get gameLimitTitle => 'That\'s it for today.';

  @override
  String get ideasFeaturedEyebrow => 'For this week';

  @override
  String get ideasShortShelf => 'Short and sweet';

  @override
  String get ideasShortShelfSubtitle => 'Under an hour';

  @override
  String get ideasSavedShelf => 'Your saved ideas';

  @override
  String get ideasAllTitle => 'All ideas';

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
  String get ideasBudgetFree => 'Free';

  @override
  String get ideasBudgetLow => 'Low budget';

  @override
  String get ideasBudgetMid => 'Mid budget';

  @override
  String ideasLockedTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more ideas with Atcha+',
      one: 'One more idea with Atcha+',
    );
    return '$_temp0';
  }

  @override
  String get ideasLockedBody => 'From weekend escapes to surprises at home.';

  @override
  String ideasSaveSemantics(String title) {
    return 'Save: $title';
  }

  @override
  String ideasUnsaveSemantics(String title) {
    return 'Saved: $title. Tap to remove.';
  }

  @override
  String get ideasFiltersLabel => 'Filters';

  @override
  String askFor(String name) {
    return 'For $name';
  }

  @override
  String get askFormatLabel => 'How will you answer?';

  @override
  String get askLockedSample =>
      'When you picture us growing old together, what comes to mind first?';

  @override
  String get askAskedByYou => 'You asked';

  @override
  String askAskedByPartner(String name) {
    return '$name asked';
  }

  @override
  String get askSoloLead =>
      'Once your partner joins, questions travel between the two of you.';

  @override
  String get memoriesTitle => 'Your history';

  @override
  String memoriesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count memories',
      one: '1 memory',
    );
    return '$_temp0';
  }

  @override
  String memoriesPhotoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
      one: '1 photo',
    );
    return '$_temp0';
  }

  @override
  String get memoriesOnlyYou => 'Only the two of you can see them';

  @override
  String get memoriesAdd => 'Add a memory';

  @override
  String get memoriesEmptyTitle => 'Keep your first memory together.';

  @override
  String get memoriesEmptyBody =>
      'A photo, a few lines, a small day. Everything you keep here is seen only by the two of you.';

  @override
  String get memoriesEmptyAction => 'Add your first memory';

  @override
  String get memoriesLoadErrorTitle => 'Couldn\'t load your memories.';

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
    return 'Photo $index of $total';
  }

  @override
  String memoryStorySignature(String name) {
    return '— $name';
  }

  @override
  String get memoryOpenPhotos => 'Open the photos full screen';

  @override
  String usSinceDate(String date) {
    return 'Since $date';
  }

  @override
  String get usUpcomingTitle => 'Coming up';

  @override
  String get usDatesEmptyTitle => 'Days worth remembering';

  @override
  String get usDatesEmptyBody =>
      'Add birthdays, your anniversary and the days that are yours. They show up here as they come closer.';

  @override
  String get usDatesEmptyAction => 'Add a date';

  @override
  String get usDateAdd => 'New date';

  @override
  String usCountdownDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'days to go',
      one: 'day to go',
    );
    return '$_temp0';
  }

  @override
  String usCountdownMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'months to go',
      one: 'month to go',
    );
    return '$_temp0';
  }

  @override
  String usCountdownSemantics(String title, String date, String distance) {
    return '$title, $date, $distance';
  }

  @override
  String get usMemoriesEmptyTitle => 'Your first memory will live here';

  @override
  String get usMemoriesEmptyBody =>
      'A photo, a place, a sentence. What you keep is visible to the two of you only.';

  @override
  String usInsightsAnsweredLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'questions answered together',
      one: 'question answered together',
    );
    return '$_temp0';
  }

  @override
  String get usInsightsEarly =>
      'Answer a few more questions together and small notes about you two will appear here.';

  @override
  String get timelineGuide => 'Journey';

  @override
  String get timelineAsk => 'Your own question';

  @override
  String insightsMonthDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You both answered on $count days this month.',
      one: 'You both answered on 1 day this month.',
      zero: 'This month\'s first shared answer is waiting for you.',
    );
    return '$_temp0';
  }

  @override
  String insightsThemesThisMonth(String pack) {
    return 'This month you talked most about $pack.';
  }

  @override
  String insightsLearnedSentence(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You learned $count new things about each other.',
      one: 'You learned 1 new thing about each other.',
    );
    return '$_temp0';
  }

  @override
  String get savedUnsave => 'Remove from saved';

  @override
  String get savedRemoved => 'Removed from saved.';

  @override
  String get savedUndo => 'Undo';

  @override
  String savedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count answers',
      one: '1 answer',
    );
    return '$_temp0';
  }

  @override
  String get savedOpen => 'Open the answers';

  @override
  String get datesAnniversaryHint => 'Start date lives in Settings';

  @override
  String datesDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'days to go',
      one: 'day to go',
    );
    return '$_temp0';
  }

  @override
  String get datesFieldKind => 'What kind of day?';

  @override
  String get datesLater => 'Later';

  @override
  String get datesNextUp => 'Next up';

  @override
  String get datesPastSection => 'Passed';

  @override
  String get datesRecurringHint => 'When off, it\'s remembered once.';

  @override
  String get datesThisMonth => 'This month';

  @override
  String get datesTodayCheer => 'Today is your day.';

  @override
  String datesYearCount(int count) {
    return 'Year $count';
  }

  @override
  String welcomePage(int page, int total) {
    return 'Story $page of $total';
  }

  @override
  String get lockedWaitEyebrow => 'While you wait';

  @override
  String get lockedWaitPlayTitle => 'A game together';

  @override
  String get lockedWaitPlayBody =>
      'Start a short round; they play when it\'s their turn.';

  @override
  String get lockedWaitMemoryTitle => 'Add a memory';

  @override
  String get lockedWaitMemoryBody => 'Keep a photo from today in your story.';

  @override
  String get premiumForBoth => 'One membership, for both of you.';

  @override
  String premiumForBothDetail(String name) {
    return 'Nothing extra to pay for $name.';
  }

  @override
  String get premiumForBothSolo =>
      'When your partner joins, it opens for them too.';

  @override
  String get premiumFeaturesTitle => 'With Atcha+';

  @override
  String get premiumFeatIdeas => 'Every date idea';

  @override
  String get premiumFeatIdeasDetail => 'At home, out, or apart';

  @override
  String get premiumMonthlyDetail => 'Renews every month';

  @override
  String get premiumYearlyDetail => 'Renews once a year';

  @override
  String get premiumPendingTitle => 'Waiting for approval';

  @override
  String get premiumErrorTitle => 'The purchase didn\'t go through';

  @override
  String get premiumRestoreTitle => 'No subscription found';

  @override
  String get premiumSuccessEyebrow => 'Welcome';

  @override
  String get premiumActiveUnlocked => 'Open to you both';

  @override
  String premiumActiveManagedBy(String name) {
    return '$name manages the subscription.';
  }

  @override
  String get settingsHeaderEdit => 'Edit your profile';

  @override
  String settingsCoupleNames(String you, String partner) {
    return '$you & $partner';
  }

  @override
  String get settingsSectionRelationship => 'Your relationship';

  @override
  String get settingsSectionAccount => 'Account';

  @override
  String get settingsNotifSummaryAsk => 'Not allowed yet';

  @override
  String get settingsFlirtyExplain =>
      'Your choice stays private. Your partner only finds out once you\'ve both turned it on; they never see that you turned it on alone.';

  @override
  String get settingsFlirtyYou => 'You';

  @override
  String get settingsFlirtyStateOn => 'On';

  @override
  String get settingsFlirtyStateOff => 'Off';

  @override
  String get settingsFlirtyStateHidden => 'Private';

  @override
  String get settingsLicenses => 'Licenses and credits';

  @override
  String get settingsLicensesDetail => 'Fonts, artwork and open source';

  @override
  String get settingsPremiumTeaser =>
      'All three of Today, every game and journey';

  @override
  String get settingsPremiumActiveDetail => 'Open for you both';

  @override
  String get profileTitle => 'Your profile';

  @override
  String get profileAddPhoto => 'Add a photo';

  @override
  String get profileChangePhoto => 'Change photo';

  @override
  String get profileRemovePhoto => 'Remove photo';

  @override
  String profilePhotoPrivacy(String name) {
    return 'Only $name can see your photo.';
  }

  @override
  String get profilePhotoPrivacySolo =>
      'Only your partner will see your photo.';

  @override
  String get profilePhotoClean =>
      'Location and other hidden details are removed from the photo before it\'s uploaded.';

  @override
  String get profileUploading => 'Uploading photo…';

  @override
  String get profilePhotoUpdated => 'Your photo is updated.';

  @override
  String get profilePhotoRemoved => 'Your photo is removed.';

  @override
  String get profilePhotoDenied =>
      'Atcha HS can\'t reach your photos. You can allow it in your phone\'s settings.';

  @override
  String get profilePhotoUnreadable =>
      'This photo couldn\'t be opened. Try another one.';

  @override
  String get profilePhotoTooLarge =>
      'This photo is too large. Try a smaller one.';

  @override
  String get profileRemoveTitle => 'Remove your photo?';

  @override
  String get profileRemoveBody => 'Your initial shows instead.';

  @override
  String get profileRemoveConfirm => 'Remove';

  @override
  String get profilePhotoLabel => 'Your profile photo';

  @override
  String get profileEditPhotoLabel => 'Edit your photo';

  @override
  String get profileSectionAbout => 'About you';

  @override
  String get notifLead =>
      'Only what matters to you two. Everything else stays quiet.';

  @override
  String get notifGrantedTitle => 'On for this phone';

  @override
  String get notifGrantedDetail => 'Choose below which ones arrive.';

  @override
  String get notifDeniedNote =>
      'These wait until you allow notifications on the phone.';

  @override
  String get pushPromptEyebrow => 'Answers revealed';

  @override
  String get connectedNextEyebrow => 'Waiting for you now';

  @override
  String get connectedNextDaily => 'Today\'s question is waiting for you both';

  @override
  String get connectedNextPlay => 'Games to play together are open';

  @override
  String get connectedNextUs => 'Your memories and dates will gather in Us';

  @override
  String get settingsSectionAppearance => 'Appearance';

  @override
  String get settingsThemeRed => 'Burgundy';

  @override
  String get settingsThemeRedDetail => 'Night wine, rose and ivory';

  @override
  String get settingsThemeYellow => 'Sunlight';

  @override
  String get settingsThemeYellowDetail => 'Honey, peach and cream';

  @override
  String get settingsThemeNote => 'Changes on this device only.';

  @override
  String get legalPrivacy => 'Privacy Policy';

  @override
  String get legalTerms => 'Terms of Use';

  @override
  String get connectedSharedSpace => 'You now share one space.';

  @override
  String get authServerFailed =>
      'We could not send the code right now. You can try again in a few minutes.';

  @override
  String get gameStartMixed => 'Start mixed';

  @override
  String gameStartWithTheme(String theme) {
    return 'Start · $theme';
  }

  @override
  String get gameThemeOptional => 'Topic';

  @override
  String get premiumPrivateBeta => 'Private beta access';

  @override
  String get navExplore => 'Explore';

  @override
  String get navDiscuss => 'Talk';

  @override
  String get navTimeline => 'History';

  @override
  String reactionChipSemantics(String emoji, int count, String who) {
    return '$emoji, $count: $who';
  }

  @override
  String get reactionAdd => 'Add a reaction';

  @override
  String get reactionPickerTitle => 'Pick a reaction';

  @override
  String get reactionTypeHint => 'Type any other emoji';

  @override
  String get reactionGroupLove => 'Love';

  @override
  String get reactionGroupLaugh => 'Laughs';

  @override
  String get reactionGroupFeel => 'Feelings';

  @override
  String get reactionGroupThink => 'Thinking';

  @override
  String get reactionGroupHands => 'Hands';

  @override
  String get reactionGroupParty => 'Celebrate';

  @override
  String get reactionGroupThings => 'Little things';

  @override
  String get discussNotFoundTitle => 'This conversation isn\'t here anymore';

  @override
  String get discussNotFoundBody =>
      'It may have been removed, or it is no longer in your shared space.';

  @override
  String get discussAnswerFirst =>
      'Answer first. Then you\'ll see both answers and your conversation here.';

  @override
  String get discussAnswerAction => 'Answer';

  @override
  String get discussKindDaily => 'Question of the day';

  @override
  String get discussKindCustom => 'Your question';

  @override
  String get discussKindGuide => 'Journey';

  @override
  String get discussKindQuiz => 'Quiz';

  @override
  String get discussKindGame => 'Game';

  @override
  String discussPartnerPending(String name) {
    return '$name hasn\'t answered yet';
  }

  @override
  String get discussPartnerPendingShort => 'waiting';

  @override
  String get discussSame => 'You\'re on the same page';

  @override
  String get discussDifferent => 'You chose differently';

  @override
  String get discussThreadEmpty =>
      'Nobody has written yet. Would you like to say the first word?';

  @override
  String get discussToday => 'Today';

  @override
  String get discussYesterday => 'Yesterday';

  @override
  String get discussThreadLabel => 'Conversation';

  @override
  String get discussRetry => 'Send again';

  @override
  String get discussFailedRetry => 'Not sent · Try again';

  @override
  String get discussSending => 'Sending…';

  @override
  String get discussSend => 'Send';

  @override
  String get discussSaved => 'Saved';

  @override
  String get discussSubtitle =>
      'What you answered together, and what you said about it.';

  @override
  String get discussFilterAll => 'All';

  @override
  String get discussFilterQuestions => 'Questions';

  @override
  String get discussFilterQuizzes => 'Quizzes';

  @override
  String get discussFilterGames => 'Games';

  @override
  String get discussEmptyTitle => 'Nothing here yet';

  @override
  String get discussEmptyBody =>
      'Answer today\'s question and it shows up here, ready to talk about.';

  @override
  String get discussEmptyFilteredBody => 'Nothing of this kind yet.';

  @override
  String discussMessageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count messages',
      one: '1 message',
    );
    return '$_temp0';
  }

  @override
  String get todayQuizLabel => 'Today\'s quiz';

  @override
  String get todayGameLabel => 'Today\'s game';

  @override
  String todayRoundWaiting(String name) {
    return 'Waiting for $name';
  }

  @override
  String get todayRoundDone => 'Results open';

  @override
  String get todayRoundNeedsPartner =>
      'Once your partner joins, a quiz and a game wait here every day.';

  @override
  String get todayRoundNone =>
      'Couldn\'t be prepared today. There\'s more in Explore.';

  @override
  String get introSideBySide =>
      'You each answer for yourselves, then see them side by side.';

  @override
  String get exploreQuizzesTitle => 'Quizzes';

  @override
  String get exploreQuizzesSubtitle =>
      'Five questions about yourselves, side by side at the end.';

  @override
  String get exploreGamesTitle => 'Games';

  @override
  String get exploreGamesSubtitle => 'Quick picks. Are you on the same side?';

  @override
  String get bizPremiumTitle => 'Atcha+';

  @override
  String get bizPremiumActive => 'On for both of you.';

  @override
  String get bizPremiumUpsell => 'All three of Today, all of Explore.';

  @override
  String get todayQuestionLabel => 'Today\'s Question';

  @override
  String get roundPrevious => 'Previous';

  @override
  String get roundSkip => 'Skip';

  @override
  String get roundFinish => 'Finish';

  @override
  String get roundSkippedTitle => 'Some questions are unanswered';

  @override
  String roundSkippedBody(int count) {
    return 'You skipped $count questions. Finish anyway?';
  }

  @override
  String get roundReturn => 'Go back';

  @override
  String get memoryConversation => 'Talk about this memory';

  @override
  String get settingsNotifMessages => 'Messages';

  @override
  String get settingsNotifMemories => 'Memories';

  @override
  String get settingsNotifReactions => 'Reactions';

  @override
  String get discussOlderMessages => 'Older messages';

  @override
  String get memoriesOlder => 'Older memories';

  @override
  String get messageComposerHint => 'Write something…';

  @override
  String todayQuizInvitation(String topic) {
    return '$topic · Little discoveries';
  }

  @override
  String todayGameInvitation(String topic) {
    return '$topic · Go with your heart';
  }

  @override
  String get settingsNotifReminderHour => 'Reminder time';

  @override
  String settingsNotifReminderAt(String hour) {
    return '$hour:00';
  }

  @override
  String get waitingRoomTitle => 'Your side is done';

  @override
  String waitingRoomBody(String name) {
    return 'When $name joins, your answers open together. Meanwhile:';
  }

  @override
  String get waitingRoomBodyAnonymous =>
      'When your partner joins, your answers open together. Meanwhile:';

  @override
  String get waitingRoomAnswerFirst =>
      'Leave your own answer to today\'s question first; it opens together when your partner joins.';

  @override
  String get waitingRoomShare => 'Share your invite';

  @override
  String get waitingRoomIdea => 'Save a date idea';

  @override
  String get waitingRoomDate => 'Add your start date or a special day';

  @override
  String get dailySkip => 'Skip this question';

  @override
  String get dailySkipTitle => 'Skip this one?';

  @override
  String get dailySkipBody =>
      'A new question takes its place for both of you. You can skip one question a day.';

  @override
  String get dailySkipAnother => 'Show another question';

  @override
  String get dailySkipNotForUs => 'Not for us';

  @override
  String get dailySkipNotForUsDetail =>
      'It won\'t come back to you, and our content team will see it.';

  @override
  String get failureAlreadyAnswered =>
      'Someone already answered this one, so it can\'t be skipped.';

  @override
  String get failureSkipLimit =>
      'You already skipped a question today. A new one comes tomorrow.';

  @override
  String get failureNotToday =>
      'This is no longer today\'s question. Refresh the page.';

  @override
  String get failureQuestionChanged =>
      'Today\'s question just changed. Go back to see the new one.';

  @override
  String get whyTitle => 'Why this question?';

  @override
  String whyConstructBody(String construct) {
    String _temp0 = intl.Intl.selectLogic(construct, {
      'curiosity': 'A small, curious question to get to know each other again.',
      'self_disclosure': 'Sharing a small piece of yourself; when it goes both ways it can build closeness.',
      'responsiveness': 'What matters is less the answer than how it is received: being heard and understood.',
      'capitalization': 'Growing something good together makes the good moments more visible.',
      'appreciation': 'Putting the small kindnesses you notice into words.',
      'self_expansion': 'Imagining or trying new, exciting things together.',
      'empathic_accuracy': 'Seeing your answers to the same question side by side and getting curious where you match and where you differ. The point is understanding each other, not being right.',
      'repair': 'Talking about how you find your way back to each other after tension.',
      'shared_meaning':
          'Talking about your dreams, rituals and what makes you “us”.',
      'family_boundaries':
          'Talking about the “us” you build between two families.',
      'play': 'Laughing and having fun together is part of a relationship too.',
      'sexual_communication':
          'Being able to talk about intimacy with ease and respect.',
      'other': 'A small, curious question to get to know each other again.',
    });
    return '$_temp0';
  }

  @override
  String get whyNoEvidence =>
      'We didn\'t tie this one to research; it\'s here for talk and fun.';

  @override
  String revealBridge(String followup) {
    String _temp0 = intl.Intl.selectLogic(followup, {
      'capitalize': 'Grow the good news: what was the best part?',
      'validate':
          'Before solving anything: say what you understood in one sentence.',
      'curiosity': 'Curious why they picked that?',
      'action': 'Want to turn this into one small step this week?',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get microUnderstood => 'I hear you';

  @override
  String get microDidntKnow => 'I didn\'t know that';

  @override
  String get microCurious => 'Tell me more';

  @override
  String get microFeelsGood => 'That felt good';

  @override
  String get microSent => 'Sent to your conversation';

  @override
  String get settingsSafety => 'Support and safety';

  @override
  String get safetyLead =>
      'Atcha HS is not therapy or counselling. The questions are there to start conversations; they don\'t score or diagnose your relationship.';

  @override
  String get safetyProfessional =>
      'For the things that are hard for you, talking to a psychologist or a couples counsellor can be a good step.';

  @override
  String get premiumFreeTitle => 'Always free';

  @override
  String get premiumFreeList =>
      'One of Today\'s experiences every day · The weekly game · Talk and all your conversations · Memories and photos · On this day · Important days and your plans · Our year and the Time capsule · Personalization, safety and account settings · Exporting your data';

  @override
  String premiumYearlyRenewal(String price, String date) {
    return '$price in total, once a year. Start today and it renews on $date; with a free trial, the first payment comes after the trial.';
  }

  @override
  String premiumMonthlyRenewal(String price, String date) {
    return '$price, once a month. Start today and it renews on $date.';
  }

  @override
  String get ideasNoneTitle => 'No ideas to show right now.';

  @override
  String get ideasNoneMessage =>
      'Ideas will be here soon. Check back in a little while.';

  @override
  String get ideasShelfError => 'Couldn\'t load the date ideas.';

  @override
  String get ideasShelfEmpty => 'No date ideas to show right now.';

  @override
  String get planMake => 'Make it a plan';

  @override
  String get planOpen => 'Open your plan';

  @override
  String get planEditTitle => 'Your plan';

  @override
  String get planEditLead =>
      'All optional. Add what you know; the rest can wait.';

  @override
  String get planVenueLabel => 'Place';

  @override
  String get planVenueHint => 'Add a place: a café, a park, at home…';

  @override
  String get planWhenLabel => 'When?';

  @override
  String get planWhenDate => 'Pick a day';

  @override
  String get planWhenThisWeek => 'This week';

  @override
  String get planWhenThisWeekend => 'This weekend';

  @override
  String get planWhenNextWeek => 'Next week';

  @override
  String get planDatePickerTitle => 'Which day?';

  @override
  String get planPhotoLabel => 'Photo';

  @override
  String get planPhotoAdd => 'Add a photo';

  @override
  String get planPhotoReplace => 'Replace';

  @override
  String get planPhotoRemove => 'Remove';

  @override
  String get planPhotoSemantics => 'Your plan\'s photo';

  @override
  String get planRemindLabel => 'Remind us the day before';

  @override
  String get planBroadNote =>
      'Pick the exact day and we\'ll remind you the day before.';

  @override
  String get planSave => 'Save the plan';

  @override
  String get planEyebrow => 'Your plan';

  @override
  String get planEdit => 'Edit';

  @override
  String get planNoDetails =>
      'Saved, nothing more yet. Add a day, a place or a photo if you like.';

  @override
  String get planRemindOn => 'Reminder the day before';

  @override
  String get planRemindOff => 'No reminder';

  @override
  String get planPast => 'This plan\'s time has passed.';

  @override
  String get planMissingNotice =>
      'That plan is gone. Here are your date ideas.';

  @override
  String get planForget => 'Remove the plan';

  @override
  String get planForgetConfirmTitle => 'Remove this plan?';

  @override
  String get planForgetConfirmBody =>
      'The idea leaves your saved ones; the place, day and photo you added are deleted.';

  @override
  String get planShelfTitle => 'Your plans';

  @override
  String get togetherKindQuiz => 'Quiz';

  @override
  String get togetherKindGame => 'Game';

  @override
  String get togetherKindGuide => 'Journey';

  @override
  String togetherPartnerStarted(String name) {
    return '$name started it · Your turn';
  }

  @override
  String get togetherYouStarted => 'Pick up where you left off';

  @override
  String togetherPartnerNext(String name) {
    return 'You\'re done · $name is next';
  }

  @override
  String get togetherResultsReady => 'Answers are ready to open';

  @override
  String togetherSemantics(String kind, String title, String status) {
    return '$kind: $title. $status';
  }

  @override
  String get guideHowTitle => 'How it works';

  @override
  String guideHowAnswers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You each answer $count questions on your own.',
      one: 'You each answer one question on your own.',
    );
    return '$_temp0 The answers open together once you both have.';
  }

  @override
  String guideHowTogether(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count steps you do together:',
      one: 'One step you do together:',
    );
    return '$_temp0 side by side or on a call, talking.';
  }

  @override
  String guideHowTime(int minutes) {
    return 'About $minutes minutes in all. Pause any time and pick it up later.';
  }

  @override
  String get guideHowDone =>
      'It\'s complete once both your answers are open, and it stays in Talk.';

  @override
  String guideAnswerInstruction(String name) {
    return '$name can\'t see your answer yet; it opens for both of you once you\'ve both answered.';
  }

  @override
  String guidePartnerNotStarted(String name) {
    return '$name hasn\'t started yet';
  }

  @override
  String guidePartnerAnswering(String name, int done, int total) {
    return '$name is answering · $done/$total';
  }

  @override
  String guidePartnerDone(String name) {
    return '$name finished their answers';
  }

  @override
  String get discussUnreadSemantics => 'New message';

  @override
  String get premiumFeatToday => 'All of Today';

  @override
  String get premiumFeatTodayDetail => 'Question, quiz and game, every day';

  @override
  String get premiumFeatExplore => 'All of Explore';

  @override
  String get premiumFeatExploreDetail =>
      'Every game, quiz and journey, your own questions and the special packs';

  @override
  String get premiumFeatNew => 'New Atcha+ content';

  @override
  String get premiumFeatNewDetail => 'New topics and journeys as they arrive';

  @override
  String get atchaPlus => 'Atcha+';

  @override
  String get todayLockedStatus => 'Opens with Atcha+';

  @override
  String todayLockedSemantics(String title) {
    return '$title. Needs Atcha+. Tap to see Atcha+.';
  }

  @override
  String get todayFreeNote =>
      'One is open for you today; all three with Atcha+.';

  @override
  String get exploreLockedTitle => 'Explore opens with Atcha+';

  @override
  String get exploreLockedBody =>
      'Games, quizzes, journeys and date ideas open for both of you with Atcha+. You can look around here.';

  @override
  String previewPaywallNote(String date) {
    return 'Your three-day welcome access ends $date. After that one of Today stays open; with Atcha+, everything does.';
  }

  @override
  String get previewTitle => 'Welcome access is on';

  @override
  String get personalizationTitle => 'For you';

  @override
  String get personalizationLead =>
      'A few optional preferences. Both partners shape suggestions, with room for other topics.';

  @override
  String get personalizationStage => 'Your relationship right now';

  @override
  String get personalizationOptional => 'Optional; change these anytime.';

  @override
  String get stageDiscovering => 'We just started';

  @override
  String get stageEstablished => 'Together for a long time';

  @override
  String get stageCommitted => 'Engaged / married';

  @override
  String get stageLongDistance => 'Long distance';

  @override
  String get personalizationTopics => 'Topics you are curious about';

  @override
  String get personalizationTopicsNote =>
      'Up to six topics. Your individual choices stay private.';

  @override
  String get personalizationSaved => 'Preferences saved.';

  @override
  String get memoryResurfacingTitle => 'On this day';

  @override
  String get memoryResurfacingLead =>
      'Memories from this calendar day in earlier years.';

  @override
  String get reportTitle => 'Report';

  @override
  String get reportLead =>
      'This report is not shown to your partner and no notification is sent to them. It is not an emergency line.';

  @override
  String get reportReason => 'Why are you reporting?';

  @override
  String get reportHarassment => 'Harassment';

  @override
  String get reportCoercion => 'Coercion or threats';

  @override
  String get reportSexual => 'Unwanted sexual content';

  @override
  String get reportSpam => 'Spam';

  @override
  String get reportOther => 'Other';

  @override
  String get reportDetail =>
      'Is there anything you would like to add? (Optional)';

  @override
  String get reportSubmit => 'Send report';

  @override
  String get reportSent =>
      'Your report was received. It will not be shown to your partner.';

  @override
  String get legalAcceptanceTitle => 'Before you begin';

  @override
  String get legalAcceptanceAdult => 'I am 18 or older.';

  @override
  String get legalAcceptanceTerms => 'I accept the Terms of Use.';

  @override
  String get legalAcceptancePrivacy =>
      'You can read the Privacy Policy. This confirmation is not marketing consent.';

  @override
  String get legalAcceptanceContinue => 'Confirm and continue';

  @override
  String get inboxTitle => 'Notifications';

  @override
  String get inboxLead =>
      'Your partner’s latest moves and what is waiting for you.';

  @override
  String get inboxEmptyTitle => 'You\'re all caught up.';

  @override
  String get inboxEmptyBody =>
      'When your partner writes, answers or nudges you, you will see it here.';

  @override
  String get inboxLoadError => 'Notifications could not be loaded.';

  @override
  String get inboxMore => 'Show older';

  @override
  String get inboxBell => 'Notifications';

  @override
  String inboxBellUnread(int count) {
    return 'Notifications, $count unread';
  }

  @override
  String get inboxUnavailable => 'This is gone; opening its section.';

  @override
  String inboxMessageOne(String name) {
    return '$name wrote to you';
  }

  @override
  String inboxMessageMany(String name, int count) {
    return '$name: $count new messages';
  }

  @override
  String inboxMemoryMessage(String name) {
    return '$name commented on a memory';
  }

  @override
  String inboxMemoryAdded(String name) {
    return '$name added a memory';
  }

  @override
  String inboxAnswered(String name) {
    return '$name answered today’s question';
  }

  @override
  String get inboxRevealed => 'Your answers opened together';

  @override
  String inboxReacted(String name) {
    return '$name reacted to your answer';
  }

  @override
  String inboxAsked(String name) {
    return '$name asked you a question';
  }

  @override
  String inboxGameStarted(String name) {
    return '$name started a game';
  }

  @override
  String inboxGameTurn(String name) {
    return '$name finished their turn · Your turn';
  }

  @override
  String get inboxGameResults => 'The game’s results are open';

  @override
  String inboxGuideStarted(String name) {
    return '$name started a journey';
  }

  @override
  String inboxGuideTurn(String name) {
    return '$name finished their journey steps · Your turn';
  }

  @override
  String get inboxGuideResults => 'Your journey answers are open';

  @override
  String inboxNudge(String name) {
    return '$name nudged you';
  }

  @override
  String inboxJoined(String name) {
    return '$name joined · It’s the two of you now';
  }

  @override
  String inboxPremium(String name) {
    return '$name turned on Atcha+ for you both';
  }

  @override
  String get inboxPlan => 'Your plan is coming up';

  @override
  String get inboxDate => 'An important day is coming up';

  @override
  String get inboxOther => 'Something new happened';

  @override
  String get strengthenTitle =>
      'How does this activity help strengthen your relationship?';

  @override
  String settingsTogetherDays(String name, int days) {
    return 'Together with $name for $days days.';
  }

  @override
  String get settingsSectionLegal => 'Legal';

  @override
  String get settingsNotifEnabled => 'Receive notifications';

  @override
  String get settingsNotifActivities => 'Activities';

  @override
  String get settingsNotifPlans => 'Plans and important days';

  @override
  String get settingsUnlinkPartner => 'Unlink from your partner';

  @override
  String get inboxWeeklyReport => 'Your weekly report is ready.';

  @override
  String memoryEditedBy(String name) {
    return 'edited by $name';
  }

  @override
  String get strengthenDone => 'Got it';

  @override
  String askHintWith(String nameWith) {
    return 'Write a question to answer together with $nameWith.';
  }

  @override
  String get askHintHearts => 'Write a statement; you each give it 1–5 hearts.';

  @override
  String get askHintRank =>
      'What should you rank? Write it, then add the items below.';

  @override
  String get askKindQuestion => 'Question';

  @override
  String get askKindHearts => 'How many hearts?';

  @override
  String get askKindRank => 'Rank it';

  @override
  String inboxDuelInvite(String name) {
    return '$name invited you to the Duel of the week';
  }

  @override
  String get todayExploreCta => 'More games are waiting in Explore';

  @override
  String get historyAnswerLabel => 'Answer';

  @override
  String get duelDuelWeek => 'Duel of the week';

  @override
  String get duelDuelWeek2 => 'DUEL OF THE WEEK';

  @override
  String duelOptions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count options',
      one: '1 option',
    );
    return '$_temp0';
  }

  @override
  String get duelAreBothHere => 'You are both here';

  @override
  String duelJoinedWaitingFor(String partner) {
    return 'You joined · waiting for $partner';
  }

  @override
  String duelJoinedWaitingFor2(String partner) {
    return '$partner joined · waiting for you';
  }

  @override
  String get duelWaitingForBoth => 'Waiting for you both';

  @override
  String get duelDuelStartsWhenAre =>
      'The duel starts when you are both here. Each round moves on when you both pick the same side.';

  @override
  String get duelAgree => 'You agree';

  @override
  String duelDifferPickAgainUntil(String value, String partner, String value2) {
    return 'You differ: you “$value”, $partner “$value2”. Pick again until you agree.';
  }

  @override
  String duelChoosing(String partner) {
    return '$partner is choosing…';
  }

  @override
  String duelPickedTurn(String partner) {
    return '$partner picked, your turn';
  }

  @override
  String get duelBothPick => 'Both of you pick';

  @override
  String get duelLeaderStays => 'The leader stays';

  @override
  String duelLeaderWins(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wins',
      one: '1 win',
    );
    return 'Leader · $_temp0';
  }

  @override
  String get duelLeader => 'Leader';

  @override
  String get duelOr => 'or';

  @override
  String get duelChallenger => 'Challenger';

  @override
  String get duelPick => 'Your pick';

  @override
  String get duelSharedChampion => 'Your shared champion';

  @override
  String get duelNewDuelArrivesOn => 'A new duel arrives on Monday.';

  @override
  String get duelNewTopicEveryWeek =>
      'A new topic every week: narrow it down together and find your shared favourite.';

  @override
  String duelNotificationSent(String partner, String partnerDative) {
    return 'Notification sent to $partner';
  }

  @override
  String duelInvite(String partner, String partnerAccusative) {
    return 'Invite $partner';
  }

  @override
  String get soloText => 'You';

  @override
  String get soloPartner => 'Your partner';

  @override
  String get soloNoQuestionsYet => 'No questions yet';

  @override
  String get soloNothingLeftForThis =>
      'Nothing left for this game on one phone. Try another one.';

  @override
  String get soloStart => 'Start';

  @override
  String get soloOnOnePhone => 'ON ONE PHONE';

  @override
  String get soloOneAnswersThenHands =>
      'One of you answers, then hands over the phone; when you have both finished, your answers open together.';

  @override
  String get soloFirstPlayer => 'First player';

  @override
  String get soloSecondPlayer => 'Second player';

  @override
  String soloIAmReady(String second) {
    return 'I\'m $second, ready';
  }

  @override
  String soloHandPhone(String second, String secondDative) {
    return 'Hand the phone to $second';
  }

  @override
  String soloSAnswersStayClosed(String first, String firstGenitive) {
    return '$first\'s answers stay closed until you have both finished.';
  }

  @override
  String get soloNext => 'Next';

  @override
  String get soloFinish => 'Finish';

  @override
  String soloSTurn(String player) {
    return '$player\'S TURN';
  }

  @override
  String get soloDone => 'Done';

  @override
  String get soloAnswers => 'YOUR ANSWERS';

  @override
  String get soloOncePartnerLinksFrom =>
      'Once your partner links from their own phone, daily questions, sealed answers and a shared History open. This round moves there too.';

  @override
  String get soloInvitePartner => 'Invite your partner';

  @override
  String get soloPlayOnOnePhone => 'You can also play on one phone';

  @override
  String get soloSideBySideTake =>
      'When you are side by side, answer in turn and open the answers together at the end.';

  @override
  String get checkinCloseness => 'Closeness';

  @override
  String get checkinSupport => 'Support';

  @override
  String get checkinTalking => 'Talking';

  @override
  String get checkinTimeTogether => 'Time together';

  @override
  String get checkinFun => 'Fun';

  @override
  String get checkinSaveMyHearts => 'Save my hearts';

  @override
  String get checkinOptionalFiveThemesFew =>
      'Optional: five themes, a few hearts each. Your partner sees yours once they fill theirs in.';

  @override
  String get checkinFillIn => 'Fill in';

  @override
  String get checkinNotThisMonth => 'Not this month';

  @override
  String get checkinBothDone => 'Both done.';

  @override
  String get checkinHeartsAreSavedThey =>
      'Your hearts are saved. They open side by side once your partner fills theirs in.';

  @override
  String get checkinChange => 'Change';

  @override
  String checkinLeftRightPartnerWorth(String topic) {
    return 'Left: you, right: your partner. Worth talking about: “$topic”.';
  }

  @override
  String get heartsTapHearts => 'Tap the hearts';

  @override
  String heartsHearts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hearts',
      one: '1 heart',
    );
    return '$_temp0';
  }

  @override
  String get heartsNoHearts => 'No hearts';

  @override
  String get heartsNone => 'None';

  @override
  String heartsText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hearts',
      one: '1 heart',
    );
    return '$_temp0';
  }

  @override
  String get heartsMostImportantAtTop => 'Most important at the top';

  @override
  String get heartsMoveUp => 'Move up';

  @override
  String get heartsMoveDown => 'Move down';

  @override
  String get heartsThisMyOrder => 'This is my order';

  @override
  String get resultAnswersSideBySide => 'Your answers, side by side.';

  @override
  String get resultAnswersAreReady => 'Your answers are ready.';

  @override
  String get resultFoundCommonGroundThis =>
      'You were on the same page all round.';

  @override
  String get resultDifferentPerspectivesCanOpen =>
      'Different perspectives can open a new conversation.';

  @override
  String get resultSomeAnswersMatchedOthers =>
      'Some answers matched; others offer something new to discover.';

  @override
  String get resultBothKnewIt => 'You both knew it';

  @override
  String get resultKnewIt => 'You knew it';

  @override
  String resultKnewIt2(String partnerName) {
    return '$partnerName knew it';
  }

  @override
  String get resultNeitherThisTime => 'Neither of you this time';

  @override
  String get resultAnswer => 'Answer';

  @override
  String get resultExactlySameOrder => 'Exactly the same order';

  @override
  String resultDifferMostOn(String apart) {
    return 'You differ most on “$apart”';
  }

  @override
  String resultHeartsApartWorthTalking(int gap) {
    String _temp0 = intl.Intl.pluralLogic(
      gap,
      locale: localeName,
      other: '$gap hearts apart',
      one: '1 heart apart',
    );
    return '$_temp0: worth talking about';
  }

  @override
  String get resultSameNumberHearts => 'Same number of hearts';

  @override
  String get resultClose => 'Close';

  @override
  String get personalSaved => 'Saved.';

  @override
  String get personalForTwoUs => 'For the two of us';

  @override
  String get personalNameForTwoOn =>
      'A name for the two of you on Us. You both see and can change it.';

  @override
  String get personalOurNickname => 'Our nickname';

  @override
  String get personalEGTwoUs => 'e.g. The two of us';

  @override
  String get personalSaveForTwoUs => 'Save for the two of us';

  @override
  String convoTyping(String name) {
    return '$name is typing';
  }

  @override
  String get threadWhatSaidEachOther => 'What you said to each other';

  @override
  String get weeklySharedAnswers => 'Shared answers';

  @override
  String get weeklyGames => 'Games';

  @override
  String get weeklyJourneys => 'Journeys';

  @override
  String get weeklyColorsOurAnswers => 'The colors of our answers';

  @override
  String weeklySameDifferentOpenAnswers(int same, int different, int openText) {
    return '$same same, $different different, $openText open answers';
  }

  @override
  String get weeklySame => 'Same';

  @override
  String get weeklyDifferent => 'Different';

  @override
  String get weeklyOpenAnswers => 'Open answers';

  @override
  String get weeklyCanTryAgain => 'You can try again.';

  @override
  String get weeklyCouldNotLoadWeek => 'Could not load your week.';

  @override
  String get weeklyOurWeek => 'Our week';

  @override
  String get weeklyTopics => 'Topics';

  @override
  String get weeklyDiscoveries => 'Discoveries';

  @override
  String get weeklyWeekTakesShapeHere =>
      'Your week takes shape here once you connect.';

  @override
  String get weeklyOurPastWeeks => 'Our past weeks';

  @override
  String get weeklyWhenWeekEndsThis =>
      'When the week ends, this little recap stays in your history.';

  @override
  String get weeklyTopicsFromThisWeek => 'Topics from this week';

  @override
  String get weeklyNoTopicAnsweredBy =>
      'No topic answered by you both this week yet.';

  @override
  String get weeklyQuestions => 'Your questions';

  @override
  String get weeklyRecentOpenEndedAnswers => 'Recent open-ended answers';

  @override
  String get weeklyOpenQuestionsBothAnswer =>
      'Open questions you both answer will appear here.';

  @override
  String get usOurCalendar => 'Our calendar';

  @override
  String get calendarOurCalendar => 'Our calendar';

  @override
  String get calendarCouldNotLoadCalendar => 'Could not load calendar';

  @override
  String get calendarPleaseTryAgain => 'Please try again.';

  @override
  String get calendarConnectWithPartnerSee =>
      'Connect with your partner to see your calendar.';

  @override
  String calendarDayStreak(int streak) {
    String _temp0 = intl.Intl.pluralLogic(
      streak,
      locale: localeName,
      other: '$streak days',
      one: '1 day',
    );
    return 'Your rhythm: $_temp0';
  }

  @override
  String get calendarPreviousMonth => 'Previous month';

  @override
  String get calendarNextMonth => 'Next month';

  @override
  String get calendarDailyQuestionsCompletedActivity =>
      'Daily questions completed   · Activity';

  @override
  String get calendarNoActivitiesOnThis => 'No activities on this day yet.';

  @override
  String get calendarLoadMore => 'Load more';

  @override
  String get calendarDailyQuestionsCompleted => ', daily questions completed';

  @override
  String get calendarAnsweredTogether => 'Answered together';

  @override
  String get calendarAddedMemory => 'Added a memory';

  @override
  String get calendarJourneyCompleted => 'Journey completed';

  @override
  String get calendarGameCompleted => 'Game completed';

  @override
  String get calendarRetry => 'Retry';

  @override
  String get calendarTodayDone => 'Today’s questions are done';

  @override
  String get calendarRhythmContinues => 'Your rhythm continues · today is next';

  @override
  String get calendarRhythmStart => 'Today can start a new rhythm';

  @override
  String get weeklyNoDistributionSaved =>
      'This past week has no saved distribution.';

  @override
  String get weeklyNoSharedAnswersYet => 'No shared answers yet.';

  @override
  String get weeklyTitleThisWeek => 'Our week';

  @override
  String get weeklyTitlePastWeek => 'Our week together';

  @override
  String historyAnswersAlikeDifferent(int structured, int same, int different) {
    String _temp0 = intl.Intl.pluralLogic(
      structured,
      locale: localeName,
      other: 'Of $structured answers',
      one: 'Of 1 answer',
    );
    return '$_temp0, $same alike and $different different.';
  }

  @override
  String historyOpenedAnswersTogether(int answered) {
    String _temp0 = intl.Intl.pluralLogic(
      answered,
      locale: localeName,
      other: 'You opened $answered answers together.',
      one: 'You opened 1 answer together.',
    );
    return '$_temp0';
  }

  @override
  String historyWhatLearned(String text) {
    return 'What you learned: $text';
  }

  @override
  String get historyQuestionDay => 'Question of the day';

  @override
  String historyOnePhoneAlike(int same, int different) {
    return 'One phone · $same alike, $different different';
  }

  @override
  String historyHowWas(String title) {
    return 'How was “$title”?';
  }

  @override
  String get historyAddMemory => 'Add a memory';

  @override
  String get historyNotNow => 'Not now';

  @override
  String historyLearnedAbout(String partnerName) {
    return 'You learned about $partnerName';
  }

  @override
  String get nudgeCouldNotSendRight => 'Could not send right now.';

  @override
  String get nudgeNudged => 'Nudged';

  @override
  String get nudgePartnerSActivityNotifications =>
      'Your partner’s activity notifications are off.';

  @override
  String get nudgeCanNudgeAgainTomorrow => 'You can nudge again tomorrow.';

  @override
  String get nudgeCanNudgeAgainLater => 'You can nudge again later.';

  @override
  String get nudgeNudge => 'Nudge';

  @override
  String get themesAll => 'All';

  @override
  String get themesQuestions => 'Questions';

  @override
  String get themesGames => 'Games';

  @override
  String get themesNoTopicsInThis => 'No topics in this filter.';

  @override
  String get gameStartOurQuiz => 'Start our quiz';

  @override
  String get discussConversations => 'Your conversations';

  @override
  String todayHLeft(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours hours left',
      one: '1 hour left',
    );
    return '$_temp0';
  }

  @override
  String get settingsTopicsPreferences => 'Topics & preferences';

  @override
  String get settingsSupport => 'Support';

  @override
  String get settingsThanks => 'Thanks';

  @override
  String get settingsSupportReveal =>
      'Your answers open to each other once you have both answered. Opening an activity does not count as answering it.';

  @override
  String get settingsSupportControls =>
      'Manage notification permission and reminder times in the notifications section of Settings. “Download my data” gives you a copy of what you have shared.';

  @override
  String get settingsThanksBody =>
      'Thank you to the couples who grow Atcha with us, and to the open-source contributors.';

  @override
  String get settingsOpenSystemSettings => 'Open settings';

  @override
  String get personalHomeScreenWidget => 'Home screen widget';

  @override
  String get personalThisWeek => 'This week';

  @override
  String get personalOurDays => 'Our days';

  @override
  String get memoryEditorNoPlans => 'You have no saved plans yet.';

  @override
  String get memoryEditorPlanPhotoFailed =>
      'The plan details came over, but the photo did not. Try again or pick a photo.';

  @override
  String get timeJustNow => 'Just now';

  @override
  String timeMinutesAgo(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes min ago',
      one: '1 min ago',
    );
    return '$_temp0';
  }

  @override
  String get timeYesterday => 'Yesterday';

  @override
  String timeHoursAgo(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String timeDaysAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String get todaySummaryAllDone => 'You did all three together today.';

  @override
  String todaySummaryWaitingFor(String name) {
    return 'You finished your part. Waiting for $name.';
  }

  @override
  String get todaySummaryPartnerFallback => 'your partner';

  @override
  String get todaySummaryQuestion => 'Today’s question is waiting for you.';

  @override
  String get todaySummaryQuiz => 'Today’s quiz is waiting for you.';

  @override
  String get todaySummaryGame => 'The game is waiting for you.';

  @override
  String get todaySummaryQuizAndGame =>
      'The quiz and the game are waiting for you.';

  @override
  String get todaySummaryQuestionAndQuiz =>
      'Today’s question and quiz are waiting for you.';

  @override
  String get todaySummaryQuestionAndGame =>
      'Today’s question and game are waiting for you.';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageSystem => 'System default';

  @override
  String get settingsLanguageSelected => 'Selected';

  @override
  String get localReminderBody => 'A little moment for today\'s questions?';

  @override
  String get widgetStateBoth => 'Both answered';

  @override
  String get widgetStateMine => 'You answered';

  @override
  String get widgetStatePartner => 'Your turn';

  @override
  String get widgetStateOpen => 'Waiting for you';

  @override
  String get widgetOpen => 'Open';

  @override
  String get widgetOpenSpace => 'Open your private space';

  @override
  String widgetWeekLine(
    String answers,
    String games,
    String same,
    String different,
  ) {
    return 'This week · answers: $answers · rounds: $games\nsame: $same · different: $different';
  }

  @override
  String widgetWeekShort(String answers) {
    return 'This week · answers: $answers';
  }

  @override
  String widgetDaysTogether(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days together',
      one: '1 day together',
    );
    return '$_temp0';
  }

  @override
  String widgetActionLine(String name, String action) {
    return '$name · $action';
  }

  @override
  String get widgetActionMessage => 'New message';

  @override
  String get widgetActionAnswered => 'Answered a question';

  @override
  String get widgetActionGame => 'Played a round';

  @override
  String get widgetActionJourney => 'Moved on in a journey';

  @override
  String get widgetActionMemory => 'Added a memory';

  @override
  String get widgetActionNudge => 'Nudged you';

  @override
  String get widgetActionReveal => 'Your answers are ready';

  @override
  String get widgetActionDefault => 'Your shared space is waiting';

  @override
  String get widgetJustNow => 'Just now';

  @override
  String widgetMinutesAgo(String n) {
    return '$n min ago';
  }

  @override
  String widgetHoursAgo(String n) {
    return '$n h ago';
  }

  @override
  String get widgetYesterday => 'Yesterday';

  @override
  String widgetDaysAgo(String n) {
    return '$n d ago';
  }

  @override
  String get rhythmTitle => 'Our rhythm';

  @override
  String rhythmDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You answered together on $count days this week',
      one: 'You answered together on 1 day this week',
    );
    return '$_temp0';
  }

  @override
  String get rhythmFresh => 'Your week is just beginning.';

  @override
  String rhythmDayMet(String day) {
    return '$day: answered together';
  }

  @override
  String rhythmDayQuiet(String day) {
    return '$day: quiet';
  }

  @override
  String get personalizationEffect =>
      'These choices gently shape the daily question, Today\'s quiz and game rounds, and the topic order in Explore. Both of your choices count equally, and some days stay the same for everyone. No AI, no tracking.';

  @override
  String personalizationTopicCount(int count) {
    return '$count/6 chosen';
  }

  @override
  String get albumsTitle => 'Albums';

  @override
  String get albumAll => 'All';

  @override
  String get albumFirstYear => 'Our first year';

  @override
  String albumYear(int year) {
    return 'Year $year together';
  }

  @override
  String get albumTrips => 'Trips';

  @override
  String get albumDates => 'Dates';

  @override
  String get albumHome => 'Home';

  @override
  String get albumMilestones => 'Milestones';

  @override
  String get albumEveryday => 'Everyday moments';

  @override
  String get albumOlderHint =>
      'Load older memories below to see them here too.';

  @override
  String rewindTitle(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: 'Your anniversary: $years years',
      one: 'Your anniversary: 1 year',
    );
    return '$_temp0';
  }

  @override
  String rewindBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'This year you kept $count memories. Rewind them together.',
      one: 'This year you kept 1 memory. Rewind it together.',
      zero: 'It\'s not too late to add this year\'s first memory.',
    );
    return '$_temp0';
  }

  @override
  String get rewindAction => 'Rewind the year';

  @override
  String get discussReply => 'Reply';

  @override
  String discussReplyingTo(String name) {
    return 'Replying to $name';
  }

  @override
  String get discussCancelReply => 'Cancel reply';

  @override
  String get discussQuotedPhoto => 'Photo';

  @override
  String discussQuoteSemantics(String name, String text) {
    return 'In reply to $name: $text';
  }

  @override
  String get discussReplyHint =>
      'Swipe a message right to reply, or press and hold for more.';

  @override
  String todayUnreadMessages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new messages',
      one: '1 new message',
    );
    return '$_temp0';
  }

  @override
  String get todayInviteStart =>
      'Three small things are waiting for you two today.';

  @override
  String get duelBothChose => 'You both chose this';

  @override
  String duelChampionRounds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Held its place for $count rounds',
      one: 'Held its place for 1 round',
    );
    return '$_temp0';
  }

  @override
  String get duelRunnersUp => 'Close behind';

  @override
  String get checkinTitle => 'How are we this month?';

  @override
  String get checkinSkipped =>
      'You skipped this month. You can still fill it in.';

  @override
  String get checkinFillAnyway => 'Fill in anyway';

  @override
  String checkinPartnerDoneYourTurn(String partner) {
    return '$partner filled it in. Yours opens them side by side.';
  }

  @override
  String get discussCopy => 'Copy';

  @override
  String get discussCopied => 'Copied';

  @override
  String get discussEdit => 'Edit';

  @override
  String get discussDelete => 'Delete';

  @override
  String get discussDeleteTitle => 'Delete this message?';

  @override
  String get discussDeleteBody =>
      'It\'s deleted for both of you. This can\'t be undone.';

  @override
  String get discussEditing => 'Editing your message';

  @override
  String get discussCancelEdit => 'Stop editing';

  @override
  String get discussEdited => 'edited';

  @override
  String get discussMessageActions => 'Message';

  @override
  String get weeklyAuctionName => 'Weekly Auction';

  @override
  String get weeklyEntryAuctionLine =>
      'This week: build a lineup on the same budget, then vote on which is better.';

  @override
  String get weeklyEmpty =>
      'This week\'s list isn\'t ready. Look again in a moment.';

  @override
  String get weeklyAnswerSealed => 'Your answer is sealed';

  @override
  String weeklyWaitingFor(String name) {
    return '$name hasn\'t answered yet. You\'ll see everything together once you both have.';
  }

  @override
  String weeklyPartnerAnswered(String name) {
    return '$name has answered. Your turn.';
  }

  @override
  String weeklyPoints(int points) {
    return '$points points';
  }

  @override
  String weeklyAuctionBudget(int left, int total) {
    return 'Points left: $left / $total';
  }

  @override
  String weeklyAuctionPicked(int n, int max) {
    return '$n / $max chosen';
  }

  @override
  String get weeklyAuctionConfirm => 'Lock in my lineup';

  @override
  String get weeklyAuctionOverBudget => 'Your picks go over the budget.';

  @override
  String weeklyRosterOf(String name) {
    return '$name\'s lineup';
  }

  @override
  String get weeklyAuctionVoteTitle => 'Which lineup is better?';

  @override
  String weeklyAuctionVoted(String name) {
    return 'You\'ve voted. The result shows once $name votes too.';
  }

  @override
  String weeklyAuctionWinner(String name) {
    return 'Winning lineup: <i>$name</i>';
  }

  @override
  String get weeklyAuctionSplit =>
      'The votes split. That debate is yours to settle.';

  @override
  String weeklySource(String name, String license) {
    return 'Source: $name · $license';
  }

  @override
  String get weeklyNextWeek => 'Next week brings the next game.';

  @override
  String get failureOverBudget => 'Your picks go over the budget.';

  @override
  String get capsuleEyebrow => 'For the two of you';

  @override
  String get capsuleTitle => 'Time capsule';

  @override
  String get capsuleLead =>
      'A letter to your future selves: up to 1,000 characters and one photo. Once sealed, nobody can read it, not even you. When the day comes you open it together and it becomes a memory.';

  @override
  String get capsuleWrite => 'Prepare a capsule';

  @override
  String get capsuleBodyLabel => 'To your future selves';

  @override
  String get capsuleBodyHint =>
      'What do you hope has happened by the time you read this?';

  @override
  String get capsulePhotoAdd => 'Add a photo (optional)';

  @override
  String get capsulePhotoRemove => 'Remove the photo';

  @override
  String get capsuleOpensLabel => 'When should it open?';

  @override
  String capsulePresetMonths(int n) {
    return 'In $n months';
  }

  @override
  String get capsulePresetYear => 'In 1 year';

  @override
  String get capsulePresetAnniversary => 'On our anniversary';

  @override
  String get capsulePresetPick => 'Pick a date';

  @override
  String get capsuleDatePickerTitle => 'Opening date';

  @override
  String capsuleOpensOn(String date) {
    return 'Opens $date';
  }

  @override
  String get capsuleSealButton => 'Seal it';

  @override
  String get capsuleSealConfirmTitle => 'Seal this capsule?';

  @override
  String capsuleSealConfirmBody(String date) {
    return 'Nobody can read it until $date, you included. Once sealed it can\'t be edited, only deleted.';
  }

  @override
  String get capsuleSealed => 'Sealed';

  @override
  String capsuleDaysLeft(int n) {
    return '$n days to go';
  }

  @override
  String get capsuleHasPhoto => 'has a photo';

  @override
  String capsulePartnerSealed(String name, String date) {
    return '$name sealed a capsule too. Opens $date';
  }

  @override
  String capsulePartnerReady(String name) {
    return '$name\'s capsule opens today.';
  }

  @override
  String get capsuleReadyTitle => 'Ready to open';

  @override
  String get capsuleReadyBody =>
      'The day has come for your capsule. Open it together.';

  @override
  String get capsuleOpenMine => 'Open my capsule';

  @override
  String capsuleOpenPartner(String name) {
    return 'Open $name\'s capsule';
  }

  @override
  String get capsuleDelete => 'Delete the capsule';

  @override
  String get capsuleDeleteConfirmTitle => 'Delete this capsule?';

  @override
  String get capsuleDeleteConfirmBody =>
      'What\'s inside is deleted for good. This can\'t be undone.';

  @override
  String get capsuleOpenedTitle => 'Opened capsules';

  @override
  String get capsuleOpenedMine => 'Your capsule';

  @override
  String capsuleOpenedPartner(String name) {
    return '$name\'s capsule';
  }

  @override
  String get capsuleOpenedDetail => 'In Memories';

  @override
  String get capsuleMemoryTitle => 'Time capsule';

  @override
  String get bizCapsuleTitle => 'Time capsule';

  @override
  String get bizCapsuleDetail => 'A letter to your future selves';

  @override
  String bizCapsuleSealedDetail(int n) {
    return 'Sealed · $n days to go';
  }

  @override
  String get bizCapsuleReadyDetail => 'Ready to open';

  @override
  String get inboxCapsule => 'Your time capsule opens today.';

  @override
  String get failureCapsuleExists => 'You already have a sealed capsule.';

  @override
  String get yearTitle => 'Our year';

  @override
  String get yearEyebrow => 'Your year in review';

  @override
  String yearHeading(int year) {
    return 'Our $year';
  }

  @override
  String get yearEmpty =>
      'Nothing from this year to show yet. It builds up as you answer and play.';

  @override
  String yearDaysTogether(int n) {
    return '$n days together';
  }

  @override
  String yearDaysThisYear(int n) {
    return '$n of them this year';
  }

  @override
  String get yearAnswersEyebrow => 'Answers';

  @override
  String get yearAnswersLine => 'answers between the two of you';

  @override
  String yearRounds(int n) {
    return '$n questions, quizzes and games opened';
  }

  @override
  String get yearGamesEyebrow => 'Games';

  @override
  String yearTopGame(int n) {
    return 'your most played, $n times';
  }

  @override
  String yearWeeklyGames(int n) {
    return '$n weekly games finished';
  }

  @override
  String get yearMemoriesEyebrow => 'Memories';

  @override
  String get yearMemoriesLine => 'memories kept';

  @override
  String yearPhotos(int n) {
    return 'with $n photos';
  }

  @override
  String get yearRhythmEyebrow => 'Your rhythm';

  @override
  String get yearStreakLine => 'days in a row, your longest streak';

  @override
  String yearActiveDays(int n) {
    return '$n different days';
  }

  @override
  String yearBusiestDay(String weekday) {
    return 'most often on ${weekday}s';
  }

  @override
  String yearBusiestMonth(String month) {
    return 'busiest month: $month';
  }

  @override
  String get yearShare => 'Share this card';

  @override
  String get yearShareText => 'Our year, with Atcha HS';

  @override
  String get yearSharePrivacy =>
      'The picture you share holds only this card\'s figures: no names, answers or photos.';

  @override
  String get yearToCapsule => 'Leave a capsule for next year';

  @override
  String get bizYearTitle => 'Our year';

  @override
  String bizYearDetail(int year) {
    return 'Your $year recap is ready';
  }

  @override
  String settingsVersion(String version) {
    return 'Atcha HS $version';
  }

  @override
  String get settingsIntimate => 'Closeness pack (18+)';

  @override
  String get settingsIntimateDetail =>
      'Gentle questions about desire and closeness. It appears only if you both turn it on; you never see the other\'s choice.';

  @override
  String get settingsIntimateWaiting =>
      'Your side is on. The pack appears once your partner turns it on too.';

  @override
  String get settingsIntimateMutual =>
      'You\'ve both turned it on. The pack shows in Explore and Today; switch it off and it goes at once.';

  @override
  String get premiumFreeToday =>
      'One of Today\'s experiences every day: a question, a quiz or a game';

  @override
  String get premiumFreeWeekly => 'The weekly game: duel, ranking and auction';

  @override
  String get premiumFreeTalk => 'Talk and all your conversations';

  @override
  String get premiumFreeMemories => 'Memories and photos, On this day';

  @override
  String get premiumFreeDays => 'Important days and your plans';

  @override
  String get premiumFreeUs => 'Our year and the Time capsule';

  @override
  String get premiumFreeYou =>
      'Personalization, safety, account settings and exporting your data';

  @override
  String get authReviewSignIn => 'Store review sign-in';

  @override
  String get authReviewTitle => 'Store review sign-in';

  @override
  String authReviewBody(String email) {
    return 'Only for the store reviewers\' two demo accounts. Enter the review passphrase for $email.';
  }

  @override
  String get authReviewPassphrase => 'Review passphrase';

  @override
  String get authReviewContinue => 'Sign in';

  @override
  String get todaySummaryBrowse => 'Here\'s today\'s lineup.';

  @override
  String presenceHere(Object name) {
    return '$name is here';
  }

  @override
  String get presenceOnThis => 'You’re both here right now';

  @override
  String get togetherOpen => 'Open together';

  @override
  String get togetherOpenHint =>
      'You’re both here: it opens on both screens at once.';

  @override
  String togetherOpenedBy(Object name) {
    return '$name opened it';
  }

  @override
  String get settingsPresenceTitle => 'Show when I’m here';

  @override
  String get settingsPresenceBody =>
      'While Atcha is open your partner sees you’re here; turn it off and you won’t see them either. No times or history are kept.';

  @override
  String get noteAdd => 'Add a note';

  @override
  String get noteEdit => 'Edit note';

  @override
  String get noteSheetTitle => 'A note on your answer';

  @override
  String get noteHint => 'Why this one? A moment it reminds you of?';

  @override
  String noteSealed(Object name) {
    return 'Your note stays sealed until $name answers too.';
  }

  @override
  String noteVisible(Object name) {
    return 'Answers are open: $name sees your note right away.';
  }

  @override
  String get noteRemove => 'Remove note';

  @override
  String noteSemantics(Object note) {
    return 'Note: $note';
  }

  @override
  String get noteAdded => 'Note added';

  @override
  String get talkTonight => 'Let’s talk tonight';

  @override
  String get talkTonightSaved => 'Saved for tonight';

  @override
  String get talkTonightTitle => 'Let’s talk tonight';

  @override
  String talkTonightByPartner(Object name) {
    return 'Saved by $name';
  }

  @override
  String get talkTonightByMe => 'Saved by you';

  @override
  String get talkDone => 'We talked';

  @override
  String get talkDoneState => 'You talked about it';

  @override
  String get talkLimit => 'You can save up to three topics.';

  @override
  String get failureNotRevealed => 'This opens once you both answer.';

  @override
  String get localTonightBody => 'You saved something to talk about tonight.';

  @override
  String get todayFocusReady => 'You both answered';

  @override
  String get todayFocusQuestionOpen => 'Your answers open together';

  @override
  String todayPartnerWaitingOnYou(Object name) {
    return '$name answered, your turn';
  }

  @override
  String todayRoundPartnerProgress(String name, int done, int total) {
    return '$name answered $done/$total';
  }

  @override
  String todayRoundYourProgress(int done, int total) {
    return 'You: $done/$total';
  }

  @override
  String get todayOpenConversation => 'Open the conversation';

  @override
  String get todayClosureTitle => 'Today\'s <i>conversation</i>';

  @override
  String get todayClosureBody =>
      'You finished all three. The best part is talking about your answers.';

  @override
  String get deepAnniversaryTitle => 'Your anniversary is close';

  @override
  String get deepAnniversaryBody =>
      'Write a time capsule to your future selves and open it together.';

  @override
  String get deepYearTitle => 'Our year';

  @override
  String get deepYearBody =>
      'What you answered and lived through together this year.';

  @override
  String get deepTimeTitle => 'Got some time together?';

  @override
  String get deepTimeBody => 'A longer game, a journey or a date plan.';

  @override
  String get exploreLead =>
      'For when today’s three are done, or you have time together.';

  @override
  String get exploreQuickTitle => 'Pick an activity';

  @override
  String get exploreQuickSubtitle => 'Five questions, a few minutes.';

  @override
  String exploreAllGames(int count) {
    return 'All games ($count)';
  }

  @override
  String get exploreFewerGames => 'Show fewer';

  @override
  String get exploreDeepTitle => 'When you have time together';

  @override
  String get exploreDeepSubtitle => 'For an evening or a weekend.';

  @override
  String get exploreCapsuleTitle => 'Time capsule';

  @override
  String get exploreCapsuleBody => 'A letter to your future selves.';

  @override
  String get exploreAskTitle => 'Ask your own question';

  @override
  String get exploreAskBody => 'Opens when you both answer.';

  @override
  String get konusTurnTitle => 'Your turn';

  @override
  String get konusTonightTitle => 'Tonight';

  @override
  String get konusAllTitle => 'All conversations';

  @override
  String get konusFilterUnread => 'Unread';

  @override
  String konusRowYou(Object text) {
    return 'You: $text';
  }

  @override
  String konusRowPartner(Object name, Object text) {
    return '$name: $text';
  }

  @override
  String konusRowPartnerNote(Object name) {
    return '$name added a note';
  }

  @override
  String get konusRowNoMessages => 'No messages yet';

  @override
  String get settingsReminderAuto => 'My usual time';

  @override
  String get settingsReminderAutoHint =>
      'Around when you usually answer, at most once a day.';

  @override
  String get konusStartersTitle => 'Start the conversation';

  @override
  String get konusStarterWhy => 'Why that one?';

  @override
  String get konusStarterDidntKnow => 'I didn’t know that.';

  @override
  String get konusStarterRemind => 'That reminds me of something…';

  @override
  String get bizHistoryTitle => 'History';

  @override
  String get bizHistoryDetail =>
      'Your memories, the answers you gave together and what you talked about.';

  @override
  String get todayClosureTomorrow =>
      'Tomorrow, a new question is waiting for you.';

  @override
  String get exploreHeroEyebrow => 'For tonight';

  @override
  String weeklyInsightAnswers(int answers) {
    String _temp0 = intl.Intl.pluralLogic(
      answers,
      locale: localeName,
      other: 'This week you answered $answers questions together.',
      one: 'This week you answered 1 question together.',
    );
    return '$_temp0';
  }

  @override
  String weeklyInsightSame(int same) {
    String _temp0 = intl.Intl.pluralLogic(
      same,
      locale: localeName,
      other: 'You were on the same page on $same of them.',
      one: 'You were on the same page on 1 of them.',
    );
    return '$_temp0';
  }

  @override
  String weeklyInsightPlay(int games) {
    String _temp0 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: 'This week you played $games games together.',
      one: 'This week you played 1 game together.',
    );
    return '$_temp0';
  }

  @override
  String get usCalendarDetail => 'Your rhythm, important days and plans';

  @override
  String get discussNewMessages => 'New messages';

  @override
  String get discussJumpLatest => 'Jump to the latest message';

  @override
  String get profilePickCharacter => 'Or pick a character';

  @override
  String profileUseCharacter(String name) {
    return 'Use the $name character';
  }

  @override
  String get reactionGroupSpicy => 'Spicy';

  @override
  String get reactionMore => 'All emoji';

  @override
  String get bondStageCuriosity => 'Curiosity';

  @override
  String get bondStageCloseness => 'Familiarity';

  @override
  String get bondStageTrust => 'Understanding';

  @override
  String get bondStageSecureBase => 'Trust';

  @override
  String get bondStageDeepBond => 'Depth';

  @override
  String bondStageLine(String stage) {
    return '$stage stage';
  }

  @override
  String bondNextLine(int n, String stage) {
    return '$n more questions to reach $stage';
  }

  @override
  String get bondDeepest => 'You are at the deepest stage here';

  @override
  String get bondHeroEyebrow => 'Your next step';

  @override
  String get bondPlayNow => 'Play now';

  @override
  String get bondAnother => 'Another topic';

  @override
  String bondPlaying(String game, int n) {
    return '$game · $n questions';
  }

  @override
  String get bondKeepGoing => 'If you would like to go on';

  @override
  String bondNextTopic(String topic) {
    return 'Next up: $topic';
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
    return 'In progress. Questions answered: $done of $total';
  }

  @override
  String get guideHowIntro =>
      'A journey looks at one topic in a few steps together, not in a single question.';

  @override
  String get bondWhy => 'Why this?';

  @override
  String get bondWhyTitle => 'Why did we suggest this topic?';

  @override
  String get bondWhyLead =>
      'Not a grade or a score; we only look at what you have done together in Atcha.';

  @override
  String bondWhyKinTitle(String topic) {
    return 'You just looked at $topic';
  }

  @override
  String get bondWhyKinDetail => 'This topic sits close to it.';

  @override
  String get bondWhyNearTitle => 'You are close to the next stage';

  @override
  String get bondWhyStartedTitle => 'You had started this topic';

  @override
  String bondWhyStartedDetail(String stage) {
    return 'You are at the $stage stage.';
  }

  @override
  String get bondWhyFreshTitle => 'You have not looked at this topic yet';

  @override
  String get bondWhyFreshDetail => 'Starting something new can feel good too.';

  @override
  String get bondWhyDeepestTitle => 'You are at the deepest stage here';

  @override
  String get bondWhyDeepestDetail => 'You are welcome to come back to it.';

  @override
  String get bondWhyVarietyTitle => 'The suggestion changes through the day';

  @override
  String get bondWhyVarietyDetail =>
      'If it does not feel right, you can move to another topic.';

  @override
  String get bondWhyClose => 'Got it';

  @override
  String get themesQuizzes => 'Quizzes';

  @override
  String get bondStarsNote =>
      'The stars show how far you have come together in this topic; they are not a grade.';

  @override
  String get weeklyRankingName => 'Weekly Ranking Game';

  @override
  String get weeklyEntryRankingLine =>
      'This week: would you like to put a list in the right order? Then you see the result together.';

  @override
  String get weeklyRankingHint =>
      'You can drag or use the arrows. The one you think comes first goes on top.';

  @override
  String weeklyRankingExact(int count) {
    return '$count in exactly the right place';
  }

  @override
  String get weeklyRankingTruth => 'The real order';

  @override
  String roundsAbout(String partnerName) {
    return 'About $partnerName';
  }

  @override
  String todayRoundSize(int count) {
    return '$count questions';
  }

  @override
  String get todayAnswerKept => 'Your answer is kept';

  @override
  String get talkSheetTitle => 'Shall we talk?';

  @override
  String talkSheetLead(String name) {
    return 'You can write a topic or pick a time. $name will see it too.';
  }

  @override
  String get talkFieldTopic => 'Topic';

  @override
  String get talkFieldTime => 'Time';

  @override
  String get talkTopicHint => 'e.g. Let\'s talk about the weekend';

  @override
  String get talkWhenTonight => 'Tonight';

  @override
  String get talkWhenTomorrow => 'Tomorrow';

  @override
  String get talkWhenPick => 'Pick a time';

  @override
  String get talkSave => 'Save';

  @override
  String get talkAddSemantics => 'Add something to talk about';

  @override
  String get talkLaterChip => 'Talk about it later?';

  @override
  String get talkLaterSaved => 'Kept for later';

  @override
  String get talkCardTonight => 'Tonight';

  @override
  String get talkCardToday => 'Today';

  @override
  String get talkCardTomorrow => 'Tomorrow';

  @override
  String get talkCardWanted => 'You wanted to talk about';

  @override
  String get talkCardBackTo => 'You wanted to come back to';

  @override
  String talkAtQuestion(String at) {
    return 'Shall we talk $at?';
  }

  @override
  String get talkRemove => 'Remove';

  @override
  String get talkSaveFailed => 'Could not save. Try again?';

  @override
  String inboxTalkTopic(String name) {
    return '$name left something they\'d like to talk about';
  }

  @override
  String get convoGuideLater =>
      'You can talk here once you finish all the steps.';

  @override
  String get bondInvite =>
      'Would you like to get to know each other a little better here?';

  @override
  String get monthlyTitle => 'This Month, Us';

  @override
  String get monthlyEntryEyebrow => 'This Month, Us';

  @override
  String get monthlyEntryInviteBody =>
      'Eight short steps; first apart, then together. You can skip a step if you like.';

  @override
  String get monthlyEntryStart => 'Let\'s begin';

  @override
  String get monthlyEntryResumeTitle =>
      'You can <i>continue</i> where you left off';

  @override
  String get monthlyEntryResumeBody =>
      'Your answers are saved; there is no rush.';

  @override
  String get monthlyEntryResume => 'Continue';

  @override
  String get monthlyEntryWaitingTitle =>
      'Your answers are in a <i>sealed envelope</i>';

  @override
  String monthlyEntryWaitingBody(String partner) {
    return 'You open them together when $partner has finished.';
  }

  @override
  String get monthlyEntryOpenedTitle => 'The answers are <i>open</i>';

  @override
  String get monthlyEntryOpenedBody =>
      'You saw the same month from two vantage points.';

  @override
  String get monthlyEntryOpened => 'Take a look';

  @override
  String get monthlyEntryTalkTitle => 'Would you like to <i>talk</i> together?';

  @override
  String get monthlyEntryTalkBody =>
      'You can continue here whenever you are ready.';

  @override
  String monthlyEntryQuiet(String monthTo) {
    return 'There is still a little time to look back on the month';
  }

  @override
  String get monthlyEntryNotNow => 'Not this month';

  @override
  String monthlyIntroTitle(String month) {
    return 'How was <i>$month?</i>';
  }

  @override
  String get monthlyIntroBody =>
      'You answer each question on your own first. At the end you open them together.';

  @override
  String monthlyIntroOpenUntil(String dateTo) {
    return 'Open until the end of the grace days.';
  }

  @override
  String get monthlyIntroStart => 'Let\'s begin';

  @override
  String get monthlyIntroLater => 'I\'ll continue later';

  @override
  String get monthlyIntroWhy => 'Why this?';

  @override
  String get monthlyWhyTitle => 'Why do we ask this?';

  @override
  String get monthlyWhyHonest =>
      'An idea grounded in research; not a clinical scale or therapy.';

  @override
  String get monthlyWhyIntro =>
      'This Month, Us is for remembering the month together, listening to each other and finding one small thing for next month. It gives no score and compares no one; only your own words remain.';

  @override
  String get monthlyWhyClose => 'Got it';

  @override
  String get monthlyChapterAnswers => 'Answers';

  @override
  String get monthlyChapterEnvelope => 'Envelope';

  @override
  String get monthlyChapterOpening => 'Opening';

  @override
  String get monthlyChapterTalk => 'Talk';

  @override
  String get monthlyChapterSeal => 'Seal';

  @override
  String monthlyPathStep(int n, int total, String chapter) {
    return '$chapter · $n / $total';
  }

  @override
  String monthlyPathSemantics(String chapter) {
    return 'This Month, Us path: $chapter';
  }

  @override
  String get monthlyHeartHint =>
      'There is no right or wrong, only how it felt this month.';

  @override
  String get monthlyWordHint => 'One word';

  @override
  String get monthlyTextHint => 'A few words are enough';

  @override
  String get monthlyStarLabel => 'I\'d like to talk about this';

  @override
  String get monthlyPrivateLabel => 'Keep this to myself';

  @override
  String get monthlyPrivateHint => 'It will not appear when the answers open.';

  @override
  String get monthlySkip => 'Skip this question';

  @override
  String get monthlyNext => 'Continue';

  @override
  String get monthlySend => 'Send';

  @override
  String get monthlyStartersLabel =>
      'If you like, you can start with one of these:';

  @override
  String get monthlyStarter1 => 'Made me tea';

  @override
  String get monthlyStarter2 => 'Made me laugh';

  @override
  String get monthlyStarter3 => 'Listened to me';

  @override
  String get monthlyStarter4 => 'Noticed something';

  @override
  String get monthlyWaitTitle => 'Your answers are in a <i>sealed envelope</i>';

  @override
  String monthlyWaitBody(String partner) {
    return 'You open them together when $partner has finished. There is no rush.';
  }

  @override
  String monthlyWaitPartner(String partner) {
    return '$partner is answering';
  }

  @override
  String monthlyWaitSteps(int done, int total) {
    return '$done / $total steps';
  }

  @override
  String get monthlyWaitLater => 'I\'ll look later';

  @override
  String get monthlyRevealTitle => 'The answers are open';

  @override
  String get monthlyGroupWord => 'One word';

  @override
  String get monthlyGroupAppreciation => 'Appreciation';

  @override
  String get monthlyGroupMoment => 'The best moment';

  @override
  String get monthlyGroupPositions => 'Two vantage points';

  @override
  String get monthlyGroupStress => 'What wore you out';

  @override
  String get monthlyGroupOther => 'Other sides of the month';

  @override
  String get monthlyVantageNear => 'You stand close here.';

  @override
  String get monthlyVantageApart => 'You stand in different places here.';

  @override
  String get monthlyVantageHint => 'You could ask: “How was it on your side?”';

  @override
  String get monthlySameChoice => 'You both chose the same.';

  @override
  String monthlyStarredBy(String name) {
    return '$name would like to talk about this';
  }

  @override
  String get monthlyRevealNext => 'Choose a topic';

  @override
  String get monthlyRevealEmpty =>
      'No answers opened side by side this month. You can still talk about something together if you like.';

  @override
  String get monthlyYou => 'You';

  @override
  String get monthlyTopicEyebrow => 'Together';

  @override
  String get monthlyTopicTitle =>
      'Would you like to <i>talk</i> about this month?';

  @override
  String get monthlyTopicLead =>
      'A few suggestions from your answers; you don\'t have to pick any.';

  @override
  String get monthlyReasonStarred => 'Something you marked';

  @override
  String get monthlyReasonApart => 'You stand in different places here';

  @override
  String get monthlyReasonTogether => 'You stand close here';

  @override
  String get monthlyReasonMonth => 'From this month\'s answers';

  @override
  String get monthlyTopicConfirm => 'Let\'s talk about this';

  @override
  String get monthlyTopicNone => 'Not this month';

  @override
  String get monthlyTopicEmpty =>
      'There is no topic to suggest this month. You can still sit down and chat if you like.';

  @override
  String get monthlyTopicContinue => 'Continue';

  @override
  String get monthlyPauseEyebrow => 'Time together';

  @override
  String get monthlyPauseTitle => 'Would you like to <i>sit down</i> and talk?';

  @override
  String get monthlyPauseLead =>
      'You do not have to solve anything. Just hear each other.';

  @override
  String monthlyPauseTopic(String topic) {
    return 'Topic: $topic';
  }

  @override
  String get monthlyPauseNoTopic =>
      'You didn\'t choose a topic. You can chat freely if you like.';

  @override
  String get monthlyPauseStarters => 'You could start here';

  @override
  String get monthlyPauseDone => 'We talked';

  @override
  String get monthlyPauseLater => 'Later';

  @override
  String get monthlyAfterTitle => 'After you <i>talked</i>';

  @override
  String get monthlyAfterLead =>
      'If you like, you can leave a small wish and a small intention. Either can stay empty.';

  @override
  String get monthlyAfterWish => 'A small wish';

  @override
  String get monthlyAfterWishHint => 'If … happens, we will …';

  @override
  String get monthlyAfterOffer => 'A small intention';

  @override
  String get monthlyAfterOfferHint =>
      'A small thing I\'d like to do for them next month';

  @override
  String get monthlyAfterShare => 'Add to the postcard';

  @override
  String get monthlyAfterShareHint => 'If you turn it off, it stays with you.';

  @override
  String get monthlyAfterContinue => 'On to the postcard';

  @override
  String get monthlyCardEyebrow => 'This month\'s postcard';

  @override
  String monthlyCardTitle(String month) {
    return '$month passed <i>with you</i>';
  }

  @override
  String monthlyCardMonth(String month) {
    return 'Postcard of the month';
  }

  @override
  String get monthlyCardKeep => 'Keep it';

  @override
  String get monthlyCardShare => 'Share';

  @override
  String get monthlyCardPrivate =>
      'Your words and a scene of the month. Kept where only the two of you can see it.';

  @override
  String get monthlyCardShareNote =>
      'If you share it, only the words on the postcard go.';

  @override
  String get monthlyCardPromise => 'Promise';

  @override
  String monthlyCardTopic(String topic) {
    return 'You talked about: $topic';
  }

  @override
  String monthlyCardShareText(String month) {
    return 'Our postcard of the month';
  }

  @override
  String get monthlySealNone => 'It is sealed once you have talked.';

  @override
  String get monthlySealHalf =>
      'Your half of the seal is ready. The seal is completed when you have both said you talked.';

  @override
  String get monthlySealFull => 'Sealed.';

  @override
  String monthlySealSemantics(String state) {
    return 'Seal: $state';
  }

  @override
  String get monthlySealStateNone => 'empty';

  @override
  String get monthlySealStateHalf => 'half';

  @override
  String get monthlySealStateFull => 'full';

  @override
  String get monthlySumWords => 'This is how you saw the month';

  @override
  String get monthlySumApart => 'You may have stood in different places here';

  @override
  String get monthlySumMoment => 'Your favourite moment together';

  @override
  String get monthlySumContinue => 'What you\'d like to keep going';

  @override
  String get monthlySumReturn => 'What you\'d like to come back to';

  @override
  String get monthlyBizEyebrow => 'This month';

  @override
  String monthlyBizSealedTitle(String month) {
    return 'Your $month postcard is <i>ready</i>';
  }

  @override
  String get monthlyBizSealedBody => 'One more month you looked at together.';

  @override
  String monthlyBizHalfTitle(String month) {
    return 'Your $month postcard is <i>ready</i>';
  }

  @override
  String get monthlyBizHalfBody =>
      'The seal is completed when you have both talked.';

  @override
  String monthlyBizOpenTitle(String month) {
    return 'Your $month postcard is <i>open</i>';
  }

  @override
  String get monthlyBizOpenBody => 'It is sealed once you have talked.';

  @override
  String get monthlyBizDeck => 'Our postcards';

  @override
  String get monthlyBizDeckAll => 'All';

  @override
  String get monthlyBizMementosTitle => 'Our keepsakes';

  @override
  String get monthlyBizMementosDetail =>
      'Postcards, journeys you finished and special days.';

  @override
  String get monthlyMementosTitle => 'Our keepsakes';

  @override
  String get monthlyMementosLead =>
      'The postcards, journeys and special days you collected together.';

  @override
  String get monthlyMementosEmptyTitle => 'Your keepsakes will gather here';

  @override
  String get monthlyMementosEmptyBody =>
      'When you look back on a month together or finish a journey, it is kept here.';

  @override
  String get monthlyMementoJourney => 'You finished a journey';

  @override
  String get monthlyMementoJourneyBody => 'You finished it together.';

  @override
  String get monthlyMementoSealHalf => 'Half of the seal is ready';

  @override
  String get monthlyMementoSealOpen => 'Sealed once you have talked';

  @override
  String get monthlyErrorTitle => 'This Month, Us could not open';

  @override
  String get monthlyNeedPartnerTitle => 'This Month, Us is for the two of you';

  @override
  String get monthlyNeedPartnerBody =>
      'When your partner has connected, you can look back on the month together.';

  @override
  String get monthlyClosedNote =>
      'This Month, Us opens in the last days of every month.';

  @override
  String get monthlyClosedAction => 'OK';

  @override
  String get monthlySavedToast => 'The postcard is kept in Us';

  @override
  String get talkMoreSemantics => 'Options';

  @override
  String get monthlyWaitPrivate =>
      'Your answers open only once you have both finished';

  @override
  String get weeklyQuietWeek =>
      'The first shared moment of this week will show here.';

  @override
  String get monthlyBizIdleTitle =>
      'In the last days of every month you can <i>look back</i> together';

  @override
  String get monthlyBizIdleBody =>
      'A postcard comes out of your answers and your two words.';

  @override
  String get memoriesSubtitle => 'What you have gathered together.';

  @override
  String get memoriesPromptEyebrow => 'Add a moment';

  @override
  String get memoriesEmptyHeadline =>
      'Would you like to <i>keep</i> your first memory together?';

  @override
  String get konusLead => 'On top of your answers, at your own pace.';

  @override
  String get konusEmptyTitle => 'You haven\'t talked yet';

  @override
  String get konusEmptyBody =>
      'When you open an answer, there will be a place here to talk about it.';

  @override
  String get konusEmptyAction => 'Go to today\'s question';

  @override
  String konusPickedByPartner(String name) {
    return '$name picked this time';
  }

  @override
  String get konusPickedByMe => 'You picked this time';

  @override
  String get konusThreadMore => 'Options';

  @override
  String get konusThreadBack => 'Back';

  @override
  String get konusSendSemantics => 'Send';

  @override
  String get konusSavedLink => 'Your saved answers';

  @override
  String get konusFilterEmpty => 'No conversations of this kind yet.';

  @override
  String get welcomeAtTitle1 => 'A calm place,\n<i>for the two of you</i>';

  @override
  String get welcomeAtBody1 =>
      'One small question a day. Your answers open once you have both finished.';

  @override
  String get welcomeAtTitle2 => 'First, <i>your own</i>\nanswer';

  @override
  String get welcomeAtBody2 =>
      'While you write, your partner cannot see it. Your answer stays sealed.';

  @override
  String get welcomeAtTitle3 => 'Then it opens\n<i>together</i>';

  @override
  String get welcomeAtBody3 =>
      'Once you have both written, the answers open at the same time. Laughing, being surprised and talking is up to you.';

  @override
  String get welcomeAtTitle4 => 'Your story\n<i>adds up</i>';

  @override
  String get welcomeAtBody4 =>
      'Answers, memories and special days gather in one place that belongs to the two of you.';

  @override
  String get welcomeAtStart => 'Let\'s begin';

  @override
  String get welcomeAtHaveAccount => 'I already have an account';

  @override
  String get authCodeEyebrow => 'Your sign-in code';

  @override
  String get onboardingNameLabel => 'Your name';

  @override
  String get onboardingInviteBody =>
      'Share a link; once your partner joins, the questions begin. You can also start on your own while you wait.';

  @override
  String get connectEnterTitle => 'Enter your <i>invite code</i>';

  @override
  String get connectLinkEyebrow => 'Your invite link';

  @override
  String get connectCopyLink => 'Copy the link';

  @override
  String connectValidUntilShort(String date) {
    return 'Until $date';
  }

  @override
  String get connectSkipAlone => 'Let me look around on my own first';

  @override
  String get connectHaveCode => 'I have an invite code';

  @override
  String get connectShowInvite => 'I will invite my partner instead';

  @override
  String get connectInviterEyebrow => 'Invited by';

  @override
  String get exploreSearchLabel => 'Search';

  @override
  String get exploreSearchHint => 'A topic, game, journey or date idea';

  @override
  String get exploreSearchEmpty => 'Nothing matches that.';

  @override
  String get exploreSearchTopics => 'Topics';

  @override
  String get exploreSearchGames => 'Games';

  @override
  String get exploreSearchJourneys => 'Journeys';

  @override
  String get exploreSearchIdeas => 'Date ideas';

  @override
  String get exploreTimeQuestion =>
      'How much time do you have for each other today?';

  @override
  String get exploreTimeEvening => 'An evening';

  @override
  String exploreTimeSemantics(String label) {
    return 'Time today: $label';
  }

  @override
  String get exploreQuickMeta => 'Five questions, a few minutes';

  @override
  String get exploreQuickMore => 'All games';

  @override
  String get exploreTogetherTitle => 'Together';

  @override
  String get exploreTogetherLead => 'No rush, whenever you feel like it.';

  @override
  String exploreIdeaHours(String hours) {
    return '$hours h';
  }

  @override
  String exploreIdeaMinutes(int count) {
    return '$count min';
  }

  @override
  String bondRemaining(int n) {
    return '$n questions left to know each other in this topic.';
  }

  @override
  String get bondLess => 'Show less of this';

  @override
  String get bondWhySheetTitle => 'We suggested this <i>for you</i>';

  @override
  String get bondWhyTimeTitle => 'It fits the time you have';

  @override
  String bondWhyTimeDetail(int n) {
    return 'This round takes about $n minutes.';
  }

  @override
  String get bondStarsCaption =>
      'Shows how far you have come together; it is not a grade.';

  @override
  String bondStagesSemantics(String stages) {
    return 'Stages: $stages';
  }

  @override
  String get themeEyebrow => 'Topic';

  @override
  String get themeMoreLabel => 'More';

  @override
  String get themesFilterTitle => 'What would you like to see?';

  @override
  String get themesFilterLabel => 'Filter';

  @override
  String resultHeadlineSome(String total, String same) {
    return 'Same place on <i>$same</i> of $total';
  }

  @override
  String resultHeadlineAll(String total) {
    return 'Same place on <i>all</i> of them;\nare the reasons the same too?';
  }

  @override
  String get resultHeadlineNone =>
      'This round you were in <i>different places</i>';

  @override
  String get resultHeadlineOneSame =>
      'On this question you were in <i>the same place</i>';

  @override
  String get resultHeadlineOneDiff =>
      'On this question you were in <i>different places</i>';

  @override
  String get resultHeadlineWaiting => 'Your answers are <i>ready</i>';

  @override
  String get resultHeadlineOpen => 'Your answers, <i>side by side</i>';

  @override
  String get resultLead =>
      'This is not a match score. Different answers are the shortest way to know each other.';

  @override
  String get resultLater => 'Later';

  @override
  String get resultMarkSame => 'Same place';

  @override
  String get resultMarkDifferent => 'Different places';

  @override
  String resultNoteFrom(String name, String note) {
    return '$name: $note';
  }

  @override
  String get answerHint =>
      'A few sentences are enough; a single word is fine too.';

  @override
  String get answerLater => 'I\'ll finish later';

  @override
  String get answerMoreWhy => 'Why is this question here?';

  @override
  String get answerSealedTitle => 'Your answer is <i>in a sealed envelope</i>';

  @override
  String answerSealedBody(String name) {
    return 'When $name answers, you open it together. No rush.';
  }

  @override
  String get answerSealedPanelTitle => 'Your answer is sealed';

  @override
  String get answerSealedPanelBody => 'Only the two of you can open it';

  @override
  String get answerReadyTitle => 'Both envelopes are <i>ready</i>';

  @override
  String get revealStarterWhy => 'Why did you choose this?';

  @override
  String get revealStarterRemind => 'It reminded me of something';

  @override
  String get revealReactHeart => 'Leave a heart';

  @override
  String get revealReactHand => 'Hands up';

  @override
  String get revealReactBulb => 'It stayed with me';

  @override
  String get revealReactTalk => 'Let\'s talk';

  @override
  String get revealReactMore => 'Another reaction';

  @override
  String revealReactPartner(String name) {
    return '$name left this reaction';
  }

  @override
  String get monthlyEntryMinutes => 'About 6 minutes';

  @override
  String get monthlyTodayTitleReady => 'Bu Ay Biz is ready';

  @override
  String get monthlyTodayTitle => 'Bu Ay Biz';

  @override
  String get monthlyTodayMetaReady => '6 min · apart first';

  @override
  String get monthlyTodayMetaContinue => 'Where you left off';

  @override
  String get monthlyTodayMetaOpened => 'You can look together';

  @override
  String get monthlyTodayMetaTalk => 'The talk is waiting for you';

  @override
  String get monthlyEyebrowWord => 'One word';

  @override
  String monthlyWordTitle(String month) {
    return 'Describe $month in <i>one word</i>?';
  }

  @override
  String get monthlyWordNote =>
      'Later it is written on your postcard together.';

  @override
  String get monthlyScaleNone => 'Your answer';

  @override
  String get monthlySealedNote =>
      'This answer opens only when you have both finished.';

  @override
  String get monthlyWhyShort => 'Why do we ask this?';

  @override
  String get monthlyRevealStar =>
      'You saw the same month from two <i>sides</i>';

  @override
  String get monthlyRevealSame => 'You both chose the same <i>word</i>';

  @override
  String get monthlyPrevCards => 'Earlier postcards';

  @override
  String get monthlyDeckLead =>
      'One scene and two words for every month. Scroll up to go back to older ones.';

  @override
  String get monthlyDeckEmpty =>
      'Your postcards will stack up here. You get the first one after you look back on a month together.';

  @override
  String get yearBookTitle => 'Our <i>year</i>';

  @override
  String get yearBookLead =>
      'At the end of the year your postcards are gathered in a small book.';

  @override
  String yearBookCount(int n) {
    return '$n postcards';
  }

  @override
  String get yearBookOpen => 'Completed in December';

  @override
  String get yearBookClosed => 'The year is complete';

  @override
  String get yearBookPreview => 'Preview';

  @override
  String get yearBookEmpty =>
      'Your postcards will be gathered here. You get the first one after you look back on a month together.';

  @override
  String get yearBookFigures => 'The year in figures';

  @override
  String get yearBookPreviewEyebrow => 'Book preview';

  @override
  String yearBookPage(int n, int total) {
    return 'Page $n of $total';
  }

  @override
  String get yearBookPreviewNote =>
      'It stays in the app, where only the two of you can see it.';

  @override
  String get yearBookCover => 'Cover';

  @override
  String get jestEyebrow => 'A small gesture';

  @override
  String get jestTitle => 'Something <i>small</i> today?';

  @override
  String get jestPaperEyebrow => 'If you like';

  @override
  String jestFromWish(String name) {
    return '$name wrote this on your postcard.';
  }

  @override
  String jestFromOffer(String name) {
    return '$name wanted to do this for you.';
  }

  @override
  String get jestDone => 'Done';

  @override
  String get jestOther => 'Another idea';

  @override
  String get jestNotToday => 'Not today';

  @override
  String get jestDoneTitle => 'That is <i>enough</i> for today';

  @override
  String get jestDoneBody => 'Only you know about this.';

  @override
  String get jestEmptyTitle => 'There is no <i>request</i> for today';

  @override
  String get jestEmptyBody =>
      'When you look back on a month together, the small requests you write appear here.';

  @override
  String get jestTodayTitle => 'A small gesture';

  @override
  String get jestTodayMeta => 'If you like · a minute';

  @override
  String get jestClose => 'OK';

  @override
  String calBoardStreak(int streak) {
    return 'Your rhythm: <i>$streak</i> days';
  }

  @override
  String get paywallBoardTitle => 'Together, <i>so much more</i>.';

  @override
  String get paywallBoardActiveTitle => 'Atcha+ is <i>on</i>.';

  @override
  String get capsuleBoardTitle => 'Time <i>capsule</i>';

  @override
  String get monthlyTalkStarter1 =>
      'Which moment of this month stays with you most?';

  @override
  String get monthlyTalkStarter2 =>
      'What small thing would help us make more time for each other?';

  @override
  String get monthlyTalkStarter3 => 'When did I feel closest to you?';

  @override
  String get monthlyWhySheetTitle => 'Why do we <i>ask</i> this?';

  @override
  String bizCoupleNames(String me, String partner) {
    return '$me <i>&</i> $partner';
  }

  @override
  String todayGreetingName(String greeting, String name) {
    return '$greeting, <i>$name</i>';
  }

  @override
  String get todayHeadWaiting => 'Your answer is <i>in a sealed envelope</i>';

  @override
  String todayHeadWaitingBody(String name) {
    return 'When $name answers too, you open it together. No rush.';
  }

  @override
  String todayHeadPartner(String name) {
    return '<i>$name</i> has answered';
  }

  @override
  String get todayHeadPartnerBody => 'Your turn, whenever you like.';

  @override
  String get todayHeadReady => 'You both <i>answered</i>';

  @override
  String get todayHeadReadyBody => 'Ready to open together. No rush.';

  @override
  String get todayInviteCaption => 'Your answers open once you both finish';

  @override
  String get todayNext => 'The rest of today';

  @override
  String get todayDoneList => 'Done today';

  @override
  String get todaySealedTitle => 'Your answer is sealed';

  @override
  String get todaySealedBody => 'Only the two of you can open it';

  @override
  String get todayStartersEyebrow => 'A place to start talking';

  @override
  String get todayStarterRemind => 'This reminded me of something';

  @override
  String get settingsGroupForYou => 'For you';

  @override
  String get settingsGroupData => 'Your data';

  @override
  String get settingsGroupHelp => 'Help';

  @override
  String get settingsGroupPrefs => 'Your preferences';

  @override
  String get settingsHelpRow => 'Support and feedback';

  @override
  String get settingsSafetyRow => 'Safety and reporting';

  @override
  String get settingsStateOn => 'On';

  @override
  String get settingsStateOff => 'Off';

  @override
  String settingsReminderValue(String part, String time) {
    return '$part $time';
  }

  @override
  String get settingsDayMorning => 'Morning';

  @override
  String get settingsDayAfternoon => 'Afternoon';

  @override
  String get settingsDayEvening => 'Evening';

  @override
  String get askHeadline => 'Which <i>question</i> would you like to ask?';

  @override
  String get exploreTimeBusyTitle => 'I\'m busy today';

  @override
  String get exploreTimeBusyBody => 'Something short and light is enough';

  @override
  String get exploreTimeBalancedTitle => 'A balanced day';

  @override
  String get exploreTimeBalancedBody => 'We can spare a few minutes';

  @override
  String get exploreTimeFreeTitle => 'I can be all my partner\'s today';

  @override
  String get exploreTimeFreeBody => 'Something long and deep';

  @override
  String get exploreJourneysDetail =>
      'Step by step, together. When you feel like it';

  @override
  String get exploreIdeasDetail => 'Date and day ideas. Look when you like';

  @override
  String get guidesDoneSection => 'Completed';

  @override
  String get deckQuizTitle => 'Quizzes';

  @override
  String get deckGamesTitle => 'Games';

  @override
  String get deckJourneysTitle => 'Journeys';

  @override
  String deckCount(int count) {
    return '$count to pick from';
  }

  @override
  String get deckRandomStart => 'Start a random one';

  @override
  String deckNextUp(String name) {
    return 'This time: $name';
  }

  @override
  String get deckChoose => 'Let me choose';

  @override
  String get deckChooseTitle => 'Which one shall we play?';

  @override
  String get deckChooseJourney => 'Which journey?';

  @override
  String celebrateStreakDays(int count) {
    return '$count days in a row';
  }

  @override
  String get celebrateStreakFirst => 'Your streak starts today';

  @override
  String get celebrateWellDone => 'Together again today';

  @override
  String celebrateLevelUp(String stage) {
    return 'New star: $stage';
  }

  @override
  String celebrateLevelUpTopic(String topic) {
    return 'in $topic';
  }

  @override
  String get celebrateContinue => 'Continue';

  @override
  String celebrateSemantics(String line) {
    return 'Well done. $line';
  }

  @override
  String get celebrateStreakUnit => 'days in a row';

  @override
  String get explorePlacesTitle => 'Journeys and date ideas';

  @override
  String get explorePlacesButton => 'Journeys and date ideas';

  @override
  String get exploreSuggestEyebrow => 'A suggestion';

  @override
  String get exploreSuggestResumeEyebrow => 'Where you left off';

  @override
  String get exploreSuggestStart => 'Let\'s begin';

  @override
  String get exploreSuggestIdea => 'Take a look';

  @override
  String get explorePlacesEmpty => 'Nothing here yet.';

  @override
  String get explorePlacesOther => 'Other ideas';

  @override
  String get answerDepthIdle => 'The stars fill as you write';

  @override
  String answerDepthStars(int count) {
    return '$count-star answer';
  }

  @override
  String get answerDepthSemantics => 'How full the answer is';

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
