import 'package:flutter/widgets.dart';

import '../motion.dart';
import '../theme.dart';
import '../tokens.dart';

/// Where one step of a shared journey is, for the two people doing it.
enum RailState {
  /// Not started and not the next thing.
  upcoming,

  /// The next thing to do.
  current,

  /// Your part is done; your partner's is not.
  mine,

  /// Both of you are done.
  both;

  /// How much of the line that leaves this step is drawn: both done fills it,
  /// your part alone fills half.
  double get fill => switch (this) {
    both => 1,
    mine => 0.5,
    _ => 0,
  };

  /// How much of the stretch of line *under this step's own dot* is drawn.
  /// Your part alone already runs the line out of the dot to the edge of the
  /// row, one continuous run, and stops short of the next dot.
  double get lineBelow => switch (this) {
    both || mine => 1,
    _ => 0,
  };

  /// How much of the stretch *above the next step's dot* this step draws:
  /// only both done carries the line all the way to it.
  double get lineAbove => this == both ? 1 : 0;
}

/// One cell of a vertical progress rail: the line arriving from the step
/// above, the dot, and the line leaving for the step below. Put one beside
/// each row of a list (rows may differ in height; the cell stretches). The
/// rail reads as one continuous line that **accumulates** as the day goes:
/// calm and editorial, never a checklist.
///
/// A line never shows a tick. States are carried by fill: an upcoming dot is a
/// hollow ring, the current one a ring with a soft core, "mine" a half-warm
/// dot, "both" a full dot with a halo. Changes animate (a small settle, the
/// line extending), honouring reduced motion.
class ProgressRailCell extends StatelessWidget {
  const ProgressRailCell({
    super.key,
    required this.state,
    this.previous,
    this.isLast = false,
    this.hue = AtchaHue.daily,
    this.dotY = 22,
    this.width = 24,
    this.dotSize = 12,
  });

  /// This step's state.
  final RailState state;

  /// The previous step's state (null for the first: no line above it).
  final RailState? previous;

  /// The last step has no line below it.
  final bool isLast;

  final AtchaHue hue;

  /// Distance of the dot's centre from the top of the cell.
  final double dotY;
  final double width;
  final double dotSize;

  @override
  Widget build(BuildContext context) {
    final motion = AtchaMotion.of(context);
    final tone = context.colors.hue(hue);
    final track = context.colors.textTertiary.withValues(alpha: 0.32);
    return SizedBox(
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
                  ink: tone.ink,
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
    // Butt ends: the track of one cell meets the next one exactly, with no
    // doubled (brighter) joint where rows touch.
    final line = Paint()
      ..strokeWidth = 2.4
      ..style = PaintingStyle.stroke;
    // Line above: from the top edge to the dot.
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
    // Line below: from the dot to the bottom edge.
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
    // Halo grows with completion.
    if (stateValue > 2) {
      canvas.drawCircle(
        c,
        r + 4 * (stateValue - 2).clamp(0.0, 1.0),
        Paint()..color = ink.withValues(alpha: 0.2 * (stateValue - 2)),
      );
    }
    // Ring: always, fading in as the dot becomes the next thing.
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..color = Color.lerp(track, ink, stateValue.clamp(0.0, 1.0))!,
    );
    // Core: a soft point for the current step, most of the dot once your
    // part is done, the whole dot when both are.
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
