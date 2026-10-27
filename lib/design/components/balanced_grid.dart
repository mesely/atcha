import 'package:flutter/widgets.dart';

import '../tokens.dart';

/// How a row with fewer children than the others is drawn.
enum PartialRow {
  /// The short row's children stretch across the whole width: three options
  /// are `2 + 1 full-width`. For cards, tiles and chips of any width.
  stretch,

  /// The short row's children keep the width of the other rows and sit in
  /// the middle of the row. For round medallions, whose size is the point.
  center,
}

/// A grid that never leaves a half-empty last row.
///
/// Rows hold up to [columns] children, as many as fit at [minTileWidth]. A
/// last row with fewer children than the others never leaves a hole at its
/// end: with [PartialRow.stretch] (the default) its children stretch across
/// the whole width, so three options are `2 + 1 full-width` (not `2 + 1
/// orphan`) and five are `2 + 2 + 1 full-width`; with [PartialRow.center] they
/// keep their column width and sit in the middle (round medallions). With
/// [evenRows] the rows are balanced instead (three options become `3`, or
/// `2 + 1` only when three do not fit): the last row is never more than one
/// tile shorter than the first and never a single orphan when it can join the
/// row above.
///
/// Children keep their own height; each row is as tall as its tallest child
/// (an [IntrinsicHeight] would cost a second layout pass, so rows use
/// [CrossAxisAlignment.stretch] on a fixed row height only when
/// [rowHeight] is given).
class BalancedGrid extends StatelessWidget {
  const BalancedGrid({
    super.key,
    required this.children,
    this.columns = 2,
    this.minTileWidth = 140,
    this.spacing = AtchaSpace.md,
    this.runSpacing = AtchaSpace.md,
    this.rowHeight,
    this.evenRows = false,
    this.partialRow = PartialRow.stretch,
  });

  final List<Widget> children;

  /// The most children in one row.
  final int columns;

  /// A row holds fewer children when they would be narrower than this.
  final double minTileWidth;
  final double spacing;
  final double runSpacing;

  /// A fixed height for every row (null: each child's own height).
  final double? rowHeight;

  /// Balance the rows rather than leaving one short last row.
  final bool evenRows;

  /// What a row shorter than the first looks like.
  final PartialRow partialRow;

  /// The sizes of the rows for [count] children at [perRow] per row. Pure and
  /// public so layouts (and tests) can rely on it.
  static List<int> rowSizes(int count, int perRow, {bool evenRows = false}) {
    if (count <= 0) return const [];
    final per = perRow.clamp(1, count);
    if (!evenRows) {
      return [
        for (var left = count; left > 0; left -= per) left < per ? left : per,
      ];
    }
    final rows = (count / per).ceil();
    final base = count ~/ rows;
    final extra = count % rows;
    return [for (var i = 0; i < rows; i++) base + (i < extra ? 1 : 0)];
  }

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final fit = ((width + spacing) / (minTileWidth + spacing)).floor();
        final perRow = fit.clamp(1, columns);
        final sizes = rowSizes(children.length, perRow, evenRows: evenRows);
        // The column width of a full row (what a centred short row keeps).
        final full = sizes.first;
        final cell = (width - spacing * (full - 1)) / full;
        var i = 0;
        final rows = <Widget>[];
        for (final n in sizes) {
          final slice = children.sublist(i, i + n);
          i += n;
          final centered = partialRow == PartialRow.center && n < full;
          Widget row = Row(
            mainAxisAlignment: centered
                ? MainAxisAlignment.center
                : MainAxisAlignment.start,
            crossAxisAlignment: rowHeight == null
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.stretch,
            children: [
              for (var k = 0; k < slice.length; k++) ...[
                if (k > 0) SizedBox(width: spacing),
                if (centered)
                  SizedBox(width: cell, child: slice[k])
                else
                  Expanded(child: slice[k]),
              ],
            ],
          );
          if (rowHeight != null) row = SizedBox(height: rowHeight, child: row);
          if (rows.isNotEmpty) rows.add(SizedBox(height: runSpacing));
          rows.add(row);
        }
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: rows,
        );
      },
    );
  }
}
