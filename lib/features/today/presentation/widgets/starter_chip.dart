import 'package:flutter/material.dart';

import '../../../../design/design.dart';

/// One way to begin: the board's chip on paper. At large text it grows into a
/// rounded line pair instead of running off the paper; its touch target is
/// 44 pt high (the chip itself 32).
class TodayStarterChip extends StatelessWidget {
  const TodayStarterChip(
    this.label, {
    super.key,
    required this.maxWidth,
    required this.onPressed,
  });

  final String label;
  final double maxWidth;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth, minHeight: 44),
      child: AtchaPressable(
        onPressed: onPressed,
        borderRadius: BorderRadius.circular(15),
        semanticLabel: label,
        excludeChildSemantics: true,
        minSize: const Size(44, 44),
        builder: (context, state) => Center(
          widthFactor: 1,
          child: Container(
            constraints: const BoxConstraints(minHeight: 32),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: ShapeDecoration(
              color: at.ink.withValues(alpha: state.pressed ? .10 : 0),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
                side: BorderSide(
                  color: at.ink.withValues(alpha: .4),
                  width: 1.2,
                ),
              ),
            ),
            child: Text(label, style: AtType.cap.copyWith(color: at.ink)),
          ),
        ),
      ),
    );
  }
}
