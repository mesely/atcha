import 'package:flutter/material.dart';

import '../../../../../design/art/art.dart';
import '../../../../../design/design.dart';
import '../../../../question/domain/activity_item.dart';
import '../../../../question/presentation/widgets/hearts_rank.dart';
import '../../../../session/presentation/avatar_providers.dart';
import 'round_stage.dart';
import 'round_turn.dart';

/// Ne Kadar Benziyoruz?: the question on ivory paper under your own mark,
/// answered for yourself; your partner answers theirs, and the round's end
/// sets the two side by side.
class PredictComposer extends StatelessWidget {
  const PredictComposer({super.key, required this.turn});

  final RoundTurn turn;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        PaperCard(
          stack: 1,
          child: Builder(
            builder: (context) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                RoundStepLabel(
                  label: turn.guessing
                      ? guessLabel(context, turn.partnerName)
                      : l10n.roundStepYou,
                  color: colors.onPaperSecondary,
                  leading: SessionAvatar(
                    initial: turn.guessing ? turn.partnerName : turn.myName,
                    size: 22,
                  ),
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
          child: ObjectGlyph(turn.look.object, size: 72),
        ),
      ],
    );
  }
}

/// "Tahminin · Bora": the card asks what you think the partner said.
String guessLabel(BuildContext context, String partnerName) {
  final en = Localizations.localeOf(context).languageCode == 'en';
  return en ? 'Your guess · $partnerName' : 'Tahminin · $partnerName';
}

/// The input of a self-answer item, by format: rows, the scale or text.
class _PredictInput extends StatelessWidget {
  const _PredictInput({required this.turn});

  final RoundTurn turn;

  @override
  Widget build(BuildContext context) {
    switch (turn.item.format) {
      case AnswerFormat.text:
        return RoundTextInput(turn: turn);
      case AnswerFormat.scale when turn.item.hearts:
        return HeartsComposer(
          value: turn.scale,
          onChanged: (v) => turn.onChanged(ScaleAnswer(v)),
          minLabel: turn.scaleLabel(context, max: false),
          maxLabel: turn.scaleLabel(context, max: true),
          onPaper: true,
        );
      case AnswerFormat.rank:
        return RankComposer(
          item: turn.item,
          value: turn.rank,
          onChanged: (order) => turn.onChanged(RankAnswer(order)),
          onPaper: true,
        );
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
        ? (onPaper ? colors.paperSelection : colors.rose)
        : (onPaper ? colors.paperSelection : colors.selectedFill);
    final fillInk = partner
        ? (onPaper ? colors.onPaperSelection : colors.onSelected)
        : (onPaper ? colors.onPaperSelection : colors.onSelected);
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
        duration: motion.fast,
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
        duration: motion.fast,
        opacity: dimmed ? 0.4 : 1,
        child: AnimatedScale(
          duration: motion.fast,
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
                        duration: motion.fast,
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
                      SessionAvatar(initial: name, role: role, size: size),
                      if (!compact)
                        Positioned(
                          top: -AtchaSpace.x2l,
                          child: AnimatedScale(
                            duration: motion.fast,
                            curve: AtchaMotion.pop,
                            scale: selected ? 1 : 0,
                            child: const ObjectGlyph(
                              AtchaObject.peopleHugging,
                              size: 76,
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
}
