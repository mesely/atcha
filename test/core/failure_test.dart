import 'dart:async';
import 'dart:io';

import 'package:atcha/core/supabase/failure.dart';
import 'package:atcha/l10n/generated/app_localizations_en.dart';
import 'package:atcha/l10n/generated/app_localizations_tr.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

PostgrestException _pg(String message, {String? code = 'P0001'}) =>
    PostgrestException(message: message, code: code);

void main() {
  group('PostgrestException → BackendFailure', () {
    for (final code in BackendCode.values) {
      test(code.wire, () {
        expect(mapError(_pg(code.wire)), BackendFailure(code));
      });
    }

    test('code embedded in a longer message', () {
      expect(
        mapError(_pg('ERROR: invite_expired (SQLSTATE P0001)')),
        const BackendFailure(BackendCode.inviteExpired),
      );
    });

    test('whole-token match only', () {
      expect(mapError(_pg('xinvite_invalid')), isA<UnknownFailure>());
      expect(mapError(_pg('invite_invalidated')), isA<UnknownFailure>());
    });

    test('rate_limited is transient, business rules are not', () {
      expect(mapError(_pg('rate_limited')).isTransient, isTrue);
      expect(mapError(_pg('premium_required')).isTransient, isFalse);
    });
  });

  group('PostgREST transport codes', () {
    test('expired JWT → session expired', () {
      expect(
        mapError(_pg('JWT expired', code: 'PGRST301')),
        const AuthFailure(AuthFailureKind.sessionExpired),
      );
    });

    test('statement timeout → timeout', () {
      expect(
        mapError(_pg('canceling statement', code: '57014')),
        isA<TimeoutFailure>(),
      );
    });

    test('5xx → transient unknown; other → permanent unknown', () {
      expect(
        mapError(_pg('bad gateway', code: '502')),
        const UnknownFailure(transient: true),
      );
      expect(mapError(_pg('???', code: '42501')), const UnknownFailure());
    });
  });

  group('auth', () {
    test('invalid credentials', () {
      expect(
        mapError(const AuthApiException('x', code: 'invalid_credentials')),
        const AuthFailure(AuthFailureKind.invalidCredentials),
      );
    });

    test('missing session', () {
      expect(
        mapError(AuthSessionMissingException()),
        const AuthFailure(AuthFailureKind.sessionExpired),
      );
    });

    test('retryable fetch → offline', () {
      expect(mapError(AuthRetryableFetchException()), isA<OfflineFailure>());
      // The auth server's own 5xx (e.g. it could not send the code email)
      // is a server problem, never "no connection".
      expect(
        mapError(AuthRetryableFetchException(statusCode: '500')),
        const UnknownFailure(transient: true),
      );
    });

    test('anything else → generic auth failure', () {
      expect(
        mapError(const AuthException('weird', code: 'unexpected_failure')),
        const AuthFailure(AuthFailureKind.other),
      );
    });
  });

  group('transport', () {
    test('socket and client exceptions → offline', () {
      expect(
        mapError(const SocketException('no route')),
        isA<OfflineFailure>(),
      );
      expect(mapError(http.ClientException('reset')), isA<OfflineFailure>());
    });

    test('timeout', () {
      expect(mapError(TimeoutException('slow')), isA<TimeoutFailure>());
    });

    test('unknown objects never leak', () {
      expect(mapError(StateError('boom')), const UnknownFailure());
    });

    test('AppFailure passes through', () {
      const f = BackendFailure(BackendCode.notFound);
      expect(identical(mapError(f), f), isTrue);
    });
  });

  test('every failure has a localized message in both languages', () {
    final failures = <AppFailure>[
      const OfflineFailure(),
      const TimeoutFailure(),
      for (final k in AuthFailureKind.values) AuthFailure(k),
      for (final c in BackendCode.values) BackendFailure(c),
      const UnknownFailure(),
    ];
    for (final l10n in [AppLocalizationsTr(), AppLocalizationsEn()]) {
      for (final f in failures) {
        final message = f.message(l10n);
        expect(message, isNotEmpty);
        expect(message, isNot(contains('_')), reason: '$f leaks a code');
      }
    }
    expect(
      const BackendFailure(BackendCode.inviteUnavailable)
          .message(AppLocalizationsTr()),
      'Bu kod başka bir çifte ait.',
    );
  });
}
