import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../../design/design.dart';
import '../../domain/memory.dart';
import 'memory_tile.dart';

/// The row shapes a mosaic is composed of. Each takes a fixed number of
/// tiles; a column holding two tiles stacks them.
enum MosaicShape {
  /// A big tile (three fifths) beside two stacked small ones.
  featureStart(3),

  /// Two stacked small tiles beside a big one.
  featureEnd(3),

  /// Two tall tiles.
  pair(2),

  /// One panoramic tile.
  wide(1),

  /// Three tall tiles (wider screens).
  triple(3),

  /// Four tall tiles (desktop).
  quad(4);

  const MosaicShape(this.count);

  final int count;
}

/// Plans the rows for [count] tiles at [width]: a rhythm of big, paired and
/// panoramic rows (never a grid of identical squares), with more tiles per
/// row as the screen grows. Pure, so it is unit-tested.
List<MosaicShape> planMosaic(int count, double width) {
  final cycle = width >= 900
      ? const [
          MosaicShape.featureStart,
          MosaicShape.quad,
          MosaicShape.featureEnd,
          MosaicShape.triple,
        ]
      : width >= 560
      ? const [
          MosaicShape.featureStart,
          MosaicShape.triple,
          MosaicShape.featureEnd,
          MosaicShape.pair,
        ]
      : const [
          MosaicShape.featureStart,
          MosaicShape.pair,
          MosaicShape.featureEnd,
          MosaicShape.wide,
        ];
  final rows = <MosaicShape>[];
  var left = count;
  var i = 0;
  while (left > 0) {
    var shape = cycle[i % cycle.length];
    if (shape.count > left) {
      shape = switch (left) {
        1 => MosaicShape.wide,
        2 => MosaicShape.pair,
        _ => width >= 560 ? MosaicShape.triple : MosaicShape.featureStart,
      };
    }
    rows.add(shape);
    left -= shape.count;
    i++;
  }
  return rows;
}

/// Memories laid out as an editorial mosaic (see [planMosaic]).
class MemoryMosaic extends StatelessWidget {
  const MemoryMosaic({
    super.key,
    required this.memories,
    required this.onOpen,
    this.hero = true,
  });

  final List<Memory> memories;
  final void Function(Memory memory) onOpen;
  final bool hero;

  static const gap = AtchaSpace.sm;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final width = box.maxWidth;
      final rows = planMosaic(memories.length, width);
      var next = 0;
      final children = <Widget>[];
      for (final (r, shape) in rows.indexed) {
        final slice = memories.sublist(next, next + shape.count);
        next += shape.count;
        if (r > 0) children.add(const SizedBox(height: gap));
        children.add(_row(shape, slice, width));
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      );
    },
  );

  Widget _tile(Memory m, MemoryTileSize size) => MemoryTile(
    key: ValueKey(m.id),
    memory: m,
    size: size,
    hero: hero,
    onPressed: () => onOpen(m),
  );

  Widget _row(MosaicShape shape, List<Memory> items, double width) {
    double tall(int n) =>
        math.min((width - gap * (n - 1)) / n * (n >= 3 ? 1.35 : 1.28), 420);
    switch (shape) {
      case MosaicShape.featureStart:
      case MosaicShape.featureEnd:
        // 3 : 2, so the small tiles keep room for a two-word caption.
        final big = (width - gap) * 3 / 5;
        final height = math.min(big * 1.25, 520.0);
        final bigTile = Expanded(
          flex: 3,
          child: _tile(items[0], MemoryTileSize.large),
        );
        final stack = Expanded(
          flex: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: _tile(items[1], MemoryTileSize.small)),
              const SizedBox(height: gap),
              Expanded(child: _tile(items[2], MemoryTileSize.small)),
            ],
          ),
        );
        return SizedBox(
          height: height,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: shape == MosaicShape.featureStart
                ? [bigTile, const SizedBox(width: gap), stack]
                : [stack, const SizedBox(width: gap), bigTile],
          ),
        );
      case MosaicShape.wide:
        return SizedBox(
          height: math.min(width * 0.62, 440),
          child: _tile(items[0], MemoryTileSize.large),
        );
      case MosaicShape.pair:
      case MosaicShape.triple:
      case MosaicShape.quad:
        final n = items.length;
        return SizedBox(
          height: tall(n),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, m) in items.indexed) ...[
                if (i > 0) const SizedBox(width: gap),
                Expanded(
                  child: _tile(
                    m,
                    n == 2 ? MemoryTileSize.medium : MemoryTileSize.small,
                  ),
                ),
              ],
            ],
          ),
        );
    }
  }
}
