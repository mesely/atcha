import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../../design/design.dart';

/// Whose answer an envelope holds: the seal's color follows the partner
/// columns (you wine, your partner rose).
enum EnvelopeOwner { you, partner }

/// A sealed answer: an ivory envelope closed with a wax seal stamped with
/// the two-circle mark. The private half of the ritual, made physical: an
/// answer is not "hidden", it is sealed until both are in.
///
/// [glow] lights the seal from behind (both answered: ready to open).
class SealedEnvelope extends StatelessWidget {
  const SealedEnvelope({
    super.key,
    required this.owner,
    this.width = AtchaSpace.x5l + AtchaSpace.x3l,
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

  static const double aspect = 0.64;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final onPaper = context.onPaper;
    Widget art = CustomPaint(
      size: Size(width, width * aspect),
      painter: _EnvelopePainter(
        body: onPaper
            ? [
                colors.paperShade,
                Color.lerp(colors.paperShade, colors.wine500, 0.1)!,
              ]
            : [colors.paperHighlight, colors.paperShade],
        flap: onPaper ? colors.paper : colors.paperHighlight,
        line: colors.onPaper.withValues(alpha: 0.12),
        shadow: colors.shade(onPaper ? 0.22 : 0.5),
        seal: owner == EnvelopeOwner.you
            ? [colors.wine600, colors.wine900]
            : [colors.rose, colors.roseDeep],
        mark: owner == EnvelopeOwner.you
            ? colors.paperHighlight.withValues(alpha: 0.8)
            : colors.paperHighlight.withValues(alpha: 0.9),
        glow: glow ? colors.champagne : null,
      ),
    );
    if (tilt != 0) art = Transform.rotate(angle: tilt, child: art);
    if (semanticLabel == null) return ExcludeSemantics(child: art);
    return Semantics(image: true, label: semanticLabel, child: art);
  }
}

class _EnvelopePainter extends CustomPainter {
  const _EnvelopePainter({
    required this.body,
    required this.flap,
    required this.line,
    required this.shadow,
    required this.seal,
    required this.mark,
    this.glow,
  });

  final List<Color> body;
  final Color flap;
  final Color line;
  final Color shadow;
  final List<Color> seal;
  final Color mark;
  final Color? glow;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final radius = Radius.circular(w * 0.06);
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, radius);
    final tip = Offset(w / 2, h * 0.56);
    final sealRadius = w * 0.125;

    if (glow != null) {
      canvas.drawCircle(
        tip,
        w * 0.5,
        Paint()
          ..shader = ui.Gradient.radial(tip, w * 0.5, [
            glow!.withValues(alpha: 0.42),
            glow!.withValues(alpha: 0),
          ]),
      );
    }

    // Contact shadow, then the body.
    canvas.drawShadow(Path()..addRRect(rrect), shadow, w * 0.04, false);
    canvas.drawRRect(
      rrect,
      Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(0, h), body),
    );

    canvas.save();
    canvas.clipRRect(rrect);
    final stroke = Paint()
      ..color = line
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1, w * 0.008)
      ..strokeJoin = StrokeJoin.round;
    // The two lower folds.
    canvas.drawPath(
      Path()
        ..moveTo(0, h)
        ..lineTo(w * 0.42, h * 0.5)
        ..moveTo(w, h)
        ..lineTo(w * 0.58, h * 0.5),
      stroke,
    );
    // The flap, closed over the top.
    final flapPath = Path()
      ..moveTo(0, 0)
      ..lineTo(w, 0)
      ..lineTo(tip.dx + w * 0.06, tip.dy - h * 0.06)
      ..quadraticBezierTo(
        tip.dx,
        tip.dy + h * 0.02,
        tip.dx - w * 0.06,
        tip.dy - h * 0.06,
      )
      ..close();
    canvas.drawShadow(flapPath, shadow, w * 0.02, false);
    canvas.drawPath(flapPath, Paint()..color = flap);
    canvas.drawPath(flapPath, stroke);
    canvas.restore();

    // Wax: a slightly irregular disc, lit from the top left.
    final wax = Path();
    const lobes = 9;
    for (var i = 0; i <= 72; i++) {
      final a = i / 72 * 2 * math.pi;
      final r = sealRadius * (1 + 0.06 * math.sin(a * lobes + 0.7));
      final p = tip + Offset(math.cos(a) * r, math.sin(a) * r);
      if (i == 0) {
        wax.moveTo(p.dx, p.dy);
      } else {
        wax.lineTo(p.dx, p.dy);
      }
    }
    wax.close();
    // The seal's shadow is a blurred copy, not canvas.drawShadow: Skia's
    // shadow fallback for this lobed (non-convex) outline never finished
    // rasterizing at 1x under a rotation (the web layouts froze on it).
    final lift = w * 0.02;
    canvas.drawPath(
      wax.shift(Offset(0, lift * 0.5)),
      Paint()
        ..color = shadow
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, lift * 0.5),
    );
    canvas.drawPath(
      wax,
      Paint()
        ..shader = ui.Gradient.radial(
          tip - Offset(sealRadius * 0.4, sealRadius * 0.45),
          sealRadius * 1.5,
          seal,
        ),
    );
    // The stamped rim.
    canvas.drawCircle(
      tip,
      sealRadius * 0.74,
      Paint()
        ..color = mark.withValues(alpha: 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = sealRadius * 0.06,
    );
    // The two-circle mark, embossed.
    final markPaint = Paint()
      ..color = mark
      ..style = PaintingStyle.stroke
      ..strokeWidth = sealRadius * 0.1;
    final r = sealRadius * 0.3;
    canvas.drawCircle(tip - Offset(r * 0.5, 0), r, markPaint);
    canvas.drawCircle(tip + Offset(r * 0.5, 0), r, markPaint);
  }

  @override
  bool shouldRepaint(_EnvelopePainter old) =>
      old.glow != glow ||
      old.flap != flap ||
      old.line != line ||
      old.shadow != shadow ||
      old.mark != mark ||
      !_same(old.body, body) ||
      !_same(old.seal, seal);

  static bool _same(List<Color> a, List<Color> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

/// The empty place where your partner's envelope will land: a dashed
/// outline in the envelope's shape around their breathing avatar.
class EnvelopeSlot extends StatelessWidget {
  const EnvelopeSlot({
    super.key,
    required this.partnerName,
    this.width = AtchaSpace.x5l + AtchaSpace.x3l,
    this.semanticLabel,
  });

  final String partnerName;
  final double width;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final onPaper = context.onPaper;
    final h = width * SealedEnvelope.aspect;
    final slot = CustomPaint(
      size: Size(width, h),
      painter: _DashedFramePainter(
        color: onPaper
            ? colors.onPaper.withValues(alpha: 0.22)
            : colors.textPrimary.withValues(alpha: 0.3),
        radius: width * 0.06,
      ),
      child: SizedBox(
        width: width,
        height: h,
        child: Center(
          child: Stack(
            alignment: Alignment.center,
            children: [
              Avatar(
                role: AvatarRole.partner,
                size: h * 0.42,
                waiting: true,
                breathe: true,
              ),
              Text(
                Avatar.initialsOf(partnerName),
                textScaler: TextScaler.noScaling,
                style: context.type.title3.copyWith(
                  fontSize: h * 0.18,
                  color: (onPaper ? colors.roseDeep : colors.rose).withValues(
                    alpha: 0.7,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (semanticLabel == null) return ExcludeSemantics(child: slot);
    return Semantics(label: semanticLabel, child: slot);
  }
}

class _DashedFramePainter extends CustomPainter {
  const _DashedFramePainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(1),
          Radius.circular(radius),
        ),
      );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    for (final metric in path.computeMetrics()) {
      const dash = 6.0;
      const gap = 6.0;
      for (var d = 0.0; d < metric.length; d += dash + gap) {
        canvas.drawPath(metric.extractPath(d, d + dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedFramePainter old) =>
      old.color != color || old.radius != radius;
}

/// Two envelopes side by side in [available] width, never wider than the
/// envelope's natural size.
double envelopeWidthFor(double available) {
  const natural = AtchaSpace.x5l + AtchaSpace.x3l;
  final fit = (available - AtchaSpace.lg) / 2 - AtchaSpace.sm;
  return fit < natural ? fit : natural;
}

/// Both answers in, both seals lit: the moment before the reveal.
class EnvelopePairReady extends StatelessWidget {
  const EnvelopePairReady({
    super.key,
    this.width = AtchaSpace.x5l + AtchaSpace.x3l + AtchaSpace.sm,
  });

  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: width * SealedEnvelope.aspect + AtchaSpace.lg,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Transform.translate(
            offset: Offset(-width * 0.36, 0),
            child: SealedEnvelope(
              owner: EnvelopeOwner.you,
              width: width,
              glow: true,
              tilt: -0.08,
            ),
          ),
          Transform.translate(
            offset: Offset(width * 0.36, AtchaSpace.sm),
            child: SealedEnvelope(
              owner: EnvelopeOwner.partner,
              width: width,
              glow: true,
              tilt: 0.07,
            ),
          ),
        ],
      ).atchaBreathe(depth: 0.025),
    );
  }
}
