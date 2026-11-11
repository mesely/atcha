import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../design/design.dart';

/// Two dice thrown across the table: they rise, spin, hit the felt, bounce
/// twice and settle on the faces the server already drew ([d1], [d2]); the
/// result is never decided here. Both phones play the same throw for the same
/// roll ([rollKey]); under reduced motion the dice simply show the result.
class BoardDiceThrow extends StatefulWidget {
  const BoardDiceThrow({
    super.key,
    required this.rollKey,
    required this.d1,
    required this.d2,
    this.size = 64,
    this.onSettled,
    this.onImpact,
  });

  /// The roll this throw shows (`roll.n`); a new key throws again.
  final int rollKey;
  final int d1;
  final int d2;
  final double size;
  final VoidCallback? onSettled;

  /// Each time a die hits the felt (for a haptic).
  final VoidCallback? onImpact;

  static const duration = Duration(milliseconds: 1600);

  @override
  State<BoardDiceThrow> createState() => _BoardDiceThrowState();
}

class _BoardDiceThrowState extends State<BoardDiceThrow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: BoardDiceThrow.duration,
  );
  int _impacts = 0;

  @override
  void initState() {
    super.initState();
    _c.addListener(_watchImpacts);
    _throw();
  }

  @override
  void didUpdateWidget(BoardDiceThrow old) {
    super.didUpdateWidget(old);
    if (old.rollKey != widget.rollKey) _throw();
  }

  void _throw() {
    _impacts = 0;
    if (WidgetsBinding
        .instance
        .platformDispatcher
        .accessibilityFeatures
        .disableAnimations) {
      _c.value = 1;
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => widget.onSettled?.call(),
      );
      return;
    }
    _c.forward(from: 0).whenComplete(() {
      if (mounted) widget.onSettled?.call();
    });
  }

  // The felt is hit at the end of the fall and of each bounce.
  static const _hits = [0.568, 0.748, 0.874];

  void _watchImpacts() {
    if (_impacts < _hits.length && _c.value >= _hits[_impacts]) {
      _impacts++;
      widget.onImpact?.call();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (context, _) {
      final t = _c.value;
      return SizedBox(
        width: widget.size * 3.2,
        height: widget.size * 2.4,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            _die(t, widget.d1, seed: 1, dx: -0.55),
            _die(t, widget.d2, seed: 2, dx: 0.55),
          ],
        ),
      );
    },
  );

  Widget _die(double raw, int face, {required int seed, required double dx}) {
    final s = widget.size;
    // anticipation: a short crouch on the felt before the throw
    const crouch = 0.1;
    final t = raw < crouch ? 0.0 : (raw - crouch) / (1 - crouch);
    final squat = raw < crouch ? math.sin(raw / crouch * math.pi) * 0.12 : 0.0;
    final h = _height(t, seed);
    // squash on each impact, stretch while rising fast (follow-through)
    final impact = _impact(t, seed);
    final sy = 1 - squat - impact + (h > 0.05 && t < 0.3 ? 0.06 : 0);
    final sx = 1 + squat * 0.6 + impact * 0.8;
    // spin: fast while airborne, slowing to zero on the last bounce
    final spinLeft = (1 - Curves.easeOutCubic.transform(t)).clamp(0.0, 1.0);
    final rx = spinLeft * (seed == 1 ? 9.5 : -8.0) * math.pi;
    final ry = spinLeft * (seed == 1 ? 6.0 : 7.5) * math.pi;
    final rz = spinLeft * (seed == 1 ? 2.2 : -2.6);
    // the face shown tumbles until the dice are almost still
    final shown = t > 0.8 ? face : 1 + ((t * 37 + seed * 3).floor() % 6);
    final x =
        (s * 3.2 - s) / 2 +
        dx * s * 1.05 +
        (1 - t) * (seed == 1 ? -s * 0.8 : s * 0.8);
    final groundY = s * 1.25;
    final y = groundY - h * s * 1.6;
    final shadowScale = 1 - (h * 0.55).clamp(0.0, 0.55);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: x + s * 0.08,
          top: groundY + s * 0.82,
          child: Opacity(
            opacity: 0.35 * shadowScale,
            child: Container(
              width: s * 0.84 * shadowScale,
              height: s * 0.2 * shadowScale,
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(s),
              ),
            ),
          ),
        ),
        Positioned(
          left: x,
          top: y,
          child: Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.0016)
              ..rotateX(rx)
              ..rotateY(ry)
              ..rotateZ(rz),
            child: Transform(
              alignment: Alignment.bottomCenter,
              transform: Matrix4.diagonal3Values(sx, sy, 1),
              child: BoardDie(face: shown, size: s),
            ),
          ),
        ),
      ],
    );
  }

  /// How hard the die is squashed now (0 in the air): a short pulse at each
  /// impact, weaker each bounce.
  static double _impact(double t, int seed) {
    final lag = seed == 2 ? 0.03 : 0.0;
    final u = (t - lag).clamp(0.0, 1.0);
    var k = 0.0;
    for (final (hit, depth) in const [(0.52, 0.2), (0.72, 0.1), (0.86, 0.05)]) {
      final d = (u - hit).abs();
      if (d < 0.035) k = math.max(k, depth * (1 - d / 0.035));
    }
    return k;
  }

  /// Height above the felt (0..1): a launch, the fall, two damped bounces.
  static double _height(double t, int seed) {
    final lag = seed == 2 ? 0.03 : 0.0;
    final u = (t - lag).clamp(0.0, 1.0);
    if (u < 0.52) {
      // up and down in one arc
      final p = u / 0.52;
      return 4 * p * (1 - p) * 1.0;
    }
    if (u < 0.72) {
      final p = (u - 0.52) / 0.2;
      return 4 * p * (1 - p) * 0.28;
    }
    if (u < 0.86) {
      final p = (u - 0.72) / 0.14;
      return 4 * p * (1 - p) * 0.08;
    }
    return 0;
  }
}

/// One die: ivory with a soft bevel and wine pips.
class BoardDie extends StatelessWidget {
  const BoardDie({super.key, required this.face, this.size = 56});

  final int face;
  final double size;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return Semantics(
      label: '$face',
      child: CustomPaint(
        size: Size.square(size),
        painter: _DiePainter(
          face: face,
          body: at.paper,
          edge: at.paper2,
          pip: at.hue(AtHue.nar).deep,
        ),
      ),
    );
  }
}

class _DiePainter extends CustomPainter {
  _DiePainter({
    required this.face,
    required this.body,
    required this.edge,
    required this.pip,
  });

  final int face;
  final Color body;
  final Color edge;
  final Color pip;

  static const _layout = {
    1: [(0.5, 0.5)],
    2: [(0.27, 0.27), (0.73, 0.73)],
    3: [(0.27, 0.27), (0.5, 0.5), (0.73, 0.73)],
    4: [(0.27, 0.27), (0.73, 0.27), (0.27, 0.73), (0.73, 0.73)],
    5: [(0.27, 0.27), (0.73, 0.27), (0.5, 0.5), (0.27, 0.73), (0.73, 0.73)],
    6: [
      (0.27, 0.25),
      (0.73, 0.25),
      (0.27, 0.5),
      (0.73, 0.5),
      (0.27, 0.75),
      (0.73, 0.75),
    ],
  };

  @override
  void paint(Canvas canvas, Size size) {
    final r = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(size.width * 0.2),
    );
    canvas.drawRRect(
      r.shift(Offset(0, size.width * 0.05)),
      Paint()..color = edge,
    );
    canvas.drawRRect(
      r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.4, -0.5),
          radius: 1.1,
          colors: [Color.lerp(body, Colors.white, 0.5)!, body, edge],
          stops: const [0, 0.6, 1],
        ).createShader(Offset.zero & size),
    );
    final p = Paint()..color = pip;
    for (final (x, y) in _layout[face.clamp(1, 6)]!) {
      canvas.drawCircle(
        Offset(x * size.width, y * size.height),
        size.width * 0.085,
        p,
      );
    }
  }

  @override
  bool shouldRepaint(_DiePainter old) =>
      old.face != face || old.body != body || old.pip != pip;
}
