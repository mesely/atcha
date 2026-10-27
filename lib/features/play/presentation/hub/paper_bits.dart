import 'package:flutter/material.dart';

import '../../../../design/design.dart';

/// [child] with the board's 1.6 pt dashed rule under it (a row of a list on
/// paper: `border-bottom: 1.6px dashed`).
class DashedRuleBelow extends StatelessWidget {
  const DashedRuleBelow({super.key, required this.color, required this.child});

  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(foregroundPainter: _RulePainter(color), child: child);
}

class _RulePainter extends CustomPainter {
  const _RulePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.6;
    final y = size.height - .8;
    for (var x = 0.0; x < size.width; x += 8) {
      canvas.drawLine(
        Offset(x, y),
        Offset((x + 5).clamp(0, size.width), y),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_RulePainter old) => old.color != color;
}

/// A paper sheet that rises from the bottom (the board's `neden`): paper, a
/// 30 pt top corner, a long shadow, and a drag handle. [child] is its
/// content on the 24 pt gutter.
class PaperSheet extends StatelessWidget {
  const PaperSheet({super.key, required this.child, this.sheetKey});

  final Widget child;
  final Key? sheetKey;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return DecoratedBox(
      key: sheetKey,
      decoration: BoxDecoration(
        color: at.paper,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x80000000),
            offset: Offset(0, -20),
            blurRadius: 40,
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(24, 14, 24, bottom > 0 ? 8 : 24),
          child: DefaultTextStyle.merge(
            style: TextStyle(color: at.ink),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 5,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: at.ink3.withValues(alpha: .5),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Opens [builder]'s content in a [PaperSheet].
Future<T?> showPaperSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  Key? sheetKey,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: Colors.transparent,
  elevation: 0,
  builder: (sheet) => PaperSheet(sheetKey: sheetKey, child: builder(sheet)),
);
