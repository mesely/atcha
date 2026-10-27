import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../design/art/love.dart';
import '../../../../design/design.dart';

/// The frame of every page of "Bu Ay Biz" in the board's language (`_hd` and
/// `_step` of `screens_bab.py`): a round exit on the left, the page's name as
/// an eyebrow in the middle, an optional round button on the right, six thin
/// segments of progress, then the content on a 24 pt gutter and the actions
/// pinned in thumb reach.
///
/// The canvas behind it is the route's backdrop; the page itself is
/// transparent.
class BabFrame extends StatelessWidget {
  const BabFrame({
    super.key,
    required this.children,
    this.title,
    this.close = false,
    this.onExit,
    this.trailing,
    this.fill,
    this.fillLabel,
    this.bottom,
    this.notice,
    this.onRefresh,
    this.controller,
    this.maxWidth = 560,
    this.linkBelow = false,
  });

  final List<Widget> children;

  /// The eyebrow in the bar's middle ("Bu Ay Biz").
  final String? title;

  /// A close glyph instead of back.
  final bool close;
  final VoidCallback? onExit;

  /// A round [AtIconButton] on the right; a 44 pt gap when null.
  final Widget? trailing;

  /// How many of the six segments are filled (0…6, fractions allowed); no bar
  /// when null.
  final double? fill;

  /// What the bar says to a screen reader ("Cevaplar · 3 / 8").
  final String? fillLabel;

  /// Pinned under the content.
  final Widget? bottom;

  /// One quiet live-region line (a failure in words).
  final String? notice;
  final Future<void> Function()? onRefresh;
  final ScrollController? controller;
  final double maxWidth;

  /// The pinned actions end in a link: its 48 pt target already holds the
  /// board's gap, so the page gives that much back at the bottom.
  final bool linkBelow;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final l10n = context.l10n;
    final inset = MediaQuery.paddingOf(context);
    final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
    Widget content = ListView(
      controller: controller,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      children: [
        for (final c in children)
          Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: SizedBox(width: double.infinity, child: c),
            ),
          ),
      ],
    );
    if (onRefresh != null) {
      content = AtchaRefresh(onRefresh: onRefresh!, child: content);
    }
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(24, 0, 24, fill == null ? 16 : 0),
              child: SizedBox(
                height: 44,
                child: Row(
                  children: [
                    AtIconButton(
                      close ? AtIcons.close : AtIcons.back,
                      semanticLabel: close ? l10n.commonClose : l10n.commonBack,
                      onPressed:
                          onExit ?? () => Navigator.of(context).maybePop(),
                    ),
                    Expanded(
                      child: title == null
                          ? const SizedBox.shrink()
                          : Semantics(
                              header: true,
                              child: Text(
                                atEyebrow(title!),
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AtType.eyebrow.copyWith(
                                  color: at.ivory2,
                                ),
                              ),
                            ),
                    ),
                    trailing ?? const SizedBox(width: 44),
                  ],
                ),
              ),
            ),
            if (fill != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 18, 24, 14),
                child: BabSegments(fill: fill!, label: fillLabel),
              ),
            AnimatedSwitcher(
              duration: context.motion.base,
              child: notice == null
                  ? const SizedBox(width: double.infinity)
                  : Semantics(
                      key: ValueKey(notice),
                      liveRegion: true,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 0, 24, 10),
                        child: Text(
                          notice!,
                          textAlign: TextAlign.center,
                          style: AtType.cap.copyWith(color: at.ivory2),
                        ),
                      ),
                    ),
            ),
            Expanded(child: content),
            if (bottom != null)
              Padding(
                padding: EdgeInsets.fromLTRB(
                  24,
                  12,
                  24,
                  keyboard
                      ? 12
                      : math.max(inset.bottom, 34) + (linkBelow ? 0 : 10),
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxWidth),
                    child: bottom,
                  ),
                ),
              )
            else
              SizedBox(height: keyboard ? 0 : inset.bottom),
          ],
        ),
      ),
    );
  }
}

/// Six thin segments, the first [fill] of them in the section's pink
/// (`_step`: 4 pt high, 5 pt apart). A fraction fills the next one partway;
/// the fill moves with the standard motion (no motion when reduced).
class BabSegments extends StatelessWidget {
  const BabSegments({super.key, required this.fill, this.label});

  final double fill;
  final String? label;

  static const int count = 6;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final motion = context.motion;
    final ink = at.hue(AtHue.nar).ink;
    final track = at.ivory.withValues(alpha: .16);
    return Semantics(
      container: true,
      label: label == null ? null : context.l10n.monthlyPathSemantics(label!),
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(end: fill),
            duration: motion.durationStandard,
            curve: motion.curveFunctional,
            builder: (context, value, _) => Row(
              children: [
                for (var i = 0; i < count; i++) ...[
                  if (i > 0) const SizedBox(width: 5),
                  Expanded(
                    child: Container(
                      height: 4,
                      decoration: BoxDecoration(
                        color: track,
                        borderRadius: BorderRadius.circular(2),
                      ),
                      alignment: Alignment.centerLeft,
                      child: FractionallySizedBox(
                        widthFactor: (value - i).clamp(0.0, 1.0),
                        child: Container(
                          decoration: BoxDecoration(
                            color: ink,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A pair scene (a cut-out of Hilo and Selo) at [height], pre-sized to what
/// the screen can show. Never takes part in hit testing or semantics.
class BabScene extends StatelessWidget {
  const BabScene(this.love, {super.key, required this.height});

  final AtchaLove love;
  final double height;

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return IgnorePointer(
      child: ExcludeSemantics(
        child: Image.asset(
          love.asset,
          height: height,
          width: height * love.aspect,
          cacheHeight: (height * dpr).ceil(),
          fit: BoxFit.contain,
          gaplessPlayback: true,
        ),
      ),
    );
  }
}

/// A round photo of one of the two (`.av`): the picture, a 2 pt ring in the
/// colour of the ground it sits on. A picture that cannot be had shows the
/// person's initial on felt, never an empty disc.
class BabDisc extends StatelessWidget {
  const BabDisc({
    super.key,
    required this.image,
    this.size = 30,
    this.onPaper = false,
    this.initial,
  });

  final ImageProvider image;
  final double size;
  final bool onPaper;
  final String? initial;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final letter = (initial ?? '').trim();
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: at.felt,
        border: Border.all(color: onPaper ? at.paper : at.wine1, width: 2),
      ),
      child: ClipOval(
        child: Image(
          image: image,
          width: size,
          height: size,
          fit: BoxFit.cover,
          excludeFromSemantics: true,
          errorBuilder: (context, _, _) => Center(
            child: Text(
              letter.isEmpty ? '' : atEyebrow(letter.characters.first),
              textScaler: TextScaler.noScaling,
              style: AtType.lead.copyWith(
                fontSize: size * .42,
                color: at.ivory,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A text line with the quiet, dashed-underlined look of a link, centred, on
/// the canvas. A thin wrapper so every stage sets its second action the same
/// way (`.link.on-canvas-link`).
class BabLinkRow extends StatelessWidget {
  const BabLinkRow({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) =>
      Center(child: AtLink(label, onPressed: onPressed));
}

/// The 1 px light along the top edge of a felt tile (the board's
/// `inset 0 1px 0`), following the corner.
class BabTileLight extends CustomPainter {
  const BabTileLight(this.radius, this.color);

  final double radius;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final outer = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    canvas
      ..save()
      ..clipRRect(outer)
      ..drawDRRect(
        outer.inflate(2),
        outer.shift(const Offset(0, 1)),
        Paint()..color = color,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(BabTileLight old) =>
      old.radius != radius || old.color != color;
}

/// A 1.6 pt dashed line under a row on paper (the board's
/// `border-bottom: 1.6px dashed`).
class BabDashedBorder extends BoxBorder {
  const BabDashedBorder(this.color);

  final Color color;

  @override
  BorderSide get bottom => BorderSide(color: color, width: 1.6);

  @override
  BorderSide get top => BorderSide.none;

  @override
  bool get isUniform => false;

  @override
  EdgeInsetsGeometry get dimensions => const EdgeInsets.only(bottom: 1.6);

  @override
  ShapeBorder scale(double t) => this;

  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    TextDirection? textDirection,
    BoxShape shape = BoxShape.rectangle,
    BorderRadius? borderRadius,
  }) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.6;
    final y = rect.bottom - .8;
    for (var x = rect.left; x < rect.right; x += 8) {
      canvas.drawLine(
        Offset(x, y),
        Offset((x + 5).clamp(rect.left, rect.right), y),
        paint,
      );
    }
  }
}

/// A calm note when there is nothing to do here, or something went wrong: a
/// scene of the pair, a serif title (an accent word between `<i>` marks), a
/// line, and one button. Never an alarm.
class BabNote extends StatelessWidget {
  const BabNote({
    super.key,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.love = AtchaLove.blanket,
    this.height = 130,
  });

  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final AtchaLove love;
  final double height;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 40),
        Center(child: BabScene(love, height: height)),
        const SizedBox(height: 24),
        Semantics(
          header: true,
          liveRegion: true,
          child: Text.rich(
            atRich(
              title,
              AtType.h2.copyWith(
                color: at.ivory,
                fontSize: 27,
                height: 33 / 27,
              ),
            ),
            textAlign: TextAlign.center,
            textScaler: AtchaType.displayScaler(context),
          ),
        ),
        if (message != null) ...[
          const SizedBox(height: 12),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 300),
              child: Text(
                message!,
                textAlign: TextAlign.center,
                style: AtType.small.copyWith(color: at.ivory2),
              ),
            ),
          ),
        ],
        if (actionLabel != null) ...[
          const SizedBox(height: 24),
          Center(
            child: AtButton(
              label: actionLabel!,
              onPressed: onAction,
              kind: AtButtonKind.canvas,
              expand: false,
              small: true,
            ),
          ),
        ],
      ],
    );
  }
}

/// Whether the page can spare room for the pair's figures that stand above a
/// paper or peek over its edge: a tall enough screen and text that is not
/// much enlarged. Art yields first; words never do.
bool babRoomForArt(
  BuildContext context, {
  double minHeight = 0,
  double maxScale = 1.3,
}) =>
    MediaQuery.sizeOf(context).height >= minHeight &&
    MediaQuery.textScalerOf(context).scale(14) <= 14 * maxScale;
