import 'package:flutter/material.dart';

import 'rounds/round_look.dart';

import '../../../../design/design.dart';
import '../../../question/domain/activity_item.dart';
import '../../../question/domain/item_outcome.dart';
import '../../../question/presentation/answer_text.dart';
import '../../domain/round_result.dart';
import '../play_format.dart';
import '../play_providers.dart';

/// The end of a round. Prediction rounds lead with what you found out
/// ("3 yeni şey öğrendiniz"), the together score second and each
/// direction quietly after; there is no winner. Match and who rounds say
/// where you landed together. Every item opens its answers, reactions and,
/// for free-text guesses, the verdict.
class RoundResults extends StatelessWidget {
  const RoundResults({
    super.key,
    required this.data,
    required this.look,
    required this.gameTitle,
    required this.myName,
    required this.partnerName,
    required this.onOpenItem,
    required this.onRefresh,
    required this.onPlayAgain,
    required this.onBackToPlay,
  });

  final GameRoundData data;
  final RoundLook look;
  final String gameTitle;
  final String myName;
  final String partnerName;
  final ValueChanged<String> onOpenItem;
  final Future<void> Function() onRefresh;
  final VoidCallback onPlayAgain;
  final VoidCallback onBackToPlay;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final result = RoundResult.of(data.session);
    final items = data.session.items;

    final List<Widget> summary;
    if (result.isPrediction) {
      // Unjudged free-text guesses are neither hits nor surprises yet: the
      // headline doesn't claim "no surprises" before the verdicts are in.
      final judging = result.pendingJudgements > 0 && result.surprises == 0;
      summary = [
        // The climax is what you learned, not the score: the screen's one
        // accent element.
        Semantics(
          header: true,
          child: Text(
            judging
                ? l10n.sessionResultsJudging
                : l10n.sessionDiscoveries(result.surprises),
            style: type.display.copyWith(
              color: result.surprises > 0
                  ? colors.accentPrimary
                  : colors.textPrimary,
            ),
            textScaler: AtchaType.displayScaler(context),
          ),
        ),
        if (result.togetherOutOf > 0) ...[
          const SizedBox(height: AtchaSpace.lg),
          Text(
            l10n.sessionTogether(
              formatHalfPoints(result.togetherHalfPoints),
              result.togetherOutOf,
            ),
            style: type.title.copyWith(color: colors.textPrimary),
          ),
          const SizedBox(height: AtchaSpace.xs),
          Text(
            [
              if (result.partnerJudged > 0)
                l10n.sessionPartnerKnewYou(
                  formatHalfPoints(result.partnerHalfPoints),
                  result.partnerJudged,
                  partnerName,
                ),
              if (result.myJudged > 0)
                l10n.sessionYouKnewPartner(
                  formatHalfPoints(result.myHalfPoints),
                  result.myJudged,
                ),
            ].join('  ·  '),
            style: type.bodySmall.copyWith(color: colors.textTertiary),
          ),
        ],
        if (result.pendingJudgements > 0) ...[
          const SizedBox(height: AtchaSpace.md),
          Text(
            l10n.sessionPendingJudge(result.pendingJudgements),
            style: type.caption.copyWith(color: colors.textSecondary),
          ),
        ],
      ];
    } else {
      summary = [
        Semantics(
          header: true,
          child: Text(
            result.mode == CompareMode.who
                ? l10n.sessionSameWhoHeadline(result.same, result.compared)
                : l10n.sessionSameHeadline(result.same, result.compared),
            style: type.title2.copyWith(color: colors.textPrimary),
            textScaler: AtchaType.displayScaler(context),
          ),
        ),
        const SizedBox(height: AtchaSpace.md),
        Text(
          l10n.sessionDifferentNote(result.compared - result.same),
          style: type.body.copyWith(color: colors.textSecondary),
        ),
      ];
    }

    return AtchaPage(
      exit: AtchaPageExit.close,
      onRefresh: onRefresh,
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AtchaButton.primary(label: l10n.sessionPlayAgain, onPressed: onPlayAgain),
          const SizedBox(height: AtchaSpace.sm),
          AtchaButton.tertiary(
            label: l10n.sessionBackToPlay,
            expand: true,
            onPressed: onBackToPlay,
          ),
        ],
      ),
      children: [
        Eyebrow.parts([l10n.sessionResultsEyebrow, gameTitle]),
        const SizedBox(height: AtchaSpace.lg),
        ...summary,
        const SizedBox(height: AtchaSpace.x2l),
        for (final (i, item) in items.indexed)
          _ResultItem(
            item: item,
            data: data,
            number: i + 1,
            myName: myName,
            partnerName: partnerName,
            onOpen: () => onOpenItem(item.id),
            divider: i < items.length - 1,
          ),
      ],
    );
  }
}

class _ResultItem extends StatelessWidget {
  const _ResultItem({
    required this.item,
    required this.data,
    required this.number,
    required this.myName,
    required this.partnerName,
    required this.onOpen,
    required this.divider,
  });

  final ActivityItem item;
  final GameRoundData data;
  final int number;
  final String myName;
  final String partnerName;
  final VoidCallback onOpen;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final mine = data.mine(item.id);
    final theirs = data.partner(item.id);
    final outcome = data.session.outcomes[item.id];

    String quote(AnswerValue v, {required bool mine}) => answerText(
      context,
      item,
      v,
      answererName: mine ? myName : partnerName,
      otherName: mine ? partnerName : myName,
    );

    final tags = <Widget>[
      if (outcome?.same case final same? when item.mode != CompareMode.predict)
        _Tag(
          icon: same ? AtchaIcons.check : AtchaIcons.didntKnow,
          label: same ? l10n.sessionItemSame : l10n.sessionItemDifferent,
        ),
      if (outcome?.myPrediction case final r?)
        _Tag(
          icon: _icon(r),
          label: '${l10n.sessionYourGuess}: ${_label(context, r, mine: true)}',
        ),
      if (outcome?.partnerPrediction case final r?
          when r != PredictionResult.pending)
        _Tag(
          icon: _icon(r),
          label:
              '${l10n.sessionTheirGuess(partnerName)}: '
              '${_label(context, r, mine: false)}',
        ),
    ];
    final mustJudge = outcome?.partnerPrediction == PredictionResult.pending;

    return AtchaPressable(
      onPressed: onOpen,
      scaleOnPress: false,
      borderRadius: BorderRadius.zero,
      semanticHint: l10n.sessionOpenItemHint,
      builder: (context, state) => AnimatedContainer(
        duration: context.motion.fast,
        padding: const EdgeInsets.symmetric(vertical: AtchaSpace.lg),
        decoration: BoxDecoration(
          color: state.highlighted ? colors.pressOverlay : null,
          border: divider
              ? Border(bottom: BorderSide(color: colors.borderSubtle))
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$number',
              style: type.caption.copyWith(color: colors.textTertiary),
            ),
            const SizedBox(height: AtchaSpace.xs),
            Text(
              localized(context, item.prompt),
              style: type.bodyStrong.copyWith(color: colors.textPrimary),
            ),
            const SizedBox(height: AtchaSpace.md),
            _AnswerLine(
              name: l10n.you,
              role: AvatarRole.you,
              text: mine == null ? '' : quote(mine.value, mine: true),
            ),
            const SizedBox(height: AtchaSpace.sm),
            _AnswerLine(
              name: partnerName,
              role: AvatarRole.partner,
              text: theirs == null ? '' : quote(theirs.value, mine: false),
            ),
            if (tags.isNotEmpty) ...[
              const SizedBox(height: AtchaSpace.md),
              Wrap(
                spacing: AtchaSpace.lg,
                runSpacing: AtchaSpace.xs,
                children: tags,
              ),
            ],
            if (mustJudge) ...[
              const SizedBox(height: AtchaSpace.sm),
              AtchaButton.secondary(
                label: l10n.sessionJudge,
                onPressed: onOpen,
                expand: false,
                compact: true,
              ),
            ],
          ],
        ),
      ),
    );
  }

  static IconData _icon(PredictionResult r) => switch (r) {
    PredictionResult.hit || PredictionResult.close => AtchaIcons.check,
    PredictionResult.miss => AtchaIcons.didntKnow,
    PredictionResult.pending => AtchaIcons.waiting,
  };

  String _label(
    BuildContext context,
    PredictionResult r, {
    required bool mine,
  }) {
    final l10n = context.l10n;
    return switch (r) {
      PredictionResult.hit =>
        mine ? l10n.predictionHit : l10n.predictionPartnerHit,
      PredictionResult.close => l10n.predictionClose,
      PredictionResult.miss => l10n.predictionMiss,
      PredictionResult.pending => l10n.predictionPendingJudge(partnerName),
    };
  }
}

class _AnswerLine extends StatelessWidget {
  const _AnswerLine({
    required this.name,
    required this.role,
    required this.text,
  });

  final String name;
  final AvatarRole role;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AtchaAvatar(name: name, role: role, size: AtchaSpace.xl),
        const SizedBox(width: AtchaSpace.md),
        Expanded(
          child: Text(
            text,
            style: type.title.copyWith(color: colors.textPrimary),
          ),
        ),
      ],
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: AtchaIcons.scaled(context, AtchaIcons.sizeSmall),
          color: colors.textSecondary,
        ),
        const SizedBox(width: AtchaSpace.xs),
        Flexible(
          child: Text(
            label,
            style: context.type.caption.copyWith(color: colors.textSecondary),
          ),
        ),
      ],
    );
  }
}
