import 'package:flutter/material.dart';

import '../../../../design/design.dart';

/// The bookmark that keeps a revealed answer in your shared history. The
/// confirmation is in place: the glyph fills and says so.
class SaveToggle extends StatelessWidget {
  const SaveToggle({
    super.key,
    required this.saved,
    required this.onPressed,
    this.compact = false,
  });

  final bool saved;
  final VoidCallback onPressed;

  /// Top-bar size (44 dp) instead of an action-row button (56 dp).
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final ink = context.onPaper ? colors.onPaper : colors.textPrimary;
    return AtchaPressable(
      onPressed: onPressed,
      selected: saved,
      semanticLabel: saved ? l10n.revealSaved : l10n.revealSave,
      excludeChildSemantics: true,
      haptic: AtchaHaptic.selection,
      borderRadius: AtchaRadius.pillAll,
      builder: (context, state) => AnimatedContainer(
        duration: context.motion.base,
        curve: context.motion.snapCurve,
        height: compact
            ? AtchaSpace.buttonHeightCompact
            : AtchaSpace.buttonHeight,
        padding: EdgeInsets.symmetric(
          horizontal: compact ? AtchaSpace.md : AtchaSpace.lg,
        ),
        decoration: BoxDecoration(
          borderRadius: AtchaRadius.pillAll,
          color: saved
              ? colors.roseDeep.withValues(alpha: context.onPaper ? 0.1 : 0.2)
              : Colors.transparent,
          border: Border.all(
            color: saved
                ? colors.roseDeep.withValues(alpha: 0.4)
                : ink.withValues(alpha: 0.18),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              saved ? AtchaIcons.bookmarkFill : AtchaIcons.bookmark,
              size: AtchaIcons.scaled(context, AtchaIcons.size),
              color: saved
                  ? (context.onPaper ? colors.roseDeep : colors.rose)
                  : ink,
            ),
            AnimatedSize(
              duration: context.motion.base,
              curve: context.motion.curve,
              child: saved
                  ? Padding(
                      padding: const EdgeInsetsDirectional.only(
                        start: AtchaSpace.sm,
                      ),
                      child: Text(
                        l10n.revealSaved,
                        style: context.type.buttonSmall.copyWith(
                          color: context.onPaper
                              ? colors.roseDeep
                              : colors.rose,
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}
