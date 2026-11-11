import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../design/design.dart';
import '../board_data.dart';
import '../board_layout.dart';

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
  'heart' || 'kiss' => AtchaIcons.boardKiss,
  'hand' => AtchaIcons.boardHand,
  'eye' => AtchaIcons.boardEye,
  'moon' || 'star' => AtchaIcons.boardSparkle,
  'wine' => AtchaIcons.boardWine,
  'dice' => AtchaIcons.boardDice,
  'swap' => AtchaIcons.boardSwap,
  'back' => AtchaIcons.boardBack,
  'forward' => AtchaIcons.boardForward,
  'again' => AtchaIcons.boardAgain,
  'cards' => AtchaIcons.boardCards,
  'rest' => AtchaIcons.boardRest,
  'lock' => AtchaIcons.boardLock,
  'gift' || 'crown' => AtchaIcons.boardCrown,
  'music' => AtchaIcons.boardMusic,
  'feather' => AtchaIcons.boardFeather,
  _ => AtchaIcons.boardFlame,
};

/// The meaning of a square on the board, in one place: its colour and glyph
/// come from what it does (a deck, a dare, a move, a corner), so the same
/// kind always looks the same.
@immutable
class SquareLook {
  const SquareLook(this.hue, this.icon, {this.special = false});
  final AtHue hue;
  final IconData icon;

  /// The four corners: tinted, so the board has its landmarks.
  final bool special;
}

AtHue deckHue(String? deck) => switch (deck) {
  'ates' => AtHue.coral,
  'soru' => AtHue.lav,
  'cesaret' => AtHue.cini,
  'poz' => AtHue.rose,
  _ => AtHue.saffron,
};

IconData deckIcon(String? deck) => switch (deck) {
  'ates' => AtchaIcons.boardFlame,
  'soru' => AtchaIcons.ask,
  'cesaret' => AtchaIcons.spontaneous,
  'poz' => AtchaIcons.boardKiss,
  _ => AtchaIcons.boardCrown,
};

/// Colour semantics: each deck its own colour (and its squares drawn as small
/// cards), the board's own dares neutral ivory, the moves sage, the corners
/// tinted (Başlangıç gold, Kafes and its gate red, the rest corner kraft).
SquareLook squareLook(BoardSquare s) => switch (s.kind) {
  'start' => const SquareLook(
    AtHue.saffron,
    AtchaIcons.boardSparkle,
    special: true,
  ),
  'cage' => const SquareLook(AtHue.nar, AtchaIcons.boardLock, special: true),
  'gocage' => const SquareLook(AtHue.nar, AtchaIcons.boardLock, special: true),
  'rest' => const SquareLook(AtHue.kraft, AtchaIcons.boardRest, special: true),
  'deck' => SquareLook(deckHue(s.deck), deckIcon(s.deck)),
  'task' => SquareLook(AtHue.saffron, boardIcon(s.icon)),
  'again' => const SquareLook(AtHue.sage, AtchaIcons.boardAgain),
  'swap' => const SquareLook(AtHue.sage, AtchaIcons.boardSwap),
  'back' => const SquareLook(AtHue.sage, AtchaIcons.boardBack),
  _ => const SquareLook(AtHue.sage, AtchaIcons.boardForward),
};

/// The board: forty squares on a serpentine that fits the screen, the path
/// drawn under them, the two tokens on top. Square texts are not on the board
/// (a tap shows a square in full); the board shows where you are, where you
/// go and whose turn it is.
class CompactBoard extends StatelessWidget {
  const CompactBoard({
    super.key,
    required this.content,
    required this.tokens,
    required this.faces,
    required this.turn,
    required this.highlight,
    this.layout = const BoardLayout(),
    this.onSquare,
  });

  final BoardContent content;

  /// Square per seat (`a`, `b`) as drawn now (a moving token included).
  final Map<String, int> tokens;
  final Map<String, Widget> faces;
  final String? turn;

  /// The square the current event is about.
  final int? highlight;
  final BoardLayout layout;
  final ValueChanged<BoardSquare>? onSquare;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final fit = layout.fit(c.biggest);
      final cell = fit.cell;
      final gap = fit.gap;
      return Center(
        child: SizedBox.fromSize(
          key: const ValueKey('board-compact'),
          size: fit.size,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: BoardPathPainter(
                    points: layout.path(cell, gap),
                    railX: cell * BoardLayout.railRatio * 0.45,
                    color: context.at.ivory.withValues(alpha: .16),
                    accent: context.at
                        .hue(AtHue.saffron)
                        .deep
                        .withValues(alpha: .7),
                    cell: cell,
                  ),
                ),
              ),
              for (final s in content.squares)
                Positioned.fromRect(
                  rect: layout.rect(s.idx, cell, gap),
                  child: BoardCell(
                    square: s,
                    size: cell,
                    lit: highlight == s.idx,
                    onTap: onSquare == null ? null : () => onSquare!(s),
                  ),
                ),
              for (final seat in const ['a', 'b'])
                if (tokens[seat] case final idx?)
                  BoardToken(
                    key: ValueKey('board-token-$seat'),
                    rect: layout.rect(idx, cell, gap),
                    square: idx,
                    offset: tokens['a'] == tokens['b']
                        ? (seat == 'a' ? -1 : 1)
                        : 0,
                    active: turn == seat,
                    child: faces[seat] ?? const SizedBox.shrink(),
                  ),
            ],
          ),
        ),
      );
    },
  );
}

/// The path: a soft dotted line through the squares in order, a gold
/// chevron where a row turns, and the rail back to the start on the left.
class BoardPathPainter extends CustomPainter {
  BoardPathPainter({
    required this.points,
    required this.railX,
    required this.color,
    required this.accent,
    required this.cell,
  });

  final List<Offset> points;
  final double railX;
  final Color color;
  final Color accent;
  final double cell;

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = color
      ..strokeWidth = math.max(1.5, cell * 0.04)
      ..strokeCap = StrokeCap.round;
    void dotted(Offset a, Offset b) {
      final d = (b - a).distance;
      final step = cell * 0.14;
      for (var t = 0.0; t < d; t += step * 2) {
        final p = a + (b - a) * (t / d);
        final q = a + (b - a) * (math.min(t + step, d) / d);
        canvas.drawLine(p, q, line);
      }
    }

    for (var i = 0; i + 1 < points.length; i++) {
      dotted(points[i], points[i + 1]);
    }
    // the way back: from the last square to the rail, down, into the start
    final last = points.last;
    final first = points.first;
    dotted(last, Offset(railX, last.dy));
    dotted(Offset(railX, last.dy), Offset(railX, first.dy));
    dotted(Offset(railX, first.dy), first);
    final arrow = Paint()
      ..color = accent
      ..strokeWidth = math.max(1.5, cell * 0.045)
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final mid = Offset(railX, (last.dy + first.dy) / 2);
    final h = cell * 0.12;
    canvas.drawPath(
      Path()
        ..moveTo(mid.dx - h, mid.dy - h)
        ..lineTo(mid.dx, mid.dy)
        ..lineTo(mid.dx + h, mid.dy - h),
      arrow,
    );
  }

  @override
  bool shouldRepaint(BoardPathPainter old) =>
      old.cell != cell ||
      old.color != color ||
      old.points.length != points.length;
}

/// A square on the board: its number, its glyph in the colour of its kind;
/// the corners tinted. One quiet ring when it is the square in play.
class BoardCell extends StatelessWidget {
  const BoardCell({
    super.key,
    required this.square,
    required this.size,
    this.lit = false,
    this.onTap,
  });

  final BoardSquare square;
  final double size;
  final bool lit;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final look = squareLook(square);
    final hue = at.hue(look.hue);
    final radius = BorderRadius.circular(size * 0.22);
    return Semantics(
      button: onTap != null,
      label: '${square.idx}. ${square.title}',
      excludeSemantics: true,
      child: GestureDetector(
        key: ValueKey('board-square-${square.idx}'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOut,
          decoration: BoxDecoration(
            color: look.special ? Color.lerp(at.felt, hue.deep, 0.42) : at.felt,
            borderRadius: radius,
            border: Border.all(
              color: lit ? at.hue(AtHue.saffron).deep : at.rule,
              width: lit ? math.max(2, size * 0.045) : 1,
            ),
            boxShadow: lit
                ? [
                    BoxShadow(
                      color: at.hue(AtHue.saffron).deep.withValues(alpha: .4),
                      blurRadius: size * 0.25,
                    ),
                  ]
                : null,
          ),
          child: Stack(
            children: [
              Positioned(
                left: size * 0.1,
                top: size * 0.07,
                child: Text(
                  '${square.idx}',
                  style: TextStyle(
                    fontSize: math.max(9, size * 0.15),
                    height: 1,
                    fontWeight: FontWeight.w600,
                    color: look.special ? at.ivory : at.ivory3,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              Center(
                child: Padding(
                  padding: EdgeInsets.only(top: size * 0.08),
                  child: square.kind == 'deck'
                      // a deck square is a small card of its deck
                      ? Transform.rotate(
                          angle: -0.08,
                          child: Container(
                            width: size * 0.4,
                            height: size * 0.54,
                            decoration: BoxDecoration(
                              color: hue.deep,
                              borderRadius: BorderRadius.circular(size * 0.07),
                              border: Border.all(
                                color: at.paper.withValues(alpha: .7),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: .3),
                                  blurRadius: 3,
                                  offset: const Offset(0, 1.5),
                                ),
                              ],
                            ),
                            child: Icon(
                              look.icon,
                              size: size * 0.24,
                              color: at.paper,
                            ),
                          ),
                        )
                      : Icon(
                          look.icon,
                          size: size * (look.special ? 0.42 : 0.34),
                          color: look.special
                              ? at.ivory
                              : square.kind == 'task'
                              ? at.ivory
                              : hue.paper,
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A token: the player's face, hopping from square to square (a short arc on
/// each move), a little bigger and ringed in gold when it is their turn.
class BoardToken extends StatefulWidget {
  const BoardToken({
    super.key,
    required this.rect,
    required this.square,
    required this.offset,
    required this.active,
    required this.child,
  });

  final Rect rect;
  final int square;

  /// -1 / 1 when both tokens share a square (side by side), else 0.
  final int offset;
  final bool active;
  final Widget child;

  @override
  State<BoardToken> createState() => _BoardTokenState();
}

class _BoardTokenState extends State<BoardToken>
    with SingleTickerProviderStateMixin {
  late final AnimationController _hop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 210),
  );

  @override
  void didUpdateWidget(BoardToken old) {
    super.didUpdateWidget(old);
    if (old.square != widget.square &&
        !MediaQuery.disableAnimationsOf(context)) {
      _hop.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _hop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.rect;
    final d = r.width * (widget.active ? 0.62 : 0.52);
    final c = r.center + Offset(widget.offset * r.width * 0.2, r.height * 0.06);
    return AnimatedPositioned(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      left: c.dx - d / 2,
      top: c.dy - d / 2,
      width: d,
      height: d,
      // a tap goes through to the square under the token
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _hop,
          builder: (context, child) {
            final t = _hop.value;
            // up and down in one arc, a little squash on landing
            final lift = math.sin(t * math.pi) * r.height * 0.28;
            final squash = t > 0.85 ? 1 - (t - 0.85) * 0.6 : 1.0;
            return Transform.translate(
              offset: Offset(0, -lift),
              child: Transform.scale(
                scaleX: 2 - squash,
                scaleY: squash,
                child: child,
              ),
            );
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 240),
            padding: EdgeInsets.all(widget.active ? 2.5 : 1.5),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: widget.active
                  ? context.at.hue(AtHue.saffron).deep
                  : context.at.wine0,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: .45),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: ClipOval(child: FittedBox(child: widget.child)),
          ),
        ),
      ),
    );
  }
}
