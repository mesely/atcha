import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../design/design.dart';
import '../../domain/activity_item.dart';

/// One to five hearts (1/5 … 5/5), drawn with the board's thread-line heart:
/// the hearts you give are filled with the hue inside their line, the rest
/// stay a faint outline. "Kaç Kalp?" starts at one heart; only the monthly
/// check-in keeps an explicit "Hiç" ([allowZero]).
class HeartsComposer extends StatelessWidget {
  const HeartsComposer({
    super.key,
    required this.value,
    required this.onChanged,
    this.minLabel = '',
    this.maxLabel = '',
    this.accent,
    this.onPaper = false,
    this.allowZero = false,
    this.caption = true,
  });

  final int? value;
  final ValueChanged<int> onChanged;

  /// The line over the hearts ("Kalplere dokun", then the value in words).
  final bool caption;

  /// Show the "Hiç" chip (0 hearts). Off for Kaç Kalp? answers.
  final bool allowZero;
  final String minLabel;
  final String maxLabel;

  /// The hue of the lit hearts; the heart colour (nar) when null.
  final Color? accent;
  final bool onPaper;

  /// One heart's tap target.
  static const double _cell = 56;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final ink = onPaper ? at.ink : at.ivory;
    final soft = onPaper ? at.ink2 : at.ivory2;
    final lit = accent ?? at.hue(AtHue.nar).ink;
    final v = value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (caption) ...[
          Semantics(
            liveRegion: true,
            child: Text(
              v == null
                  ? context.l10n.heartsTapHearts
                  : heartsLabel(context, v),
              textAlign: TextAlign.center,
              style: AtType.lead.copyWith(
                fontStyle: FontStyle.italic,
                color: v == null ? soft : ink,
              ),
            ),
          ),
          const SizedBox(height: 14),
        ],
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (allowZero) ...[
                _ZeroChip(
                  selected: v == 0,
                  color: lit,
                  ink: ink,
                  onPressed: () => onChanged(0),
                ),
                const SizedBox(width: 6),
              ],
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var i = 1; i <= 5; i++)
                        AtchaPressable(
                          key: ValueKey('heart-$i'),
                          semanticLabel: context.l10n.heartsHearts(i),
                          selected: v != null && v >= i,
                          haptic: AtchaHaptic.selection,
                          borderRadius: BorderRadius.circular(26),
                          onPressed: () => onChanged(i),
                          builder: (context, state) => SizedBox.square(
                            dimension: _cell,
                            child: Center(
                              child: AnimatedScale(
                                duration: context.motion.fast,
                                scale: v == i ? 1.14 : 1,
                                child: _Heart(
                                  lit: v != null && v >= i,
                                  size: 40,
                                  color: lit,
                                  onPaper: onPaper,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  // The ends' words stand under the first and the last
                  // heart, not at the page's edges.
                  if (minLabel.isNotEmpty || maxLabel.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    SizedBox(
                      width: 5 * _cell,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _EndLabel(minLabel, color: soft),
                          const Spacer(),
                          _EndLabel(maxLabel, color: soft, end: true),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A word under an end heart: centred under it while it is short, reaching
/// inward (never past the outer heart) when it is long.
class _EndLabel extends StatelessWidget {
  const _EndLabel(this.text, {required this.color, this.end = false});

  final String text;
  final Color color;
  final bool end;

  @override
  Widget build(BuildContext context) {
    final style = AtType.cap.copyWith(color: color);
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final short = painter.width <= HeartsComposer._cell;
    painter.dispose();
    return SizedBox(
      width: short ? HeartsComposer._cell : 2.2 * HeartsComposer._cell,
      child: Text(
        text,
        maxLines: 2,
        textAlign: short
            ? TextAlign.center
            : (end ? TextAlign.end : TextAlign.start),
        style: style,
      ),
    );
  }
}

/// One heart: lit (filled with [color] inside its line, the line in the ink
/// of the place it sits on: the paper's wine, the night's cream, the sun's
/// brown) or a faint outline.
class _Heart extends StatelessWidget {
  const _Heart({
    required this.lit,
    required this.size,
    required this.color,
    required this.onPaper,
  });

  final bool lit;
  final double size;
  final Color color;
  final bool onPaper;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final line = onPaper ? at.ink : at.ivory;
    final icon = AtIcon(
      AtIcons.heart,
      size: size,
      color: lit ? line : line.withValues(alpha: onPaper ? .38 : .5),
    );
    if (!lit) return icon;
    return CustomPaint(painter: _HeartFill(color), child: icon);
  }
}

/// The inside of the board's heart (`heart.svg`, on its 24 grid), so the
/// fill sits exactly in the line.
class _HeartFill extends CustomPainter {
  const _HeartFill(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(12, 19.6)
      ..cubicTo(6.4, 15.7, 3.8, 12.7, 3.8, 9.2)
      ..cubicTo(3.8, 7, 5.5, 5.3, 7.6, 5.3)
      ..cubicTo(9.3, 5.3, 10.8, 6.2, 12, 8)
      ..cubicTo(13.2, 6.2, 14.7, 5.3, 16.4, 5.3)
      ..cubicTo(18.5, 5.3, 20.2, 7, 20.2, 9.2)
      ..cubicTo(20.2, 12.7, 17.6, 15.7, 12, 19.6)
      ..close();
    canvas
      ..scale(size.width / 24)
      ..drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_HeartFill old) => old.color != color;
}

/// A Kaç Kalp? answer as the scale it was given on: the hearts it gave lit,
/// the rest a faint outline, no "3 kalp" on screen. Screen readers hear the
/// number ([heartsLabel]). An old 0 (before 1.0.6) shows every heart faint.
class HeartsAnswer extends StatelessWidget {
  const HeartsAnswer({
    super.key,
    required this.value,
    this.size = 20,
    this.onPaper,
  });

  final int value;

  /// Width of one heart.
  final double size;

  /// Drawn on paper (ink outlines); null asks the surface around it
  /// ([AtchaPaperContext.onPaper]), which the board's [AtPaper] does not set.
  final bool? onPaper;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final lit = at.hue(AtHue.nar).ink;
    return Semantics(
      label: heartsLabel(context, value),
      excludeSemantics: true,
      // Narrow columns (two cards side by side) shrink the row, never clip it.
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 1; i <= 5; i++)
              Padding(
                padding: EdgeInsets.only(right: size * .12),
                child: _Heart(
                  lit: i <= value,
                  size: size,
                  color: lit,
                  onPaper: onPaper ?? context.onPaper,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ZeroChip extends StatelessWidget {
  const _ZeroChip({
    required this.selected,
    required this.color,
    required this.ink,
    required this.onPressed,
  });

  final bool selected;
  final Color color;
  final Color ink;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return AtchaPressable(
      key: const ValueKey('heart-0'),
      semanticLabel: context.l10n.heartsNoHearts,
      selected: selected,
      haptic: AtchaHaptic.selection,
      borderRadius: BorderRadius.circular(26),
      onPressed: onPressed,
      builder: (context, state) => SizedBox(
        height: 56,
        child: Center(
          child: AnimatedContainer(
            duration: context.motion.fast,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: ShapeDecoration(
              color: selected ? color.withValues(alpha: .22) : null,
              shape: StadiumBorder(
                side: BorderSide(
                  color: selected ? color : ink.withValues(alpha: .25),
                  width: 1.2,
                ),
              ),
            ),
            child: Text(
              context.l10n.heartsNone,
              style: AtType.cap.copyWith(color: ink),
            ),
          ),
        ),
      ),
    );
  }
}

/// "3 kalp" / "Kalp yok".
String heartsLabel(BuildContext context, int value) {
  if (value <= 0) return context.l10n.heartsNoHearts;
  return context.l10n.heartsText(value);
}

/// The answer as a row of hearts: "♥♥♥♡♡".
String heartsGlyphs(int value) =>
    '${'♥' * value.clamp(0, 5)}${'♡' * (5 - value.clamp(0, 5))}';

/// "1. Deniz · 2. Yemek · 3. Huzur · 4. Gezmek".
String rankText(ActivityItem item, List<String> order, String lang) => [
  for (final (i, id) in order.indexed)
    '${i + 1}. ${item.option(id)?.label.resolve(lang) ?? ''}',
].join(' · ');

/// "Sırala": drag the options (or use the arrows) into your own order,
/// most important first, then confirm it. Nothing is an answer until the
/// person says so: opening, rebuilding or a new item never emits one (the
/// quick-fire rounds send a value the moment it changes). Once a ranking
/// is confirmed ([value] set), each move updates it.
class RankComposer extends StatefulWidget {
  const RankComposer({
    super.key,
    required this.item,
    required this.value,
    required this.onChanged,
    this.accent,
    this.onPaper = false,
  });

  final ActivityItem item;
  final List<String>? value;
  final ValueChanged<List<String>> onChanged;
  final Color? accent;
  final bool onPaper;

  @override
  State<RankComposer> createState() => _RankComposerState();
}

class _RankComposerState extends State<RankComposer> {
  /// The order on screen: the confirmed answer, or a draft that starts in
  /// the item's own order.
  late List<String> _order = _initial();

  List<String> _initial() =>
      List.of(widget.value ?? [for (final o in widget.item.options) o.id]);

  @override
  void didUpdateWidget(RankComposer old) {
    super.didUpdateWidget(old);
    if (old.item.id != widget.item.id) _order = _initial();
  }

  void _move(int from, int to) {
    if (to < 0 || to >= _order.length || from == to) return;
    setState(() {
      final id = _order.removeAt(from);
      _order.insert(to, id);
    });
    unawaited(HapticFeedback.selectionClick());
    // A draft stays a draft until confirmed.
    if (widget.value != null) widget.onChanged(List.of(_order));
  }

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final lang = Localizations.localeOf(context).languageCode;
    final onPaper = widget.onPaper;
    final ink = onPaper ? at.ink : at.ivory;
    final soft = onPaper ? at.ink2 : at.ivory2;
    final accent = widget.accent ?? at.hue(AtHue.saffron).ink;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          context.l10n.heartsMostImportantAtTop,
          textAlign: TextAlign.center,
          style: AtType.small.copyWith(color: soft),
        ),
        const SizedBox(height: 12),
        ReorderableListView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          buildDefaultDragHandles: false,
          onReorderItem: _move,
          // The row you are dragging lifts off the page.
          proxyDecorator: (child, index, animation) => AnimatedBuilder(
            animation: animation,
            builder: (context, child) => Transform.scale(
              scale: 1 + .03 * Curves.easeOut.transform(animation.value),
              child: Material(
                color: Colors.transparent,
                elevation: 8 * animation.value,
                shadowColor: Colors.black.withValues(alpha: .5),
                borderRadius: BorderRadius.circular(16),
                child: child,
              ),
            ),
            child: child,
          ),
          children: [
            for (final (i, id) in _order.indexed)
              Padding(
                key: ValueKey('rank-$id'),
                padding: const EdgeInsets.only(bottom: 10),
                child: QuickDragStartListener(
                  index: i,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      color: onPaper ? at.ink.withValues(alpha: .06) : at.felt,
                      border: onPaper
                          ? Border.all(
                              color: i == 0
                                  ? accent
                                  : at.ink.withValues(alpha: .16),
                              width: 1.2,
                            )
                          : Border.all(
                              color: i == 0
                                  ? accent.withValues(alpha: .8)
                                  : at.ivory.withValues(alpha: .12),
                              width: 1.2,
                            ),
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 56),
                      child: Row(
                        children: [
                          // Grab here and drag: no waiting, no long press.
                          ReorderableDragStartListener(
                            index: i,
                            child: Container(
                              key: ValueKey('rank-handle-$id'),
                              width: 40,
                              height: 56,
                              alignment: Alignment.center,
                              child: _Grip(color: soft),
                            ),
                          ),
                          Container(
                            width: 28,
                            height: 28,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: i == 0
                                  ? accent
                                  : ink.withValues(alpha: .12),
                            ),
                            child: Text(
                              '${i + 1}',
                              textScaler: TextScaler.noScaling,
                              style: AtType.cap.copyWith(
                                fontWeight: FontWeight.w700,
                                color: i == 0 ? const Color(0xFF2B0B17) : ink,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              child: Text(
                                widget.item.option(id)?.label.resolve(lang) ??
                                    '',
                                style: AtType.rowTitle.copyWith(
                                  fontSize: 16,
                                  height: 22 / 16,
                                  color: ink,
                                ),
                              ),
                            ),
                          ),
                          _MoveButton(
                            up: true,
                            color: soft,
                            label: context.l10n.heartsMoveUp,
                            onPressed: i == 0 ? null : () => _move(i, i - 1),
                          ),
                          _MoveButton(
                            up: false,
                            color: soft,
                            label: context.l10n.heartsMoveDown,
                            onPressed: i == _order.length - 1
                                ? null
                                : () => _move(i, i + 1),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        if (widget.value == null) ...[
          const SizedBox(height: 6),
          AtButton(
            key: const ValueKey('rank-confirm'),
            label: context.l10n.heartsThisMyOrder,
            kind: onPaper ? AtButtonKind.ink : AtButtonKind.canvas,
            onPressed: () => widget.onChanged(List.of(_order)),
          ),
        ],
      ],
    );
  }
}

/// The three short bars of a drag handle.
class _Grip extends StatelessWidget {
  const _Grip({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: const Size(18, 12), painter: _GripPainter(color));
}

class _GripPainter extends CustomPainter {
  const _GripPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 1.7
      ..strokeCap = StrokeCap.round;
    for (final y in [1.0, size.height / 2, size.height - 1]) {
      canvas.drawLine(Offset(1, y), Offset(size.width - 1, y), p);
    }
  }

  @override
  bool shouldRepaint(_GripPainter old) => old.color != color;
}

class _MoveButton extends StatelessWidget {
  const _MoveButton({
    required this.up,
    required this.color,
    required this.label,
    required this.onPressed,
  });

  final bool up;
  final Color color;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => AtchaPressable(
    onPressed: onPressed,
    semanticLabel: label,
    excludeChildSemantics: true,
    borderRadius: BorderRadius.circular(22),
    minSize: const Size(40, 48),
    builder: (context, state) => SizedBox(
      width: 36,
      height: 48,
      child: Center(
        child: Opacity(
          opacity: onPressed == null ? .3 : 1,
          child: Transform.rotate(
            angle: up ? math.pi : 0,
            child: AtIcon(AtIcons.chevD, size: 22, color: color),
          ),
        ),
      ),
    ),
  );
}
