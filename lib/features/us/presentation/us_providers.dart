import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/supabase/failure.dart';
import '../../../core/time/clock.dart';
import '../../session/presentation/session_controller.dart';
import '../data/us_cache.dart';
import '../data/us_repository.dart';
import '../domain/calendar.dart';
import '../domain/insight_facts.dart';
import '../domain/milestones.dart';
import '../domain/month_insights.dart';
import '../domain/timeline_entry.dart';
import '../domain/timeline_rows.dart';
import '../domain/us_catalog.dart';

/// Rows per `timeline` request. Bounded so a page is one cheap query.
const timelinePageSize = 30;

/// The server's cap on `p_limit`.
const timelineMaxLimit = 100;

/// Rows read around "a year ago today".
const onThisDayPageSize = 10;

/// These providers surface their own errors (retry button, cached fallback),
/// so Riverpod's automatic retry stays off: it would flicker the screen
/// between loading and error.
Duration? _noRetry(int _, Object _) => null;

/// The signed-in user, or null. Everything in Biz is keyed by it, so a
/// sign-out or account switch rebuilds the space from scratch.
final usUserIdProvider = Provider<String?>(
  (ref) => ref.watch(sessionProvider.select((s) => s.value?.userId)),
);

/// Today's calendar day. Re-read on refresh so the space follows midnight.
final usTodayProvider = Provider<DateTime>(
  (ref) => calendarDay(ref.watch(clockProvider)()),
);

/// Day count and next milestone for the header. Needs no network.
final usCoupleClockProvider = Provider<CoupleClock>((ref) {
  final couple = ref.watch(sessionProvider.select((s) => s.value?.couple));
  return coupleClock(
    today: ref.watch(usTodayProvider),
    relationshipStart: couple?.relationshipStart,
    connectedAt: couple?.connectedAt,
  );
});

@immutable
class UsTimelineState {
  const UsTimelineState({
    this.entries = const [],
    this.hasMore = false,
    this.loadingMore = false,
    this.loadMoreError,
    this.stale = false,
  });

  /// Loaded entries in server order (newest `at` first), no duplicates.
  final List<TimelineEntry> entries;

  /// The last page was full: older entries may exist.
  final bool hasMore;
  final bool loadingMore;

  /// The last "load older" failed; the list stays and offers a retry.
  final AppFailure? loadMoreError;

  /// Showing the cached first page because the network failed.
  final bool stale;

  UsTimelineState copyWith({
    List<TimelineEntry>? entries,
    bool? hasMore,
    bool? loadingMore,
    AppFailure? Function()? loadMoreError,
    bool? stale,
  }) => UsTimelineState(
    entries: entries ?? this.entries,
    hasMore: hasMore ?? this.hasMore,
    loadingMore: loadingMore ?? this.loadingMore,
    loadMoreError: loadMoreError == null ? this.loadMoreError : loadMoreError(),
    stale: stale ?? this.stale,
  );
}

/// The timeline, page by page (keyset pagination on `at`).
final usTimelineProvider =
    AsyncNotifierProvider<UsTimelineController, UsTimelineState>(
      UsTimelineController.new,
      retry: _noRetry,
    );

class UsTimelineController extends AsyncNotifier<UsTimelineState> {
  /// Bumped by every (re)load so a slow, superseded request can't overwrite
  /// newer state.
  int _generation = 0;

  @override
  Future<UsTimelineState> build() async {
    final userId = ref.watch(usUserIdProvider);
    _generation++;
    if (userId == null) return const UsTimelineState();
    final cache = ref.read(usCacheProvider);
    try {
      return (await _fetchFirst(userId))!;
    } on Object catch (e) {
      final cached = cache.firstPage(userId);
      if (cached == null) throw mapError(e);
      return UsTimelineState(
        entries: _dedupe(cached),
        hasMore: cached.length >= timelinePageSize,
        stale: true,
      );
    }
  }

  /// Fetches and caches the first page. Null when [gen] was superseded
  /// meanwhile (a build is never superseded by a refresh: both are fresh).
  Future<UsTimelineState?> _fetchFirst(String userId, [int? gen]) async {
    final page = await ref
        .read(usRepositoryProvider)
        .fetchTimeline(limit: timelinePageSize);
    if (!ref.mounted || (gen != null && gen != _generation)) return null;
    unawaited(ref.read(usCacheProvider).saveFirstPage(userId, page));
    return UsTimelineState(
      entries: _dedupe(page),
      hasMore: page.length >= timelinePageSize,
    );
  }

  /// Loads the next older page. Safe to call repeatedly: it does nothing
  /// while a page is in flight, after the end, or before the first page.
  Future<void> loadMore() async {
    final current = state.value;
    if (current == null ||
        !current.hasMore ||
        current.loadingMore ||
        current.entries.isEmpty) {
      return;
    }
    final gen = _generation;
    state = AsyncData(
      current.copyWith(loadingMore: true, loadMoreError: () => null),
    );
    final repo = ref.read(usRepositoryProvider);
    try {
      final last = current.entries.last.at;
      final known = {for (final e in current.entries) e.key};
      // The server's cursor is `at` alone. Ask from just after the last
      // instant, widened by the rows already shown at that instant, so rows
      // sharing it are neither skipped nor allowed to crowd out the page;
      // then drop the ones already shown.
      final tied = current.entries.where((e) => e.at == last).length;
      final limit = math.min(timelinePageSize + tied, timelineMaxLimit);
      var page = await repo.fetchTimeline(
        before: last.add(const Duration(microseconds: 1)),
        limit: limit,
      );
      var full = page.length >= limit;
      var fresh = [
        for (final e in page)
          if (!known.contains(e.key)) e,
      ];
      if (fresh.isEmpty && full) {
        // More rows share one instant than a request can return: step
        // strictly past it rather than loop.
        page = await repo.fetchTimeline(before: last, limit: timelinePageSize);
        full = page.length >= timelinePageSize;
        fresh = [
          for (final e in page)
            if (!known.contains(e.key)) e,
        ];
      }
      if (!ref.mounted || gen != _generation) return;
      final latest = state.value ?? current;
      state = AsyncData(
        latest.copyWith(
          entries: _dedupe([...latest.entries, ...fresh]),
          hasMore: full && fresh.isNotEmpty,
          loadingMore: false,
        ),
      );
    } on Object catch (e) {
      if (!ref.mounted || gen != _generation) return;
      final latest = state.value ?? current;
      state = AsyncData(
        latest.copyWith(loadingMore: false, loadMoreError: () => mapError(e)),
      );
    }
  }

  /// Pull-to-refresh: reloads the first page (and today's insights) while
  /// the current list stays on screen. A failure keeps the list and marks
  /// it stale instead of replacing it with an error.
  Future<void> refresh() async {
    final userId = ref.read(usUserIdProvider);
    if (userId == null) return;
    final gen = ++_generation;
    ref
      ..invalidate(usTodayProvider)
      ..invalidate(usInsightsProvider)
      ..invalidate(usOnThisDayProvider);
    try {
      final next = await _fetchFirst(userId, gen);
      if (next != null) state = AsyncData(next);
    } on Object catch (e, st) {
      if (!ref.mounted || gen != _generation) return;
      final current = state.value;
      state = current != null
          ? AsyncData(current.copyWith(stale: true))
          : AsyncError(mapError(e), st);
    }
  }

  /// Retry after a failed first load.
  void retry() => ref.invalidateSelf();
}

List<TimelineEntry> _dedupe(List<TimelineEntry> entries) {
  final seen = <String>{};
  return [
    for (final e in entries)
      if (seen.add(e.key)) e,
  ];
}

/// This month's descriptive counts. Falls back to the cached copy offline,
/// and to nothing at all: the "Bu ay" block is optional.
final usInsightsProvider = FutureProvider<MonthInsights?>((ref) async {
  final userId = ref.watch(usUserIdProvider);
  if (userId == null) return null;
  final today = ref.watch(usTodayProvider);
  final cache = ref.read(usCacheProvider);
  try {
    final insights = await ref.read(usRepositoryProvider).fetchInsights(today);
    unawaited(cache.saveInsights(userId, insights));
    return insights;
  } on Object {
    return cache.insights(userId, today);
  }
}, retry: _noRetry);

/// Pack and game titles: one query per table per app session.
final usCatalogProvider = FutureProvider<UsCatalog>((ref) async {
  final cache = ref.read(usCacheProvider);
  try {
    final catalog = await ref.read(usRepositoryProvider).fetchCatalog();
    unawaited(cache.saveCatalog(catalog));
    return catalog;
  } on Object {
    return cache.catalog() ?? UsCatalog.empty;
  }
}, retry: _noRetry);

/// The daily question answered exactly a year ago, if any. One small
/// `timeline` read positioned at that date; skipped for couples who
/// connected less than a year ago.
final usOnThisDayProvider = FutureProvider<AnswerEntry?>((ref) async {
  if (ref.watch(usUserIdProvider) == null) return null;
  final today = ref.watch(usTodayProvider);
  final connectedAt = ref.watch(
    sessionProvider.select((s) => s.value?.couple?.connectedAt),
  );
  final yearAgo = anniversary(today, -1);
  if (connectedAt != null && daysBetween(connectedAt, yearAgo) < 0) {
    return null;
  }
  try {
    final page = await ref
        .read(usRepositoryProvider)
        .fetchTimeline(
          before: onThisDayCursor(today),
          limit: onThisDayPageSize,
        );
    return findOnThisDay(page, today);
  } on Object {
    return null;
  }
}, retry: _noRetry);

/// Everything the timeline list renders, derived once per change.
@immutable
class UsTimelineView {
  const UsTimelineView({
    required this.rows,
    required this.isEmpty,
    required this.hasMore,
    required this.loadingMore,
    required this.stale,
    this.loadMoreError,
  });

  final List<UsRow> rows;

  /// Nothing logged yet (milestones may still be present).
  final bool isEmpty;
  final bool hasMore;
  final bool loadingMore;
  final bool stale;
  final AppFailure? loadMoreError;
}

final usTimelineViewProvider = Provider<AsyncValue<UsTimelineView>>((ref) {
  final timeline = ref.watch(usTimelineProvider);
  final couple = ref.watch(sessionProvider.select((s) => s.value?.couple));
  final today = ref.watch(usTodayProvider);
  final insights = ref.watch(usInsightsProvider).value;
  final catalog = ref.watch(usCatalogProvider).value ?? UsCatalog.empty;
  final onThisDay = ref.watch(usOnThisDayProvider).value;
  return timeline.whenData((t) {
    final milestones = pastMilestones(
      today: today,
      relationshipStart: couple?.relationshipStart,
      connectedAt: couple?.connectedAt,
      entries: t.entries,
      complete: !t.hasMore,
      answeredTogetherTotal: insights?.totals.answeredTogether,
      onThisDay: onThisDay,
    );
    final facts = insights == null
        ? const <InsightFact>[]
        : insightFacts(insights, packTitles: catalog.packs);
    return UsTimelineView(
      rows: buildTimelineRows(
        entries: t.entries,
        milestones: milestones,
        today: today,
        facts: facts,
      ),
      isEmpty: t.entries.isEmpty,
      hasMore: t.hasMore,
      loadingMore: t.loadingMore,
      stale: t.stale,
      loadMoreError: t.loadMoreError,
    );
  });
});
