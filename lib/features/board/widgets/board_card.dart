import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/text/tr_case.dart';
import '../../../design/design.dart';
import '../board_data.dart';
import 'board_view.dart';

/// One of the two things a square offers: a card's line, a dare, or a
/// position's picture (no words), and the points it is worth.
@immutable
class BoardOption {
  const BoardOption({
    required this.label,
    required this.hue,
    required this.icon,
    this.text,
    this.image,
    this.points = 0,
    this.semantics,
  });

  final String label;
  final AtHue hue;
  final IconData icon;
  final String? text;

  /// A position card's picture (an asset path).
  final String? image;
  final int points;
  final String? semantics;
}

/// What the square's event shows, derived once from the server's event and the
/// content (no widget logic in here): its colour, glyph, texts, and the
/// options the player picks from.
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
    this.options = const [],
    this.canRedraw = false,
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
    String deckName(String? deck) => switch (deck) {
      'ates' => l10n.boardDeckAtes,
      'soru' => l10n.boardDeckSoru,
      'cesaret' => l10n.boardDeckCesaret,
      'poz' => l10n.boardDeckPoz,
      _ => square?.title ?? '',
    };
    BoardOption cardOption(String? deck, Object? id, int points) {
      final card = content.cards[id];
      final picture = card?.image;
      final n = int.tryParse('${id ?? ''}'.replaceAll(RegExp('[^0-9]'), ''));
      return BoardOption(
        label: deckName(deck),
        hue: deckHue(deck),
        icon: deckIcon(deck),
        text: card == null || picture != null ? null : fill(card.text),
        image: picture,
        points: points,
        semantics: picture != null ? l10n.boardPozLabel(n ?? 0) : null,
      );
    }

    BoardOption squareOption(BoardSquare s, int points) => BoardOption(
      label: s.title,
      hue: AtHue.saffron,
      icon: boardIcon(s.icon),
      text: fill(s.text),
      points: points,
    );

    switch (kind) {
      case 'choice':
        final deck = e['deck'] as String?;
        final raw = [
          for (final o in (e['options'] as List?) ?? const [])
            (o as Map).cast<String, Object?>(),
        ];
        int pts(Map<String, Object?> o) => (o['alev'] as num?)?.toInt() ?? 1;
        BoardOption option(Map<String, Object?> o) {
          if (o['square'] != null && square != null) {
            return squareOption(square, pts(o));
          }
          final variant = o['variant'];
          if (variant == 'dare' || variant == 'alt') {
            final card = content.cards[o['card']];
            final dare = variant == 'dare';
            return BoardOption(
              label: dare ? l10n.boardOptionDare : l10n.boardAltLabel,
              hue: dare ? AtHue.cini : AtHue.sage,
              icon: dare ? deckIcon('cesaret') : AtchaIcons.boardKiss,
              text: card == null
                  ? null
                  : fill(dare ? card.text : (card.alt ?? card.text)),
              points: pts(o),
            );
          }
          return cardOption((o['deck'] as String?) ?? deck, o['card'], pts(o));
        }

        final cesaret = deck == 'cesaret' && raw.isNotEmpty
            ? content.cards[raw.first['card']]
            : null;
        return BoardEventView(
          kind: 'choice:$deck',
          hue: deckHue(deck),
          icon: deckIcon(deck),
          eyebrow: deck == 'task' ? (square?.title ?? '') : deckName(deck),
          body: '',
          sip: cesaret?.sip,
          scored: true,
          options: [for (final o in raw) option(o)],
          canRedraw: e['redrawn'] != true,
          note: note,
        );
      case 'card':
        // a game started before the choice of two: its one card
        final deck = e['deck'] as String?;
        return BoardEventView(
          kind: 'card:$deck',
          hue: deckHue(deck),
          icon: deckIcon(deck),
          eyebrow: deckName(deck),
          body: '',
          scored: true,
          options: [
            cardOption(deck, e['card'], (e['alev'] as num?)?.toInt() ?? 1),
          ],
          note: note,
        );
      case 'task':
        return BoardEventView(
          kind: 'task',
          hue: AtHue.saffron,
          icon: square == null ? AtchaIcons.boardFlame : boardIcon(square.icon),
          eyebrow: square?.title ?? '',
          body: '',
          scored: true,
          options: [
            if (square != null)
              squareOption(square, (e['alev'] as num?)?.toInt() ?? 1),
          ],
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

  /// Points are at stake: options to pick from and Pas, not just Devam.
  final bool scored;

  /// Two to pick from (one for an event of an older game).
  final List<BoardOption> options;
  final bool canRedraw;
  final String? note;

  bool get choice => options.length > 1;

  /// Pictures only (the position deck).
  bool get pictures =>
      options.isNotEmpty && options.every((o) => o.image != null);

  /// What the options are, to tell one draw from the next.
  String get signature =>
      [for (final o in options) '${o.label}|${o.text}|${o.image}'].join('#');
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
                    trUpper(view.eyebrow),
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
                    child: Text(
                      l10n.boardPoints(view.alev),
                      style: AtType.cap.copyWith(
                        color: at.wine0,
                        fontWeight: FontWeight.w800,
                      ),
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

/// The square's event over the board. When points are at stake it offers
/// two options, each one line (or a position's picture): the turn owner
/// taps one, does it and says Yaptık; once, two new options; Pas, always.
/// The partner sees the same options and waits. The tray can be put aside to
/// look at the board and opened again.
class BoardEventSheet extends StatefulWidget {
  const BoardEventSheet({
    super.key,
    required this.view,
    required this.mine,
    required this.active,
    required this.busy,
    required this.onResolve,
    required this.onMinimize,
  });

  final BoardEventView view;
  final bool mine;
  final String active;
  final bool busy;
  final ValueChanged<String> onResolve;
  final VoidCallback onMinimize;

  @override
  State<BoardEventSheet> createState() => _BoardEventSheetState();
}

class _BoardEventSheetState extends State<BoardEventSheet> {
  int? _picked;

  @override
  void didUpdateWidget(BoardEventSheet old) {
    super.didUpdateWidget(old);
    // two new options: nothing picked
    if (old.view.signature != widget.view.signature) _picked = null;
  }

  void _pick(int i) {
    if (!widget.mine || widget.busy) return;
    unawaited(AtchaHaptics.selection());
    setState(() => _picked = i);
  }

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final l10n = context.l10n;
    final v = widget.view;
    final h = at.hue(v.hue);
    final children = <Widget>[
      Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: h.deep,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(AtchaIcons.fillOf(v.icon), size: 14, color: at.wine0),
                const SizedBox(width: 6),
                Text(
                  trUpper(v.eyebrow),
                  style: AtType.cap.copyWith(
                    color: at.wine0,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          AtLink(
            l10n.boardMinimize,
            key: const ValueKey('board-minimize'),
            onPressed: widget.onMinimize,
          ),
        ],
      ),
      if (v.note != null) ...[
        const SizedBox(height: 8),
        Text(
          v.note!,
          style: AtType.cap.copyWith(
            color: at.hue(AtHue.saffron).ink,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
      const SizedBox(height: 10),
    ];

    if (v.options.isEmpty) {
      children.add(BoardCardFace(view: v));
    } else {
      if (v.choice) {
        children.addAll([
          Text(
            l10n.boardChoose,
            style: AtType.h3.copyWith(color: at.ivory, fontSize: 22),
          ),
          const SizedBox(height: 10),
        ]);
      }
      if (v.pictures) {
        children.add(
          Row(
            children: [
              for (var i = 0; i < v.options.length; i++) ...[
                if (i > 0) const SizedBox(width: 10),
                Expanded(
                  child: _PictureOption(
                    key: ValueKey('board-option-$i'),
                    option: v.options[i],
                    picked: _picked == i,
                    dimmed: _picked != null && _picked != i,
                    onTap: () => _pick(i),
                  ),
                ),
              ],
            ],
          ),
        );
      } else {
        for (var i = 0; i < v.options.length; i++) {
          if (i > 0) children.add(const SizedBox(height: 10));
          children.add(
            _TextOption(
              key: ValueKey('board-option-$i'),
              option: v.options[i],
              picked: _picked == i || !v.choice,
              dimmed: _picked != null && _picked != i,
              onTap: () => _pick(i),
            ),
          );
        }
      }
    }
    children.add(const SizedBox(height: 14));

    if (widget.mine && v.scored) {
      final ready = !v.choice || _picked != null;
      children.add(
        AtButton(
          key: const ValueKey('board-done'),
          kind: AtButtonKind.canvas,
          label: ready
              ? (v.choice
                    ? '${l10n.boardDone} · ${l10n.boardPoints(v.options[_picked!].points)}'
                    : l10n.boardDone)
              : l10n.boardPickFirst,
          onPressed: widget.busy || !ready
              ? null
              : () => widget.onResolve(v.choice ? 'pick$_picked' : 'done'),
        ),
      );
      children.add(
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: 20,
            children: [
              if (v.sip != null)
                AtLink(
                  l10n.boardSip(v.sip!),
                  key: const ValueKey('board-sip'),
                  onPressed: widget.busy ? null : () => widget.onResolve('sip'),
                ),
              if (v.choice && v.canRedraw)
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
      children.add(
        AtButton(
          key: const ValueKey('board-ok'),
          kind: AtButtonKind.canvas,
          label: l10n.boardOk,
          onPressed: widget.busy ? null : () => widget.onResolve('ok'),
        ),
      );
    } else {
      children.add(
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
      children: children,
    );
  }
}

/// The points an option is worth, as a small tag.
class _Points extends StatelessWidget {
  const _Points({required this.points, required this.color});
  final int points;
  final Color color;

  @override
  Widget build(BuildContext context) => Text(
    context.l10n.boardPoints(points),
    style: AtType.cap.copyWith(color: color, fontWeight: FontWeight.w800),
  );
}

/// An option in words: a card with a band of its colour (what it is, its
/// points) and its one line.
class _TextOption extends StatelessWidget {
  const _TextOption({
    super.key,
    required this.option,
    required this.picked,
    required this.dimmed,
    required this.onTap,
  });

  final BoardOption option;
  final bool picked;
  final bool dimmed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final h = at.hue(option.hue);
    return Semantics(
      button: true,
      selected: picked,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 180),
          opacity: dimmed ? 0.55 : 1,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: at.paper,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: picked ? at.hue(AtHue.saffron).deep : Colors.transparent,
                width: 3,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: .3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  color: h.deep,
                  padding: const EdgeInsets.fromLTRB(12, 7, 12, 7),
                  child: Row(
                    children: [
                      Icon(
                        AtchaIcons.fillOf(option.icon),
                        size: 15,
                        color: at.wine0,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          trUpper(option.label),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AtType.cap.copyWith(
                            color: at.wine0,
                            letterSpacing: 1.1,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      _Points(points: option.points, color: at.wine0),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                  child: Text(
                    option.text ?? '',
                    style: AtType.body.copyWith(
                      color: at.ink,
                      height: 1.35,
                      fontSize: 15.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A position: the picture on a card, nothing written.
class _PictureOption extends StatelessWidget {
  const _PictureOption({
    super.key,
    required this.option,
    required this.picked,
    required this.dimmed,
    required this.onTap,
  });

  final BoardOption option;
  final bool picked;
  final bool dimmed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final h = at.hue(option.hue);
    return Semantics(
      button: true,
      selected: picked,
      label: option.semantics,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 180),
          opacity: dimmed ? 0.55 : 1,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: at.paper,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: picked ? at.hue(AtHue.saffron).deep : Colors.transparent,
                width: 3,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: .3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AspectRatio(
                  aspectRatio: 1,
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Image.asset(
                      option.image!,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stack) => Icon(
                        AtchaIcons.fillOf(option.icon),
                        size: 40,
                        color: h.deep,
                      ),
                    ),
                  ),
                ),
                Container(
                  width: double.infinity,
                  color: h.deep,
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  alignment: Alignment.center,
                  child: _Points(points: option.points, color: at.wine0),
                ),
              ],
            ),
          ),
        ),
      ),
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
