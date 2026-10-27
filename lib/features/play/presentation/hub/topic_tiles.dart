import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../design/art/art.dart';
import '../../../../design/design.dart';
import '../../domain/pack_catalog.dart';
import '../../domain/topic_bond.dart';
import '../play_format.dart';
import 'atolye_looks.dart';
import 'bond_blocks.dart';
import 'play_visuals.dart';

/// How many of the five stars of a topic are lit: none until the two of you
/// have answered something in it, then the stages you have reached.
int litStars(TopicBond bond) => bond.started ? bond.stage.index + 1 : 0;

/// One star, painted: a filled star in the hue when it is lit, and when it is
/// not, a visible muted one (a faint fill and a thin outline), so the five are
/// always there to read and the lit ones are the only ones that change.
class PaintedStar extends StatelessWidget {
  const PaintedStar({
    super.key,
    required this.lit,
    this.hue = AtHue.saffron,
    this.size = 13,
    this.onPaper = false,
  });

  final bool lit;
  final AtHue hue;
  final double size;
  final bool onPaper;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final on = at.hue(hue).deep;
    final base = onPaper ? at.ink : at.ivory;
    return CustomPaint(
      size: Size.square(size),
      painter: _StarPainter(
        fill: lit ? on : base.withValues(alpha: onPaper ? .12 : .16),
        line: lit ? on : base.withValues(alpha: onPaper ? .5 : .55),
      ),
    );
  }
}

class _StarPainter extends CustomPainter {
  const _StarPainter({required this.fill, required this.line});

  final Color fill;
  final Color line;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    final c = Offset(r, r * 1.06);
    final outer = r * .92;
    final inner = outer * .48;
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final radius = i.isEven ? outer : inner;
      final angle = -math.pi / 2 + i * math.pi / 5;
      final p = c + Offset(math.cos(angle), math.sin(angle)) * radius;
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    path.close();
    canvas
      ..drawPath(path, Paint()..color = fill)
      ..drawPath(
        path,
        Paint()
          ..color = line
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(1, size.width / 12)
          ..strokeJoin = StrokeJoin.round,
      );
  }

  @override
  bool shouldRepaint(_StarPainter old) => old.fill != fill || old.line != line;
}

/// Five stars: the first [filled] lit in the hue (deepened in the daylight
/// look), the rest muted but there.
class StarRow extends StatelessWidget {
  const StarRow(
    this.filled, {
    super.key,
    this.hue = AtHue.saffron,
    this.size = 13,
    this.gap = 3,
    this.onPaper = false,
  });

  final int filled;
  final AtHue hue;
  final double size;
  final double gap;

  /// On paper the muted stars are ink, not ivory.
  final bool onPaper;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 5; i++) ...[
            if (i > 0) SizedBox(width: gap),
            PaintedStar(
              lit: i < filled,
              hue: hue,
              size: size,
              onPaper: onPaper,
            ),
          ],
        ],
      ),
    );
  }
}

/// A topic as the board cuts it from paper (`_topic_tile`): the pair's
/// medallion on a tile in the topic's tint (its corners are the topic's
/// shape), the name in the serif under it, and the five stars of the couple's
/// bond. A locked topic wears the lock on the tile's corner.
class TopicTile extends StatelessWidget {
  const TopicTile({
    super.key,
    required this.pack,
    required this.onPressed,
    this.bond,
    this.width = 104,
    this.shape,
  });

  final ThemePack pack;
  final VoidCallback onPressed;

  /// The couple's bond in this topic: its stars show under the name.
  final TopicBond? bond;
  final double width;

  /// The tile's cut. Null: the topic's own; the shelf and the grid give them
  /// in turn (an oval, a square, an oval ...) so the page stays balanced.
  final TopicShape? shape;

  /// The cut of the tile at [index] in a shelf or a grid: ovals and squares
  /// in turn.
  static TopicShape shapeAt(int index) =>
      index.isEven ? TopicShape.pill : TopicShape.rounded;

  static const double height = 112;
  static const double medal = 84;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    final look = topicLook(pack.id);
    final radius = (shape ?? look.shape).radius;
    final tone = at.hue(look.hue);
    final title = localized(context, pack.title);
    final lit = bond == null || pack.locked ? 0 : litStars(bond!);
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: [
        if (bond != null && !pack.locked)
          l10n.bondCoverSemantics(bondStageName(l10n, bond!.stage), title)
        else
          title,
        if (pack.locked) l10n.playLockedPremium,
      ].join(', '),
      excludeChildSemantics: true,
      borderRadius: radius,
      pressScale: context.motion.pressScaleSubtle,
      builder: (context, state) => SizedBox(
        width: width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                _TileFace(
                  radius: radius,
                  color: tone.paper,
                  width: width,
                  child: _Medal(packId: pack.id, size: medal),
                ),
                if (pack.locked)
                  const Positioned(right: 4, top: 4, child: LockDot()),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(2, 10, 2, 4),
              child: _TopicName(title: title, width: width - 4),
            ),
            if (bond != null)
              Padding(
                padding: const EdgeInsets.only(left: 2),
                child: StarRow(lit, hue: look.hue, size: 11),
              ),
          ],
        ),
      ),
    );
  }
}

/// The tile itself: tint, the board's hard 2 px shadow and its long soft one,
/// and the light along its top edge.
class _TileFace extends StatelessWidget {
  const _TileFace({
    required this.radius,
    required this.color,
    required this.width,
    required this.child,
  });

  final BorderRadius radius;
  final Color color;
  final double width;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: radius,
        boxShadow: const [
          BoxShadow(color: Color(0x4714020A), offset: Offset(0, 2)),
          BoxShadow(
            color: Color(0x990A0005),
            offset: Offset(0, 12),
            blurRadius: 16,
            spreadRadius: -10,
          ),
        ],
      ),
      child: CustomPaint(
        foregroundPainter: _TopLight(radius),
        child: SizedBox(
          width: width,
          height: TopicTile.height,
          child: Center(child: child),
        ),
      ),
    );
  }
}

class _TopLight extends CustomPainter {
  const _TopLight(this.radius);

  final BorderRadius radius;

  @override
  void paint(Canvas canvas, Size size) {
    final outer = radius.toRRect(Offset.zero & size);
    canvas
      ..save()
      ..clipRRect(outer)
      ..drawDRRect(
        outer.inflate(2),
        outer.shift(const Offset(0, 1)),
        Paint()..color = const Color(0xFFFFFFFF),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_TopLight old) => old.radius != radius;
}

/// The pair's round medallion with the board's soft contact shadow under it.
class _Medal extends StatelessWidget {
  const _Medal({required this.packId, required this.size});

  final String packId;
  final double size;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Color(0x660A0005),
            offset: Offset(0, 6),
            blurRadius: 5,
            spreadRadius: -3,
          ),
        ],
      ),
      child: TopicMedal(packId, size: size),
    );
  }
}

/// A topic's name in the serif, on one line: a long name is set a little
/// smaller to fit (never below 80 %) and then ends in an ellipsis, so every
/// row of stars sits at one height whatever the names. The tile's semantics
/// carry the whole name.
class _TopicName extends StatelessWidget {
  const _TopicName({required this.title, required this.width});

  final String title;
  final double width;

  @override
  Widget build(BuildContext context) {
    final scaler = AtchaType.displayScaler(context);
    final base = AtType.lead.copyWith(fontSize: 17, height: 20 / 17);
    final painter = TextPainter(
      text: TextSpan(text: title, style: base),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
      maxLines: 1,
    )..layout();
    final natural = painter.width;
    painter.dispose();
    final k = natural <= width ? 1.0 : (width / natural).clamp(.8, 1.0);
    return SizedBox(
      height: scaler.scale(20),
      child: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: base.copyWith(fontSize: 17 * k, color: context.at.ivory),
        textScaler: scaler,
      ),
    );
  }
}

/// The lines a topic's name takes in a tile of [width]: the longest of
/// [titles] decides (for a grid of tiles whose names may wrap, as the topic
/// choice of a game's page does).
int topicNameLines(BuildContext context, List<String> titles, double width) {
  final style = AtType.lead.copyWith(fontSize: 17, height: 20 / 17);
  final scaler = AtchaType.displayScaler(context);
  var most = 1;
  for (final t in titles) {
    final p = TextPainter(
      text: TextSpan(text: t, style: style),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
      maxLines: 2,
    )..layout(maxWidth: width - 4);
    if (p.computeLineMetrics().length > most) most = 2;
    p.dispose();
  }
  return most;
}

/// Topics in a row you can scroll sideways (Keşfet's "Konular"): the board's
/// 104 pt tiles, the last one half out of the page.
class TopicShelf extends StatelessWidget {
  const TopicShelf({
    super.key,
    required this.packs,
    required this.bondOf,
    required this.onSelected,
    required this.side,
  });

  final List<ThemePack> packs;
  final TopicBond Function(ThemePack) bondOf;
  final ValueChanged<ThemePack> onSelected;
  final double side;

  @override
  Widget build(BuildContext context) {
    final big = MediaQuery.textScalerOf(context).scale(12) / 12 >= 1.4;
    final width = big ? 140.0 : 104.0;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: side),
      clipBehavior: Clip.none,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, p) in packs.indexed) ...[
            if (i > 0) const SizedBox(width: 12),
            TopicTile(
              key: ValueKey('topic-${p.id}'),
              pack: p,
              bond: bondOf(p),
              width: width,
              shape: TopicTile.shapeAt(i),
              onPressed: () => onSelected(p),
            ),
          ],
        ],
      ),
    );
  }
}

/// All the topics, three across (two at large text), a short last row in the
/// middle (never a hole at the end of the grid).
class TopicGrid extends StatelessWidget {
  const TopicGrid({
    super.key,
    required this.packs,
    required this.bondOf,
    required this.onSelected,
  });

  final List<ThemePack> packs;
  final TopicBond Function(ThemePack) bondOf;
  final ValueChanged<ThemePack> onSelected;

  /// How many tiles sit across a row of [width]: three (four on a wide
  /// window), two when large text would break a name inside itself.
  static int columnsFor(BuildContext context, double width) {
    if (MediaQuery.textScalerOf(context).scale(12) / 12 >= 1.4) return 2;
    return width >= 520 ? 4 : 3;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final columns = columnsFor(context, c.maxWidth);
        const gap = 14.0;
        final cell = (c.maxWidth - gap * (columns - 1)) / columns;
        return BalancedGrid(
          columns: columns,
          minTileWidth: 72,
          spacing: gap,
          runSpacing: 22,
          evenRows: true,
          partialRow: PartialRow.center,
          children: [
            for (final (i, p) in packs.indexed)
              TopicTile(
                key: ValueKey('topic-${p.id}'),
                pack: p,
                bond: bondOf(p),
                width: cell,
                shape: TopicTile.shapeAt(i),
                onPressed: () => onSelected(p),
              ),
          ],
        );
      },
    );
  }
}
