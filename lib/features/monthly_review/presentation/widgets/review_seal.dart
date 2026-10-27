import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../design/design.dart';
import '../../domain/review_models.dart';

/// The seal on a postcard: an ink stamp with the month in it. Empty before
/// you have talked, half inked once you have, fully inked when you both
/// have. No metal, no numbers of achievement; the mark says *when*, never
/// *how well*.
///
/// With [pressIn] the stamp lands on the card the way a real one does
/// (scaled down onto it, a spring, the success haptic), over the major
/// duration. Reduced motion shows the end state.
class ReviewSeal extends StatefulWidget {
  const ReviewSeal({
    super.key,
    required this.level,
    required this.month,
    this.size = 60,
    this.pressIn = false,
    this.year,
  });

  final SealLevel level;

  /// The month's name, in the stamp.
  final String month;
  final String? year;
  final double size;

  /// Play the stamping motion once when first shown.
  final bool pressIn;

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
    final colors = context.colors;
    // The stamp is always on paper, in the wine ink of the pair (no metal).
    final ink = colors.roseDeep;
    final fill = widget.level.index / 2;
    final stateLabel = switch (widget.level) {
      SealLevel.none => l10n.monthlySealStateNone,
      SealLevel.half => l10n.monthlySealStateHalf,
      SealLevel.full => l10n.monthlySealStateFull,
    };
    final type = context.type;
    Widget stamp = TweenAnimationBuilder<double>(
      tween: Tween<double>(end: fill),
      duration: motion.durationMajor,
      curve: motion.curveExpressive,
      builder: (context, value, _) => CustomPaint(
        size: Size.square(widget.size),
        painter: _SealPainter(fill: value, ink: ink, pressed: widget.level),
        child: SizedBox(
          width: widget.size,
          height: widget.size,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.month,
                  maxLines: 1,
                  textScaler: TextScaler.noScaling,
                  style: type.momentSmall.copyWith(
                    fontSize: widget.size * 0.2,
                    height: 1.05,
                    color: ink,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                if (widget.year != null)
                  Text(
                    widget.year!,
                    textScaler: TextScaler.noScaling,
                    style: type.caption.copyWith(
                      fontSize: widget.size * 0.14,
                      height: 1.1,
                      color: ink,
                    ),
                  ),
              ],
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
          child: Transform.rotate(angle: -0.1, child: stamp),
        ),
      ),
    );
  }
}

class _SealPainter extends CustomPainter {
  _SealPainter({required this.fill, required this.ink, required this.pressed});

  /// 0 empty, 0.5 half (left side), 1 full.
  final double fill;
  final Color ink;
  final SealLevel pressed;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 - 1.5;
    const teeth = 16;
    final scallop = Path();
    for (var i = 0; i < teeth * 2; i++) {
      final a = math.pi * i / teeth;
      final rr = i.isEven ? r : r - size.width * 0.045;
      final p = Offset(c.dx + rr * math.cos(a), c.dy + rr * math.sin(a));
      if (i == 0) {
        scallop.moveTo(p.dx, p.dy);
      } else {
        scallop.lineTo(p.dx, p.dy);
      }
    }
    scallop.close();

    // The ink wash: the left half when half sealed, all of it when sealed.
    if (fill > 0) {
      canvas
        ..save()
        ..clipRect(
          Rect.fromLTWH(0, 0, size.width * fill.clamp(0.0, 1.0), size.height),
        )
        ..drawPath(scallop, Paint()..color = ink.withValues(alpha: 0.2))
        ..restore();
    }
    // The ring: dotted until it is inked, then solid.
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeJoin = StrokeJoin.round
      ..color = ink.withValues(alpha: 0.35 + 0.65 * fill.clamp(0.0, 1.0));
    canvas.drawPath(scallop, ring);
    final inner = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = ink.withValues(alpha: 0.25 + 0.55 * fill.clamp(0.0, 1.0));
    canvas.drawCircle(c, r - size.width * 0.09, inner);
  }

  @override
  bool shouldRepaint(_SealPainter old) =>
      old.fill != fill || old.ink != ink || old.pressed != pressed;
}
