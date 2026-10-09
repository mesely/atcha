import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme.dart';
import 'art_palette.dart';
import 'atcha_object.dart';

/// A 3D object with ATCHA's consistent treatment: it sits on a soft glow
/// disc, turned slightly, over a warm contact shadow.
///
/// Use one to three per view. To let it bleed off a card edge, place it in
/// a `Stack` with a negative `Positioned` offset and clip the card.
///
/// Without a [semanticLabel] the object is decorative and excluded from
/// semantics.
class ArtObject extends StatelessWidget {
  const ArtObject(
    this.object, {
    super.key,
    this.size = 96,
    this.glow = true,
    this.tilt = -6,
    this.shadow = true,
    this.glowColor,
    this.shadowColor,
    this.objectScale = 0.64,
    this.semanticLabel,
  });

  final AtchaObject object;

  /// Side of the square the treatment occupies (glow included).
  final double size;

  /// Draws the soft glow disc behind the object.
  final bool glow;

  /// Rotation in degrees; positive turns clockwise.
  final double tilt;

  /// Draws the contact shadow under the object.
  final bool shadow;

  /// Defaults to the theme's pale warmth.
  final Color? glowColor;

  /// Defaults to the theme's warm shadow tone.
  final Color? shadowColor;

  /// Object size as a share of [size].
  final double objectScale;

  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final objectSide = size * objectScale;
    // Decode at the drawn size, not the source PNG's: a catalog of these
    // must not hold dozens of full-size bitmaps.
    final decodeWidth = math.max(
      1,
      (objectSide * MediaQuery.devicePixelRatioOf(context)).ceil(),
    );
    final image = Image.asset(
      object.assetPath,
      width: objectSide,
      height: objectSide,
      cacheWidth: decodeWidth,
      excludeFromSemantics: true,
      gaplessPlayback: true,
    );
    final art = SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _TreatmentPainter(
          glow: glow ? (glowColor ?? context.colors.glowRose) : null,
          shadow: shadow ? (shadowColor ?? context.colors.tones.shadow) : null,
          objectScale: objectScale,
        ),
        child: Align(
          alignment: const Alignment(0, -0.08),
          child: tilt == 0
              ? image
              : Transform.rotate(angle: tilt * math.pi / 180, child: image),
        ),
      ),
    );
    final label = semanticLabel;
    if (label == null) return ExcludeSemantics(child: art);
    return Semantics(image: true, label: label, child: art);
  }
}

class _TreatmentPainter extends CustomPainter {
  const _TreatmentPainter({
    required this.glow,
    required this.shadow,
    required this.objectScale,
  });

  final Color? glow;
  final Color? shadow;
  final double objectScale;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    final glow = this.glow;
    if (glow != null) {
      // Halo: light spilling onto the wine around the disc.
      canvas.drawCircle(
        center,
        r,
        Paint()
          ..shader = RadialGradient(
            colors: [
              glow.withValues(alpha: 0.20),
              glow.withValues(alpha: 0.08),
              glow.withValues(alpha: 0),
            ],
            stops: const [0.45, 0.72, 1],
          ).createShader(Rect.fromCircle(center: center, radius: r)),
      );
      // Disc: lit from the top left, so the object has a surface to sit on.
      final disc = r * 0.7;
      final discRect = Rect.fromCircle(center: center, radius: disc);
      canvas
        ..drawCircle(
          center,
          disc,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                glow.withValues(alpha: 0.24),
                glow.withValues(alpha: 0.07),
              ],
            ).createShader(discRect),
        )
        ..drawCircle(
          center,
          disc - 0.5,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1
            ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                ArtPalette.ivory50.withValues(alpha: 0.14),
                ArtPalette.ivory50.withValues(alpha: 0),
              ],
            ).createShader(discRect),
        );
    }
    final shadow = this.shadow;
    if (shadow != null) {
      final w = size.width * objectScale * 0.72;
      final h = w * 0.2;
      final c = center.translate(0, size.height * objectScale * 0.42);
      canvas.drawOval(
        Rect.fromCenter(center: c, width: w, height: h),
        Paint()
          ..color = shadow.withValues(alpha: 0.7)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, h * 0.45),
      );
    }
  }

  @override
  bool shouldRepaint(_TreatmentPainter old) =>
      old.glow != glow ||
      old.shadow != shadow ||
      old.objectScale != objectScale;
}
