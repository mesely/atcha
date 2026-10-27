import 'package:flutter/foundation.dart';

import 'pack_catalog.dart';
import 'topic_bond.dart';

/// What "Neden bu?" can honestly say about a suggestion.
///
/// Only the signals `suggestBond` itself uses, and only things the couple did
/// in the app: the topic they just played (its kin come first), whether they
/// have begun this one and the stage they are at, how close they are to the
/// next stage, whether they are already at the deepest. No diagnosis, no
/// guess about the relationship: if a signal is not in `suggestBond`, it is
/// not here.
enum SuggestionSignal {
  /// The topic just played has this one among its kin.
  kin,

  /// Begun, and the next stage is a few questions away.
  nearNext,

  /// Begun; this is the stage they are at.
  started,

  /// Not begun together yet.
  fresh,

  /// Already at the deepest stage of it.
  deepest,

  /// The suggestion moves through the day, and can be asked again.
  variety,

  /// The round fits the time the couple said they have.
  fitsTime,
}

/// One line of the explanation.
@immutable
class SuggestionReason {
  const SuggestionReason(
    this.signal, {
    this.topic,
    this.stage,
    this.remaining = 0,
    this.minutes = 0,
  });

  final SuggestionSignal signal;

  /// For [SuggestionSignal.kin]: the topic they just played.
  final ThemePack? topic;

  /// The stage to name: the current one for [SuggestionSignal.started], the
  /// next one for [SuggestionSignal.nearNext].
  final BondStage? stage;

  /// Questions to the next stage ([SuggestionSignal.nearNext]).
  final int remaining;

  /// How long the round takes ([SuggestionSignal.fitsTime]).
  final int minutes;
}

/// How close to the next stage counts as "close": the same six questions
/// `suggestBond` gives extra weight to.
const suggestionNearStage = 6;

/// Why [s] was suggested: at most three short reasons, in the order they
/// weighed. [after] is the topic just played, when there is one.
List<SuggestionReason> explainSuggestion(BondSuggestion s, {ThemePack? after}) {
  final bond = s.bond;
  final kin =
      after != null && (bondKin[after.id] ?? const []).contains(s.pack.id);
  return [
    if (kin) SuggestionReason(SuggestionSignal.kin, topic: after),
    if (!bond.started)
      const SuggestionReason(SuggestionSignal.fresh)
    else if (bond.nextStage == null)
      const SuggestionReason(SuggestionSignal.deepest)
    else if (bond.remaining <= suggestionNearStage)
      SuggestionReason(
        SuggestionSignal.nearNext,
        stage: bond.nextStage,
        remaining: bond.remaining,
      )
    else
      SuggestionReason(SuggestionSignal.started, stage: bond.stage),
    // A chosen time is the stronger thing to say; without one, that the
    // suggestion moves through the day.
    if (s.fitsTime)
      SuggestionReason(SuggestionSignal.fitsTime, minutes: s.minutes)
    else
      const SuggestionReason(SuggestionSignal.variety),
  ];
}
