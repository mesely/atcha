import 'support/screens.dart';

/// Cross-cutting patterns side by side, on one device: every loading
/// skeleton, error, empty state, offline frame and toast the app has, so
/// a reviewer can judge them as one family. Several repeat a state from
/// its own surface on purpose.
void main() {
  const iphone = {'iphone15'};

  surface('global', () {
    // ── Loading ──────────────────────────────────────────────────────────
    shot(
      'launch_splash',
      note: 'Cold start while the session loads.',
      world: () => ScreenWorld.couple()..sessions.fetchGate = Completer<void>(),
      devices: iphone,
    );
    shot(
      'loading_today',
      world: () => ScreenWorld.couple()..today.gate = Completer<void>(),
      at: Routes.today,
      devices: iphone,
    );
    shot(
      'loading_play',
      world: () => ScreenWorld.couple()..play.gate = Completer<void>(),
      at: Routes.play,
      devices: iphone,
    );
    shot(
      'loading_us',
      world: () => ScreenWorld.couple()..us.gate = Completer<void>(),
      at: Routes.us,
      devices: iphone,
    );
    shot(
      'loading_round',
      world: () => ScreenWorld.couple()..play.gate = Completer<void>(),
      at: Routes.session(Showcase.roundId('predict')),
      devices: iphone,
    );
    shot(
      'loading_answer',
      world: () => ScreenWorld.couple()..answers.itemGate = Completer<void>(),
      at: Routes.answer(Showcase.dailyItemId),
      devices: iphone,
    );
    shot(
      'loading_ideas',
      world: () => ScreenWorld.couple()..ideas.gate = Completer<void>(),
      at: Routes.dateIdeas,
      devices: iphone,
    );
    shot(
      'loading_dates',
      world: () => ScreenWorld.couple()..dates.gate = Completer<void>(),
      at: Routes.importantDates,
      devices: iphone,
    );
    shot(
      'loading_memory',
      world: () => ScreenWorld.couple()..memories.gate = Completer<void>(),
      at: Routes.memory('m1'),
      devices: iphone,
    );

    // ── Errors ───────────────────────────────────────────────────────────
    shot(
      'error_today',
      world: () => ScreenWorld.couple()..today.error = const UnknownFailure(),
      at: Routes.today,
      devices: iphone,
    );
    shot(
      'error_play',
      world: () =>
          ScreenWorld.couple()..play.catalogFailure = const OfflineFailure(),
      at: Routes.play,
      devices: iphone,
    );
    shot(
      'error_us',
      world: () => ScreenWorld.couple()..us.failure = const OfflineFailure(),
      at: Routes.us,
      devices: iphone,
    );
    shot(
      'error_answer',
      world: () => ScreenWorld.couple()..answers.error = const UnknownFailure(),
      at: Routes.answer(Showcase.dailyItemId),
      devices: iphone,
    );
    shot(
      'error_ideas',
      world: () =>
          ScreenWorld.couple()..ideas.fetchFailure = const OfflineFailure(),
      at: Routes.dateIdeas,
      devices: iphone,
    );
    shot(
      'error_round_not_found',
      world: ScreenWorld.couple,
      at: Routes.session('act-missing'),
      devices: iphone,
    );
    shot(
      'error_memory_not_found',
      world: ScreenWorld.couple,
      at: Routes.memory('m-gone'),
      devices: iphone,
    );

    // ── Empty ────────────────────────────────────────────────────────────
    shot(
      'empty_today',
      world: () =>
          ScreenWorld.couple()
            ..today.payload = Showcase.todayPayload(noItem: true),
      at: Routes.today,
      devices: iphone,
    );
    shot(
      'empty_open_questions',
      world: () => ScreenWorld.couple()..answers.open = [],
      at: Routes.open,
      devices: iphone,
    );
    shot(
      'empty_saved_ideas',
      world: () => ScreenWorld.couple()..ideas.saved.clear(),
      at: Routes.dateIdeas,
      act: (s) => s.tap(find.textContaining(s.t.ideasSavedFilter).first),
      devices: iphone,
    );
    shot(
      'empty_dates',
      world: () => ScreenWorld.couple()..dates.dates.clear(),
      at: Routes.importantDates,
      devices: iphone,
    );
    shot(
      'empty_us_new_couple',
      world: () {
        final world = ScreenWorld(session: Showcase.newCouple());
        world.us.rows.clear();
        return world;
      },
      at: Routes.us,
      devices: iphone,
    );

    // ── Offline ──────────────────────────────────────────────────────────
    shot(
      'offline_today',
      note: 'Offline banner over the cached Today.',
      world: () {
        final world = ScreenWorld.couple()..online = false;
        world.today
          ..cache = Showcase.todayPayload(openCount: 2)
          ..error = const OfflineFailure();
        return world;
      },
      at: Routes.today,
      devices: iphone,
    );
    shot(
      'offline_answer_queued',
      note: 'An answer written offline, waiting for the network.',
      world: () {
        final world = ScreenWorld.couple()..online = false;
        return world
          ..queueAnswer(Showcase.dailyItemId, {'text': Showcase.myAnswer});
      },
      at: Routes.answer(Showcase.dailyItemId),
      devices: iphone,
    );

    // ── Toasts ───────────────────────────────────────────────────────────
    shot(
      'toast_invite_cancelled',
      world: ScreenWorld.solo,
      at: Routes.connect,
      act: (s) async {
        await s.tapText(s.t.connectCancelInvite);
        await s.tapText(s.t.connectCancelInvite, last: true, settle: false);
      },
      devices: iphone,
    );
    shot(
      'toast_export_ready',
      world: ScreenWorld.couple,
      at: Routes.settings,
      act: (s) => s.tapText(s.t.settingsExport, settle: false),
      devices: iphone,
    );
    shot(
      'toast_memory_saved',
      note: 'A new memory saved: back on Biz with a success toast.',
      // The fakes answer instantly: the save lands before a `saving` frame
      // is built, and the editor still leaves without the discard dialog.
      world: () => ScreenWorld.couple()..pickPhotos(['beach.jpg']),
      at: Routes.newMemory,
      act: (s) async {
        await s.tapLabel(s.t.memoryAddPhoto);
        await s.type(
          'Sahilde kahvaltı',
          field: find.byType(EditableText).first,
        );
        await s.tapText(s.t.memorySave, settle: false);
        await s.pump();
        await s.pump(const Duration(milliseconds: 500));
      },
      devices: iphone,
    );
    shot(
      'feedback_code_copied',
      note: 'Invite link copied: the field confirms in place.',
      world: () => ScreenWorld.fresh()..onboardingAt(2),
      at: Routes.onboarding,
      act: (s) =>
          s.tap(find.bySemanticsLabel(s.t.connectCopyLink), settle: false),
      devices: iphone,
    );
  });
}
