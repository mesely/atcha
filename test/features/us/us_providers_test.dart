import 'dart:async';

import 'package:atcha/core/supabase/failure.dart';
import 'package:atcha/features/session/domain/session_snapshot.dart';
import 'package:atcha/features/session/presentation/session_controller.dart';
import 'package:atcha/features/us/data/us_cache.dart';
import 'package:atcha/features/us/domain/milestones.dart';
import 'package:atcha/features/us/domain/timeline_entry.dart';
import 'package:atcha/features/us/domain/timeline_rows.dart';
import 'package:atcha/features/us/presentation/us_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../fakes/fake_us_repository.dart';
import 'us_test_harness.dart';

void main() {
  late FakeUsRepository repo;
  late SharedPreferences prefs;

  Future<ProviderContainer> container({
    SessionSnapshot? session,
    DateTime? now,
  }) async {
    final c = ProviderContainer(
      overrides: usOverrides(
        session: session ?? UsFixtures.richSession(),
        repository: repo,
        prefs: prefs,
        now: now,
      ),
    );
    addTearDown(c.dispose);
    c.listen(usTimelineViewProvider, (_, _) {});
    await c.read(sessionProvider.future);
    return c;
  }

  Future<UsTimelineState> settle(ProviderContainer c) async {
    await c.read(usTimelineProvider.future);
    await pumpEventQueue();
    return c.read(usTimelineProvider).requireValue;
  }

  setUp(() async {
    prefs = await testPrefs();
    repo = FakeUsRepository(
      rows: UsFixtures.richHistory(),
      insights: UsFixtures.insights(),
    );
  });

  test('first page is bounded and cached for this user', () async {
    final c = await container();
    final s = await settle(c);
    expect(s.entries, hasLength(timelinePageSize));
    expect(s.hasMore, isTrue);
    expect(repo.timelineCalls.first, isNull);
    expect(UsCache(prefs).firstPage('u-selman'), hasLength(timelinePageSize));
    expect(UsCache(prefs).firstPage('someone-else'), isNull);
  });

  test('loadMore pages by `at`, once at a time, until the end', () async {
    final c = await container();
    var s = await settle(c);
    final notifier = c.read(usTimelineProvider.notifier);
    final calls = repo.timelineCalls.length;

    // Three calls in the same tick fetch one page.
    await Future.wait([
      notifier.loadMore(),
      notifier.loadMore(),
      notifier.loadMore(),
    ]);
    expect(repo.timelineCalls.length, calls + 1);
    s = c.read(usTimelineProvider).requireValue;
    expect(s.entries, hasLength(2 * timelinePageSize));

    while (s.hasMore) {
      await notifier.loadMore();
      s = c.read(usTimelineProvider).requireValue;
    }
    expect(s.entries, hasLength(repo.rows.length));
    expect(s.entries.map((e) => e.key).toSet(), hasLength(repo.rows.length));
    final ordered = [...s.entries]..sort((a, b) => b.at.compareTo(a.at));
    expect(s.entries.map((e) => e.key), ordered.map((e) => e.key));

    final after = repo.timelineCalls.length;
    await notifier.loadMore();
    expect(repo.timelineCalls.length, after, reason: 'no fetch past the end');
  });

  test('entries sharing one instant across a page boundary are kept', () async {
    final at = DateTime.utc(2026, 10, 1, 12);
    repo = FakeUsRepository(
      rows: [
        for (var i = 0; i < 45; i++)
          {
            ...UsFixtures.memory(
              'm${i.toString().padLeft(2, '0')}',
              DateTime(2026, 10),
              title: 'M$i',
            ),
            'at': at.toIso8601String(),
          },
        UsFixtures.answer('older', DateTime(2026, 9)),
      ],
      insights: UsFixtures.insights(),
    );
    final c = await container();
    await settle(c);
    final notifier = c.read(usTimelineProvider.notifier);
    var s = c.read(usTimelineProvider).requireValue;
    final first = repo.timelineCalls.length;
    while (s.hasMore) {
      await notifier.loadMore();
      s = c.read(usTimelineProvider).requireValue;
    }
    expect(s.entries, hasLength(46));
    expect(s.entries.map((e) => e.id).toSet(), hasLength(46));
    expect(s.entries.last.id, 'older');
    // Exactly one request per page, each continuing after the last row's
    // (at, id): no widened requests, no second "step past" request.
    expect(repo.timelineCalls.length - first, 1);
    expect(repo.timelineCalls.last, at);
    expect(repo.timelineCursorIds.last, 'm29');
  });

  test('the cursor is the last row\'s (at, id)', () async {
    final c = await container();
    final s = await settle(c);
    await c.read(usTimelineProvider.notifier).loadMore();
    expect(repo.timelineCalls.last, s.entries.last.at);
    expect(repo.timelineCursorIds.last, s.entries.last.id);
    expect(repo.timelineCursorIds.first, isNull, reason: 'first page');
  });

  test('a failed page keeps the list and offers a retry', () async {
    final c = await container();
    await settle(c);
    final notifier = c.read(usTimelineProvider.notifier);
    repo.failure = const OfflineFailure();
    await notifier.loadMore();
    var s = c.read(usTimelineProvider).requireValue;
    expect(s.entries, hasLength(timelinePageSize));
    expect(s.loadMoreError, const OfflineFailure());
    expect(s.loadingMore, isFalse);

    repo.failure = null;
    await notifier.loadMore();
    s = c.read(usTimelineProvider).requireValue;
    expect(s.loadMoreError, isNull);
    expect(s.entries, hasLength(2 * timelinePageSize));
  });

  test(
    'offline first load falls back to the cached page, marked stale',
    () async {
      final cached = parseTimelinePage(UsFixtures.richHistory())
        ..sort((a, b) => b.at.compareTo(a.at));
      await UsCache(prefs).saveFirstPage('u-selman', cached.take(5).toList());
      repo.failure = const OfflineFailure();
      final c = await container();
      final s = await settle(c);
      expect(s.stale, isTrue);
      expect(s.entries, hasLength(5));
      expect(s.hasMore, isFalse);
    },
  );

  test('offline first load without a cache is an error', () async {
    repo.failure = const OfflineFailure();
    final c = await container();
    await expectLater(
      c.read(usTimelineProvider.future),
      throwsA(const OfflineFailure()),
    );
    // Retrying once the network is back recovers.
    repo.failure = null;
    c.read(usTimelineProvider.notifier).retry();
    final s = await settle(c);
    expect(s.entries, isNotEmpty);
  });

  test('a failed refresh keeps what is shown and marks it stale', () async {
    final c = await container();
    await settle(c);
    repo.failure = const OfflineFailure();
    await c.read(usTimelineProvider.notifier).refresh();
    final s = c.read(usTimelineProvider).requireValue;
    expect(s.stale, isTrue);
    expect(s.entries, hasLength(timelinePageSize));

    repo.failure = null;
    await c.read(usTimelineProvider.notifier).refresh();
    expect(c.read(usTimelineProvider).requireValue.stale, isFalse);
  });

  test('catalog and insights are read once', () async {
    final c = await container();
    await settle(c);
    await c.read(usInsightsProvider.future);
    await c.read(usCatalogProvider.future);
    await c.read(usTimelineProvider.notifier).loadMore();
    await pumpEventQueue();
    expect(repo.catalogCalls, 1);
    expect(repo.insightsCalls, 1);
  });

  test('insights fall back to the cached month', () async {
    await UsCache(prefs).saveInsights(
      'u-selman',
      await FakeUsRepository(insights: UsFixtures.insights())
          .fetchInsights(DateTime(2026, 10)),
    );
    repo.failure = const OfflineFailure();
    final c = await container();
    final insights = await c.read(usInsightsProvider.future);
    expect(insights?.answeredTogether, 21);
    expect(UsCache(prefs).insights('u-selman', DateTime(2026, 11)), isNull);
  });

  test(
    '"a year ago today" is one small read, skipped for young couples',
    () async {
      final c = await container();
      final found = await c.read(usOnThisDayProvider.future);
      expect(found?.day, DateTime.utc(2025, 10, 24));
      expect(repo.timelineCalls, contains(onThisDayCursor(UsFixtures.today)));

      repo = FakeUsRepository(rows: UsFixtures.richHistory());
      final young = await container(session: UsFixtures.newSession());
      expect(await young.read(usOnThisDayProvider.future), isNull);
      expect(
        repo.timelineCalls,
        isNot(contains(onThisDayCursor(UsFixtures.today))),
      );
    },
  );

  test('the view puts the year-ago quote first, with the accent; "Bu ay" '
      'lives in the insights teaser, not the story', () async {
    final c = await container();
    await settle(c);
    await c.read(usOnThisDayProvider.future);
    await c.read(usInsightsProvider.future);
    await pumpEventQueue();
    final rows = c.read(usTimelineViewProvider).requireValue.rows;
    expect(rows[0], isA<MonthHeaderRow>());
    expect(rows.whereType<InsightsRow>(), isEmpty);
    final milestone = rows[1] as MilestoneRow;
    expect(milestone.milestone.kind, MilestoneKind.onThisDay);
    expect(milestone.accent, isTrue);
    expect(rows.whereType<MilestoneRow>().where((r) => r.accent), hasLength(1));
  });

  test('a slow superseded page does not overwrite a refresh', () async {
    final c = await container();
    await settle(c);
    final notifier = c.read(usTimelineProvider.notifier);
    repo.gate = Completer<void>();
    final more = notifier.loadMore();
    final refresh = notifier.refresh();
    repo.gate!.complete();
    repo.gate = null;
    await Future.wait([more, refresh]);
    final s = c.read(usTimelineProvider).requireValue;
    expect(s.entries, hasLength(timelinePageSize));
    expect(s.loadingMore, isFalse);
  });
}
