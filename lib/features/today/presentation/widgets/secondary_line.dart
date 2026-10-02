import 'package:flutter/material.dart';

import '../../../../design/design.dart';

/// Today's one quiet secondary line: text and a small arrow, a full
/// 48 dp target, never a card or a chip.
class TodaySecondaryLine extends StatelessWidget {
  const TodaySecondaryLine({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: label,
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.smAll,
      builder: (context, state) => Padding(
        padding: const EdgeInsets.symmetric(vertical: AtchaSpace.md),
        child: Row(
          children: [
            Flexible(
              child: Text(
                label,
                style: context.type.bodySmall.copyWith(
                  color: state.highlighted
                      ? colors.textPrimary
                      : colors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(width: AtchaSpace.sm),
            Icon(
              AtchaIcons.forward,
              size: AtchaIcons.scaled(context, AtchaIcons.sizeSmall),
              color: colors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
