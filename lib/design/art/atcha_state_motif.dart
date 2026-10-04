import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../components/surfaces.dart';
import '../motion.dart';
import '../theme.dart';

/// The utility states that get a drawn Atcha motif instead of a generic
/// icon or spinner. Every one is built from the brand's two circles (you
/// and your partner), so a loading line, an offline strip and a finished
/// round all speak the same visual language.
enum AtchaStateKind {
  /// Two of you circling each other: something is on its way.
  loading,

  /// The two circles held apart, a dotted line waiting between them.
  offline,

  /// Your partner's circle left open where it would meet yours.
  error,

  /// The circles met; the shared lens is filled and ticked.
  success,

  /// A round closed: one line draws itself around both circles.
  completion,

  /// Your circle, and a dashed place kept for your partner.
  noPartner,

  /// A pair at the start of a dotted path that has not been walked yet.
  noInsights,

  /// A ribbon bookmark with the two circles showing through it.
  saved,

  /// The pair under rising arcs: a day worth marking.
  milestone,

  /// A ring that fills as a date nears while the two circles close in
  /// (drive it with [AtchaStateMotif.progress]).
  countdown,

  /// Two faint dashed circles: nothing is here.
  missing;

  /// Width over height of the motif's canvas.
  double get aspect => switch (this) {
    loading => 1.4,
    offline => 2.1,
    error => 1.95,
    saved => 0.78,
    countdown => 1,
    _ => 1.72,
  };
}

/// A drawn utility-state motif (see [AtchaStateKind]). Decorative: the
/// words beside it carry the meaning, so it is excluded from semantics.
///
/// Made for state scale (about 40 px tall and up: an empty, error or
/// sparse state, a countdown beside its numeral). Below that, two thin
/// circles stop reading as the two of you (they turn into rings or
/// spectacles), so functional slots keep their Phosphor icon; the
/// loader is the one small motif, and it reads because it moves.
///
/// [loading] loops; [success], [completion], [saved], [milestone] and
/// [countdown] draw themselves in once when [animate] is on. Under reduced
/// motion every motif shows its resting end state.
class AtchaStateMotif extends StatefulWidget {
  const AtchaStateMotif(
    this.kind, {
    super.key,
    this.size = 64,
    this.progress = 1,
    this.animate = true,
    this.color,
    this.ink,
  });

  final AtchaStateKind kind;

  /// Height; the width follows [AtchaStateKind.aspect].
  final double size;

  /// How near the date is, 0 (far) to 1 (the day). Countdown only.
  final double progress;
  final bool animate;

  /// Overrides the accent (the partner's circle).
  final Color? color;

  /// One ink for the whole motif (your circle and the lit parts), for a
  /// motif on a filled control; the theme's inks when null.
  final Color? ink;

  @override
  State<AtchaStateMotif> createState() => _AtchaStateMotifState();
}

/// The loop phase where the loader's circles overlap by about a third (its
/// still frame under reduced motion).
const double _loadingRest = 0.38;

class _AtchaStateMotifState extends State<AtchaStateMotif>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this);
  bool? _reduced;

  bool get _loops => widget.kind == AtchaStateKind.loading;

  bool get _drawsIn => switch (widget.kind) {
    AtchaStateKind.success ||
    AtchaStateKind.completion ||
    AtchaStateKind.saved ||
    AtchaStateKind.milestone ||
    AtchaStateKind.countdown => true,
    _ => false,
  };

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = context.motion.reduced;
    if (_reduced == reduced) return;
    _reduced = reduced;
    _start();
  }

  @override
  void didUpdateWidget(AtchaStateMotif old) {
    super.didUpdateWidget(old);
    if (old.kind != widget.kind || old.animate != widget.animate) _start();
  }

  void _start() {
    _c.stop();
    if (_reduced! || !widget.animate || !(_loops || _drawsIn)) {
      _c.value = _loops ? _loadingRest : 1;
      return;
    }
    if (_loops) {
      _c
        ..duration = const Duration(milliseconds: 1600)
        ..repeat();
    } else {
      _c
        ..duration = const Duration(milliseconds: 820)
        ..forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final onPaper = context.onPaper;
    final accent = widget.color ?? (onPaper ? colors.roseDeep : colors.rose);
    final ink = widget.ink;
    final gold =
        ink ??
        (onPaper
            ? Color.lerp(colors.champagneFill, colors.onPaper, 0.4)!
            : colors.champagne);
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size(widget.size * widget.kind.aspect, widget.size),
          painter: AtchaStatePainter(
            kind: widget.kind,
            t: _c,
            progress: widget.progress.clamp(0, 1).toDouble(),
            you: ink ?? (onPaper ? colors.onPaper : colors.textPrimary),
            partner: accent,
            gold: gold,
            danger: onPaper ? colors.roseDeep : colors.error,
            onAccent: onPaper ? colors.paper : colors.onRose,
          ),
        ),
      ),
    );
  }
}

/// The busy state of a button or an inline load: two small circles orbit
/// each other and briefly meet. A resting, overlapped pair under reduced
/// motion. Decorative (the control around it says what is happening).
class AtchaPairLoader extends StatelessWidget {
  const AtchaPairLoader({super.key, this.size = 18, this.color});

  /// Height (and roughly the width) of the loader.
  final double size;

  /// Ink of both circles (the button's foreground); the theme's ink and
  /// rose when null.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color;
    return SizedBox(
      width: size * AtchaStateKind.loading.aspect,
      height: size,
      child: AtchaStateMotif(
        AtchaStateKind.loading,
        size: size,
        ink: c,
        color: c?.withValues(alpha: 0.55),
      ),
    );
  }
}

/// Paints an [AtchaStateKind]. [t] runs 0 → 1 (looping for loading).
class AtchaStatePainter extends CustomPainter {
  AtchaStatePainter({
    required this.kind,
    required this.t,
    required this.progress,
    required this.you,
    required this.partner,
    required this.gold,
    required this.danger,
    required this.onAccent,
  }) : super(repaint: t);

  final AtchaStateKind kind;
  final Animation<double> t;
  final double progress;
  final Color you;
  final Color partner;
  final Color gold;
  final Color danger;
  final Color onAccent;

  double _sw(Size s) => math.max(1.4, s.height * 0.034);

  Paint _stroke(Color c, double w) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..isAntiAlias = true
    ..color = c;

  Paint _fill(Color c) => Paint()
    ..style = PaintingStyle.fill
    ..isAntiAlias = true
    ..color = c;

  /// A pair of circles of radius [r] centred on [c], their centres
  /// [distance] apart.
  (Offset, Offset) _pair(Offset c, double distance) =>
      (c - Offset(distance / 2, 0), c + Offset(distance / 2, 0));

  Path _circle(Offset c, double r) =>
      Path()..addOval(Rect.fromCircle(center: c, radius: r));

  Path _lens(Offset a, Offset b, double r) =>
      Path.combine(PathOperation.intersect, _circle(a, r), _circle(b, r));

  void _dashed(Canvas canvas, Path path, Paint paint, {int dashes = 14}) {
    for (final m in path.computeMetrics()) {
      final step = m.length / dashes;
      for (var i = 0; i < dashes; i++) {
        canvas.drawPath(m.extractPath(i * step, i * step + step * 0.55), paint);
      }
    }
  }

  void _partial(Canvas canvas, Path path, Paint paint, double f) {
    if (f <= 0) return;
    for (final m in path.computeMetrics()) {
      canvas.drawPath(m.extractPath(0, m.length * f.clamp(0, 1)), paint);
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final v = t.value;
    switch (kind) {
      case AtchaStateKind.loading:
        _loading(canvas, size, v);
      case AtchaStateKind.offline:
        _offline(canvas, size);
      case AtchaStateKind.error:
        _error(canvas, size);
      case AtchaStateKind.success:
        _success(canvas, size, v);
      case AtchaStateKind.completion:
        _completion(canvas, size, v);
      case AtchaStateKind.noPartner:
        _noPartner(canvas, size);
      case AtchaStateKind.noInsights:
        _noInsights(canvas, size);
      case AtchaStateKind.saved:
        _saved(canvas, size, v);
      case AtchaStateKind.milestone:
        _milestone(canvas, size, v);
      case AtchaStateKind.countdown:
        _countdown(canvas, size, v);
      case AtchaStateKind.missing:
        _missing(canvas, size);
    }
  }

  void _loading(Canvas canvas, Size s, double v) {
    final c = s.center(Offset.zero);
    final h = s.height;
    final r = h * 0.3;
    final theta = v * 2 * math.pi;
    // The two drift apart and back together, never fully merging (every
    // frame still shows two of you); a slight lift and scale swap who is
    // in front on each pass.
    final k = (1 + math.cos(theta)) / 2;
    final distance = 2 * r * (0.62 + 0.6 * k);
    final depth = math.sin(theta);
    final off = Offset(distance / 2, depth * h * 0.04);
    final a = c - off;
    final b = c + off;
    final ra = r * (1 + 0.07 * depth);
    final rb = r * (1 - 0.07 * depth);
    final lens = Path.combine(
      PathOperation.intersect,
      _circle(a, ra),
      _circle(b, rb),
    );
    void drawYou() =>
        canvas.drawCircle(a, ra, _fill(you.withValues(alpha: 0.92)));
    void drawPartner() => canvas.drawCircle(b, rb, _fill(partner));
    if (depth > 0) {
      drawPartner();
      drawYou();
    } else {
      drawYou();
      drawPartner();
    }
    // Where the two meet, a little light.
    canvas.drawPath(lens, _fill(gold.withValues(alpha: 0.9)));
  }

  void _offline(Canvas canvas, Size s) {
    final sw = _sw(s);
    final r = s.height * 0.38;
    final gap = s.width - 4 * r - 2 * sw;
    final (a, b) = _pair(s.center(Offset.zero), 2 * r + gap);
    canvas.drawCircle(a, r, _stroke(you.withValues(alpha: 0.62), sw));
    canvas.drawCircle(b, r, _stroke(partner.withValues(alpha: 0.62), sw));
    final y = s.height / 2;
    final x0 = a.dx + r;
    for (var i = 1; i <= 3; i++) {
      canvas.drawCircle(
        Offset(x0 + gap * i / 4, y),
        math.max(1.2, sw * 1.1),
        _fill(you.withValues(alpha: i == 2 ? 0.7 : 0.4)),
      );
    }
  }

  void _error(Canvas canvas, Size s) {
    final sw = _sw(s) * 1.1;
    final r = s.height / 2 - sw;
    final (a, b) = _pair(s.center(Offset.zero), 2 * r * 0.98 + r * 0.28);
    canvas.drawCircle(a, r, _stroke(you.withValues(alpha: 0.85), sw));
    // The partner's circle stays open toward yours.
    const gapAngle = 1.35;
    canvas.drawArc(
      Rect.fromCircle(center: b, radius: r),
      math.pi + gapAngle / 2,
      2 * math.pi - gapAngle,
      false,
      _stroke(danger, sw),
    );
    // The dropped thread between them.
    canvas.drawCircle(
      Offset((a.dx + b.dx) / 2 + r * 0.05, s.height / 2 + r * 0.06),
      sw * 0.95,
      _fill(danger.withValues(alpha: 0.75)),
    );
  }

  void _success(Canvas canvas, Size s, double v) {
    final sw = _sw(s);
    final r = s.height / 2 - sw;
    final (a, b) = _pair(s.center(Offset.zero), 2 * r * 0.52);
    final lens = _lens(a, b, r);
    canvas.drawPath(
      lens,
      _fill(partner.withValues(alpha: Curves.easeOut.transform(v))),
    );
    canvas.drawCircle(a, r, _stroke(you.withValues(alpha: 0.85), sw));
    canvas.drawCircle(b, r, _stroke(partner, sw));
    final bounds = lens.getBounds();
    final w = bounds.width * 0.5;
    final c = bounds.center;
    final tick = Path()
      ..moveTo(c.dx - w * 0.5, c.dy + w * 0.02)
      ..lineTo(c.dx - w * 0.1, c.dy + w * 0.42)
      ..lineTo(c.dx + w * 0.55, c.dy - w * 0.4);
    _partial(
      canvas,
      tick,
      _stroke(onAccent, sw * 1.25)..strokeJoin = StrokeJoin.round,
      AtchaMotion.emphasizedDecelerate.transform(((v - 0.3) / 0.7).clamp(0, 1)),
    );
  }

  void _completion(Canvas canvas, Size s, double v) {
    final sw = _sw(s);
    final pad = sw * 3.2;
    final r = s.height / 2 - pad - sw;
    final c = s.center(Offset.zero);
    final (a, b) = _pair(c, 2 * r * 0.55);
    canvas.drawPath(_lens(a, b, r), _fill(gold.withValues(alpha: 0.85)));
    canvas.drawCircle(a, r, _stroke(you.withValues(alpha: 0.85), sw));
    canvas.drawCircle(b, r, _stroke(partner, sw));
    // One line around both, from the top centre, closing on itself.
    final rad = s.height / 2 - sw;
    final left = a.dx - r - pad + rad;
    final right = b.dx + r + pad - rad;
    final hull = Path()
      ..moveTo(c.dx, sw)
      ..lineTo(right, sw)
      ..arcTo(
        Rect.fromCircle(center: Offset(right, c.dy), radius: rad),
        -math.pi / 2,
        math.pi,
        false,
      )
      ..lineTo(left, s.height - sw)
      ..arcTo(
        Rect.fromCircle(center: Offset(left, c.dy), radius: rad),
        math.pi / 2,
        math.pi,
        false,
      )
      ..close();
    _partial(
      canvas,
      hull,
      _stroke(gold, sw),
      AtchaMotion.emphasized.transform(v),
    );
  }

  void _noPartner(Canvas canvas, Size s) {
    final sw = _sw(s);
    final r = s.height / 2 - sw;
    final (a, b) = _pair(s.center(Offset.zero), 2 * r * 0.7);
    canvas.drawCircle(a, r, _fill(you.withValues(alpha: 0.08)));
    canvas.drawCircle(a, r, _stroke(you.withValues(alpha: 0.88), sw));
    _dashed(
      canvas,
      _circle(b, r),
      _stroke(partner.withValues(alpha: 0.7), sw),
      dashes: 16,
    );
  }

  void _noInsights(Canvas canvas, Size s) {
    final sw = _sw(s);
    final h = s.height;
    final r = h * 0.2;
    final base = Offset(r * 1.9 + sw, h * 0.66);
    final (a, b) = _pair(base, 2 * r * 0.66);
    canvas.drawPath(_lens(a, b, r), _fill(gold.withValues(alpha: 0.5)));
    canvas.drawCircle(a, r, _stroke(you.withValues(alpha: 0.85), sw));
    canvas.drawCircle(b, r, _stroke(partner, sw));
    // The path ahead: dots that rise and fade toward an open circle.
    final end = Offset(s.width - r * 0.7 - sw, h * 0.26);
    final start = Offset(b.dx + r + sw * 3, base.dy - r * 0.2);
    const dots = 5;
    for (var i = 0; i < dots; i++) {
      final f = (i + 0.5) / dots;
      final p = Offset.lerp(start, end, f)!;
      final lift = math.sin(f * math.pi) * h * 0.08;
      canvas.drawCircle(
        p - Offset(0, lift),
        sw * 0.8,
        _fill(gold.withValues(alpha: 0.75 - f * 0.4)),
      );
    }
    _dashed(
      canvas,
      _circle(end, r * 0.62),
      _stroke(gold.withValues(alpha: 0.55), sw * 0.9),
      dashes: 9,
    );
  }

  void _saved(Canvas canvas, Size s, double v) {
    final e = AtchaMotion.emphasizedDecelerate.transform(v);
    final h = s.height;
    final w = s.width;
    final sw = _sw(s);
    canvas.save();
    canvas.translate(0, (1 - e) * h * 0.12);
    // A ribbon bookmark, its foot notched; the two circles show through it.
    final left = w * 0.12;
    final right = w * 0.88;
    final top = h * 0.04;
    final foot = h * 0.96;
    final corner = (right - left) * 0.22;
    final ribbon = Path()
      ..moveTo(left, top + corner)
      ..quadraticBezierTo(left, top, left + corner, top)
      ..lineTo(right - corner, top)
      ..quadraticBezierTo(right, top, right, top + corner)
      ..lineTo(right, foot)
      ..lineTo(w / 2, foot - (right - left) * 0.38)
      ..lineTo(left, foot)
      ..close();
    final r = (right - left) * 0.24;
    final (a, b) = _pair(Offset(w / 2, h * 0.36), 2 * r * 0.62);
    final holes = Path.combine(
      PathOperation.union,
      _circle(a, r),
      _circle(b, r),
    );
    canvas.drawPath(
      Path.combine(PathOperation.difference, ribbon, holes),
      Paint()
        ..isAntiAlias = true
        ..shader = ui.Gradient.linear(Offset.zero, Offset(0, h), [
          Color.lerp(partner, gold, 0.3)!.withValues(alpha: e),
          partner.withValues(alpha: e),
        ]),
    );
    canvas.drawPath(_lens(a, b, r), _fill(gold.withValues(alpha: e)));
    canvas.drawPath(
      ribbon,
      _stroke(you.withValues(alpha: 0.18 * e), sw * 0.7)
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.restore();
  }

  void _milestone(Canvas canvas, Size s, double v) {
    final sw = _sw(s);
    final h = s.height;
    final r = h * 0.26;
    final c = Offset(s.width / 2, h - r - sw);
    final (a, b) = _pair(c, 2 * r * 0.66);
    canvas.drawPath(_lens(a, b, r), _fill(gold.withValues(alpha: 0.8)));
    canvas.drawCircle(a, r, _stroke(you.withValues(alpha: 0.85), sw));
    canvas.drawCircle(b, r, _stroke(partner, sw));
    // Three arcs rise over the pair, one after another.
    final top = c - Offset(0, r * 0.35);
    for (var i = 0; i < 3; i++) {
      final f = ((v - i * 0.18) / 0.64).clamp(0.0, 1.0);
      if (f <= 0) continue;
      final rr = r * (1.45 + i * 0.42);
      final sweep = math.pi * 0.62 * AtchaMotion.emphasized.transform(f);
      canvas.drawArc(
        Rect.fromCircle(center: top, radius: rr),
        -math.pi / 2 - sweep / 2,
        sweep,
        false,
        _stroke(gold.withValues(alpha: 0.9 - i * 0.24), sw),
      );
    }
  }

  void _countdown(Canvas canvas, Size s, double v) {
    final sw = _sw(s) * 1.2;
    final c = s.center(Offset.zero);
    final ring = s.shortestSide / 2 - sw;
    canvas.drawCircle(c, ring, _stroke(you.withValues(alpha: 0.16), sw));
    final p = progress * AtchaMotion.emphasized.transform(v);
    if (p > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: ring),
        -math.pi / 2,
        2 * math.pi * p,
        false,
        _stroke(gold, sw),
      );
    }
    // The two close in as the day nears, and meet on it.
    final r = ring * 0.3;
    final far = ring * 1.08;
    final near = 2 * r * 0.62;
    final (a, b) = _pair(c, ui.lerpDouble(far, near, p)!);
    if (p > 0.7) {
      canvas.drawPath(
        _lens(a, b, r),
        _fill(gold.withValues(alpha: ((p - 0.7) / 0.3).clamp(0, 1) * 0.85)),
      );
    }
    canvas.drawCircle(a, r, _stroke(you.withValues(alpha: 0.85), sw * 0.8));
    canvas.drawCircle(b, r, _stroke(partner, sw * 0.8));
  }

  void _missing(Canvas canvas, Size s) {
    final sw = _sw(s);
    final r = s.height / 2 - sw;
    final (a, b) = _pair(s.center(Offset.zero), 2 * r * 0.82);
    _dashed(canvas, _circle(a, r), _stroke(you.withValues(alpha: 0.42), sw));
    _dashed(canvas, _circle(b, r), _stroke(partner.withValues(alpha: 0.5), sw));
  }

  @override
  bool shouldRepaint(AtchaStatePainter old) =>
      old.kind != kind ||
      old.t != t ||
      old.progress != progress ||
      old.you != you ||
      old.partner != partner ||
      old.gold != gold ||
      old.danger != danger ||
      old.onAccent != onAccent;
}

/// Size of a motif on an empty or error state, by context: small enough to
/// stay below the words.
abstract final class AtchaStateMotifSize {
  static const double state = 56;
  static const double hero = 88;
}
