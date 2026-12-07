import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../art/atcha_grain.dart';
import 'at_tokens.dart';

/// The pair's own place: a wall, a floor, grain and one cut-out scene that
/// stands in it (`.stage`). The [arch] kind has a round top. The scene is any
/// widget (an `Image.asset` of `assets/atcha/cast/love_*.webp`).
class AtStage extends StatelessWidget {
  const AtStage({
    super.key,
    required this.scene,
    this.wall,
    this.floor,
    this.arch = false,
    this.radius = 22,
    this.width,
    this.height,
    this.sceneHeightFactor = .88,
    this.sceneBottomFactor = .06,
    this.softFloor = false,
  });

  final Widget scene;

  /// The wall colour (the board's `--wall`); the felt when null.
  final Color? wall;

  /// The floor's colour: the bottom 34 %.
  final Color? floor;
  final bool arch;
  final double radius;
  final double? width;
  final double? height;

  /// How tall the scene stands, as a share of the stage, and how far above the
  /// bottom edge.
  final double sceneHeightFactor;
  final double sceneBottomFactor;

  /// No floor band: a soft oval of shade under the scene's feet instead, in
  /// [floor]'s colour (a stage that should read as one wall, not two).
  final bool softFloor;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final r = arch
        ? BorderRadius.vertical(
            top: const Radius.circular(999),
            bottom: Radius.circular(radius),
          )
        : BorderRadius.circular(radius);
    return SizedBox(
      width: width,
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(color: wall ?? at.felt, borderRadius: r),
        child: ClipRRect(
          borderRadius: r,
          child: LayoutBuilder(
            builder: (context, c) {
              final h = c.maxHeight.isFinite ? c.maxHeight : (height ?? 200);
              return Stack(
                fit: StackFit.expand,
                children: [
                  if (softFloor)
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _SoftFloor(
                          color: floor ?? const Color(0x2E000000),
                          feet: sceneBottomFactor,
                        ),
                      ),
                    )
                  else
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: h * .34,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: floor ?? const Color(0x2E000000),
                          border: const Border(
                            top: BorderSide(color: Color(0x14FFEFE4)),
                          ),
                        ),
                      ),
                    ),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: r,
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.center,
                          colors: [Color(0x40000000), Color(0x00000000)],
                        ),
                      ),
                    ),
                  ),
                  const Positioned.fill(child: AtchaGrain(opacity: 0.05)),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: h * sceneBottomFactor,
                    height: h * sceneHeightFactor,
                    child: Center(child: scene),
                  ),
                  Positioned.fill(
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: r,
                          border: Border.all(
                            color: const Color(0x1AFFEFE4),
                            width: 1.4,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// A soft oval of shade where the scene stands: a blurred ellipse (convex,
/// so a plain blur and never a drawShadow), darker in the middle.
class _SoftFloor extends CustomPainter {
  const _SoftFloor({required this.color, required this.feet});

  final Color color;

  /// The scene's feet above the bottom edge, as a share of the height.
  final double feet;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = Offset(size.width / 2, size.height * (1 - feet) - 2);
    final wide = Rect.fromCenter(
      center: centre,
      width: size.width * .86,
      height: size.height * .2,
    );
    final core = Rect.fromCenter(
      center: centre,
      width: size.width * .5,
      height: size.height * .07,
    );
    canvas
      ..drawOval(
        wide,
        Paint()
          ..color = color
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, size.height * .05),
      )
      ..drawOval(
        core,
        Paint()
          ..color = color
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, size.height * .02),
      );
  }

  @override
  bool shouldRepaint(_SoftFloor old) => old.color != color || old.feet != feet;
}

/// Hilo and Selo's heads over the top edge of a card, looking at it
/// (`peek()` of the board). Put it in [AtPaper.over] (it positions itself over
/// the whole card): [top] and [left] are in card coordinates.
class AtPeek extends StatelessWidget {
  const AtPeek({
    super.key,
    this.who = AtPeekWho.both,
    this.size = 98,
    this.tilt = 5,
    this.top = -62,
    this.left = 40,
    this.alt = false,
  });

  final AtPeekWho who;
  final double size;

  /// Degrees each head leans toward the other.
  final double tilt;
  final double top;
  final double left;

  /// The second outfit (`bust_*_b`).
  final bool alt;

  static ImageProvider _image(String who, bool alt) =>
      AssetImage('assets/atcha/cast/bust_$who${alt ? '_b' : ''}.webp');

  Widget _head(String who, double w, double angle) => Transform.rotate(
    angle: angle * math.pi / 180,
    alignment: Alignment.bottomCenter,
    child: Image(image: _image(who, alt), width: w, excludeFromSemantics: true),
  );

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[
      if (who != AtPeekWho.selo)
        Positioned(left: left, top: top, child: _head('hilo', size, -tilt)),
      if (who != AtPeekWho.hilo)
        Positioned(
          left: who == AtPeekWho.selo ? left : left + size - 20,
          top: top - 8,
          child: _head('selo', size * 1.1, tilt),
        ),
    ];
    return Positioned.fill(
      child: IgnorePointer(
        child: Stack(clipBehavior: Clip.none, children: children),
      ),
    );
  }
}

enum AtPeekWho { both, hilo, selo }

/// A small object stuck on a card's corner with a soft shadow (`.sticker`).
class AtSticker extends StatelessWidget {
  const AtSticker({super.key, required this.child, this.tilt = 0});

  final Widget child;

  /// Degrees.
  final double tilt;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Transform.rotate(angle: tilt * math.pi / 180, child: child),
    );
  }
}

/// A figure that stands on the nav shelf (`.onbar`): its feet are on the
/// shelf's top edge, so the nav bar is its floor. Put it in a [Stack] that
/// fills the page (the body runs under the nav, so the bottom inset *is* the
/// shelf's height). [child] is usually an `Image.asset` of a standing scene.
class AtOnBar extends StatelessWidget {
  const AtOnBar({super.key, required this.child, this.right = 22, this.left});

  final Widget child;
  final double? right;
  final double? left;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: left,
      right: left == null ? right : null,
      bottom: MediaQuery.paddingOf(context).bottom,
      child: IgnorePointer(child: child),
    );
  }
}
