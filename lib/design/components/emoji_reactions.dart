import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../icons.dart';
import '../motion.dart';
import '../theme.dart';
import '../tokens.dart';
import 'overlays.dart';
import 'pressable.dart';
import 'surfaces.dart';

/// One emoji on something you both answered: who chose it, how many.
@immutable
class AtchaEmojiReaction {
  const AtchaEmojiReaction({
    required this.emoji,
    required this.count,
    required this.mine,
    this.partner = false,
  });

  final String emoji;
  final int count;

  /// You chose it (tapping it takes it back).
  final bool mine;

  /// Your partner chose it.
  final bool partner;
}

/// The emoji a person can reach in one tap from the picker's first row.
const atchaQuickEmoji = ['❤️', '😂', '😍', '🔥', '😏', '🥵', '😈', '🥹'];

/// The picker's grid, by mood. Any other emoji can be typed.
const atchaEmojiGroups = <(String, List<String>)>[
  (
    'love',
    [
      '❤️', '🧡', '💛', '💚', '💙', '💜', '🤍', '🖤', '💕', '💞', '💖', '💘', //
      '😍', '🥰', '😘', '😚', '🫶', '💋', '🌹', '💐',
    ],
  ),
  (
    'spicy',
    [
      '😏', '😈', '🥵', '🔥', '🫦', '💋', '😘', '😩', '🥴', '🤤', '😻', '😽', //
      '🍑', '🍆', '💦', '👅', '🍓', '🍒', '🍌', '🫣', '🙈', '👙', '🖤', '🔞',
    ],
  ),
  (
    'laugh',
    [
      '😂', '🤣', '😆', '😅', '😄', '😁', '😊', '🙂', '😉', '😜', '🤪', '😝', //
      '🙃', '😏', '🤭', '😇',
    ],
  ),
  (
    'feel',
    [
      '🥹', '😭', '😢', '🥺', '😮', '😯', '😲', '🤯', '😳', '🫣', '😬', '😤', //
      '😡', '🙄', '😴', '🤤',
    ],
  ),
  ('think', ['🤔', '🧐', '🤨', '😶', '🫠', '🤷', '🙈', '👀', '💭', '💬']),
  (
    'hands',
    ['👏', '🙌', '👍', '👎', '🤝', '🙏', '💪', '✌️', '🤞', '👌', '🫡', '🤗'],
  ),
  (
    'party',
    ['🔥', '✨', '🎉', '🥳', '🎊', '💯', '⭐', '🌟', '☀️', '🌈', '🍀', '🎯'],
  ),
  (
    'things',
    ['☕', '🍷', '🍕', '🍿', '🎬', '🎵', '✈️', '🏖️', '🏔️', '🏠', '🐶', '🐱'],
  ),
];

/// Whether [text] can be a reaction: what the server accepts (some
/// non-ASCII, no spaces or markup, at most 16 UTF-16 units).
bool isReactionEmoji(String text) {
  final t = text.trim();
  if (t.isEmpty || t.length > 16) return false;
  if (!t.runes.any((r) => r > 0x7F)) return false;
  return !RegExp(r'''[\s<>"'\\]''').hasMatch(t);
}

/// Reactions as compact chips (emoji and count, yours lit) and a "+" that
/// opens the emoji picker. Tapping a chip turns your own reaction with that
/// emoji on or off; a person can leave as many different emoji as they like.
class EmojiReactionBar extends StatelessWidget {
  const EmojiReactionBar({
    super.key,
    required this.reactions,
    required this.onToggle,
    this.partnerName,
    this.compact = false,
  });

  final List<AtchaEmojiReaction> reactions;

  /// Called with the emoji and whether it should now be on for you. Null
  /// shows the reactions read-only.
  final void Function(String emoji, bool on)? onToggle;
  final String? partnerName;

  /// Smaller chips (a history row).
  final bool compact;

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
      spacing: AtchaSpace.sm,
      runSpacing: AtchaSpace.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final r in reactions)
          _ReactionChip(
            key: ValueKey(r.emoji),
            reaction: r,
            compact: compact,
            partnerName: partnerName,
            onPressed: toggle == null ? null : () => toggle(r.emoji, !r.mine),
          ),
        if (toggle != null)
          _AddChip(compact: compact, onPressed: () => _pick(context)),
      ],
    );
  }
}

class _ReactionChip extends StatelessWidget {
  const _ReactionChip({
    super.key,
    required this.reaction,
    required this.compact,
    required this.onPressed,
    this.partnerName,
  });

  final AtchaEmojiReaction reaction;
  final bool compact;
  final String? partnerName;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    final r = reaction;
    final who = [
      if (r.mine) l10n.you,
      if (r.partner && partnerName != null) partnerName!,
    ].join(', ');
    final height = compact ? 28.0 : 34.0;
    return AtchaPressable(
      onPressed: onPressed,
      selected: r.mine,
      selectionHaptic: true,
      pressScale: 0.92,
      borderRadius: AtchaRadius.pillAll,
      minSize: Size(height, compact ? height : AtchaSpace.minTarget),
      semanticLabel: l10n.reactionChipSemantics(r.emoji, r.count, who),
      excludeChildSemantics: true,
      builder: (context, state) => TweenAnimationBuilder<double>(
        // A new chip pops in; the count changes in place.
        tween: Tween(begin: 0.6, end: 1),
        duration: context.motion.base,
        curve: context.reduceMotion ? Curves.linear : AtchaMotion.pop,
        builder: (context, scale, child) =>
            Transform.scale(scale: scale, child: child),
        child: AnimatedContainer(
          duration: context.motion.fast,
          height: height,
          padding: EdgeInsets.symmetric(
            horizontal: compact ? AtchaSpace.sm : AtchaSpace.md - 2,
          ),
          decoration: BoxDecoration(
            borderRadius: AtchaRadius.pillAll,
            color: r.mine
                ? colors.rose.withValues(alpha: 0.22)
                : context.veil(0.07),
            border: Border.all(
              color: r.mine
                  ? colors.rose.withValues(alpha: 0.75)
                  : context.veil(0.1),
              width: r.mine ? 1.2 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                r.emoji,
                style: TextStyle(fontSize: compact ? 14 : 17, height: 1),
                textScaler: TextScaler.noScaling,
              ),
              if (r.count > 1) ...[
                const SizedBox(width: AtchaSpace.xs),
                Text(
                  '${r.count}',
                  style: context.type
                      .tabular(compact ? type.caption : type.footnote)
                      .copyWith(
                        color: r.mine
                            ? colors.textPrimary
                            : colors.textSecondary,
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

class _AddChip extends StatelessWidget {
  const _AddChip({required this.compact, required this.onPressed});

  final bool compact;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final height = compact ? 28.0 : 34.0;
    return AtchaPressable(
      onPressed: onPressed,
      pressScale: 0.92,
      borderRadius: AtchaRadius.pillAll,
      minSize: Size(height, compact ? height : AtchaSpace.minTarget),
      semanticLabel: context.l10n.reactionAdd,
      excludeChildSemantics: true,
      builder: (context, state) => Container(
        height: height,
        padding: EdgeInsets.symmetric(
          horizontal: compact ? AtchaSpace.sm : AtchaSpace.md - 2,
        ),
        decoration: BoxDecoration(
          borderRadius: AtchaRadius.pillAll,
          border: Border.all(color: context.veil(0.16)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              AtchaIcons.reactions,
              size: compact ? 15 : 18,
              color: colors.textSecondary,
            ),
            const SizedBox(width: 2),
            Icon(
              AtchaIcons.add,
              size: compact ? 11 : 13,
              color: colors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

/// The emoji picker: a quick row, a grid by mood, and a field for any other
/// emoji from the keyboard. Returns the chosen emoji (or null).
Future<String?> showEmojiPicker(
  BuildContext context, {
  Set<String> selected = const {},
}) => showAtchaBottomSheet<String>(
  context,
  title: context.l10n.reactionPickerTitle,
  builder: (context) => _EmojiPicker(selected: selected),
);

class _EmojiPicker extends StatefulWidget {
  const _EmojiPicker({required this.selected});

  final Set<String> selected;

  @override
  State<_EmojiPicker> createState() => _EmojiPickerState();
}

class _EmojiPickerState extends State<_EmojiPicker> {
  final _field = TextEditingController();

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  void _choose(String emoji) {
    unawaited(HapticFeedback.selectionClick());
    Navigator.of(context).pop(emoji);
  }

  void _submitTyped() {
    final text = _field.text.trim();
    if (isReactionEmoji(text)) _choose(text);
  }

  Widget _cell(String emoji, {double size = 26}) {
    final on = widget.selected.contains(emoji);
    return AtchaPressable(
      onPressed: () => _choose(emoji),
      selected: on,
      pressScale: 0.88,
      semanticLabel: emoji,
      excludeChildSemantics: true,
      builder: (context, state) => Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: AtchaRadius.mdAll,
          color: on ? context.colors.rose.withValues(alpha: 0.22) : null,
        ),
        child: Text(
          emoji,
          style: TextStyle(fontSize: size, height: 1),
          textScaler: TextScaler.noScaling,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    final height = MediaQuery.sizeOf(context).height * 0.56;
    String groupLabel(String id) => switch (id) {
      'love' => l10n.reactionGroupLove,
      'spicy' => l10n.reactionGroupSpicy,
      'laugh' => l10n.reactionGroupLaugh,
      'feel' => l10n.reactionGroupFeel,
      'think' => l10n.reactionGroupThink,
      'hands' => l10n.reactionGroupHands,
      'party' => l10n.reactionGroupParty,
      _ => l10n.reactionGroupThings,
    };
    return SizedBox(
      height: height,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final e in atchaQuickEmoji)
                  Expanded(child: _cell(e, size: 28)),
              ],
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AtchaSpace.md),
              child: TextField(
                controller: _field,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submitTyped(),
                maxLength: 16,
                style: type.body.copyWith(color: colors.textPrimary),
                decoration: InputDecoration(
                  counterText: '',
                  hintText: l10n.reactionTypeHint,
                  isDense: true,
                  suffixIcon: IconButton(
                    tooltip: l10n.reactionAdd,
                    icon: Icon(AtchaIcons.check, color: colors.textSecondary),
                    onPressed: _submitTyped,
                  ),
                ),
              ),
            ),
          ),
          for (final (id, emoji) in atchaEmojiGroups) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(
                  top: AtchaSpace.sm,
                  bottom: AtchaSpace.xs,
                ),
                child: Text(
                  groupLabel(id),
                  style: type.footnote.copyWith(color: colors.textTertiary),
                ),
              ),
            ),
            SliverGrid.count(
              crossAxisCount: 8,
              children: [for (final e in emoji) _cell(e)],
            ),
          ],
        ],
      ),
    );
  }
}
