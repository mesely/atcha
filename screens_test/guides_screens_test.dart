import 'support/play_world.dart';
import 'support/screens.dart';

/// Rehberler: the catalog, a guide's intro (free, locked, continuing,
/// flirty without consent) and the step player in every state.
void main() {
  ScreenWorld couple() => ScreenWorld.couple()..seedPlay();
  const guide = 'g_gunun_sonunda';
  const act = 'guide-act-1';

  /// `g_gunun_sonunda`: read (0), together with a timer (1), scale (2),
  /// text (3).
  ScreenWorld started({
    Set<int> mine = const {},
    Set<int> partner = const {},
    Set<int> opened = const {},
  }) => couple()
    ..startedGuide(
      guide,
      activityId: act,
      mine: mine,
      partner: partner,
      opened: opened,
      myAnswers: {
        if (mine.contains(2)) 2: {'scale': 4},
        if (mine.contains(3))
          3: {
            'text': 'Akşam yürüyüşünde elimi tutman. Küçük ama bütün günü toparladı.',
          },
      },
      partnerAnswers: {
        if (partner.contains(2)) 2: {'scale': 3},
        if (partner.contains(3))
          3: {
            'text': 'Sabah kahvemi hazırlamışsın. Uyanır uyanmaz gülümsedim.',
          },
      },
    );

  surface('guides', () {
    shot(
      'catalog',
      note: 'Every guide: the featured one on paper, then by category.',
      world: couple,
      at: Routes.guides,
    );

    shot(
      'catalog_full',
      note: 'Every guide, the whole page (free couple).',
      world: couple,
      at: Routes.guides,
      fullPage: true,
      devices: {'iphone15'},
    );

    shot(
      'catalog_continue',
      note: 'A guide in progress leads the page.',
      world: () =>
          couple()
            ..guides.catalog = PlayShowcase.guideCatalog(active: {guide: act}),
      at: Routes.guides,
    );

    shot(
      'intro_free',
      note: 'An open guide: intro, steps preview, start.',
      world: couple,
      at: Routes.guide(guide),
    );

    shot(
      'intro_free_full',
      note: 'An open guide, the whole page.',
      world: couple,
      at: Routes.guide(guide),
      fullPage: true,
      devices: {'iphone15'},
    );

    shot(
      'intro_locked',
      note: 'A premium guide for a free couple: the teaser and unlock.',
      world: couple,
      at: Routes.guide('g_tartismadan_sonra'),
    );

    shot(
      'intro_tone',
      note: 'A flirty guide before both opted in.',
      world: () => couple()
        ..guides.guideFailures['g_yavas_bir_aksam'] = const BackendFailure(
          BackendCode.toneNotEnabled,
        ),
      at: Routes.guide('g_yavas_bir_aksam'),
    );

    shot(
      'session_read',
      note: 'Step 1: a read step on paper.',
      world: started,
      at: Routes.guideSession(act),
      stack: [Routes.play, Routes.guide(guide), Routes.guideSession(act)],
    );

    shot(
      'session_together_timer',
      note: 'Step 2: together, with the gentle timer running.',
      world: started,
      at: Routes.guideSession(act),
      act: (s) async {
        await s.tapText(s.t.guideNext);
        await s.tapText(s.t.guideTimerStart);
      },
    );

    shot(
      'session_answer',
      note: 'Step 3: your private answer (a scale).',
      world: started,
      at: Routes.guideSession(act),
      act: (s) async {
        await s.tapText(s.t.guideNext);
        await s.tapText(s.t.guideNext);
      },
    );

    shot(
      'session_sealed',
      note: 'Your answer sealed; Emre hasn’t answered yet.',
      world: () => started(mine: {2, 3}),
      at: Routes.guideSession(act),
      act: (s) => s.tapLabel(s.t.commonBack),
    );

    shot(
      'session_waiting',
      note: 'Your part done, waiting for Emre.',
      world: () => started(mine: {2, 3}, partner: {2}, opened: {2}),
      at: Routes.guideSession(act),
    );

    shot(
      'session_ready',
      note: 'Both answered: open together.',
      world: () => started(mine: {2, 3}, partner: {2, 3}, opened: {2}),
      at: Routes.guideSession(act),
      act: (s) => s.tapLabel(s.t.commonBack),
    );

    shot(
      'session_revealed',
      note: 'Both answers, reactions and save.',
      world: () => started(mine: {2, 3}, partner: {2, 3}, opened: {2, 3}),
      at: Routes.guideSession(act),
      act: (s) => s.tapLabel(s.t.commonBack),
    );

    shot(
      'session_completed',
      note: 'Every answer revealed: the completion moment.',
      world: () => started(mine: {2, 3}, partner: {2, 3}, opened: {2, 3}),
      at: Routes.guideSession(act),
    );

    shot(
      'session_not_found',
      note: 'A link to a guide session that isn’t yours.',
      world: couple,
      at: Routes.guideSession('nope'),
    );
  });
}
