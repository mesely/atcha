import 'package:flutter/material.dart';

import '../../../../design/design.dart';

/// A few ready words to begin a conversation with, or one of a few ways to
/// choose, set as equal-width options: a pill whose label may take two
/// lines, centred, never cut off with an ellipsis. Meant for a
/// [BalancedGrid] (three become 2 + 1 across, four become 2 + 2) or a
/// single column on a narrow phone.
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

  /// A small thread-line glyph (an [AtIcons] name) before the words.
  final String? icon;

  /// Hug the words instead of filling the width it is given (a lone pill
  /// beside a title; options in a grid fill their cell).
  final bool hug;

  /// The grid every set of reply choices is laid out in.
  static Widget grid(List<Widget> choices, {double minTileWidth = 148}) =>
      BalancedGrid(
        minTileWidth: minTileWidth,
        spacing: 8,
        runSpacing: 8,
        children: choices,
      );

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final motion = context.motion;
    final rose = at.hue(AtHue.rose);
    return AtchaPressable(
      onPressed: onPressed,
      selected: selected,
      selectionHaptic: true,
      borderRadius: BorderRadius.circular(24),
      semanticLabel: label,
      excludeChildSemantics: true,
      builder: (context, state) {
        final fg = !state.enabled
            ? at.ivory.withValues(alpha: 0.38)
            : selected
            ? const Color(0xFF2B0B17)
            : at.ivory;
        final pill = AnimatedContainer(
          duration: motion.durationSmall,
          curve: motion.curveFunctional,
          // A container with an alignment fills what it is given; a hugging
          // pill takes its words' width.
          alignment: hug ? null : Alignment.center,
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          decoration: ShapeDecoration(
            color: selected
                ? rose.ink
                : at.ivory.withValues(alpha: state.highlighted ? 0.14 : 0.08),
            shape: StadiumBorder(
              side: selected
                  ? BorderSide.none
                  : BorderSide(
                      color: at.ivory.withValues(alpha: 0.2),
                      width: 1.2,
                    ),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                AtIcon(icon!, size: 16, color: fg),
                const SizedBox(width: 6),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: AtType.small.copyWith(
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
