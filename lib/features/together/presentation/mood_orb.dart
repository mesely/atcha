import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../design/art/pigments.dart';
import '../../../design/design.dart';
import '../domain/together.dart';

/// One state of Günün hâli, painted as a pearl in the way Vermeer paints
/// one: lit from a window at the upper left (the highlight is the window,
/// mullions and all), a warm bounce of light from the table, a shadow that
/// leans cool instead of grey, and a soft cast shadow. Each mood is a
/// pigment: lead-tin yellow, madder, verdigris, ultramarine, and a black
/// pearl for a heavy day. Chosen, it is set in a thin ring of gold leaf.
class MoodOrb extends StatelessWidget {
  const MoodOrb(this.mood, {super.key, this.size = 28, this.selected = false});

  final Mood mood;
  final double size;
  final bool selected;

  /// How the pigment of [mood] is glazed; deeper on a light world.
  static AtchaGlaze glaze(Mood mood, {required bool light}) {
    final g = switch (mood) {
      Mood.bright => const AtchaGlaze(
        highlight: Color(0xFFFFF0BC),
        body: AtchaPigments.leadTinYellow,
        shadow: Color(0xFF8C4E1A),
        bounce: Color(0xFFF29B4B),
      ),
      Mood.good => const AtchaGlaze(
        highlight: Color(0xFFFFC4C6),
        body: Color(0xFFD04A5C),
        shadow: Color(0xFF521629),
        bounce: Color(0xFFF0775F),
      ),
      Mood.calm => const AtchaGlaze(
        highlight: Color(0xFFD6ECDF),
        body: Color(0xFF5FA088),
        shadow: Color(0xFF1F4547),
        bounce: Color(0xFFA6D2A4),
      ),
      Mood.tired => const AtchaGlaze(
        highlight: Color(0xFFC4D2F7),
        body: Color(0xFF38589F),
        shadow: Color(0xFF16235E),
        bounce: Color(0xFF7C98E6),
      ),
      Mood.heavy => const AtchaGlaze(
        highlight: Color(0xFFDCC9D3),
        body: Color(0xFF6C5662),
        shadow: Color(0xFF1E1418),
        bounce: Color(0xFF8A7080),
      ),
    };
    return light ? g.deepened(0.6) : g;
  }

  @override
  Widget build(BuildContext context) {
    final light = context.colors.isLight;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: PearlPainter(
          glaze: glaze(mood, light: light),
          castShadow: (light ? AtchaPigments.umber : AtchaPigments.ivoryBlack)
              .withValues(alpha: light ? 0.3 : 0.55),
          gilded: selected,
        ),
      ),
    );
  }
}

/// A pearl with any glaze (the one on the wire in Günün hâli changes
/// pigment as it slides).
class Pearl extends StatelessWidget {
  const Pearl({
    super.key,
    required this.glaze,
    this.size = 52,
    this.gilded = false,
    this.nacre = 0.4,
  });

  final AtchaGlaze glaze;
  final double size;
  final bool gilded;

  /// How much mother-of-pearl sheen plays over the body (0–1): a pearl not
  /// yet painted has the most.
  final double nacre;

  @override
  Widget build(BuildContext context) {
    final light = context.colors.isLight;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: PearlPainter(
          glaze: glaze,
          castShadow: (light ? AtchaPigments.umber : AtchaPigments.ivoryBlack)
              .withValues(alpha: light ? 0.3 : 0.55),
          gilded: gilded,
          nacre: nacre,
        ),
      ),
    );
  }
}

/// A glazed sphere: cast shadow, body, warm bounce, cool rim, the window
/// reflection, a glint, and (when [gilded]) a halo and a ring of gold leaf.
class PearlPainter extends CustomPainter {
  PearlPainter({
    required this.glaze,
    required this.castShadow,
    this.gilded = false,
    this.nacre = 0,
  });

  final AtchaGlaze glaze;
  final Color castShadow;
  final bool gilded;
  final double nacre;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.shortestSide / 2;
    final radius = r * 0.82;
    final c = size.center(Offset.zero).translate(0, -r * 0.05);
    final body = Rect.fromCircle(center: c, radius: radius);

    // Halo of the pigment, only when chosen.
    if (gilded) {
      canvas.drawCircle(
        c,
        radius * 1.22,
        Paint()
          ..color = glaze.body.withValues(alpha: 0.42)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.45),
      );
    }

    // Cast shadow on the table.
    canvas.drawOval(
      Rect.fromCenter(
        center: c.translate(radius * 0.1, radius * 0.98),
        width: radius * 1.7,
        height: radius * 0.4,
      ),
      Paint()
        ..color = castShadow
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.2),
    );

    // Body: the window's highlight, the pigment, then a cool shadow.
    canvas.drawCircle(
      c,
      radius,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.46, -0.52),
          radius: 1.12,
          colors: [
            Color.lerp(glaze.highlight, glaze.body, 0.2)!,
            glaze.body,
            glaze.shadow,
          ],
          stops: const [0, 0.4, 1],
        ).createShader(body),
    );

    // Warm light bouncing back from the table into the shadow side.
    canvas.drawCircle(
      c,
      radius,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0.5, 0.78),
          radius: 0.62,
          colors: [
            glaze.bounce.withValues(alpha: 0.55),
            glaze.bounce.withValues(alpha: 0),
          ],
        ).createShader(body),
    );

    // Mother-of-pearl: a thin film that shifts colour across the body, rose
    // to gold to sea-green to lilac, strongest where the surface turns.
    if (nacre > 0) {
      canvas.save();
      canvas.clipPath(Path()..addOval(body));
      canvas.drawCircle(
        c,
        radius,
        Paint()
          ..shader = SweepGradient(
            center: const Alignment(-0.15, -0.1),
            transform: const GradientRotation(-0.9),
            colors: [
              const Color(0xFFF4B8C8).withValues(alpha: 0.30 * nacre),
              const Color(0xFFF2D58A).withValues(alpha: 0.26 * nacre),
              const Color(0xFF9FD8C2).withValues(alpha: 0.28 * nacre),
              const Color(0xFFB9A7F0).withValues(alpha: 0.30 * nacre),
              const Color(0xFFF4B8C8).withValues(alpha: 0.30 * nacre),
            ],
          ).createShader(body)
          ..blendMode = BlendMode.plus,
      );
      canvas.restore();
    }

    // The turning edge: a cool, soft darkening where the sphere leaves the
    // light (what keeps it round rather than flat).
    canvas.drawCircle(
      c,
      radius * 0.95,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = radius * 0.16
        ..color = glaze.shadow.withValues(alpha: 0.5)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.1),
    );

    // The window, reflected: panes with a mullion between them, as in a
    // pearl by Vermeer. Large pearls get four panes (a cross), small ones
    // two tall panes: the same window, at the size the eye can still read.
    final small = r < 24;
    canvas.save();
    canvas.clipPath(Path()..addOval(body));
    canvas.translate(c.dx - radius * 0.36, c.dy - radius * 0.44);
    canvas.rotate(-0.38);
    final rows = small ? 1 : 2;
    final pane = small
        ? Size(radius * 0.2, radius * 0.34)
        : Size(radius * 0.21, radius * 0.17);
    final gap = radius * (small ? 0.045 : 0.035);
    final bloom = Rect.fromLTWH(
      -gap,
      -gap,
      pane.width * 2 + gap * 3,
      pane.height * rows + gap * (rows + 1),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(bloom, Radius.circular(radius * 0.08)),
      Paint()
        ..color = AtchaPigments.leadWhite.withValues(alpha: 0.3)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.14),
    );
    final glass = Paint()
      ..color = AtchaPigments.leadWhite.withValues(alpha: 0.82)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.045);
    for (var row = 0; row < rows; row++) {
      for (var col = 0; col < 2; col++) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(
              col * (pane.width + gap),
              row * (pane.height + gap),
              pane.width,
              pane.height,
            ),
            Radius.circular(radius * 0.035),
          ),
          glass,
        );
      }
    }
    canvas.restore();

    // A small glint where the bounce light catches the lower rim.
    canvas.drawCircle(
      c.translate(radius * 0.52, radius * 0.6),
      radius * 0.06,
      Paint()
        ..color = glaze.highlight.withValues(alpha: 0.7)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.03),
    );

    // Set in gold leaf when chosen: a dark gap, then the gilded ring, lit
    // at the upper left and dull at the lower right.
    if (gilded) {
      final ring = Rect.fromCircle(center: c, radius: radius * 1.13);
      canvas.drawCircle(
        c,
        radius * 1.13,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(1.6, radius * 0.11)
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AtchaPigments.leadWhite,
              AtchaPigments.goldLeaf,
              AtchaPigments.goldShade,
            ],
            stops: [0, 0.4, 1],
          ).createShader(ring),
      );
    }
  }

  @override
  bool shouldRepaint(PearlPainter old) =>
      old.glaze != glaze ||
      old.castShadow != castShadow ||
      old.gilded != gilded ||
      old.nacre != nacre;
}
