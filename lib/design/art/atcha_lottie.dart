import 'package:flutter/widgets.dart';
import 'package:lottie/lottie.dart';

import 'atcha_object.dart';

/// Google Noto animated emoji (Lottie, CC BY 4.0) for reactions and
/// celebration moments. Attribution: `docs/assets.md` and the in-app
/// licenses page ([registerArtLicenses]).
enum AtchaAnimation {
  heart('heart', '2764_fe0f', AtchaObject.redHeart),
  sparkles('sparkles', '2728', AtchaObject.sparkles),
  partyPopper('party_popper', '1f389', AtchaObject.partyPopper),
  smilingHearts('smiling_hearts', '1f970', AtchaObject.smilingFaceWithHearts),
  openMouth('open_mouth', '1f62e', AtchaObject.faceWithOpenMouth),
  thinking('thinking', '1f914', AtchaObject.thinkingFace),
  speechBalloon('speech_balloon', '1f4ac', AtchaObject.speechBalloon),
  clapping('clapping', '1f44f', AtchaObject.clappingHands),
  fire('fire', '1f525', AtchaObject.fire),
  hugging('hugging', '1f917', AtchaObject.huggingFace),
  hourglass('hourglass', '23f3', AtchaObject.hourglass),
  raisingHands('raising_hands', '1f64c', AtchaObject.raisingHands),
  loveLetter('love_letter', '1f48c', AtchaObject.loveLetter),
  glowingStar('glowing_star', '1f31f', AtchaObject.glowingStar);

  const AtchaAnimation(this.file, this.codepoint, this.fallback);

  /// File stem in `assets/art/lottie/`.
  final String file;

  /// Unicode sequence the Noto source is published under.
  final String codepoint;

  /// The static 3D object shown when animations are disabled.
  final AtchaObject fallback;

  String get assetPath => 'assets/art/lottie/$file.json';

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

/// Plays an [AtchaAnimation].
///
/// Honors reduced motion: when `MediaQuery.disableAnimations` is set it
/// shows the matching static 3D object instead. While the composition loads
/// it keeps its size and stays empty, so layouts don't jump.
class AtchaLottie extends StatelessWidget {
  const AtchaLottie(
    this.animation, {
    super.key,
    this.size = 48,
    this.repeat = true,
    this.controller,
    this.onLoaded,
    this.semanticLabel,
  });

  final AtchaAnimation animation;
  final double size;

  /// Loops when true; plays once otherwise. Ignored with a [controller].
  final bool repeat;

  /// Drive the animation yourself (for example, play once on a reveal).
  final Animation<double>? controller;
  final void Function(LottieComposition)? onLoaded;

  /// Without a label the animation is decorative and excluded from
  /// semantics.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final Widget child;
    if (still) {
      child = Image.asset(
        animation.fallback.assetPath,
        width: size,
        height: size,
        excludeFromSemantics: true,
      );
    } else {
      child = Lottie.asset(
        animation.assetPath,
        width: size,
        height: size,
        repeat: repeat,
        controller: controller,
        onLoaded: onLoaded,
        options: LottieOptions(enableMergePaths: true),
        frameBuilder: (context, child, composition) =>
            composition == null ? SizedBox.square(dimension: size) : child,
        errorBuilder: (context, error, stack) => Image.asset(
          animation.fallback.assetPath,
          width: size,
          height: size,
          excludeFromSemantics: true,
        ),
      );
    }
    final label = semanticLabel;
    if (label == null) return ExcludeSemantics(child: child);
    return Semantics(image: true, label: label, child: child);
  }
}
