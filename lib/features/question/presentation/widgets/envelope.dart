import 'package:flutter/material.dart';

import '../../../../design/design.dart';

/// Whose answer an envelope holds: yours is the rose letter, your
/// partner's the çini one (the two tape colours of the opened answers).
enum EnvelopeOwner { you, partner }

/// A sealed answer: the board's paper-cut letter with its heart seal. An
/// answer is not "hidden", it is sealed until both are in. [width] is the
/// letter's own width.
///
/// [glow] is kept for callers that light it (both answered): the letter
/// then breathes.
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
    if (glow) art = art.atchaBreathe(depth: 0.02);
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
