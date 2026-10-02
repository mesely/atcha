import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// ATCHA's original illustrations in the two-circle motif (project-owned).
///
/// Every scene has a transparent background and is drawn for the wine
/// world. Regenerate with `python3 assets/art/src/scenes.py`.
enum AtchaIllustration {
  // Brand mark.
  markIvory('mark_ivory', Size(120, 80)),
  markRose('mark_rose', Size(120, 80)),

  /// For ivory paper surfaces.
  markWine('mark_wine', Size(120, 80)),

  // Onboarding story, in order.
  /// Two of you, one question a day.
  onboardingDaily('onboarding_daily', Size(360, 320)),

  /// Answer privately: it stays sealed.
  onboardingSealed('onboarding_sealed', Size(360, 320)),

  /// Reveal together.
  onboardingReveal('onboarding_reveal', Size(360, 320)),

  /// Your story grows.
  onboardingStory('onboarding_story', Size(360, 320)),

  // Moments.
  /// Pairing: two circles, a bridge and an invite code.
  connect('connect', Size(360, 300)),

  /// The two of you just connected.
  connected('connected', Size(360, 300)),

  /// Paywall hero in champagne.
  paywallHero('paywall_hero', Size(360, 280)),

  // Reveal motif layers: same canvas, stack glow, you, partner, lens.
  // See AtchaMotifLayers.
  revealGlow('reveal_glow', Size(320, 200)),
  revealYou('reveal_you', Size(320, 200)),
  revealPartner('reveal_partner', Size(320, 200)),
  revealLens('reveal_lens', Size(320, 200)),

  // Empty states.
  emptyMemories('empty_memories', Size(240, 180)),
  emptyDates('empty_dates', Size(240, 180)),
  emptySavedIdeas('empty_saved_ideas', Size(240, 180)),
  emptySavedAnswers('empty_saved_answers', Size(240, 180)),
  emptyHistory('empty_history', Size(240, 180)),
  emptyGames('empty_games', Size(240, 180)),
  offline('offline', Size(240, 180)),
  error('error', Size(240, 180)),
  noResults('no_results', Size(240, 180)),

  // Decorative backgrounds, for subtle use behind heroes.
  bgOrbits('bg_orbits', Size(400, 400)),
  bgLensGlow('bg_lens_glow', Size(400, 400)),
  bgHeroGlow('bg_hero_glow', Size(400, 500));

  const AtchaIllustration(this.file, this.size);

  /// File stem in `assets/art/scenes/`.
  final String file;

  /// The SVG's intrinsic size (its viewBox).
  final Size size;

  String get assetPath => 'assets/art/scenes/$file.svg';
  double get aspectRatio => size.width / size.height;

  /// The onboarding story scenes, in order.
  static const onboarding = [
    onboardingDaily,
    onboardingSealed,
    onboardingReveal,
    onboardingStory,
  ];
}

/// Renders an [AtchaIllustration].
///
/// Give a [width], a [height], both, or neither (it then fills the width
/// it is given). The scene keeps its aspect ratio while loading, so the
/// layout never jumps. Without a [semanticLabel] it is decorative and
/// excluded from semantics.
class AtchaScene extends StatelessWidget {
  const AtchaScene(
    this.illustration, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.semanticLabel,
  });

  final AtchaIllustration illustration;
  final double? width;
  final double? height;
  final BoxFit fit;
  final AlignmentGeometry alignment;
  final String? semanticLabel;

  /// Loads and caches a scene ahead of time (for example, the next
  /// onboarding page) so it paints on the first frame.
  static Future<void> precache(AtchaIllustration illustration) async {
    final loader = SvgAssetLoader(illustration.assetPath);
    await svg.cache.putIfAbsent(
      loader.cacheKey(null),
      () => loader.loadBytes(null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final picture = SvgPicture.asset(
      illustration.assetPath,
      fit: fit,
      alignment: alignment,
      semanticsLabel: semanticLabel,
      excludeFromSemantics: semanticLabel == null,
    );
    if (width != null && height != null) {
      return SizedBox(width: width, height: height, child: picture);
    }
    return SizedBox(
      width: width,
      height: height,
      child: AspectRatio(aspectRatio: illustration.aspectRatio, child: picture),
    );
  }
}
