import 'dart:async';

import 'package:atcha/core/supabase/failure.dart';
import 'package:atcha/features/question/data/answer_repository.dart';
import 'package:atcha/features/question/domain/activity_item.dart';
import 'package:atcha/features/question/domain/item_outcome.dart';

import 'fake_session_repository.dart';

/// In-memory [AnswerRepository] that applies the reveal rule the way RLS
/// does: the partner's row and reactions come back only once both answered.
class FakeAnswerRepository implements AnswerRepository {
  FakeAnswerRepository({
    Map<String, ActivityItem>? items,
    List<AnswerRecord>? answers,
    List<ReactionRecord>? reactions,
    Map<String, ItemOutcome>? outcomes,
    List<ActivityItem>? open,
  }) : items = items ?? {},
       answers = answers ?? [],
       reactions = reactions ?? [],
       outcomes = outcomes ?? {},
       open = open ?? [];

  final Map<String, ActivityItem> items;
  final List<AnswerRecord> answers;
  final List<ReactionRecord> reactions;
  final Map<String, ItemOutcome> outcomes;
  List<ActivityItem> open;

  final String me = TestSessions.me;

  /// Every call, for assertions: `('react', itemId)` etc.
  final calls = <(String, String)>[];
  Object? error;
  Object? reactError;

  /// When set, `fetchItem` waits for it.
  Completer<void>? itemGate;

  bool _revealed(String itemId) {
    final status = items[itemId]?.status;
    return status != null && (status.revealed || status.bothAnswered);
  }

  void _check() {
    final e = error;
    if (e != null) throw e;
  }

  void put(ActivityItem item) => items[item.id] = item;

  @override
  Future<ActivityItem> fetchItem(String itemId) async {
    calls.add(('fetchItem', itemId));
    final g = itemGate;
    if (g != null) await g.future;
    _check();
    final item = items[itemId];
    if (item == null) throw const BackendFailure(BackendCode.notFound);
    return item;
  }

  @override
  Future<ItemStatus> fetchStatus(String itemId) async {
    calls.add(('fetchStatus', itemId));
    _check();
    return (await fetchItem(itemId)).status;
  }

  @override
  Future<List<AnswerRecord>> fetchAnswers(String itemId) async {
    calls.add(('fetchAnswers', itemId));
    _check();
    final revealed = _revealed(itemId);
    return [
      for (final a in answers)
        if (a.itemId == itemId && (a.userId == me || revealed)) a,
    ];
  }

  @override
  Future<List<ReactionRecord>> fetchReactions(String itemId) async {
    calls.add(('fetchReactions', itemId));
    _check();
    if (!_revealed(itemId)) return const [];
    return [
      for (final r in reactions)
        if (r.itemId == itemId) r,
    ];
  }

  @override
  Future<ItemOutcome?> fetchOutcome(String itemId) async {
    calls.add(('fetchOutcome', itemId));
    _check();
    return _revealed(itemId) ? outcomes[itemId] : null;
  }

  @override
  Future<void> markOpened(String itemId) async {
    calls.add(('markOpened', itemId));
    final item = items[itemId];
    if (item != null) {
      items[itemId] = item.withStatus(item.status.copyWith(myOpened: true));
    }
  }

  @override
  Future<void> react(String itemId, {ReactionKind? kind, String? note}) async {
    calls.add(('react', itemId));
    final e = reactError;
    if (e != null) throw e;
    reactions.removeWhere((r) => r.itemId == itemId && r.userId == me);
    if (kind != null || note != null) {
      reactions.add(
        ReactionRecord(itemId: itemId, userId: me, kind: kind, note: note),
      );
    }
  }

  @override
  Future<void> judgePrediction(String itemId, PredictionVerdict verdict) async {
    calls.add(('judge:${verdict.name}', itemId));
  }

  @override
  Future<List<ActivityItem>> openItems() async {
    calls.add(('openItems', ''));
    _check();
    return open;
  }
}
