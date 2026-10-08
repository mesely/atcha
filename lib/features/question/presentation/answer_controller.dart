import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/analytics/analytics.dart';
import '../../session/presentation/session_controller.dart';
import '../data/answer_repository.dart';
import '../domain/activity_item.dart';

/// Everything the answer screen shows for one item. Partner content is
/// present only when the server returned it (after both answered).
@immutable
class AnswerData {
  const AnswerData({
    required this.item,
    required this.userId,
    this.mine,
    this.partner,
    this.openedHere = false,
    this.revealing = false,
  });

  final ActivityItem item;
  final String userId;

  /// Your own row (the server always returns it once you answered).
  final AnswerRecord? mine;

  /// Your partner's row; only ever filled by the server after the reveal.
  final AnswerRecord? partner;

  /// The reveal played in this session (so it never replays).
  final bool openedHere;

  /// The reveal animation is running.
  final bool revealing;

  ItemStatus get status => item.status;

  AnswerData copyWith({
    ActivityItem? item,
    AnswerRecord? Function()? mine,
    AnswerRecord? Function()? partner,
    bool? openedHere,
    bool? revealing,
  }) => AnswerData(
    item: item ?? this.item,
    userId: userId,
    mine: mine == null ? this.mine : mine(),
    partner: partner == null ? this.partner : partner(),
    openedHere: openedHere ?? this.openedHere,
    revealing: revealing ?? this.revealing,
  );
}

final answerControllerProvider = AsyncNotifierProvider.autoDispose
    .family<AnswerController, AnswerData, String>(
      AnswerController.new,
      retry: (_, _) => null,
    );

/// Loads one item and runs its reveal. Answer submission goes through the
/// outbox (`AnswerOutbox`); reactions and the conversation after the reveal
/// belong to the activity's discussion (`discussionProvider`).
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

  /// The reveal animation landed: record the opening.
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
  }
}
