import 'package:flutter/foundation.dart';

import '../../question/domain/activity_item.dart';
import '../../question/domain/item_outcome.dart';
import 'game_session.dart';

/// The end of a round, framed as what the two of you found out.
///
/// Prediction rounds count, per direction, how well each of you guessed the
/// other: a hit is a point, "Çok yakın" half a point, a miss is a surprise
/// (something new learned), never "wrong". Match and who rounds count the
/// items where you landed in the same place. Nothing here compares the two
/// of you or names a winner.
@immutable
class RoundResult {
  const RoundResult({
    required this.mode,
    required this.total,
    this.myHalfPoints = 0,
    this.partnerHalfPoints = 0,
    this.myGuesses = 0,
    this.partnerGuesses = 0,
    this.myPending = 0,
    this.partnerPending = 0,
    this.surprises = 0,
    this.same = 0,
    this.compared = 0,
  });

  /// Computed from the outcomes the server returned for revealed items.
  factory RoundResult.of(GameSession session) {
    var myHalf = 0;
    var partnerHalf = 0;
    var myGuesses = 0;
    var partnerGuesses = 0;
    var surprises = 0;
    var myPending = 0;
    var partnerPending = 0;
    var same = 0;
    var compared = 0;
    for (final item in session.items) {
      final o = session.outcomes[item.id];
      if (o == null) continue;
      for (final (result, mine) in [
        (o.myPrediction, true),
        (o.partnerPrediction, false),
      ]) {
        if (result == null) continue;
        if (mine) {
          myGuesses++;
        } else {
          partnerGuesses++;
        }
        final half = switch (result) {
          PredictionResult.hit => 2,
          PredictionResult.close => 1,
          PredictionResult.miss || PredictionResult.pending => 0,
        };
        if (mine) {
          myHalf += half;
        } else {
          partnerHalf += half;
        }
        if (result == PredictionResult.miss) surprises++;
        if (result == PredictionResult.pending) {
          if (mine) {
            myPending++;
          } else {
            partnerPending++;
          }
        }
      }
      if (o.same != null) {
        compared++;
        if (o.same!) same++;
      }
    }
    return RoundResult(
      mode: session.mode,
      total: session.items.length,
      myHalfPoints: myHalf,
      partnerHalfPoints: partnerHalf,
      myGuesses: myGuesses,
      partnerGuesses: partnerGuesses,
      myPending: myPending,
      partnerPending: partnerPending,
      surprises: surprises,
      same: same,
      compared: compared,
    );
  }

  final CompareMode mode;

  /// Items in the round.
  final int total;

  /// How well you guessed your partner, in half points.
  final int myHalfPoints;

  /// How well your partner guessed you, in half points.
  final int partnerHalfPoints;
  final int myGuesses;
  final int partnerGuesses;

  /// Your free-text guesses your partner hasn't judged yet, and theirs.
  final int myPending;
  final int partnerPending;

  /// Misses in either direction: things one of you just learned.
  final int surprises;

  /// Free-text guesses still waiting for the predicted person's verdict.
  int get pendingJudgements => myPending + partnerPending;

  /// Guesses with a result, per direction. An unjudged guess is neither a
  /// hit nor a miss yet, so it counts in neither score.
  int get myJudged => myGuesses - myPending;
  int get partnerJudged => partnerGuesses - partnerPending;

  /// Structured items where you chose the same thing (who: the same person).
  final int same;
  final int compared;

  bool get isPrediction => mode == CompareMode.predict;

  /// Both directions together, in half points, out of [togetherOutOf].
  int get togetherHalfPoints => myHalfPoints + partnerHalfPoints;
  int get togetherOutOf => myJudged + partnerJudged;
}

/// "3" or "3,5" (locale decimal mark) for a count of half points.
String formatHalfPoints(int halfPoints, {String decimalMark = ','}) {
  final whole = halfPoints ~/ 2;
  return halfPoints.isEven ? '$whole' : '$whole${decimalMark}5';
}
