import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../art/atcha_grain.dart';
import '../components/pressable.dart';
import 'at_tokens.dart';

/// A strip of washi tape holding a paper to the canvas: the hue's ink at 92 %,
/// a torn left end, faint stripes. It is decoration only (no hit testing).
class AtTape extends StatelessWidget {
  const AtTape({
    super.key,
    required this.hue,
    this.width = 84,
    this.height = 24,
    this.tilt = -5,
  });

  final AtHue hue;
  final double width;
  final double height;

  /// Degrees; the board's default is a slight lean to the left.
  final double tilt;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ExcludeSemantics(
        child: Transform.rotate(
          angle: tilt * math.pi / 180,
          child: CustomPaint(
            size: Size(width, height),
            painter: _TapePainter(context.at.hue(hue).ink),
          ),
        ),
      ),
    );
  }
}

class _TapePainter extends CustomPainter {
  const _TapePainter(this.color);

  final Color color;

  // The board's clip-path, in fractions of the strip.
  static const _points = <Offset>[
    Offset(0, .08),
    Offset(.03, 0),
    Offset(.06, .10),
    Offset(.09, 0),
    Offset(.12, .08),
    Offset(.15, 0),
    Offset(1, 0),
    Offset(1, 1),
    Offset(.15, 1),
    Offset(.12, .92),
    Offset(.09, 1),
    Offset(.06, .90),
    Offset(.03, 1),
    Offset(0, .92),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addPolygon([
        for (final p in _points) Offset(p.dx * size.width, p.dy * size.height),
      ], true);
    canvas.save();
    canvas.clipPath(path);
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = color.withValues(alpha: .92),
    );
    // Stripes: 3 px light, 6 px clear, every 9.
    final stripe = Paint()..color = const Color(0x38FFFFFF);
    for (var x = 0.0; x < size.width; x += 9) {
      canvas.drawRect(Rect.fromLTWH(x, 0, 3, size.height), stripe);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_TapePainter old) => old.color != color;
}

/// Where a tape sits on a paper: measured from the card's top edge (tape
/// overlaps it by half its height) and from the left or the right.
@immutable
class AtTapeSpec {
  const AtTapeSpec(
    this.hue, {
    this.left,
    this.right,
    this.top = -12,
    this.tilt = -5,
    this.width = 84,
    this.height = 24,
  });

  /// A tape centred on the card's top edge.
  const AtTapeSpec.centre(
    this.hue, {
    this.top = -12,
    this.tilt = -5,
    this.width = 84,
    this.height = 24,
  }) : left = null,
       right = null;

  final AtHue hue;
  final double? left;
  final double? right;
  final double top;
  final double tilt;
  final double width;
  final double height;
}

/// A rounded rectangle's dashed outline: the stitching of a paper, a felt
/// or the nav shelf.
class AtStitchPainter extends CustomPainter {
  const AtStitchPainter({
    required this.color,
    required this.radius,
    this.inset = 8,
    this.width = 1.6,
    this.dash = 4.6,
    this.gap = 3.2,
  });

  final Color color;
  final double radius;
  final double inset;
  final double width;
  final double dash;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    final rect =
        Offset(inset, inset) &
        Size(size.width - 2 * inset, size.height - 2 * inset);
    if (rect.width <= 0 || rect.height <= 0) return;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(math.max(0, radius))),
      );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.butt;
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        final end = math.min(d + dash, metric.length);
        canvas.drawPath(metric.extractPath(d, end), paint);
        d += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(AtStitchPainter old) =>
      old.color != color ||
      old.radius != radius ||
      old.inset != inset ||
      old.width != width;
}

/// The card's top-edge highlight: a 1 px light line along the inside of the
/// top edge, following the corner radius (paper, felt, the nav shelf).
class AtEdgeLightPainter extends CustomPainter {
  const AtEdgeLightPainter(this.radius, this.color);

  final double radius;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final outer = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    canvas.save();
    canvas.clipRRect(outer);
    final shifted = outer.shift(const Offset(0, 1));
    canvas.drawDRRect(outer.inflate(2), shifted, Paint()..color = color);
    canvas.restore();
  }

  @override
  bool shouldRepaint(AtEdgeLightPainter old) =>
      old.radius != radius || old.color != color;
}

/// The board's paper card: warm paper, a hard 2 px shadow under it and a long
/// soft one, a faint grain, optional dashed stitching 8 px inside the edge,
/// tape on top and figures that look over its edge.
///
/// [over] are laid above the card without clipping (Positioned children in
/// card coordinates: a bust peeking, a sticker). [tapes] hold it to the page.
class AtPaper extends StatelessWidget {
  const AtPaper({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.radius = 22,
    this.stitched = true,
    this.tapes = const [],
    this.over = const [],
    this.under = const [],
    this.grain = true,
    this.shadow = true,
    this.tilt = 0,
    this.width,
    this.color,
    this.onPressed,
    this.semanticLabel,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  /// The board's `--r-l` is 22.
  final double radius;
  final bool stitched;
  final List<AtTapeSpec> tapes;

  /// Positioned widgets above the card, outside its clip.
  final List<Widget> over;

  /// Positioned widgets behind the card (a figure that stands behind it).
  final List<Widget> under;
  final bool grain;
  final bool shadow;

  /// Degrees.
  final double tilt;
  final double? width;
  final Color? color;
  final VoidCallback? onPressed;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final r = BorderRadius.circular(radius);

    Widget face(bool pressed) {
      Widget card = DecoratedBox(
        decoration: BoxDecoration(
          color: pressed ? at.paper2 : (color ?? at.paper),
          borderRadius: r,
          boxShadow: shadow
              ? const [
                  BoxShadow(color: Color(0x4714020A), offset: Offset(0, 2)),
                  BoxShadow(
                    color: Color(0xB30A0005),
                    offset: Offset(0, 16),
                    blurRadius: 24,
                    spreadRadius: -14,
                  ),
                ]
              : null,
        ),
        child: ClipRRect(
          borderRadius: r,
          child: CustomPaint(
            foregroundPainter: AtEdgeLightPainter(
              radius,
              const Color(0xB3FFFFFF),
            ),
            child: Stack(
              children: [
                if (grain)
                  const Positioned.fill(child: AtchaGrain(opacity: 0.07)),
                if (stitched)
                  Positioned.fill(
                    child: CustomPaint(
                      painter: AtStitchPainter(
                        color: const Color(0x5C7A5560),
                        radius: radius - 8,
                      ),
                    ),
                  ),
                Padding(
                  padding: padding,
                  child: DefaultTextStyle.merge(
                    style: TextStyle(color: at.ink),
                    child: IconTheme.merge(
                      data: IconThemeData(color: at.ink),
                      child: child,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      if (width != null) card = SizedBox(width: width, child: card);
      return card;
    }

    Widget stack(Widget card) {
      if (tapes.isEmpty && over.isEmpty && under.isEmpty) return card;
      return Stack(
        clipBehavior: Clip.none,
        children: [
          ...under,
          card,
          for (final t in tapes)
            Positioned(
              left: t.left ?? (t.right == null ? 0 : null),
              right: t.right,
              top: t.top,
              child: t.left == null && t.right == null
                  ? SizedBox(
                      width: width,
                      child: Center(
                        child: AtTape(
                          hue: t.hue,
                          width: t.width,
                          height: t.height,
                          tilt: t.tilt,
                        ),
                      ),
                    )
                  : AtTape(
                      hue: t.hue,
                      width: t.width,
                      height: t.height,
                      tilt: t.tilt,
                    ),
            ),
          ...over,
        ],
      );
    }

    Widget out = onPressed == null
        ? stack(face(false))
        : AtchaPressable(
            onPressed: onPressed,
            borderRadius: r,
            semanticLabel: semanticLabel,
            pressScale: 0.985,
            builder: (context, state) => stack(face(state.pressed)),
          );
    if (tilt != 0) {
      out = Transform.rotate(angle: tilt * math.pi / 180, child: out);
    }
    return out;
  }
}

/// The felt a row or a tile rests on: a deep wine, lit on its top edge. The
/// [flat] kind is a 6 % veil with no light and no shadow.
class AtFelt extends StatelessWidget {
  const AtFelt({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.radius = 14,
    this.flat = false,
    this.color,
    this.onPressed,
    this.semanticLabel,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final bool flat;
  final Color? color;
  final VoidCallback? onPressed;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final r = BorderRadius.circular(radius);
    Widget face() => DecoratedBox(
      decoration: BoxDecoration(
        color: color ?? (flat ? at.ivory.withValues(alpha: .06) : at.felt),
        borderRadius: r,
        boxShadow: flat
            ? null
            : const [
                BoxShadow(
                  color: Color(0x99000000),
                  offset: Offset(0, 8),
                  blurRadius: 14,
                  spreadRadius: -10,
                ),
              ],
      ),
      child: ClipRRect(
        borderRadius: r,
        child: CustomPaint(
          foregroundPainter: flat
              ? null
              : AtEdgeLightPainter(radius, const Color(0x1AFFEFE4)),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
    if (onPressed == null) return face();
    return AtchaPressable(
      onPressed: onPressed,
      borderRadius: r,
      semanticLabel: semanticLabel,
      builder: (context, state) => face(),
    );
  }
}
