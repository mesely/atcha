import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../motion.dart';
import 'at_controls.dart';
import 'at_object.dart';
import 'at_stage.dart';
import 'at_surface.dart';
import 'at_tokens.dart';
import 'at_type.dart';

/// A small party for the two of you: paper confetti, a card that pops up, the
/// streak counted up to its number, and, when there is one, the star you just
/// earned. It closes by itself (or on a tap), never blocks anything, and under
/// reduced motion it is the card alone.
///
/// Returns when it has closed.
Future<void> showAtCelebration(
  BuildContext context, {
  required String line,
  required String continueLabel,
  required String semanticsLabel,
  int? count,
  String? countLabel,
  String? bonusTitle,
  String? bonusLine,
  AtHue hue = AtHue.saffron,
}) {
  final motion = AtchaMotion.of(context);
  unawaited(AtchaHaptics.success());
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: continueLabel,
    barrierColor: const Color(0x99120408),
    transitionDuration: motion.reduced
        ? Duration.zero
        : const Duration(milliseconds: 180),
    transitionBuilder: (context, animation, _, child) =>
        FadeTransition(opacity: animation, child: child),
    pageBuilder: (context, _, _) => _CelebrationView(
      line: line,
      continueLabel: continueLabel,
      semanticsLabel: semanticsLabel,
      count: count,
      countLabel: countLabel,
      bonusTitle: bonusTitle,
      bonusLine: bonusLine,
      hue: hue,
    ),
  );
}

class _CelebrationView extends StatefulWidget {
  const _CelebrationView({
    required this.line,
    required this.continueLabel,
    required this.semanticsLabel,
    required this.hue,
    this.count,
    this.countLabel,
    this.bonusTitle,
    this.bonusLine,
  });

  final String line;
  final String continueLabel;
  final String semanticsLabel;
  final int? count;
  final String? countLabel;
  final String? bonusTitle;
  final String? bonusLine;
  final AtHue hue;

  @override
  State<_CelebrationView> createState() => _CelebrationViewState();
}

class _CelebrationViewState extends State<_CelebrationView>
    with SingleTickerProviderStateMixin {
  static const _total = Duration(milliseconds: 3600);

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _total,
  );
  late final List<_Particle> _particles = _Particle.burst(
    seed: widget.count ?? 7,
    count: 54,
  );
  Timer? _close;
  bool _reduced = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = AtchaMotion.of(context).reduced;
    if (reduced == _reduced && _controller.isAnimating) return;
    _reduced = reduced;
    if (reduced) {
      _controller.value = 1;
    } else if (!_controller.isAnimating && _controller.value == 0) {
      unawaited(_controller.forward());
    }
    _close?.cancel();
    _close = Timer(
      reduced ? const Duration(seconds: 4) : const Duration(milliseconds: 4200),
      _dismiss,
    );
  }

  void _dismiss() {
    if (mounted) Navigator.of(context).maybePop();
  }

  @override
  void dispose() {
    _close?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final tone = at.hue(widget.hue);
    final count = widget.count;
    final reduced = _reduced;
    final pop = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0, .22, curve: Curves.elasticOut),
    );
    final numeral = CurvedAnimation(
      parent: _controller,
      curve: const Interval(.12, .42, curve: Curves.easeOutCubic),
    );
    // A dialog route brings no Material of its own: without one the text
    // would be drawn with the framework's debug underline.
    return Material(
      type: MaterialType.transparency,
      child: Semantics(
        liveRegion: true,
        label: widget.semanticsLabel,
        container: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _dismiss,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (!reduced)
                IgnorePointer(
                  child: ExcludeSemantics(
                    child: AnimatedBuilder(
                      animation: _controller,
                      builder: (context, _) => CustomPaint(
                        painter: _ConfettiPainter(
                          t: _controller.value * _total.inMilliseconds / 1000,
                          particles: _particles,
                          palette: [
                            for (final h in const [
                              AtHue.saffron,
                              AtHue.rose,
                              AtHue.cini,
                              AtHue.nar,
                              AtHue.sage,
                              AtHue.coral,
                            ])
                              at.hue(h).ink,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              SafeArea(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 340),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: AnimatedBuilder(
                        animation: _controller,
                        builder: (context, child) => Transform.scale(
                          scale: reduced ? 1 : .55 + .45 * pop.value,
                          child: Opacity(
                            opacity: reduced ? 1 : pop.value.clamp(0, 1),
                            child: child,
                          ),
                        ),
                        child: AtPaper(
                          padding: const EdgeInsets.fromLTRB(24, 34, 24, 22),
                          tapes: [
                            AtTapeSpec.centre(widget.hue, tilt: -3, width: 92),
                          ],
                          over: [
                            Positioned(
                              right: -10,
                              top: -34,
                              child: AtSticker(
                                tilt: 9,
                                child: AtObject(
                                  count == null ? 'balloons' : 'star',
                                  widget.hue,
                                  size: 78,
                                ),
                              ),
                            ),
                          ],
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (count != null) ...[
                                AnimatedBuilder(
                                  animation: _controller,
                                  builder: (context, _) {
                                    final shown = reduced
                                        ? count
                                        : (count * numeral.value).round();
                                    return FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        '$shown',
                                        textAlign: TextAlign.center,
                                        style: AtType.numXl.copyWith(
                                          color: tone.deep,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                if (widget.countLabel != null)
                                  Text(
                                    widget.countLabel!,
                                    textAlign: TextAlign.center,
                                    style: AtType.lead.copyWith(
                                      color: at.ink,
                                      fontSize: 22,
                                      height: 28 / 22,
                                    ),
                                  ),
                                const SizedBox(height: 10),
                              ],
                              Text(
                                widget.line,
                                textAlign: TextAlign.center,
                                style: count == null
                                    ? AtType.h3.copyWith(color: at.ink)
                                    : AtType.small.copyWith(color: at.ink2),
                              ),
                              if (widget.bonusTitle != null) ...[
                                const SizedBox(height: 16),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: at.ink.withValues(alpha: .06),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        widget.bonusTitle!,
                                        textAlign: TextAlign.center,
                                        style: AtType.rowTitle.copyWith(
                                          color: at.ink,
                                        ),
                                      ),
                                      if (widget.bonusLine != null) ...[
                                        const SizedBox(height: 2),
                                        Text(
                                          widget.bonusLine!,
                                          textAlign: TextAlign.center,
                                          style: AtType.cap.copyWith(
                                            color: at.ink2,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                              const SizedBox(height: 20),
                              AtButton(
                                label: widget.continueLabel,
                                onPressed: _dismiss,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One piece of confetti: where it starts, how it is thrown, what it is.
class _Particle {
  const _Particle({
    required this.angle,
    required this.speed,
    required this.delay,
    required this.spin,
    required this.phase,
    required this.kind,
    required this.color,
    required this.size,
  });

  /// A burst up and out of the card's middle, the same for the same [seed].
  static List<_Particle> burst({required int seed, required int count}) {
    final rng = math.Random(seed * 7919 + 13);
    return [
      for (var i = 0; i < count; i++)
        _Particle(
          angle: -math.pi * (.08 + .84 * rng.nextDouble()),
          speed: 260 + 420 * rng.nextDouble(),
          delay: .55 * rng.nextDouble(),
          spin: (rng.nextDouble() - .5) * 14,
          phase: rng.nextDouble() * math.pi * 2,
          kind: rng.nextInt(4),
          color: rng.nextInt(6),
          size: 7 + 7 * rng.nextDouble(),
        ),
    ];
  }

  final double angle;
  final double speed;
  final double delay;
  final double spin;
  final double phase;
  final int kind;
  final int color;
  final double size;
}

class _ConfettiPainter extends CustomPainter {
  const _ConfettiPainter({
    required this.t,
    required this.particles,
    required this.palette,
  });

  /// Seconds since the start.
  final double t;
  final List<_Particle> particles;
  final List<Color> palette;

  static const _gravity = 900.0;
  static const _life = 2.5;

  @override
  void paint(Canvas canvas, Size size) {
    final origin = Offset(size.width / 2, size.height * .46);
    for (final p in particles) {
      final s = t - p.delay;
      if (s < 0 || s > _life) continue;
      final pos = Offset(
        origin.dx + math.cos(p.angle) * p.speed * s * (1 - .25 * s / _life),
        origin.dy + math.sin(p.angle) * p.speed * s + .5 * _gravity * s * s,
      );
      if (pos.dy > size.height + 30) continue;
      final fade = s > _life * .72
          ? 1 - (s - _life * .72) / (_life * .28)
          : 1.0;
      final paint = Paint()
        ..color = palette[p.color % palette.length].withValues(
          alpha: fade.clamp(0, 1),
        );
      canvas
        ..save()
        ..translate(pos.dx, pos.dy)
        ..rotate(p.phase + p.spin * s);
      // A piece turns over as it falls: its width breathes.
      final flip = math.cos(p.phase + s * 7).abs() * .8 + .2;
      switch (p.kind) {
        case 0:
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(
                center: Offset.zero,
                width: p.size * flip,
                height: p.size * 1.5,
              ),
              const Radius.circular(2),
            ),
            paint,
          );
        case 1:
          canvas.drawCircle(Offset.zero, p.size * .4 * flip + .8, paint);
        case 2:
          canvas.drawPath(_heart(p.size * 1.1 * flip.clamp(.5, 1)), paint);
        default:
          canvas.drawPath(_star(p.size * .75), paint);
      }
      canvas.restore();
    }
  }

  static Path _heart(double s) => Path()
    ..moveTo(0, s * .38)
    ..cubicTo(-s * .75, -s * .05, -s * .42, -s * .62, 0, -s * .2)
    ..cubicTo(s * .42, -s * .62, s * .75, -s * .05, 0, s * .38)
    ..close();

  static Path _star(double r) {
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final radius = i.isEven ? r : r * .48;
      final a = -math.pi / 2 + i * math.pi / 5;
      final p = Offset(math.cos(a), math.sin(a)) * radius;
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    return path..close();
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.t != t;
}
