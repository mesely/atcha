import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../art/pigments.dart';
import '../theme.dart';
import '../tokens.dart';
import 'pressable.dart';

/// Marks a subtree as sitting on paper (the ivory card). Components inside
/// ask [isInverse] (or `context.onPaper`) and flip to the dark wine ink:
/// buttons, avatars, eyebrows, quotes, placeholder bars, the accent.
///
/// [PaperCard], [HeroCard] and a paper `QuestionCard` provide it.
class HeroScope extends InheritedWidget {
  const HeroScope({super.key, this.inverse = true, required super.child});

  /// False takes a subtree back off paper (a wine chip on a paper card).
  final bool inverse;

  /// True on paper.
  static bool isInverse(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<HeroScope>()?.inverse ?? false;

  @override
  bool updateShouldNotify(HeroScope oldWidget) => inverse != oldWidget.inverse;
}

/// Paper-aware color shorthands.
/// Marks a subtree that sits over a photo (behind a scrim): controls and
/// words inside use light ink in every theme ([AtchaColors.onPhoto]).
class PhotoScope extends InheritedWidget {
  const PhotoScope({super.key, required super.child});

  static bool isOver(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PhotoScope>() != null;

  @override
  bool updateShouldNotify(PhotoScope oldWidget) => false;
}

extension AtchaPaperContext on BuildContext {
  /// True inside a [PaperCard] (or any [HeroScope]).
  bool get onPaper => HeroScope.isInverse(this);

  /// Over a photo ([PhotoScope]), and not on paper inside it.
  bool get onPhoto => !onPaper && PhotoScope.isOver(this);

  /// Primary ink for the current surface: the world's words, ink on paper,
  /// light over a photo.
  Color get ink => onPaper
      ? colors.onPaper
      : onPhoto
      ? colors.onPhoto
      : colors.textPrimary;

  /// Secondary ink for the current surface.
  Color get inkSecondary => onPaper
      ? colors.onPaperSecondary
      : onPhoto
      ? colors.onPhoto.withValues(alpha: 0.85)
      : colors.textSecondary;

  /// Tertiary ink (meta) for the current surface.
  Color get inkTertiary => onPaper
      ? colors.onPaperTertiary
      : onPhoto
      ? colors.onPhoto.withValues(alpha: 0.72)
      : colors.textTertiary;

  /// A translucent fill for a surface on the current ground (a field, a
  /// chip, a segment, a card, a list group): a breath of the ink on a deep
  /// world, on paper and over photos; milky white on a light world, where
  /// a dark veil would read as dirt.
  Color veil(double alpha) => !onPaper && !onPhoto && colors.isLight
      ? colors.paperHighlight.withValues(
          alpha: (0.42 + alpha * 3.2).clamp(0.0, 0.92),
        )
      : ink.withValues(alpha: alpha);

  /// Hairline for the current surface.
  Color get hairline => onPaper
      ? colors.paperBorder
      : onPhoto
      ? colors.onPhoto.withValues(alpha: 0.2)
      : colors.borderSubtle;
}

/// The fine gold line inside a framed [PaperCard].
class _InsetFramePainter extends CustomPainter {
  const _InsetFramePainter({required this.radius});

  final BorderRadius radius;

  static const double _inset = 6;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < _inset * 4 || size.height < _inset * 4) return;
    final rect = (Offset.zero & size).deflate(_inset);
    final r = radius.topLeft.x - _inset;
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(r.clamp(4, 40))),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AtchaPigments.goldLeaf.withValues(alpha: 0.7),
            AtchaPigments.goldShade.withValues(alpha: 0.22),
          ],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_InsetFramePainter old) => old.radius != radius;
}

/// A hairline that is lit from one side, the way the edge of a pane or a
/// frame is under a window: bright at the upper left, falling to [shade]
/// at the lower right. One light source for the whole app.
class LitEdgePainter extends CustomPainter {
  const LitEdgePainter({
    required this.radius,
    required this.light,
    required this.shade,
    this.width = 1,
  });

  final BorderRadius radius;
  final Color light;
  final Color shade;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = (Offset.zero & size).deflate(width / 2);
    canvas.drawRRect(
      radius.toRRect(rect),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [light, shade],
          stops: const [0, 0.85],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(LitEdgePainter old) =>
      old.radius != radius ||
      old.light != light ||
      old.shade != shade ||
      old.width != width;
}

/// The signature surface: an ivory paper card resting on the wine table,
/// with a warm, low, soft shadow. Carries the thing you read or answer.
///
/// - [tilt] rotates it slightly (radians; ±0.01–0.03 reads as hand-placed).
/// - [stack] draws one or two sheets peeking out below, like a deck.
/// - [onPressed] makes the whole card one target (it sinks subtly).
///
/// Descendants are on paper ([HeroScope]): text defaults to the wine ink.
class PaperCard extends StatelessWidget {
  const PaperCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AtchaSpace.xl),
    this.borderRadius = AtchaRadius.lgAll,
    this.tilt = 0,
    this.stack = 0,
    this.onPressed,
    this.semanticLabel,
    this.semanticHint,
    this.width = double.infinity,
    this.shadow = true,
    this.framed = false,
  }) : assert(stack >= 0 && stack <= 2);

  final Widget child;
  final EdgeInsetsGeometry padding;
  final BorderRadius borderRadius;

  /// Rotation in radians.
  final double tilt;

  /// Sheets peeking out beneath (0–2).
  final int stack;
  final VoidCallback? onPressed;
  final String? semanticLabel;
  final String? semanticHint;

  /// Defaults to filling the available width; pass null to wrap the child.
  final double? width;

  /// The resting shadow. Off for paper inside paper.
  final bool shadow;

  /// A second, finer line of gold just inside the edge, as on a bookplate or
  /// a picture mount: for the one card a screen is about.
  final bool framed;

  /// How far each stacked sheet peeks out below the card.
  static const double sheetPeek = 9;

  Widget _mounted(Widget face) => framed
      ? CustomPaint(
          foregroundPainter: _InsetFramePainter(radius: borderRadius),
          child: face,
        )
      : face;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;

    Widget face(bool pressed) => _mounted(
      AnimatedContainer(
        duration: context.motion.fast,
        width: width,
        padding: padding,
        decoration: BoxDecoration(
          borderRadius: borderRadius,
          // A warm wash rather than flat white: lit top-left, a breath of
          // blush (peach in yellow) at the far corner.
          gradient: pressed
              ? LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [colors.paper, colors.paperShade],
                )
              : colors.paperGradient,
          boxShadow: shadow ? colors.paperShadow : null,
        ),
        foregroundDecoration: BoxDecoration(
          borderRadius: borderRadius,
          border: Border.all(color: colors.paperBorder),
        ),
        child: HeroScope(
          child: IconTheme.merge(
            data: IconThemeData(color: colors.onPaper),
            child: DefaultTextStyle.merge(
              style: type.body.copyWith(color: colors.onPaper),
              child: child,
            ),
          ),
        ),
      ),
    );

    Widget card = onPressed == null
        ? face(false)
        : AtchaPressable(
            onPressed: onPressed,
            borderRadius: borderRadius,
            semanticLabel: semanticLabel,
            semanticHint: semanticHint,
            pressScale: context.motion.pressScaleSubtle,
            focusRingColor: colors.textPrimary,
            builder: (context, state) => face(state.pressed),
          );

    if (stack > 0) {
      Widget sheet(int depth) {
        final inset = AtchaSpace.md * depth;
        return Positioned(
          left: inset,
          right: inset,
          top: sheetPeek * depth,
          bottom: -sheetPeek * depth,
          child: Transform.rotate(
            angle: (depth.isOdd ? 1 : -1) * 0.012,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: borderRadius,
                color: Color.lerp(
                  colors.paperShade,
                  colors.glow,
                  (colors.isLight ? 0.14 : 0.1) * depth,
                ),
                boxShadow: shadow ? colors.paperShadow : null,
              ),
            ),
          ),
        );
      }

      card = Padding(
        padding: EdgeInsets.only(bottom: sheetPeek * stack),
        child: Stack(
          clipBehavior: Clip.none,
          children: [for (var d = stack; d >= 1; d--) sheet(d), card],
        ),
      );
    }

    if (tilt != 0) card = Transform.rotate(angle: tilt, child: card);
    return card;
  }
}

/// Translucent wine over a blur, with a hairline edge and a faint sheen:
/// the material of the nav bar, sheets, sticky headers and floating pills.
///
/// It needs something behind it to blur (the backdrop, content scrolling
/// under it); over a flat fill it reads as a slightly lighter wine.
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.borderRadius = AtchaRadius.lgAll,
    this.padding,
    this.blur = 24,
    this.strong = false,
    this.border = true,
    this.shadow = false,
    this.tint,
  });

  final Widget child;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry? padding;

  /// Blur sigma.
  final double blur;

  /// Denser glass, for long text (sheets, dialogs).
  final bool strong;

  /// The hairline edge.
  final bool border;

  /// A floating shadow (pills that hover over content).
  final bool shadow;

  /// Replaces the glass fill (e.g. a family world's deep tint at alpha).
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    // The sheen: a faint ivory light on the top half.
    Widget body = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.center,
          colors: [
            colors.glassHighlight,
            colors.glassHighlight.withValues(alpha: 0),
          ],
        ),
      ),
      child: padding == null ? child : Padding(padding: padding!, child: child),
    );
    body = ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: ColoredBox(
          color: tint ?? (strong ? colors.glassStrong : colors.glass),
          child: body,
        ),
      ),
    );
    if (!border && !shadow) return body;
    return CustomPaint(
      foregroundPainter: border
          ? LitEdgePainter(
              radius: borderRadius,
              light: AtchaPigments.leadWhite.withValues(
                alpha: colors.isLight ? 0.9 : 0.34,
              ),
              shade: colors.glassBorder,
            )
          : null,
      child: shadow
          ? DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: borderRadius,
                boxShadow: colors.floatingShadow,
              ),
              child: body,
            )
          : body,
    );
  }
}

/// Which edge of a [GlassBar] carries the hairline.
enum GlassEdge { top, bottom, none }

/// Full-width glass strip: the bottom navigation, a sticky header. The
/// hairline sits on the edge that meets the content ([edge]).
class GlassBar extends StatelessWidget {
  const GlassBar({
    super.key,
    required this.child,
    this.edge = GlassEdge.top,
    this.padding = EdgeInsets.zero,
    this.blur = 28,
    this.color,
  });

  final Widget child;
  final GlassEdge edge;
  final EdgeInsetsGeometry padding;
  final double blur;

  /// The fill; the theme's glass by default.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final side = BorderSide(color: colors.glassBorder);
    return ClipRect(
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: color ?? colors.glass,
            border: Border(
              top: edge == GlassEdge.top ? side : BorderSide.none,
              bottom: edge == GlassEdge.bottom ? side : BorderSide.none,
            ),
          ),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}
