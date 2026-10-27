import 'package:flutter/material.dart';

import '../../../../design/design.dart';

/// A few ready words to begin a conversation with, set as equal-width
/// options: a pill whose label may take two lines, centred, never cut off
/// with an ellipsis. Meant for a [BalancedGrid] (three become 2 + 1 across,
/// four become 2 + 2) or a single column on a narrow phone.
class ReplyChoice extends StatelessWidget {
  const ReplyChoice({
    super.key,
    required this.label,
    required this.onPressed,
    this.selected = false,
    this.icon,
    this.hug = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool selected;

  /// A small glyph before the words.
  final IconData? icon;

  /// Hug the words instead of filling the width it is given (a lone pill
  /// beside a title; options in a grid fill their cell).
  final bool hug;

  /// The grid every set of reply choices is laid out in.
  static Widget grid(List<Widget> choices, {double minTileWidth = 148}) =>
      BalancedGrid(
        minTileWidth: minTileWidth,
        spacing: AtchaSpace.sm,
        runSpacing: AtchaSpace.sm,
        children: choices,
      );

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final motion = context.motion;
    return AtchaPressable(
      onPressed: onPressed,
      selected: selected,
      selectionHaptic: true,
      borderRadius: AtchaRadius.pillAll,
      semanticLabel: label,
      excludeChildSemantics: true,
      builder: (context, state) {
        final fg = !state.enabled
            ? colors.textPrimary.withValues(alpha: 0.38)
            : selected
            ? colors.onSelected
            : colors.textSecondary;
        final pill = AnimatedContainer(
          duration: motion.durationSmall,
          curve: motion.curveFunctional,
          // A container with an alignment fills what it is given; a hugging
          // pill takes its words' width.
          alignment: hug ? null : Alignment.center,
          constraints: const BoxConstraints(minHeight: AtchaSpace.minTarget),
          padding: const EdgeInsets.symmetric(
            horizontal: AtchaSpace.lg,
            vertical: AtchaSpace.sm,
          ),
          decoration: BoxDecoration(
            color: selected
                ? colors.selectedFill
                : context.veil(state.highlighted ? 0.15 : 0.085),
            borderRadius: AtchaRadius.pillAll,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: AtchaIcons.scaled(context, 16), color: fg),
                const SizedBox(width: AtchaSpace.xs + 2),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: type.subhead.copyWith(
                    color: fg,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        );
        return hug ? Center(widthFactor: 1, child: pill) : pill;
      },
    );
  }
}
