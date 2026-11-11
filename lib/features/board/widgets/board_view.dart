import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../design/design.dart';
import '../board_data.dart';

/// The board in board units: 13 × 13 (corners 2 × 2, side squares 1 × 2),
/// square 0 at the bottom right, going clockwise: the bottom row to the left,
/// the left side up, the top row to the right, the right side down.
abstract final class BoardGeometry {
  static const units = 13.0;

  static Rect square(int idx, double unit) {
    final i = idx % 40;
    final side = i ~/ 10;
    final k = i % 10;
    double x, y, w, h;
    if (k == 0) {
      w = h = 2;
      (x, y) = switch (side) {
        0 => (11.0, 11.0),
        1 => (0.0, 11.0),
        2 => (0.0, 0.0),
        _ => (11.0, 0.0),
      };
    } else {
      switch (side) {
        case 0:
          (x, y, w, h) = (11.0 - k, 11.0, 1, 2);
        case 1:
          (x, y, w, h) = (0.0, 11.0 - k, 2, 1);
        case 2:
          (x, y, w, h) = (1.0 + k, 0.0, 1, 2);
        default:
          (x, y, w, h) = (11.0, 1.0 + k, 2, 1);
      }
    }
    return Rect.fromLTWH(x * unit, y * unit, w * unit, h * unit);
  }
}

AtHue boardHue(String hue) => switch (hue) {
  'wine' => AtHue.nar,
  'rose' => AtHue.rose,
  'coral' => AtHue.coral,
  'saffron' => AtHue.saffron,
  'lav' => AtHue.lav,
  'sage' => AtHue.sage,
  'sky' => AtHue.cini,
  _ => AtHue.kraft,
};

IconData boardIcon(String icon) => switch (icon) {
  'flame' => AtchaIcons.boardFlame,
  'heart' => AtchaIcons.boardKiss,
  'kiss' => AtchaIcons.boardKiss,
  'hand' => AtchaIcons.boardHand,
  'eye' => AtchaIcons.boardEye,
  'moon' => AtchaIcons.boardSparkle,
  'star' => AtchaIcons.boardSparkle,
  'wine' => AtchaIcons.boardWine,
  'dice' => AtchaIcons.boardDice,
  'swap' => AtchaIcons.boardSwap,
  'back' => AtchaIcons.boardBack,
  'forward' => AtchaIcons.boardForward,
  'again' => AtchaIcons.boardAgain,
  'cards' => AtchaIcons.boardCards,
  'rest' => AtchaIcons.boardRest,
  'lock' => AtchaIcons.boardLock,
  'gift' => AtchaIcons.boardCrown,
  'music' => AtchaIcons.boardMusic,
  'feather' => AtchaIcons.boardFeather,
  'crown' => AtchaIcons.boardCrown,
  _ => AtchaIcons.boardFlame,
};

/// The board: velvet ground, gold rule, 40 squares, the centre with the title
/// and the two scores, and the two tokens at [tokens] (square per seat; a
/// moving token is drawn where the animation has it).
class BoardView extends StatelessWidget {
  const BoardView({
    super.key,
    required this.size,
    required this.content,
    required this.tokens,
    required this.faces,
    required this.turn,
    required this.highlight,
    required this.center,
    this.onSquare,
  });

  final double size;
  final BoardContent content;

  /// Square per seat (`a`, `b`).
  final Map<String, int> tokens;

  /// The token face per seat.
  final Map<String, Widget> faces;
  final String? turn;

  /// The square the current event is about.
  final int? highlight;
  final Widget center;
  final ValueChanged<BoardSquare>? onSquare;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final unit = size / BoardGeometry.units;
    final gold = at.hue(AtHue.saffron).deep;
    return SizedBox.square(
      dimension: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(unit * 0.5),
                gradient: RadialGradient(
                  colors: [at.wine2, at.wine0],
                  radius: 0.9,
                ),
                border: Border.all(
                  color: gold.withValues(alpha: .7),
                  width: unit * 0.06,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: .45),
                    blurRadius: unit * 0.8,
                    offset: Offset(0, unit * 0.2),
                  ),
                ],
              ),
            ),
          ),
          Positioned.fromRect(
            rect: Rect.fromLTWH(2 * unit, 2 * unit, 9 * unit, 9 * unit),
            child: center,
          ),
          for (final s in content.squares)
            Positioned.fromRect(
              rect: BoardGeometry.square(s.idx, unit).deflate(unit * 0.035),
              child: BoardTile(
                square: s,
                unit: unit,
                lit: highlight == s.idx,
                onTap: onSquare == null ? null : () => onSquare!(s),
              ),
            ),
          for (final seat in const ['a', 'b'])
            if (tokens[seat] case final idx?) _token(seat, idx, unit),
        ],
      ),
    );
  }

  Widget _token(String seat, int idx, double unit) {
    final r = BoardGeometry.square(idx, unit);
    final both = tokens['a'] == tokens['b'];
    final d = unit * 0.78;
    final shift = both ? (seat == 'a' ? -d * 0.32 : d * 0.32) : 0.0;
    final c = r.center + Offset(shift, shift * 0.4);
    return AnimatedPositioned(
      key: ValueKey('board-token-$seat'),
      duration: const Duration(milliseconds: 170),
      curve: Curves.easeOutBack,
      left: c.dx - d / 2,
      top: c.dy - d / 2 - unit * 0.12,
      width: d,
      height: d,
      child: AnimatedScale(
        duration: const Duration(milliseconds: 250),
        scale: turn == seat ? 1.12 : 0.92,
        child: faces[seat] ?? const SizedBox.shrink(),
      ),
    );
  }
}

/// A square: a felt tile with its hue band, its glyph and its short title;
/// a corner is bigger and gilded.
class BoardTile extends StatelessWidget {
  const BoardTile({
    super.key,
    required this.square,
    required this.unit,
    this.lit = false,
    this.onTap,
  });

  final BoardSquare square;
  final double unit;
  final bool lit;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final hue = at.hue(boardHue(square.hue));
    final gold = at.hue(AtHue.saffron).deep;
    // the top and bottom rows are tall tiles, the two sides wide ones
    final tall = square.idx % 20 > 0 && square.idx % 20 < 10;
    final band = BoxDecoration(
      color: hue.deep,
      borderRadius: BorderRadius.circular(unit * 0.08),
    );
    final glyph = Icon(
      boardIcon(square.icon),
      size: unit * (square.corner ? 0.62 : 0.4),
      color: square.corner ? gold : hue.paper,
    );
    final title = Text(
      square.title,
      textAlign: TextAlign.center,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: unit * (square.corner ? 0.2 : 0.155),
        height: 1.1,
        fontWeight: FontWeight.w700,
        color: at.ivory,
        letterSpacing: 0.1,
      ),
    );
    return Semantics(
      button: onTap != null,
      label: '${square.idx}. ${square.title}',
      excludeSemantics: true,
      child: GestureDetector(
        key: ValueKey('board-square-${square.idx}'),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          decoration: BoxDecoration(
            color: lit ? Color.lerp(at.felt, hue.deep, 0.35) : at.felt,
            borderRadius: BorderRadius.circular(
              unit * (square.corner ? 0.22 : 0.1),
            ),
            border: Border.all(
              color: lit
                  ? gold
                  : (square.corner ? gold.withValues(alpha: .6) : at.rule),
              width: lit ? unit * 0.05 : unit * 0.02,
            ),
            boxShadow: lit
                ? [
                    BoxShadow(
                      color: gold.withValues(alpha: .45),
                      blurRadius: unit * 0.35,
                    ),
                  ]
                : null,
          ),
          padding: EdgeInsets.all(unit * 0.06),
          child: square.corner
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    glyph,
                    SizedBox(height: unit * 0.08),
                    title,
                  ],
                )
              : tall
              ? Row(
                  children: [
                    Container(width: unit * 0.14, decoration: band),
                    SizedBox(width: unit * 0.05),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          glyph,
                          SizedBox(height: unit * 0.06),
                          title,
                        ],
                      ),
                    ),
                  ],
                )
              : Row(
                  children: [
                    Container(width: unit * 0.14, decoration: band),
                    SizedBox(width: unit * 0.1),
                    glyph,
                    SizedBox(width: unit * 0.08),
                    Expanded(child: title),
                  ],
                ),
        ),
      ),
    );
  }
}

/// The centre of the board: the title in gold serif over a warm glow, the two
/// scores against the target and the decks.
class BoardCenter extends StatelessWidget {
  const BoardCenter({
    super.key,
    required this.unit,
    required this.names,
    required this.alev,
    required this.target,
    required this.turn,
  });

  final double unit;
  final Map<String, String> names;
  final Map<String, int> alev;
  final int target;
  final String? turn;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final gold = at.hue(AtHue.saffron).deep;
    Widget score(String seat) {
      final v = alev[seat] ?? 0;
      final on = turn == seat;
      return Column(
        children: [
          Text(
            names[seat] ?? seat.toUpperCase(),
            style: TextStyle(
              fontSize: unit * 0.3,
              color: on ? gold : at.ivory2,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: unit * 0.08),
          SizedBox(
            width: unit * 2.6,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(unit),
              child: LinearProgressIndicator(
                value: (v / target).clamp(0, 1),
                minHeight: unit * 0.14,
                backgroundColor: at.ivory.withValues(alpha: .12),
                color: at.hue(AtHue.coral).deep,
              ),
            ),
          ),
          SizedBox(height: unit * 0.06),
          Text(
            '$v / $target',
            style: TextStyle(fontSize: unit * 0.24, color: at.ivory2),
          ),
        ],
      );
    }

    return Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _GlowPainter(color: at.hue(AtHue.coral).deep),
          ),
        ),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(AtchaIcons.boardFlame, size: unit * 0.8, color: gold),
            SizedBox(height: unit * 0.1),
            Text(
              'Ateş Yolu',
              style: AtType.lead.copyWith(
                fontSize: unit * 0.9,
                color: at.ivory,
                height: 1,
              ),
            ),
            SizedBox(height: unit * 0.12),
            Text(
              '18+',
              style: TextStyle(
                fontSize: unit * 0.26,
                color: gold,
                letterSpacing: unit * 0.04,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: unit * 0.7),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [score('a'), score('b')],
            ),
          ],
        ),
      ],
    );
  }
}

class _GlowPainter extends CustomPainter {
  _GlowPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    canvas.drawCircle(
      c,
      size.shortestSide * 0.42,
      Paint()
        ..shader =
            RadialGradient(
              colors: [
                color.withValues(alpha: .38),
                color.withValues(alpha: 0),
              ],
            ).createShader(
              Rect.fromCircle(center: c, radius: size.shortestSide * 0.42),
            ),
    );
    // a fine gold ring of small diamonds
    final p = Paint()..color = color.withValues(alpha: .25);
    for (var i = 0; i < 36; i++) {
      final a = i * math.pi / 18;
      final o = c + Offset(math.cos(a), math.sin(a)) * size.shortestSide * 0.46;
      canvas.drawCircle(o, size.shortestSide * 0.006, p);
    }
  }

  @override
  bool shouldRepaint(_GlowPainter old) => old.color != color;
}
