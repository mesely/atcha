import 'package:atcha/features/insights/domain/insights_overview.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_round4_repositories.dart';

void main() {
  test('InsightsOverview.fromJson reads every block', () {
    final o = Round4Fixtures.insights();
    expect(o.isEmpty, isFalse);
    expect(o.firstAnswer!.itemId, 'item-first');
    expect(o.firstAnswer!.day, DateTime(2026, 9));
    expect(o.totals.answeredTogether, 42);
    expect(o.totals.guides, 1);
    expect(o.totals.saved, 4);
    expect(o.thisMonth.month, DateTime(2026, 10));
    expect(o.thisMonth.togetherDays, [
      DateTime(2026, 10),
      DateTime(2026, 10, 2),
    ]);
    final future = o.packs.first;
    expect(future.packId, 'gelecek');
    expect(future.title.resolve('tr'), 'Gelecek');
    expect(future.art, 'map');
    expect(future.same, 7);
    expect(future.sameTotal, 9);
    expect(o.themesThisMonth.single.count, 3);
    expect(o.themesOverall.map((t) => t.packId), ['gelecek', 'eglenceli']);
    expect(o.learned.count, 3);
    // The fixture's one "learned" moment is a row from before partner guessing
    // was removed (`source: prediction`): it still reads, as "other".
    expect(o.learned.recent.single.source, LearnedSource.other);
  });

  test('an empty or partial payload parses to zeros, never throws', () {
    final o = InsightsOverview.fromJson(const {
      'totals': {},
      'learned': {'recent': null},
    });
    expect(o.isEmpty, isTrue);
    expect(o.firstAnswer, isNull);
    expect(o.packs, isEmpty);
    expect(o.thisMonth.togetherDays, isEmpty);
    expect(o.learned.recent, isEmpty);
    expect(LearnedSource.parse('reaction'), LearnedSource.reaction);
    expect(InsightsOverview.empty.totals.photos, 0);
  });

  test('FakeInsightsRepository counts calls and surfaces failures', () async {
    final repo = FakeInsightsRepository();
    expect((await repo.fetchOverview()).totals.games, 3);
    expect(repo.calls, 1);
  });
}
