import 'package:flutter/material.dart';

import '../../../../design/art/art.dart';
import '../../../../design/design.dart';
import '../../../question/domain/activity_item.dart';
import '../../../question/presentation/format_identity.dart';
import '../../../question/presentation/widgets/reveal_ceremony.dart';
import '../../../question/presentation/widgets/save_toggle.dart';

/// Today after the reveal: the payoff gets the room. The prompt, the two
/// circles met, both answers as two voices on their own sheets, whether
/// they matched, then your reactions (any emoji, as many as you like) and
/// the way into the conversation about it.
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
    required this.reactions,
    required this.onToggleReaction,
    required this.onTalk,
    this.messageCount = 0,
    this.same,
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
  final List<AtchaEmojiReaction> reactions;
  final void Function(String emoji, bool on) onToggleReaction;

  /// Opens the conversation on today's question.
  final VoidCallback onTalk;
  final int messageCount;
  final bool saved;
  final VoidCallback? onToggleSave;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    final face = DailyFace.of(item);
    final accent = face.accent(colors);
    final short = item.format != AnswerFormat.text;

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
              size: AtchaSpace.x4l,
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
            short: short,
          ),
          theirs: VoiceCard(
            name: partnerName,
            label: partnerName,
            role: AvatarRole.partner,
            text: partnerText,
            short: short,
          ),
          after: same == null
              ? null
              : Padding(
                  padding: const EdgeInsets.only(top: AtchaSpace.lg),
                  child: AgreeLine(same: same!),
                ),
        ),
        const SizedBox(height: AtchaSpace.xl),
        EmojiReactionBar(
          reactions: reactions,
          partnerName: partnerName,
          onToggle: onToggleReaction,
        ),
        const SizedBox(height: AtchaSpace.lg),
        AtchaButton.secondary(
          label: messageCount > 0
              ? l10n.todayTalkWithCount(messageCount)
              : l10n.todayTalk,
          icon: AtchaIcons.talk,
          onPressed: onTalk,
        ),
      ],
    );
  }
}

