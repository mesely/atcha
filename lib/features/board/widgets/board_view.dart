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

  /// The four corners.
  final bool special;
}

AtHue deckHue(String? deck) => switch (deck) {
  'ates' => AtHue.coral,
  'soru' => AtHue.lav,
  'cesaret' => AtHue.cini,
  'poz' => AtHue.rose,
  'task' => AtHue.saffron,
  _ => AtHue.saffron,
};

IconData deckIcon(String? deck) => switch (deck) {
  'ates' => AtchaIcons.boardFlame,
  'soru' => AtchaIcons.ask,
  'cesaret' => AtchaIcons.spontaneous,
  'poz' => AtchaIcons.boardKiss,
  'task' => AtchaIcons.boardHand,
  _ => AtchaIcons.boardCrown,
};

/// Colour semantics: each deck its own colour, the board's own dares gold,
/// the moves sage, the corners their own (Başlangıç gold, Kafes and its gate
/// red, the rest corner kraft).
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

/// The word printed on a square: what it is, in capitals.
String squareLabel(BuildContext context, BoardSquare s) {
  final l10n = context.l10n;
  return switch (s.kind) {
    'start' => l10n.boardTileStart,
    'cage' => l10n.boardTileCage,
    'rest' => l10n.boardTileRest,
    'gocage' => l10n.boardTileGoCage,
    'deck' => switch (s.deck) {
      'ates' => l10n.boardTileAtes,
      'soru' => l10n.boardTileSoru,
      'cesaret' => l10n.boardTileCesaret,
      _ => l10n.boardTilePoz,
    },
    'task' => l10n.boardTileTask,
    'again' => l10n.boardTileAgain,
    'swap' => l10n.boardTileSwap,
    'back' => l10n.boardTileBack(s.steps ?? 1),
    _ => l10n.boardTileForward(s.steps ?? 1),
  };
}

/// The board: a square of cream card with forty squares around its edge, as
/// on a classic property board; the title, the four decks and the dice in
/// the middle; the two tokens on top. A square says what it is by its colour
/// band, its glyph and its word; a tap shows it in full.
class CompactBoard extends StatelessWidget {
  const CompactBoard({
    super.key,
    required this.content,
    required this.tokens,
    required this.faces,
    required this.turn,
    required this.highlight,
    this.layout = const BoardLayout(),
    this.middle,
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

  /// What the middle shows instead of the decks (the dice being thrown).
  final Widget? middle;
  final ValueChanged<BoardSquare>? onSquare;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final at = context.at;
      final side = layout.fit(c.biggest);
      final mid = layout.middle(side);
      return Center(
        child: Container(
          key: const ValueKey('board-compact'),
          width: side,
          height: side,
          decoration: BoxDecoration(
            color: at.paper,
            borderRadius: BorderRadius.circular(6),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: .45),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fromRect(
                rect: mid,
                child: _Middle(side: mid.width, child: middle),
              ),
              for (final s in content.squares)
                Positioned.fromRect(
                  rect: layout.rect(s.idx, side),
                  child: BoardCell(
                    square: s,
                    side: layout.sideOf(s.idx),
                    lit: highlight == s.idx,
                    onTap: onSquare == null ? null : () => onSquare!(s),
                  ),
                ),
              // the frame: one rule around the board and one around the middle
              IgnorePointer(
                child: SizedBox.square(
                  dimension: side,
                  child: CustomPaint(
                    painter: _FramePainter(
                      inner: mid,
                      color: at.ink.withValues(alpha: .55),
                    ),
                  ),
                ),
              ),
              for (final seat in const ['a', 'b'])
                if (tokens[seat] case final idx?)
                  BoardToken(
                    key: ValueKey('board-token-$seat'),
                    rect: layout.rect(idx, side),
                    unit: layout.unit(side),
                    square: idx,
                    side: layout.isCorner(idx) ? null : layout.sideOf(idx),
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

class _FramePainter extends CustomPainter {
  _FramePainter({required this.inner, required this.color});
  final Rect inner;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        (Offset.zero & size).deflate(0.6),
        const Radius.circular(6),
      ),
      p,
    );
    canvas.drawRect(inner, p);
  }

  @override
  bool shouldRepaint(_FramePainter old) =>
      old.inner != inner || old.color != color;
}

/// The middle of the board: the name, the four decks face down (what each
/// colour on the board draws), or the dice while they are thrown.
class _Middle extends StatelessWidget {
  const _Middle({required this.side, this.child});
  final double side;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final l10n = context.l10n;
    final nar = at.hue(AtHue.nar).deep;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          colors: [at.paper, Color.lerp(at.paper, at.paper2, 0.7)!],
          radius: 0.9,
        ),
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        child:
            child ??
            Column(
              key: const ValueKey('board-middle'),
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  AtchaIcons.fillOf(AtchaIcons.boardFlame),
                  size: side * 0.1,
                  color: at.hue(AtHue.coral).deep,
                ),
                Text(
                  l10n.boardTitle,
                  style: AtType.h2.copyWith(
                    color: nar,
                    fontSize: side * 0.13,
                    height: 1.05,
                  ),
                ),
                SizedBox(height: side * 0.07),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (final (deck, label) in [
                      ('ates', l10n.boardTileAtes),
                      ('soru', l10n.boardTileSoru),
                      ('cesaret', l10n.boardTileCesaret),
                      ('poz', l10n.boardTilePoz),
                    ])
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: side * 0.018),
                        child: _DeckPile(
                          deck: deck,
                          label: label,
                          w: side * 0.17,
                        ),
                      ),
                  ],
                ),
              ],
            ),
      ),
    );
  }
}

/// A deck lying face down: a few cards stacked, the deck's colour and mark.
class _DeckPile extends StatelessWidget {
  const _DeckPile({required this.deck, required this.label, required this.w});
  final String deck;
  final String label;
  final double w;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final h = at.hue(deckHue(deck));
    final cardH = w * 1.38;
    Widget card(double dx, double dy, {bool top = false}) => Positioned(
      left: dx,
      top: dy,
      child: Container(
        width: w,
        height: cardH,
        decoration: BoxDecoration(
          color: top ? h.deep : Color.lerp(h.deep, at.ink, 0.25),
          borderRadius: BorderRadius.circular(w * 0.12),
          border: Border.all(color: at.paper, width: 1.2),
          boxShadow: top
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: .25),
                    blurRadius: 3,
                    offset: const Offset(0, 1.5),
                  ),
                ]
              : null,
        ),
        child: top
            ? Center(
                child: Container(
                  width: w * 0.66,
                  height: w * 0.66,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: at.paper.withValues(alpha: .8)),
                  ),
                  child: Icon(
                    AtchaIcons.fillOf(deckIcon(deck)),
                    size: w * 0.38,
                    color: at.paper,
                  ),
                ),
              )
            : null,
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: w + 4,
          height: cardH + 4,
          child: Stack(
            children: [card(4, 4), card(2, 2), card(0, 0, top: true)],
          ),
        ),
        const SizedBox(height: 4),
        SizedBox(
          width: w * 1.25,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: TextStyle(
                fontSize: math.max(8, w * 0.22),
                fontWeight: FontWeight.w800,
                letterSpacing: 0.4,
                color: Color.lerp(h.deep, at.ink, 0.4),
                height: 1,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A square on the board: a colour band on the side facing the middle, the
/// glyph and the word of what it is; the corners bigger, in their own colour.
class BoardCell extends StatelessWidget {
  const BoardCell({
    super.key,
    required this.square,
    required this.side,
    this.lit = false,
    this.onTap,
  });

  final BoardSquare square;
  final BoardSide side;
  final bool lit;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final look = squareLook(square);
    final hue = at.hue(look.hue);
    final label = squareLabel(context, square);
    return Semantics(
      button: onTap != null,
      label: '${square.idx}. ${square.title}',
      excludeSemantics: true,
      child: GestureDetector(
        key: ValueKey('board-square-${square.idx}'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: LayoutBuilder(
          builder: (context, c) {
            final w = c.maxWidth;
            final h = c.maxHeight;
            final short = math.min(w, h);
            final rule = at.ink.withValues(alpha: .4);
            Widget word(double size) => FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  fontSize: size,
                  height: 1,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.2,
                  color: at.ink,
                ),
              ),
            );
            final Widget body;
            if (look.special) {
              body = Container(
                color: Color.lerp(at.paper, hue.deep, 0.2),
                padding: EdgeInsets.all(short * 0.06),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      AtchaIcons.fillOf(look.icon),
                      size: short * 0.42,
                      color: hue.deep,
                    ),
                    SizedBox(height: short * 0.05),
                    word(math.max(7, short * 0.17)),
                  ],
                ),
              );
            } else {
              final band = math.max(w, h) * 0.24;
              final glyph = Icon(
                AtchaIcons.fillOf(look.icon),
                size: short * 0.5,
                color: square.kind == 'deck' ? hue.deep : at.ink2,
              );
              final face = Padding(
                padding: EdgeInsets.all(short * 0.06),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    glyph,
                    SizedBox(height: short * 0.06),
                    word(math.max(6.5, short * 0.24)),
                  ],
                ),
              );
              final strip = Container(
                color: hue.deep,
                width: side == BoardSide.left || side == BoardSide.right
                    ? band
                    : null,
                height: side == BoardSide.top || side == BoardSide.bottom
                    ? band
                    : null,
              );
              body = switch (side) {
                BoardSide.bottom => Column(
                  children: [
                    strip,
                    Expanded(child: face),
                  ],
                ),
                BoardSide.top => Column(
                  children: [
                    Expanded(child: face),
                    strip,
                  ],
                ),
                BoardSide.left => Row(
                  children: [
                    Expanded(child: face),
                    strip,
                  ],
                ),
                BoardSide.right => Row(
                  children: [
                    strip,
                    Expanded(child: face),
                  ],
                ),
              };
            }
            return AnimatedContainer(
              duration: const Duration(milliseconds: 240),
              foregroundDecoration: BoxDecoration(
                border: Border.all(
                  color: lit ? at.hue(AtHue.saffron).deep : rule,
                  width: lit ? 2.5 : 0.5,
                ),
              ),
              decoration: BoxDecoration(
                color: at.paper,
                boxShadow: lit
                    ? [
                        BoxShadow(
                          color: at
                              .hue(AtHue.saffron)
                              .deep
                              .withValues(alpha: .55),
                          blurRadius: 10,
                        ),
                      ]
                    : null,
              ),
              child: body,
            );
          },
        ),
      ),
    );
  }
}

/// A token: the player's face, round and never stretched, hopping from
/// square to square (a short arc on each move); a little bigger and ringed in
/// gold when it is their turn.
class BoardToken extends StatefulWidget {
  const BoardToken({
    super.key,
    required this.rect,
    required this.unit,
    required this.square,
    required this.side,
    required this.offset,
    required this.active,
    required this.child,
  });

  final Rect rect;

  /// A square's width along its side (the token's scale).
  final double unit;
  final int square;

  /// The side the square is on (null on a corner).
  final BoardSide? side;

  /// -1 / 1 when both tokens share a square, else 0.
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
    final u = widget.unit;
    final d = u * (widget.active ? 0.98 : 0.84);
    // two tokens on one square sit apart across the square's depth
    final o = widget.offset * r.longestSide * 0.22;
    final shift = switch (widget.side) {
      BoardSide.bottom || BoardSide.top => Offset(0, o),
      BoardSide.left || BoardSide.right => Offset(o, 0),
      null => Offset(o, o),
    };
    final c = r.center + shift;
    final ring = widget.active
        ? context.at.hue(AtHue.saffron).deep
        : context.at.paper;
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
          builder: (context, child) => Transform.translate(
            // up and down in one arc; the face keeps its shape
            offset: Offset(0, -math.sin(_hop.value * math.pi) * u * 0.6),
            child: child,
          ),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 240),
            padding: EdgeInsets.all(widget.active ? 2.5 : 1.5),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: ring,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: .5),
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: ClipOval(
              child: SizedBox.expand(
                child: FittedBox(fit: BoxFit.cover, child: widget.child),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
