import 'package:flutter/material.dart';

import '../../../../../design/design.dart';
import '../../../../question/presentation/widgets/answer_frame.dart'
    show QuestionText;
import '../../../../question/presentation/widgets/session_faces.dart';
import 'round_look.dart';

/// True at the sizes where a bust looking over a card would crowd the words:
/// large text yields the art first.
bool roundLargeText(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(14) > 14 * 1.3;

/// Which of the two looks over the card of the [index]-th item (1-based):
/// they take turns, so the pair is in the round all the way through.
AtPeekWho roundPeekWho(int index) =>
    index.isOdd ? AtPeekWho.hilo : AtPeekWho.selo;

/// The question of an item on taped paper, Hilo or Selo looking over its top
/// edge (the board's `bugun-waiting` card): an eyebrow with the face of whose
/// answer it is, the question in the serif with its accent word.
///
/// The bust stands *behind* the card and well clear of its words; at large
/// text it steps aside.
class RoundQuestionCard extends StatelessWidget {
  const RoundQuestionCard({
    super.key,
    required this.look,
    required this.index,
    required this.eyebrow,
    required this.prompt,
    this.partnerFace = false,
    this.story = false,
    this.footer,
  });

  final RoundLook look;

  /// The card you are on, 1-based.
  final int index;
  final String eyebrow;
  final String prompt;

  /// The face on the eyebrow is your partner's (a card about them).
  final bool partnerFace;

  /// A few lines of a story, not a question: set in the reading serif, with
  /// no accent word.
  final bool story;

  /// More under the question, on the same paper.
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final bust = !roundLargeText(context);
    return Padding(
      padding: EdgeInsets.only(top: bust ? 74 : 12),
      child: AtPaper(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
        tapes: [AtTapeSpec(look.hue, right: 30, tilt: 4)],
        under: [
          if (bust)
            AtPeek(
              who: roundPeekWho(index),
              alt: index % 4 >= 2,
              size: 100,
              tilt: 4,
              top: -68,
              left: 34,
            ),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SessionFace(partner: partnerFace, size: 24, onPaper: true),
                const SizedBox(width: 10),
                Expanded(child: AtEyebrow(eyebrow, onPaper: true)),
              ],
            ),
            const SizedBox(height: 12),
            if (story)
              Text(
                prompt,
                textScaler: AtchaType.displayScaler(context),
                style: AtType.lead.copyWith(color: at.ink),
              )
            else
              QuestionText(prompt, size: 24, line: 30, color: at.ink),
            if (footer != null) ...[const SizedBox(height: 18), footer!],
          ],
        ),
      ),
    );
  }
}

/// The question set on the canvas (the board's `answer` and `bab-scale`
/// heading): an optional eyebrow, then the serif question.
class RoundHeading extends StatelessWidget {
  const RoundHeading({
    super.key,
    required this.prompt,
    this.eyebrow,
    this.center = false,
    this.size = 28,
    this.line = 34,
  });

  final String prompt;
  final String? eyebrow;
  final bool center;
  final double size;
  final double line;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: center
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        if (eyebrow != null) ...[
          AtEyebrow(eyebrow!),
          const SizedBox(height: 10),
        ],
        QuestionText(
          prompt,
          size: size,
          line: line,
          textAlign: center ? TextAlign.center : TextAlign.start,
        ),
      ],
    );
  }
}

/// A bust looking over the top edge of [child] (an instrument that is a
/// card: ruled paper, a row of coins). The bust is behind it; the room it
/// needs above is part of this widget.
class RoundPeekOver extends StatelessWidget {
  const RoundPeekOver({
    super.key,
    required this.index,
    required this.child,
    this.left,
  });

  final int index;
  final Widget child;

  /// The bust's left edge; at the right of the column when null.
  final double? left;

  @override
  Widget build(BuildContext context) {
    if (roundLargeText(context)) return child;
    return LayoutBuilder(
      builder: (context, c) => Padding(
        padding: const EdgeInsets.only(top: 58),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            AtPeek(
              who: roundPeekWho(index),
              alt: index % 4 >= 2,
              size: 92,
              tilt: 4,
              top: -58,
              left: left ?? (c.maxWidth - 92 - 36).clamp(0, double.infinity),
            ),
            child,
          ],
        ),
      ),
    );
  }
}

/// "A", "B", "C": the option's letter in a small coin. Chosen, the coin is
/// the dark of the fill.
class RoundLetter extends StatelessWidget {
  const RoundLetter(this.index, {super.key, this.selected = false});

  final int index;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return AnimatedContainer(
      duration: context.motion.base,
      width: 30,
      height: 30,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected
            ? RoundLook.onHue.withValues(alpha: .14)
            : at.ivory.withValues(alpha: .08),
      ),
      child: Text(
        String.fromCharCode(0x41 + index),
        textScaler: TextScaler.noScaling,
        style: AtType.cap.copyWith(
          fontWeight: FontWeight.w600,
          color: selected ? RoundLook.onHue : at.ivory2,
        ),
      ),
    );
  }
}

/// An answer you can pick, as a row on felt; the one you picked is filled with
/// the family's hue (and leans in a little), the others step back.
class RoundChoice extends StatelessWidget {
  const RoundChoice({
    super.key,
    required this.label,
    required this.selected,
    required this.hue,
    required this.onPressed,
    this.dimmed = false,
    this.leading,
    this.trailing,
  });

  final String label;
  final bool selected;
  final bool dimmed;
  final AtHue hue;
  final VoidCallback onPressed;
  final Widget? leading;

  /// After the label, before the tick.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final motion = context.motion;
    final ink = at.hue(hue).ink;
    final text = selected ? RoundLook.onHue : at.ivory;
    final row = Row(
      children: [
        if (leading != null) ...[leading!, const SizedBox(width: 14)],
        Expanded(
          child: Text(
            label,
            style: AtType.lead.copyWith(
              fontSize: 19,
              height: 26 / 19,
              color: text,
            ),
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: 10), trailing!],
        if (selected) ...[
          const SizedBox(width: 10),
          const AtIcon(AtIcons.check, size: 22, color: RoundLook.onHue),
        ],
      ],
    );
    return AtchaPressable(
      onPressed: onPressed,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      selectionHaptic: true,
      semanticLabel: label,
      excludeChildSemantics: true,
      borderRadius: BorderRadius.circular(18),
      builder: (context, state) => AnimatedScale(
        duration: motion.slow,
        curve: motion.snapCurve,
        scale: selected ? 1.015 : (dimmed ? .985 : 1),
        child: AnimatedOpacity(
          duration: motion.base,
          opacity: dimmed ? .62 : 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 60),
            child: AtFelt(
              radius: 18,
              color: selected ? ink : null,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: row,
            ),
          ),
        ),
      ),
    );
  }
}

/// "ya da": the little coin between two things to choose from.
class RoundOrCoin extends StatelessWidget {
  const RoundOrCoin({super.key, this.size = 52});

  final double size;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: at.sun ? at.paper : at.wine1,
          border: Border.all(
            color: at.ivory.withValues(alpha: .28),
            width: 1.4,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x66000000),
              offset: Offset(0, 4),
              blurRadius: 8,
              spreadRadius: -3,
            ),
          ],
        ),
        child: Text(
          context.l10n.roundOr,
          textScaler: AtchaType.displayScaler(context)
              .clamp(maxScaleFactor: 1.2),
          style: AtType.lead.copyWith(
            fontSize: 15,
            height: 1,
            fontStyle: FontStyle.italic,
            color: at.ivory,
          ),
        ),
      ),
    );
  }
}

/// A line of what keeps this round private, with the board's envelope.
class RoundPrivacy extends StatelessWidget {
  const RoundPrivacy({super.key});

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return Padding(
      padding: const EdgeInsets.only(top: 22),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: AtIcon(AtIcons.envelope, size: 16, color: at.ivory3),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              context.l10n.sessionPrivacy,
              textAlign: TextAlign.center,
              style: AtType.cap.copyWith(color: at.ivory3),
            ),
          ),
        ],
      ),
    );
  }
}
