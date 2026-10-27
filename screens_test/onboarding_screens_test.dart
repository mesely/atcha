import 'support/screens.dart';

/// The three onboarding steps: name, the two of you, connecting.
void main() {
  const emresCode = 'E7MRE4QX';

  surface('onboarding', () {
    shot(
      'name_empty',
      note: 'Step 1: what should we call you.',
      world: ScreenWorld.fresh,
      at: Routes.onboarding,
    );

    shot(
      'name_typed',
      note: 'Step 1 with a name typed.',
      world: ScreenWorld.fresh,
      at: Routes.onboarding,
      act: (s) => s.type(Showcase.myName),
    );

    shot(
      'relationship_empty',
      note: 'Step 2: no start date yet.',
      world: () => ScreenWorld.fresh()..onboardingAt(1),
      at: Routes.onboarding,
    );

    shot(
      'relationship_date',
      note: 'Step 2: start date chosen, long distance on.',
      world: () => ScreenWorld.fresh()
        ..onboardingAt(
          1,
          start: Showcase.relationshipStart,
          longDistance: true,
        ),
      at: Routes.onboarding,
    );

    shot(
      'relationship_sheet',
      note: 'Step 2: the date picker sheet.',
      world: () =>
          ScreenWorld.fresh()
            ..onboardingAt(1, start: Showcase.relationshipStart),
      at: Routes.onboarding,
      act: (s) =>
          s.tapText(s.t.onboardingDateValue(Showcase.relationshipStart)),
    );

    shot(
      'connect_invite',
      note: 'Step 3: your invite code and link, ready to share.',
      world: () => ScreenWorld.fresh()..onboardingAt(2),
      at: Routes.onboarding,
    );

    shot(
      'connect_invite_shared',
      note: 'Step 3 after sharing the link.',
      world: () => ScreenWorld.fresh()..onboardingAt(2),
      at: Routes.onboarding,
      act: (s) => s.tapText(s.t.connectShare, settle: false),
    );

    shot(
      'connect_enter_empty',
      note: 'Step 3: entering a code from your partner.',
      world: () => ScreenWorld.fresh()..onboardingAt(2),
      at: Routes.onboarding,
      act: (s) => s.tapText(s.t.connectHaveCode),
    );

    shot(
      'connect_enter_typing',
      note: 'Half a code typed.',
      world: () => ScreenWorld.fresh()..onboardingAt(2),
      at: Routes.onboarding,
      act: (s) async {
        await s.tapText(s.t.connectHaveCode);
        await s.type('e7m-r');
      },
    );

    shot(
      'connect_enter_invalid',
      note: 'A code that does not exist.',
      world: () => ScreenWorld.fresh()..onboardingAt(2),
      at: Routes.onboarding,
      act: (s) async {
        await s.tapText(s.t.connectHaveCode);
        await s.type('ZZZZ9999');
        await s.settle();
      },
    );

    shot(
      'connect_enter_own_code',
      note: 'Typed your own code: explained, not an error.',
      world: () => ScreenWorld.fresh()
        ..onboardingAt(2)
        ..couple.previewFailure = const BackendFailure(BackendCode.inviteOwn),
      at: Routes.onboarding,
      act: (s) async {
        await s.tapText(s.t.connectHaveCode);
        await s.type('K7QM2XAB');
        await s.settle();
      },
    );

    shot(
      'connect_preview',
      note: "Opened Emre's invite link: who invited you, and Join.",
      world: () => ScreenWorld.fresh()
        ..onboardingAt(2)
        ..pendingInviteCode(emresCode),
      at: Routes.onboarding,
    );

    shot(
      'connect_joined',
      note: 'Joined from onboarding: the connected moment.',
      world: () => ScreenWorld.fresh()
        ..onboardingAt(2)
        ..pendingInviteCode(emresCode),
      at: Routes.onboarding,
      act: (s) async {
        await s.tapText(s.t.connectJoin);
        await s.pump(const Duration(seconds: 2));
        await s.settle();
      },
    );
  });
}
