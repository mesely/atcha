import 'package:atcha/features/us/data/us_cache.dart';
import 'package:atcha/features/us/domain/timeline_entry.dart';

import '../test/fakes/fake_us_repository.dart';
import 'support/screens.dart';

/// Biz: the couple's space in every life stage, and its loading / error /
/// offline frames.
void main() {
  surface('us', () {
    shot(
      'rich',
      note: '18 months together in ATCHA: header, this month, timeline.',
      world: ScreenWorld.couple,
      at: Routes.us,
    );

    shot(
      'rich_full',
      note: 'Biz from the top, about four screens long.',
      world: ScreenWorld.couple,
      at: Routes.us,
      fullPage: true,
      devices: {'iphone15'},
    );

    shot(
      'rich_timeline',
      note: 'Scrolled to the latest memory (photo cover) in the timeline.',
      world: ScreenWorld.couple,
      at: Routes.us,
      act: (s) => s.scrollTo(find.text('Kaş, ekim sonu.')),
    );

    shot(
      'early',
      note: 'Together since March, in ATCHA since August.',
      world: () {
        final world = ScreenWorld(session: Showcase.earlyCouple());
        world.us.rows
          ..clear()
          ..addAll(UsFixtures.earlyHistory());
        world.us.insights = UsFixtures.insights(
          answered: 6,
          memories: 0,
          games: 0,
          topPack: null,
          sameTotal: 0,
          same: 0,
          surprises: 0,
          totalAnswered: 20,
        );
        return world;
      },
      at: Routes.us,
    );

    shot(
      'new_couple',
      note: 'Linked this morning, nothing logged yet.',
      world: () {
        final world = ScreenWorld(session: Showcase.newCouple());
        world.us.rows.clear();
        world.us.insights = UsFixtures.emptyInsights();
        return world;
      },
      at: Routes.us,
    );

    shot(
      'solo',
      note: 'No partner yet.',
      world: ScreenWorld.solo,
      at: Routes.us,
    );

    shot(
      'loading',
      note: 'First load.',
      world: () => ScreenWorld.couple()..us.gate = Completer<void>(),
      at: Routes.us,
    );

    shot(
      'error',
      note: 'The timeline failed and nothing is cached.',
      world: () => ScreenWorld.couple()..us.failure = const OfflineFailure(),
      at: Routes.us,
    );

    shot(
      'offline',
      note: 'Offline: the cached first page.',
      world: () {
        final world = ScreenWorld.couple()
          ..online = false
          ..us.failure = const OfflineFailure()
          ..memories.offline = true;
        final cached = parseTimelinePage(Showcase.richHistory())
          ..sort((a, b) => b.at.compareTo(a.at));
        world.beforeLaunch.add(
          (prefs) =>
              UsCache(prefs)
                  .saveFirstPage(Showcase.me, cached.take(30).toList()),
        );
        return world;
      },
      at: Routes.us,
    );
  });
}
