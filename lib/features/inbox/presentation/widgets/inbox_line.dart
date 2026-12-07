import 'package:flutter/material.dart';

import '../../../../design/design.dart';

/// One row of Bildirimler (an event, or an open round in "Sıra sende"), in
/// the board's list grammar: the source on the left, the title with its
/// quiet lines in the middle, and the time at the end of the title's own
/// line (on its baseline), the unread dot under the time. However many lines
/// the title takes and whether the dot is there, the time sits the same way
/// in every row; the dot hangs under it without moving anything.
class InboxLine extends StatelessWidget {
  const InboxLine({
    super.key,
    required this.leading,
    required this.title,
    required this.time,
    required this.onPressed,
    this.meta,
    this.sub,
    this.dot = false,
    this.dotKey,
    this.titleWeight,
    this.semanticLabel,
  });

  final Widget leading;
  final String title;
  final String? meta;
  final String? sub;

  /// The time, at the end of the title's line.
  final Widget time;

  /// Something new: the rose dot under the time.
  final bool dot;
  final Key? dotKey;
  final FontWeight? titleWeight;
  final VoidCallback onPressed;

  /// What the row reads out; the title when null.
  final String? semanticLabel;

  /// The time's height, and the breath between it and the dot.
  static const double _timeLine = 16;
  static const double _dotGap = 8;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final body = Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: _DashedRule(at.ivory.withValues(alpha: .12)),
      ),
      child: Row(
        children: [
          leading,
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: AtType.rowTitle.copyWith(
                          color: at.ivory,
                          fontWeight: titleWeight,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Stack(
                      clipBehavior: Clip.none,
                      alignment: AlignmentDirectional.topEnd,
                      children: [
                        time,
                        if (dot)
                          PositionedDirectional(
                            top: _timeLine + _dotGap,
                            end: 0,
                            child: Container(
                              key: dotKey,
                              width: 9,
                              height: 9,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: at.hue(AtHue.rose).deep,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
                if (meta != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      meta!,
                      style: AtType.cap.copyWith(color: at.ivory3),
                    ),
                  ),
                if (sub != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      sub!,
                      style: AtType.small.copyWith(color: at.ivory2),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: semanticLabel ?? title,
      excludeChildSemantics: true,
      scaleOnPress: false,
      builder: (context, state) => body,
    );
  }
}

/// The 1.6 px dashed rule under a row (the board's list rule).
class _DashedRule extends BoxBorder {
  const _DashedRule(this.color);

  final Color color;

  @override
  BorderSide get bottom => BorderSide(color: color, width: 1.6);

  @override
  BorderSide get top => BorderSide.none;

  @override
  bool get isUniform => false;

  @override
  EdgeInsetsGeometry get dimensions => const EdgeInsets.only(bottom: 1.6);

  @override
  ShapeBorder scale(double t) => this;

  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    TextDirection? textDirection,
    BoxShape shape = BoxShape.rectangle,
    BorderRadius? borderRadius,
  }) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.6;
    final y = rect.bottom - .8;
    for (var x = rect.left; x < rect.right; x += 8) {
      canvas.drawLine(
        Offset(x, y),
        Offset((x + 5).clamp(rect.left, rect.right), y),
        paint,
      );
    }
  }
}
