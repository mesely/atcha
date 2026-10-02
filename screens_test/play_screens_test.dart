import 'support/screens.dart';

/// Oyna: the tab, a game's detail with its packs, and date ideas. Rounds
/// are in rounds_screens_test.dart.
void main() {
  surface('play', () {
    shot(
      'home_free',
      note: 'Free couple: featured game, rounds in progress, other games.',
      world: ScreenWorld.couple,
      at: Routes.play,
    );

    shot(
      'home_free_full',
      note: 'The whole Play tab, free couple.',
      world: ScreenWorld.couple,
      at: Routes.play,
      fullPage: true,
      devices: {'iphone15'},
    );

    shot(
      'home_premium',
      note: 'Premium couple: nothing locked.',
      world: () => ScreenWorld.couple()..premium(),
      at: Routes.play,
    );

    shot(
      'home_solo',
      note: 'No partner yet.',
      world: ScreenWorld.solo,
      at: Routes.play,
    );

    shot(
      'home_no_rounds',
      note: 'Connected, no rounds started yet.',
      world: () => ScreenWorld.couple()..play.summaries = [],
      at: Routes.play,
    );

    shot(
      'home_loading',
      note: 'Catalog loading.',
      world: () => ScreenWorld.couple()..play.gate = Completer<void>(),
      at: Routes.play,
    );

    shot(
      'home_error',
      note: 'Catalog failed to load.',
      world: () =>
          ScreenWorld.couple()..play.catalogFailure = const OfflineFailure(),
      at: Routes.play,
    );

    shot(
      'game_predict_free',
      note: 'Game detail with the pack picker; premium packs locked.',
      world: ScreenWorld.couple,
      at: Routes.game('predict'),
    );

    shot(
      'game_predict_free_full',
      note: 'Game detail, every pack.',
      world: ScreenWorld.couple,
      at: Routes.game('predict'),
      fullPage: true,
      devices: {'iphone15'},
    );

    shot(
      'game_predict_premium',
      note: 'Game detail for a premium couple.',
      world: () => ScreenWorld.couple()..premium(),
      at: Routes.game('predict'),
    );

    shot(
      'game_free_limit',
      note: 'Start refused: today’s free rounds are used up.',
      world: () => ScreenWorld.couple()
        ..play.startFailure = const BackendFailure(
          BackendCode.freeLimitReached,
        ),
      at: Routes.game('predict'),
      act: (s) => s.tapText(s.t.gameStart),
    );

    shot(
      'game_red_green',
      note: 'Another family: Kırmızı Bayrak / Yeşil Bayrak.',
      world: ScreenWorld.couple,
      at: Routes.game('red_green'),
    );

    shot(
      'game_solo',
      note: 'Game detail without a partner: invite first.',
      world: ScreenWorld.solo,
      at: Routes.game('who_more'),
    );

    shot(
      'ideas_all',
      note: 'Date ideas: every idea a free couple can read, 3 saved.',
      world: ScreenWorld.couple,
      at: Routes.dateIdeas,
    );

    shot(
      'ideas_filtered',
      note: 'Outside + romantic.',
      world: ScreenWorld.couple,
      at: Routes.dateIdeas,
      act: (s) async {
        await s.tapText(s.t.ideasTagDisarida);
        await s.tapText(s.t.ideasTagRomantik);
      },
    );

    shot(
      'ideas_no_match',
      note: 'Filters that match nothing.',
      world: ScreenWorld.couple,
      at: Routes.dateIdeas,
      act: (s) async {
        await s.tapText(s.t.ideasTagUzakMesafe);
        await s.tapText(s.t.ideasTagKisa);
        await s.tapText(s.t.ideasTagYemek);
      },
    );

    shot(
      'ideas_saved',
      note: 'Only the saved ideas.',
      world: ScreenWorld.couple,
      at: Routes.dateIdeas,
      act: (s) => s.tap(find.textContaining(s.t.ideasSavedFilter).first),
    );

    shot(
      'ideas_saved_empty',
      note: 'Nothing saved yet.',
      world: () => ScreenWorld.couple()..ideas.saved.clear(),
      at: Routes.dateIdeas,
      act: (s) => s.tap(find.textContaining(s.t.ideasSavedFilter).first),
    );

    shot(
      'ideas_premium_full',
      note: 'Premium couple: all ideas, about four screens of the list.',
      world: () => ScreenWorld.couple()..premium(),
      at: Routes.dateIdeas,
      fullPage: true,
      devices: {'iphone15'},
    );
  });
}
