import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../l10n/generated/app_localizations.dart';

/// Stable error codes raised by RPCs (`raise exception '<code>'`).
enum BackendCode {
  alreadyAnswered('already_answered'),
  alreadyConnected('already_connected'),
  alreadyRevealed('already_revealed'),
  capsuleExists('capsule_exists'),
  freeLimitReached('free_limit_reached'),
  invalidAnswer('invalid_answer'),
  invalidDate('invalid_date'),
  invalidName('invalid_name'),
  invalidRequest('invalid_request'),
  inviteExpired('invite_expired'),
  limitReached('limit_reached'),
  inviteInvalid('invite_invalid'),
  inviteOwn('invite_own'),
  inviteUnavailable('invite_unavailable'),
  noContent('no_content'),
  notAuthenticated('not_authenticated'),
  notFound('not_found'),
  notRevealed('not_revealed'),
  notToday('not_today'),
  overBudget('over_budget'),
  partnerRequired('partner_required'),
  predictionRequired('prediction_required'),
  premiumRequired('premium_required'),
  questionChanged('question_changed'),
  rateLimited('rate_limited'),
  skipLimit('skip_limit'),
  toneNotEnabled('tone_not_enabled'),
  tooManyPhotos('too_many_photos');

  const BackendCode(this.wire);

  final String wire;

  // Whole-token match: `invite_invalid` must not match inside a longer code.
  static final RegExp _pattern = RegExp(
    '(?<![a-z_])(${values.map((c) => c.wire).join('|')})(?![a-z_])',
  );

  /// Finds a stable code anywhere in [message] (PostgREST may wrap it).
  static BackendCode? find(String message) {
    final match = _pattern.firstMatch(message);
    if (match == null) return null;
    final wire = match.group(1);
    return values.firstWhere((c) => c.wire == wire);
  }
}

/// Everything that can go wrong, as the UI needs to know it. Raw exception
/// text never reaches the screen: [message] is always a localized sentence.
sealed class AppFailure implements Exception {
  const AppFailure();

  String message(AppLocalizations l10n);

  /// Worth trying again automatically (connectivity, timeouts, throttling).
  bool get isTransient => false;
}

final class OfflineFailure extends AppFailure {
  const OfflineFailure();

  @override
  String message(AppLocalizations l10n) => l10n.failureOffline;

  @override
  bool get isTransient => true;
}

final class TimeoutFailure extends AppFailure {
  const TimeoutFailure();

  @override
  String message(AppLocalizations l10n) => l10n.failureTimeout;

  @override
  bool get isTransient => true;
}

enum AuthFailureKind { invalidCredentials, sessionExpired, other }

final class AuthFailure extends AppFailure {
  const AuthFailure(this.kind);

  final AuthFailureKind kind;

  @override
  String message(AppLocalizations l10n) => switch (kind) {
    AuthFailureKind.invalidCredentials => l10n.failureAuthInvalidCredentials,
    AuthFailureKind.sessionExpired => l10n.failureNotAuthenticated,
    AuthFailureKind.other => l10n.failureAuth,
  };

  @override
  bool operator ==(Object other) => other is AuthFailure && other.kind == kind;

  @override
  int get hashCode => kind.hashCode;
}

/// A business rule said no (invite expired, premium required, …).
final class BackendFailure extends AppFailure {
  const BackendFailure(this.code);

  final BackendCode code;

  @override
  bool get isTransient => code == BackendCode.rateLimited;

  @override
  String message(AppLocalizations l10n) => switch (code) {
    BackendCode.alreadyAnswered => l10n.failureAlreadyAnswered,
    BackendCode.alreadyConnected => l10n.failureAlreadyConnected,
    BackendCode.alreadyRevealed => l10n.failureAlreadyRevealed,
    BackendCode.freeLimitReached => l10n.failureFreeLimitReached,
    BackendCode.overBudget => l10n.failureOverBudget,
    BackendCode.capsuleExists => l10n.failureCapsuleExists,
    BackendCode.invalidAnswer => l10n.failureInvalidAnswer,
    BackendCode.invalidDate => l10n.failureInvalidDate,
    BackendCode.invalidName => l10n.failureInvalidName,
    BackendCode.invalidRequest => l10n.failureInvalidRequest,
    BackendCode.inviteExpired => l10n.failureInviteExpired,
    BackendCode.limitReached => l10n.talkLimit,
    BackendCode.notRevealed => l10n.failureNotRevealed,
    BackendCode.inviteInvalid => l10n.failureInviteInvalid,
    BackendCode.inviteOwn => l10n.failureInviteOwn,
    BackendCode.inviteUnavailable => l10n.failureInviteUnavailable,
    BackendCode.noContent => l10n.failureNoContent,
    BackendCode.notAuthenticated => l10n.failureNotAuthenticated,
    BackendCode.notFound => l10n.failureNotFound,
    BackendCode.notToday => l10n.failureNotToday,
    BackendCode.partnerRequired => l10n.failurePartnerRequired,
    BackendCode.predictionRequired => l10n.failurePredictionRequired,
    BackendCode.premiumRequired => l10n.failurePremiumRequired,
    BackendCode.questionChanged => l10n.failureQuestionChanged,
    BackendCode.rateLimited => l10n.failureRateLimited,
    BackendCode.skipLimit => l10n.failureSkipLimit,
    BackendCode.toneNotEnabled => l10n.failureToneNotEnabled,
    BackendCode.tooManyPhotos => l10n.failureTooManyPhotos,
  };

  @override
  bool operator ==(Object other) =>
      other is BackendFailure && other.code == code;

  @override
  int get hashCode => code.hashCode;
}

/// Anything unrecognised. Server errors (5xx) are treated as transient.
final class UnknownFailure extends AppFailure {
  const UnknownFailure({this.transient = false});

  final bool transient;

  @override
  bool get isTransient => transient;

  @override
  String message(AppLocalizations l10n) => l10n.failureUnknown;

  @override
  bool operator ==(Object other) =>
      other is UnknownFailure && other.transient == transient;

  @override
  int get hashCode => transient.hashCode;
}

/// Maps any thrown object to an [AppFailure].
AppFailure mapError(Object error) {
  switch (error) {
    case AppFailure():
      return error;
    case PostgrestException(:final message, :final code):
      final backend = BackendCode.find(message);
      if (backend != null) return BackendFailure(backend);
      // PGRST301/PGRST303: JWT expired or invalid.
      if (code == 'PGRST301' || code == 'PGRST303' || code == '401') {
        return const AuthFailure(AuthFailureKind.sessionExpired);
      }
      if (code == '57014') return const TimeoutFailure(); // statement timeout
      if (code == '429') return const BackendFailure(BackendCode.rateLimited);
      // Non-JSON gateway errors carry the HTTP status as the code; SQLSTATE
      // codes are five characters, so they never fall in this range.
      final status = int.tryParse(code ?? '');
      return UnknownFailure(
        transient: status != null && status >= 500 && status <= 599,
      );
    case StorageException(:final statusCode):
      final status = int.tryParse(statusCode ?? '');
      if (status == 401) {
        return const AuthFailure(AuthFailureKind.sessionExpired);
      }
      return UnknownFailure(
        transient: status != null && status >= 500 && status <= 599,
      );
    // GoTrue throws this both for a dropped connection (no status) and for
    // its own 5xx, e.g. when the auth server cannot send the code email.
    // Only the first is "offline".
    case AuthRetryableFetchException(:final statusCode):
      final status = int.tryParse(statusCode ?? '');
      return status != null && status >= 500 && status <= 599
          ? const UnknownFailure(transient: true)
          : const OfflineFailure();
    case AuthSessionMissingException():
      return const AuthFailure(AuthFailureKind.sessionExpired);
    case AuthException(:final code, :final statusCode):
      if (code == 'invalid_credentials') {
        return const AuthFailure(AuthFailureKind.invalidCredentials);
      }
      if (code == 'session_not_found' ||
          code == 'refresh_token_not_found' ||
          code == 'bad_jwt' ||
          statusCode == '401') {
        return const AuthFailure(AuthFailureKind.sessionExpired);
      }
      if (code == 'over_request_rate_limit' || statusCode == '429') {
        return const BackendFailure(BackendCode.rateLimited);
      }
      return const AuthFailure(AuthFailureKind.other);
    case SocketException() || http.ClientException() || HandshakeException():
      return const OfflineFailure();
    case TimeoutException():
      return const TimeoutFailure();
    default:
      return const UnknownFailure();
  }
}
