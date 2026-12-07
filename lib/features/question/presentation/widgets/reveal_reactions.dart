import 'package:flutter/material.dart';

import '../../../../design/design.dart';
import 'session_faces.dart';

/// The three reactions that have a button of their own under the opened
/// answers, and the emoji each stands for. Anything else a person reacted
/// with is shown as a small chip beside them.
const revealQuickReactions = <(String emoji, String icon, AtHue hue)>[
  ('❤️', AtIcons.heart, AtHue.nar),
  ('🙌', AtIcons.hand, AtHue.saffron),
  ('💡', AtIcons.bulb, AtHue.cini),
];

/// The board's own drawing for an emoji someone reacted with, so a reaction
/// reads in the same line art as the buttons; null keeps the emoji itself.
String? reactionIcon(String emoji) => switch (emoji) {
  '😂' || '🤣' || '😄' || '😁' || '😊' || '🙂' || '😀' => AtIcons.smile,
  '⭐' || '🌟' || '✨' => AtIcons.star,
  '🎁' => AtIcons.gift,
  '👋' => AtIcons.wave,
  '🌱' => AtIcons.sprout,
  '☀️' || '🌞' => AtIcons.sun,
  '🌙' => AtIcons.moon,
  '💌' || '✉️' => AtIcons.envelope,
  _ => null,
};

/// The board's row of round reaction buttons: a heart, a hand, a bulb, and a
/// speech bubble that takes you to the message field. A reaction of yours is
/// filled with its hue; every reaction carries the small face of whoever left
/// it. Hold
/// a button (or use the "+" next to other reactions) for any other emoji.
class RevealReactions extends StatelessWidget {
  const RevealReactions({
    super.key,
    required this.reactions,
    required this.partnerName,
    required this.onToggle,
    required this.onTalk,
    required this.onPickOther,
  });

  final List<AtchaEmojiReaction> reactions;
  final String partnerName;
  final void Function(String emoji, bool on) onToggle;

  /// The speech bubble: bring the message field up.
  final VoidCallback onTalk;

  /// Open the emoji picker.
  final VoidCallback onPickOther;

  AtchaEmojiReaction? _of(String emoji) {
    for (final r in reactions) {
      if (r.emoji == emoji) return r;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final quick = {for (final q in revealQuickReactions) q.$1};
    final others = [
      for (final r in reactions)
        if (!quick.contains(r.emoji)) r,
    ];
    final labels = [
      l10n.revealReactHeart,
      l10n.revealReactHand,
      l10n.revealReactBulb,
    ];
    // One row: the round buttons, then any other reaction as a small chip
    // and the "+" (wrapping, with the same gaps, only when it must).
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 10,
      runSpacing: 12,
      children: [
        for (final (i, q) in revealQuickReactions.indexed)
          _RoundButton(
            key: ValueKey('react-${q.$1}'),
            icon: q.$2,
            hue: q.$3,
            label: labels[i],
            reaction: _of(q.$1),
            partnerName: partnerName,
            onPressed: () => onToggle(q.$1, !(_of(q.$1)?.mine ?? false)),
            onLongPress: onPickOther,
          ),
        _RoundButton(
          key: const ValueKey('react-talk'),
          icon: AtIcons.talk,
          hue: AtHue.rose,
          label: l10n.revealReactTalk,
          onPressed: onTalk,
          partnerName: partnerName,
        ),
        if (others.isNotEmpty) ...[
          for (final r in others)
            _OtherChip(
              reaction: r,
              partnerName: partnerName,
              onPressed: () => onToggle(r.emoji, !r.mine),
            ),
          _AddChip(onPressed: onPickOther),
        ],
      ],
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    super.key,
    required this.icon,
    required this.hue,
    required this.label,
    required this.onPressed,
    required this.partnerName,
    this.reaction,
    this.onLongPress,
  });

  final String icon;
  final AtHue hue;
  final String label;
  final AtchaEmojiReaction? reaction;
  final String partnerName;
  final VoidCallback onPressed;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final tone = at.hue(hue);
    final mine = reaction?.mine ?? false;
    final partner = reaction?.partner ?? false;
    final semantic = [
      label,
      if (partner) context.l10n.revealReactPartner(partnerName),
    ].join('. ');
    return GestureDetector(
      onLongPress: onLongPress,
      child: AtchaPressable(
        onPressed: onPressed,
        selected: reaction == null ? null : mine,
        selectionHaptic: true,
        semanticLabel: semantic,
        excludeChildSemantics: true,
        borderRadius: BorderRadius.circular(24),
        pressScale: .92,
        builder: (context, state) => SizedBox(
          width: 48,
          height: 48,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              AnimatedContainer(
                duration: context.motion.base,
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: mine
                      ? tone.felt
                      : at.ivory.withValues(alpha: at.sun ? .06 : .07),
                  border: Border.all(
                    color: mine ? tone.ink : at.ivory.withValues(alpha: .12),
                    width: mine ? 1.6 : 1.2,
                  ),
                ),
                child: AtIcon(
                  icon,
                  color: tone.ink,
                  blob: mine ? 'a' : null,
                  blobColor: tone.ink.withValues(alpha: .35),
                ),
              ),
              if (mine || partner)
                Positioned(
                  top: -3,
                  right: -3,
                  child: _Owners(mine: mine, partner: partner),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OtherChip extends StatelessWidget {
  const _OtherChip({
    required this.reaction,
    required this.partnerName,
    required this.onPressed,
  });

  final AtchaEmojiReaction reaction;
  final String partnerName;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final r = reaction;
    final who = [
      if (r.mine) context.l10n.you,
      if (r.partner) partnerName,
    ].join(', ');
    final tone = at.hue(AtHue.rose);
    return AtchaPressable(
      onPressed: onPressed,
      selected: r.mine,
      selectionHaptic: true,
      pressScale: .92,
      borderRadius: BorderRadius.circular(15),
      semanticLabel: context.l10n.reactionChipSemantics(r.emoji, r.count, who),
      excludeChildSemantics: true,
      builder: (context, state) => Stack(
        clipBehavior: Clip.none,
        fit: StackFit.passthrough,
        children: [
          Container(
            height: 30,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: ShapeDecoration(
              color: r.mine ? tone.felt : at.ivory.withValues(alpha: .08),
              shape: StadiumBorder(
                side: BorderSide(
                  color: r.mine ? tone.ink : at.ivory.withValues(alpha: .2),
                  width: 1.2,
                ),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (reactionIcon(r.emoji) case final icon?)
                  AtIcon(icon, size: 16, color: r.mine ? tone.ink : at.ivory)
                else
                  Text(
                    r.emoji,
                    style: const TextStyle(fontSize: 15, height: 1),
                    textScaler: TextScaler.noScaling,
                  ),
                if (r.count > 1) ...[
                  const SizedBox(width: 6),
                  Text(
                    '${r.count}',
                    style: AtType.cap.copyWith(color: at.ivory),
                  ),
                ],
              ],
            ),
          ),
          Positioned(
            top: -3,
            right: -3,
            child: _Owners(mine: r.mine, partner: r.partner),
          ),
        ],
      ),
    );
  }
}

/// Whose reaction it is: the small face of each of you who left it (yours,
/// then your partner's over it), on the button's corner.
class _Owners extends StatelessWidget {
  const _Owners({required this.mine, required this.partner});

  final bool mine;
  final bool partner;

  @override
  Widget build(BuildContext context) {
    const size = 18.0;
    const face = SessionFace(size: size, ringWidth: 1.5);
    const theirs = SessionFace(partner: true, size: size, ringWidth: 1.5);
    if (mine && partner) {
      return const SizedBox(
        width: size * 2 - 7,
        height: size,
        child: Stack(
          children: [
            Positioned(left: 0, child: face),
            Positioned(right: 0, child: theirs),
          ],
        ),
      );
    }
    return mine ? face : theirs;
  }
}

class _AddChip extends StatelessWidget {
  const _AddChip({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return AtchaPressable(
      onPressed: onPressed,
      pressScale: .92,
      borderRadius: BorderRadius.circular(15),
      semanticLabel: context.l10n.reactionAdd,
      excludeChildSemantics: true,
      builder: (context, state) => Container(
        height: 30,
        width: 38,
        alignment: Alignment.center,
        decoration: ShapeDecoration(
          shape: StadiumBorder(
            side: BorderSide(
              color: at.ivory.withValues(alpha: .24),
              width: 1.2,
            ),
          ),
        ),
        child: AtIcon(AtIcons.plus, size: 16, color: at.ivory2),
      ),
    );
  }
}
