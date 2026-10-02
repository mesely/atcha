import 'package:flutter/material.dart';

import '../icons.dart';
import '../motion.dart';
import '../theme.dart';
import '../tokens.dart';
import 'pressable.dart';
import 'surfaces.dart';

/// The four reactions a partner can leave on a revealed answer.
enum AtchaReaction {
  heart('heart', AtchaIcons.heart),
  meToo('me_too', AtchaIcons.meToo),
  didntKnow('didnt_know', AtchaIcons.didntKnow),
  letsTalk('lets_talk', AtchaIcons.letsTalk);

  const AtchaReaction(this.apiValue, this.icon);

  /// Value of `p_kind` in the `react` RPC.
  final String apiValue;
  final IconData icon;

  static AtchaReaction? fromApi(String? value) {
    for (final r in values) {
      if (r.apiValue == value) return r;
    }
    return null;
  }

  String label(BuildContext context) {
    final l10n = context.l10n;
    return switch (this) {
      heart => l10n.reactionHeart,
      meToo => l10n.reactionMeToo,
      didntKnow => l10n.reactionDidntKnow,
      letsTalk => l10n.reactionLetsTalk,
    };
  }
}

/// Four large reaction targets for the thumb zone.
///
/// The selected one is the screen's single accent: a rose-lit tile, the
/// glyph switching to its fill style with a small pop.
/// A row of four when every label fits, a 2×2 grid otherwise (narrow phones,
/// large text). The partner's reaction appears as one quiet line beneath.
class ReactionBar extends StatelessWidget {
  const ReactionBar({
    super.key,
    required this.selected,
    required this.onChanged,
    this.partnerName,
    this.partnerReaction,
  });

  final AtchaReaction? selected;

  /// Called with the tapped reaction, or null when the selected one is tapped
  /// again (clears it). Null disables the bar.
  final ValueChanged<AtchaReaction?>? onChanged;
  final String? partnerName;
  final AtchaReaction? partnerReaction;

  @override
  Widget build(BuildContext context) {
    final type = context.type;

    return Semantics(
      container: true,
      label: context.l10n.reactionBarLabel,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              const gap = AtchaSpace.sm;
              final width = constraints.maxWidth;
              final scaler = MediaQuery.textScalerOf(context);
              double widest(TextStyle style) {
                var max = 0.0;
                for (final r in AtchaReaction.values) {
                  final painter = TextPainter(
                    text: TextSpan(text: r.label(context), style: style),
                    textScaler: scaler,
                    maxLines: 1,
                    textDirection: Directionality.of(context),
                  )..layout();
                  if (painter.width > max) max = painter.width;
                  painter.dispose();
                }
                return max;
              }

              // Four across (icon over label) → 2×2 (icon beside label) →
              // one per row, whichever first fits every label unbroken.
              final icon = AtchaIcons.scaled(context, AtchaIcons.size);
              final quarter = (width - gap * 3) / 4;
              final half = (width - gap) / 2;
              // Measured at the selected weight (600), the widest a label
              // ever gets, plus the 1.5 dp selected border on both sides,
              // so selecting never breaks a label mid-word.
              const bold = FontWeight.w600;
              final columns =
                  widest(type.caption.copyWith(fontWeight: bold)) <=
                      quarter - AtchaSpace.lg - 3
                  ? 4
                  : widest(type.subhead.copyWith(fontWeight: bold)) +
                            icon +
                            AtchaSpace.sm * 3 +
                            3 <=
                        half
                  ? 2
                  : 1;

              Widget tile(AtchaReaction r) => _ReactionTile(
                reaction: r,
                selected: selected == r,
                stacked: columns == 4,
                onPressed: onChanged == null
                    ? null
                    : () => onChanged!(selected == r ? null : r),
              );

              const all = AtchaReaction.values;
              return Column(
                children: [
                  for (var start = 0; start < all.length; start += columns) ...[
                    if (start > 0) const SizedBox(height: gap),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (var i = start; i < start + columns; i++) ...[
                          if (i > start) const SizedBox(width: gap),
                          Expanded(child: tile(all[i])),
                        ],
                      ],
                    ),
                  ],
                ],
              );
            },
          ),
          if (partnerName != null && partnerReaction != null) ...[
            const SizedBox(height: AtchaSpace.md),
            Text(
              context.l10n.reactionPartnerSaid(
                partnerName!,
                partnerReaction!.label(context),
              ),
              style: type.subhead.copyWith(color: context.inkSecondary),
            ),
          ],
        ],
      ),
    );
  }
}

class _ReactionTile extends StatelessWidget {
  const _ReactionTile({
    required this.reaction,
    required this.selected,
    required this.stacked,
    required this.onPressed,
  });

  final AtchaReaction reaction;
  final bool selected;

  /// Icon over label (row of four) vs. icon beside label (2×2 grid).
  final bool stacked;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final motion = context.motion;
    final onPaper = context.onPaper;
    final rose = onPaper ? colors.roseDeep : colors.rose;
    final fg = selected ? rose : context.ink;
    final labelColor = selected ? rose : context.inkSecondary;
    final label = Text(
      reaction.label(context),
      style: (stacked ? context.type.caption : context.type.subhead).copyWith(
        color: labelColor,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
      ),
      textAlign: TextAlign.center,
    );
    final icon = AnimatedScale(
      duration: motion.slow,
      curve: motion.reduced ? Curves.linear : AtchaMotion.pop,
      scale: selected ? 1.12 : 1,
      child: Icon(
        selected ? AtchaIcons.fillOf(reaction.icon) : reaction.icon,
        size: AtchaIcons.scaled(context, AtchaIcons.size),
        color: fg,
      ),
    );

    return AtchaPressable(
      onPressed: onPressed,
      selected: selected,
      selectionHaptic: true,
      semanticLabel: reaction.label(context),
      excludeChildSemantics: true,
      builder: (context, state) => AnimatedContainer(
        duration: motion.base,
        curve: motion.curve,
        constraints: const BoxConstraints(minHeight: AtchaSpace.buttonHeight),
        padding: const EdgeInsets.symmetric(
          horizontal: AtchaSpace.sm,
          vertical: AtchaSpace.md,
        ),
        decoration: BoxDecoration(
          color: selected
              ? rose.withValues(alpha: 0.14)
              : context.ink.withValues(alpha: state.highlighted ? 0.1 : 0.05),
          borderRadius: AtchaRadius.mdAll,
          border: Border.all(
            color: selected
                ? rose.withValues(alpha: 0.7)
                : (onPaper ? colors.paperBorder : colors.glassBorder),
            width: selected ? 1.5 : AtchaSpace.hairline,
          ),
        ),
        child: stacked
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  icon,
                  const SizedBox(height: AtchaSpace.sm),
                  label,
                ],
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  icon,
                  const SizedBox(width: AtchaSpace.sm),
                  Flexible(child: label),
                ],
              ),
      ),
    );
  }
}
