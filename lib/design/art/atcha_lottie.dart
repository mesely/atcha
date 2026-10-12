import 'package:flutter/widgets.dart';

import 'atcha_object.dart';
import 'object_glyph.dart';

/// Reactions and celebration moments, drawn as their static Fluent 3D
/// objects. (Until 1.0.4 these played Noto Lottie animations; the app moved
/// to calm static objects and 1.0.7 dropped the unused Lottie files.)
enum AtchaAnimation {
  heart(AtchaObject.redHeart),
  sparkles(AtchaObject.sparkles),
  partyPopper(AtchaObject.partyPopper),
  smilingHearts(AtchaObject.smilingFaceWithHearts),
  openMouth(AtchaObject.faceWithOpenMouth),
  thinking(AtchaObject.thinkingFace),
  speechBalloon(AtchaObject.speechBalloon),
  clapping(AtchaObject.clappingHands),
  fire(AtchaObject.fire),
  hugging(AtchaObject.huggingFace),
  hourglass(AtchaObject.hourglass),
  raisingHands(AtchaObject.raisingHands),
  loveLetter(AtchaObject.loveLetter),
  glowingStar(AtchaObject.glowingStar);

  const AtchaAnimation(this.fallback);

  /// The static 3D object drawn for this moment.
  final AtchaObject fallback;

  /// Animation for a reaction kind (`heart`, `me_too`, `didnt_know`,
  /// `lets_talk`). Falls back to [heart].
  static AtchaAnimation forReaction(String? kind) =>
      switch ((kind ?? '').toLowerCase().replaceAll(RegExp(r'[\s_\-]'), '')) {
        'metoo' => raisingHands,
        'didntknow' => openMouth,
        'letstalk' => speechBalloon,
        _ => heart,
      };
}

/// Draws an [AtchaAnimation] as its static 3D object (same size with or
/// without reduced motion).
class AtchaLottie extends StatelessWidget {
  const AtchaLottie(
    this.animation, {
    super.key,
    this.size = 48,
    this.semanticLabel,
  });

  final AtchaAnimation animation;
  final double size;

  /// Without a label the animation is decorative and excluded from
  /// semantics.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final Widget child = ObjectGlyph(
      animation.fallback,
      size: size,
      tile: false,
    );
    final label = semanticLabel;
    if (label == null) return ExcludeSemantics(child: child);
    return Semantics(image: true, label: label, child: child);
  }
}
