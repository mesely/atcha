import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../art/art.dart';
import '../icons.dart';
import '../motion.dart';
import '../theme.dart';
import '../tokens.dart';
import 'avatars.dart';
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

/// Four reactions as expressive bubbles: each one its 3D object on a small
/// glass disc, the label under it, in one row that fits a 360 pt phone.
///
/// Choosing one lands it: the disc lights rose (the view's single accent),
/// the object springs up with a little wiggle and a ring ripples out; the
/// other three step back. Your partner's pick wears their circle on its
/// disc, and a quiet line under the row says it in words.
///
/// When the labels can't fit one row (large text) the bubbles become pills
/// (object beside label), two per row, then one per row.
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

  /// The glass disc behind each object.
  static const double bubble = AtchaSpace.x4l - AtchaSpace.xs;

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
              double measure(String text, TextStyle style) {
                final painter = TextPainter(
                  text: TextSpan(text: text, style: style),
                  textScaler: scaler,
                  maxLines: 1,
                  textDirection: Directionality.of(context),
                )..layout();
                final w = painter.width;
                painter.dispose();
                return w;
              }

              // Measured at the selected weight (600), the widest a label
              // ever gets, so selecting never breaks a label mid-word.
              const bold = FontWeight.w600;
              final caption = type.caption.copyWith(fontWeight: bold);
              final subhead = type.subhead.copyWith(fontWeight: bold);
              var rowWidth = AtchaSpace.md * 3;
              var widestPill = 0.0;
              for (final r in AtchaReaction.values) {
                final label = r.label(context);
                rowWidth += math.max(measure(label, caption), bubble);
                widestPill = math.max(widestPill, measure(label, subhead));
              }
              final pillObject = AtchaIcons.scaled(context, AtchaSpace.x2l);
              widestPill += pillObject + AtchaSpace.sm * 3 + 3;
              final columns = rowWidth <= width
                  ? 4
                  : widestPill <= (width - gap) / 2
                  ? 2
                  : 1;

              void tap(AtchaReaction r) => onChanged!(selected == r ? null : r);
              final enabled = onChanged != null;
              final partnerPick = partnerName == null ? null : partnerReaction;

              if (columns == 4) {
                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AtchaSpace.readable * 0.72,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final r in AtchaReaction.values)
                          _ReactionBubble(
                            reaction: r,
                            selected: selected == r,
                            dimmed:
                                selected != null &&
                                selected != r &&
                                partnerPick != r,
                            partnerName: partnerPick == r ? partnerName : null,
                            onPressed: enabled ? () => tap(r) : null,
                          ),
                      ],
                    ),
                  ),
                );
              }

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
                          Expanded(
                            child: _ReactionPill(
                              reaction: all[i],
                              selected: selected == all[i],
                              objectSize: pillObject,
                              partnerName: partnerPick == all[i]
                                  ? partnerName
                                  : null,
                              onPressed: enabled ? () => tap(all[i]) : null,
                            ),
                          ),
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
            Row(
              children: [
                Avatar(
                  initial: partnerName,
                  role: AvatarRole.partner,
                  size: AtchaSpace.lg + AtchaSpace.xs,
                ),
                const SizedBox(width: AtchaSpace.sm),
                Expanded(
                  child: Text(
                    context.l10n.reactionPartnerSaid(
                      partnerName!,
                      partnerReaction!.label(context),
                    ),
                    style: type.subhead.copyWith(color: context.inkSecondary),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Colors for a reaction disc, on wine or on paper.
class _Look {
  factory _Look(
    BuildContext context, {
    required bool selected,
    required bool hot,
  }) {
    final colors = context.colors;
    final onPaper = context.onPaper;
    final rose = onPaper ? colors.roseDeep : colors.rose;
    return _Look._(
      rose: rose,
      fill: selected
          ? rose.withValues(alpha: onPaper ? 0.16 : 0.2)
          : context.ink.withValues(alpha: hot ? 0.12 : 0.06),
      border: selected
          ? rose.withValues(alpha: 0.75)
          : (onPaper ? colors.paperBorder : colors.glassBorder),
      gap: onPaper ? colors.paper : colors.backgroundPrimary,
      label: selected ? rose : context.inkSecondary,
      glow: selected ? colors.glowShadow(rose, strength: 0.8) : const [],
    );
  }

  const _Look._({
    required this.rose,
    required this.fill,
    required this.border,
    required this.gap,
    required this.label,
    required this.glow,
  });

  final Color rose;
  final Color fill;
  final Color border;
  final Color gap;
  final Color label;
  final List<BoxShadow> glow;
}

/// One reaction in the row: the object on its disc, the label under it.
class _ReactionBubble extends StatefulWidget {
  const _ReactionBubble({
    required this.reaction,
    required this.selected,
    required this.dimmed,
    required this.partnerName,
    required this.onPressed,
  });

  final AtchaReaction reaction;
  final bool selected;

  /// Another reaction is chosen: this one steps back.
  final bool dimmed;

  /// Set when this is your partner's reaction: their circle on the disc.
  final String? partnerName;
  final VoidCallback? onPressed;

  @override
  State<_ReactionBubble> createState() => _ReactionBubbleState();
}

class _ReactionBubbleState extends State<_ReactionBubble>
    with SingleTickerProviderStateMixin {
  /// The landing: 0 → 1 once, each time this reaction gets chosen.
  late final AnimationController _land = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 720),
    value: 1,
  );

  @override
  void didUpdateWidget(_ReactionBubble old) {
    super.didUpdateWidget(old);
    if (widget.selected && !old.selected && !context.motion.reduced) {
      _land.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _land.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final motion = context.motion;
    final type = context.type;
    const side = ReactionBar.bubble;
    final label = widget.reaction.label(context);
    final object = AtchaObject.forReaction(widget.reaction.apiValue);
    return AtchaPressable(
      onPressed: widget.onPressed,
      selected: widget.selected,
      selectionHaptic: true,
      semanticLabel: label,
      excludeChildSemantics: true,
      builder: (context, state) {
        final look = _Look(
          context,
          selected: widget.selected,
          hot: state.highlighted,
        );
        return AnimatedOpacity(
          duration: motion.base,
          opacity: widget.dimmed ? 0.62 : 1,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox.square(
                dimension: side,
                child: AnimatedBuilder(
                  animation: _land,
                  builder: (context, _) {
                    final t = _land.value;
                    final landing = widget.selected && t < 1;
                    // Up past its rest and back (a spring), with a wiggle
                    // that dies out, while a rose ring ripples away.
                    final rest = widget.selected ? 1.1 : 1.0;
                    final scale = landing
                        ? rest + 0.32 * math.sin(math.pi * t) * (1 - t)
                        : rest;
                    final turn = landing
                        ? 0.22 * math.sin(t * math.pi * 3) * (1 - t)
                        : 0.0;
                    return Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.center,
                      children: [
                        if (landing)
                          Positioned.fill(
                            child: Transform.scale(
                              scale: 1 + 0.55 * t,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: look.rose.withValues(
                                      alpha: 0.6 * (1 - t),
                                    ),
                                    width: 2,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        Positioned.fill(
                          child: AnimatedContainer(
                            duration: motion.base,
                            curve: motion.curve,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: look.fill,
                              border: Border.all(
                                color: look.border,
                                width: widget.selected
                                    ? 1.5
                                    : AtchaSpace.hairline,
                              ),
                              boxShadow: look.glow,
                            ),
                          ),
                        ),
                        Transform.rotate(
                          angle: turn,
                          child: Transform.scale(
                            scale: scale,
                            child: Image.asset(
                              object.assetPath,
                              width: side * 0.6,
                              height: side * 0.6,
                              excludeFromSemantics: true,
                              gaplessPlayback: true,
                            ),
                          ),
                        ),
                        if (widget.partnerName != null)
                          Positioned(
                            right: -AtchaSpace.xs,
                            bottom: -AtchaSpace.xxs,
                            child: Avatar(
                              initial: widget.partnerName,
                              role: AvatarRole.partner,
                              size: AtchaSpace.lg + AtchaSpace.xs,
                              gapColor: look.gap,
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: AtchaSpace.sm),
              Text(
                label,
                maxLines: 1,
                softWrap: false,
                style: type.caption.copyWith(
                  color: look.label,
                  fontWeight: widget.selected
                      ? FontWeight.w600
                      : FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      },
    );
  }
}

/// A reaction as a pill (object beside label), for large text.
class _ReactionPill extends StatelessWidget {
  const _ReactionPill({
    required this.reaction,
    required this.selected,
    required this.objectSize,
    required this.partnerName,
    required this.onPressed,
  });

  final AtchaReaction reaction;
  final bool selected;
  final double objectSize;
  final String? partnerName;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final motion = context.motion;
    final label = reaction.label(context);
    return AtchaPressable(
      onPressed: onPressed,
      selected: selected,
      selectionHaptic: true,
      semanticLabel: label,
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.pillAll,
      builder: (context, state) {
        final look = _Look(context, selected: selected, hot: state.highlighted);
        return AnimatedContainer(
          duration: motion.base,
          curve: motion.curve,
          constraints: const BoxConstraints(minHeight: AtchaSpace.buttonHeight),
          padding: const EdgeInsets.all(AtchaSpace.sm),
          decoration: BoxDecoration(
            color: look.fill,
            borderRadius: AtchaRadius.pillAll,
            border: Border.all(
              color: look.border,
              width: selected ? 1.5 : AtchaSpace.hairline,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedScale(
                duration: motion.slow,
                curve: motion.reduced ? Curves.linear : AtchaMotion.pop,
                scale: selected ? 1.15 : 1,
                child: Image.asset(
                  AtchaObject.forReaction(reaction.apiValue).assetPath,
                  width: objectSize,
                  height: objectSize,
                  excludeFromSemantics: true,
                ),
              ),
              const SizedBox(width: AtchaSpace.sm),
              Flexible(
                child: Text(
                  label,
                  style: context.type.subhead.copyWith(
                    color: look.label,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              if (partnerName != null) ...[
                const SizedBox(width: AtchaSpace.xs),
                Avatar(
                  initial: partnerName,
                  role: AvatarRole.partner,
                  size: AtchaSpace.lg + AtchaSpace.xs,
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
