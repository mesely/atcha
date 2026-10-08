import 'package:flutter/material.dart';

import '../../../../design/art/art.dart';
import '../../../../design/design.dart';
import '../../../play/presentation/hub/play_visuals.dart';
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

  static const double artHeight = 88;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final r = round;
    final world = familyWorld(context, r.gameTypeId);
    final family = localized(context, r.title);
    final topic = r.packTitle == null ? null : localized(context, r.packTitle!);
    final state = r.state;
    final status = switch (state) {
      DailyRoundState.yourTurn when r.myAnswered == 0 =>
        l10n.todayRoundStart(r.total),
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
    final emphasised = state != DailyRoundState.waitingForPartner;
    final fallback = ArtObject(
      AtchaObject.forGameType(r.gameTypeId),
      size: artHeight,
      glowColor: world.ink,
      objectScale: 0.72,
    );
    final art = switch (AtchaArtwork.forGameType(r.gameTypeId)) {
      final a? => AtchaArt(
        a,
        maxHeight: artHeight,
        alignment: Alignment.centerRight,
        fallback: fallback,
      ),
      null => fallback,
    };

    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: type.footnote.copyWith(
            color: world.ink,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AtchaSpace.xs),
        Text(
          family,
          style: type.headline.copyWith(color: colors.textPrimary),
        ),
        if (topic != null) ...[
          const SizedBox(height: 2),
          Text(
            l10n.todayRoundTopic(topic),
            style: type.subhead.copyWith(color: colors.textSecondary),
          ),
        ],
        const SizedBox(height: AtchaSpace.md),
        Row(
          children: [
            Flexible(
              child: Text(
                status,
                style: type.footnote.copyWith(
                  color: emphasised ? colors.textPrimary : colors.textSecondary,
                  fontWeight: emphasised ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
            const SizedBox(width: AtchaSpace.xs),
            Icon(
              state == DailyRoundState.done
                  ? AtchaIcons.talk
                  : state == DailyRoundState.waitingForPartner
                  ? AtchaIcons.waiting
                  : AtchaIcons.forward,
              size: AtchaIcons.scaled(context, AtchaIcons.sizeSmall),
              color: emphasised ? colors.textPrimary : colors.textSecondary,
            ),
          ],
        ),
        if (r.total > 0 && state != DailyRoundState.done) ...[
          const SizedBox(height: AtchaSpace.sm),
          _Dots(
            total: r.total,
            mine: r.myAnswered,
            partner: r.partnerAnswered,
            ink: world.ink,
          ),
        ],
      ],
    );

    final stacked = MediaQuery.textScalerOf(context).scale(1) >= 1.5;
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: [label, family, ?topic, status].join('. '),
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.lgAll,
      pressScale: context.motion.pressScaleSubtle,
      builder: (context, pressed) => AnimatedContainer(
        duration: context.motion.fast,
        clipBehavior: Clip.antiAlias,
        padding: const EdgeInsets.fromLTRB(
          AtchaSpace.lg,
          AtchaSpace.lg,
          AtchaSpace.md,
          AtchaSpace.lg,
        ),
        decoration: BoxDecoration(
          borderRadius: AtchaRadius.lgAll,
          gradient: world.tileGradient,
          border: Border.all(
            color: world.ink.withValues(
              alpha: pressed.highlighted ? 0.42 : (emphasised ? 0.24 : 0.14),
            ),
          ),
        ),
        child: stacked
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: artHeight * 0.8, child: art),
                  const SizedBox(height: AtchaSpace.sm),
                  words,
                ],
              )
            : Row(
                children: [
                  Expanded(child: words),
                  const SizedBox(width: AtchaSpace.sm),
                  SizedBox(width: 104, height: artHeight, child: art),
                ],
              ),
      ),
    );
  }
}

/// Five quiet dots: yours filled as you go; your partner's progress as a
/// small rose mark under each. No percentages, no pressure.
class _Dots extends StatelessWidget {
  const _Dots({
    required this.total,
    required this.mine,
    required this.partner,
    required this.ink,
  });

  final int total;
  final int mine;
  final int partner;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ExcludeSemantics(
      child: Row(
        children: [
          for (var i = 0; i < total; i++) ...[
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedContainer(
                  duration: context.motion.base,
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i < mine ? ink : Colors.transparent,
                    border: Border.all(color: ink.withValues(alpha: 0.6)),
                  ),
                ),
                const SizedBox(height: 3),
                Container(
                  width: 4,
                  height: 2,
                  decoration: BoxDecoration(
                    borderRadius: AtchaRadius.pillAll,
                    color: i < partner
                        ? colors.rose
                        : colors.rose.withValues(alpha: 0),
                  ),
                ),
              ],
            ),
            if (i < total - 1) const SizedBox(width: AtchaSpace.xs + 2),
          ],
        ],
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
      padding: const EdgeInsets.all(AtchaSpace.lg),
      decoration: BoxDecoration(
        borderRadius: AtchaRadius.lgAll,
        color: context.veil(0.05),
        border: Border.all(color: context.veil(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: type.footnote.copyWith(
              color: colors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AtchaSpace.xs),
          Text(message, style: type.subhead.copyWith(color: colors.textSecondary)),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: AtchaSpace.md),
            AtchaButton.secondary(label: actionLabel!, onPressed: onAction),
          ],
        ],
      ),
    );
  }
}
