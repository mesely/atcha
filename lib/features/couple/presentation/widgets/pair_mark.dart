import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../../core/text/tr_case.dart';
import '../../../../design/design.dart';

/// The brand mark at display size: you (filled, left) and your partner
/// (outlined, right), the same language as [CoupleMark].
///
/// [together] runs the two circles from apart (0) to overlapping (1), so the
/// welcome screen and the "Bağlandınız" moment can form the mark.
/// [lens] fills the shared overlap with the accent: the one burgundy
/// element of the connected moment.
class PairMark extends StatelessWidget {
  const PairMark({
    super.key,
    this.size = AtchaSpace.x4l,
    this.yourName,
    this.partnerName,
    this.together = 1,
    this.lens = 0,
    this.semanticLabel,
    this.reserveTravel = true,
  });

  /// Diameter of each circle.
  final double size;

  /// Names whose initials are set in the circles; null leaves them plain.
  final String? yourName;
  final String? partnerName;

  /// 0 = apart, 1 = overlapping like [CoupleMark].
  final double together;

  /// Opacity of the accent overlap, 0…1.
  final double lens;

  /// Null hides the mark from screen readers (decorative).
  final String? semanticLabel;

  /// Keep room for the circles' travel, so an animated mark never changes
  /// size. A static mark (always together) turns this off to sit flush with
  /// the text edge.
  final bool reserveTravel;

  /// Overlap at rest, as a share of [size] (matches [CoupleMark]).
  static const double restOverlap = 0.32;

  /// Gap between the circles before they meet, as a share of [size].
  static const double startGap = 0.5;

  /// Hairline of the partner's circle, as in [CoupleMark]'s outline.
  static const double strokeWidth = 1.5;

  /// The background ring that parts the filled circle from the outline.
  static const double ringWidth = 2;

  /// Initials as a share of the circle's diameter.
  static const double initialScale = 0.46;

  /// Width of the mark: constant while it forms, so nothing around it moves.
  static double widthFor(double size, {bool reserveTravel = true}) =>
      size * (reserveTravel ? 2 + startGap : 2 - restOverlap);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    TextStyle initialStyle(Color color) => type.quote.copyWith(
      fontSize: size * initialScale,
      height: 1,
      letterSpacing: 0,
      color: color,
    );
    final mark = CustomPaint(
      size: Size(widthFor(size, reserveTravel: reserveTravel), size),
      painter: _PairPainter(
        together: together.clamp(0, 1),
        lens: lens.clamp(0, 1),
        yourInitial: _initial(yourName),
        partnerInitial: _initial(partnerName),
        yourFill: colors.surfaceInverse,
        partnerStroke: colors.borderStrong,
        ring: colors.backgroundPrimary,
        accent: colors.accentPrimary,
        yourInitialStyle: initialStyle(colors.textOnInverse),
        partnerInitialStyle: initialStyle(colors.textPrimary),
        textDirection: Directionality.of(context),
      ),
    );
    if (semanticLabel == null) return ExcludeSemantics(child: mark);
    return Semantics(label: semanticLabel, image: true, child: mark);
  }

  static String? _initial(String? name) {
    if (name == null) return null;
    final trimmed = name.trim();
    if (trimmed.isEmpty) return null;
    return trUpper(String.fromCharCode(trimmed.runes.first));
  }
}

class _PairPainter extends CustomPainter {
  _PairPainter({
    required this.together,
    required this.lens,
    required this.yourInitial,
    required this.partnerInitial,
    required this.yourFill,
    required this.partnerStroke,
    required this.ring,
    required this.accent,
    required this.yourInitialStyle,
    required this.partnerInitialStyle,
    required this.textDirection,
  });

  final double together;
  final double lens;
  final String? yourInitial;
  final String? partnerInitial;
  final Color yourFill;
  final Color partnerStroke;
  final Color ring;
  final Color accent;
  final TextStyle yourInitialStyle;
  final TextStyle partnerInitialStyle;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final d = size.height;
    final r = d / 2;
    final overlap =
        ui.lerpDouble(-PairMark.startGap, PairMark.restOverlap, together)! * d;
    final distance = d - overlap;
    final mid = size.width / 2;
    final you = Offset(mid - distance / 2, r);
    final partner = Offset(mid + distance / 2, r);

    canvas.drawCircle(
      partner,
      r - PairMark.strokeWidth / 2,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = PairMark.strokeWidth
        ..color = partnerStroke,
    );
    // A ring in the background colour separates the filled circle from the
    // outline where they cross, as in CoupleMark.
    canvas.drawCircle(you, r + PairMark.ringWidth, Paint()..color = ring);
    canvas.drawCircle(you, r, Paint()..color = yourFill);

    if (lens > 0 && overlap > 0) {
      final lensPath = Path.combine(
        PathOperation.intersect,
        Path()..addOval(Rect.fromCircle(center: you, radius: r)),
        Path()..addOval(Rect.fromCircle(center: partner, radius: r)),
      );
      canvas.drawPath(
        lensPath,
        Paint()..color = accent.withValues(alpha: lens),
      );
    }

    _initial(canvas, yourInitial, you, yourInitialStyle);
    _initial(canvas, partnerInitial, partner, partnerInitialStyle);
  }

  void _initial(Canvas canvas, String? text, Offset center, TextStyle style) {
    if (text == null) return;
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: textDirection,
      textScaler: TextScaler.noScaling,
    )..layout();
    painter.paint(
      canvas,
      center - Offset(painter.width / 2, painter.height / 2),
    );
    painter.dispose();
  }

  @override
  bool shouldRepaint(_PairPainter old) =>
      old.together != together ||
      old.lens != lens ||
      old.yourInitial != yourInitial ||
      old.partnerInitial != partnerInitial ||
      old.yourFill != yourFill ||
      old.accent != accent ||
      old.ring != ring;
}
