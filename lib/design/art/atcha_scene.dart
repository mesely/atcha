import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme.dart';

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
    final light = context.colors.isLight;
    final picture = SvgPicture.asset(
      illustration.assetPath,
      // The scenes are drawn in the red theme's tones; on a light world
      // they are re-inked so their shapes keep their edges.
      colorMapper: light ? const _LightWorldInks() : null,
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

/// Re-inks a scene for a light world (the yellow theme): ivory shapes turn
/// white, rose turns coral, champagne turns gold, wine turns amber and the
/// deep shadows turn warm brown. Alpha is kept.
class _LightWorldInks extends ColorMapper {
  const _LightWorldInks();

  static const _map = <int, int>{
    0xFBF5EE: 0xFFFFFF, // ivory50
    0xF4EADF: 0xFFFCF4, // ivory100
    0xE9DACA: 0xF6E7CB, // ivory200
    0xE7A9B0: 0xEE8A6A, // rose300 → coral
    0xF2C9CB: 0xF8B898, // rose200
    0xC98790: 0xD9714F,
    0xE9C38F: 0xF2B33D, // champagne → gold
    0xFBE7C6: 0xFCE3A0,
    0x84324C: 0xC4812E, // wine500 → amber
    0x7A2D46: 0xB06A1E,
    0x64253A: 0x9A5A18,
    0x4A1A2B: 0x7A4511,
    0x361220: 0x62350D,
    0x2A0E17: 0x3A2405, // ink
    0x170609: 0x6B4510, // shadow
    0xE08A6D: 0xE0703F,
  };

  @override
  Color substitute(
    String? id,
    String elementName,
    String attributeName,
    Color color,
  ) {
    final rgb = color.toARGB32() & 0xFFFFFF;
    final to = _map[rgb];
    if (to == null) return color;
    return Color((color.toARGB32() & 0xFF000000) | to);
  }
}
