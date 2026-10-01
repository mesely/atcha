// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'ATCHA';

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
  String get commonSelected => 'Selected';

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
  String get reactionHeart => 'Loved it';

  @override
  String get reactionMeToo => 'Me too';

  @override
  String get reactionDidntKnow => 'Didn\'t know';

  @override
  String get reactionLetsTalk => 'Let\'s talk';

  @override
  String reactionPartnerSaid(String name, String reaction) {
    return '$name said “$reaction”.';
  }

  @override
  String get reactionBarLabel => 'Leave a reaction';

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
  String get emptyGenericTitle => 'Nothing here yet';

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
  String get failurePremiumRequired => 'This is part of Premium.';

  @override
  String get failureFreeLimitReached =>
      'That\'s today\'s free rounds. See you tomorrow.';

  @override
  String get failurePartnerRequired => 'Your partner needs to join for this.';

  @override
  String get failurePredictionRequired => 'Leave a guess before you continue.';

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
  String get settingsTitle => 'Settings';

  @override
  String get placeholderBody => 'This page is being prepared.';

  @override
  String quoted(String text) {
    return '“$text”';
  }
}
