import 'support/play_world.dart';
import 'support/screens.dart';

/// Oyna: the hub, a game's detail with its packs, themes. Rounds are in
/// rounds_screens_test.dart, guides in guides_screens_test.dart, date
/// ideas in ideas_screens_test.dart.
void main() {
  ScreenWorld couple() => ScreenWorld.couple()..seedPlay();
  ScreenWorld premium() => ScreenWorld.couple()
    ..premium()
    ..seedPlay(premium: true);

  surface('play', () {
    shot(
      'home_free',
      note: 'Free couple: your turn, featured game, families, shelves.',
      world: couple,
      at: Routes.play,
    );

    shot(
      'home_free_full',
      note: 'The whole Play tab, free couple.',
      world: couple,
      at: Routes.play,
      fullPage: true,
      devices: {'iphone15'},
    );

    shot(
      'home_your_turn',
      note: 'A round and a guide wait for you.',
      world: () => couple()
        ..guides.summaries = [
          PlayShowcase.guideSummary('g_ilk_zamanlar', myAnswered: 1),
        ],
      at: Routes.play,
    );

    shot(
      'home_premium_full',
      note: 'Premium couple: nothing locked.',
      world: premium,
      at: Routes.play,
      fullPage: true,
      devices: {'iphone15'},
    );

    shot(
      'home_solo',
      note: 'No partner yet: the invitation, then themes, guides, ideas.',
      world: () => ScreenWorld.solo()..seedPlay(),
      at: Routes.play,
    );

    shot(
      'home_no_rounds',
      note: 'Connected, nothing waiting: the hero leads.',
      world: () => couple()..play.summaries = [],
      at: Routes.play,
    );

    shot(
      'home_loading',
      note: 'Catalog loading.',
      world: () => couple()..play.gate = Completer<void>(),
      at: Routes.play,
    );

    shot(
      'home_error',
      note: 'Catalog failed to load.',
      world: () => couple()..play.catalogFailure = const OfflineFailure(),
      at: Routes.play,
    );

    shot(
      'game_predict_free',
      note: 'Game detail: the family stage, how it works, packs as art.',
      world: couple,
      at: Routes.game('predict'),
    );

    shot(
      'game_predict_free_full',
      note: 'Game detail, every pack (premium ones locked).',
      world: couple,
      at: Routes.game('predict'),
      fullPage: true,
      devices: {'iphone15'},
    );

    shot(
      'game_predict_topics',
      note: 'Game detail with the topic choice open: medallions, one chosen.',
      world: couple,
      at: Routes.game('predict'),
      act: (s) => s.tapText(s.t.gameThemeOptional),
      devices: {'iphone15'},
      fullPage: true,
    );

    shot(
      'game_predict_premium',
      note: 'Game detail for a premium couple.',
      world: premium,
      at: Routes.game('predict'),
    );

    shot(
      'game_free_limit',
      note: 'Start refused: today’s free rounds are used up, said kindly.',
      world: () => couple()
        ..play.startFailure = const BackendFailure(
          BackendCode.freeLimitReached,
        ),
      at: Routes.game('predict'),
      act: (s) => s.tapText(s.t.gameStartMixed),
    );

    shot(
      'game_red_green',
      note: 'Another family: Kırmızı Bayrak / Yeşil Bayrak.',
      world: couple,
      at: Routes.game('red_green'),
    );

    shot(
      'game_solo',
      note: 'Game detail without a partner: invite first.',
      world: () => ScreenWorld.solo()..seedPlay(),
      at: Routes.game('who_more'),
    );

    shot(
      'themes',
      note: 'Every theme, grouped by tone.',
      world: couple,
      at: Routes.themes,
    );

    shot(
      'themes_full',
      note: 'Every theme, the whole page.',
      world: couple,
      at: Routes.themes,
      fullPage: true,
      devices: {'iphone15'},
    );

    shot(
      'theme_open',
      note: 'An open theme: play it as any family, its guides.',
      world: couple,
      at: Routes.theme('romantik'),
    );

    shot(
      'theme_open_full',
      note: 'An open theme, the whole page.',
      world: couple,
      at: Routes.theme('romantik'),
      fullPage: true,
      devices: {'iphone15'},
    );

    shot(
      'theme_locked',
      note: 'A premium theme for a free couple.',
      world: couple,
      at: Routes.theme('para'),
    );

    shot(
      'theme_free_limit',
      note: 'Starting from a theme when today’s free rounds are used up.',
      world: () => couple()
        ..play.startFailure = const BackendFailure(
          BackendCode.freeLimitReached,
        ),
      at: Routes.theme('romantik'),
      act: (s) => s.tapText('Hangimiz Daha...?'),
    );
  });
}
