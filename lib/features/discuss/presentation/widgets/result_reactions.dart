import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../design/design.dart';

/// What the two of you put on a result: round chips (the emoji, how many,
/// yours lit in the section's rose) and a last one that opens the emoji
/// picker. The chips are solid, so they can hang on the edge of a paper. Tapping a chip puts your own reaction with that emoji on or off.
/// The heart and the smile are the board's own icons.
class ResultReactions extends StatelessWidget {
  const ResultReactions({
    super.key,
    required this.reactions,
    required this.onToggle,
    this.partnerName,
  });

  final List<AtchaEmojiReaction> reactions;

  /// Called with the emoji and whether it should now be on for you. Null
  /// shows the reactions read-only.
  final void Function(String emoji, bool on)? onToggle;
  final String? partnerName;

  Future<void> _pick(BuildContext context) async {
    final mine = {
      for (final r in reactions)
        if (r.mine) r.emoji,
    };
    final picked = await showEmojiPicker(context, selected: mine);
    if (picked == null) return;
    onToggle?.call(picked, !mine.contains(picked));
  }

  @override
  Widget build(BuildContext context) {
    final toggle = onToggle;
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final r in reactions)
          _Chip(
            key: ValueKey(r.emoji),
            reaction: r,
            partnerName: partnerName,
            onPressed: toggle == null ? null : () => toggle(r.emoji, !r.mine),
          ),
        if (toggle != null) _Add(onPressed: () => unawaited(_pick(context))),
      ],
    );
  }
}

Widget _glyph(BuildContext context, String emoji, double size) {
  final at = context.at;
  return switch (emoji) {
    '❤️' ||
    '♥️' ||
    '❤' => AtIcon(AtIcons.heart, size: size + 2, color: at.hue(AtHue.nar).ink),
    '🙂' || '😊' || '☺️' => AtIcon(
      AtIcons.smile,
      size: size + 2,
      color: at.hue(AtHue.saffron).ink,
    ),
    _ => Text(
      emoji,
      style: TextStyle(fontSize: size, height: 1),
      textScaler: TextScaler.noScaling,
    ),
  };
}

class _Chip extends StatelessWidget {
  const _Chip({
    super.key,
    required this.reaction,
    required this.onPressed,
    this.partnerName,
  });

  final AtchaEmojiReaction reaction;
  final String? partnerName;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final l10n = context.l10n;
    final rose = at.hue(AtHue.rose);
    final r = reaction;
    final who = [
      if (r.mine) l10n.you,
      if (r.partner && partnerName != null) partnerName!,
    ].join(', ');
    return AtchaPressable(
      onPressed: onPressed,
      selected: r.mine,
      selectionHaptic: true,
      pressScale: 0.92,
      borderRadius: BorderRadius.circular(18),
      minSize: const Size(36, 48),
      semanticLabel: l10n.reactionChipSemantics(r.emoji, r.count, who),
      excludeChildSemantics: true,
      // The chip keeps its 34 pt; the 48 pt target is around it.
      builder: (context, state) => Center(
        widthFactor: 1,
        heightFactor: 1,
        child: Container(
          height: 34,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: ShapeDecoration(
            // Solid: the chips sit half on the paper they hang from.
            color: Color.alphaBlend(
              r.mine
                  ? rose.ink.withValues(alpha: 0.22)
                  : at.ivory.withValues(alpha: 0.08),
              at.wine1,
            ),
            shape: StadiumBorder(
              side: BorderSide(
                color: r.mine ? rose.ink : at.ivory.withValues(alpha: 0.2),
                width: r.mine ? 1.5 : 1.2,
              ),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _glyph(context, r.emoji, 17),
              if (r.count > 1) ...[
                const SizedBox(width: 6),
                Text(
                  '${r.count}',
                  style: AtType.cap.copyWith(
                    color: r.mine ? at.ivory : at.ivory2,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Add extends StatelessWidget {
  const _Add({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return AtchaPressable(
      onPressed: onPressed,
      pressScale: 0.92,
      borderRadius: BorderRadius.circular(18),
      minSize: const Size(36, 48),
      semanticLabel: context.l10n.reactionAdd,
      excludeChildSemantics: true,
      // The chip keeps its 34 pt; the 48 pt target is around it.
      builder: (context, state) => Center(
        widthFactor: 1,
        heightFactor: 1,
        child: Container(
          height: 34,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: ShapeDecoration(
            color: at.wine1,
            shape: StadiumBorder(
              side: BorderSide(
                color: at.ivory.withValues(alpha: 0.2),
                width: 1.2,
              ),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AtIcon(AtIcons.smile, size: 17, color: at.ivory2),
              const SizedBox(width: 3),
              AtIcon(AtIcons.plus, size: 12, color: at.ivory2),
            ],
          ),
        ),
      ),
    );
  }
}
