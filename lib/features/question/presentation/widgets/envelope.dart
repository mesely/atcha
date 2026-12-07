import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../design/design.dart';

/// Whose answer an envelope holds: yours is the rose letter, your
/// partner's the çini one (the two tape colours of the opened answers).
enum EnvelopeOwner { you, partner }

/// A sealed answer: the board's paper-cut letter with its heart seal. An
/// answer is not "hidden", it is sealed until both are in. [width] is the
/// letter's own width.
///
/// [glow] is kept for callers that light it (both answered): the letter
/// then breathes (a slow swell, never a fade).
class SealedEnvelope extends StatelessWidget {
  const SealedEnvelope({
    super.key,
    required this.owner,
    this.width = 112,
    this.glow = false,
    this.tilt = 0,
    this.semanticLabel,
  });

  final EnvelopeOwner owner;
  final double width;
  final bool glow;

  /// Rotation in radians; a few hundredths read as hand-placed.
  final double tilt;
  final String? semanticLabel;

  /// The letter's height over its width.
  static const double aspect = 0.73;

  @override
  Widget build(BuildContext context) {
    // The letter fills 56 of the object's 64 units across.
    final object = AtObject(
      'letter',
      owner == EnvelopeOwner.you ? AtHue.rose : AtHue.cini,
      size: width * 64 / 56,
    );
    Widget art = SizedBox(
      width: width,
      height: width * aspect,
      child: OverflowBox(
        maxWidth: double.infinity,
        maxHeight: double.infinity,
        child: object,
      ),
    );
    // The letter breathes by size alone: it stays fully opaque, never reads
    // as faded or disabled.
    if (glow) art = _Breath(child: art);
    if (tilt != 0) art = Transform.rotate(angle: tilt, child: art);
    if (semanticLabel == null) return ExcludeSemantics(child: art);
    return Semantics(image: true, label: semanticLabel, child: art);
  }
}

/// Two envelopes side by side in [available] width, never wider than the
/// envelope's natural size.
double envelopeWidthFor(double available) {
  const natural = 112.0;
  final fit = (available - 24) / 2 - 8;
  return fit < natural ? fit : natural;
}

/// Both answers in: the two letters lean together, the moment before the
/// reveal.
class EnvelopePairReady extends StatelessWidget {
  const EnvelopePairReady({super.key, this.width = 124});

  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: width * SealedEnvelope.aspect + 28,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Transform.translate(
            offset: Offset(-width * 0.42, 0),
            child: SealedEnvelope(
              owner: EnvelopeOwner.you,
              width: width,
              glow: true,
              tilt: -0.1,
            ),
          ),
          Transform.translate(
            offset: Offset(width * 0.42, 14),
            child: SealedEnvelope(
              owner: EnvelopeOwner.partner,
              width: width,
              glow: true,
              tilt: 0.08,
            ),
          ),
        ],
      ),
    );
  }
}

/// A slow swell, 2 % up and back; still under reduced motion.
class _Breath extends StatelessWidget {
  const _Breath({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ReducedMotionBuilder(
    builder: (context, reduced) {
      if (reduced) return child;
      final half = AtchaMotion.standard.breathe ~/ 2;
      return child
          .animate(onPlay: (c) => c.repeat(reverse: true))
          .scaleXY(
            begin: 1,
            end: 1.02,
            duration: half,
            curve: Curves.easeInOut,
          );
    },
  );
}
