import 'package:flutter/foundation.dart';

import '../../guides/domain/guide.dart';
import '../../question/domain/activity_item.dart';
import 'game_session.dart';
import 'play_catalog.dart';

/// What kind of shared activity an open session is.
enum TogetherKind { quiz, game, guide }

/// Where an open activity stands, from the viewer's side.
enum TogetherState {
  /// Your partner started it and you haven't finished your part.
  partnerStarted,

  /// You started it and haven't finished your part.
  yourPartLeft,

  /// You finished; your partner hasn't yet.
  partnerNext,

  /// Both finished; the answers are ready to open.
  resultsReady,
}

/// An optional Keşfet activity that is open for the couple (a round, a
/// guide). Only what helps you find it again: what it is, whose move it is.
@immutable
class TogetherActivity {
  const TogetherActivity({
    required this.id,
    required this.kind,
    required this.title,
    required this.state,
    required this.at,
  });

  final String id;
  final TogetherKind kind;
  final LocalizedText title;
  final TogetherState state;
  final DateTime at;

  bool get needsYou =>
      state == TogetherState.partnerStarted ||
      state == TogetherState.yourPartLeft ||
      state == TogetherState.resultsReady;
}

TogetherState _state({
  required int total,
  required int mine,
  required int partner,
  required bool createdByMe,
}) {
  if (mine < total) {
    return createdByMe
        ? TogetherState.yourPartLeft
        : TogetherState.partnerStarted;
  }
  return partner < total
      ? TogetherState.partnerNext
      : TogetherState.resultsReady;
}

/// The open activities, freshest move first and your turn before your
/// partner's. Finished ones and ones older than [maxAge] drop out, so the
/// section never becomes a to-do list of forgotten rounds.
List<TogetherActivity> togetherActivities({
  required List<SessionSummary> rounds,
  required List<GuideSessionSummary> guides,
  required PlayCatalog? catalog,
  required DateTime now,
  Duration maxAge = const Duration(days: 14),
}) {
  final families = {
    for (final g in catalog?.games ?? const <GameFamily>[]) g.id: g,
  };
  final out = <TogetherActivity>[
    for (final r in rounds)
      if (!r.completed && r.total > 0 && now.difference(r.createdAt) <= maxAge)
        if (families[r.gameTypeId] case final family?)
          TogetherActivity(
            id: r.id,
            kind: family.isQuiz ? TogetherKind.quiz : TogetherKind.game,
            title: family.title,
            state: _state(
              total: r.total,
              mine: r.myAnswered,
              partner: r.partnerAnswered,
              createdByMe: r.createdByMe,
            ),
            at: r.createdAt,
          ),
    for (final g in guides)
      if (!g.completed && g.total > 0 && now.difference(g.createdAt) <= maxAge)
        TogetherActivity(
          id: g.id,
          kind: TogetherKind.guide,
          title: g.title,
          state: _state(
            total: g.total,
            mine: g.myAnswered,
            partner: g.partnerAnswered,
            createdByMe: g.createdByMe,
          ),
          at: g.createdAt,
        ),
  ];
  out.sort((a, b) {
    if (a.needsYou != b.needsYou) return a.needsYou ? -1 : 1;
    return b.at.compareTo(a.at);
  });
  return out;
}
