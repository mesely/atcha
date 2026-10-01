import 'package:flutter/foundation.dart';

/// How a prediction landed, as `item_outcome` reports it. Framed as
/// discovery in the UI: a miss is a "Sürpriz", never "wrong".
enum PredictionResult {
  hit,
  close,
  miss,

  /// A free-text guess the predicted person has not judged yet.
  pending;

  static PredictionResult? parse(Object? v) {
    for (final r in values) {
      if (r.name == v) return r;
    }
    return null;
  }
}

/// The predicted person's judgement of a free-text guess about them
/// (`judge_prediction`).
enum PredictionVerdict {
  exact,
  close,
  miss;

  String get wire => name;
}

/// Result of a revealed item relative to the caller (`item_outcome`).
@immutable
class ItemOutcome {
  const ItemOutcome({
    this.same,
    this.myPrediction,
    this.partnerPrediction,
    this.myPredictionSimilarity,
    this.partnerPredictionSimilarity,
  });

  factory ItemOutcome.fromJson(Map<String, Object?> json) => ItemOutcome(
    same: json['same'] as bool?,
    myPrediction: PredictionResult.parse(json['my_prediction']),
    partnerPrediction: PredictionResult.parse(json['partner_prediction']),
    myPredictionSimilarity: (json['my_prediction_similarity'] as num?)
        ?.toDouble(),
    partnerPredictionSimilarity: (json['partner_prediction_similarity'] as num?)
        ?.toDouble(),
  );

  /// Both picked the same thing (structured formats only; null for text).
  final bool? same;

  /// How your guess about your partner landed; null when you made none.
  final PredictionResult? myPrediction;

  /// How your partner's guess about you landed; null when they made none.
  final PredictionResult? partnerPrediction;

  /// Lexical similarity of your free-text guess to their answer, 0–1. An
  /// approximate hint only; it never decides a result.
  final double? myPredictionSimilarity;

  /// Lexical similarity of your partner's free-text guess about you to your
  /// own answer, 0–1. Shown next to your verdict buttons as an approximate
  /// hint; your verdict decides.
  final double? partnerPredictionSimilarity;

  bool get hasPredictions => myPrediction != null || partnerPrediction != null;

  ItemOutcome withPartnerPrediction(PredictionResult? result) => ItemOutcome(
    same: same,
    myPrediction: myPrediction,
    partnerPrediction: result,
    myPredictionSimilarity: myPredictionSimilarity,
    partnerPredictionSimilarity: partnerPredictionSimilarity,
  );

  @override
  bool operator ==(Object other) =>
      other is ItemOutcome &&
      other.same == same &&
      other.myPrediction == myPrediction &&
      other.partnerPrediction == partnerPrediction &&
      other.myPredictionSimilarity == myPredictionSimilarity &&
      other.partnerPredictionSimilarity == partnerPredictionSimilarity;

  @override
  int get hashCode => Object.hash(
    same,
    myPrediction,
    partnerPrediction,
    myPredictionSimilarity,
    partnerPredictionSimilarity,
  );
}
