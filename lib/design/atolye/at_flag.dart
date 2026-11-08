import 'package:flutter/material.dart';

/// A flag cut from solid cloth and planted on a pole: the red flag and the
/// green flag of the game, filled all the way through (no outline, no dot).
/// A swallow-tailed cloth with two soft waves, a darker fold under it, a lit
/// top edge, a wooden pole with a brass knob, and a hard paper shadow.
class AtFlag extends StatelessWidget {
  const AtFlag({
    super.key,
    required this.green,
    this.grey = false,
    this.height = 96,
    this.planted = true,
  });

  final bool green;

  /// Hangi Bayrak?'s middle flag (1.2 Neşter II): "it depends, we should
  /// talk". Wins over [green].
  final bool grey;

  /// The flag's height; its width follows (0.88 of it).
  final double height;

  /// A little mound of felt at the foot of the pole.
  final bool planted;

  /// The cloth: a true red and a true green, deep enough to read on paper
  /// and on the wine felt alike.
  static const Color redCloth = Color(0xFFD63A55);
  static const Color redFold = Color(0xFFAA2440);
  static const Color greenCloth = Color(0xFF3FA66A);
  static const Color greenFold = Color(0xFF2C8052);
  static const Color greyCloth = Color(0xFF9D958F);
  static const Color greyFold = Color(0xFF746C67);

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size(height * .88, height),
        painter: _FlagPainter(
          cloth: grey ? greyCloth : (green ? greenCloth : redCloth),
          fold: grey ? greyFold : (green ? greenFold : redFold),
          planted: planted,
        ),
      ),
    );
  }
}

class _FlagPainter extends CustomPainter {
  const _FlagPainter({
    required this.cloth,
    required this.fold,
    required this.planted,
  });

  final Color cloth;
  final Color fold;
  final bool planted;

  // Everything is drawn in a 88 x 100 box and scaled.
  static const _w = 88.0;
  static const _h = 100.0;

  Path _cloth() => Path()
    ..moveTo(16, 8)
    ..cubicTo(30, 0, 42, 20, 56, 11)
    ..cubicTo(66, 5, 76, 8, 86, 14)
    ..lineTo(74, 34)
    ..lineTo(86, 56)
    ..cubicTo(76, 50, 66, 48, 56, 54)
    ..cubicTo(42, 63, 30, 43, 16, 52)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / _w, size.height / _h);

    // the mound the pole stands in
    if (planted) {
      canvas.drawOval(
        const Rect.fromLTWH(1, 91, 30, 8),
        Paint()..color = const Color(0x59000000),
      );
      canvas.drawOval(
        const Rect.fromLTWH(3, 89, 26, 8),
        Paint()..color = const Color(0xFF5B3A2A),
      );
    }

    // hard paper shadows, a little down and right
    final shadow = Paint()..color = const Color(0x4D14020A);
    canvas.save();
    canvas.translate(2.2, 3);
    canvas.drawPath(_cloth(), shadow);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(11, 8, 5, 86),
        const Radius.circular(2.5),
      ),
      shadow,
    );
    canvas.restore();

    // the pole
    final pole = RRect.fromRectAndRadius(
      const Rect.fromLTWH(11, 6, 5, 88),
      const Radius.circular(2.5),
    );
    canvas.drawRRect(
      pole,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFE7C9A0), Color(0xFFB98A5C)],
        ).createShader(const Rect.fromLTWH(11, 0, 5, 1)),
    );
    canvas.drawCircle(
      const Offset(13.5, 5.5),
      4.2,
      Paint()..color = const Color(0xFFF4B94B),
    );
    canvas.drawCircle(
      const Offset(12.4, 4.4),
      1.4,
      Paint()..color = const Color(0x80FFFFFF),
    );

    // the cloth, solid
    final path = _cloth();
    canvas.drawPath(path, Paint()..color = cloth);
    // the fold: the lower half of the cloth is in its own shade
    canvas.save();
    canvas.clipPath(path);
    final shade = Path()
      ..moveTo(16, 32)
      ..cubicTo(30, 24, 42, 44, 56, 35)
      ..cubicTo(66, 29, 76, 31, 92, 40)
      ..lineTo(92, 64)
      ..lineTo(10, 64)
      ..close();
    canvas.drawPath(shade, Paint()..color = fold);
    canvas.restore();
    // the lit edge along the top of the cloth
    canvas.drawPath(
      Path()
        ..moveTo(16, 8)
        ..cubicTo(30, 0, 42, 20, 56, 11)
        ..cubicTo(66, 5, 76, 8, 86, 14),
      Paint()
        ..color = const Color(0x66FFFFFF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_FlagPainter old) =>
      old.cloth != cloth || old.fold != fold || old.planted != planted;
}
