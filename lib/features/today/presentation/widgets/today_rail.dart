import 'package:flutter/material.dart';

import '../../../../design/design.dart';

/// One cell of the day's rail, in the Atölye canvas: the line arriving from
/// the step above, the node, the line leaving for the step below. Put one
/// beside each row (the cell stretches to the row's height), so the rail
/// reads as one thread that *accumulates* as the day goes: a hollow ring for
/// what waits, a ring with a soft core for what is next, a mostly filled node
/// once your part is done, a full node with a halo once you are both done.
/// Never a tick, never an arrow.
///
/// Changes animate (the node settles, the line runs on), honouring reduced
/// motion.
class TodayRailCell extends StatelessWidget {
  const TodayRailCell({
    super.key,
    required this.state,
    this.previous,
    this.isLast = false,
    this.dotY = 35,
    this.width = 22,
    this.dotSize = 11,
  });

  /// This step's state.
  final RailState state;

  /// The previous step's state in the same list (null for the first: no line
  /// above it).
  final RailState? previous;

  /// The last step has no line below it.
  final bool isLast;

  /// Distance of the node's centre from the top of the cell: the middle of the
  /// row's tile.
  final double dotY;
  final double width;
  final double dotSize;

  @override
  Widget build(BuildContext context) {
    final motion = AtchaMotion.of(context);
    final at = context.at;
    final ink = at.hue(AtHue.saffron).deep;
    final track = at.ivory.withValues(alpha: at.sun ? .22 : .2);
    return ExcludeSemantics(
      child: SizedBox(
        width: width,
        child: RepaintBoundary(
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(end: state.index.toDouble()),
            duration: motion.durationStandard,
            curve: motion.curveFunctional,
            builder: (context, stateValue, _) => TweenAnimationBuilder<double>(
              tween: Tween<double>(end: previous?.lineAbove ?? 0),
              duration: motion.durationStandard,
              curve: motion.curveFunctional,
              builder: (context, above, _) => TweenAnimationBuilder<double>(
                tween: Tween<double>(end: state.lineBelow),
                duration: motion.durationStandard,
                curve: motion.curveFunctional,
                builder: (context, below, _) => CustomPaint(
                  painter: _RailPainter(
                    stateValue: stateValue,
                    above: previous == null ? null : above,
                    below: isLast ? null : below,
                    ink: ink,
                    track: track,
                    dotY: dotY,
                    dotSize: dotSize,
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RailPainter extends CustomPainter {
  _RailPainter({
    required this.stateValue,
    required this.above,
    required this.below,
    required this.ink,
    required this.track,
    required this.dotY,
    required this.dotSize,
  });

  /// RailState index, animated (0 upcoming … 3 both).
  final double stateValue;
  final double? above;
  final double? below;
  final Color ink;
  final Color track;
  final double dotY;
  final double dotSize;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final r = dotSize / 2;
    // Butt ends: the track of one cell meets the next one exactly.
    final line = Paint()
      ..strokeWidth = 2.4
      ..style = PaintingStyle.stroke;
    if (above != null) {
      final to = dotY - r - 3;
      canvas.drawLine(Offset(cx, 0), Offset(cx, to), line..color = track);
      if (above! > 0) {
        canvas.drawLine(
          Offset(cx, 0),
          Offset(cx, to * above!),
          line..color = ink,
        );
      }
    }
    if (below != null) {
      final from = dotY + r + 3;
      canvas.drawLine(
        Offset(cx, from),
        Offset(cx, size.height),
        line..color = track,
      );
      if (below! > 0) {
        canvas.drawLine(
          Offset(cx, from),
          Offset(cx, from + (size.height - from) * below!),
          line..color = ink,
        );
      }
    }
    final c = Offset(cx, dotY);
    // The halo grows with completion.
    if (stateValue > 2) {
      canvas.drawCircle(
        c,
        r + 4 * (stateValue - 2).clamp(0.0, 1.0),
        Paint()..color = ink.withValues(alpha: 0.2 * (stateValue - 2)),
      );
    }
    // The ring, fading in as the node becomes the next thing.
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..color = Color.lerp(track, ink, stateValue.clamp(0.0, 1.0))!,
    );
    // The core: a soft point for the next step, most of the node once your
    // part is done, the whole node when both are.
    if (stateValue >= 1) {
      final core = stateValue < 2
          ? 0.38 + 0.26 * (stateValue - 1)
          : 0.64 + 0.36 * (stateValue - 2).clamp(0.0, 1.0);
      final alpha = stateValue < 2
          ? 0.55 + 0.4 * (stateValue - 1)
          : 0.95 + 0.05 * (stateValue - 2).clamp(0.0, 1.0);
      canvas.drawCircle(
        c,
        r * core,
        Paint()..color = ink.withValues(alpha: alpha),
      );
    }
  }

  @override
  bool shouldRepaint(_RailPainter old) =>
      old.stateValue != stateValue ||
      old.above != above ||
      old.below != below ||
      old.ink != ink ||
      old.track != track ||
      old.dotY != dotY ||
      old.dotSize != dotSize;
}
