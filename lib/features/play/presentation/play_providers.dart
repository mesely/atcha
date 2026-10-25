import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/analytics/analytics.dart';
import '../../../core/realtime/couple_pulse.dart';
import '../../../core/time/clock.dart';
import '../../guides/presentation/guide_providers.dart';
import '../../premium/data/entitlement_repository.dart';
import '../../question/data/answer_outbox.dart';
import '../../question/domain/activity_item.dart';
import '../../session/presentation/session_controller.dart';
import '../data/play_repository.dart';
import '../domain/game_session.dart';
import '../domain/play_catalog.dart';
import '../domain/together.dart';

/// The Play catalog. Re-read when the couple, its flirty consent or its
/// premium state changes, so a purchase or a mutual opt-in shows at once.
final playCatalogProvider = FutureProvider.autoDispose<PlayCatalog>((
  ref,
) async {
  ref.watch(sessionProvider.select((s) => s.value?.couple?.id));
  ref.watch(sessionProvider.select((s) => s.value?.couple?.flirtyEnabled));
  ref.watch(isPremiumProvider);
  return ref.watch(playRepositoryProvider).fetchCatalog();
});

/// Rounds of the current couple (Play tab). Invalidate after starting one.
final playSessionsProvider = FutureProvider.autoDispose<List<SessionSummary>>((
  ref,
) async {
  final couple = ref.watch(sessionProvider.select((s) => s.value?.couple));
  if (couple == null || !couple.isConnected) return const [];
  // The partner started, answered or finished a round: read again.
  ref.watch(pulseProvider(PulseTopic.sessions));
  return ref.watch(playRepositoryProvider).listSessions();
});

/// Keşfet's "Birlikte devam edin": open optional rounds and guides, your
/// move first. Empty (the section hides) when nothing is open or while the
/// lists load.
final togetherProvider = Provider.autoDispose<List<TogetherActivity>>((ref) {
  final rounds = ref.watch(playSessionsProvider).value ?? const [];
  final guides = ref.watch(guideSessionsProvider).value ?? const [];
  return togetherActivities(
    rounds: rounds,
    guides: guides,
    catalog: ref.watch(playCatalogProvider).value,
    now: ref.watch(clockProvider)(),
  );
});

/// Everything the round screen shows. Answers are present only as the
/// server returned them: your own always, your partner's after the reveal.
@immutable
class GameRoundData {
  const GameRoundData({
    required this.session,
    required this.userId,
    this.answers = const {},
    this.sent = const {},
    this.pending = const {},
  });

  final GameSession session;
  final String userId;

  /// Rows of `answers`, keyed by item id, then user id.
  final Map<String, Map<String, AnswerRecord>> answers;

  /// Items whose answer left this device (queued or delivered).
  final Set<String> sent;

  /// Items whose answer is still on its way (not yet delivered).
  final Set<String> pending;

  SessionPhase get phase => sessionPhase(session, sent);

  AnswerRecord? mine(String itemId) => answers[itemId]?[userId];

  AnswerRecord? partner(String itemId) {
    for (final e in (answers[itemId] ?? const {}).entries) {
      if (e.key != userId) return e.value;
    }
    return null;
  }

  GameRoundData copyWith({
    GameSession? session,
    Map<String, Map<String, AnswerRecord>>? answers,
    Set<String>? sent,
    Set<String>? pending,
  }) => GameRoundData(
    session: session ?? this.session,
    userId: userId,
    answers: answers ?? this.answers,
    sent: sent ?? this.sent,
    pending: pending ?? this.pending,
  );
}

final gameRoundProvider = AsyncNotifierProvider.autoDispose
    .family<GameRoundController, GameRoundData, String>(
      GameRoundController.new,
      retry: (_, _) => null,
    );

/// Loads one round, sends its answers through the outbox and follows it to
/// the results.
class GameRoundController extends AsyncNotifier<GameRoundData> {
  GameRoundController(this.activityId);

  final String activityId;

  PlayRepository get _repo => ref.read(playRepositoryProvider);
  final _subscriptions = <StreamSubscription<Object?>>[];
  bool _completionTracked = false;

  @override
  Future<GameRoundData> build() async {
    // The partner answered or the answers opened: re-read in place, live.
    for (final topic in [PulseTopic.sessions, PulseTopic.today]) {
      ref.listen(pulseProvider(topic), (_, _) => unawaited(refresh()));
    }
    ref.onDispose(() {
      for (final s in _subscriptions) {
        unawaited(s.cancel());
      }
      _subscriptions.clear();
    });
    final userId =
        await ref.watch(sessionProvider.selectAsync((s) => s?.userId)) ?? '';
    final session = await _repo.fetchSession(activityId);
    final answerRows = await _repo.fetchAnswers(
      session.items.where((i) => i.status.myAnswered).map((i) => i.id).toList(),
    );
    final answers = <String, Map<String, AnswerRecord>>{};
    for (final a in answerRows) {
      (answers[a.itemId] ??= {})[a.userId] = a;
    }
    final outbox = ref.read(answerOutboxProvider);
    // Answers queued before a restart still count as given.
    final sent = <String>{};
    final pending = <String>{};
    for (final item in session.items) {
      final p = outbox.pendingFor(item.id);
      if (p != null && !p.failed) {
        sent.add(item.id);
        if (!p.delivered) pending.add(item.id);
        _follow(item.id);
      }
    }
    final data = GameRoundData(
      session: session,
      answers: answers,
      userId: userId,
      sent: sent,
      pending: pending,
    );
    _completionTracked = data.phase == SessionPhase.results;
    return data;
  }

  /// Re-reads the round. Keeps what is on screen when the network fails.
  Future<void> refresh() async {
    final current = state.value;
    if (current == null) {
      ref.invalidateSelf();
      return;
    }
    try {
      final session = await _repo.fetchSession(activityId);
      final next = (state.value ?? current).copyWith(session: session);
      if (!ref.mounted) return;
      state = AsyncData(next);
      _trackCompletion(current, next);
    } on Object {
      // Stale but usable; the next refresh catches up.
    }
  }

  /// Queues your answer for [item]. Returns at once: the round moves on
  /// while the outbox delivers, offline included.
  ///
  /// [note] (1.0.9) is the optional context, sealed with the answer; null
  /// keeps a note already on the server.
  Future<void> submit(
    ActivityItem item,
    AnswerValue value, {
    String? note,
  }) async {
    final current = state.value;
    if (current == null || item.status.revealed) return;
    final sent = {...current.sent, item.id};
    state = AsyncData(
      current.copyWith(sent: sent, pending: {...current.pending, item.id}),
    );
    await ref
        .read(answerOutboxProvider)
        .submit(itemId: item.id, value: value, note: note);
    if (note != null && note.trim().isNotEmpty) {
      unawaited(
        ref
            .read(analyticsProvider)
            .track(
              AnalyticsEvent.answerNoteAdded,
              props: {AnalyticsProp.format: item.format.name},
            ),
      );
    }
    final slot = current.session.dailySlot;
    if (slot != null &&
        current.session.items.every((i) => sent.contains(i.id))) {
      unawaited(
        ref
            .read(analyticsProvider)
            .track(
              slot == 'quiz'
                  ? AnalyticsEvent.todayQuizCompleted
                  : AnalyticsEvent.todayGameCompleted,
              props: {
                AnalyticsProp.gameType: current.session.gameTypeId,
                AnalyticsProp.packId: current.session.packId,
                AnalyticsProp.slot: slot,
              },
            ),
      );
    }
    unawaited(
      ref
          .read(analyticsProvider)
          .track(
            AnalyticsEvent.activityAnswered,
            props: {
              AnalyticsProp.format: item.format.name,
              AnalyticsProp.gameType: current.session.gameTypeId,
            },
          ),
    );
    _follow(item.id);
  }

  /// Watches one item's outbox entry: refused → the item is answerable
  /// again. Delivery needs no round trip until the last answer is in: then
  /// one refresh moves the round on to its result.
  void _follow(String itemId) {
    final sub = ref.read(answerOutboxProvider).watch(itemId).listen((p) {
      final current = state.value;
      if (p == null || current == null || !ref.mounted) return;
      if (p.delivered && current.pending.contains(itemId)) {
        final pending = {...current.pending}..remove(itemId);
        state = AsyncData(current.copyWith(pending: pending));
        final allSent = current.session.items.every(
          (i) => current.sent.contains(i.id),
        );
        if (pending.isEmpty && allSent) unawaited(refresh());
      } else if (p.failed && !p.failure!.isTransient) {
        state = AsyncData(
          current.copyWith(
            sent: {...current.sent}..remove(itemId),
            pending: {...current.pending}..remove(itemId),
          ),
        );
        unawaited(ref.read(answerOutboxProvider).discard(p));
        unawaited(refresh());
      }
    });
    _subscriptions.add(sub);
  }

  void _trackCompletion(GameRoundData before, GameRoundData after) {
    if (_completionTracked ||
        before.phase == SessionPhase.results ||
        after.phase != SessionPhase.results) {
      return;
    }
    _completionTracked = true;
    unawaited(
      ref
          .read(analyticsProvider)
          .track(
            AnalyticsEvent.gameCompleted,
            props: {
              AnalyticsProp.gameType: after.session.gameTypeId,
              AnalyticsProp.count: after.session.items.length,
            },
          ),
    );
  }
}
