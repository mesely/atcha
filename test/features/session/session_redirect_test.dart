import 'package:atcha/app/router.dart';
import 'package:atcha/features/onboarding/data/onboarding_draft.dart';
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

  test('"Davet kodum var" for an onboarded solo user opens code entry', () {
    final solo = AsyncData(TestSessions.solo());
    for (final path in [
      '/',
      '/welcome',
      '/auth',
      '/auth/code',
      '/onboarding',
    ]) {
      expect(
        sessionRedirect(solo, u(path), connectIntent: ConnectMode.enter),
        '/connect?mode=enter',
        reason: path,
      );
    }
    // Nothing to join once linked; a stashed link still wins.
    expect(
      sessionRedirect(
        AsyncData(TestSessions.connected()),
        u('/auth'),
        connectIntent: ConnectMode.enter,
      ),
      Routes.today,
    );
    expect(
      sessionRedirect(
        solo,
        u('/auth'),
        pendingInviteCode: 'H3LALX9Q',
        connectIntent: ConnectMode.enter,
      ),
      '/join/H3LALX9Q',
    );
    expect(sessionRedirect(solo, u('/auth')), Routes.today);
    expect(Routes.connectEnter, '/connect?mode=enter');
    expect(connectModeFromQuery('enter'), ConnectMode.enter);
    expect(connectModeFromQuery('invite'), ConnectMode.invite);
    expect(connectModeFromQuery(null), isNull);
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

  test('a join link opened from a cold start waits for the session', () {
    const loading = AsyncLoading<Never>();
    expect(sessionRedirect(loading, u('/join/K7QM2XAB')), isNull);
    expect(sessionRedirect(loading, u('/i/K7QM2XAB')), '/join/K7QM2XAB');
  });

  test('the OAuth / magic-link callback lands on splash, never a 404', () {
    for (final link in [
      'atcha://auth/callback?code=abc',
      '/auth/callback?code=abc',
      '/callback?code=abc',
    ]) {
      expect(isAuthCallbackUri(u(link)), isTrue, reason: link);
      expect(
        sessionRedirect(const AsyncData(null), u(link)),
        Routes.splash,
        reason: link,
      );
      expect(
        sessionRedirect(AsyncData(TestSessions.connected()), u(link)),
        Routes.splash,
        reason: link,
      );
    }
    expect(isAuthCallbackUri(u('/auth')), isFalse);
    expect(isAuthCallbackUri(u('/auth/code?email=a@b.c')), isFalse);
  });

  test('a stashed invite code takes an onboarded user to the invite', () {
    final s = AsyncData(TestSessions.solo());
    for (final path in [
      '/',
      '/welcome',
      '/auth',
      '/auth/code',
      '/onboarding',
    ]) {
      expect(
        sessionRedirect(s, u(path), pendingInviteCode: 'K7QM2XAB'),
        '/join/K7QM2XAB',
        reason: path,
      );
    }
    // Only entry screens are redirected; elsewhere the user stays put.
    expect(sessionRedirect(s, u('/us'), pendingInviteCode: 'K7QM2XAB'), isNull);
    // Not onboarded: onboarding consumes the code itself.
    expect(
      sessionRedirect(
        AsyncData(TestSessions.solo(onboarded: false)),
        u('/auth/code'),
        pendingInviteCode: 'K7QM2XAB',
      ),
      Routes.onboarding,
    );
  });

  test('the connected moment needs an onboarded user', () {
    expect(
      sessionRedirect(AsyncData(TestSessions.connected()), u('/connected')),
      isNull,
    );
    expect(
      sessionRedirect(
        AsyncData(TestSessions.solo(onboarded: false)),
        u('/connected'),
      ),
      Routes.onboarding,
    );
  });

  test('a failed first load keeps the user on splash (retry there)', () {
    final failed = AsyncError<Never>(Exception('offline'), StackTrace.empty);
    expect(sessionRedirect(failed, u('/today')), Routes.splash);
  });
}
