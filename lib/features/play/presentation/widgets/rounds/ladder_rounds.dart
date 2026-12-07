import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../design/design.dart';
import '../../../../question/domain/activity_item.dart';
import '../../../../question/presentation/widgets/hearts_rank.dart'
    show rankText;
import '../../../../question/presentation/widgets/session_faces.dart'
    show FaceDisc;
import 'round_choices.dart';
import 'round_turn.dart';

/// The ladder's colours, from the look it stands in (never a family hue): a
/// rose ladder on the wine night, a warm brown one in the sun. A placed rung's
/// number is the paper's dark wine with the paper's cream on it.
class _LadderTone {
  _LadderTone(AtColors at)
    : rail = at.sun
          ? at.hue(AtHue.kraft).deep.withValues(alpha: .75)
          : at.hue(AtHue.rose).ink.withValues(alpha: .6),
      paperRail = at.sun
          ? at.hue(AtHue.kraft).deep.withValues(alpha: .6)
          : at.hue(AtHue.rose).deep.withValues(alpha: .75),
      met = Color.alphaBlend(
        (at.sun ? at.hue(AtHue.saffron).ink : at.hue(AtHue.rose).ink)
            .withValues(alpha: .5),
        at.paper,
      ),
      metLine = at.ink.withValues(alpha: .4),
      coin = at.ink,
      coinInk = at.paper;

  /// The rails on the canvas, and on the result's paper.
  final Color rail;
  final Color paperRail;

  /// A rung where the two of you met, and its edge.
  final Color met;
  final Color metLine;

  /// A rung's number: the coin and the figure on it.
  final Color coin;
  final Color coinInk;
}

/// Merdiven: the question on the canvas and your own ladder under it. The
/// options start at its foot; the first one you tap climbs to the top rung,
/// the next one under it. A tap on a rung brings its option back down, and
/// a long press drags it onto another rung.
class LadderComposer extends StatelessWidget {
  const LadderComposer({super.key, required this.turn});

  final RoundTurn turn;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RoundHeading(
          prompt: turn.prompt(context),
          eyebrow: context.l10n.ladderEyebrow,
          size: 26,
          line: 32,
        ),
        const SizedBox(height: 22),
        RoundLadder(turn: turn),
      ],
    );
  }
}

/// A ranking as one ladder: every option is a row on it. The ones you have
/// placed stand on the top rungs on paper, numbered; the rest wait under
/// them on felt and climb when tapped. Nothing is an answer until every
/// option is placed; bringing one down takes the answer back.
class RoundLadder extends StatefulWidget {
  const RoundLadder({super.key, required this.turn});

  final RoundTurn turn;

  @override
  State<RoundLadder> createState() => _RoundLadderState();
}

class _RoundLadderState extends State<RoundLadder> {
  /// The options placed so far, top rung first.
  late List<String> _placed = _initial();

  ActivityItem get _item => widget.turn.item;

  List<String> _initial() {
    final ids = {for (final o in _item.options) o.id};
    final order = widget.turn.rank;
    final whole =
        order != null &&
        order.length == ids.length &&
        order.toSet().containsAll(ids);
    return whole ? List.of(order) : <String>[];
  }

  @override
  void didUpdateWidget(RoundLadder old) {
    super.didUpdateWidget(old);
    if (old.turn.item.id != widget.turn.item.id) _placed = _initial();
  }

  bool get _full => _placed.length == _item.options.length;

  void _settle(List<String> next) {
    final wasFull = _full;
    setState(() => _placed = next);
    unawaited(HapticFeedback.selectionClick());
    if (_full) {
      widget.turn.onChanged(RankAnswer(List.of(next)));
    } else if (wasFull) {
      widget.turn.onChanged(null);
    }
  }

  /// A waiting option climbs to the first free rung; a placed one comes
  /// back down, and the ones under it step up.
  void _toggle(String id) => _settle(
    _placed.contains(id) ? (List.of(_placed)..remove(id)) : [..._placed, id],
  );

  /// A drop on the row of [target]: on a rung, [id] takes it (the two swap
  /// when both were placed); on a waiting option, [id] comes down.
  void _drop(String id, String target) {
    if (id == target) return;
    final at = _placed.indexOf(target);
    final from = _placed.indexOf(id);
    if (at < 0) {
      if (from >= 0) _settle(List.of(_placed)..removeAt(from));
      return;
    }
    final next = List.of(_placed);
    if (from >= 0) {
      next[from] = target;
      next[at] = id;
    } else {
      next.insert(at, id);
    }
    _settle(next);
  }

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final l10n = context.l10n;
    final tone = _LadderTone(at);
    final lang = Localizations.localeOf(context).languageCode;
    // Two lines of an option fit a rung at any text size; a short screen
    // takes slimmer rungs so the ladder, its line and the action all fit.
    final compact = MediaQuery.sizeOf(context).height < 740;
    final pad = compact ? 5.0 : 8.0;
    final row = math.max(
      compact ? 50.0 : 58.0,
      MediaQuery.textScalerOf(context).scale(15) * 20 / 15 * 2 + 2 * pad + 2,
    );
    final rows = [
      ..._placed,
      for (final o in _item.options)
        if (!_placed.contains(o.id)) o.id,
    ];
    final next = _placed.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, c) => SizedBox(
            height: _Ladder.heightOf(rows.length, row),
            child: CustomPaint(
              painter: _Ladder(color: tone.rail, rows: rows.length, row: row),
              child: Stack(
                children: [
                  for (final id in [for (final o in _item.options) o.id])
                    AnimatedPositioned(
                      key: ValueKey('rung-$id'),
                      duration: context.motion.slow,
                      curve: AtchaMotion.emphasizedDecelerate,
                      top: _Ladder.topOf(rows.indexOf(id), row),
                      left: _Ladder.inset,
                      right: _Ladder.inset,
                      height: row,
                      child: _LadderRow(
                        id: id,
                        label: _item.option(id)?.label.resolve(lang) ?? '',
                        rung: _placed.contains(id)
                            ? _placed.indexOf(id) + 1
                            : null,
                        size: Size(c.maxWidth - 2 * _Ladder.inset, row),
                        pad: pad,
                        onPressed: () => _toggle(id),
                        onDrop: (dragged) => _drop(dragged, id),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Semantics(
          liveRegion: true,
          child: Text(
            next == 0
                ? l10n.ladderHintStart
                : _full
                ? l10n.ladderHintLift
                : l10n.ladderHintNext,
            textAlign: TextAlign.center,
            style: AtType.small.copyWith(color: at.ivory2),
          ),
        ),
      ],
    );
  }
}

/// The ladder behind the rows: two rails, and a rung's ends showing beside
/// each row.
class _Ladder extends CustomPainter {
  const _Ladder({required this.color, required this.rows, required this.row});

  final Color color;
  final int rows;
  final double row;

  /// Room between a rail and a row; the rails' reach past the first and
  /// last row; the room between rows; the rails' thickness.
  static const double inset = 14;
  static const double cap = 12;
  static const double gap = 10;
  static const double rail = 4;

  static double topOf(int i, double row) => cap + i * (row + gap);

  static double heightOf(int rows, double row) =>
      2 * cap + rows * row + math.max(0, rows - 1) * gap;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    const r = Radius.circular(rail / 2);
    for (final x in [0.0, size.width - rail]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x, 0, rail, size.height), r),
        paint,
      );
    }
    for (var i = 0; i < rows; i++) {
      final y = topOf(i, row) + row / 2 - rail / 2;
      canvas
        ..drawRect(Rect.fromLTWH(0, y, inset + 2, rail), paint)
        ..drawRect(
          Rect.fromLTWH(size.width - inset - 2, y, inset + 2, rail),
          paint,
        );
    }
  }

  @override
  bool shouldRepaint(_Ladder old) =>
      old.color != color || old.rows != rows || old.row != row;
}

/// Which end of a ladder a stretch of rails closes.
enum _LadderEnd { top, bottom }

/// A stretch of a revealed ladder: its two rails at the sides and, through
/// the middle of [child], the rung it stands on. Stretches laid one under
/// another make one ladder; an [end] closes it with a short rounded stub.
class _LadderRails extends StatelessWidget {
  const _LadderRails({required this.color, this.child, this.end});

  final Color color;
  final Widget? child;
  final _LadderEnd? end;

  /// The rails' and the rung's thickness; the room between a rail and the
  /// rung's card, and above and below it.
  static const double width = 3;
  static const double inset = 7;
  static const double gap = 4;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _RailPainter(color: color, width: width, end: end, stub: inset),
      child: end != null
          ? const SizedBox(height: 10, width: double.infinity)
          : Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: inset,
                vertical: gap,
              ),
              child: child,
            ),
    );
  }
}

class _RailPainter extends CustomPainter {
  const _RailPainter({
    required this.color,
    required this.width,
    required this.stub,
    this.end,
  });

  final Color color;
  final double width;
  final _LadderEnd? end;

  /// How far the rung shows between a rail and the card on it.
  final double stub;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final r = Radius.circular(width / 2);
    for (final x in [0.0, size.width - width]) {
      final rect = Rect.fromLTWH(x, 0, width, size.height);
      canvas.drawRRect(switch (end) {
        _LadderEnd.top => RRect.fromRectAndCorners(
          rect,
          topLeft: r,
          topRight: r,
        ),
        _LadderEnd.bottom => RRect.fromRectAndCorners(
          rect,
          bottomLeft: r,
          bottomRight: r,
        ),
        null => RRect.fromRectAndRadius(rect, Radius.zero),
      }, paint);
    }
    if (end == null) {
      // The rung, where it shows: between each rail and the card on it.
      final y = size.height / 2 - width / 2;
      canvas
        ..drawRect(Rect.fromLTWH(0, y, stub + 2, width), paint)
        ..drawRect(
          Rect.fromLTWH(size.width - stub - 2, y, stub + 2, width),
          paint,
        );
    }
  }

  @override
  bool shouldRepaint(_RailPainter old) =>
      old.color != color ||
      old.width != width ||
      old.end != end ||
      old.stub != stub;
}

/// One option on the ladder: on paper with its rung's number once placed,
/// on felt (an empty coin where the number will be) while it waits. A tap
/// moves it; a long press drags it onto another row.
class _LadderRow extends StatelessWidget {
  const _LadderRow({
    required this.id,
    required this.label,
    required this.rung,
    required this.size,
    required this.pad,
    required this.onPressed,
    required this.onDrop,
  });

  final String id;
  final String label;

  /// The rung it stands on, 1-based; null while it waits.
  final int? rung;

  /// The row's size (what follows the finger is as big).
  final Size size;

  /// The room above and below the option's words.
  final double pad;
  final VoidCallback onPressed;
  final ValueChanged<String> onDrop;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final rung = this.rung;
    final face = _RowFace(label: label, rung: rung, pad: pad);
    return DragTarget<String>(
      onWillAcceptWithDetails: (d) => d.data != id,
      onAcceptWithDetails: (d) => onDrop(d.data),
      builder: (context, candidates, _) => LongPressDraggable<String>(
        data: id,
        delay: const Duration(milliseconds: 160),
        feedback: _Lifted(size: size, child: face),
        childWhenDragging: Opacity(opacity: .3, child: face),
        child: AtchaPressable(
          onPressed: onPressed,
          semanticLabel: rung == null ? label : l10n.ladderRung(rung, label),
          excludeChildSemantics: true,
          selectionHaptic: true,
          borderRadius: BorderRadius.circular(16),
          builder: (context, state) => AnimatedScale(
            duration: context.motion.fast,
            scale: candidates.isEmpty ? 1 : 1.03,
            child: face,
          ),
        ),
      ),
    );
  }
}

class _RowFace extends StatelessWidget {
  const _RowFace({required this.label, required this.rung, required this.pad});

  final String label;
  final int? rung;
  final double pad;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final rung = this.rung;
    final placed = rung != null;
    final tone = _LadderTone(at);
    final content = Row(
      children: [
        _RungCoin(
          number: rung,
          fill: placed ? tone.coin : null,
          ink: tone.coinInk,
          outline: at.ivory.withValues(alpha: .32),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AtType.rowTitle.copyWith(
              fontSize: 15,
              height: 20 / 15,
              color: placed ? at.ink : at.ivory,
            ),
          ),
        ),
      ],
    );
    final pad = EdgeInsets.fromLTRB(12, this.pad, 14, this.pad);
    return AnimatedSwitcher(
      duration: context.motion.base,
      switchInCurve: AtchaMotion.pop,
      child: placed
          ? Container(
              key: const ValueKey('paper'),
              padding: pad,
              alignment: Alignment.centerLeft,
              decoration: BoxDecoration(
                color: at.paper,
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [
                  BoxShadow(color: Color(0x4714020A), offset: Offset(0, 2)),
                  BoxShadow(
                    color: Color(0x660A0005),
                    offset: Offset(0, 8),
                    blurRadius: 14,
                    spreadRadius: -8,
                  ),
                ],
              ),
              child: content,
            )
          : AtFelt(
              key: const ValueKey('felt'),
              radius: 16,
              padding: pad,
              child: SizedBox.expand(
                child: Align(alignment: Alignment.centerLeft, child: content),
              ),
            ),
    );
  }
}

/// The rung's number in a dark coin; an empty outline while the option waits.
class _RungCoin extends StatelessWidget {
  const _RungCoin({
    required this.number,
    this.fill,
    required this.ink,
    required this.outline,
  });

  final int? number;
  final Color? fill;
  final Color ink;
  final Color outline;

  @override
  Widget build(BuildContext context) {
    final fill = this.fill;
    return AnimatedContainer(
      duration: context.motion.base,
      width: 30,
      height: 30,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: fill,
        border: fill != null ? null : Border.all(color: outline, width: 1.4),
      ),
      child: number == null
          ? null
          : Text(
              '$number',
              textScaler: TextScaler.noScaling,
              style: AtType.rowTitle.copyWith(
                fontSize: 15,
                height: 1,
                color: ink,
              ),
            ),
    );
  }
}

/// What follows the finger while an option is dragged: the same row,
/// lifted off the page.
class _Lifted extends StatelessWidget {
  const _Lifted({required this.size, required this.child});

  final Size size;
  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    child: Transform.rotate(
      angle: -0.02,
      child: Transform.scale(
        scale: 1.04,
        child: SizedBox.fromSize(size: size, child: child),
      ),
    ),
  );
}

/// The result of a ladder (on the round's paper): the two ladders side by
/// side, each under its owner's face, the rungs' numbers between them. A
/// rung where you put the same option is lit in both, and one line under
/// them says where you met.
class LadderReveal extends StatelessWidget {
  const LadderReveal({
    super.key,
    required this.item,
    required this.mine,
    required this.theirs,
    required this.myName,
    required this.partnerName,
    required this.myFace,
    required this.partnerFace,
  });

  final ActivityItem item;

  /// The two orders, top first; [theirs] is null until it is open.
  final List<String> mine;
  final List<String>? theirs;
  final String myName;
  final String partnerName;
  final ImageProvider myFace;
  final ImageProvider partnerFace;

  static const double _coin = 24;
  static const double _gap = 8;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final lang = Localizations.localeOf(context).languageCode;
    final theirs = this.theirs;
    final rail = _LadderTone(at).paperRail;
    String label(List<String>? order, int i) =>
        order == null || i >= order.length
        ? ''
        : item.option(order[i])?.label.resolve(lang) ?? '';
    final rungs = math.max(mine.length, theirs?.length ?? 0);
    bool met(int i) =>
        theirs != null &&
        i < mine.length &&
        i < theirs.length &&
        mine[i] == theirs[i];
    Widget row(Widget left, Widget middle, Widget right) => IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: left),
          const SizedBox(width: _gap),
          SizedBox(width: _coin, child: middle),
          const SizedBox(width: _gap),
          Expanded(child: right),
        ],
      ),
    );
    Widget rails(Widget? child, {_LadderEnd? end}) =>
        _LadderRails(color: rail, end: end, child: child);
    final line = theirs == null
        ? null
        : ladderLine(context, item, mine, theirs);
    return Semantics(
      container: true,
      label: [
        '${context.l10n.you}: ${rankText(item, mine, lang)}',
        if (theirs != null) '$partnerName: ${rankText(item, theirs, lang)}',
        ?line,
      ].join('. '),
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          row(
            // You first, as "Sen", the way every result names you.
            _Owner(face: myFace, name: context.l10n.you),
            const SizedBox.shrink(),
            Opacity(
              opacity: theirs == null ? .4 : 1,
              child: _Owner(face: partnerFace, name: partnerName, end: true),
            ),
          ),
          const SizedBox(height: 8),
          row(
            rails(null, end: _LadderEnd.top),
            const SizedBox.shrink(),
            rails(null, end: _LadderEnd.top),
          ),
          for (var i = 0; i < rungs; i++)
            row(
              rails(_PaperRung(label(mine, i), met: met(i))),
              Center(
                child: _RevealCoin(number: i + 1, met: met(i)),
              ),
              rails(
                theirs == null
                    ? const SizedBox(height: 32)
                    : _PaperRung(label(theirs, i), met: met(i)),
              ),
            ),
          row(
            rails(null, end: _LadderEnd.bottom),
            const SizedBox.shrink(),
            rails(null, end: _LadderEnd.bottom),
          ),
          if (line != null) ...[
            const SizedBox(height: 10),
            Text(
              line,
              key: ValueKey('ladder-line-${item.id}'),
              textAlign: TextAlign.center,
              style: AtType.small.copyWith(
                color: at.ink2,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The one line under two ladders: where you met, never how many times.
String ladderLine(
  BuildContext context,
  ActivityItem item,
  List<String> mine,
  List<String> theirs,
) {
  final l10n = context.l10n;
  final lang = Localizations.localeOf(context).languageCode;
  final n = math.min(mine.length, theirs.length);
  final met = [
    for (var i = 0; i < n; i++)
      if (mine[i] == theirs[i]) i,
  ];
  String label(int i) => item.option(mine[i])?.label.resolve(lang) ?? '';
  if (met.length == n && mine.length == theirs.length) {
    return l10n.ladderLineSame;
  }
  if (met.isEmpty) return l10n.ladderLineApart;
  // Every rung you met on is in the line, as the two ladders show them.
  if (met.length == 2 && met.first == 0 && met.last == n - 1) {
    return l10n.ladderLineEnds;
  }
  if (met.length == 1) {
    return met.first == 0
        ? l10n.ladderLineTop
        : l10n.ladderLineOne(label(met.first));
  }
  return l10n.ladderLineMany(met.map((i) => '“${label(i)}”').join(' ve '));
}

/// A face and a name over a ladder; the partner's reads from the right.
class _Owner extends StatelessWidget {
  const _Owner({required this.face, required this.name, this.end = false});

  final ImageProvider face;
  final String name;
  final bool end;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final children = [
      FaceDisc(image: face, size: 28, onPaper: true),
      const SizedBox(width: 8),
      Flexible(
        child: Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AtType.small.copyWith(
            color: at.ink,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ];
    return Row(
      mainAxisAlignment: end ? MainAxisAlignment.end : MainAxisAlignment.start,
      children: end ? children.reversed.toList() : children,
    );
  }
}

/// An option on a rung of a revealed ladder, on one line (a long one
/// shrinks to fit, so every rung keeps the ladder's rhythm): a warm wash
/// where the two of you put the same thing.
class _PaperRung extends StatelessWidget {
  const _PaperRung(this.label, {required this.met});

  final String label;
  final bool met;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final tone = _LadderTone(at);
    return Container(
      constraints: const BoxConstraints(minHeight: 32),
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: met ? tone.met : at.paper2,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: met ? tone.metLine : at.ink.withValues(alpha: .12),
          width: met ? 1.4 : 1,
        ),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          label,
          maxLines: 1,
          textAlign: TextAlign.center,
          style: AtType.cap.copyWith(
            color: at.ink,
            fontWeight: met ? FontWeight.w700 : FontWeight.w500,
            height: 1.25,
          ),
        ),
      ),
    );
  }
}

class _RevealCoin extends StatelessWidget {
  const _RevealCoin({required this.number, required this.met});

  final int number;
  final bool met;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final tone = _LadderTone(at);
    return Container(
      width: LadderReveal._coin,
      height: LadderReveal._coin,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: met ? tone.coin : null,
        border: met
            ? null
            : Border.all(color: at.ink.withValues(alpha: .3), width: 1.2),
      ),
      child: Text(
        '$number',
        textScaler: TextScaler.noScaling,
        style: AtType.cap.copyWith(
          fontWeight: FontWeight.w700,
          height: 1,
          color: met ? tone.coinInk : at.ink2,
        ),
      ),
    );
  }
}
