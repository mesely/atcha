import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/analytics/analytics.dart';
import '../../session/presentation/session_controller.dart';
import '../data/answer_repository.dart';
import '../domain/activity_item.dart';
import '../domain/item_outcome.dart';

/// Everything the answer screen shows for one item. Partner content is
/// present only when the server returned it (after both answered).
@immutable
class AnswerData {
  const AnswerData({
    required this.item,
    required this.userId,
    this.mine,
    this.partner,
    this.reactions = const [],
    this.outcome,
    this.openedHere = false,
    this.revealing = false,
  });

  final ActivityItem item;
  final String userId;

  /// Your own row (the server always returns it once you answered).
  final AnswerRecord? mine;

  /// Your partner's row; only ever filled by the server after the reveal.
  final AnswerRecord? partner;
  final List<ReactionRecord> reactions;
  final ItemOutcome? outcome;

  /// The reveal played in this session (so it never replays).
  final bool openedHere;

  /// The reveal animation is running.
  final bool revealing;

  ItemStatus get status => item.status;

  ReactionRecord? get myReaction => _reaction(mine: true);
  ReactionRecord? get partnerReaction => _reaction(mine: false);

  ReactionRecord? _reaction({required bool mine}) {
    for (final r in reactions) {
      if ((r.userId == userId) == mine) return r;
    }
    return null;
  }

  AnswerData copyWith({
    ActivityItem? item,
    AnswerRecord? Function()? mine,
    AnswerRecord? Function()? partner,
    List<ReactionRecord>? reactions,
    ItemOutcome? Function()? outcome,
    bool? openedHere,
    bool? revealing,
  }) => AnswerData(
    item: item ?? this.item,
    userId: userId,
    mine: mine == null ? this.mine : mine(),
    partner: partner == null ? this.partner : partner(),
    reactions: reactions ?? this.reactions,
    outcome: outcome == null ? this.outcome : outcome(),
    openedHere: openedHere ?? this.openedHere,
    revealing: revealing ?? this.revealing,
  );
}

final answerControllerProvider = AsyncNotifierProvider.autoDispose
    .family<AnswerController, AnswerData, String>(
      AnswerController.new,
      retry: (_, _) => null,
    );

/// Loads one item and runs its reveal, reactions and prediction verdicts.
/// Answer submission itself goes through the outbox (`AnswerOutbox`).
class AnswerController extends AsyncNotifier<AnswerData> {
  AnswerController(this.itemId);

  final String itemId;

  AnswerRepository get _repo => ref.read(answerRepositoryProvider);

  @override
  Future<AnswerData> build() async {
    // Whose row is whose depends on the user id: wait for the session.
    final userId =
        await ref.watch(sessionProvider.selectAsync((s) => s?.userId)) ?? '';
    final item = await _repo.fetchItem(itemId);
    return _load(AnswerData(item: item, userId: userId));
  }

  /// Fills in the rows the current status allows the server to return.
  Future<AnswerData> _load(AnswerData base) async {
    final status = base.status;
    final revealed = status.revealed || status.bothAnswered;
    var data = base;
    if (status.myAnswered || revealed) {
      data = _withAnswers(data, await _repo.fetchAnswers(itemId));
    }
    if (revealed && (status.myOpened || data.openedHere)) {
      data = await _withAfterReveal(data);
    }
    return data;
  }

  AnswerData _withAnswers(AnswerData data, List<AnswerRecord> rows) {
    AnswerRecord? mine;
    AnswerRecord? partner;
    for (final r in rows) {
      if (r.userId == data.userId) {
        mine = r;
      } else {
        partner = r;
      }
    }
    return data.copyWith(mine: () => mine, partner: () => partner);
  }

  Future<AnswerData> _withAfterReveal(AnswerData data) async {
    final [reactions, outcome] = await Future.wait<Object?>([
      _repo.fetchReactions(itemId),
      _repo.fetchOutcome(itemId),
    ]);
    return data.copyWith(
      reactions: reactions! as List<ReactionRecord>,
      outcome: () => outcome as ItemOutcome?,
    );
  }

  /// Re-reads status (and rows when it changed). Keeps what is on screen
  /// when the network fails; the next refresh catches up.
  Future<void> refresh() async {
    final current = state.value;
    if (current == null) {
      ref.invalidateSelf();
      return;
    }
    try {
      final status = await _repo.fetchStatus(itemId);
      final next = await _load(
        current.copyWith(item: current.item.withStatus(status)),
      );
      if (ref.mounted) state = AsyncData(next);
    } on Object {
      // Stale but usable; status changes arrive on the next refresh.
    }
  }

  /// Makes sure both answers are here before the reveal starts, so the tap
  /// on "Cevapları aç" feels instant. Safe to call early: the server only
  /// returns your partner's row once both answered.
  Future<bool> prepareReveal() async {
    final current = state.value;
    if (current == null) return false;
    if (current.partner != null && current.mine != null) return true;
    try {
      final rows = await _repo.fetchAnswers(itemId);
      if (!ref.mounted) return false;
      final next = _withAnswers(current, rows);
      state = AsyncData(next);
      return next.partner != null && next.mine != null;
    } on Object {
      return false;
    }
  }

  /// Starts the reveal. False when the answers could not be loaded.
  Future<bool> reveal() async {
    if (!await prepareReveal()) return false;
    final current = state.value;
    if (current == null || !ref.mounted) return false;
    state = AsyncData(current.copyWith(openedHere: true, revealing: true));
    return true;
  }

  /// The reveal animation landed: record the opening and load what follows.
  Future<void> revealFinished() async {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(
      current.copyWith(
        revealing: false,
        item: current.item.withStatus(current.status.copyWith(myOpened: true)),
      ),
    );
    unawaited(
      ref
          .read(analyticsProvider)
          .track(
            AnalyticsEvent.revealCompleted,
            props: {AnalyticsProp.format: current.item.format.name},
          ),
    );
    try {
      await _repo.markOpened(itemId);
    } on Object {
      // Opening is bookkeeping; the reveal already happened on screen.
    }
    try {
      final next = await _withAfterReveal(state.value ?? current);
      if (ref.mounted) state = AsyncData(next);
    } on Object {
      // Reactions and outcomes load again on the next refresh.
    }
  }

  /// Sets your reaction optimistically; reverts and rethrows on failure.
  Future<void> react(ReactionKind? kind) {
    final note = state.value?.myReaction?.note;
    return _writeReaction(kind: kind, note: note, track: kind != null);
  }

  /// Saves (or with null/blank, removes) your note, keeping your reaction.
  Future<void> saveNote(String? note) {
    final trimmed = note?.trim();
    return _writeReaction(
      kind: state.value?.myReaction?.kind,
      note: trimmed == null || trimmed.isEmpty ? null : trimmed,
      track: false,
    );
  }

  Future<void> _writeReaction({
    required ReactionKind? kind,
    required String? note,
    required bool track,
  }) async {
    final current = state.value;
    if (current == null) return;
    final others = [
      for (final r in current.reactions)
        if (r.userId != current.userId) r,
    ];
    final optimistic = [
      ...others,
      if (kind != null || note != null)
        ReactionRecord(
          itemId: itemId,
          userId: current.userId,
          kind: kind,
          note: note,
        ),
    ];
    state = AsyncData(current.copyWith(reactions: optimistic));
    try {
      await _repo.react(itemId, kind: kind, note: note);
      if (track) {
        unawaited(
          ref
              .read(analyticsProvider)
              .track(
                AnalyticsEvent.reactionAdded,
                props: {AnalyticsProp.format: current.item.format.name},
              ),
        );
      }
    } on Object {
      if (ref.mounted) {
        final now = state.value ?? current;
        state = AsyncData(now.copyWith(reactions: current.reactions));
      }
      rethrow;
    }
  }

  /// Judges your partner's free-text guess about you.
  Future<void> judge(PredictionVerdict verdict) async {
    final current = state.value;
    if (current == null) return;
    final result = switch (verdict) {
      PredictionVerdict.exact => PredictionResult.hit,
      PredictionVerdict.close => PredictionResult.close,
      PredictionVerdict.miss => PredictionResult.miss,
    };
    final before = current.outcome;
    state = AsyncData(
      current.copyWith(
        outcome: () =>
            (before ?? const ItemOutcome()).withPartnerPrediction(result),
      ),
    );
    try {
      await _repo.judgePrediction(itemId, verdict);
    } on Object {
      if (ref.mounted) {
        state = AsyncData(
          (state.value ?? current).copyWith(outcome: () => before),
        );
      }
      rethrow;
    }
  }
}
