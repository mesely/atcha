import 'package:atcha/app/router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_session_repository.dart';

void main() {
  Uri u(String s) => Uri.parse(s);

  test('loading goes to splash and stays there', () {
    const loading = AsyncLoading<Never>();
    expect(sessionRedirect(loading, u('/today')), Routes.splash);
    expect(sessionRedirect(loading, u('/')), isNull);
  });

  test('signed out: entry screens and join links only', () {
    const out = AsyncData(null);
    expect(sessionRedirect(out, u('/today')), Routes.welcome);
    expect(sessionRedirect(out, u('/')), Routes.welcome);
    expect(sessionRedirect(out, u('/auth')), isNull);
    expect(sessionRedirect(out, u('/auth/code?email=a@b.c')), isNull);
    expect(sessionRedirect(out, u('/join/K7QM2XAB')), isNull);
  });

  test('not onboarded: onboarding (and join links) only', () {
    final s = AsyncData(TestSessions.solo(onboarded: false));
    expect(sessionRedirect(s, u('/today')), Routes.onboarding);
    expect(sessionRedirect(s, u('/welcome')), Routes.onboarding);
    expect(sessionRedirect(s, u('/onboarding')), isNull);
    expect(sessionRedirect(s, u('/join/K7QM2XAB')), isNull);
  });

  test('onboarded: entry screens bounce to today', () {
    final s = AsyncData(TestSessions.connected());
    for (final path in ['/', '/welcome', '/auth', '/onboarding']) {
      expect(sessionRedirect(s, u(path)), Routes.today, reason: path);
    }
    expect(sessionRedirect(s, u('/us')), isNull);
    expect(sessionRedirect(s, u('/answer/abc')), isNull);
  });

  test('invite deep links always resolve to /join/<code>', () {
    final s = AsyncData(TestSessions.connected());
    expect(
      sessionRedirect(s, u('https://atcha.app/i/K7QM2XAB')),
      '/join/K7QM2XAB',
    );
    expect(
      sessionRedirect(const AsyncData(null), u('atcha://i/K7QM2XAB')),
      '/join/K7QM2XAB',
    );
  });

  test('a failed first load keeps the user on splash (retry there)', () {
    final failed = AsyncError<Never>(Exception('offline'), StackTrace.empty);
    expect(sessionRedirect(failed, u('/today')), Routes.splash);
  });
}
