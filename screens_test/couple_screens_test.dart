import 'support/screens.dart';

/// Partner connection after onboarding: the invite, joining by link, and
/// the "Bağlandınız" moment.
void main() {
  const emresCode = 'E7MRE4QX';
  final join = Routes.join(emresCode);

  surface('couple', () {
    shot(
      'invite_pending',
      note: 'Solo: your invite is waiting for Emre.',
      world: ScreenWorld.solo,
      at: Routes.connect,
    );

    shot(
      'invite_none',
      note: 'Solo without an invite yet.',
      world: () => ScreenWorld.solo(invite: false),
      at: Routes.connect,
    );

    shot(
      'invite_cancel_confirm',
      note: 'Cancelling the invite asks first.',
      world: ScreenWorld.solo,
      at: Routes.connect,
      act: (s) => s.tapText(s.t.connectCancelInvite),
    );

    shot(
      'enter_code',
      note: 'Entering a code instead.',
      world: ScreenWorld.solo,
      at: Routes.connect,
      act: (s) => s.tapText(s.t.connectSegmentEnter),
    );

    shot(
      'enter_code_own',
      note: 'Typed your own code: a gentle explanation.',
      world: () => ScreenWorld.solo()
        ..couple.previewFailure = const BackendFailure(BackendCode.inviteOwn),
      at: Routes.connect,
      act: (s) async {
        await s.tapText(s.t.connectSegmentEnter);
        await s.type('K7QM2XAB');
        await s.settle();
      },
    );

    shot(
      'join_preview',
      note: "Opened Emre's link while solo: preview and Join.",
      world: ScreenWorld.solo,
      at: join,
    );

    shot(
      'join_signed_out',
      note: 'Opened the link before signing in.',
      world: ScreenWorld.signedOut,
      at: join,
    );

    shot(
      'join_own_code',
      note: 'Opened your own invite link.',
      world: () => ScreenWorld.solo()
        ..couple.previewFailure = const BackendFailure(BackendCode.inviteOwn),
      at: join,
    );

    shot(
      'join_expired',
      note: 'The invite expired.',
      world: () => ScreenWorld.solo()
        ..couple.previewFailure = const BackendFailure(
          BackendCode.inviteExpired,
        ),
      at: join,
    );

    shot(
      'join_already_connected',
      note: 'Already connected to someone: unlink first.',
      world: ScreenWorld.couple,
      at: join,
    );

    shot(
      'connected_moment',
      note: 'Emre just joined: "Bağlandınız", days together.',
      world: () => ScreenWorld(session: Showcase.justConnected()),
      at: Routes.connected,
    );

    shot(
      'connected_restored',
      note: 'Reconnected within 30 days: the old space is back.',
      world: () => ScreenWorld(session: Showcase.justConnected()),
      at: Routes.connectedMoment(restored: true),
    );
  });
}
