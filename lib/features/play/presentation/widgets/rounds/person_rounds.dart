import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../../design/design.dart';
import '../../../../question/domain/activity_item.dart';
import '../../../../question/presentation/widgets/answer_composer.dart'
    show LetterComposer, ScaleComposer;
import '../../../../question/presentation/widgets/answer_frame.dart'
    show QuestionText;
import '../../../../question/presentation/widgets/hearts_rank.dart';
import '../../../../question/presentation/widgets/session_faces.dart';
import 'ladder_rounds.dart';
import 'round_choices.dart';
import 'round_turn.dart';

/// Ne Kadar Benziyoruz?: the question on taped paper under your own face (a
/// bust looking over it), answered for yourself on the page below; your
/// partner answers theirs, and the round's end sets the two side by side.
/// Words, a scale and hearts take the board's own instruments instead of a
/// card of choices.
class PredictComposer extends StatelessWidget {
  const PredictComposer({super.key, required this.turn});

  final RoundTurn turn;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final eyebrow = turn.aboutPartner
        ? aboutLabel(context, turn.partnerName)
        : l10n.roundStepYou;
    final prompt = turn.prompt(context);
    final input = roundInstrument(context, turn, choices: _Choices(turn: turn));
    final onCard =
        turn.item.format == AnswerFormat.choice ||
        turn.item.format == AnswerFormat.binary ||
        turn.item.format == AnswerFormat.who;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (onCard)
          RoundQuestionCard(
            look: turn.look,
            index: turn.index,
            eyebrow: eyebrow,
            prompt: prompt,
            partnerFace: turn.aboutPartner,
          )
        else
          RoundHeading(prompt: prompt, eyebrow: eyebrow),
        SizedBox(height: onCard ? 22 : 26),
        input,
      ],
    );
  }
}

/// The board's instrument for an item's format: ruled paper for words, coins
/// for a scale, hearts, the two of you, the ladder for a ranking; [choices]
/// for a card of options.
Widget roundInstrument(
  BuildContext context,
  RoundTurn turn, {
  required Widget choices,
}) {
  final ink = context.at.hue(turn.look.hue).ink;
  return switch (turn.item.format) {
    AnswerFormat.text => RoundPeekOver(
      index: turn.index,
      child: LetterComposer(
        controller: turn.textController,
        hint: context.l10n.answerTextHint,
        onChanged: (text) =>
            turn.onChanged(text.trim().isEmpty ? null : TextAnswer(text)),
      ),
    ),
    AnswerFormat.scale when turn.item.hearts => HeartsComposer(
      value: turn.scale,
      onChanged: (v) => turn.onChanged(ScaleAnswer(v)),
      minLabel: turn.scaleLabel(context, max: false),
      maxLabel: turn.scaleLabel(context, max: true),
      accent: ink,
    ),
    AnswerFormat.scale => ScaleComposer(
      value: turn.scale,
      onChanged: (v) => turn.onChanged(ScaleAnswer(v)),
      minLabel: turn.scaleLabel(context, max: false),
      maxLabel: turn.scaleLabel(context, max: true),
      accent: ink,
    ),
    AnswerFormat.who => RoundWhoPair(turn: turn),
    AnswerFormat.rank => RoundLadder(turn: turn),
    AnswerFormat.choice || AnswerFormat.binary => choices,
  };
}

/// "Bora hakkında": the card is about the partner (Bizim Quizimiz).
String aboutLabel(BuildContext context, String partnerName) {
  return context.l10n.roundsAbout(partnerName);
}

/// The options of a card as rows on felt; the one you chose is filled with
/// the family's hue.
class _Choices extends StatelessWidget {
  const _Choices({required this.turn});

  final RoundTurn turn;

  @override
  Widget build(BuildContext context) {
    final picked = turn.choice;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, option) in turn.item.options.indexed) ...[
          if (i > 0) const SizedBox(height: 10),
          RoundChoice(
            label: turn.optionLabel(context, option),
            selected: picked == option.id,
            dimmed: picked != null && picked != option.id,
            hue: turn.look.hue,
            leading: RoundLetter(i, selected: picked == option.id),
            onPressed: () => turn.onChanged(ChoiceAnswer(option.id)),
          ).atchaEntrance(index: i),
        ],
      ],
    );
  }
}

/// Hangimiz Daha…?: the question on a taped paper, like every other card of
/// a round, and the two of you as two tall tiles with your faces under it;
/// the one you point at is filled with the family's hue. Your faces are the
/// answers here, so no bust looks over the paper.
class WhoMoreComposer extends StatelessWidget {
  const WhoMoreComposer({super.key, required this.turn});

  final RoundTurn turn;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AtPaper(
          padding: const EdgeInsets.fromLTRB(24, 26, 24, 26),
          tapes: [AtTapeSpec(turn.look.hue, right: 30, tilt: 4)],
          child: QuestionText(
            turn.prompt(context),
            size: 24,
            line: 30,
            color: at.ink,
          ),
        ),
        const SizedBox(height: 22),
        RoundWhoPair(turn: turn),
      ],
    );
  }
}

/// You and your partner side by side, "ya da" on the seam: the answer to a
/// "who" item.
class RoundWhoPair extends StatelessWidget {
  const RoundWhoPair({super.key, required this.turn});

  final RoundTurn turn;

  @override
  Widget build(BuildContext context) {
    final pick = turn.who;
    final hue = turn.look.hue;
    return Stack(
      alignment: Alignment.topCenter,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _Person(
                name: turn.myName,
                partner: false,
                hue: hue,
                selected: pick == WhoPick.me,
                dimmed: pick == WhoPick.partner,
                onPressed: () => turn.onChanged(const WhoAnswer(WhoPick.me)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _Person(
                name: turn.partnerName,
                partner: true,
                hue: hue,
                selected: pick == WhoPick.partner,
                dimmed: pick == WhoPick.me,
                onPressed: () =>
                    turn.onChanged(const WhoAnswer(WhoPick.partner)),
              ),
            ),
          ],
        ),
        // On the seam, level with the two faces.
        Positioned(
          top: _Person.top + _Person.faceFor(context) / 2 - 22,
          child: const IgnorePointer(child: RoundOrCoin(size: 44)),
        ),
      ],
    );
  }
}

class _Person extends StatelessWidget {
  const _Person({
    required this.name,
    required this.partner,
    required this.hue,
    required this.selected,
    required this.dimmed,
    required this.onPressed,
  });

  final String name;
  final bool partner;
  final AtHue hue;
  final bool selected;
  final bool dimmed;
  final VoidCallback onPressed;

  /// The felt above the face: a portrait card, the face its subject.
  static const double top = 36;

  /// The face: large, as wide as half the page allows.
  static double faceFor(BuildContext context) {
    final page = math.min(MediaQuery.sizeOf(context).width, 560.0) - 48;
    return math.min(116, (page - 12) / 2 - 28);
  }

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final motion = context.motion;
    final text = Text(
      name,
      textAlign: TextAlign.center,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AtType.rowTitle.copyWith(
        fontSize: 18,
        color: selected ? const Color(0xFF2B0B17) : at.ivory,
      ),
    );
    return AtchaPressable(
      onPressed: onPressed,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      selectionHaptic: true,
      semanticLabel: name,
      excludeChildSemantics: true,
      borderRadius: BorderRadius.circular(22),
      minSize: const Size(double.infinity, 56),
      // The pick shows by its fill, never by growing over its neighbour.
      builder: (context, state) => AnimatedOpacity(
        duration: motion.base,
        opacity: dimmed ? .62 : 1,
        child: AtFelt(
          radius: 22,
          color: selected ? at.hue(hue).ink : null,
          padding: const EdgeInsets.fromLTRB(10, top, 10, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SessionFace(
                partner: partner,
                size: faceFor(context),
                onPaper: selected,
                ringWidth: 3,
              ),
              const SizedBox(height: 24),
              text,
            ],
          ),
        ),
      ),
    );
  }
}
