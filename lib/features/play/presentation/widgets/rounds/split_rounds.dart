import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../../design/design.dart';
import '../../../../question/domain/activity_item.dart';
import 'round_choices.dart';
import 'round_look.dart';
import 'round_turn.dart';

/// Would You Rather: the question on the canvas, then two cards of paper, one
/// above the other, "ya da" on the seam. The one you take is filled with the
/// family's hue and straightens; the other steps back.
class WouldYouRatherComposer extends StatelessWidget {
  const WouldYouRatherComposer({super.key, required this.turn});

  final RoundTurn turn;

  @override
  Widget build(BuildContext context) {
    final options = turn.item.options;
    final picked = turn.choice;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RoundHeading(prompt: turn.prompt(context)),
        const SizedBox(height: 28),
        for (final (i, option) in options.take(2).indexed) ...[
          if (i == 1) const SizedBox(height: 16),
          Stack(
            clipBehavior: Clip.none,
            children: [
              _WyrHalf(
                turn: turn,
                option: option,
                first: i == 0,
                selected: picked == option.id,
                dimmed: picked != null && picked != option.id,
              ),
              // The seam belongs to neither side: it stays lit whichever
              // recedes.
              if (i == 1)
                const Positioned(
                  top: -34,
                  left: 0,
                  right: 0,
                  child: Center(child: RoundOrCoin()),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _WyrHalf extends StatelessWidget {
  const _WyrHalf({
    required this.turn,
    required this.option,
    required this.first,
    required this.selected,
    required this.dimmed,
  });

  final RoundTurn turn;
  final ItemOption option;
  final bool first;
  final bool selected;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final motion = context.motion;
    final label = turn.optionLabel(context, option);
    final ink = at.hue(turn.look.hue);
    return AtchaPressable(
      onPressed: () => turn.onChanged(ChoiceAnswer(option.id)),
      selected: selected,
      inMutuallyExclusiveGroup: true,
      selectionHaptic: true,
      semanticLabel: label,
      excludeChildSemantics: true,
      borderRadius: BorderRadius.circular(22),
      pressScale: motion.pressScaleSubtle,
      builder: (context, state) => AnimatedScale(
        duration: motion.slow,
        curve: motion.snapCurve,
        scale: selected ? 1.02 : (dimmed ? .965 : 1),
        child: AnimatedOpacity(
          duration: motion.base,
          opacity: dimmed ? .86 : 1,
          child: AtPaper(
            tilt: selected ? 0 : (first ? -1.1 : 1.1),
            color: selected ? ink.ink : null,
            padding: const EdgeInsets.fromLTRB(26, 26, 26, 26),
            tapes: [
              if (!selected)
                AtTapeSpec(
                  turn.look.hue,
                  left: first ? 28 : null,
                  right: first ? null : 28,
                  tilt: first ? -4 : 4,
                  width: 64,
                  height: 22,
                ),
            ],
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 96),
              child: Center(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  textScaler: AtchaType.displayScaler(context),
                  style: AtType.h3.copyWith(
                    fontSize: 23,
                    height: 29 / 23,
                    color: selected ? RoundLook.onHue : at.ink,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// This or That: quick-fire. The two sides sit next to each other; tap one
/// (or swipe toward it) and the round moves on by itself a beat later. A
/// second tap in that beat changes your mind. With a screen reader the
/// beat waits for the send button instead ([RoundTurn.onCommit] null).
class ThisOrThatComposer extends StatefulWidget {
  const ThisOrThatComposer({super.key, required this.turn});

  final RoundTurn turn;

  /// How long a pick stays changeable before it is sent.
  static const commitDelay = Duration(milliseconds: 750);

  @override
  State<ThisOrThatComposer> createState() => _ThisOrThatComposerState();
}

class _ThisOrThatComposerState extends State<ThisOrThatComposer> {
  Timer? _commit;

  @override
  void dispose() {
    _commit?.cancel();
    super.dispose();
  }

  void _pick(ItemOption option) {
    widget.turn.onChanged(ChoiceAnswer(option.id));
    final commit = widget.turn.onCommit;
    if (commit == null) return;
    _commit?.cancel();
    _commit = Timer(ThisOrThatComposer.commitDelay, () {
      if (mounted) commit();
    });
  }

  @override
  Widget build(BuildContext context) {
    final turn = widget.turn;
    final at = context.at;
    final options = turn.item.options.take(2).toList();
    final picked = turn.choice;
    final height = (MediaQuery.sizeOf(context).height * 0.36).clamp(
      240.0,
      340.0,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _DeckPips(
          index: turn.index,
          total: turn.total,
          color: at.hue(turn.look.hue).ink,
        ),
        const SizedBox(height: 22),
        RoundHeading(
          prompt: turn.prompt(context),
          center: true,
          size: 24,
          line: 30,
        ),
        const SizedBox(height: 22),
        GestureDetector(
          onHorizontalDragEnd: options.length < 2
              ? null
              : (d) {
                  final v = d.primaryVelocity ?? 0;
                  if (v.abs() < 150) return;
                  _pick(v < 0 ? options[0] : options[1]);
                },
          child: SizedBox(
            height: height,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, option) in options.indexed) ...[
                      if (i == 1) const SizedBox(width: 10),
                      _TotHalf(
                        turn: turn,
                        option: option,
                        left: i == 0,
                        selected: picked == option.id,
                        dimmed: picked != null && picked != option.id,
                        onPressed: () => _pick(option),
                      ),
                    ],
                  ],
                ),
                IgnorePointer(
                  child: AnimatedOpacity(
                    duration: context.motion.base,
                    opacity: picked == null ? 1 : 0,
                    child: const RoundOrCoin(),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          context.l10n.roundTotHint,
          textAlign: TextAlign.center,
          style: AtType.cap.copyWith(color: at.ivory3),
        ),
      ],
    );
  }
}

class _TotHalf extends StatelessWidget {
  const _TotHalf({
    required this.turn,
    required this.option,
    required this.left,
    required this.selected,
    required this.dimmed,
    required this.onPressed,
  });

  final RoundTurn turn;
  final ItemOption option;
  final bool left;
  final bool selected;
  final bool dimmed;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final motion = context.motion;
    final label = turn.optionLabel(context, option);
    final fill = selected ? at.hue(turn.look.hue).ink : null;
    final style = (label.characters.length > 12 ? AtType.h3 : AtType.h2)
        .copyWith(
          color: selected ? RoundLook.onHue : (left ? at.ivory : at.ink),
        );
    final content = SizedBox.expand(
      child: AnimatedOpacity(
        duration: motion.base,
        opacity: dimmed ? .6 : 1,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedScale(
              duration: motion.fast,
              curve: motion.snapCurve,
              scale: selected ? 1 : 0,
              child: const Padding(
                padding: EdgeInsets.only(bottom: 10),
                child: AtIcon(AtIcons.check, size: 26, color: RoundLook.onHue),
              ),
            ),
            _TotLabel(label: label, shrink: dimmed, style: style),
          ],
        ),
      ),
    );
    const pad = EdgeInsets.all(14);
    return Expanded(
      flex: selected ? 13 : (dimmed ? 8 : 10),
      child: AtchaPressable(
        onPressed: onPressed,
        selected: selected,
        inMutuallyExclusiveGroup: true,
        selectionHaptic: true,
        semanticLabel: label,
        excludeChildSemantics: true,
        borderRadius: BorderRadius.circular(22),
        builder: (context, state) => left
            ? AtFelt(radius: 22, color: fill, padding: pad, child: content)
            : AtPaper(
                color: fill,
                padding: pad,
                shadow: !dimmed,
                child: content,
              ),
      ),
    );
  }
}

/// The quick-fire deck: one pip per card, played ones filled in the family's
/// hue.
class _DeckPips extends StatelessWidget {
  const _DeckPips({
    required this.index,
    required this.total,
    required this.color,
  });

  final int index;
  final int total;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final motion = context.motion;
    return ExcludeSemantics(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 1; i <= total; i++)
            AnimatedContainer(
              duration: motion.fast,
              curve: motion.snapCurve,
              width: i == index ? 22 : 14,
              height: 6,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(3),
                color: i < index
                    ? color
                    : i == index
                    ? at.ivory
                    : at.ivory.withValues(alpha: .16),
              ),
            ),
        ],
      ),
    );
  }
}

/// A half's word. A receding half is narrow: its word shrinks to fit
/// instead of breaking mid-word.
class _TotLabel extends StatelessWidget {
  const _TotLabel({
    required this.label,
    required this.shrink,
    required this.style,
  });

  final String label;
  final bool shrink;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final text = Text(
      label,
      textAlign: TextAlign.center,
      style: style,
      textScaler: AtchaType.displayScaler(context),
    );
    if (!shrink) return text;
    return FittedBox(fit: BoxFit.scaleDown, child: text);
  }
}
