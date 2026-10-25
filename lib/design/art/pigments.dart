import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// The painter's palette: a handful of pigments the old masters used, so
/// that colour in Atcha is chosen the way a painter chooses it, by material,
/// not by hue wheel.
///
/// The references are deliberate. Vermeer built a room from lead-tin yellow,
/// natural ultramarine (lapis), vermilion, verdigris and umber, lit from one
/// window at the left, with cool shadows and warm bounce light. Baroque
/// painters (Rembrandt, Caravaggio) let a single warm light fall out of
/// near-black umber. Atcha keeps one light source (upper left, the window)
/// everywhere: highlights lean warm, shadows lean cool, never grey.
abstract final class AtchaPigments {
  /// Lead-tin yellow: Vermeer's jacket, a candle flame, sunlight on a wall.
  static const Color leadTinYellow = Color(0xFFE8B83E);

  /// Vermilion: sealing wax, a ribbon, a lit lip.
  static const Color vermilion = Color(0xFFC8402D);

  /// Madder lake: the deep rose of a glaze over vermilion.
  static const Color madder = Color(0xFFB9405C);

  /// Verdigris and green earth: a curtain in shadow, a copper bowl.
  static const Color verdigris = Color(0xFF4F8F78);

  /// Natural ultramarine (lapis lazuli): the most precious blue.
  static const Color ultramarine = Color(0xFF2F51A8);

  /// Raw umber: the dark room around the light.
  static const Color umber = Color(0xFF4B3223);

  /// Lead white: the warm white of a pearl, never paper-white.
  static const Color leadWhite = Color(0xFFF7EEDF);

  /// Ivory black: the deepest dark, faintly warm.
  static const Color ivoryBlack = Color(0xFF211619);

  /// Gold leaf: gilded frames, a halo, the edge a candle finds.
  static const Color goldLeaf = Color(0xFFD9B35E);

  /// Gold in shadow (the lower, duller edge of a frame).
  static const Color goldShade = Color(0xFF8E6A2C);

  /// Blush pearl: the pink that lives in the edge of a pearl.
  static const Color pearlRose = Color(0xFFEBBFC8);

  /// Rose in shadow: the dull wine-pink of a frame's far edge.
  static const Color roseShade = Color(0xFF8A4A5C);
}

/// The light on the edge of a frame, per world: ivory-white falling to blush
/// on the dark world, white falling to dull rose on the light one. (Gold
/// stays for Atcha+; frames are lit, not gilded.)
abstract final class AtchaFrame {
  static Color light({required bool dark}) => dark
      ? AtchaPigments.leadWhite.withValues(alpha: 0.9)
      : const Color(0xFFFFFFFF);

  static Color shade({required bool dark}) => dark
      ? AtchaPigments.pearlRose.withValues(alpha: 0.26)
      : AtchaPigments.roseShade.withValues(alpha: 0.4);
}

/// How one pigment is painted as a sphere: a warm highlight that carries a
/// little of the light, the body colour, a cool-leaning shadow (never
/// black), and the warm light bouncing back from the table.
@immutable
class AtchaGlaze {
  const AtchaGlaze({
    required this.highlight,
    required this.body,
    required this.shadow,
    required this.bounce,
  });

  final Color highlight;
  final Color body;
  final Color shadow;
  final Color bounce;

  @override
  bool operator ==(Object other) =>
      other is AtchaGlaze &&
      other.highlight == highlight &&
      other.body == body &&
      other.shadow == shadow &&
      other.bounce == bounce;

  @override
  int get hashCode => Object.hash(highlight, body, shadow, bounce);

  /// A pearl before any pigment: lead white with a warm, cool-leaning shadow.
  static const AtchaGlaze pearl = AtchaGlaze(
    highlight: Color(0xFFFFFAF0),
    body: Color(0xFFEADFD0),
    shadow: Color(0xFF8D7F8C),
    bounce: Color(0xFFF2D9B8),
  );

  /// Between two glazes (a pearl being painted as it slides).
  static AtchaGlaze lerp(AtchaGlaze a, AtchaGlaze b, double t) => AtchaGlaze(
    highlight: Color.lerp(a.highlight, b.highlight, t)!,
    body: Color.lerp(a.body, b.body, t)!,
    shadow: Color.lerp(a.shadow, b.shadow, t)!,
    bounce: Color.lerp(a.bounce, b.bounce, t)!,
  );

  /// A glaze on the same pigment, a touch deeper for light worlds, where a
  /// pale pearl would disappear into cream.
  AtchaGlaze deepened(double t) => AtchaGlaze(
    highlight: Color.lerp(highlight, body, t * 0.4)!,
    body: Color.lerp(body, shadow, t * 0.35)!,
    shadow: Color.lerp(shadow, AtchaPigments.ivoryBlack, t * 0.4)!,
    bounce: bounce,
  );
}
