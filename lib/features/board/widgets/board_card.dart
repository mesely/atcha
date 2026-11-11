import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../design/design.dart';
import '../board_data.dart';
import 'board_view.dart';

/// What the square's event shows, derived once from the server's event and the
/// content (no widget logic in here): the card's kind, colour, glyph, texts and
/// which choices the player has.
@immutable
class BoardEventView {
  const BoardEventView({
    required this.kind,
    required this.hue,
    required this.icon,
    required this.eyebrow,
    required this.body,
    this.title,
    this.alt,
    this.sip,
    this.minutes,
    this.alev = 0,
    this.scored = false,
    this.faceDown = false,
    this.canRedraw = false,
    this.canSurprise = false,
    this.note,
  });

  factory BoardEventView.of(
    BuildContext context,
    BoardGame game,
    BoardContent content, {
    required String active,
    required String partner,
  }) {
    final l10n = context.l10n;
    String fill(String t) => boardText(t, active: active, partner: partner);
    final e = game.event;
    final kind = e['kind'] as String? ?? '';
    final squareIdx = (e['square'] as num?)?.toInt();
    final square = squareIdx == null ? null : content.squares[squareIdx];
    final via = (e['via'] as Map?)?.cast<String, Object?>();
    final bonus = (e['start_bonus'] as num?)?.toInt() ?? 0;
    final notes = <String>[
      if (via != null)
        via['kind'] == 'back'
            ? l10n.boardMovedBack((via['steps'] as num?)?.toInt() ?? 0)
            : l10n.boardMovedForward((via['steps'] as num?)?.toInt() ?? 0),
      if (bonus > 0) l10n.boardStartBonus(bonus),
    ];
    final note = notes.isEmpty ? null : notes.join(' · ');
    final alev = (e['alev'] as num?)?.toInt() ?? 0;
    switch (kind) {
      case 'card':
        final deck = e['deck'] as String?;
        final card = content.cards[e['card']];
        return BoardEventView(
          kind: 'card:$deck',
          hue: deckHue(deck),
          icon: deckIcon(deck),
          eyebrow: e['surprise'] == true
              ? l10n.boardSurpriseEyebrow
              : switch (deck) {
                  'ates' => l10n.boardDeckAtes,
                  'soru' => l10n.boardDeckSoru,
                  'cesaret' => l10n.boardDeckCesaret,
                  _ => l10n.boardDeckPoz,
                },
          title: card?.name,
          body: card == null ? '' : fill(card.text),
          alt: card?.alt == null ? null : fill(card!.alt!),
          sip: deck == 'cesaret' ? card?.sip : null,
          minutes: card?.minutes,
          alev: alev,
          scored: true,
          faceDown: true,
          canRedraw: e['redrawn'] != true,
          note: note,
        );
      case 'task':
        return BoardEventView(
          kind: 'task',
          hue: AtHue.saffron,
          icon: square == null ? AtchaIcons.boardFlame : boardIcon(square.icon),
          eyebrow: square?.title ?? '',
          body: square == null ? '' : fill(square.text),
          alev: alev,
          scored: true,
          canSurprise: true,
          note: note,
        );
      case 'cage_wait':
        return BoardEventView(
          kind: kind,
          hue: AtHue.kraft,
          icon: AtchaIcons.boardLock,
          eyebrow: l10n.boardCage,
          body: l10n.boardCageWait(active),
        );
      case 'first':
        return BoardEventView(
          kind: kind,
          hue: AtHue.saffron,
          icon: AtchaIcons.boardDice,
          eyebrow: l10n.boardFirstEyebrow,
          body: l10n.boardFirst(active),
        );
      default:
        final look = square == null ? null : squareLook(square);
        return BoardEventView(
          kind: kind,
          hue: look?.hue ?? AtHue.kraft,
          icon: look?.icon ?? AtchaIcons.boardSparkle,
          eyebrow: square?.title ?? '',
          body: square == null ? '' : fill(square.text),
          note: note,
        );
    }
  }

  final String kind;
  final AtHue hue;
  final IconData icon;
  final String eyebrow;
  final String? title;
  final String body;
  final String? alt;
  final int? sip;
  final int? minutes;
  final int alev;

  /// Points are at stake (a dare or a card): Yaptık / Pas, not just Devam.
  final bool scored;

  /// A deck card arrives face down and turns over on a tap.
  final bool faceDown;
  final bool canRedraw;

  /// A dare square can be traded for a face-down Ateş card (once).
  final bool canSurprise;
  final String? note;

  bool get cesaret => alt != null;
}

/// The back of a card: the deck's colour, a fine lattice, the deck's mark in a
/// ring and the game's name. Drawn, not a picture: crisp at any size.
class BoardCardBack extends StatelessWidget {
  const BoardCardBack({
    super.key,
    required this.hue,
    required this.icon,
    this.label,
  });

  final AtHue hue;
  final IconData icon;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final h = at.hue(hue);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: h.deep,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: at.paper.withValues(alpha: .65), width: 1.5),
      ),
      child: CustomPaint(
        painter: _LatticePainter(color: at.paper.withValues(alpha: .1)),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: at.paper.withValues(alpha: .7),
                    width: 1.5,
                  ),
                ),
                child: Icon(icon, size: 34, color: at.paper),
              ),
              const SizedBox(height: 12),
              Text(
                'Ateş Yolu',
                style: AtType.lead.copyWith(color: at.paper, fontSize: 20),
              ),
              if (label != null) ...[
                const SizedBox(height: 4),
                Text(
                  label!,
                  style: AtType.cap.copyWith(
                    color: at.paper.withValues(alpha: .8),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _LatticePainter extends CustomPainter {
  _LatticePainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 1;
    const step = 18.0;
    canvas.save();
    canvas.clipRRect(
      RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(20)),
    );
    for (var x = -size.height; x < size.width + size.height; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x + size.height, size.height), p);
      canvas.drawLine(Offset(x + size.height, 0), Offset(x, size.height), p);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_LatticePainter old) => old.color != color;
}

/// The face of a card: a band in the deck's colour (its mark, its name, the
/// points at stake), then the text with the hierarchy it needs: a position's
/// name, the dare, the time, the no-drink alternative.
class BoardCardFace extends StatelessWidget {
  const BoardCardFace({super.key, required this.view});

  final BoardEventView view;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final l10n = context.l10n;
    final h = at.hue(view.hue);
    return Container(
      key: const ValueKey('board-card'),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: at.paper,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .35),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            color: h.deep,
            padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
            child: Row(
              children: [
                Icon(view.icon, size: 18, color: at.wine0),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    view.eyebrow.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AtType.cap.copyWith(
                      color: at.wine0,
                      letterSpacing: 1.4,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (view.scored && view.alev > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: at.wine0.withValues(alpha: .14),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(AtchaIcons.boardFlame, size: 13, color: at.wine0),
                        const SizedBox(width: 3),
                        Text(
                          '${view.alev}',
                          style: AtType.cap.copyWith(
                            color: at.wine0,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (view.note != null) ...[
                  Text(
                    view.note!,
                    style: AtType.cap.copyWith(
                      color: h.ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                if (view.title != null) ...[
                  Text(
                    view.title!,
                    style: AtType.lead.copyWith(
                      color: at.ink,
                      fontSize: 24,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                Text(
                  view.body,
                  key: const ValueKey('board-card-text'),
                  style: AtType.body.copyWith(
                    color: at.ink,
                    height: 1.4,
                    fontSize: 16,
                  ),
                ),
                if (view.minutes case final m?) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(AtchaIcons.boardRest, size: 14, color: at.ink2),
                      const SizedBox(width: 4),
                      Text(
                        l10n.boardMinutes(m),
                        style: AtType.cap.copyWith(color: at.ink2),
                      ),
                    ],
                  ),
                ],
                if (view.alt != null) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: h.paper,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.boardAltLabel,
                          style: AtType.cap.copyWith(
                            color: h.ink,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          view.alt!,
                          style: AtType.small.copyWith(
                            color: at.ink,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The square's event as a card over the board: a deck card arrives face
/// down and turns over on a tap; the turn owner chooses (Yaptık; the no-drink
/// alternative or the sips; a surprise card instead of the square's dare;
/// another card, once; Pas, always); the partner sees the same card. The card
/// can be put aside to look at the board and opened again.
class BoardEventSheet extends StatefulWidget {
  const BoardEventSheet({
    super.key,
    required this.view,
    required this.mine,
    required this.active,
    required this.busy,
    required this.onResolve,
    required this.onMinimize,
    this.revealed = false,
    this.onRevealed,
  });

  /// Already turned over (it stays face up when put aside and opened again).
  final bool revealed;
  final VoidCallback? onRevealed;

  final BoardEventView view;
  final bool mine;
  final String active;
  final bool busy;
  final ValueChanged<String> onResolve;
  final VoidCallback onMinimize;

  @override
  State<BoardEventSheet> createState() => _BoardEventSheetState();
}

class _BoardEventSheetState extends State<BoardEventSheet>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flip = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 560),
  );
  late bool _faceUp = !widget.view.faceDown || widget.revealed;

  @override
  void initState() {
    super.initState();
    if (_faceUp) _flip.value = 1;
  }

  @override
  void didUpdateWidget(BoardEventSheet old) {
    super.didUpdateWidget(old);
    // a new card (another card, a surprise): face down again
    if (old.view.body != widget.view.body && widget.view.faceDown) {
      _faceUp = false;
      _flip.value = 0;
    }
  }

  @override
  void dispose() {
    _flip.dispose();
    super.dispose();
  }

  void _turn() {
    if (_faceUp) return;
    setState(() => _faceUp = true);
    widget.onRevealed?.call();
    unawaited(AtchaHaptics.medium());
    if (MediaQuery.disableAnimationsOf(context)) {
      _flip.value = 1;
    } else {
      unawaited(_flip.forward(from: 0));
    }
  }

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final l10n = context.l10n;
    final v = widget.view;
    final card = AnimatedBuilder(
      animation: _flip,
      builder: (context, _) {
        // anticipation (a small lift), the turn, a settle
        final t = Curves.easeInOutCubic.transform(_flip.value);
        final angle = t * math.pi;
        final lift = math.sin(t * math.pi) * 0.05;
        final front = angle > math.pi / 2;
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.0011)
            ..scaleByDouble(1 + lift, 1 + lift, 1, 1)
            ..rotateY(front ? angle - math.pi : angle),
          child: front
              ? BoardCardFace(view: v)
              : SizedBox(
                  height: 240,
                  child: GestureDetector(
                    key: const ValueKey('board-card-back'),
                    onTap: _turn,
                    child: BoardCardBack(
                      hue: v.hue,
                      icon: v.icon,
                      label: v.eyebrow,
                    ),
                  ),
                ),
        );
      },
    );

    final actions = <Widget>[];
    if (!_faceUp) {
      actions.add(
        AtButton(
          key: const ValueKey('board-flip'),
          kind: AtButtonKind.canvas,
          label: l10n.boardFlip,
          onPressed: _turn,
        ),
      );
    } else if (widget.mine && v.scored) {
      actions.add(
        AtButton(
          key: const ValueKey('board-done'),
          kind: AtButtonKind.canvas,
          label: l10n.boardDone,
          onPressed: widget.busy ? null : () => widget.onResolve('done'),
        ),
      );
      if (v.cesaret) {
        actions.addAll([
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: AtButton(
                  key: const ValueKey('board-alt'),
                  label: l10n.boardAlt,
                  kind: AtButtonKind.ghost,
                  small: true,
                  onPressed: widget.busy ? null : () => widget.onResolve('alt'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: AtButton(
                  key: const ValueKey('board-sip'),
                  label: l10n.boardSip(v.sip ?? 1),
                  kind: AtButtonKind.ghost,
                  small: true,
                  onPressed: widget.busy ? null : () => widget.onResolve('sip'),
                ),
              ),
            ],
          ),
        ]);
      }
      actions.add(
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: 20,
            children: [
              if (v.canSurprise)
                AtLink(
                  l10n.boardSurprise,
                  key: const ValueKey('board-surprise'),
                  onPressed: widget.busy
                      ? null
                      : () => widget.onResolve('surprise'),
                ),
              if (v.faceDown && v.canRedraw)
                AtLink(
                  l10n.boardRedraw,
                  key: const ValueKey('board-redraw'),
                  onPressed: widget.busy
                      ? null
                      : () => widget.onResolve('redraw'),
                ),
              AtLink(
                l10n.boardSkip,
                key: const ValueKey('board-skip'),
                onPressed: widget.busy ? null : () => widget.onResolve('skip'),
              ),
            ],
          ),
        ),
      );
    } else if (widget.mine) {
      actions.add(
        AtButton(
          key: const ValueKey('board-ok'),
          kind: AtButtonKind.canvas,
          label: l10n.boardOk,
          onPressed: widget.busy ? null : () => widget.onResolve('ok'),
        ),
      );
    } else {
      actions.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Text(
            l10n.boardWaitingResolve(widget.active),
            key: const ValueKey('board-waiting-resolve'),
            textAlign: TextAlign.center,
            style: AtType.small.copyWith(color: at.ivory2),
          ),
        ),
      );
    }

    return Column(
      key: const ValueKey('board-event'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: AtLink(
            l10n.boardMinimize,
            key: const ValueKey('board-minimize'),
            onPressed: widget.onMinimize,
          ),
        ),
        const SizedBox(height: 6),
        card,
        const SizedBox(height: 14),
        ...actions,
      ],
    );
  }
}

/// The end: the winner, the final card, another game.
class BoardFinale extends StatefulWidget {
  const BoardFinale({
    super.key,
    required this.winner,
    required this.text,
    required this.onNew,
  });

  final String winner;
  final String? text;
  final VoidCallback? onNew;

  @override
  State<BoardFinale> createState() => _BoardFinaleState();
}

class _BoardFinaleState extends State<BoardFinale>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..forward();

  @override
  void initState() {
    super.initState();
    unawaited(AtchaHaptics.success());
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final l10n = context.l10n;
    final gold = at.hue(AtHue.saffron).deep;
    return Column(
      key: const ValueKey('board-finale'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ScaleTransition(
          scale: CurvedAnimation(parent: _c, curve: Curves.elasticOut),
          child: Icon(AtchaIcons.boardCrown, size: 48, color: gold),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.boardWinner(widget.winner),
          textAlign: TextAlign.center,
          style: AtType.h2.copyWith(color: at.ivory),
        ),
        if (widget.text != null) ...[
          const SizedBox(height: 12),
          FadeTransition(
            opacity: CurvedAnimation(parent: _c, curve: const Interval(0.3, 1)),
            child: BoardCardFace(
              view: BoardEventView(
                kind: 'final',
                hue: AtHue.saffron,
                icon: AtchaIcons.boardCrown,
                eyebrow: l10n.boardFinalCard,
                body: widget.text!,
              ),
            ),
          ),
        ],
        const SizedBox(height: 14),
        AtButton(
          key: const ValueKey('board-new'),
          kind: AtButtonKind.canvas,
          label: l10n.boardNewGame,
          onPressed: widget.onNew,
        ),
      ],
    );
  }
}

/// A square in full, when you tap it on the board.
class BoardSquareSheet extends StatelessWidget {
  const BoardSquareSheet({super.key, required this.square, required this.text});

  final BoardSquare square;
  final String text;

  @override
  Widget build(BuildContext context) {
    final look = squareLook(square);
    return BoardCardFace(
      view: BoardEventView(
        kind: 'square',
        hue: look.hue,
        icon: look.icon,
        eyebrow: '${square.idx} · ${square.title}',
        body: text,
        alev: square.alev,
        scored: square.kind == 'task',
      ),
    );
  }
}
