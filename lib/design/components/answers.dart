import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';

import '../icons.dart';
import '../theme.dart';
import '../tokens.dart';
import 'avatars.dart';
import 'cards.dart';

/// One side of a question: who it belongs to and (once revealed) the answer.
@immutable
class AnswerSide {
  const AnswerSide({required this.name, required this.role, this.image});

  /// Display label: `context.l10n.you` for you, the partner's first name.
  final String name;
  final AvatarRole role;
  final ImageProvider? image;
}

class _AnswerHeader extends StatelessWidget {
  const _AnswerHeader({required this.side});

  final AnswerSide side;

  @override
  Widget build(BuildContext context) {
    final inverse = HeroScope.isInverse(context);
    return Row(
      children: [
        AtchaAvatar(
          name: side.name,
          role: side.role,
          image: side.image,
          size: AtchaIcons.scaled(context, 24),
        ),
        const SizedBox(width: AtchaSpace.sm),
        Flexible(
          child: Eyebrow(
            side.name,
            color: inverse ? context.colors.textOnInverseSecondary : null,
          ),
        ),
      ],
    );
  }
}

/// A revealed answer set as a pull-quote.
class AnswerQuote extends StatelessWidget {
  const AnswerQuote({super.key, required this.side, required this.text});

  final AnswerSide side;
  final String text;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _AnswerHeader(side: side),
          const SizedBox(height: AtchaSpace.md),
          _QuoteText(text),
        ],
      ),
    );
  }
}

class _QuoteText extends StatelessWidget {
  const _QuoteText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final inverse = HeroScope.isInverse(context);
    return Text(
      text,
      style: context.type.quote.copyWith(
        color: inverse ? colors.textOnInverse : colors.textPrimary,
      ),
    );
  }
}

/// An answer that exists but is not visible yet: three soft lines.
///
/// [answered] fills the lines (the partner has answered; nothing is shown).
/// Unanswered lines are hollow, so the state never relies on tone alone.
class LockedAnswer extends StatelessWidget {
  const LockedAnswer({super.key, required this.side, this.answered = true});

  final AnswerSide side;
  final bool answered;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Semantics(
      label:
          '${side.name}. ${answered ? l10n.answerHiddenAnswered : l10n.answerHidden}',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _AnswerHeader(side: side),
          const SizedBox(height: AtchaSpace.md),
          PlaceholderLines(filled: answered),
        ],
      ),
    );
  }
}

/// The three rounded bars standing in for hidden text. [lineOpacity] lets the
/// reveal dissolve them one by one.
class PlaceholderLines extends StatelessWidget {
  const PlaceholderLines({
    super.key,
    this.filled = true,
    this.lineOpacity = const [1, 1, 1],
  });

  static const List<double> _widths = [1, 0.86, 0.58];

  final bool filled;
  final List<double> lineOpacity;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final inverse = HeroScope.isInverse(context);
    final tone = inverse
        ? colors.textOnInverseSecondary.withValues(alpha: 0.35)
        : (colors.isDark ? colors.borderSubtle : colors.backgroundSecondary);
    final dots = inverse
        ? colors.textOnInverseSecondary.withValues(alpha: 0.6)
        : colors.textTertiary.withValues(alpha: 0.5);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < _widths.length; i++)
          Padding(
            // Bars sit on the quote's 30 dp rhythm so nothing jumps when the
            // text arrives.
            padding: const EdgeInsets.symmetric(vertical: 9),
            child: Opacity(
              opacity: lineOpacity[i],
              child: FractionallySizedBox(
                widthFactor: _widths[i],
                // Written-but-hidden: soft solid bars. Not written yet: a
                // dotted rule, so the two never read as an empty text field.
                child: filled
                    ? Container(
                        height: 12,
                        decoration: BoxDecoration(
                          color: tone,
                          borderRadius: AtchaRadius.pillAll,
                        ),
                      )
                    : CustomPaint(
                        size: const Size.fromHeight(12),
                        painter: _DottedRulePainter(dots),
                      ),
              ),
            ),
          ),
      ],
    );
  }
}

class _DottedRulePainter extends CustomPainter {
  const _DottedRulePainter(this.color);

  final Color color;

  static const double _radius = 1.25;
  static const double _pitch = 7;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final y = size.height / 2;
    for (var x = _radius; x <= size.width - _radius; x += _pitch) {
      canvas.drawCircle(Offset(x, y), _radius, paint);
    }
  }

  @override
  bool shouldRepaint(_DottedRulePainter oldDelegate) =>
      oldDelegate.color != color;
}

/// You and your partner's answers, facing each other, with the signature
/// reveal.
///
/// Sequence (900 ms): placeholder lines dissolve one by one → your quote
/// fades up 8 dp → your partner's follows 180 ms later → one oxblood hairline
/// draws under the pair → a medium haptic. Reduced motion: a 120 ms
/// crossfade, no travel. [animate] false renders the settled state.
///
/// Phones stack the pair (partner indented, so position still separates you);
/// wide layouts set them side by side.
class RevealPair extends StatefulWidget {
  const RevealPair({
    super.key,
    required this.you,
    required this.yourAnswer,
    required this.partner,
    required this.partnerAnswer,
    this.animate = false,
    this.accentRule = true,
    this.onRevealed,
  });

  final AnswerSide you;
  final String yourAnswer;
  final AnswerSide partner;
  final String partnerAnswer;
  final bool animate;

  /// The rule under the pair is the screen's accent until something else
  /// (a selected reaction) takes that role; then it settles to a hairline.
  final bool accentRule;
  final VoidCallback? onRevealed;

  /// Width from which the answers sit side by side.
  static const double sideBySideFrom = AtchaSpace.readable;

  @override
  State<RevealPair> createState() => _RevealPairState();
}

class _RevealPairState extends State<RevealPair>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    value: widget.animate ? 0 : 1,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.animate && !_started) {
      _started = true;
      final motion = context.motion;
      _controller.duration = motion.reveal;
      _controller.forward().whenComplete(() {
        if (!mounted) return;
        HapticFeedback.mediumImpact();
        SemanticsService.sendAnnouncement(
          View.of(context),
          context.l10n.revealCompleted,
          Directionality.of(context),
        );
        widget.onRevealed?.call();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final motion = context.motion;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        final reduced = motion.reduced;

        double phase(double begin, double end, [Curve curve = Curves.linear]) {
          if (reduced) return t;
          return curve.transform(((t - begin) / (end - begin)).clamp(0.0, 1.0));
        }

        // Stagger 180 ms of 900 ms = 0.2.
        final lines = [
          for (var i = 0; i < 3; i++)
            1 - phase(i * 0.06, 0.18 + i * 0.06, Curves.easeOut),
        ];
        final yours = phase(0.18, 0.56, AtchaMotion.emphasizedDecelerate);
        final theirs = phase(0.38, 0.76, AtchaMotion.emphasizedDecelerate);
        final rule = phase(0.72, 1, AtchaMotion.emphasized);

        final yourSlot = _RevealSlot(
          side: widget.you,
          text: widget.yourAnswer,
          progress: yours,
          lineOpacity: lines,
          travel: motion.fadeUpDistance,
        );
        final partnerSlot = _RevealSlot(
          side: widget.partner,
          text: widget.partnerAnswer,
          progress: theirs,
          lineOpacity: lines,
          travel: motion.fadeUpDistance,
        );

        return LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= RevealPair.sideBySideFrom;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (wide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: yourSlot),
                      const SizedBox(width: AtchaSpace.x2l),
                      Expanded(child: partnerSlot),
                    ],
                  )
                else ...[
                  yourSlot,
                  const SizedBox(height: AtchaSpace.x2l),
                  Padding(
                    padding: const EdgeInsets.only(left: AtchaSpace.x3l),
                    child: partnerSlot,
                  ),
                ],
                const SizedBox(height: AtchaSpace.x2l),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: FractionallySizedBox(
                    widthFactor: reduced ? 1 : rule,
                    child: Opacity(
                      opacity: reduced ? rule : 1,
                      child: Container(
                        height: AtchaSpace.hairline,
                        color: widget.accentRule
                            ? context.colors.accentPrimary
                            : context.colors.borderSubtle,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _RevealSlot extends StatelessWidget {
  const _RevealSlot({
    required this.side,
    required this.text,
    required this.progress,
    required this.lineOpacity,
    required this.travel,
  });

  final AnswerSide side;
  final String text;
  final double progress;
  final List<double> lineOpacity;
  final double travel;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _AnswerHeader(side: side),
          const SizedBox(height: AtchaSpace.md),
          // While the lines dissolve both layers share the space; once they are
          // gone the box eases to the quote's own height.
          AnimatedSize(
            duration: context.motion.base,
            curve: AtchaMotion.emphasized,
            alignment: Alignment.topLeft,
            child: Stack(
              children: [
                if (lineOpacity.any((o) => o > 0))
                  ExcludeSemantics(
                    child: PlaceholderLines(lineOpacity: lineOpacity),
                  ),
                Opacity(
                  opacity: progress,
                  child: Transform.translate(
                    offset: Offset(0, (1 - progress) * travel),
                    child: _QuoteText(text),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
