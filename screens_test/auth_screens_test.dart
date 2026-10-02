import 'package:flutter/widgets.dart' show PageView;

import 'support/screens.dart';

/// Welcome, sign-in and the e-mail code.
void main() {
  const email = 'selin.aydin@ornek.com';
  final verify = Routes.verifyCode(email);

  surface('auth', () {
    shot(
      'welcome',
      note: 'First launch, signed out: story page 1, one question a day.',
      world: ScreenWorld.signedOut,
      at: Routes.welcome,
    );

    for (final (page, note) in [
      (2, 'Story page 2: answer privately, it stays sealed.'),
      (3, 'Story page 3: reveal together.'),
      (4, 'Story page 4: your story grows.'),
    ]) {
      shot(
        'welcome_$page',
        note: note,
        world: ScreenWorld.signedOut,
        at: Routes.welcome,
        act: (s) async {
          for (var i = 1; i < page; i++) {
            await s.tester.fling(
              find.byType(PageView),
              const Offset(-300, 0),
              1000,
            );
            await s.settle();
          }
        },
      );
    }

    shot(
      'sign_in_idle',
      note: 'E-mail entry before typing.',
      world: ScreenWorld.signedOut,
      at: Routes.auth,
    );

    shot(
      'sign_in_typed',
      note: 'A valid address typed; the send button is enabled.',
      world: ScreenWorld.signedOut,
      at: Routes.auth,
      act: (s) => s.type(email),
    );

    shot(
      'sign_in_invalid',
      note: 'An incomplete address after leaving the field.',
      world: ScreenWorld.signedOut,
      at: Routes.auth,
      act: (s) async {
        await s.type('selin@ornek');
        await s.unfocus();
      },
    );

    shot(
      'sign_in_sending',
      note: 'Waiting for the code to be sent.',
      world: () => ScreenWorld.signedOut()..auth.sendGate = Completer<void>(),
      at: Routes.auth,
      act: (s) async {
        await s.type(email);
        await s.tapText(s.t.authSendCode, settle: false);
      },
    );

    shot(
      'sign_in_error',
      note: 'Too many attempts: the server refused to send a code.',
      world: () =>
          ScreenWorld.signedOut()
            ..auth.sendFailure = const BackendFailure(BackendCode.rateLimited),
      at: Routes.auth,
      act: (s) async {
        await s.type(email);
        await s.tapText(s.t.authSendCode);
      },
    );

    shot(
      'verify_cooldown',
      note: 'Code just sent; resend counts down.',
      world: ScreenWorld.signedOut,
      at: verify,
    );

    shot(
      'verify_idle',
      note: 'A minute later: resend is available.',
      world: ScreenWorld.signedOut,
      at: verify,
      act: (s) async {
        s.world.now = s.world.now.add(const Duration(seconds: 61));
        await s.pump(const Duration(seconds: 1));
        await s.settle();
      },
    );

    shot(
      'verify_typing',
      note: 'Three digits typed.',
      world: ScreenWorld.signedOut,
      at: verify,
      act: (s) => s.type('482'),
    );

    shot(
      'verify_error',
      note: 'A wrong six-digit code.',
      world: ScreenWorld.signedOut,
      at: verify,
      act: (s) async {
        await s.type('000000');
        await s.settle();
      },
    );
  });
}
