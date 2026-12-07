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
/// medallion on a tile in the topic's tint, the name in the serif under it
/// (on up to [nameLines] lines, one size), and the five stars of the couple's
/// bond. A locked topic wears the lock on the tile's corner.
class TopicTile extends StatelessWidget {
  const TopicTile({
    super.key,
    required this.pack,
    required this.onPressed,
    this.bond,
    this.width = 104,
    this.shape,
    this.nameLines = 1,
    this.holdLines = false,
    this.started = false,
  });

  final ThemePack pack;
  final VoidCallback onPressed;

  /// The couple's bond in this topic: its stars show under the name.
  final TopicBond? bond;
  final double width;

  /// The tile's cut. Null: the topic's own; the shelf and the grid give
  /// every tile [cut], so a row of topics reads as one set.
  final TopicShape? shape;

  /// The most lines the name may take (see [topicNameLines]).
  final int nameLines;

  /// The name keeps the height of [nameLines] even when it is shorter, so
  /// the stars of a grid's row sit at one height.
  final bool holdLines;

  /// A topic the two of you are in the middle of: a small "Devam" tag on the
  /// tile's corner sets it apart from the ones still to discover.
  final bool started;

  /// The one cut of a topic tile on a shelf or in a grid.
  static const TopicShape cut = TopicShape.rounded;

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
                  const Positioned(right: 4, top: 4, child: LockDot())
                else if (started)
                  const Positioned(left: -6, top: -9, child: _StartedTag()),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(2, 10, 2, 4),
              child: _TopicName(
                title: title,
                lines: nameLines,
                hold: holdLines,
              ),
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

/// "Devam": a dark tag on a started topic's tile, in the paper's cream, so it
/// reads on every tint.
class _StartedTag extends StatelessWidget {
  const _StartedTag();

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return ExcludeSemantics(
      child: Container(
        padding: const EdgeInsets.fromLTRB(8, 3, 9, 4),
        decoration: BoxDecoration(
          color: at.ink,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          context.l10n.themesStartedTag,
          textScaler: TextScaler.noScaling,
          style: AtType.cap.copyWith(
            fontSize: 11,
            height: 14 / 11,
            fontWeight: FontWeight.w700,
            color: at.paper,
          ),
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

/// A topic's name in the serif at one size, on up to [lines] lines: a long
/// name wraps (never set smaller, never cut while the lines are enough). With
/// [hold] the box is [lines] tall whatever the name (a grid's row, whose
/// stars line up); without, the stars follow right under it (a shelf). The
/// tile's semantics carry the whole name.
class _TopicName extends StatelessWidget {
  const _TopicName({
    required this.title,
    required this.lines,
    required this.hold,
  });

  final String title;
  final int lines;
  final bool hold;

  @override
  Widget build(BuildContext context) {
    final scaler = AtchaType.displayScaler(context);
    final text = Text(
      title,
      maxLines: lines,
      overflow: TextOverflow.ellipsis,
      style: _topicNameStyle.copyWith(color: context.at.ivory),
      textScaler: scaler,
    );
    if (!hold) return text;
    return SizedBox(height: scaler.scale(20) * lines, child: text);
  }
}

final _topicNameStyle = AtType.lead.copyWith(fontSize: 17, height: 20 / 17);

/// The lines a topic's name takes in a tile of [width]: the longest of
/// [titles] decides (for a grid of tiles whose names may wrap, as the topic
/// choice of a game's page does).
int topicNameLines(BuildContext context, List<String> titles, double width) {
  final scaler = AtchaType.displayScaler(context);
  var most = 1;
  for (final t in titles) {
    final p = TextPainter(
      text: TextSpan(text: t, style: _topicNameStyle),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
      maxLines: 2,
    )..layout(maxWidth: width - 4);
    if (p.computeLineMetrics().length > most) most = 2;
    p.dispose();
  }
  return most;
}

/// Topics in a row you can scroll sideways (Keşfet's "Konular"): tiles of one
/// cut and one width on every phone ([TopicShelf.tile], the width of a topic
/// on a game's page too); a narrow screen shows fewer of them and the row
/// scrolls, so a tile never grows to fill the space.
class TopicShelf extends StatefulWidget {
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

  static const double _gap = 12;

  /// The one width of a topic tile on a shelf and on a game's page.
  static const double tile = 96;

  /// The width at large text, where a name needs the room.
  static const double tileLarge = 140;

  /// The part of the shelf's right edge a tile only peeks into, when the
  /// row is scrolled to its start: from where the first tile that does not
  /// fit begins to the edge. Zero when the row fits, or when the cut falls
  /// in a gap (no tile is cut, so none fades).
  static double peekWidth({
    required double viewport,
    required double side,
    required double tileWidth,
    required int count,
  }) {
    final content =
        side * 2 + count * tileWidth + math.max(0, count - 1) * _gap;
    if (content <= viewport + .5) return 0;
    for (var i = 0; i < count; i++) {
      final start = side + i * (tileWidth + _gap);
      final end = start + tileWidth;
      if (end > viewport + .5) {
        return start < viewport ? viewport - start : 0;
      }
    }
    return 0;
  }

  @override
  State<TopicShelf> createState() => _TopicShelfState();
}

class _TopicShelfState extends State<TopicShelf> {
  final _scroll = ScrollController();

  /// Whether there is still a tile beyond the right edge.
  final _more = ValueNotifier<bool>(true);

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_track);
  }

  void _track() {
    if (!_scroll.hasClients) return;
    final p = _scroll.position;
    _more.value = p.maxScrollExtent - p.pixels > .5;
  }

  @override
  void dispose() {
    _scroll.dispose();
    _more.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final big = MediaQuery.textScalerOf(context).scale(12) / 12 >= 1.4;
    final width = big ? TopicShelf.tileLarge : TopicShelf.tile;
    final side = widget.side;
    final row = SingleChildScrollView(
      controller: _scroll,
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: side),
      clipBehavior: Clip.none,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, p) in widget.packs.indexed) ...[
            if (i > 0) const SizedBox(width: TopicShelf._gap),
            TopicTile(
              key: ValueKey('topic-${p.id}'),
              pack: p,
              bond: widget.bondOf(p),
              width: width,
              shape: TopicTile.cut,
              nameLines: 2,
              onPressed: () => widget.onSelected(p),
            ),
          ],
        ],
      ),
    );
    return LayoutBuilder(
      builder: (context, c) {
        final viewport = c.maxWidth;
        final peek = TopicShelf.peekWidth(
          viewport: viewport,
          side: side,
          tileWidth: width,
          count: widget.packs.length,
        );
        // Only a tile cut by the edge fades out there (its art says there is
        // more, its name is never read cut off); a row that fits, or a tile
        // shown whole, keeps its colour.
        // (The mask stays in the tree either way, so the row keeps its
        // scroll as the fade comes and goes.)
        final from = 1 - peek / viewport;
        return ValueListenableBuilder<bool>(
          valueListenable: _more,
          child: row,
          builder: (context, more, child) {
            final fade = more && peek > 0;
            return ShaderMask(
              blendMode: BlendMode.dstIn,
              shaderCallback: (bounds) => LinearGradient(
                colors: [
                  const Color(0xFFFFFFFF),
                  const Color(0xFFFFFFFF),
                  fade ? const Color(0x00FFFFFF) : const Color(0xFFFFFFFF),
                ],
                stops: [0, fade ? from : 1, 1],
              ).createShader(bounds),
              child: child,
            );
          },
        );
      },
    );
  }
}

/// All the topics, three across (two at large text), in reading order: a
/// short last row starts at the left like every other row. One cut for every
/// tile; names wrap to two lines rather than shrink.
class TopicGrid extends StatelessWidget {
  const TopicGrid({
    super.key,
    required this.packs,
    required this.bondOf,
    required this.onSelected,
    this.started = false,
  });

  final List<ThemePack> packs;
  final TopicBond Function(ThemePack) bondOf;
  final ValueChanged<ThemePack> onSelected;

  /// The grid of the topics you began: each tile wears its "Devam" tag.
  final bool started;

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
        // A hair under the exact cell, so three always fit on a row.
        final cell = ((c.maxWidth - gap * (columns - 1)) / columns)
            .floorToDouble();
        // Each row's names take the lines its longest one needs, so a row of
        // short names stays short and the stars of a row line up.
        final rowLines = <int>[
          for (var i = 0; i < packs.length; i += columns)
            topicNameLines(context, [
              for (final p in packs.skip(i).take(columns))
                localized(context, p.title),
            ], cell),
        ];
        return Wrap(
          spacing: gap,
          runSpacing: 22,
          children: [
            for (final (i, p) in packs.indexed)
              TopicTile(
                key: ValueKey('topic-${p.id}'),
                pack: p,
                bond: bondOf(p),
                width: cell,
                shape: TopicTile.cut,
                nameLines: rowLines[i ~/ columns],
                holdLines: true,
                started: started,
                onPressed: () => onSelected(p),
              ),
          ],
        );
      },
    );
  }
}
