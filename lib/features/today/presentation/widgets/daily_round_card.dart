import 'package:flutter/material.dart';

import '../../../../design/art/art.dart';
import '../../../../design/design.dart';
import '../../../play/presentation/play_format.dart';
import '../../domain/daily_round.dart';

/// One of Today's two rounds (Bugünün Quiz'i / Bugünün Oyunu): the family's
/// art on its own world, its name, the topic, and where the two of you are
/// with the five items. One tap opens the whole round.
class DailyRoundCard extends StatelessWidget {
  const DailyRoundCard({
    super.key,
    required this.label,
    required this.round,
    required this.partnerName,
    required this.onPressed,
  });

  /// "Bugünün Quiz'i" / "Bugünün Oyunu".
  final String label;
  final DailyRound round;
  final String partnerName;
  final VoidCallback onPressed;

  static const double artHeight = 64;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final r = round;
    final quiz = r.slot == 'quiz';
    final family = localized(context, r.title);
    final topic = r.packTitle == null ? null : localized(context, r.packTitle!);
    final state = r.state;
    final status = switch (state) {
      DailyRoundState.yourTurn when r.myAnswered == 0 => l10n.playStart,
      DailyRoundState.yourTurn => l10n.todayRoundContinue(
        r.myAnswered,
        r.total,
      ),
      DailyRoundState.waitingForPartner => l10n.todayRoundWaiting(partnerName),
      DailyRoundState.done =>
        r.messageCount > 0
            ? l10n.todayRoundDoneTalk(r.messageCount)
            : l10n.todayRoundDone,
    };
    final art = SizedBox(
      width: 64,
      height: 56,
      child: switch (AtchaArtwork.forGameType(r.gameTypeId)) {
        final a? => AtchaArt(a, maxHeight: 56),
        null => ArtObject(AtchaObject.forGameType(r.gameTypeId), size: 56),
      },
    );
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          family,
          style: type.headline.copyWith(
            color: colors.textPrimary,
            letterSpacing: 0,
          ),
        ),
        if (topic != null) ...[
          const SizedBox(height: 4),
          Text(
            quiz
                ? l10n.todayQuizInvitation(topic)
                : l10n.todayGameInvitation(topic),
            style: type.subhead.copyWith(color: colors.textSecondary),
          ),
        ],
      ],
    );
    final stacked = MediaQuery.textScalerOf(context).scale(1) >= 1.5;
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: [label, family, ?topic, status].join('. '),
      excludeChildSemantics: true,
      borderRadius: const BorderRadius.all(Radius.circular(24)),
      pressScale: context.motion.pressScaleSubtle,
      builder: (context, pressed) => Container(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        decoration: BoxDecoration(
          borderRadius: const BorderRadius.all(Radius.circular(24)),
          color: Color.lerp(
            quiz ? colors.todayQuiz : colors.todayGame,
            colors.textPrimary,
            pressed.highlighted ? 0.04 : 0,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Eyebrow(label, color: colors.textPrimary)),
                const SizedBox(width: 8),
                Text(
                  quiz
                      ? l10n.todayQuizSteps(r.total)
                      : l10n.todayGameSteps(r.total),
                  style: type.caption.copyWith(color: colors.textPrimary),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (stacked)
              words
            else
              Row(
                children: [
                  // Both rounds keep their art on the left; the daily
                  // question above carries its own on the right.
                  art,
                  const SizedBox(width: 14),
                  Expanded(child: words),
                ],
              ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    status,
                    style: type.button.copyWith(
                      fontSize: 13,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Icon(AtchaIcons.forward, size: 16, color: colors.textPrimary),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// A round's block while there is no round: a solo space (games need two)
/// or nothing chosen.
class DailyRoundPlaceholder extends StatelessWidget {
  const DailyRoundPlaceholder({
    super.key,
    required this.label,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final String label;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.all(Radius.circular(24)),
        color: context.veil(0.05),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Eyebrow(label, color: colors.textSecondary),
          const SizedBox(height: AtchaSpace.xs),
          Text(
            message,
            style: type.subhead.copyWith(color: colors.textSecondary),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: AtchaSpace.md),
            AtchaButton.secondary(label: actionLabel!, onPressed: onAction),
          ],
        ],
      ),
    );
  }
}
