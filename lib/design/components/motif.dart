import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme.dart';
import 'surfaces.dart';

/// The brand motif: two overlapping circles, the two of you, with the
/// overlap (the lens) softly lit. A decorative device for empty states,
/// section breaks and the connect moment; excluded from semantics.
///
/// [together] 0 sets the circles just touching, 1 overlapping by a third
/// (the default resting state).
class AtchaMotif extends StatelessWidget {
  const AtchaMotif({
    super.key,
    this.size = 72,
    this.together = 1,
    this.youColor,
    this.partnerColor,
    this.strokeWidth,
  });

  /// Height; the width is about 1.7×.
  final double size;
  final double together;
  final Color? youColor;
  final Color? partnerColor;
  final double? strokeWidth;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final onPaper = context.onPaper;
    final overlap = 0.34 * together.clamp(0, 1);
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size(size * (2 - overlap), size),
        painter: _MotifPainter(
          you: youColor ?? (onPaper ? colors.onPaper : colors.textPrimary),
          partner: partnerColor ?? (onPaper ? colors.roseDeep : colors.rose),
          overlap: overlap,
          stroke: strokeWidth ?? math.max(1.5, size * 0.028),
        ),
      ),
    );
  }
}

class _MotifPainter extends CustomPainter {
  const _MotifPainter({
    required this.you,
    required this.partner,
    required this.overlap,
    required this.stroke,
  });

  final Color you;
  final Color partner;
  final double overlap;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final d = size.height;
    final r = (d - stroke) / 2;
    final a = Offset(d / 2, d / 2);
    final b = Offset(size.width - d / 2, d / 2);
    final left = Path()..addOval(Rect.fromCircle(center: a, radius: r));
    final right = Path()..addOval(Rect.fromCircle(center: b, radius: r));
    final lens = Path.combine(PathOperation.intersect, left, right);

    canvas.drawPath(
      lens,
      Paint()
        ..shader = LinearGradient(
          colors: [
            you.withValues(alpha: 0.22),
            partner.withValues(alpha: 0.32),
          ],
        ).createShader(lens.getBounds()),
    );
    canvas.drawPath(
      left,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = you.withValues(alpha: 0.85),
    );
    canvas.drawPath(
      right,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = partner,
    );
  }

  @override
  bool shouldRepaint(_MotifPainter old) =>
      old.you != you ||
      old.partner != partner ||
      old.overlap != overlap ||
      old.stroke != stroke;
}
