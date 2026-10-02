import 'package:atcha/features/us/data/us_cache.dart';
import 'package:atcha/features/us/domain/timeline_entry.dart';

import '../test/fakes/biz_fixtures.dart';
import '../test/fakes/fake_us_repository.dart';
import 'support/screens.dart';

/// The 18-month couple with their insights and saved answers.
ScreenWorld _rich() => ScreenWorld.couple()
  ..insights.overview = BizFixtures.richOverview()
  ..saved.items = BizFixtures.savedItems();

/// Linked two weeks ago, no start date: a few answers, one memory.
ScreenWorld _twoWeeks() {
  final world = ScreenWorld(
    session: Showcase.connected(
      keepStart: false,
      connectedAt: DateTime(2026, 10, 10, 21),
    ),
  );
  world.us.rows
    ..clear()
    ..addAll([
      for (final (i, d) in const [10, 12, 15, 17, 18, 21, 23].indexed)
        UsFixtures.answer(
          't$i',
          DateTime(2026, 10, d),
          prompt: UsFixtures.prompts[(i * 3) % UsFixtures.prompts.length],
          tone: i.isEven ? 'light' : 'deep',
        ),
      UsFixtures.memory(
        'tm1',
        DateTime(2026, 10, 19),
        title: 'İlk kahvaltımız',
        location: 'Cihangir',
        category: 'date',
        photos: 2,
      ),
      UsFixtures.game('tg1', DateTime(2026, 10, 20), type: 'this_or_that'),
    ]);
  world.us.insights = UsFixtures.insights(
    answered: 12,
    games: 1,
    topPack: null,
    sameTotal: 0,
    same: 0,
    surprises: 0,
    totalAnswered: 12,
  );
  world.insights.overview = BizFixtures.sparseOverview();
  world.saved.items = [];
  world.dates.dates.removeWhere((d) => d.kind.name != 'birthday');
  return world;
}

/// Biz in every life stage, with its loading / error / offline frames;
/// then the insights and the saved answers it leads to.
void main() {
  surface('us', () {
    shot(
      'rich',
      note: '18 months together: hero, coming up, memories, notes, saved.',
      world: _rich,
      at: Routes.us,
    );

    shot(
      'rich_full',
      note: 'Biz from the top, the whole editorial page.',
      world: _rich,
      at: Routes.us,
      fullPage: true,
      devices: {'iphone15'},
    );

    shot(
      'rich_sections',
      note: 'Scrolled to the memories mosaic and the notes.',
      world: _rich,
      at: Routes.us,
      act: (s) => s.scrollTo(find.text('Sizden notlar').first),
    );

    shot(
      'rich_timeline',
      note: 'Hikâyemiz: a saved reveal, your question, a memory, a guide.',
      world: _rich,
      at: Routes.us,
      act: (s) => s.scrollTo(find.text('Hikâyemiz')),
    );

    shot(
      'early',
      note: 'Linked two weeks ago: a handful of answers and one memory.',
      world: _twoWeeks,
      at: Routes.us,
      fullPage: true,
      devices: {'iphone15'},
    );

    shot(
      'early_screen',
      note: 'Linked two weeks ago, first screen.',
      world: _twoWeeks,
      at: Routes.us,
      devices: {'android_small'},
    );

    shot(
      'early_months',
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
        world.insights.overview = BizFixtures.sparseOverview();
        return world;
      },
      at: Routes.us,
      act: (s) => s.scrollTo(find.text('Hikâyemiz')),
      devices: {'iphone15'},
    );

    shot(
      'new_couple',
      note: 'Linked this morning, nothing logged yet: every section invites.',
      world: () {
        final world = ScreenWorld(session: Showcase.newCouple());
        world.us.rows.clear();
        world.us.insights = UsFixtures.emptyInsights();
        world.insights.overview = BizFixtures.sparseOverview();
        world.saved.items = [];
        world.dates.dates.clear();
        return world;
      },
      at: Routes.us,
      fullPage: true,
      devices: {'iphone15'},
    );

    shot(
      'new_couple_screen',
      note: 'Linked this morning, first screen.',
      world: () {
        final world = ScreenWorld(session: Showcase.newCouple());
        world.us.rows.clear();
        world.us.insights = UsFixtures.emptyInsights();
        world.saved.items = [];
        world.dates.dates.clear();
        return world;
      },
      at: Routes.us,
      devices: {'android_small'},
    );

    shot(
      'solo',
      note: 'No partner yet: the invitation, then dates and memories.',
      world: ScreenWorld.solo,
      at: Routes.us,
      fullPage: true,
      devices: {'iphone15'},
    );

    shot(
      'solo_screen',
      note: 'No partner yet, first screen.',
      world: ScreenWorld.solo,
      at: Routes.us,
      devices: {'android_small'},
    );

    shot(
      'loading',
      note: 'First load.',
      world: () => _rich()..us.gate = Completer<void>(),
      at: Routes.us,
      act: (s) => s.scrollTo(find.text('Anılar')),
    );

    shot(
      'error',
      note: 'The timeline failed and nothing is cached.',
      world: () => _rich()..us.failure = const OfflineFailure(),
      at: Routes.us,
      act: (s) => s.scrollTo(find.text('Hikâyemiz')),
    );

    shot(
      'offline',
      note: 'Offline: the cached first page.',
      world: () {
        final world = _rich()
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

    // ── Sizden notlar (insights) ──

    shot(
      'insights_rich',
      note: '18 months: totals, this month, themes, alike, learned, first.',
      world: _rich,
      at: Routes.insights,
    );

    shot(
      'insights_rich_full',
      note: 'The whole insights page.',
      world: _rich,
      at: Routes.insights,
      fullPage: true,
      devices: {'iphone15'},
    );

    shot(
      'insights_sparse',
      note: 'Three answers in: not enough yet.',
      world: () => _rich()..insights.overview = BizFixtures.sparseOverview(),
      at: Routes.insights,
    );

    shot(
      'insights_loading',
      note: 'First load.',
      world: () => _rich()..insights.gate = Completer<void>(),
      at: Routes.insights,
      devices: {'iphone15'},
    );

    shot(
      'insights_error',
      note: 'insights_overview failed.',
      world: () => _rich()..insights.failure = const OfflineFailure(),
      at: Routes.insights,
      devices: {'iphone15'},
    );

    // ── Kaydedilenler (saved answers) ──

    shot(
      'saved_rich',
      note: 'Three saved reveals: written answers, a pick, a guide step.',
      world: _rich,
      at: Routes.saved,
    );

    shot(
      'saved_undo',
      note: 'One taken out: the undo strip holds its place.',
      world: _rich,
      at: Routes.saved,
      act: (s) => s.tap(find.bySemanticsLabel('Kaydedilenlerden çıkar').first),
      devices: {'iphone15'},
    );

    shot(
      'saved_empty',
      note: 'Nothing saved yet.',
      world: () => _rich()..saved.items = [],
      at: Routes.saved,
    );
  });
}
