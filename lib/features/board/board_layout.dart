import 'dart:math' as math;
import 'dart:ui';

/// Where the 40 squares sit on screen: a serpentine of [columns] × [rows]
/// cells read like a path. Square 0 is at the bottom left, the first row runs
/// to the right, the next one back to the left, and so on up to square 39 at
/// the top left, from where the path returns down the left rail to the start.
///
/// Pure geometry (no widgets, no game state): the board view, the camera and
/// the tests all ask the same object.
class BoardLayout {
  const BoardLayout({this.columns = 5, this.rows = 8, this.gapRatio = 0.12});

  final int columns;
  final int rows;

  /// The gap between cells, as a share of a cell.
  final double gapRatio;

  int get count => columns * rows;

  /// Row from the bottom (0..rows-1) and column from the left.
  (int row, int col) cellOf(int idx) {
    final i = idx % count;
    final row = i ~/ columns;
    final k = i % columns;
    return (row, row.isEven ? k : columns - 1 - k);
  }

  /// The cell size that fits [available] (both ways), plus the board size.
  /// The left rail (the way back to the start) takes [railRatio] of a cell.
  static const railRatio = 0.34;

  ({double cell, double gap, Size size}) fit(Size available) {
    // columns cells + (columns - 1) gaps + the rail
    final byWidth =
        available.width / (columns + (columns - 1) * gapRatio + railRatio);
    final byHeight = available.height / (rows + (rows - 1) * gapRatio);
    final cell = math.max(0.0, math.min(byWidth, byHeight));
    final gap = cell * gapRatio;
    return (
      cell: cell,
      gap: gap,
      size: Size(
        cell * railRatio + columns * cell + (columns - 1) * gap,
        rows * cell + (rows - 1) * gap,
      ),
    );
  }

  /// The rectangle of square [idx] on a board of [cell] and [gap].
  Rect rect(int idx, double cell, double gap) {
    final (row, col) = cellOf(idx);
    final x = cell * railRatio + col * (cell + gap);
    final y = (rows - 1 - row) * (cell + gap);
    return Rect.fromLTWH(x, y, cell, cell);
  }

  /// The points the path goes through, square by square, then back down the
  /// rail to the start.
  List<Offset> path(double cell, double gap) => [
    for (var i = 0; i < count; i++) rect(i, cell, gap).center,
  ];
}
