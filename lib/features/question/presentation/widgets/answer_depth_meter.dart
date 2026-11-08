import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../design/design.dart';
import '../../domain/answer_depth.dart';

/// The bar under the writing paper that fills as you write, with three
/// stars on it: one star for a short sentence, two for a few, three for a
/// paragraph. A meter and nothing else: it never blocks, scores or tells your
/// partner anything, and a single word is a fine answer.
class AnswerDepthMeter extends StatefulWidget {
  const AnswerDepthMeter({super.key, required this.controller});

  final TextEditingController controller;

  @override
  State<AnswerDepthMeter> createState() => _AnswerDepthMeterState();
}

class _AnswerDepthMeterState extends State<AnswerDepthMeter> {
  int _stars = 0;

  @override
  void initState() {
    super.initState();
    _stars = AnswerDepth.stars(widget.controller.text);
  }

  void _levelled(int stars) {
    if (stars > _stars) unawaited(AtchaHaptics.selection());
    _stars = stars;
  }

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final l10n = context.l10n;
    final reduced = context.motion.reduced;
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final text = widget.controller.text;
        final stars = AnswerDepth.stars(text);
        _levelled(stars);
        final fill = AnswerDepth.fill(text);
        final label = stars == 0
            ? l10n.answerDepthIdle
            : l10n.answerDepthStars(stars);
        return Semantics(
          container: true,
          label: l10n.answerDepthSemantics,
          value: stars == 0
              ? l10n.answerDepthIdle
              : l10n.answerDepthStars(stars),
          child: ExcludeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 30,
                  child: LayoutBuilder(
                    builder: (context, c) {
                      return TweenAnimationBuilder<double>(
                        tween: Tween(end: fill),
                        duration: reduced
                            ? Duration.zero
                            : context.motion.durationSmall,
                        curve: AtchaMotion.emphasized,
                        builder: (context, value, _) => CustomPaint(
                          size: Size(c.maxWidth, 30),
                          painter: _MeterPainter(
                            fill: value,
                            stars: stars,
                            track: at.ivory.withValues(alpha: .12),
                            bar: at.hue(AtHue.saffron).ink,
                            idle: at.ivory3,
                            on: at.hue(AtHue.saffron).ink,
                            ground: at.wine1,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 6),
                AnimatedSwitcher(
                  duration: reduced ? Duration.zero : context.motion.fast,
                  child: Text(
                    label,
                    key: ValueKey(stars),
                    style: AtType.cap.copyWith(
                      color: stars == 0 ? at.ivory3 : at.ivory,
                      fontWeight: stars == 0
                          ? FontWeight.w500
                          : FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MeterPainter extends CustomPainter {
  const _MeterPainter({
    required this.fill,
    required this.stars,
    required this.track,
    required this.bar,
    required this.idle,
    required this.on,
    required this.ground,
  });

  final double fill;
  final int stars;
  final Color track;
  final Color bar;
  final Color idle;
  final Color on;
  final Color ground;

  @override
  void paint(Canvas canvas, Size size) {
    const barHeight = 8.0;
    const star = 24.0;
    final y = size.height / 2;
    const left = star / 2;
    final right = size.width - star / 2;
    final rect = Rect.fromLTRB(
      left,
      y - barHeight / 2,
      right,
      y + barHeight / 2,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(barHeight / 2)),
      Paint()..color = track,
    );
    final filled = Rect.fromLTRB(
      left,
      rect.top,
      left + rect.width * fill,
      rect.bottom,
    );
    if (filled.width > 0) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(filled, const Radius.circular(barHeight / 2)),
        Paint()..color = bar,
      );
    }
    // The three stars sit at the end of each third of the bar.
    for (var i = 0; i < 3; i++) {
      final cx = left + rect.width * (i + 1) / 3;
      final lit = i < stars;
      _star(
        canvas,
        Offset(cx, y),
        lit ? star / 2 + 1 : star / 2 - 1,
        lit ? on : idle,
        filled: lit,
        ground: ground,
      );
    }
  }

  void _star(
    Canvas canvas,
    Offset c,
    double r,
    Color color, {
    required bool filled,
    required Color ground,
  }) {
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final radius = i.isEven ? r : r * .46;
      final a = -math.pi / 2 + i * math.pi / 5;
      final p = Offset(
        c.dx + radius * math.cos(a),
        c.dy + radius * math.sin(a),
      );
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    path.close();
    // A ring of the ground round the star keeps it clear of the bar.
    canvas.drawPath(
      path,
      Paint()
        ..color = ground
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = filled ? color : ground
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = filled ? 1.2 : 1.6
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_MeterPainter old) =>
      old.fill != fill ||
      old.stars != stars ||
      old.track != track ||
      old.bar != bar;
}
