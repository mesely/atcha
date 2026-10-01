import 'package:atcha/core/supabase/failure.dart';
import 'package:atcha/features/auth/data/auth_repository.dart';
import 'package:atcha/features/auth/domain/email.dart';
import 'package:atcha/features/auth/domain/resend_cooldown.dart';
import 'package:atcha/features/auth/presentation/auth_messages.dart';
import 'package:atcha/l10n/generated/app_localizations_tr.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  group('email', () {
    test('plausible addresses enable "Kodu gönder"', () {
      for (final ok in [
        'selman@ornek.com',
        ' hilal.yilmaz+atcha@posta.com.tr ',
        'a@b.co',
      ]) {
        expect(isPlausibleEmail(ok), isTrue, reason: ok);
      }
    });

    test('incomplete addresses keep it disabled', () {
      for (final bad in [
        '',
        'selman',
        'selman@',
        'selman@ornek',
        'selman@ornek.c',
        'sel man@ornek.com',
        '@ornek.com',
      ]) {
        expect(isPlausibleEmail(bad), isFalse, reason: bad);
      }
    });

    test('normalization trims what paste brings along', () {
      expect(normalizeEmail('  selman@ornek.com\n'), 'selman@ornek.com');
    });
  });

  group('mapAuthError', () {
    test('a wrong or expired code is invalidCredentials', () {
      const wrong = AuthFailure(AuthFailureKind.invalidCredentials);
      expect(
        mapAuthError(
          const AuthApiException(
            'Token has expired or is invalid',
            statusCode: '403',
            code: 'otp_expired',
          ),
          verifying: true,
        ),
        wrong,
      );
      expect(
        mapAuthError(
          const AuthApiException('Token has expired', statusCode: '401'),
          verifying: true,
        ),
        wrong,
      );
    });

    test('email throttling is rate_limited', () {
      expect(
        mapAuthError(
          const AuthApiException(
            'For security purposes…',
            statusCode: '429',
            code: 'over_email_send_rate_limit',
          ),
        ),
        const BackendFailure(BackendCode.rateLimited),
      );
    });

    test('no network is offline, not a wrong code', () {
      expect(
        mapAuthError(AuthRetryableFetchException(), verifying: true),
        const OfflineFailure(),
      );
    });
  });

  test('sign-in screens speak their own sentences', () {
    final l10n = AppLocalizationsTr();
    expect(
      authFailureMessage(
        const AuthFailure(AuthFailureKind.invalidCredentials),
        l10n,
      ),
      l10n.authCodeWrong,
    );
    expect(
      authFailureMessage(const BackendFailure(BackendCode.rateLimited), l10n),
      l10n.authRateLimited,
    );
    expect(
      authFailureMessage(const OfflineFailure(), l10n),
      l10n.failureOffline,
    );
  });

  group('ResendCooldown', () {
    testWidgets('counts down from 60 by the clock and ends', (tester) async {
      var now = DateTime(2026, 10, 1, 10);
      final cooldown = ResendCooldown(clock: () => now);
      addTearDown(cooldown.dispose);
      var ticks = 0;
      cooldown.addListener(() => ticks++);

      expect(cooldown.isActive, isFalse);
      cooldown.start();
      expect(cooldown.secondsLeft, 60);

      now = now.add(const Duration(milliseconds: 1500));
      await tester.pump(const Duration(seconds: 1));
      expect(cooldown.secondsLeft, 59, reason: 'rounded up');
      expect(ticks, greaterThanOrEqualTo(2));

      // Backgrounded for a while: the clock, not the ticks, decides.
      now = now.add(const Duration(seconds: 59));
      await tester.pump(const Duration(seconds: 1));
      expect(cooldown.secondsLeft, 0);
      expect(cooldown.isActive, isFalse);
    });

    testWidgets('start() restarts the wait', (tester) async {
      var now = DateTime(2026, 10, 1, 10);
      final cooldown = ResendCooldown(clock: () => now)..start();
      now = now.add(const Duration(seconds: 50));
      cooldown.start();
      expect(cooldown.secondsLeft, 60);
      await tester.pump(const Duration(seconds: 1));
      // Disposing stops the ticker (no timer outlives the screen).
      cooldown.dispose();
    });
  });
}
