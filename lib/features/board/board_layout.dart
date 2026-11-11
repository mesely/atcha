import 'dart:math' as math;
import 'dart:ui';

/// Which edge of the board a square sits on: its colour band faces the
/// middle of the board, as on a classic property board.
enum BoardSide { bottom, left, top, right }

/// Where the 40 squares sit on screen: the classic loop around a square
/// board. Başlangıç (0) is the bottom right corner; the way runs left along
/// the bottom to Kafes (10), up the left side to the rest corner (20), right
/// along the top to the gate (30) and down the right side back to the start.
/// Nine squares on each side, the corners [cornerRatio] times as wide; the
/// middle of the board is free (the title, the decks, the dice).
///
/// Pure geometry (no widgets, no game state): the board view and the tests ask
/// the same object.
class BoardLayout {
  const BoardLayout({this.cornerRatio = 1.6});

  /// A corner's side, as a share of a square's width.
  final double cornerRatio;

  static const count = 40;
  static const perSide = 9;

  /// The width of a square along its side, on a board of [side] points.
  double unit(double side) => side / (perSide + 2 * cornerRatio);

  /// The depth of every square (its distance from the edge to the middle),
  /// which is also a corner's side.
  double depth(double side) => unit(side) * cornerRatio;

  /// The biggest square board that fits [available].
  double fit(Size available) =>
      math.max(0, math.min(available.width, available.height));

  bool isCorner(int idx) => idx % 10 == 0;

  BoardSide sideOf(int idx) => switch ((idx % count) ~/ 10) {
    0 => BoardSide.bottom,
    1 => BoardSide.left,
    2 => BoardSide.top,
    _ => BoardSide.right,
  };

  /// The rectangle of square [idx] on a board of [side] points.
  Rect rect(int idx, double side) {
    final i = idx % count;
    final u = unit(side);
    final d = depth(side);
    final k = i % 10; // 0 = the corner, 1..9 along the side
    final far = side - d;
    if (k == 0) {
      return switch (i) {
        0 => Rect.fromLTWH(far, far, d, d),
        10 => Rect.fromLTWH(0, far, d, d),
        20 => Rect.fromLTWH(0, 0, d, d),
        _ => Rect.fromLTWH(far, 0, d, d),
      };
    }
    // the k-th square after the side's corner
    final along = d + (k - 1) * u;
    return switch (sideOf(i)) {
      // right to left along the bottom
      BoardSide.bottom => Rect.fromLTWH(far - k * u, far, u, d),
      // bottom to top up the left side
      BoardSide.left => Rect.fromLTWH(0, far - k * u, d, u),
      // left to right along the top
      BoardSide.top => Rect.fromLTWH(along, 0, u, d),
      // top to bottom down the right side
      BoardSide.right => Rect.fromLTWH(far, along, d, u),
    };
  }

  /// The free middle of the board.
  Rect middle(double side) {
    final d = depth(side);
    return Rect.fromLTWH(d, d, side - 2 * d, side - 2 * d);
  }

  /// The centre of every square, in order.
  List<Offset> path(double side) => [
    for (var i = 0; i < count; i++) rect(i, side).center,
  ];
}
