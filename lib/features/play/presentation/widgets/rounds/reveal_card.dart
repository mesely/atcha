import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../../core/text/tr_case.dart';
import '../../../../../design/art/art.dart';
import '../../../../../design/design.dart';
import '../../../../question/domain/activity_item.dart';
import '../../../../question/domain/item_outcome.dart';
import '../../play_format.dart';
import 'round_look.dart';

/// One card of the results deck. Sealed it shows its back (the family's
/// world, the question, both of you answered); opened it flips to paper
/// with both answers, where you landed, and (prediction families) how each
/// guess went, including the verdict you owe on a free-text guess.
class RevealCard extends StatelessWidget {
  const RevealCard({
    super.key,
    required this.look,
    required this.item,
    required this.number,
    required this.total,
    required this.mine,
    required this.theirs,
    required this.myGuess,
    required this.theirGuess,
    required this.outcome,
    required this.myName,
    required this.partnerName,
    required this.opened,
    required this.onOpen,
    this.onJudge,
    this.judging = false,
  });

  final RoundLook look;
  final ActivityItem item;
  final int number;
  final int total;
  final AnswerValue? mine;
  final AnswerValue? theirs;

  /// Your guess of your partner's answer, and theirs of yours.
  final AnswerValue? myGuess;
  final AnswerValue? theirGuess;
  final ItemOutcome? outcome;
  final String myName;
  final String partnerName;
  final bool opened;
  final VoidCallback onOpen;

  /// Your verdict on your partner's free-text guess; null when none is due.
  final ValueChanged<PredictionVerdict>? onJudge;
  final bool judging;

  @override
  Widget build(BuildContext context) {
    return _Flip(
      flipped: opened,
      back: _CardBack(card: this),
      front: _CardFront(card: this),
    );
  }

  String text(BuildContext context, AnswerValue? v, {required bool mine}) =>
      v == null
      ? ''
      : roundAnswerText(
          context,
          item,
          v,
          answererName: mine ? myName : partnerName,
          otherName: mine ? partnerName : myName,
        );
}

/// A card turning over: the back rotates away, the front rotates in.
/// Reduced motion: a crossfade.
class _Flip extends StatelessWidget {
  const _Flip({required this.flipped, required this.back, required this.front});

  final bool flipped;
  final Widget back;
  final Widget front;

  @override
  Widget build(BuildContext context) {
    final motion = context.motion;
    if (context.reduceMotion) {
      return AnimatedSwitcher(
        duration: motion.base,
        child: KeyedSubtree(
          key: ValueKey(flipped),
          child: flipped ? front : back,
        ),
      );
    }
    return TweenAnimationBuilder<double>(
      tween: Tween(end: flipped ? 1 : 0),
      duration: motion.reveal,
      curve: AtchaMotion.emphasized,
      builder: (context, t, _) {
        final showFront = t >= 0.5;
        final angle = showFront ? (1 - t) * math.pi : -t * math.pi;
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.0012)
            ..rotateY(angle),
          child: showFront ? front : back,
        );
      },
    );
  }
}

class _CardBack extends StatelessWidget {
  const _CardBack({required this.card});

  final RevealCard card;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final world = card.look.world(context);
    return AtchaPressable(
      onPressed: card.onOpen,
      semanticLabel:
          '${l10n.deckCardOf(card.number, card.total)}. '
          '${localized(context, card.item.prompt)}',
      semanticHint: l10n.deckSealedHint,
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.xlAll,
      pressScale: context.motion.pressScaleSubtle,
      builder: (context, state) => Container(
        constraints: const BoxConstraints(minHeight: 400),
        padding: const EdgeInsets.fromLTRB(
          AtchaSpace.xl,
          AtchaSpace.x2l,
          AtchaSpace.xl,
          AtchaSpace.xl,
        ),
        decoration: BoxDecoration(
          borderRadius: AtchaRadius.xlAll,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.lerp(world.deep, world.ink, 0.12)!,
              colors.backgroundPrimary,
            ],
          ),
          border: Border.all(color: world.ink.withValues(alpha: 0.4)),
          boxShadow: colors.floatingShadow,
        ),
        child: Stack(
          children: [
            // A thin inner frame, like the back of a playing card.
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: AtchaRadius.lgAll,
                  border: Border.all(color: world.ink.withValues(alpha: 0.16)),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AtchaSpace.xl),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    trUpper(l10n.deckCardOf(card.number, card.total)),
                    style: type.overline.copyWith(color: world.ink),
                  ),
                  const SizedBox(height: AtchaSpace.lg),
                  ArtObject(
                    card.look.object,
                    size: 128,
                    glowColor: world.ink,
                  ).atchaBreathe(depth: 0.025),
                  const SizedBox(height: AtchaSpace.lg),
                  Text(
                    localized(context, card.item.prompt),
                    textAlign: TextAlign.center,
                    style: type.title3.copyWith(color: colors.textPrimary),
                  ),
                  const SizedBox(height: AtchaSpace.x2l),
                  PairedAvatars(
                    yourName: card.myName,
                    partnerName: card.partnerName,
                    size: 32,
                  ),
                  const SizedBox(height: AtchaSpace.md),
                  Text(
                    l10n.deckSealedHint,
                    textAlign: TextAlign.center,
                    style: type.caption.copyWith(color: colors.textSecondary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardFront extends StatelessWidget {
  const _CardFront({required this.card});

  final RevealCard card;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final item = card.item;
    final outcome = card.outcome;
    final binary =
        item.options.length == 2 &&
        (item.format == AnswerFormat.binary ||
            card.look.grammar == RoundGrammar.thisOrThat ||
            card.look.grammar == RoundGrammar.wouldYouRather ||
            card.look.grammar == RoundGrammar.flags);
    final same = item.mode == CompareMode.predict ? null : outcome?.same;

    final Widget landing;
    if (item.format == AnswerFormat.who) {
      landing = _WhoLanding(card: card);
    } else if (binary && item.mode != CompareMode.predict) {
      landing = _SplitLanding(card: card);
    } else {
      landing = _AnswerPair(card: card);
    }

    return PaperCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  trUpper(l10n.deckCardOf(card.number, card.total)),
                  style: type.overline.copyWith(color: colors.onPaperTertiary),
                ),
              ),
              if (same != null)
                _Chip(
                  icon: same ? AtchaIcons.agree : AtchaIcons.differ,
                  label: item.format == AnswerFormat.who
                      ? (same ? l10n.deckWhoSame : l10n.deckWhoDifferent)
                      : (same ? l10n.deckSame : l10n.deckDifferent),
                  color: same ? _sageOnPaper : _terracottaOnPaper,
                ),
            ],
          ),
          const SizedBox(height: AtchaSpace.md),
          Text(
            localized(context, item.prompt),
            style: type.headline.copyWith(color: colors.onPaper),
          ),
          const SizedBox(height: AtchaSpace.xl),
          landing.atchaEntrance(index: 2),
          if (item.mode == CompareMode.predict) ...[
            const SizedBox(height: AtchaSpace.xl),
            _Guesses(card: card).atchaEntrance(index: 5),
          ],
        ],
      ),
    );
  }
}

// Sage and terracotta darkened to read on paper (≥ 4.5:1 as text).
const _sageOnPaper = Color(0xFF3F6B44);
const _terracottaOnPaper = Color(0xFF9A4A33);
const _champagneOnPaper = Color(0xFF8A5F22);

class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.label, required this.color});

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AtchaSpace.md,
      vertical: AtchaSpace.xs,
    ),
    decoration: BoxDecoration(
      borderRadius: AtchaRadius.pillAll,
      color: color.withValues(alpha: 0.1),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: AtchaIcons.sizeSmall, color: color),
        const SizedBox(width: AtchaSpace.xs),
        Text(label, style: context.type.caption.copyWith(color: color)),
      ],
    ),
  );
}

/// Two options side by side; each of you stands under the one you chose.
class _SplitLanding extends StatelessWidget {
  const _SplitLanding({required this.card});

  final RevealCard card;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final item = card.item;
    String? id(AnswerValue? v) => v is ChoiceAnswer ? v.optionId : null;
    final mineId = id(card.mine);
    final theirsId = id(card.theirs);
    final flags = card.look.grammar == RoundGrammar.flags;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, option) in item.options.take(2).indexed) ...[
            if (i == 1) const SizedBox(width: AtchaSpace.md),
            Expanded(
              child: Builder(
                builder: (context) {
                  final you = mineId == option.id;
                  final them = theirsId == option.id;
                  final tint = flags
                      ? (option.id == 'green' || (option.id != 'red' && i == 1)
                            ? _sageOnPaper
                            : _terracottaOnPaper)
                      : (i == 0 ? colors.roseDeep : _champagneOnPaper);
                  final chosen = you || them;
                  return Container(
                    padding: const EdgeInsets.all(AtchaSpace.lg),
                    decoration: BoxDecoration(
                      borderRadius: AtchaRadius.mdAll,
                      color: tint.withValues(alpha: chosen ? 0.1 : 0.03),
                      border: Border.all(
                        color: tint.withValues(alpha: chosen ? 0.4 : 0.1),
                      ),
                    ),
                    child: Column(
                      children: [
                        if (flags) ...[
                          ArtObject(
                            option.id == 'green'
                                ? AtchaObject.greenFlag
                                : AtchaObject.redFlag,
                            size: 56,
                            glow: false,
                          ),
                          const SizedBox(height: AtchaSpace.xs),
                        ],
                        Text(
                          option.label.resolve(
                            Localizations.localeOf(context).languageCode,
                          ),
                          textAlign: TextAlign.center,
                          style: context.type.bodyStrong.copyWith(
                            color: chosen
                                ? colors.onPaper
                                : colors.onPaperTertiary,
                          ),
                        ),
                        const Spacer(),
                        const SizedBox(height: AtchaSpace.md),
                        SizedBox(
                          height: 36,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (you)
                                Avatar(
                                  initial: card.myName,
                                  size: 32,
                                  semanticLabel: card.myName,
                                ),
                              if (you && them)
                                const SizedBox(width: AtchaSpace.xs),
                              if (them)
                                Avatar(
                                  initial: card.partnerName,
                                  role: AvatarRole.partner,
                                  size: 32,
                                  semanticLabel: card.partnerName,
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Who each of you pointed at: your mark, an arrow, the person.
class _WhoLanding extends StatelessWidget {
  const _WhoLanding({required this.card});

  final RevealCard card;

  @override
  Widget build(BuildContext context) {
    Widget row({required bool mine}) {
      final v = mine ? card.mine : card.theirs;
      final pick = v is WhoAnswer ? v.pick : null;
      // "me" is the answerer: you pointing at yourself, or them at
      // themselves.
      final pickedMe = pick == null
          ? null
          : (mine ? pick == WhoPick.me : pick == WhoPick.partner);
      final pickedName = pickedMe == null
          ? '—'
          : (pickedMe ? card.myName : card.partnerName);
      final colors = context.colors;
      return Semantics(
        label: '${mine ? card.myName : card.partnerName}: $pickedName',
        excludeSemantics: true,
        child: Row(
          children: [
            Avatar(
              initial: mine ? card.myName : card.partnerName,
              role: mine ? AvatarRole.you : AvatarRole.partner,
              size: 28,
            ),
            const SizedBox(width: AtchaSpace.sm),
            Icon(
              AtchaIcons.forward,
              size: AtchaIcons.sizeSmall,
              color: colors.onPaperTertiary,
            ),
            const SizedBox(width: AtchaSpace.sm),
            if (pickedMe != null)
              Avatar(
                initial: pickedName,
                role: pickedMe ? AvatarRole.you : AvatarRole.partner,
                size: 48,
              ),
            const SizedBox(width: AtchaSpace.md),
            Expanded(
              child: Text(
                pickedName,
                style: context.type.title3.copyWith(color: colors.onPaper),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        row(mine: true),
        const SizedBox(height: AtchaSpace.lg),
        row(mine: false),
      ],
    );
  }
}

/// Both answers as quotes: yours first, your partner's indented.
class _AnswerPair extends StatelessWidget {
  const _AnswerPair({required this.card});

  final RevealCard card;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    Widget side({required bool mine}) => Padding(
      padding: EdgeInsets.only(left: mine ? 0 : AtchaSpace.xl),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Avatar(
            initial: mine ? card.myName : card.partnerName,
            role: mine ? AvatarRole.you : AvatarRole.partner,
            size: 28,
            semanticLabel: mine ? card.myName : card.partnerName,
          ),
          const SizedBox(width: AtchaSpace.md),
          Expanded(
            child: Text(
              card.text(context, mine ? card.mine : card.theirs, mine: mine),
              style: type.quote.copyWith(color: colors.onPaper),
            ),
          ),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        side(mine: true),
        const SizedBox(height: AtchaSpace.lg),
        Container(height: 1.5, color: colors.roseDeep.withValues(alpha: 0.35)),
        const SizedBox(height: AtchaSpace.lg),
        side(mine: false),
      ],
    );
  }
}

/// How each guess landed. A miss is a "Sürpriz" (something learned), a
/// free-text guess about you waits for your verdict.
class _Guesses extends StatelessWidget {
  const _Guesses({required this.card});

  final RevealCard card;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final outcome = card.outcome;

    (IconData, String, Color)? badge(
      PredictionResult? r, {
      required bool mine,
    }) => switch (r) {
      null => null,
      PredictionResult.hit => (
        AtchaIcons.checkFill,
        mine ? l10n.predictionHit : l10n.predictionPartnerHit,
        _sageOnPaper,
      ),
      PredictionResult.close => (
        AtchaIcons.check,
        l10n.predictionClose,
        _champagneOnPaper,
      ),
      PredictionResult.miss => (
        AtchaIcons.sparkle,
        l10n.predictionMiss,
        colors.roseDeep,
      ),
      PredictionResult.pending => (
        AtchaIcons.waiting,
        mine
            ? l10n.predictionPendingJudge(card.partnerName)
            : l10n.deckYourVerdict,
        colors.onPaperSecondary,
      ),
    };

    Widget line({required bool mine}) {
      final guess = mine ? card.myGuess : card.theirGuess;
      if (guess == null) return const SizedBox.shrink();
      final b = badge(
        mine ? outcome?.myPrediction : outcome?.partnerPrediction,
        mine: mine,
      );
      return Container(
        padding: const EdgeInsets.all(AtchaSpace.md),
        decoration: BoxDecoration(
          borderRadius: AtchaRadius.mdAll,
          color: colors.paperShade.withValues(alpha: 0.6),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              mine
                  ? l10n.predictionYourGuessAbout(card.partnerName)
                  : l10n.predictionTheirGuess(card.partnerName),
              style: type.caption.copyWith(color: colors.onPaperTertiary),
            ),
            const SizedBox(height: AtchaSpace.xs),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    // A guess is about the other person: their name is "me".
                    roundAnswerText(
                      context,
                      card.item,
                      guess,
                      answererName: mine ? card.partnerName : card.myName,
                      otherName: mine ? card.myName : card.partnerName,
                    ),
                    style: type.body.copyWith(color: colors.onPaper),
                  ),
                ),
                if (b != null) ...[
                  const SizedBox(width: AtchaSpace.sm),
                  _Chip(icon: b.$1, label: b.$2, color: b.$3),
                ],
              ],
            ),
          ],
        ),
      );
    }

    final mustJudge =
        card.onJudge != null &&
        outcome?.partnerPrediction == PredictionResult.pending;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        line(mine: true),
        const SizedBox(height: AtchaSpace.sm),
        line(mine: false),
        if (mustJudge) ...[
          const SizedBox(height: AtchaSpace.lg),
          Text(
            l10n.deckJudgeAsk(card.partnerName),
            style: type.bodyStrong.copyWith(color: colors.onPaper),
          ),
          const SizedBox(height: AtchaSpace.sm),
          Wrap(
            spacing: AtchaSpace.sm,
            runSpacing: AtchaSpace.sm,
            children: [
              for (final (verdict, label) in [
                (PredictionVerdict.exact, l10n.deckJudgeHit),
                (PredictionVerdict.close, l10n.deckJudgeClose),
                (PredictionVerdict.miss, l10n.deckJudgeMiss),
              ])
                _JudgeButton(
                  label: label,
                  enabled: !card.judging,
                  onPressed: () => card.onJudge!(verdict),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _JudgeButton extends StatelessWidget {
  const _JudgeButton({
    required this.label,
    required this.enabled,
    required this.onPressed,
  });

  final String label;
  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AtchaPressable(
      onPressed: enabled ? onPressed : null,
      semanticLabel: label,
      excludeChildSemantics: true,
      haptic: AtchaHaptic.selection,
      borderRadius: AtchaRadius.pillAll,
      builder: (context, state) => AnimatedContainer(
        duration: context.motion.fast,
        constraints: const BoxConstraints(
          minHeight: AtchaSpace.buttonHeightCompact,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AtchaSpace.lg,
          vertical: AtchaSpace.sm,
        ),
        decoration: BoxDecoration(
          borderRadius: AtchaRadius.pillAll,
          color: state.highlighted ? colors.wine700 : colors.wine900,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: context.type.buttonSmall.copyWith(
            color: colors.paperHighlight,
          ),
        ),
      ),
    );
  }
}
