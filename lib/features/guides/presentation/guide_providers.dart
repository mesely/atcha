import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/analytics/analytics.dart';
import '../../../core/realtime/couple_pulse.dart';
import '../../premium/data/entitlement_repository.dart';
import '../../question/data/answer_outbox.dart';
import '../../question/domain/activity_item.dart';
import '../../session/presentation/session_controller.dart';
import '../data/guides_repository.dart';
import '../domain/guide.dart';

/// The guide catalog (`guide_catalog`). Re-read when the couple, its flirty
/// consent or its premium state changes. Locks are the server's call.
final guideCatalogProvider = FutureProvider.autoDispose<GuideCatalog>((
  ref,
) async {
  ref.watch(sessionProvider.select((s) => s.value?.couple?.id));
  ref.watch(sessionProvider.select((s) => s.value?.couple?.flirtyEnabled));
  ref.watch(isPremiumProvider);
  return ref.watch(guidesRepositoryProvider).fetchCatalog();
});

/// One guide with its steps (`get_guide`): `premium_required` for a locked
/// one, `tone_not_enabled` for flirty without mutual consent.
final guideProvider = FutureProvider.autoDispose.family<Guide, String>((
  ref,
  id,
) {
  ref.watch(isPremiumProvider);
  return ref.watch(guidesRepositoryProvider).fetchGuide(id);
}, retry: (_, _) => null);

/// The couple's guide sessions, in progress first (Play's "Sıra sende").
final guideSessionsProvider =
    FutureProvider.autoDispose<List<GuideSessionSummary>>((ref) async {
      final couple = ref.watch(sessionProvider.select((s) => s.value?.couple));
      if (couple == null || !couple.isConnected) return const [];
      ref.watch(pulseProvider(PulseTopic.sessions));
      return ref.watch(guidesRepositoryProvider).listSessions();
    });

/// Where the couple is in each journey it has open, by guide id: the card's
/// "Devam ediyor 3/7". Empty until the sessions load or without a partner.
final guideProgressProvider =
    Provider.autoDispose<Map<String, JourneyProgress>>((ref) {
      final guides = ref.watch(guideCatalogProvider).value?.guides ?? const [];
      final sessions = ref.watch(guideSessionsProvider).value ?? const [];
      return {
        for (final g in guides)
          if (g.activeSessionId != null)
            for (final s in sessions)
              if (s.id == g.activeSessionId && !s.completed)
                g.id: JourneyProgress.of(s),
      };
    });

/// A started guide as the step player shows it.
@immutable
class GuideRun {
  const GuideRun({
    required this.session,
    this.sent = const {},
    this.pending = const {},
  });

  final GuideSession session;

  /// Answer items whose answer left this device (queued or delivered).
  final Set<String> sent;

  /// Answer items whose answer is still on its way.
  final Set<String> pending;

  List<GuideStep> get steps => session.steps;

  ActivityItem? itemFor(AnswerStep step) => session.itemFor(step);

  /// You answered [step] (on the server, or queued here).
  bool answered(AnswerStep step) {
    final item = itemFor(step);
    if (item == null) return false;
    return item.status.myAnswered || sent.contains(item.id);
  }

  /// Every answer step is answered by you.
  bool get allMineAnswered => [
    for (final s in steps)
      if (s is AnswerStep) s,
  ].every(answered);

  int get answerTotal => session.session.items.length;

  int get partnerAnswered => session.session.partnerAnsweredCount;

  int get revealedCount => session.session.items
      .where((i) => i.status.revealed || i.status.bothAnswered)
      .length;

  bool get completed =>
      session.completed || (answerTotal > 0 && revealedCount == answerTotal);

  /// Where to resume: the first answer step you haven't answered, else the
  /// end (the completion page).
  int get resumeIndex {
    final anyAnswered = steps.whereType<AnswerStep>().any(answered);
    if (!anyAnswered) return 0;
    for (final (i, s) in steps.indexed) {
      if (s is AnswerStep && !answered(s)) return i;
    }
    return steps.length;
  }

  GuideRun copyWith({
    GuideSession? session,
    Set<String>? sent,
    Set<String>? pending,
  }) => GuideRun(
    session: session ?? this.session,
    sent: sent ?? this.sent,
    pending: pending ?? this.pending,
  );
}

final guideRunProvider = AsyncNotifierProvider.autoDispose
    .family<GuideRunController, GuideRun, String>(
      GuideRunController.new,
      retry: (_, _) => null,
    );

/// Loads a started guide and sends its answers through the outbox, exactly
/// like a game round: the player moves on at once, offline included, and a
/// refused answer makes the step answerable again. Reveal, reactions and
/// saving are the item-level flows (`answerControllerProvider`).
class GuideRunController extends AsyncNotifier<GuideRun> {
  GuideRunController(this.activityId);

  final String activityId;

  GuidesRepository get _repo => ref.read(guidesRepositoryProvider);
  final _subscriptions = <StreamSubscription<Object?>>[];
  bool _completionTracked = false;

  @override
  Future<GuideRun> build() async {
    // The partner answered or the answers opened: re-read in place, live.
    ref.listen(
      pulseProvider(PulseTopic.sessions),
      (_, _) => unawaited(refresh()),
    );
    ref.onDispose(() {
      for (final s in _subscriptions) {
        unawaited(s.cancel());
      }
      _subscriptions.clear();
    });
    final session = await _repo.fetchSession(activityId);
    final outbox = ref.read(answerOutboxProvider);
    // Answers queued before a restart still count as given.
    final sent = <String>{};
    final pending = <String>{};
    for (final item in session.session.items) {
      final p = outbox.pendingFor(item.id);
      if (p != null && !p.failed) {
        sent.add(item.id);
        if (!p.delivered) pending.add(item.id);
        _follow(item.id);
      }
    }
    final run = GuideRun(session: session, sent: sent, pending: pending);
    _completionTracked = run.completed;
    return run;
  }

  /// Re-reads the session. Keeps what is on screen when the network fails.
  Future<void> refresh() async {
    final current = state.value;
    if (current == null) {
      ref.invalidateSelf();
      return;
    }
    try {
      final session = await _repo.fetchSession(activityId);
      if (!ref.mounted) return;
      final next = (state.value ?? current).copyWith(session: session);
      state = AsyncData(next);
      _trackCompletion(next);
    } on Object {
      // Stale but usable; the next refresh catches up.
    }
  }

  /// Queues your answer for [item]. Returns at once.
  Future<void> submit(ActivityItem item, AnswerValue value) async {
    final current = state.value;
    if (current == null || current.sent.contains(item.id)) return;
    state = AsyncData(
      current.copyWith(
        sent: {...current.sent, item.id},
        pending: {...current.pending, item.id},
      ),
    );
    await ref.read(answerOutboxProvider).submit(itemId: item.id, value: value);
    unawaited(
      ref
          .read(analyticsProvider)
          .track(
            AnalyticsEvent.activityAnswered,
            props: {
              AnalyticsProp.format: item.format.name,
              AnalyticsProp.guideId: current.session.guideId,
            },
          ),
    );
    _follow(item.id);
  }

  void _follow(String itemId) {
    final sub = ref.read(answerOutboxProvider).watch(itemId).listen((p) {
      final current = state.value;
      if (p == null || current == null || !ref.mounted) return;
      if (p.delivered && current.pending.contains(itemId)) {
        state = AsyncData(
          current.copyWith(pending: {...current.pending}..remove(itemId)),
        );
        unawaited(refresh());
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

  void _trackCompletion(GuideRun run) {
    if (_completionTracked || !run.completed) return;
    _completionTracked = true;
    unawaited(
      ref
          .read(analyticsProvider)
          .track(
            AnalyticsEvent.guideCompleted,
            props: {AnalyticsProp.guideId: run.session.guideId},
          ),
    );
  }
}
