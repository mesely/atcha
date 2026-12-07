import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../components/pressable.dart';
import 'at_icon.dart';
import 'at_object.dart';
import 'at_tokens.dart';
import 'at_type.dart';

/// The board's three buttons plus a ghost: [ink] (wine on paper), [canvas]
/// (paper on the canvas), [hue] (a section colour), [ghost] (an outline).
enum AtButtonKind { ink, canvas, hue, ghost }

/// The daylight main action: honey gold, and the dark brown that reads on it
/// (contrast about 6.6:1).
const sunGold = Color(0xFFE0A02A);
const sunGoldInk = Color(0xFF3B1D06);

class AtButton extends StatelessWidget {
  const AtButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.kind = AtButtonKind.ink,
    this.hue = AtHue.saffron,
    this.icon,
    this.small = false,
    this.expand = true,
    this.semanticLabel,
  });

  final String label;
  final VoidCallback? onPressed;
  final AtButtonKind kind;
  final AtHue hue;

  /// An [AtIcons] name shown before the label.
  final String? icon;

  /// 42 high, 14 pt, sized to its label (the board's `.btn.sm`).
  final bool small;

  /// Full width (the board's default) or sized to its label.
  final bool expand;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final h = small ? 42.0 : 54.0;
    final r = h / 2;
    // Daylight's gold at half strength still reads as gold on the yellow
    // page: a main action that cannot be pressed yet is sand with a faint
    // label instead, flat, so it never passes for a live one.
    final sunOff =
        onPressed == null &&
        at.sun &&
        (kind == AtButtonKind.ink || kind == AtButtonKind.canvas);

    final (
      Color bg,
      Color fg,
      List<BoxShadow> shadow,
      Border? border,
    ) = switch (kind) {
      _ when sunOff => (at.felt, at.ivory3, const <BoxShadow>[], null),
      // Daylight: the main action is honey gold with a dark brown label, so
      // it belongs to the yellow palette instead of carrying the wine of the
      // night look onto it (1.2, owner review).
      AtButtonKind.ink || AtButtonKind.canvas when at.sun => (
        sunGold,
        sunGoldInk,
        const [
          BoxShadow(color: Color(0xFF9C6510), offset: Offset(0, 3)),
          BoxShadow(
            color: Color(0x40000000),
            offset: Offset(0, 10),
            blurRadius: 16,
            spreadRadius: -8,
          ),
        ],
        null,
      ),
      AtButtonKind.ink => (
        at.ink,
        const Color(0xFFFFEFE4),
        const [
          BoxShadow(color: Color(0xFF1D0510), offset: Offset(0, 3)),
          BoxShadow(
            color: Color(0x99000000),
            offset: Offset(0, 10),
            blurRadius: 16,
            spreadRadius: -8,
          ),
        ],
        null,
      ),
      AtButtonKind.canvas => (
        at.paper,
        at.ink,
        const [
          BoxShadow(color: Color(0xFFB99F90), offset: Offset(0, 3)),
          BoxShadow(
            color: Color(0x99000000),
            offset: Offset(0, 10),
            blurRadius: 16,
            spreadRadius: -8,
          ),
        ],
        null,
      ),
      AtButtonKind.hue => (
        at.hue(hue).ink,
        const Color(0xFF2B0B17),
        const [BoxShadow(color: Color(0x47000000), offset: Offset(0, 3))],
        null,
      ),
      AtButtonKind.ghost => (
        Colors.transparent,
        at.ivory,
        const <BoxShadow>[],
        Border.all(color: at.ivory.withValues(alpha: .34), width: 1.6),
      ),
    };

    Widget content(bool pressed) {
      final lift = pressed ? 2.0 : 0.0;
      return Transform.translate(
        offset: Offset(0, lift),
        child: Container(
          height: h,
          width: expand ? double.infinity : null,
          padding: EdgeInsets.symmetric(horizontal: small ? 20 : 24),
          // A Container with an alignment fills the width it is offered; a
          // button sized to its label must not ([expand] false).
          alignment: expand ? Alignment.center : null,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(r),
            border: border,
            boxShadow: pressed ? const [] : shadow,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                AtIcon(icon!, size: small ? 18 : 22, color: fg),
                const SizedBox(width: 10),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AtType.button.copyWith(
                    color: fg,
                    fontSize: small ? 14 : 16,
                    letterSpacing: .16,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return AtchaPressable(
      onPressed: onPressed,
      borderRadius: BorderRadius.circular(r),
      semanticLabel: semanticLabel ?? label,
      excludeChildSemantics: true,
      pressScale: 1,
      minSize: Size(small ? 48 : 54, 48),
      builder: (context, state) => Opacity(
        opacity: onPressed == null && !sunOff ? .5 : 1,
        child: content(state.pressed),
      ),
    );
  }
}

/// A text link with the board's dashed underline.
class AtLink extends StatelessWidget {
  const AtLink(this.label, {super.key, required this.onPressed, this.onPaper});

  final String label;
  final VoidCallback? onPressed;

  /// On paper the link is the second ink; on the canvas, 72 % ivory. Null
  /// reads the surrounding [IconTheme]-less default: canvas.
  final bool? onPaper;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final color = (onPaper ?? false) ? at.ink2 : at.ivory2;
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: label,
      excludeChildSemantics: true,
      builder: (context, state) => Center(
        widthFactor: 1,
        child: CustomPaint(
          foregroundPainter: _DashedUnderline(color),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 2),
            child: Text(
              label,
              style: AtType.link.copyWith(color: color, height: 20 / 14),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedUnderline extends CustomPainter {
  const _DashedUnderline(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.butt;
    final y = size.height - 0.5;
    for (var x = 0.0; x < size.width; x += 5) {
      canvas.drawLine(
        Offset(x, y),
        Offset((x + 3).clamp(0, size.width), y),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DashedUnderline old) => old.color != color;
}

/// A chip: a short phrase or a filter. [on] fills it with its hue; [onPaper]
/// uses the ink-on-paper variant.
class AtChip extends StatelessWidget {
  const AtChip(
    this.label, {
    super.key,
    this.icon,
    this.on = false,
    this.hue = AtHue.saffron,
    this.onPaper = false,
    this.onPressed,
  });

  final String label;
  final String? icon;
  final bool on;
  final AtHue hue;
  final bool onPaper;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final Color bg;
    final Color fg;
    final Color? line;
    if (on) {
      bg = at.hue(hue).ink;
      fg = const Color(0xFF2B0B17);
      line = null;
    } else if (onPaper) {
      bg = at.ink.withValues(alpha: .06);
      fg = at.ink;
      line = at.ink.withValues(alpha: .2);
    } else {
      bg = at.ivory.withValues(alpha: .08);
      fg = at.ivory;
      line = at.ivory.withValues(alpha: .2);
    }
    final chip = Container(
      height: 30,
      padding: EdgeInsets.only(left: icon == null ? 12 : 8, right: 12),
      decoration: ShapeDecoration(
        color: bg,
        shape: StadiumBorder(
          side: line == null
              ? BorderSide.none
              : BorderSide(color: line, width: 1.2),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            AtIcon(icon!, size: 16, color: fg),
            const SizedBox(width: 6),
          ],
          Text(label, style: AtType.cap.copyWith(color: fg)),
        ],
      ),
    );
    if (onPressed == null) return chip;
    return AtchaPressable(
      onPressed: onPressed,
      borderRadius: BorderRadius.circular(15),
      semanticLabel: label,
      excludeChildSemantics: true,
      selected: on,
      builder: (context, state) => Center(widthFactor: 1, child: chip),
    );
  }
}

/// The round 44 px button of a top bar (bell, back, search, more). The circle
/// is the board's 44; what answers a tap is the 48 around it.
class AtIconButton extends StatelessWidget {
  const AtIconButton(
    this.icon, {
    super.key,
    required this.onPressed,
    this.dot = false,
    this.semanticLabel,
  });

  final String icon;
  final VoidCallback? onPressed;

  /// The small unread dot of the bell.
  final bool dot;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return AtHitSlop(
      size: const Size.square(44),
      child: AtchaPressable(
        onPressed: onPressed,
        borderRadius: BorderRadius.circular(24),
        semanticLabel: semanticLabel,
        builder: (context, state) => Center(
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: at.ivory.withValues(alpha: at.sun ? .06 : .07),
              border: Border.all(
                color: at.ivory.withValues(alpha: .12),
                width: 1.2,
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                AtIcon(icon, size: 22, color: at.ivory),
                if (dot)
                  Positioned(
                    top: 9,
                    right: 10,
                    child: Container(
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: at.hue(AtHue.nar).ink,
                        border: Border.all(color: at.wine1, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Takes only [size] in the layout and gives [child] the [target] around it:
/// the board draws a 44 px circle, and a finger and a screen reader get 48.
/// Nothing around it moves; the child is laid out centred on the same point,
/// a few pixels past the edges, and answers taps there.
class AtHitSlop extends SingleChildRenderObjectWidget {
  const AtHitSlop({
    super.key,
    required this.size,
    this.target = const Size.square(48),
    super.child,
  });

  final Size size;
  final Size target;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderHitSlop(size, target);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderHitSlop)
      ..layoutSize = size
      ..target = target;
  }
}

class _RenderHitSlop extends RenderShiftedBox {
  _RenderHitSlop(this._layoutSize, this._target) : super(null);

  Size _layoutSize;
  Size get layoutSize => _layoutSize;
  set layoutSize(Size value) {
    if (_layoutSize == value) return;
    _layoutSize = value;
    markNeedsLayout();
  }

  Size _target;
  Size get target => _target;
  set target(Size value) {
    if (_target == value) return;
    _target = value;
    markNeedsLayout();
  }

  Size get _childSize => Size(
    math.max(_layoutSize.width, _target.width),
    math.max(_layoutSize.height, _target.height),
  );

  @override
  double computeMinIntrinsicWidth(double height) => _layoutSize.width;

  @override
  double computeMaxIntrinsicWidth(double height) => _layoutSize.width;

  @override
  double computeMinIntrinsicHeight(double width) => _layoutSize.height;

  @override
  double computeMaxIntrinsicHeight(double width) => _layoutSize.height;

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      constraints.constrain(_layoutSize);

  @override
  void performLayout() {
    size = constraints.constrain(_layoutSize);
    final child = this.child;
    if (child == null) return;
    final childSize = _childSize;
    child.layout(BoxConstraints.tight(childSize), parentUsesSize: true);
    (child.parentData! as BoxParentData).offset = Offset(
      (size.width - childSize.width) / 2,
      (size.height - childSize.height) / 2,
    );
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    final child = this.child;
    if (child == null) return false;
    final offset = (child.parentData! as BoxParentData).offset;
    if (!(offset & child.size).contains(position)) return false;
    if (hitTestChildren(result, position: position)) {
      result.add(BoxHitTestEntry(this, position));
      return true;
    }
    return false;
  }
}

/// A coloured square holding an icon (or a paper-cut object): the leading
/// element of a row.
class AtTile extends StatelessWidget {
  const AtTile({
    super.key,
    required this.hue,
    this.icon,
    this.object,
    this.size = 44,
    this.radius = 15,
  }) : assert(icon != null || object != null);

  final AtHue hue;
  final String? icon;
  final String? object;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final tone = context.at.hue(hue);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: tone.felt,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: icon != null
          ? AtIcon(icon!, size: size * .55, color: tone.ink)
          : AtObject(object!, hue, size: size * .78),
    );
  }
}

/// The list row of the board: a tile, a title and a quiet line, a trailing
/// chevron, tick or time, and a dashed rule under it.
class AtRow extends StatelessWidget {
  const AtRow({
    super.key,
    required this.title,
    this.meta,
    this.sub,
    this.hue = AtHue.saffron,
    this.icon,
    this.object,
    this.leading,
    this.trailing,
    this.done = false,
    this.divider = true,
    this.onPressed,
    this.value,
    this.settings = false,
    this.titleWeight,
  });

  final String title;
  final String? meta;
  final String? sub;
  final AtHue hue;
  final String? icon;
  final String? object;

  /// A quiet value before the chevron ("Açık", "Türkçe").
  final String? value;

  /// The settings list's row (the board's Ayarlar `item`): a 40 pt tile with
  /// 13 pt corners, a 500-weight title, 13 pt gaps.
  final bool settings;

  /// The title's weight when not the row's own (a list that tells read
  /// rows from new ones by weight).
  final FontWeight? titleWeight;

  /// Replaces the tile (an avatar, a medallion).
  final Widget? leading;

  /// Replaces the default chevron (a time, a dot).
  final Widget? trailing;
  final bool done;
  final bool divider;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final tone = at.hue(hue);
    final lead =
        leading ??
        (icon != null || object != null
            ? AtTile(
                hue: hue,
                icon: icon,
                object: object,
                size: settings ? 40 : 46,
                radius: settings ? 13 : 15,
              )
            : null);
    final gap = settings ? 13.0 : 12.0;
    final end =
        trailing ??
        (done
            ? AtIcon(AtIcons.check, size: 22, color: tone.ink)
            : settings
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (value != null) ...[
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 140),
                      child: Text(
                        value!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AtType.small.copyWith(color: at.ivory2),
                      ),
                    ),
                    SizedBox(width: gap),
                  ],
                  AtIcon(AtIcons.chevR, size: 18, color: at.ivory3),
                ],
              )
            : AtIcon(AtIcons.chevR, size: 20, color: at.ivory3));
    final body = Container(
      padding: EdgeInsets.symmetric(vertical: settings ? 13 : 12),
      decoration: divider
          ? BoxDecoration(
              border: _DashedBorder(at.ivory.withValues(alpha: .12)),
            )
          : null,
      child: Row(
        children: [
          if (lead != null) ...[lead, SizedBox(width: gap)],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: settings
                      ? AtType.rowTitle.copyWith(
                          fontWeight: FontWeight.w500,
                          color: at.ivory,
                        )
                      : AtType.rowTitle.copyWith(
                          color: at.ivory,
                          fontWeight: titleWeight,
                        ),
                ),
                if (meta != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      meta!,
                      style: AtType.cap.copyWith(color: at.ivory3),
                    ),
                  ),
                if (sub != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      sub!,
                      style: AtType.small.copyWith(color: at.ivory2),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(width: gap),
          end,
        ],
      ),
    );
    if (onPressed == null) return body;
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: value == null ? title : '$title, $value',
      excludeChildSemantics: true,
      scaleOnPress: false,
      builder: (context, state) => body,
    );
  }
}

/// A 1.6 px dashed line under a row.
class _DashedBorder extends BoxBorder {
  const _DashedBorder(this.color);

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

/// A section header: a serif title on the left, a small line on the right.
class AtSectionHeader extends StatelessWidget {
  const AtSectionHeader(
    this.title, {
    super.key,
    this.meta,
    this.onMeta,
    this.top = 26,
    this.bottom = 8,
    this.metaColor,
  });

  final String title;
  final String? meta;
  final VoidCallback? onMeta;
  final double top;
  final double bottom;

  /// The quiet words' colour; the second ivory when null.
  final Color? metaColor;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    // A link is a 48 px target (a line of text is not); the row grows to hold
    // it, so the space around it gives back what it takes and the title stays
    // where the board has it.
    final link = meta != null && onMeta != null;
    return Padding(
      padding: EdgeInsets.only(
        top: link ? math.max(0, top - 6) : top,
        bottom: link ? math.max(0, bottom - 8) : bottom,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(title, style: AtType.section.copyWith(color: at.ivory)),
          ),
          if (meta != null && onMeta == null)
            Text(
              meta!,
              style: AtType.link.copyWith(
                fontSize: 13,
                color: metaColor ?? at.ivory2,
              ),
            )
          else if (meta != null)
            AtchaPressable(
              onPressed: onMeta,
              semanticLabel: meta,
              excludeChildSemantics: true,
              scaleOnPress: false,
              builder: (context, state) => Center(
                widthFactor: 1,
                child: Text(
                  meta!,
                  style: AtType.link.copyWith(
                    fontSize: 13,
                    color: metaColor ?? at.ivory2,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A small caps line above a title or a group (`.eyebrow`).
class AtEyebrow extends StatelessWidget {
  const AtEyebrow(this.text, {super.key, this.color, this.onPaper = false});

  final String text;
  final Color? color;
  final bool onPaper;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return Text(
      atEyebrow(text),
      style: AtType.eyebrow.copyWith(
        color: color ?? (onPaper ? at.ink2 : at.ivory2),
      ),
    );
  }
}

/// A short bar in a section's hue under a title (`.rule-hue`).
class AtHueRule extends StatelessWidget {
  const AtHueRule(this.hue, {super.key});

  final AtHue hue;

  @override
  Widget build(BuildContext context) => Container(
    width: 44,
    height: 2.4,
    decoration: BoxDecoration(
      color: context.at.hue(hue).ink,
      borderRadius: BorderRadius.circular(2),
    ),
  );
}

/// Five stars: the first [filled] in [hue], the rest a faint line.
class AtStars extends StatelessWidget {
  const AtStars(
    this.filled, {
    super.key,
    this.hue = AtHue.saffron,
    this.size = 13,
  });

  final int filled;
  final AtHue hue;
  final double size;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 5; i++) ...[
          if (i > 0) const SizedBox(width: 3),
          AtIcon(
            AtIcons.star,
            size: size,
            color: i < filled
                ? at.hue(hue).ink
                : at.ivory.withValues(alpha: .35),
          ),
        ],
      ],
    );
  }
}

/// The two partners' round photos, overlapping by 10.
class AtAvPair extends StatelessWidget {
  const AtAvPair({
    super.key,
    this.size = 30,
    this.onPaper = false,
    this.first = const AssetImage('assets/atcha/cast/avatar_hilo.webp'),
    this.second = const AssetImage('assets/atcha/cast/avatar_selo.webp'),
  });

  final double size;
  final bool onPaper;
  final ImageProvider first;
  final ImageProvider second;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final ring = onPaper ? at.paper : at.wine1;
    Widget disc(ImageProvider image) => Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: at.felt,
        border: Border.all(color: ring, width: size >= 60 ? 3 : 2),
        // A photo that cannot be read leaves the felt disc (no error report).
        image: DecorationImage(
          image: image,
          fit: BoxFit.cover,
          onError: (_, _) {},
        ),
      ),
    );
    return SizedBox(
      width: size * 2 - 10,
      height: size,
      child: Stack(
        children: [
          Positioned(left: 0, child: disc(first)),
          Positioned(left: size - 10, child: disc(second)),
        ],
      ),
    );
  }
}
