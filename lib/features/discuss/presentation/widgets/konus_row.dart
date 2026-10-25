import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/realtime/couple_pulse.dart';
import '../../../../core/time/relative_activity_time.dart';
import '../../../../design/art/art.dart';
import '../../../../design/design.dart';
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
    final type = context.type;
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
    return AtchaPressable(
      onPressed: onOpen,
      borderRadius: AtchaRadius.lgAll,
      pressScale: context.motion.pressScaleSubtle,
      semanticLabel: [
        discussionCategoryLabel(context, s),
        title,
        preview,
        if (s.talkTopic != null) l10n.talkTonightTitle,
        if (unread > 0)
          l10n.todayUnreadMessages(unread)
        else if (s.unread)
          l10n.discussUnreadSemantics,
      ].join(', '),
      excludeChildSemantics: true,
      builder: (context, state) => Container(
        padding: const EdgeInsets.fromLTRB(
          AtchaSpace.md,
          AtchaSpace.md,
          AtchaSpace.lg,
          AtchaSpace.md,
        ),
        decoration: BoxDecoration(
          borderRadius: AtchaRadius.lgAll,
          // What needs you is lit (rose-tinted, a stronger edge); the rest
          // rests on a calmer surface.
          color: state.highlighted
              ? context.veil(0.1)
              : hasUnread || waitingOnYou
              ? Color.alphaBlend(
                  colors.rose.withValues(alpha: 0.16),
                  colors.surfaceElevated.withValues(alpha: 0.6),
                )
              : colors.surfaceElevated.withValues(alpha: 0.55),
          border: Border.all(
            color: hasUnread || waitingOnYou
                ? colors.rose.withValues(alpha: 0.6)
                : colors.glassBorder,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // What started it, at a glance: the family's object on its tint.
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                borderRadius: AtchaRadius.mdAll,
                color: (world?.deep ?? colors.todayQuiz).withValues(alpha: 0.9),
                border: Border.all(color: accent.withValues(alpha: 0.25)),
              ),
              alignment: Alignment.center,
              child: ExcludeSemantics(
                child: s.gameTypeId == null
                    ? AtchaArt(
                        AtchaArtwork.forTopic(s.packId) ??
                            AtchaArtwork.dailyQuestion,
                        maxHeight: 40,
                      )
                    : ArtObject(
                        AtchaObject.forGameType(s.gameTypeId),
                        size: 36,
                      ),
              ),
            ),
            const SizedBox(width: AtchaSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          discussionCategoryLabel(context, s),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: type.caption.copyWith(color: accent),
                        ),
                      ),
                      if (s.talkTopic != null) ...[
                        const SizedBox(width: AtchaSpace.sm),
                        Icon(
                          AtchaIcons.moon,
                          size: 13,
                          color: colors.champagne,
                        ),
                      ],
                      const Spacer(),
                      if (at != null) RelativeActivityLabel(at: at),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style:
                        (hasUnread || waitingOnYou
                                ? type.title3
                                : type.headline)
                            .copyWith(color: colors.textPrimary),
                  ),
                  const SizedBox(height: AtchaSpace.xs),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          preview,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              (unread > 0 || waitingOnYou
                                      ? type.footnote.copyWith(
                                          fontWeight: FontWeight.w600,
                                        )
                                      : type.footnote)
                                  .copyWith(
                                    color: hasUnread || waitingOnYou
                                        ? colors.textPrimary
                                        : colors.textSecondary,
                                  ),
                        ),
                      ),
                      const SizedBox(width: AtchaSpace.sm),
                      // Checks only while one of you is still to answer;
                      // a finished thread shows just the two of you.
                      CoupleFaces(
                        size: 20,
                        you: youDone && !partnerDone
                            ? FaceState.done
                            : FaceState.open,
                        partner: partnerDone && !youDone
                            ? FaceState.done
                            : FaceState.open,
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
                ],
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

/// "Sıra sende" and "Bu akşam", above the history (only on Tümü).
class KonusPinsSection extends ConsumerWidget {
  const KonusPinsSection({super.key, required this.onOpen});

  final void Function(String activityId, String source) onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final pins = ref.watch(konusPinsProvider).value;
    if (pins == null || pins.isEmpty) return const SizedBox.shrink();
    final tonight = [
      for (final t in pins.tonight)
        if (t.open) t,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (tonight.isNotEmpty) ...[
          _PinHeader(
            icon: AtchaIcons.moon,
            art: AtchaArtwork.tonight,
            title: l10n.konusTonightTitle,
          ),
          for (final t in tonight) ...[
            _TonightRow(
              topic: t,
              onOpen: () => onOpen(t.activityId, 'tonight'),
            ),
            const SizedBox(height: AtchaSpace.sm),
          ],
          const SizedBox(height: AtchaSpace.md),
        ],
        if (pins.turn.isNotEmpty) ...[
          _PinHeader(icon: AtchaIcons.sparkle, title: l10n.konusTurnTitle),
          for (final r in pins.turn) ...[
            KonusRow(summary: r, onOpen: () => onOpen(r.id, 'turn')),
            const SizedBox(height: AtchaSpace.sm),
          ],
          const SizedBox(height: AtchaSpace.md),
        ],
        _PinHeader(icon: AtchaIcons.chat, title: l10n.konusAllTitle),
      ],
    );
  }
}

class _PinHeader extends StatelessWidget {
  const _PinHeader({required this.icon, required this.title, this.art});

  final IconData icon;
  final AtchaArtwork? art;
  final String title;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: AtchaSpace.sm),
      child: Row(
        children: [
          if (art case final a?)
            ExcludeSemantics(child: AtchaArt(a, width: 30, maxHeight: 26))
          else
            Icon(icon, size: 16, color: colors.textSecondary),
          const SizedBox(width: AtchaSpace.sm),
          Semantics(
            header: true,
            child: Text(
              title,
              style: context.type.headline.copyWith(color: colors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

class _TonightRow extends ConsumerStatefulWidget {
  const _TonightRow({required this.topic, required this.onOpen});

  final TalkTopic topic;
  final VoidCallback onOpen;

  @override
  ConsumerState<_TonightRow> createState() => _TonightRowState();
}

class _TonightRowState extends ConsumerState<_TonightRow> {
  bool _busy = false;

  Future<void> _done() async {
    setState(() => _busy = true);
    try {
      await ref
          .read(togetherRepositoryProvider)
          .finishTalkTopic(widget.topic.id, done: true);
      ref.invalidate(konusPinsProvider);
    } on Object {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final t = widget.topic;
    final partner =
        ref.watch(sessionProvider).value?.partner?.firstName ??
        l10n.partnerFallbackName;
    final lang = Localizations.localeOf(context).languageCode;
    final line =
        t.prompt?.resolve(lang) ??
        t.title?.resolve(lang) ??
        l10n.talkTonightTitle;
    return AtchaPressable(
      onPressed: widget.onOpen,
      semanticLabel:
          '$line. ${t.createdByMe ? l10n.talkTonightByMe : l10n.talkTonightByPartner(partner)}',
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.lgAll,
      pressScale: context.motion.pressScaleSubtle,
      builder: (context, state) => Container(
        padding: const EdgeInsets.fromLTRB(
          AtchaSpace.lg,
          AtchaSpace.md,
          AtchaSpace.md,
          AtchaSpace.md,
        ),
        decoration: BoxDecoration(
          borderRadius: AtchaRadius.lgAll,
          color: colors.champagneFill.withValues(
            alpha: colors.isLight ? 0.3 : 0.12,
          ),
          border: Border.all(color: colors.champagne.withValues(alpha: 0.35)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    line,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.type.bodyStrong.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    t.createdByMe
                        ? l10n.talkTonightByMe
                        : l10n.talkTonightByPartner(partner),
                    style: context.type.footnote.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AtchaSpace.sm),
            AtchaButton.secondary(
              label: l10n.talkDone,
              compact: true,
              expand: false,
              loading: _busy,
              onPressed: _busy ? null : () => unawaited(_done()),
            ),
          ],
        ),
      ),
    );
  }
}
