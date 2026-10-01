import 'package:flutter/material.dart';

import '../../../../design/design.dart';
import '../../../question/presentation/widgets/answer_excerpt.dart';
import '../../domain/today_card_state.dart';

/// Today's one dominant card, rendered for each state of the machine.
///
/// The card follows one grammar — eyebrow, serif prompt, what happened, one
/// action — and only its middle changes: nothing (1), your answer beside
/// your partner's closed lines (2), their closed lines (3), the inverse
/// "both answered" moment (4), the opened pair (5), the day's closing line
/// (6). Answers are collapsed to one line so the action stays above the
/// fold on a compact phone.
class TodayHero extends StatelessWidget {
  const TodayHero({
    super.key,
    required this.card,
    required this.eyebrow,
    required this.prompt,
    required this.partnerName,
    required this.onAnswer,
    required this.onReveal,
    required this.onOpen,
    required this.onEdit,
    this.yourText,
    this.partnerText,
    this.partnerReaction,
    this.onRetry,
  });

  final TodayCardState card;
  final List<String> eyebrow;
  final String prompt;
  final String partnerName;

  /// Your answer as quoted (pending or delivered).
  final String? yourText;

  /// Your partner's answer; the server only returns it after the reveal.
  final String? partnerText;
  final AtchaReaction? partnerReaction;

  final VoidCallback onAnswer;
  final VoidCallback onReveal;
  final VoidCallback onOpen;
  final VoidCallback onEdit;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final you = AnswerSide(name: l10n.you, role: AvatarRole.you);
    final partner = AnswerSide(name: partnerName, role: AvatarRole.partner);
    final answer = AtchaButton.primary(
      label: l10n.todayAnswer,
      onPressed: onAnswer,
    );

    switch (card.stage) {
      case TodayStage.partnerNotLinked:
        if (!card.myAnswered) {
          return _card(context, copy: l10n.todaySoloCopy, footer: answer);
        }
        return _card(
          context,
          hero: false,
          lead: [_yourExcerpt(context, you), ..._status(context)],
          copy: l10n.todaySoloAnsweredCopy,
        );
      case TodayStage.neitherAnswered:
        return _card(
          context,
          copy: l10n.todayNeitherCopy(partnerName),
          footer: answer,
        );
      case TodayStage.youAnswered:
        return _card(
          context,
          hero: false,
          lead: [
            _yourExcerpt(context, you),
            ..._status(context),
            const SizedBox(height: AtchaSpace.xl),
            _indent(
              LockedAnswer(side: partner, answered: card.partnerAnswered),
            ),
          ],
          copy: card.partnerAnswered
              ? l10n.todayAlmostCopy(partnerName)
              : l10n.todayYouAnsweredCopy(partnerName),
        );
      case TodayStage.partnerAnswered:
        return _card(
          context,
          hero: false,
          lead: [LockedAnswer(side: partner)],
          copy: l10n.todayPartnerAnsweredCopy(partnerName),
          footer: answer,
        );
      case TodayStage.bothAnswered:
        return QuestionCard(
          eyebrow: eyebrow,
          prompt: prompt,
          inverse: true,
          accentHairline: true,
          body: Semantics(
            liveRegion: true,
            child: Text(
              l10n.todayBothAnsweredCopy,
              style: context.type.body.copyWith(
                color: context.colors.textOnInverseSecondary,
              ),
            ),
          ),
          footer: AtchaButton.primary(
            label: l10n.todayReveal,
            onPressed: onReveal,
          ),
        );
      case TodayStage.revealed:
        return _card(
          context,
          hero: false,
          lead: [_pair(you, partner)],
          footer: AtchaButton.primary(
            label: l10n.todayReact,
            onPressed: onOpen,
          ),
        );
      case TodayStage.reacted:
        return _card(
          context,
          hero: false,
          lead: [
            _pair(you, partner),
            if (partnerReaction != null) ...[
              const SizedBox(height: AtchaSpace.lg),
              Text(
                l10n.reactionPartnerSaid(
                  partnerName,
                  partnerReaction!.label(context),
                ),
                style: context.type.bodySmall.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
            ],
          ],
          copy: l10n.todayReactedCopy,
          closing: true,
          // The day is closed: no button, but the page stays one tap away.
          onPressed: onOpen,
          semanticHint: l10n.todayViewAnswers,
        );
    }
  }

  Widget _card(
    BuildContext context, {
    String? copy,
    Widget? footer,
    List<Widget> lead = const [],
    bool hero = true,
    bool closing = false,
    VoidCallback? onPressed,
    String? semanticHint,
  }) {
    final colors = context.colors;
    final type = context.type;
    final card = QuestionCard(
      eyebrow: eyebrow,
      prompt: prompt,
      hero: hero,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          ...lead,
          if (lead.isNotEmpty && copy != null)
            const SizedBox(height: AtchaSpace.xl),
          if (copy != null)
            Semantics(
              liveRegion: true,
              child: Text(
                copy,
                style: closing
                    ? type.quote.copyWith(color: colors.textPrimary)
                    : type.bodySmall.copyWith(color: colors.textSecondary),
              ),
            ),
        ],
      ),
      footer: footer,
    );
    if (onPressed == null) return card;
    return AtchaPressable(
      onPressed: onPressed,
      semanticHint: semanticHint,
      borderRadius: AtchaRadius.lgAll,
      builder: (context, state) => card,
    );
  }

  /// Your answer collapsed to one line, "Düzenle" at its edge: editing stays
  /// one tap away until the reveal without a row of its own.
  Widget _yourExcerpt(BuildContext context, AnswerSide you) => AnswerExcerpt(
    side: you,
    text: yourText ?? '',
    maxLines: 1,
    trailing: AtchaButton.tertiary(
      label: context.l10n.answerEdit,
      compact: true,
      onPressed: onEdit,
    ),
  );

  Widget _pair(AnswerSide you, AnswerSide partner) => AnswerExcerptPair(
    you: you,
    yourText: yourText ?? '',
    partner: partner,
    partnerText: partnerText ?? '',
    maxLines: 1,
  );

  static Widget _indent(Widget child) => Padding(
    padding: const EdgeInsetsDirectional.only(start: AtchaSpace.x3l),
    child: child,
  );

  List<Widget> _status(BuildContext context) {
    final kind = switch (card.delivery) {
      TodayDelivery.none => null,
      TodayDelivery.sending => StatusKind.sending,
      TodayDelivery.waiting => StatusKind.waiting,
      TodayDelivery.failed => StatusKind.failed,
    };
    if (kind == null) return const [];
    return [
      const SizedBox(height: AtchaSpace.md),
      StatusLine(kind: kind, onRetry: onRetry),
    ];
  }
}

/// Today's one quiet secondary line: text and a small arrow, a full
/// 48 dp target, never a card or a chip.
class TodaySecondaryLine extends StatelessWidget {
  const TodaySecondaryLine({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: label,
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.smAll,
      builder: (context, state) => Padding(
        padding: const EdgeInsets.symmetric(vertical: AtchaSpace.md),
        child: Row(
          children: [
            Flexible(
              child: Text(
                label,
                style: context.type.bodySmall.copyWith(
                  color: state.highlighted
                      ? colors.textPrimary
                      : colors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(width: AtchaSpace.sm),
            Icon(
              AtchaIcons.forward,
              size: AtchaIcons.scaled(context, AtchaIcons.sizeSmall),
              color: colors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

/// Placeholder for the hero while Today loads: the card's own shape, so
/// nothing jumps when content arrives. Never a spinner.
class TodayHeroSkeleton extends StatelessWidget {
  const TodayHeroSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return AtchaCard(
      child: Skeleton(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SkeletonBox(
              width: AtchaSpace.x4l + AtchaSpace.lg,
              height: AtchaSpace.md,
            ),
            const SizedBox(height: AtchaSpace.xl),
            SkeletonBox.lines(3, height: AtchaSpace.xl),
            const SizedBox(height: AtchaSpace.x2l),
            const FractionallySizedBox(
              widthFactor: 0.7,
              child: SkeletonBox(height: AtchaSpace.md),
            ),
            const SizedBox(height: AtchaSpace.x2l),
            const SkeletonBox(
              height: AtchaSpace.buttonHeight,
              radius: AtchaRadius.pillAll,
            ),
          ],
        ),
      ),
    );
  }
}
