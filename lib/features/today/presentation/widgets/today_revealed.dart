import 'package:flutter/material.dart';

import '../../../../design/art/art.dart';
import '../../../../design/design.dart';
import '../../../question/domain/activity_item.dart';
import '../../../question/presentation/format_identity.dart';
import '../../../question/presentation/widgets/reveal_ceremony.dart';
import '../../../question/presentation/widgets/save_toggle.dart';
import 'secondary_line.dart';

/// Today after the reveal: the payoff gets the room. The prompt on the
/// wine, the two circles met, both answers as two voices on their own
/// sheets, what they share, and the reaction bar right there (tap to
/// react). Saving is a quiet bookmark in the corner; everything else (the
/// guesses, notes) is one line away on the answer page.
class TodayRevealed extends StatelessWidget {
  const TodayRevealed({
    super.key,
    required this.item,
    required this.eyebrow,
    required this.prompt,
    required this.yourName,
    required this.partnerName,
    required this.yourText,
    required this.partnerText,
    required this.onReact,
    required this.onOpen,
    this.same,
    this.myReaction,
    this.partnerReaction,
    this.partnerNote,
    this.saved = false,
    this.onToggleSave,
  });

  final ActivityItem item;

  /// Register parts after the format's name (`Hafif`).
  final List<String> eyebrow;
  final String prompt;
  final String yourName;
  final String partnerName;
  final String yourText;
  final String partnerText;
  final bool? same;
  final AtchaReaction? myReaction;
  final AtchaReaction? partnerReaction;
  final String? partnerNote;
  final bool saved;
  final ValueChanged<AtchaReaction?> onReact;
  final VoidCallback onOpen;
  final VoidCallback? onToggleSave;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    final face = DailyFace.of(item);
    final accent = face.accent(colors);
    final short = item.format != AnswerFormat.text;
    final reacted = myReaction != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              width: AtchaSpace.sm,
              height: AtchaSpace.sm,
              decoration: BoxDecoration(shape: BoxShape.circle, color: accent),
            ),
            const SizedBox(width: AtchaSpace.sm),
            Expanded(child: Eyebrow.parts([face.label(context), ...eyebrow])),
            if (onToggleSave != null)
              SaveToggle(saved: saved, compact: true, onPressed: onToggleSave!),
          ],
        ),
        const SizedBox(height: AtchaSpace.sm),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  prompt,
                  style: type.title2.copyWith(color: colors.textPrimary),
                  textScaler: AtchaType.displayScaler(context),
                ),
              ),
            ),
            const SizedBox(width: AtchaSpace.sm),
            ArtObject(
              face.object,
              size: AtchaSpace.x4l + AtchaSpace.sm,
              tilt: 8,
              glowColor: accent,
            ),
          ],
        ),
        const SizedBox(height: AtchaSpace.sm),
        RevealCeremony(
          animate: false,
          sideBySide: short,
          motifLabel: l10n.revealCompleted,
          yours: VoiceCard(
            name: yourName,
            label: l10n.you,
            role: AvatarRole.you,
            text: yourText,
            reaction: myReaction,
            short: short,
          ),
          theirs: VoiceCard(
            name: partnerName,
            label: partnerName,
            role: AvatarRole.partner,
            text: partnerText,
            reaction: partnerReaction,
            short: short,
          ),
          after: same == null
              ? null
              : Padding(
                  padding: const EdgeInsets.only(top: AtchaSpace.xl),
                  child: AgreeLine(same: same!),
                ),
        ),
        if (partnerNote != null && partnerNote!.isNotEmpty) ...[
          const SizedBox(height: AtchaSpace.xl),
          _PartnerNote(name: partnerName, note: partnerNote!),
        ],
        const SizedBox(height: AtchaSpace.x2l),
        if (reacted)
          ReactionMoment(
            reaction: myReaction!,
            partnerName: partnerName,
            partnerReaction: partnerReaction,
          )
        else ...[
          Text(
            l10n.todayRevealedCopy,
            style: type.subhead.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: AtchaSpace.md),
          ReactionBar(
            selected: myReaction,
            onChanged: onReact,
            partnerName: partnerName,
            partnerReaction: partnerReaction,
          ),
        ],
        const SizedBox(height: AtchaSpace.sm),
        TodaySecondaryLine(label: l10n.todaySeeAll, onPressed: onOpen),
      ],
    );
  }
}

class _PartnerNote extends StatelessWidget {
  const _PartnerNote({required this.name, required this.note});

  final String name;
  final String note;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          AtchaIcons.letter,
          size: AtchaIcons.scaled(context, AtchaIcons.sizeSmall),
          color: colors.rose,
        ),
        const SizedBox(width: AtchaSpace.sm),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '$name  ',
                  style: type.subhead.copyWith(
                    color: colors.rose,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                TextSpan(text: note),
              ],
            ),
            style: type.subhead.copyWith(color: colors.textPrimary),
          ),
        ),
      ],
    );
  }
}
