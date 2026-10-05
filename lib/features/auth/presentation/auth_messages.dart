import '../../../core/supabase/failure.dart';
import '../../../l10n/generated/app_localizations.dart';

/// Sign-in failures in the words of the sign-in screens. A wrong code and
/// email throttling get their own sentences; everything else uses the
/// shared failure copy.
String authFailureMessage(AppFailure failure, AppLocalizations l10n) =>
    switch (failure) {
      AuthFailure(kind: AuthFailureKind.invalidCredentials) =>
        l10n.authCodeWrong,
      BackendFailure(code: BackendCode.rateLimited) => l10n.authRateLimited,
      // The auth server answered but failed (on hosted projects usually the
      // email it could not send), so it is not the user's connection.
      UnknownFailure(transient: true) => l10n.authServerFailed,
      _ => failure.message(l10n),
    };
