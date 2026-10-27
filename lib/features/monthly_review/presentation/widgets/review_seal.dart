import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../design/design.dart';
import '../../domain/review_models.dart';

/// The stamp on a postcard (the board's `.stamp`): a dashed circle with the
/// month and the year in it, turned a little. Empty before you have talked
/// (a faint ring), half inked once you have (the left half washed), fully
/// inked when you both have. No metal, no numbers of achievement; the mark
/// says *when*, never *how well*.
///
/// With [pressIn] the stamp lands on the card the way a real one does
/// (scaled down onto it, a spring, the success haptic), over the major
/// duration. Reduced motion shows the end state.
class ReviewSeal extends StatefulWidget {
  const ReviewSeal({
    super.key,
    required this.level,
    required this.month,
    this.size = 52,
    this.pressIn = false,
    this.year,
    this.hue = AtHue.nar,
  });

  final SealLevel level;

  /// The month's name, in the stamp.
  final String month;
  final String? year;
  final double size;

  /// Play the stamping motion once when first shown.
  final bool pressIn;

  /// The ink of the stamp: the month's own hue.
  final AtHue hue;

  @override
  State<ReviewSeal> createState() => _ReviewSealState();
}

class _ReviewSealState extends State<ReviewSeal> {
  bool _played = false;

  @override
  void initState() {
    super.initState();
    if (widget.pressIn && widget.level != SealLevel.none) {
      AtchaHaptics.success();
      _played = true;
    }
  }

  @override
  void didUpdateWidget(ReviewSeal old) {
    super.didUpdateWidget(old);
    if (widget.pressIn && !_played && widget.level != SealLevel.none) {
      _played = true;
      AtchaHaptics.success();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final motion = context.motion;
    final ink = context.at.hue(widget.hue).deep;
    final fill = widget.level.index / 2;
    final stateLabel = switch (widget.level) {
      SealLevel.none => l10n.monthlySealStateNone,
      SealLevel.half => l10n.monthlySealStateHalf,
      SealLevel.full => l10n.monthlySealStateFull,
    };
    final size = widget.size;
    Widget stamp = TweenAnimationBuilder<double>(
      tween: Tween<double>(end: fill),
      duration: motion.durationMajor,
      curve: motion.curveExpressive,
      builder: (context, value, _) => CustomPaint(
        size: Size.square(size),
        painter: _SealPainter(fill: value, ink: ink),
        child: SizedBox(
          width: size,
          height: size,
          child: Center(
            child: Text(
              widget.year == null
                  ? atEyebrow(widget.month)
                  : '${atEyebrow(widget.month)}\n${widget.year}',
              textAlign: TextAlign.center,
              textScaler: TextScaler.noScaling,
              style: TextStyle(
                fontFamily: 'Inter',
                fontWeight: FontWeight.w600,
                fontSize: size * 0.154,
                height: 10 / 8,
                letterSpacing: size * 0.154 * .12,
                color: ink.withValues(alpha: 0.6 + 0.4 * value),
              ),
            ),
          ),
        ),
      ),
    );
    if (widget.pressIn && !motion.reduced && widget.level != SealLevel.none) {
      stamp = TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: 1),
        duration: motion.durationMajor,
        curve: motion.curveExpressive,
        builder: (context, t, child) {
          // Lands from larger and a little turned, then settles.
          final scale = 1.45 - 0.45 * t;
          return Opacity(
            opacity: math.min(1, t * 3),
            child: Transform.rotate(
              angle: -0.22 * (1 - t),
              child: Transform.scale(scale: scale, child: child),
            ),
          );
        },
        child: stamp,
      );
    }
    return Semantics(
      label: l10n.monthlySealSemantics(stateLabel),
      container: true,
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: Transform.rotate(angle: -12 * math.pi / 180, child: stamp),
        ),
      ),
    );
  }
}

class _SealPainter extends CustomPainter {
  _SealPainter({required this.fill, required this.ink});

  /// 0 empty, 0.5 half (left side), 1 full.
  final double fill;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 - 1;
    final f = fill.clamp(0.0, 1.0);
    // The ink wash: the left half when half sealed, all of it when sealed.
    if (f > 0) {
      canvas
        ..save()
        ..clipRect(Rect.fromLTWH(0, 0, size.width * f, size.height))
        ..drawCircle(c, r, Paint()..color = ink.withValues(alpha: 0.16))
        ..restore();
    }
    // The ring: dashed, fainter until it is inked.
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.butt
      ..color = ink.withValues(alpha: 0.5 + 0.5 * f);
    final path = Path()..addOval(Rect.fromCircle(center: c, radius: r));
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      const dash = 5.0;
      const gap = 3.2;
      while (d < metric.length) {
        canvas.drawPath(
          metric.extractPath(d, math.min(d + dash, metric.length)),
          ring,
        );
        d += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(_SealPainter old) => old.fill != fill || old.ink != ink;
}
