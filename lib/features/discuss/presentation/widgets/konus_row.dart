import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/realtime/couple_pulse.dart';
import '../../../../core/time/relative_activity_time.dart';
import '../../../../design/design.dart';
import '../../../session/presentation/avatar_providers.dart';
import '../../../session/presentation/session_controller.dart';
import '../../../together/data/together_repository.dart';
import '../../../together/domain/together.dart';
import '../../../together/presentation/couple_faces.dart';
import '../../domain/discussion.dart';
import '../discussion_labels.dart';

/// What Konuş pins above the history: tonight's topics and what waits for
/// you. Re-read whenever a thread, a round or Today moves.
final konusPinsProvider = FutureProvider.autoDispose<KonusPins>((ref) async {
  ref.watch(sessionProvider.select((s) => s.value?.couple?.id));
  for (final topic in [
    PulseTopic.threads,
    PulseTopic.sessions,
    PulseTopic.today,
  ]) {
    ref.watch(pulseProvider(topic));
  }
  try {
    return await ref.read(togetherRepositoryProvider).konusPins();
  } on Object {
    // An older server or no connection: Konuş still shows its history.
    return const KonusPins();
  }
});

/// One conversation in Konuş: what started it (the family's look, its
/// type and its words), the last thing said, the two of you, and what is
/// new. The context is the point: a chat app does not know any of it.
class KonusRow extends ConsumerWidget {
  const KonusRow({super.key, required this.summary, required this.onOpen});

  final DiscussionSummary summary;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final s = summary;
    final partnerName =
        ref.watch(sessionProvider).value?.partner?.firstName ??
        l10n.partnerFallbackName;
    final title = discussionTitle(context, s).title;
    final at = s.partnerActionAt ?? s.lastMessage?.at ?? s.at ?? s.day;
    final family = AtchaFamily.fromKey(s.gameTypeId);
    final world = family == null ? null : colors.family(family);
    final accent = world?.ink ?? colors.rose;
    final youDone = s.total > 0 && s.myAnswered >= s.total;
    final partnerDone = s.total > 0 && s.partnerAnswered >= s.total;
    final waitingOnYou = s.partnerAnswered > s.myAnswered;
    final partnerNote = s.item?.partnerNote;
    String flat(String body) => body.replaceAll(RegExp(r'\s+'), ' ').trim();
    final preview = switch (s.lastMessage) {
      final m? =>
        m.mine
            ? l10n.konusRowYou(flat(m.body))
            : l10n.konusRowPartner(partnerName, flat(m.body)),
      null when waitingOnYou => l10n.todayPartnerWaitingOnYou(partnerName),
      null when youDone && !partnerDone => l10n.todayRoundWaiting(partnerName),
      null when (partnerNote ?? '').isNotEmpty => l10n.konusRowPartnerNote(
        partnerName,
      ),
      null => l10n.konusRowNoMessages,
    };
    final unread = s.unreadCount;
    final hasUnread = unread > 0 || s.unread;
    return InboxRow(
      onPressed: onOpen,
      semanticLabel: [
        discussionCategoryLabel(context, s),
        title,
        preview,
        if (unread > 0)
          l10n.todayUnreadMessages(unread)
        else if (s.unread)
          l10n.discussUnreadSemantics,
      ].join(', '),
      highlighted: hasUnread || waitingOnYou,
      emphasis: hasUnread || waitingOnYou,
      overline: discussionCategoryLabel(context, s),
      overlineColor: accent,
      time: at == null ? null : RelativeActivityLabel(at: at),
      title: title,
      preview: preview,
      // Who spoke last, as a face; what it is about, as the small badge on
      // the ring (the family's glyph in its hue).
      leading: _ConversationMark(
        byMe: s.lastMessage?.mine ?? false,
        name: s.lastMessage?.mine ?? false
            ? (ref.watch(sessionProvider).value?.me.firstName ?? '')
            : partnerName,
        family: family,
        alert: hasUnread || waitingOnYou,
      ),
      status: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Checks only while one of you is still to answer; a finished
          // thread shows just the two of you.
          CoupleFaces(
            size: 20,
            you: youDone && !partnerDone ? FaceState.done : FaceState.open,
            partner: partnerDone && !youDone ? FaceState.done : FaceState.open,
            waitingForPartner: youDone && !partnerDone,
          ),
          if (unread > 0) ...[
            const SizedBox(width: AtchaSpace.sm),
            _Count(unread),
          ] else if (s.unread) ...[
            const SizedBox(width: AtchaSpace.sm),
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: colors.rose,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The face on a conversation: whoever spoke last (your partner when nothing
/// was said yet), on a ring in the conversation's hue, with a small badge for
/// what the conversation is about.
class _ConversationMark extends StatelessWidget {
  const _ConversationMark({
    required this.byMe,
    required this.name,
    required this.family,
    required this.alert,
  });

  final bool byMe;
  final String name;
  final AtchaFamily? family;
  final bool alert;

  static IconData _glyph(AtchaFamily? f) => switch (f) {
    AtchaFamily.predict => AtchaIcons.predict,
    AtchaFamily.whoMore => AtchaIcons.whoMore,
    AtchaFamily.wouldYouRather => AtchaIcons.wouldYouRather,
    AtchaFamily.thisOrThat => AtchaIcons.thisOrThat,
    AtchaFamily.whatWouldYouDo => AtchaIcons.whatWouldYouDo,
    AtchaFamily.redGreen => AtchaIcons.redGreen,
    AtchaFamily.guess => AtchaIcons.guess,
    AtchaFamily.guides => AtchaIcons.guides,
    null => AtchaIcons.today,
  };

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final hue = switch (family) {
      null => AtchaHue.daily,
      AtchaFamily.guides => AtchaHue.journey,
      _ => AtchaHue.play,
    };
    final tone = colors.hue(hue);
    return ExcludeSemantics(
      child: SizedBox(
        width: 56,
        height: 56,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 56,
              height: 56,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: alert ? colors.rose : tone.ink.withValues(alpha: 0.55),
                  width: alert ? 2.5 : 1.5,
                ),
              ),
              child: SessionAvatar(
                initial: name,
                role: byMe ? AvatarRole.you : AvatarRole.partner,
                size: 50,
              ),
            ),
            Positioned(
              right: -3,
              bottom: -3,
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: tone.tint,
                  border: Border.all(color: colors.backgroundPrimary, width: 2),
                ),
                child: Icon(_glyph(family), size: 12, color: tone.ink),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Count extends StatelessWidget {
  const _Count(this.n);

  final int n;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      constraints: const BoxConstraints(minWidth: 20),
      height: 20,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colors.rose,
        borderRadius: AtchaRadius.pillAll,
      ),
      child: Text(
        n > 99 ? '99+' : '$n',
        style: context.type.caption.copyWith(color: colors.onRose),
      ),
    );
  }
}

/// "Sıra sende", above the history (only on Tümü): what waits for you.
class KonusPinsSection extends ConsumerWidget {
  const KonusPinsSection({super.key, required this.onOpen});

  final void Function(String activityId, String source) onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final pins = ref.watch(konusPinsProvider).value;
    if (pins == null || pins.turn.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _PinHeader(title: l10n.konusTurnTitle, hue: AtchaHue.talk),
        for (final r in pins.turn)
          KonusRow(summary: r, onOpen: () => onOpen(r.id, 'turn')),
        const SizedBox(height: AtchaSpace.md),
        _PinHeader(title: l10n.konusAllTitle),
      ],
    );
  }
}

/// A section label over the list: a small hue overline, the same grammar as
/// the labels of Keşfet and Biz.
class _PinHeader extends StatelessWidget {
  const _PinHeader({required this.title, this.hue});

  final String title;
  final AtchaHue? hue;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.only(top: AtchaSpace.sm, bottom: AtchaSpace.xs),
      child: Semantics(
        header: true,
        child: Eyebrow(
          title,
          color: hue == null ? colors.textTertiary : colors.hue(hue!).ink,
        ),
      ),
    );
  }
}
