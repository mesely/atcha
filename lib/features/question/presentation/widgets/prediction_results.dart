import 'package:flutter/material.dart';

import '../../../../design/design.dart';
import '../../domain/item_outcome.dart';

/// One direction of a prediction after the reveal.
@immutable
class PredictionLine {
  const PredictionLine({
    required this.caption,
    required this.guess,
    required this.result,
  });

  /// "Hilal için tahminin" / "Hilal senin için tahmin etti".
  final String caption;

  /// The guess, as it is quoted.
  final String guess;
  final PredictionResult result;
}

/// Prediction outcomes, framed as discovery: "Bildin", "Çok yakın", or a
/// "Sürpriz" that leads with what was learned — never a red mark, never
/// "wrong". A free-text guess about you waits for your verdict.
class PredictionResults extends StatelessWidget {
  const PredictionResults({
    super.key,
    required this.partnerName,
    this.mine,
    this.theirs,
    this.similarity,
    this.partnerSimilarity,
    this.onJudge,
  });

  final String partnerName;

  /// Your guess about your partner.
  final PredictionLine? mine;

  /// Your partner's guess about you.
  final PredictionLine? theirs;

  /// Approximate lexical similarity of your free-text guess, 0–1.
  final double? similarity;

  /// Approximate lexical similarity of your partner's free-text guess about
  /// you to your answer, 0–1. Shown only while you judge it.
  final double? partnerSimilarity;

  /// Set when [theirs] is a free-text guess awaiting your verdict.
  final ValueChanged<PredictionVerdict>? onJudge;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Eyebrow(l10n.predictionSectionTitle),
        if (mine != null) ...[
          const SizedBox(height: AtchaSpace.lg),
          _Line(
            line: mine!,
            mine: true,
            partnerName: partnerName,
            similarity: similarity,
          ),
        ],
        if (theirs != null) ...[
          const SizedBox(height: AtchaSpace.xl),
          _Line(
            line: theirs!,
            mine: false,
            partnerName: partnerName,
            similarity: partnerSimilarity,
            onJudge: theirs!.result == PredictionResult.pending
                ? onJudge
                : null,
          ),
        ],
      ],
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({
    required this.line,
    required this.mine,
    required this.partnerName,
    this.similarity,
    this.onJudge,
  });

  final PredictionLine line;
  final bool mine;
  final String partnerName;
  final double? similarity;
  final ValueChanged<PredictionVerdict>? onJudge;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;

    final (String? label, String? note) = switch (line.result) {
      PredictionResult.hit => (
        mine ? l10n.predictionHit : l10n.predictionPartnerHit,
        null,
      ),
      PredictionResult.close => (l10n.predictionClose, null),
      PredictionResult.miss => (
        l10n.predictionMiss,
        mine
            ? l10n.predictionMissNote
            : l10n.predictionPartnerMissNote(partnerName),
      ),
      PredictionResult.pending =>
        mine ? (l10n.predictionPendingJudge(partnerName), null) : (null, null),
    };

    return MergeSemantics(
      child: Container(
        padding: const EdgeInsetsDirectional.only(start: AtchaSpace.lg),
        decoration: BoxDecoration(
          border: BorderDirectional(
            start: BorderSide(color: colors.borderSubtle),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              line.caption,
              style: type.caption.copyWith(color: colors.textTertiary),
            ),
            const SizedBox(height: AtchaSpace.xs),
            Text(
              l10n.quoted(line.guess),
              style: type.body.copyWith(
                color: colors.textPrimary,
                fontFamily: AtchaType.serifFamily,
                fontSize: type.title.fontSize,
                height: type.title.height,
              ),
            ),
            if (label != null) ...[
              const SizedBox(height: AtchaSpace.sm),
              Text(
                label,
                style: type.bodyStrong.copyWith(color: colors.textPrimary),
              ),
            ],
            if (note != null)
              Text(
                note,
                style: type.bodySmall.copyWith(color: colors.textSecondary),
              ),
            // A rough lexical comparison, labelled as such: a word, never
            // a number or a score. Mine while the partner judges; theirs
            // right above my own verdict buttons.
            if (line.result == PredictionResult.pending &&
                similarity != null &&
                (mine || onJudge != null)) ...[
              const SizedBox(height: AtchaSpace.xs),
              Text(
                '${l10n.predictionSimilarityLabel}: '
                '${_similarityWord(context, similarity!)}',
                style: type.caption.copyWith(color: colors.textTertiary),
              ),
            ],
            if (onJudge != null) ...[
              const SizedBox(height: AtchaSpace.md),
              Text(
                l10n.predictionJudgeQuestion,
                style: type.bodySmall.copyWith(color: colors.textSecondary),
              ),
              const SizedBox(height: AtchaSpace.sm),
              SegmentedControl<PredictionVerdict?>(
                segments: [
                  Segment(
                    value: PredictionVerdict.exact,
                    label: l10n.predictionJudgeExact,
                  ),
                  Segment(
                    value: PredictionVerdict.close,
                    label: l10n.predictionJudgeClose,
                  ),
                  Segment(
                    value: PredictionVerdict.miss,
                    label: l10n.predictionJudgeMiss,
                  ),
                ],
                selected: null,
                onChanged: (v) {
                  if (v != null) onJudge!(v);
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  static String _similarityWord(BuildContext context, double value) {
    final l10n = context.l10n;
    if (value >= 0.5) return l10n.predictionSimilarityHigh;
    if (value >= 0.25) return l10n.predictionSimilarityMid;
    return l10n.predictionSimilarityLow;
  }
}
