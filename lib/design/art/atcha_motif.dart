import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme.dart';
import 'art_palette.dart';
import 'atcha_scene.dart';

/// The layers of the reveal motif: the two circles meeting.
enum AtchaMotifLayer { glow, you, partner, lens }

/// Reveal-motif layers as separate SVGs on one shared canvas, for screens
/// that choreograph their own animation.
///
/// The layers are drawn in their final, met positions. Stack them in
/// [AtchaMotifLayer] order, slide [AtchaMotifLayer.you] in from the left
/// and [AtchaMotifLayer.partner] from the right, then fade in
/// [AtchaMotifLayer.lens] and [AtchaMotifLayer.glow]. For a ready-made,
/// progress-driven version use [AtchaRevealMotif].
abstract final class AtchaMotifLayers {
  /// Canvas shared by every layer (logical px at scale 1).
  static const canvas = Size(320, 200);

  /// Circle radius on [canvas].
  static const radius = 56.0;

  /// Final circle centres on [canvas].
  static const youCentre = Offset(132, 100);
  static const partnerCentre = Offset(188, 100);

  static AtchaIllustration illustration(AtchaMotifLayer layer) =>
      switch (layer) {
        AtchaMotifLayer.glow => AtchaIllustration.revealGlow,
        AtchaMotifLayer.you => AtchaIllustration.revealYou,
        AtchaMotifLayer.partner => AtchaIllustration.revealPartner,
        AtchaMotifLayer.lens => AtchaIllustration.revealLens,
      };

  /// All four layers stacked at [width], with per-layer offsets (in canvas
  /// units, scaled with the width) and opacities.
  static Widget stack({
    required double width,
    Offset youOffset = Offset.zero,
    Offset partnerOffset = Offset.zero,
    double lensOpacity = 1,
    double glowOpacity = 1,
  }) {
    final scale = width / canvas.width;
    Widget layer(AtchaMotifLayer l, {Offset offset = Offset.zero}) =>
        Transform.translate(
          offset: offset * scale,
          child: AtchaScene(illustration(l), width: width),
        );
    return SizedBox(
      width: width,
      height: canvas.height * scale,
      child: ExcludeSemantics(
        child: Stack(
          children: [
            Opacity(opacity: glowOpacity, child: layer(AtchaMotifLayer.glow)),
            layer(AtchaMotifLayer.you, offset: youOffset),
            layer(AtchaMotifLayer.partner, offset: partnerOffset),
            Opacity(opacity: lensOpacity, child: layer(AtchaMotifLayer.lens)),
          ],
        ),
      ),
    );
  }
}

/// The reveal motif painted live: two circles drift together as [progress]
/// goes from 0 (apart) to 1 (met), the overlap lens lights up and a
/// champagne glow swells behind them.
///
/// Drive [progress] with an animation (apply your curve first). Under
/// reduced motion, show `progress: 1`, the static end state.
class AtchaRevealMotif extends StatelessWidget {
  const AtchaRevealMotif({
    super.key,
    required this.progress,
    this.size = AtchaMotifLayers.canvas,
    this.youColor,
    this.partnerColor,
    this.lensColors,
    this.glowColor,
    this.semanticLabel,
  });

  /// 0 = apart, 1 = met. Values outside 0..1 are clamped.
  final double progress;
  final Size size;

  /// Defaults: the original ivory, rose and champagne on a deep world;
  /// the theme's circle, warmth and gold on a light world.
  final Color? youColor;
  final Color? partnerColor;

  /// Top-to-bottom gradient of the lens.
  final List<Color>? lensColors;
  final Color? glowColor;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final light = colors.isLight;
    final paint = CustomPaint(
      size: size,
      painter: RevealMotifPainter(
        progress: progress.clamp(0.0, 1.0),
        youColor: youColor ?? (light ? colors.you : ArtPalette.ivory50),
        partnerColor:
            partnerColor ?? (light ? colors.rose : ArtPalette.rose300),
        lensColors:
            lensColors ??
            (light
                ? [colors.champagneFill, colors.roseFill, colors.rose]
                : const [
                    Color(0xFFFBE7C6),
                    ArtPalette.champagne,
                    ArtPalette.rose300,
                  ]),
        glowColor:
            glowColor ?? (light ? colors.champagneFill : ArtPalette.champagne),
      ),
    );
    final label = semanticLabel;
    if (label == null) return ExcludeSemantics(child: paint);
    return Semantics(image: true, label: label, child: paint);
  }
}

/// Painter behind [AtchaRevealMotif]; usable directly in a custom canvas.
class RevealMotifPainter extends CustomPainter {
  const RevealMotifPainter({
    required this.progress,
    required this.youColor,
    required this.partnerColor,
    required this.lensColors,
    required this.glowColor,
  });

  final double progress;
  final Color youColor;
  final Color partnerColor;
  final List<Color> lensColors;
  final Color glowColor;

  @override
  void paint(Canvas canvas, Size size) {
    final r = math.min(size.height * 0.28, size.width * 0.175);
    final center = size.center(Offset.zero);
    // Apart: a clear gap between the circles. Met: centres one radius apart.
    final apart = 2 * r + r * 0.7;
    final gap = apart + (r - apart) * progress;
    final a = center.translate(-gap / 2, 0);
    final b = center.translate(gap / 2, 0);
    final overlap = ((2 * r - gap) / r).clamp(0.0, 1.0);

    if (progress > 0) {
      // A wide, soft pool: a radial gradient squashed vertically, so it
      // fades out completely before the canvas edge.
      final glowR = math.min(r * 2.6, size.width / 2);
      final strength = 0.38 * progress * progress;
      canvas
        ..save()
        ..translate(center.dx, center.dy)
        ..scale(1, math.min(0.7, size.height / (2 * glowR)));
      final rect = Rect.fromCircle(center: Offset.zero, radius: glowR);
      canvas
        ..drawCircle(
          Offset.zero,
          glowR,
          Paint()
            ..shader = RadialGradient(
              colors: [
                glowColor.withValues(alpha: strength),
                glowColor.withValues(alpha: strength * 0.4),
                glowColor.withValues(alpha: 0),
              ],
              stops: const [0, 0.45, 1],
            ).createShader(rect),
        )
        ..restore();
    }

    // You: an ivory paper sphere.
    final youRect = Rect.fromCircle(center: a, radius: r);
    canvas.drawCircle(
      a,
      r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.4),
          radius: 0.78,
          colors: [
            Color.lerp(youColor, const Color(0xFFFFFFFF), 0.5)!,
            youColor,
            Color.lerp(youColor, ArtPalette.ivory200, 0.9)!,
          ],
          stops: const [0, 0.55, 1],
        ).createShader(youRect),
    );

    // Partner: a rose ring with a faint body.
    final ringW = math.max(1.5, r * 0.06);
    final partnerRect = Rect.fromCircle(center: b, radius: r);
    canvas.drawCircle(
      b,
      r - ringW / 2,
      Paint()..color = partnerColor.withValues(alpha: 0.12),
    );
    canvas.drawCircle(
      b,
      r - ringW / 2,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = ringW
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(partnerColor, const Color(0xFFFFFFFF), 0.3)!,
            partnerColor,
            Color.lerp(partnerColor, ArtPalette.wine500, 0.3)!,
          ],
          stops: const [0, 0.6, 1],
        ).createShader(partnerRect),
    );

    // Us: the lens, lit as the circles meet.
    if (overlap > 0) {
      final lens = Path.combine(
        PathOperation.intersect,
        Path()..addOval(youRect),
        Path()..addOval(partnerRect),
      );
      final bounds = lens.getBounds();
      canvas.saveLayer(
        bounds.inflate(1),
        Paint()..color = Color.fromRGBO(0, 0, 0, overlap),
      );
      canvas.drawPath(
        lens,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: lensColors,
          ).createShader(bounds),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(RevealMotifPainter old) =>
      old.progress != progress ||
      old.youColor != youColor ||
      old.partnerColor != partnerColor ||
      old.glowColor != glowColor ||
      !_sameColors(old.lensColors, lensColors);

  static bool _sameColors(List<Color> x, List<Color> y) {
    if (x.length != y.length) return false;
    for (var i = 0; i < x.length; i++) {
      if (x[i] != y[i]) return false;
    }
    return true;
  }
}
