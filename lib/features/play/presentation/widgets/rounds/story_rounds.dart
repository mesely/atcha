import 'package:flutter/material.dart';

import '../../../../../design/design.dart';
import '../../../../question/domain/activity_item.dart';
import '../../../../question/presentation/widgets/answer_composer.dart'
    show LetterComposer, ScaleComposer;
import '../../../../question/presentation/widgets/hearts_rank.dart';
import '../../play_format.dart';
import 'person_rounds.dart';
import 'round_choices.dart';
import 'round_look.dart';
import 'round_turn.dart';

/// Hangi Bayrak?: the situation on taped paper, then the flags: red and
/// green, and since 1.2 (Neşter II) a grey one between them for "it depends,
/// we should talk". Raising one plants it: the paper leans toward it (grey
/// keeps it upright) and the flag stands on paper of its own.
class FlagsComposer extends StatelessWidget {
  const FlagsComposer({super.key, required this.turn});

  final RoundTurn turn;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final motion = context.motion;
    final at = context.at;
    final options = turn.item.options;
    final three = options.length == 3;
    ItemOption? find(String id, int fallback) {
      for (final o in options) {
        if (o.id == id) return o;
      }
      return options.length > fallback ? options[fallback] : null;
    }

    final red = find('red', 0);
    final grey = three ? find('grey', 1) : null;
    final green = find('green', three ? 2 : 1);
    final flags = [
      if (red != null) (red, 'red', -1.0),
      if (grey != null) (grey, 'grey', 0.0),
      if (green != null) (green, 'green', 1.0),
    ];
    final picked = turn.choice;
    double lean = 0;
    for (final (o, _, l) in flags) {
      if (o.id == picked) lean = l;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween(end: lean),
          duration: motion.base,
          curve: motion.snapCurve,
          builder: (context, lean, child) => Transform.rotate(
            angle: 0.016 * lean,
            child: Transform.translate(
              offset: Offset(4 * lean, 0),
              child: child,
            ),
          ),
          child: RoundQuestionCard(
            look: turn.look,
            index: turn.index,
            eyebrow: turn.aboutPartner
                ? aboutLabel(context, turn.partnerName)
                : l10n.roundStepYou,
            prompt: turn.prompt(context),
            partnerFace: turn.aboutPartner,
          ),
        ),
        const SizedBox(height: 24),
        Text(
          l10n.roundFlagAsk,
          textAlign: TextAlign.center,
          style: AtType.small.copyWith(color: at.ivory2),
        ),
        const SizedBox(height: 14),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, (option, flag, l)) in flags.indexed) ...[
                if (i > 0) SizedBox(width: three ? 8 : 12),
                Expanded(
                  child: _FlagTile(
                    turn: turn,
                    option: option,
                    flag: flag,
                    compact: three,
                    selected: picked == option.id,
                    dimmed: picked != null && picked != option.id,
                    lean: l,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _FlagTile extends StatelessWidget {
  const _FlagTile({
    required this.turn,
    required this.option,
    required this.flag,
    required this.selected,
    required this.dimmed,
    required this.lean,
    this.compact = false,
  });

  final RoundTurn turn;
  final ItemOption option;

  /// `red`, `grey` or `green`.
  final String flag;

  /// Three flags share the row: a smaller flag and label.
  final bool compact;
  final bool selected;
  final bool dimmed;
  final double lean;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final motion = context.motion;
    final label = turn
        .optionLabel(context, option)
        .replaceAll(
          RegExp(
            r'[\u{1F6A9}\u{1F7E2}\u{1F7E9}\u{1F7E5}\u{1F534}\u{FE0F}]',
            unicode: true,
          ),
          '',
        )
        .trim();
    final body = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedRotation(
          duration: motion.base,
          curve: AtchaMotion.pop,
          turns: selected ? lean * 0.02 : 0,
          child: AtFlag(
            green: flag == 'green',
            grey: flag == 'grey',
            height: compact ? 72 : 92,
          ),
        ),
        SizedBox(height: compact ? 10 : 14),
        // The everyday words first, the flag's name under them (the panel's
        // 50s couple did not know a "gri bayrak").
        Text(
          switch (flag) {
            'red' => context.l10n.flagHintRed,
            'grey' => context.l10n.flagHintGrey,
            _ => context.l10n.flagHintGreen,
          },
          textAlign: TextAlign.center,
          style: AtType.rowTitle.copyWith(
            fontSize: compact ? 14 : 16,
            color: selected ? at.ink : at.ivory,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          textAlign: TextAlign.center,
          style: AtType.cap.copyWith(color: selected ? at.ink2 : at.ivory3),
        ),
      ],
    );
    final pad = compact
        ? const EdgeInsets.fromLTRB(6, 16, 6, 16)
        : const EdgeInsets.fromLTRB(10, 20, 10, 20);
    return AtchaPressable(
      onPressed: () => turn.onChanged(ChoiceAnswer(option.id)),
      selected: selected,
      inMutuallyExclusiveGroup: true,
      selectionHaptic: true,
      semanticLabel: label,
      excludeChildSemantics: true,
      borderRadius: BorderRadius.circular(22),
      builder: (context, state) => AnimatedScale(
        duration: motion.slow,
        curve: motion.snapCurve,
        scale: selected ? 1.03 : (dimmed ? .97 : 1),
        child: AnimatedOpacity(
          duration: motion.base,
          opacity: dimmed ? .62 : 1,
          child: selected
              ? AtPaper(
                  tilt: lean * 1.2,
                  padding: pad,
                  child: SizedBox(width: double.infinity, child: body),
                )
              : AtFelt(
                  radius: 22,
                  padding: pad,
                  child: SizedBox(width: double.infinity, child: body),
                ),
        ),
      ),
    );
  }
}

/// Sen Olsan Ne Yapardın?: the situation read like a few lines of a short
/// story on a taped page, then the question, then the paths you could take,
/// lettered.
class ScenarioComposer extends StatelessWidget {
  const ScenarioComposer({super.key, required this.turn});

  final RoundTurn turn;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    final (situation, question) = splitScenario(turn.prompt(context));
    final picked = turn.choice;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RoundQuestionCard(
          look: turn.look,
          index: turn.index,
          eyebrow: l10n.roundScenarioEyebrow(turn.index),
          prompt: situation,
          story: true,
        ),
        const SizedBox(height: 26),
        Text(
          question ?? l10n.roundScenarioYou,
          textScaler: AtchaType.displayScaler(context),
          style: AtType.h3.copyWith(
            fontSize: 22,
            height: 28 / 22,
            color: at.ivory,
          ),
        ),
        const SizedBox(height: 16),
        for (final (i, option) in turn.item.options.indexed) ...[
          if (i > 0) const SizedBox(height: 10),
          RoundChoice(
            label: turn.optionLabel(context, option),
            selected: picked == option.id,
            dimmed: picked != null && picked != option.id,
            hue: turn.look.hue,
            leading: RoundLetter(i, selected: picked == option.id),
            onPressed: () => turn.onChanged(ChoiceAnswer(option.id)),
          ),
        ],
      ],
    );
  }
}

/// The look of Bizim Quizimiz (and of the retired 1.0.5 family it inherited
/// it from, whose rounds remain in history): the question on the canvas and
/// each format on its own instrument: coins for a scale, big lettered tiles
/// for choices, ruled paper for words.
class GuessComposer extends StatelessWidget {
  const GuessComposer({super.key, required this.turn});

  final RoundTurn turn;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ink = context.at.hue(turn.look.hue).ink;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RoundHeading(
          prompt: turn.prompt(context),
          eyebrow: turn.aboutPartner
              ? aboutLabel(context, turn.partnerName)
              : l10n.roundStepYou,
        ),
        const SizedBox(height: 26),
        switch (turn.item.format) {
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
          AnswerFormat.text => RoundPeekOver(
            index: turn.index,
            child: LetterComposer(
              controller: turn.textController,
              hint: l10n.answerTextHint,
              onChanged: (text) =>
                  turn.onChanged(text.trim().isEmpty ? null : TextAnswer(text)),
            ),
          ),
          AnswerFormat.choice || AnswerFormat.binary => _GuessGrid(turn: turn),
          AnswerFormat.who => RoundWhoPair(turn: turn),
          AnswerFormat.rank => RankComposer(
            item: turn.item,
            value: turn.rank,
            onChanged: (order) => turn.onChanged(RankAnswer(order)),
            accent: ink,
          ),
        },
      ],
    );
  }
}

/// Choices as a grid of tiles on felt, a big letter on each; the one you
/// chose is filled with the family's hue.
class _GuessGrid extends StatelessWidget {
  const _GuessGrid({required this.turn});

  final RoundTurn turn;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final motion = context.motion;
    final tone = at.hue(turn.look.hue);
    final picked = turn.choice;
    return BalancedGrid(
      children: [
        for (final (i, option) in turn.item.options.indexed)
          Builder(
            builder: (context) {
              final selected = picked == option.id;
              final label = turn.optionLabel(context, option);
              return AtchaPressable(
                onPressed: () => turn.onChanged(ChoiceAnswer(option.id)),
                selected: selected,
                inMutuallyExclusiveGroup: true,
                selectionHaptic: true,
                semanticLabel: label,
                excludeChildSemantics: true,
                borderRadius: BorderRadius.circular(20),
                builder: (context, state) => AnimatedScale(
                  duration: motion.slow,
                  curve: motion.snapCurve,
                  scale: selected ? 1.02 : 1,
                  child: AnimatedOpacity(
                    duration: motion.base,
                    opacity: picked != null && !selected ? .62 : 1,
                    child: AtFelt(
                      radius: 20,
                      color: selected ? tone.ink : null,
                      padding: const EdgeInsets.all(16),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 84),
                        child: SizedBox(
                          width: double.infinity,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                optionLetter(i),
                                style: AtType.h2.copyWith(
                                  fontSize: 28,
                                  height: 1.1,
                                  color: selected ? RoundLook.onHue : tone.deep,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                label,
                                style: AtType.small.copyWith(
                                  fontWeight: selected
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                  color: selected ? RoundLook.onHue : at.ivory,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}
