import 'dart:collection';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../art/pigments.dart';
import '../textures.dart';
import '../theme.dart';
import '../tokens.dart';

/// The mood of an [AtchaBackdrop].
enum AtchaBackdropVariant {
  /// Everyday screens: a soft rose glow in the upper corner, depth below.
  calm,

  /// Hero moments (Today, a game intro, the reveal): a spotlight behind the
  /// paper card at [AtchaBackdrop.focus].
  stage,

  /// Premium and celebration: a champagne light from above.
  premium,
}

/// The wine world: a deep vertical gradient, soft radial glows and a 2–4 %
/// film grain. Never a flat fill.
///
/// Every route already paints a [AtchaBackdrop.calm] beneath its page (see
/// `AtchaPageTransitionsBuilder`); place another one inside a screen only to
/// change the mood (a stage, premium) or tint it with a family world.
class AtchaBackdrop extends StatelessWidget {
  const AtchaBackdrop({
    super.key,
    this.child,
    this.variant = AtchaBackdropVariant.calm,
    this.tint,
    this.focus,
    this.grain = true,
  });

  /// A spotlight stage. [focus] is where the hero sits.
  const AtchaBackdrop.stage({
    super.key,
    this.child,
    this.tint,
    this.focus,
    this.grain = true,
  }) : variant = AtchaBackdropVariant.stage;

  /// Champagne light for premium and celebration.
  const AtchaBackdrop.premium({
    super.key,
    this.child,
    this.tint,
    this.focus,
    this.grain = true,
  }) : variant = AtchaBackdropVariant.premium;

  final Widget? child;
  final AtchaBackdropVariant variant;

  /// Replaces the main glow's color, e.g. a family world's
  /// `AtchaFamilyWorld.ink`. Applied at the variant's own strength.
  final Color? tint;

  /// Centre of the main glow, in alignment coordinates. Defaults: calm
  /// upper right, stage a third down the centre, premium top centre.
  final Alignment? focus;

  /// The film grain. Off only for tiny surfaces where it would alias.
  final bool grain;

  @override
  Widget build(BuildContext context) {
    if (grain) AtchaTextures.ensureLoaded();
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final paint = RepaintBoundary(
      child: ValueListenableBuilder<ui.Image?>(
        valueListenable: AtchaTextures.grain,
        builder: (context, image, _) => CustomPaint(
          painter: _BakedBackdropPainter(
            _BackdropPainter(
              tones: context.colors.tones,
              variant: variant,
              tint: tint,
              focus: focus,
              grain: grain ? image : null,
            ),
            dpr,
          ),
          size: Size.infinite,
        ),
      ),
    );
    if (child == null) return paint;
    return Stack(
      fit: StackFit.passthrough,
      children: [
        Positioned.fill(child: paint),
        child!,
      ],
    );
  }
}

/// The backdrop as one picture, painted once per size and look and then
/// only drawn: the glows, the window light's blurred panes and the grain
/// cost a few milliseconds of raster time each, which a phone cannot spare
/// on every frame of a scroll or a page slide.
class _BakedBackdropPainter extends CustomPainter {
  _BakedBackdropPainter(this.source, this.dpr);

  final _BackdropPainter source;
  final double dpr;

  /// Most looks kept at once (calm, stage and premium, in two themes).
  static const int _kept = 6;

  /// Above this many device pixels the picture is painted live instead
  /// (a window on a desktop, not a phone).
  static const double _maxPixels = 14e6;

  static final LinkedHashMap<_BackdropLook, ui.Image> _cache = LinkedHashMap();

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final w = (size.width * dpr).ceil();
    final h = (size.height * dpr).ceil();
    if (w * h > _maxPixels) return source.paint(canvas, size);
    final look = _BackdropLook(source, w, h);
    var image = _cache.remove(look);
    if (image == null) {
      try {
        final recorder = ui.PictureRecorder();
        final bake = Canvas(recorder)..scale(w / size.width, h / size.height);
        source.paint(bake, size);
        final picture = recorder.endRecording();
        image = picture.toImageSync(w, h);
        picture.dispose();
      } on Object {
        return source.paint(canvas, size);
      }
      while (_cache.length >= _kept) {
        _cache.remove(_cache.keys.first)?.dispose();
      }
    }
    _cache[look] = image;
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()),
      Offset.zero & size,
      Paint()..filterQuality = FilterQuality.low,
    );
  }

  @override
  bool shouldRepaint(_BakedBackdropPainter old) =>
      old.dpr != dpr || source.shouldRepaint(old.source);
}

/// What a baked backdrop looks like: everything its painter reads.
class _BackdropLook {
  const _BackdropLook(this.painter, this.width, this.height);

  final _BackdropPainter painter;
  final int width;
  final int height;

  @override
  bool operator ==(Object other) =>
      other is _BackdropLook &&
      other.width == width &&
      other.height == height &&
      other.painter.tones == painter.tones &&
      other.painter.variant == painter.variant &&
      other.painter.tint == painter.tint &&
      other.painter.focus == painter.focus &&
      other.painter.grain == painter.grain;

  @override
  int get hashCode => Object.hash(
    width,
    height,
    painter.tones,
    painter.variant,
    painter.tint,
    painter.focus,
    painter.grain,
  );
}

class _BackdropPainter extends CustomPainter {
  _BackdropPainter({
    required this.tones,
    required this.variant,
    required this.tint,
    required this.focus,
    required this.grain,
  });

  final AtchaTones tones;
  final AtchaBackdropVariant variant;
  final Color? tint;
  final Alignment? focus;
  final ui.Image? grain;

  /// Opacity of the grain layer: the texture's specks average ≈ 8 %, so
  /// this lands the visible grain around 3 %.
  static const double _grainOpacity = 0.42;

  void _glow(
    Canvas canvas,
    Rect bounds,
    Offset center,
    double radius,
    List<Color> colors, [
    List<double>? stops,
  ]) {
    final paint = Paint()
      ..shader = ui.Gradient.radial(center, radius, colors, stops);
    canvas.drawRect(bounds, paint);
  }

  Offset _at(Alignment a, Size size) => a.alongSize(size);

  /// A family tint as light: as is on a deep world; lifted toward the
  /// light on a light world, where a deep ink would read as a stain.
  Color? _tinted(Color? tint) => tint == null
      ? null
      : tones.isLight
      ? Color.lerp(tint, tones.worldTop, 0.55)
      : tint;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final bounds = Offset.zero & size;
    final w = size.width;
    final h = size.height;
    final reach = math.max(w, math.min(h, w * 1.6));

    // Base: lit from above, deepening toward the bottom.
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(0, h),
          [tones.worldTop, tones.worldMid, tones.worldBottom],
          const [0, 0.45, 1],
        ),
    );

    switch (variant) {
      case AtchaBackdropVariant.calm:
        final main = _tinted(tint) ?? tones.glowMain;
        final c = _at(focus ?? const Alignment(0.9, -1.02), size);
        _glow(
          canvas,
          bounds,
          c,
          reach * 0.95,
          [
            main.withValues(alpha: 0.62),
            main.withValues(alpha: 0.18),
            main.withValues(alpha: 0),
          ],
          const [0, 0.45, 1],
        );
        // A warm ember low on the opposite side: depth, and the second
        // light of the room (rose in red, apricot in yellow).
        _glow(
          canvas,
          bounds,
          Offset(-w * 0.1, h * 0.72),
          reach * 0.8,
          [
            tones.glowSecond.withValues(alpha: tones.isLight ? 0.34 : 0.4),
            tones.glowSecond.withValues(alpha: 0.12),
            tones.glowSecond.withValues(alpha: 0),
          ],
          const [0, 0.5, 1],
        );
        _glow(canvas, bounds, Offset(-w * 0.05, h * 0.78), reach * 0.45, [
          tones.rose300.withValues(alpha: tint == null ? 0.07 : 0.04),
          tones.rose300.withValues(alpha: 0),
        ]);
        // A warm bloom inside the main glow.
        _glow(canvas, bounds, c, reach * 0.42, [
          tones.rose300.withValues(alpha: tint == null ? 0.1 : 0.05),
          tones.rose300.withValues(alpha: 0),
        ]);
      case AtchaBackdropVariant.stage:
        // Corners fall to the deep world in red, to warm gold in yellow.
        final vignette = tones.isLight ? tones.glowMain : tones.w950;
        final main = _tinted(tint) ?? tones.glowMain;
        final c = _at(focus ?? const Alignment(0, -0.28), size);
        _glow(
          canvas,
          bounds,
          c,
          reach * 1.1,
          [
            main.withValues(alpha: 0.85),
            tones.glowSecond.withValues(alpha: 0.36),
            tones.glowSecond.withValues(alpha: 0),
          ],
          const [0, 0.45, 1],
        );
        _glow(canvas, bounds, c, reach * 0.6, [
          (_tinted(tint) ?? tones.rose300).withValues(alpha: 0.16),
          (_tinted(tint) ?? tones.rose300).withValues(alpha: 0),
        ]);
        // Vignette: the corners fall away so the stage reads as lit.
        _glow(
          canvas,
          bounds,
          Offset(w / 2, h * 0.42),
          reach * 1.25,
          [
            vignette.withValues(alpha: 0),
            vignette.withValues(alpha: 0),
            vignette.withValues(alpha: tones.isLight ? 0.28 : 0.55),
          ],
          const [0, 0.55, 1],
        );
      case AtchaBackdropVariant.premium:
        final c = _at(focus ?? const Alignment(0, -1.05), size);
        _glow(
          canvas,
          bounds,
          c,
          reach * 1.0,
          [
            (tint ?? tones.champagne).withValues(alpha: 0.26),
            (tint ?? tones.champagne).withValues(alpha: 0.07),
            (tint ?? tones.champagne).withValues(alpha: 0),
          ],
          const [0, 0.4, 1],
        );
        _glow(canvas, bounds, Offset(w * 0.5, h * 0.3), reach * 0.9, [
          tones.glowMain.withValues(alpha: 0.45),
          tones.glowMain.withValues(alpha: 0),
        ]);
        _glow(canvas, bounds, Offset(w * 0.5, h * 1.05), reach * 0.8, [
          tones.glowSecond.withValues(alpha: 0.5),
          tones.glowSecond.withValues(alpha: 0),
        ]);
    }

    _windowLight(canvas, size);

    final image = grain;
    if (image != null) {
      // Two texels per logical pixel: ≈ 1.5 device pixels on a 3× phone.
      final texel = AtchaTextures.grainTile / image.width;
      final matrix = Matrix4.diagonal3Values(texel, texel, 1).storage;
      canvas.drawRect(
        bounds,
        Paint()
          ..shader = ImageShader(
            image,
            TileMode.repeated,
            TileMode.repeated,
            matrix,
            filterQuality: FilterQuality.none,
          )
          ..color = const Color(0xFF000000).withValues(
            alpha: tones.isLight ? _grainOpacity * 0.5 : _grainOpacity,
          ),
      );
    }
  }

  /// One light source for the whole app: a window at the upper left. Its
  /// light falls as a soft slanted shaft (warm, a little lead white); the
  /// far lower corner is its shadow, which leans cool (ultramarine), as in a
  /// painted room, never grey.
  void _windowLight(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final dark = !tones.isLight;
    // The window itself, thrown on the wall: four panes of light with the
    // shadows of the mullions between them, slanted as a low sun slants
    // them, brightest near the window and gone by the middle of the wall.
    final to = Matrix4.translationValues(-w * 0.1, -h * 0.05, 0)
      ..scaleByDouble(w * 0.95, h * 0.5, 1, 1)
      ..multiply(Matrix4.identity()..setEntry(0, 1, 0.62));
    const gap = 0.045;
    final panes = Path();
    for (var row = 0; row < 2; row++) {
      for (var col = 0; col < 2; col++) {
        panes.addRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(
              col * (0.5 + gap / 2),
              row * (0.5 + gap / 2),
              0.5 - gap / 2,
              0.5 - gap / 2,
            ),
            const Radius.circular(0.012),
          ),
        );
      }
    }
    canvas.drawPath(
      panes.transform(to.storage),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(w * 0.05, 0),
          Offset(w * 0.75, h * 0.5),
          [
            AtchaPigments.leadWhite.withValues(alpha: dark ? 0.085 : 0.26),
            AtchaPigments.leadWhite.withValues(alpha: 0),
          ],
        )
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, w * 0.03),
    );
    _glow(canvas, Offset.zero & size, Offset(w * 1.05, h * 1.0), w * 1.15, [
      AtchaPigments.ultramarine.withValues(alpha: dark ? 0.11 : 0.045),
      AtchaPigments.ultramarine.withValues(alpha: 0),
    ]);
  }

  @override
  bool shouldRepaint(_BackdropPainter old) =>
      old.tones != tones ||
      old.variant != variant ||
      old.tint != tint ||
      old.focus != focus ||
      old.grain != grain;
}
