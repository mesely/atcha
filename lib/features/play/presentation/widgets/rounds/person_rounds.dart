import 'package:flutter/material.dart';

import '../../../../../design/art/art.dart';
import '../../../../../design/design.dart';
import '../../../../question/domain/activity_item.dart';
import '../../play_format.dart';
import 'round_look.dart';
import 'round_stage.dart';
import 'round_turn.dart';

/// Beni Ne Kadar Tanıyorsun?: two clearly different halves. Your answer is
/// written on ivory paper under your own mark; your guess of your
/// partner's sits on a rose, dashed card under theirs, with your answer
/// folded away above it. The two can't be mistaken for each other.
class PredictComposer extends StatelessWidget {
  const PredictComposer({super.key, required this.turn});

  final RoundTurn turn;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final world = turn.look.world(context);
    final steps = roundSteps(turn.look, turn.item);
    final sealed = turn.sealed;

    final track = StepTrack(
      steps: steps,
      current: turn.step,
      myName: turn.myName,
      partnerName: turn.partnerName,
    );

    if (!turn.guessing) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          track,
          const SizedBox(height: AtchaSpace.xl),
          Stack(
            clipBehavior: Clip.none,
            children: [
              PaperCard(
                tilt: -0.012,
                stack: 1,
                child: Builder(
                  builder: (context) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      RoundStepLabel(
                        label: l10n.roundStepYou,
                        color: colors.onPaperSecondary,
                        leading: Avatar(initial: turn.myName, size: 22),
                      ),
                      const SizedBox(height: AtchaSpace.lg),
                      Padding(
                        padding: const EdgeInsets.only(right: AtchaSpace.x2l),
                        child: Text(
                          turn.prompt(context),
                          style: type.title2.copyWith(color: colors.onPaper),
                          textScaler: AtchaType.displayScaler(context),
                        ),
                      ),
                      const SizedBox(height: AtchaSpace.xl),
                      _PredictInput(turn: turn),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: -AtchaSpace.x2l,
                right: -AtchaSpace.md,
                child: ArtObject(
                  turn.look.object,
                  size: 88,
                  tilt: 10,
                  glowColor: world.ink,
                ),
              ),
            ],
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        track,
        const SizedBox(height: AtchaSpace.xl),
        if (sealed != null) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AtchaSpace.lg),
            child: SealedStrip(
              label: l10n.roundStepYou,
              text: roundAnswerText(
                context,
                turn.item,
                sealed,
                answererName: turn.myName,
                otherName: turn.partnerName,
              ),
              role: AvatarRole.you,
              name: turn.myName,
            ),
          ),
          const SizedBox(height: AtchaSpace.lg),
        ],
        // Your partner's world: a rose card under their mark, leaning the
        // other way from your ivory one.
        Transform.rotate(
          angle: 0.01,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: AtchaRadius.lgAll,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [colors.roseLight, colors.roseFill],
              ),
              boxShadow: [
                ...colors.paperShadow,
                ...colors.glowShadow(colors.roseFill, strength: 0.6),
              ],
            ),
            child: DashedOutline(
              color: colors.roseDeep.withValues(alpha: 0.45),
              child: Padding(
                padding: const EdgeInsets.all(AtchaSpace.xl),
                child: HeroScope(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Avatar(
                            initial: turn.partnerName,
                            role: AvatarRole.partner,
                            size: 44,
                          ),
                          const SizedBox(width: AtchaSpace.md),
                          Expanded(
                            child: Text(
                              l10n.roundStepGuess(turn.partnerName),
                              style: type.headline.copyWith(
                                color: colors.wine900,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AtchaSpace.lg),
                      Text(
                        turn.prompt(context),
                        style: type.title3.copyWith(color: colors.onPaper),
                      ),
                      const SizedBox(height: AtchaSpace.xl),
                      _PredictInput(turn: turn),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The input of a prediction step, by format: rows, the scale or text.
class _PredictInput extends StatelessWidget {
  const _PredictInput({required this.turn});

  final RoundTurn turn;

  @override
  Widget build(BuildContext context) {
    switch (turn.item.format) {
      case AnswerFormat.text:
        return RoundTextInput(turn: turn);
      case AnswerFormat.scale:
        return ScalePicker(
          value: turn.scale,
          onChanged: (v) => turn.onChanged(ScaleAnswer(v)),
          minLabel: turn.scaleLabel(context, max: false),
          maxLabel: turn.scaleLabel(context, max: true),
        );
      case AnswerFormat.who:
        return _WhoPair(turn: turn, compact: true);
      case AnswerFormat.choice:
      case AnswerFormat.binary:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, option) in turn.item.options.indexed) ...[
              if (i > 0) const SizedBox(height: AtchaSpace.sm),
              RoundOptionRow(
                label: turn.optionLabel(context, option),
                selected: turn.choice == option.id,
                partner: turn.guessing,
                onPressed: () => turn.onChanged(ChoiceAnswer(option.id)),
              ),
            ],
          ],
        );
    }
  }
}

/// One option as a row. Selecting yours turns it to ivory (on paper: wine);
/// a guess about your partner lights it rose.
class RoundOptionRow extends StatelessWidget {
  const RoundOptionRow({
    super.key,
    required this.label,
    required this.selected,
    required this.onPressed,
    this.partner = false,
    this.leading,
    this.trailing,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;
  final bool partner;
  final Widget? leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final motion = context.motion;
    final onPaper = context.onPaper;
    final fill = partner
        ? (onPaper ? colors.ink : colors.rose)
        : (onPaper ? colors.ink : colors.selectedFill);
    final fillInk = partner
        ? (onPaper ? colors.paperHighlight : colors.onSelected)
        : (onPaper ? colors.paperHighlight : colors.onSelected);
    final ink = context.ink;
    return AtchaPressable(
      onPressed: onPressed,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      selectionHaptic: true,
      semanticLabel: label,
      excludeChildSemantics: true,
      focusRingColor: onPaper ? colors.onPaper : null,
      minSize: const Size(double.infinity, AtchaSpace.buttonHeight),
      builder: (context, state) => AnimatedContainer(
        duration: motion.slow,
        curve: motion.snapCurve,
        constraints: const BoxConstraints(minHeight: AtchaSpace.buttonHeight),
        padding: const EdgeInsets.symmetric(
          horizontal: AtchaSpace.lg,
          vertical: AtchaSpace.md,
        ),
        decoration: BoxDecoration(
          color: selected
              ? fill
              : partner && onPaper
              // Pills of light on the rose card: clearly there to tap.
              ? colors.paperHighlight.withValues(
                  alpha: state.highlighted ? 0.75 : 0.6,
                )
              : partner
              ? colors.backgroundPrimary.withValues(
                  alpha: state.highlighted ? 0.82 : 0.68,
                )
              : ink.withValues(
                  alpha: state.highlighted ? 0.08 : (onPaper ? 0.04 : 0.06),
                ),
          borderRadius: AtchaRadius.mdAll,
          border: Border.all(
            color: selected
                ? fill
                : partner && !onPaper
                ? colors.rose.withValues(alpha: 0.65)
                : partner
                ? colors.roseDeep.withValues(alpha: 0.2)
                : context.hairline,
          ),
        ),
        child: Row(
          children: [
            if (leading != null) ...[
              leading!,
              const SizedBox(width: AtchaSpace.md),
            ],
            Expanded(
              child: Text(
                label,
                style: (selected ? type.bodyStrong : type.body).copyWith(
                  color: selected ? fillInk : ink,
                ),
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: AtchaSpace.sm),
              trailing!,
            ],
            const SizedBox(width: AtchaSpace.sm),
            AnimatedSwitcher(
              duration: motion.base,
              child: selected
                  ? Icon(
                      AtchaIcons.checkFill,
                      key: const ValueKey(true),
                      size: AtchaIcons.size,
                      color: fillInk,
                    )
                  : Container(
                      key: const ValueKey(false),
                      width: AtchaIcons.size,
                      height: AtchaIcons.size,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: context.inkSecondary),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Hangimiz Daha…?: the two of you, centred. Big marks with names; the one
/// you point at steps forward into a spotlight and gets a small crown,
/// the other steps back.
class WhoMoreComposer extends StatelessWidget {
  const WhoMoreComposer({super.key, required this.turn});

  final RoundTurn turn;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          turn.prompt(context),
          textAlign: TextAlign.center,
          style: type.title1.copyWith(color: colors.textPrimary),
          textScaler: AtchaType.displayScaler(context),
        ),
        const SizedBox(height: AtchaSpace.x3l),
        _WhoPair(turn: turn),
        const SizedBox(height: AtchaSpace.x2l),
        Text(
          context.l10n.roundWhoHint,
          textAlign: TextAlign.center,
          style: type.caption.copyWith(color: colors.textTertiary),
        ),
      ],
    );
  }
}

class _WhoPair extends StatelessWidget {
  const _WhoPair({required this.turn, this.compact = false});

  final RoundTurn turn;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final pick = turn.who;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _Person(
            name: turn.myName,
            role: AvatarRole.you,
            selected: pick == WhoPick.me,
            dimmed: pick == WhoPick.partner,
            compact: compact,
            onPressed: () => turn.onChanged(const WhoAnswer(WhoPick.me)),
          ),
        ),
        Padding(
          padding: EdgeInsets.only(top: compact ? 24 : 64),
          child: Text(
            context.l10n.roundOr,
            style: context.type.subhead.copyWith(color: context.inkSecondary),
          ),
        ),
        Expanded(
          child: _Person(
            name: turn.partnerName,
            role: AvatarRole.partner,
            selected: pick == WhoPick.partner,
            dimmed: pick == WhoPick.me,
            compact: compact,
            onPressed: () => turn.onChanged(const WhoAnswer(WhoPick.partner)),
          ),
        ),
      ],
    );
  }
}

class _Person extends StatelessWidget {
  const _Person({
    required this.name,
    required this.role,
    required this.selected,
    required this.dimmed,
    required this.onPressed,
    this.compact = false,
  });

  final String name;
  final AvatarRole role;
  final bool selected;
  final bool dimmed;
  final bool compact;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final motion = context.motion;
    final size = compact ? 64.0 : 116.0;
    final mine = role == AvatarRole.you;
    final light = mine ? colors.paperHighlight : colors.rose;
    return AtchaPressable(
      onPressed: onPressed,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      selectionHaptic: true,
      semanticLabel: name,
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.xlAll,
      builder: (context, state) => AnimatedOpacity(
        duration: motion.slow,
        opacity: dimmed ? 0.4 : 1,
        child: AnimatedScale(
          duration: motion.slow,
          curve: motion.snapCurve,
          scale: selected ? 1.08 : (dimmed ? 0.9 : 1),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AtchaSpace.sm),
            child: Column(
              children: [
                SizedBox(
                  width: size * 1.7,
                  height: size * 1.25,
                  child: Stack(
                    alignment: Alignment.center,
                    clipBehavior: Clip.none,
                    children: [
                      // The spotlight under the one you point at.
                      AnimatedOpacity(
                        duration: motion.slow,
                        opacity: selected ? 1 : 0,
                        child: Container(
                          width: size * 1.7,
                          height: size * 1.25,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                light.withValues(alpha: 0.32),
                                light.withValues(alpha: 0),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Avatar(initial: name, role: role, size: size),
                      if (!compact)
                        Positioned(
                          top: -AtchaSpace.x2l,
                          child: AnimatedScale(
                            duration: motion.slow,
                            curve: AtchaMotion.pop,
                            scale: selected ? 1 : 0,
                            child: const ArtObject(
                              AtchaObject.crown,
                              size: 76,
                              objectScale: 0.8,
                              tilt: mineTilt,
                              glow: false,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                SizedBox(height: compact ? AtchaSpace.xs : AtchaSpace.md),
                Text(
                  name,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: (compact ? type.bodyStrong : type.title3).copyWith(
                    color: selected
                        ? (context.onPaper ? context.ink : light)
                        : context.ink,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static const double mineTilt = -12;
}
