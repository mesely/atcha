import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/failure.dart';
import '../../../core/supabase/supabase_providers.dart';
import 'dev_sign_in.dart';

/// Third-party sign-in providers. Offered only when the build enables them.
enum SocialProvider { apple, google }

/// Signs the user in. Success is observed through the auth state stream
/// (`authUserIdProvider`), which drives routing; these calls only report
/// whether the request went through.
abstract interface class AuthRepository {
  /// Emails a 6-digit sign-in code, creating the account if needed.
  Future<void> sendEmailCode(String email);

  /// Exchanges the emailed code for a session.
  Future<void> verifyEmailCode({required String email, required String code});

  /// Starts the provider's OAuth flow; the session arrives through the
  /// `atcha://auth/callback` deep link.
  Future<void> signInWith(SocialProvider provider);

  /// DEV ONLY ([DevSignIn]): signs a seeded local test account in without
  /// an email code. Throws unless this is a debug build on a local stack.
  Future<void> devSignIn(String email);

  /// The store reviewers' two demo accounts: the server hands out a one-time
  /// sign-in only for those emails and only with the review passphrase
  /// (`review-login`). Anyone else is refused.
  Future<void> reviewSignIn({
    required String email,
    required String passphrase,
  });
}

/// Where OAuth and magic-link flows return to. Must be listed in the
/// project's `additional_redirect_urls`.
const authCallbackUrl = 'atcha://auth/callback';

class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._auth, [this._functions]);

  final GoTrueClient _auth;
  final FunctionsClient? _functions;

  @override
  Future<void> sendEmailCode(String email) async {
    try {
      await _auth.signInWithOtp(
        email: email,
        shouldCreateUser: true,
        emailRedirectTo: authCallbackUrl,
      );
    } catch (e) {
      throw mapAuthError(e);
    }
  }

  @override
  Future<void> verifyEmailCode({
    required String email,
    required String code,
  }) async {
    try {
      await _auth.verifyOTP(type: OtpType.email, email: email, token: code);
    } catch (e) {
      throw mapAuthError(e, verifying: true);
    }
  }

  @override
  Future<void> devSignIn(String email) async {
    // Re-checked here, so no caller can reach it in a shipped build. The
    // compile-time check comes first so release builds drop the rest of
    // this method, the accounts and the password included.
    if (!kDebugMode || !DevSignIn.enabled) {
      throw const AuthFailure(AuthFailureKind.other);
    }
    final account = DevSignIn.accountFor(email);
    if (account == null) throw const AuthFailure(AuthFailureKind.other);
    try {
      await _auth.signInWithPassword(
        email: account.email,
        password: DevSignIn.localPassword,
      );
    } catch (e) {
      throw mapAuthError(e, verifying: true);
    }
  }

  @override
  Future<void> reviewSignIn({
    required String email,
    required String passphrase,
  }) async {
    try {
      final res = await _functions!.invoke(
        'review-login',
        body: {'email': email, 'passphrase': passphrase},
      );
      final data = res.data;
      final hash = data is Map ? data['token_hash'] : null;
      if (hash is! String) throw const AuthFailure(AuthFailureKind.other);
      await _auth.verifyOTP(type: OtpType.magiclink, tokenHash: hash);
    } catch (e) {
      throw mapAuthError(e, verifying: true);
    }
  }

  @override
  Future<void> signInWith(SocialProvider provider) async {
    try {
      final launched = await _auth.signInWithOAuth(switch (provider) {
        SocialProvider.apple => OAuthProvider.apple,
        SocialProvider.google => OAuthProvider.google,
      }, redirectTo: authCallbackUrl);
      if (!launched) throw const AuthFailure(AuthFailureKind.other);
    } catch (e) {
      throw mapAuthError(e);
    }
  }
}

/// [mapError] plus the GoTrue codes specific to email codes: a wrong or
/// expired code becomes [AuthFailureKind.invalidCredentials], email
/// throttling becomes `rate_limited`.
AppFailure mapAuthError(Object error, {bool verifying = false}) {
  if (error is AuthException && error is! AuthRetryableFetchException) {
    final code = error.code;
    final status = error.statusCode;
    if (code == 'over_email_send_rate_limit' ||
        code == 'over_request_rate_limit' ||
        status == '429') {
      return const BackendFailure(BackendCode.rateLimited);
    }
    if (code == 'otp_expired' || code == 'invalid_credentials') {
      return const AuthFailure(AuthFailureKind.invalidCredentials);
    }
    // GoTrue answers a wrong code with 401/403 ("Token has expired or is
    // invalid"), sometimes without an error code.
    if (verifying && (status == '400' || status == '401' || status == '403')) {
      return const AuthFailure(AuthFailureKind.invalidCredentials);
    }
  }
  return mapError(error);
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return SupabaseAuthRepository(client.auth, client.functions);
});
