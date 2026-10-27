import 'dart:async';

import 'package:atcha/core/supabase/failure.dart';
import 'package:atcha/features/monthly_review/data/monthly_review_repository.dart';
import 'package:atcha/features/monthly_review/domain/review_items.dart';
import 'package:atcha/features/monthly_review/domain/review_models.dart';

/// An in-memory stand-in for the monthly-review RPCs, with the server's rules:
/// the plan is fixed by the first starter, answers are sealed until both
/// submitted, only items both answered and shared come back, a skip leaves no
/// trace, "done" never leaks the partner's, and the seal is empty until you
/// tapped, half after, full when both did.
///
/// "You" are the person calling; the partner is driven by the `partner*`
/// helpers.
class FakeMonthlyReviewRepository implements MonthlyReviewRepository {
  FakeMonthlyReviewRepository({this.windowOpen = true});

  /// The review window is open for the month (starting and answering work).
  bool windowOpen;

  /// When set, every call throws it.
  AppFailure? failure;

  /// When set, calls wait for it.
  Completer<void>? gate;

  List<String>? plan;
  final mine = <String, ReviewAnswer>{};
  final theirs = <String, ReviewAnswer>{};
  bool meStarted = false;
  bool partnerStarted = false;
  bool meSubmitted = false;
  bool partnerSubmitted = false;
  bool meDone = false;
  bool partnerDone = false;
  bool revealed = false;
  String? topic;
  bool topicMine = false;
  String scene = 'lying';

  /// What `monthly_review_cards` returns.
  List<MonthlyCard> cardList = const [];

  final calls = <String>[];

  int get saveCount => calls.where((c) => c.startsWith('save')).length;

  bool get _sealed => revealed && meDone && partnerDone;

  Future<void> _enter(String call) async {
    calls.add(call);
    await gate?.future;
    if (failure case final f?) throw f;
  }

  // ── The partner's side ────────────────────────────────────────────────
  void partnerStart(List<String> p) {
    plan ??= p;
    partnerStarted = true;
  }

  void partnerAnswer(ReviewAnswer a) => theirs[a.key] = a;

  void partnerSubmit() {
    for (final k in plan!) {
      theirs.putIfAbsent(k, () => ReviewAnswer.skip(k));
    }
    partnerSubmitted = true;
    if (meSubmitted) revealed = true;
  }

  void partnerTalked() => partnerDone = true;

  // ── The state as you see it ───────────────────────────────────────────
  ReviewState _state(DateTime month) {
    final p = plan;
    if (p == null) return ReviewState(month: month);
    bool ok(ReviewAnswer? a) => a != null && !a.skipped && a.shared;
    final partnerRows = <ReviewAnswer>[];
    if (revealed) {
      for (final a in theirs.values) {
        final item = reviewItemOf(a.key);
        if (item == null || a.skipped || !a.shared) continue;
        final before = item.phase == ReviewPhaseOfItem.before;
        if (before && ok(mine[a.key])) {
          partnerRows.add(
            ReviewAnswer(
              key: a.key,
              heart: a.heart,
              body: a.body,
              choice: a.choice,
              starred: a.starred,
            ),
          );
        } else if (!before && _sealed) {
          partnerRows.add(ReviewAnswer(key: a.key, body: a.body));
        }
      }
    }
    return ReviewState(
      month: month,
      exists: true,
      id: 'r-${month.month}',
      plan: p,
      started: meStarted,
      submitted: meSubmitted,
      done: meDone,
      revealed: revealed,
      partnerProgress: meSubmitted && !revealed
          ? theirs.keys
                .where(
                  (k) => reviewItemOf(k)?.phase == ReviewPhaseOfItem.before,
                )
                .length
          : null,
      mine: mine.values.toList(),
      theirs: revealed ? partnerRows : null,
      topic: topic,
      topicIsMine: topicMine,
      card: revealed
          ? ReviewCardRef(
              id: 'card-${month.month}',
              scene: scene,
              seal: !meDone
                  ? SealLevel.none
                  : _sealed
                  ? SealLevel.full
                  : SealLevel.half,
            )
          : null,
    );
  }

  @override
  Future<ReviewState> state(DateTime month) async {
    await _enter('state');
    return _state(month);
  }

  @override
  Future<ReviewState> start(DateTime month, List<String> p) async {
    await _enter('start');
    if (plan == null && !windowOpen) {
      throw const BackendFailure(BackendCode.notToday);
    }
    plan ??= p;
    meStarted = true;
    return _state(month);
  }

  @override
  Future<ReviewState> save(DateTime month, ReviewAnswer a) async {
    await _enter('save:${a.key}');
    if (meSubmitted && reviewItemOf(a.key)?.phase == ReviewPhaseOfItem.before) {
      throw const BackendFailure(BackendCode.alreadyAnswered);
    }
    mine[a.key] = a;
    return _state(month);
  }

  @override
  Future<ReviewState> submit(DateTime month, List<ReviewAnswer> answers) async {
    await _enter('submit');
    if (!meSubmitted) {
      if (!windowOpen) throw const BackendFailure(BackendCode.notToday);
      for (final a in answers) {
        mine[a.key] = a;
      }
      for (final k in plan!) {
        mine.putIfAbsent(k, () => ReviewAnswer.skip(k));
      }
      meSubmitted = true;
      if (partnerSubmitted) revealed = true;
    }
    return _state(month);
  }

  @override
  Future<ReviewState> chooseTopic(DateTime month, String t) async {
    await _enter('topic:$t');
    if (!revealed) throw const BackendFailure(BackendCode.notRevealed);
    topic = t;
    topicMine = true;
    return _state(month);
  }

  @override
  Future<ReviewState> done(DateTime month) async {
    await _enter('done');
    if (!revealed) throw const BackendFailure(BackendCode.notRevealed);
    meDone = true;
    return _state(month);
  }

  @override
  Future<List<MonthlyCard>> cards({int limit = 36}) async {
    await _enter('cards');
    return cardList;
  }
}
