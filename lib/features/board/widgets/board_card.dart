import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../design/design.dart';
import '../board_data.dart';
import 'board_view.dart';

/// The square's event, turned over like a card: a deck card, a dare printed on
/// the square, or what the square did (again, swap, Kafes...). The turn owner
/// closes it ("Yaptık", the no-drink alternative, sips, "Başka kart" once,
/// "Pas" always); the partner sees the same card and whose move it is.
class BoardEventPanel extends StatefulWidget {
  const BoardEventPanel({
    super.key,
    required this.game,
    required this.content,
    required this.active,
    required this.partner,
    required this.mine,
    required this.busy,
    required this.onResolve,
  });

  final BoardGame game;
  final BoardContent content;
  final String active;
  final String partner;
  final bool mine;
  final bool busy;
  final ValueChanged<String> onResolve;

  @override
  State<BoardEventPanel> createState() => _BoardEventPanelState();
}

class _BoardEventPanelState extends State<BoardEventPanel>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flip = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  )..forward();

  @override
  void dispose() {
    _flip.dispose();
    super.dispose();
  }

  String _fill(String t) =>
      boardText(t, active: widget.active, partner: widget.partner);

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final l10n = context.l10n;
    final e = widget.game.event;
    final kind = e['kind'] as String?;
    final squareIdx = (e['square'] as num?)?.toInt();
    final square = squareIdx == null ? null : widget.content.squares[squareIdx];
    final card = widget.content.cards[e['card']];
    final deck = e['deck'] as String?;
    final via = (e['via'] as Map?)?.cast<String, Object?>();

    String eyebrow;
    String? title;
    String body;
    var hue = AtHue.coral;
    switch (kind) {
      case 'card':
        eyebrow = switch (deck) {
          'ates' => l10n.boardDeckAtes,
          'soru' => l10n.boardDeckSoru,
          'cesaret' => l10n.boardDeckCesaret,
          _ => l10n.boardDeckPoz,
        };
        hue = switch (deck) {
          'ates' => AtHue.coral,
          'soru' => AtHue.lav,
          'cesaret' => AtHue.nar,
          _ => AtHue.rose,
        };
        title = card?.name;
        body = card == null ? '' : _fill(card.text);
      case 'task':
        eyebrow = square?.title ?? '';
        body = square == null ? '' : _fill(square.text);
        hue = boardHue(square?.hue ?? 'coral');
      case 'cage_wait':
        eyebrow = l10n.boardCage;
        body = l10n.boardCageWait(widget.active);
        hue = AtHue.kraft;
      case 'first':
        eyebrow = l10n.boardFirstEyebrow;
        body = l10n.boardFirst(widget.active);
        hue = AtHue.saffron;
      default:
        eyebrow = square?.title ?? '';
        body = square == null ? '' : _fill(square.text);
        hue = boardHue(square?.hue ?? 'kraft');
    }
    final alev = (e['alev'] as num?)?.toInt() ?? 0;
    final bonus = (e['start_bonus'] as num?)?.toInt() ?? 0;
    final cesaret = kind == 'card' && deck == 'cesaret';
    final scored = kind == 'card' || kind == 'task';
    final redrawn = e['redrawn'] == true;
    final c = at.hue(hue);

    final face = Container(
      key: const ValueKey('board-card'),
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      decoration: BoxDecoration(
        color: at.paper,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.deep, width: 2),
        boxShadow: [
          BoxShadow(
            color: c.deep.withValues(alpha: .35),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(child: AtEyebrow(eyebrow, onPaper: true, color: c.ink)),
              if (scored && alev > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: c.deep,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(AtchaIcons.boardFlame, size: 13, color: at.paper),
                      const SizedBox(width: 3),
                      Text(
                        '$alev',
                        style: AtType.cap.copyWith(
                          color: at.paper,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          if (via != null) ...[
            const SizedBox(height: 4),
            Text(
              via['kind'] == 'back'
                  ? l10n.boardMovedBack((via['steps'] as num?)?.toInt() ?? 0)
                  : l10n.boardMovedForward(
                      (via['steps'] as num?)?.toInt() ?? 0,
                    ),
              style: AtType.cap.copyWith(color: at.ink2),
            ),
          ],
          if (bonus > 0) ...[
            const SizedBox(height: 4),
            Text(
              l10n.boardStartBonus(bonus),
              style: AtType.cap.copyWith(
                color: c.ink,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          if (title != null) ...[
            const SizedBox(height: 8),
            Text(
              title,
              style: AtType.lead.copyWith(
                color: at.ink,
                fontSize: 22,
                height: 1.15,
              ),
            ),
          ],
          const SizedBox(height: 8),
          Text(
            body,
            key: const ValueKey('board-card-text'),
            style: AtType.body.copyWith(
              color: at.ink,
              height: 1.4,
              fontSize: 16.5,
            ),
          ),
          if (card?.minutes case final m?) ...[
            const SizedBox(height: 6),
            Text(
              l10n.boardMinutes(m),
              style: AtType.cap.copyWith(color: at.ink2),
            ),
          ],
          if (cesaret && card?.alt != null) ...[
            const SizedBox(height: 10),
            Text(
              l10n.boardAltLabel,
              style: AtType.cap.copyWith(
                color: at.ink2,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              _fill(card!.alt!),
              style: AtType.small.copyWith(color: at.ink, height: 1.35),
            ),
          ],
        ],
      ),
    );

    final actions = <Widget>[];
    if (widget.mine) {
      if (scored) {
        actions.add(
          AtButton(
            key: const ValueKey('board-done'),
            kind: AtButtonKind.canvas,
            label: l10n.boardDone,
            onPressed: widget.busy ? null : () => widget.onResolve('done'),
          ),
        );
        if (cesaret) {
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
                    onPressed: widget.busy
                        ? null
                        : () => widget.onResolve('alt'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: AtButton(
                    key: const ValueKey('board-sip'),
                    label: l10n.boardSip(card?.sip ?? 1),
                    kind: AtButtonKind.ghost,
                    small: true,
                    onPressed: widget.busy
                        ? null
                        : () => widget.onResolve('sip'),
                  ),
                ),
              ],
            ),
          ]);
        }
        actions.add(
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (kind == 'card' && !redrawn)
                  AtLink(
                    l10n.boardRedraw,
                    key: const ValueKey('board-redraw'),
                    onPressed: widget.busy
                        ? null
                        : () => widget.onResolve('redraw'),
                  ),
                if (kind == 'card' && !redrawn) const SizedBox(width: 18),
                AtLink(
                  l10n.boardSkip,
                  key: const ValueKey('board-skip'),
                  onPressed: widget.busy
                      ? null
                      : () => widget.onResolve('skip'),
                ),
              ],
            ),
          ),
        );
      } else {
        actions.add(
          AtButton(
            key: const ValueKey('board-ok'),
            kind: AtButtonKind.canvas,
            label: l10n.boardOk,
            onPressed: widget.busy ? null : () => widget.onResolve('ok'),
          ),
        );
      }
    } else {
      actions.add(
        Text(
          l10n.boardWaitingResolve(widget.active),
          key: const ValueKey('board-waiting-resolve'),
          textAlign: TextAlign.center,
          style: AtType.small.copyWith(color: at.ivory2),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedBuilder(
          animation: _flip,
          builder: (context, child) {
            final t = Curves.easeOutBack.transform(_flip.value);
            return Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.0012)
                ..rotateY((1 - t) * math.pi / 2),
              child: Opacity(opacity: _flip.value.clamp(0, 1), child: child),
            );
          },
          child: face,
        ),
        const SizedBox(height: 10),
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
    AtchaHaptics.success();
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
          child: Icon(AtchaIcons.boardCrown, size: 52, color: gold),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.boardWinner(widget.winner),
          textAlign: TextAlign.center,
          style: AtType.h2.copyWith(color: at.ivory),
        ),
        if (widget.text != null) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: at.paper,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: gold, width: 2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AtEyebrow(l10n.boardFinalCard, onPaper: true),
                const SizedBox(height: 6),
                Text(
                  widget.text!,
                  style: AtType.body.copyWith(color: at.ink, height: 1.4),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),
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
    final at = context.at;
    final c = at.hue(boardHue(square.hue));
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: at.paper,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: c.deep, width: 2),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(boardIcon(square.icon), color: c.deep),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  square.title,
                  style: AtType.lead.copyWith(color: at.ink, fontSize: 20),
                ),
              ),
              Text('${square.idx}', style: AtType.cap.copyWith(color: at.ink3)),
            ],
          ),
          const SizedBox(height: 10),
          Text(text, style: AtType.body.copyWith(color: at.ink, height: 1.4)),
        ],
      ),
    );
  }
}
