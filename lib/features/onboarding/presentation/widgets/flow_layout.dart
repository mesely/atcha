import 'package:flutter/material.dart';

import '../../../../design/design.dart';

/// The frame every entry-flow screen shares (sign-in, code, onboarding,
/// connect, join), in the board's language: a 44 pt round top row right under
/// the safe area, content on a 24 pt gutter within the readable measure, and
/// the actions pinned to the thumb zone, above the keyboard when it is open.
///
/// The canvas behind it is the route's backdrop; the page is transparent.
class FlowLayout extends StatelessWidget {
  const FlowLayout({
    super.key,
    required this.children,
    this.topBar,
    this.actions = const [],
    this.centered = false,
    this.maxWidth = AtchaSpace.readable,
    this.belowTop = 0,
  });

  /// The row under the safe area (usually a [FlowTopBar]).
  final Widget? topBar;
  final List<Widget> children;

  /// Bottom actions, primary first.
  final List<Widget> actions;

  /// Centre the content vertically (moments); otherwise it starts at the
  /// top like a page.
  final bool centered;

  /// Width of the content column on wide screens.
  final double maxWidth;

  /// Extra air between the top row and the content.
  final double belowTop;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          if (topBar != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: SizedBox(height: 44, child: topBar),
                ),
              ),
            ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                clipBehavior: Clip.none,
                padding: EdgeInsets.fromLTRB(24, belowTop, 24, 24),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: (constraints.maxHeight - belowTop - 24).clamp(
                      0,
                      double.infinity,
                    ),
                  ),
                  child: Align(
                    alignment: centered
                        ? Alignment.center
                        : Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: maxWidth),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: children,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (actions.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: actions,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The board's [AtButton] with its label kept within reach of the line it
/// sits on: the label grows with the user's text size up to 1.3 x (a 54 pt
/// pill and one line of words), so a long action never ends in an ellipsis.
class FlowButton extends StatelessWidget {
  const FlowButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.kind = AtButtonKind.ink,
    this.hue = AtHue.saffron,
    this.icon,
    this.small = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final AtButtonKind kind;
  final AtHue hue;
  final String? icon;
  final bool small;
  final bool expand;

  /// The largest the label gets.
  static const double maxScale = 1.3;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return MediaQuery(
      data: media.copyWith(
        textScaler: media.textScaler.clamp(maxScaleFactor: maxScale),
      ),
      child: AtButton(
        label: label,
        onPressed: onPressed,
        kind: kind,
        hue: hue,
        icon: icon,
        small: small,
        expand: expand,
      ),
    );
  }
}

/// The top row of a flow screen: the round back button on the left, whatever
/// the step wants on the right (its progress).
class FlowTopBar extends StatelessWidget {
  const FlowTopBar({super.key, this.onBack, this.onClose, this.trailing});

  /// Null leaves the place empty (the first step has nowhere to go back to).
  final VoidCallback? onBack;

  /// A close button instead of back (a page opened from a link).
  final VoidCallback? onClose;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      if (onClose != null)
        AtIconButton(
          AtIcons.close,
          semanticLabel: context.l10n.commonClose,
          onPressed: onClose,
        )
      else if (onBack != null)
        FlowBackButton(onPressed: onBack!)
      else
        const SizedBox(width: 44),
      const Spacer(),
      ?trailing,
    ],
  );
}

/// The head of a flow step: an optional piece of art, the title in the serif
/// with its accent word in italic (marked `<i>…</i>` in the string), and one
/// quiet paragraph (`.h2` and `.small.muted` of the board).
class FlowHeader extends StatelessWidget {
  const FlowHeader({
    super.key,
    required this.title,
    this.body,
    this.art,
    this.centered = false,
    this.bodyMaxWidth = 300,
  });

  /// May carry `<i>accent</i>`.
  final String title;
  final String? body;

  /// Sits above the title.
  final Widget? art;
  final bool centered;
  final double bodyMaxWidth;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final align = centered ? TextAlign.center : TextAlign.start;
    return Column(
      crossAxisAlignment: centered
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (art != null) ...[art!, const SizedBox(height: 20)],
        Semantics(
          header: true,
          label: atPlain(title),
          excludeSemantics: true,
          child: Padding(
            padding: const EdgeInsets.only(top: 2),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final style = AtType.h2.copyWith(color: at.ivory);
                return Text.rich(
                  atRich(title, style),
                  textAlign: align,
                  // Large text grows the title, never so far that a word
                  // breaks in the middle.
                  textScaler: AtchaType.wordSafeDisplayScaler(
                    context,
                    text: atPlain(title),
                    style: style,
                    maxWidth: constraints.maxWidth,
                  ),
                );
              },
            ),
          ),
        ),
        if (body != null) ...[
          const SizedBox(height: 10),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: bodyMaxWidth),
            child: Text(
              body!,
              textAlign: align,
              style: AtType.small.copyWith(color: at.ivory2),
            ),
          ),
        ],
      ],
    );
  }
}

/// Back arrow for a flow's top row: the board's round 44 pt button.
class FlowBackButton extends StatelessWidget {
  const FlowBackButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => AtIconButton(
    AtIcons.back,
    semanticLabel: context.l10n.onboardingBack,
    onPressed: onPressed,
  );
}

/// "n of m" as short stitches in the top row: the steps done are ivory, the
/// rest a faint thread.
class FlowProgress extends StatelessWidget {
  const FlowProgress({super.key, required this.current, required this.total})
    : assert(current >= 0 && current <= total);

  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final motion = context.motion;
    return Semantics(
      label: context.l10n.stepProgress(current, total),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < total; i++) ...[
            if (i > 0) const SizedBox(width: 6),
            AnimatedContainer(
              duration: motion.slow,
              curve: motion.curve,
              width: 24,
              height: 4,
              decoration: BoxDecoration(
                color: i < current
                    ? at.ivory.withValues(alpha: .9)
                    : at.ivory.withValues(alpha: .2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// How a [FieldMessage] or [FlowNotice] reads.
enum FlowTone {
  /// Something went wrong and needs the user: the board's nar, never alarming.
  error,

  /// A friendly explanation (your own code, a hint): ivory, no alarm.
  info,

  /// Good news (a code was sent again): sage.
  success,
}

(String, Color) _toneStyle(BuildContext context, FlowTone tone) {
  final at = context.at;
  return switch (tone) {
    FlowTone.error => (AtIcons.info, at.hue(AtHue.nar).deep),
    FlowTone.info => (AtIcons.heart, at.hue(AtHue.rose).deep),
    FlowTone.success => (AtIcons.check, at.hue(AtHue.sage).deep),
  };
}

/// One line on the canvas: icon and text (never colour alone), announced as a
/// live region. [FlowTone.error] by default.
class FieldMessage extends StatelessWidget {
  const FieldMessage(this.message, {super.key, this.tone = FlowTone.error});

  final String message;
  final FlowTone tone;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final (icon, color) = _toneStyle(context, tone);
    return Semantics(
      liveRegion: true,
      container: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: AtIcon(icon, size: 16, color: color),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: AtType.small.copyWith(
                color: tone == FlowTone.info ? at.ivory2 : color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A flat felt note for something the flow wants to say at more length: a
/// server refusal, your own invite. Optional [title] in medium weight, an
/// [action] under the text. Announced as a live region.
class FlowNotice extends StatelessWidget {
  const FlowNotice({
    super.key,
    required this.message,
    this.title,
    this.tone = FlowTone.error,
    this.action,
  });

  final String? title;
  final String message;
  final FlowTone tone;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final (icon, color) = _toneStyle(context, tone);
    return Semantics(
      liveRegion: true,
      container: true,
      child: AtFelt(
        flat: true,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: AtIcon(icon, size: 18, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (title != null) ...[
                    Text(
                      title!,
                      style: AtType.rowTitle.copyWith(color: at.ivory),
                    ),
                    const SizedBox(height: 2),
                  ],
                  Text(message, style: AtType.small.copyWith(color: at.ivory2)),
                  if (action != null) ...[const SizedBox(height: 8), action!],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A line on a flow's paper: what just happened ([success]), what went wrong
/// ([problem]; icon and words, never colour alone) or a plain remark. Read
/// out as a live region.
class PaperNote extends StatelessWidget {
  const PaperNote(
    this.text, {
    super.key,
    this.problem = false,
    this.success = false,
  });

  final String text;
  final bool problem;
  final bool success;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final color = problem ? AtField.errorOnPaper : at.ink2;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (problem || success) ...[
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: AtIcon(
                problem ? AtIcons.info : AtIcons.check,
                size: 16,
                color: color,
              ),
            ),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Text(text, style: AtType.small.copyWith(color: color)),
          ),
        ],
      ),
    );
  }
}

/// The paper a flow screen's main thing sits on: the board's taped, stitched
/// card with the pair looking over its top edge (`.paper.stitched` of the
/// invite frame: padding 24 / 22 / 20, radius 22).
///
/// The busts stand behind the card and show their heads over the edge; they
/// give way (hide) when the text is large, so they never press on words.
class FlowCard extends StatelessWidget {
  const FlowCard({
    super.key,
    required this.child,
    this.eyebrow,
    this.eyebrowTrailing,
    this.tape = AtHue.cini,
    this.tapeLeft = 24,
    this.tapeTilt = -5,
    this.peek = true,
    this.peekAlt = true,
    this.peekLeft = 140,
    this.padding = const EdgeInsets.fromLTRB(22, 24, 22, 20),
    this.over = const [],
  });

  final Widget child;

  /// The small caps line at the card's head (`.eyebrow` in ink-2).
  final String? eyebrow;
  final Widget? eyebrowTrailing;
  final AtHue tape;

  /// Where the tape sits from the card's left; null centres it.
  final double? tapeLeft;
  final double tapeTilt;
  final bool peek;
  final bool peekAlt;
  final double peekLeft;
  final EdgeInsetsGeometry padding;
  final List<Widget> over;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final hideHeads = MediaQuery.textScalerOf(context).scale(14) > 24;
    return AtPaper(
      padding: padding,
      tapes: [
        if (tapeLeft == null)
          AtTapeSpec.centre(tape, tilt: tapeTilt)
        else
          AtTapeSpec(tape, left: tapeLeft, tilt: tapeTilt),
      ],
      under: [
        if (peek && !hideHeads) AtPeek(top: -68, left: peekLeft, alt: peekAlt),
      ],
      over: over,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (eyebrow != null) ...[
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              runSpacing: 2,
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Text(
                    atEyebrow(eyebrow!),
                    style: AtType.eyebrow.copyWith(color: at.ink2),
                  ),
                ),
                ?eyebrowTrailing,
              ],
            ),
            const SizedBox(height: 12),
          ],
          child,
        ],
      ),
    );
  }
}

/// The room a [FlowCard]'s heads need above it (the board's 110 px under the
/// text). Without heads the card sits closer.
double flowCardGap(BuildContext context, {bool peek = true}) =>
    peek && MediaQuery.textScalerOf(context).scale(14) <= 24 ? 110 : 40;
