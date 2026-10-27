import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/supabase/failure.dart';
import '../../../core/time/relative_activity_time.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../guides/presentation/guide_providers.dart';
import '../../play/domain/together.dart';
import '../../play/presentation/play_providers.dart';
import '../../session/presentation/session_controller.dart';
import '../data/inbox_repository.dart';
import '../domain/inbox_entry.dart';
import 'inbox_providers.dart';
import 'widgets/together_row.dart';

/// Bildirimler: what is waiting for you ("Sıra sende", moved here from
/// Keşfet) and your partner's latest moves in one calm feed, with recent
/// events newest first and when they really happened. Every row
/// opens its exact destination (the push routing table). Opening the
/// screen marks everything seen; the list stays live through the pulse.
class InboxScreen extends ConsumerStatefulWidget {
  const InboxScreen({super.key});

  @override
  ConsumerState<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends ConsumerState<InboxScreen> {
  final _older = <InboxEntry>[];
  bool _loadingOlder = false;
  bool _hasMore = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_markSeen()));
  }

  Future<void> _markSeen() async {
    try {
      await ref.read(inboxRepositoryProvider).markSeen();
      ref.invalidate(inboxUnreadProvider);
    } on Object {
      // The badge simply stays until the next visit.
    }
  }

  Future<void> _loadOlder(List<InboxEntry> shown) async {
    if (_loadingOlder || shown.isEmpty) return;
    setState(() => _loadingOlder = true);
    try {
      final page = await ref
          .read(inboxRepositoryProvider)
          .list(after: shown.last);
      if (!mounted) return;
      setState(() {
        _older.addAll(page);
        _hasMore = page.length >= 30;
      });
    } on Object catch (e) {
      if (mounted) {
        Toast.show(
          context,
          mapError(e).message(context.l10n),
          kind: ToastKind.error,
        );
      }
    } finally {
      if (mounted) setState(() => _loadingOlder = false);
    }
  }

  Future<void> _open(InboxEntry entry) async {
    if (!entry.available) {
      Toast.show(context, context.l10n.inboxUnavailable);
    }
    await context.push<void>(entry.route);
    if (!mounted) return;
    try {
      await ref.read(inboxRepositoryProvider).complete(entry);
    } on Object catch (e) {
      if (mounted) {
        Toast.show(
          context,
          mapError(e).message(context.l10n),
          kind: ToastKind.error,
        );
      }
    }
    if (mounted) _refreshAfterReturn();
  }

  void _refreshAfterReturn() {
    setState(() {
      _older.clear();
      _hasMore = true;
    });
    ref
      ..invalidate(inboxProvider)
      ..invalidate(inboxUnreadProvider)
      ..invalidate(playSessionsProvider)
      ..invalidate(guideSessionsProvider);
  }

  Future<void> _openTogether(TogetherActivity activity) async {
    await context.push<void>(
      activity.kind == TogetherKind.guide
          ? Routes.guideSession(activity.id)
          : Routes.session(activity.id),
    );
    if (mounted) _refreshAfterReturn();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final inbox = ref.watch(inboxProvider);
    final together = ref.watch(togetherProvider);
    final partner = ref.watch(
      sessionProvider.select((s) => s.value?.partner?.firstName),
    );
    final name = partner == null || partner.isEmpty
        ? l10n.partnerFallbackName
        : partner;

    Future<void> refresh() async {
      _older.clear();
      _hasMore = true;
      ref
        ..invalidate(inboxProvider)
        ..invalidate(playSessionsProvider)
        ..invalidate(guideSessionsProvider);
      await ref
          .read(inboxProvider.future)
          .catchError((Object _) => const <InboxEntry>[]);
      unawaited(_markSeen());
    }

    final first = inbox.value;
    final entries = [...?first, ..._older];
    // Once your part is complete, waiting for the partner is not a task.
    final yourTurn = together.where((a) => a.needsYou).toList();

    final List<Widget> body;
    if (first == null && inbox.hasError) {
      body = [
        const SizedBox(height: AtchaSpace.xl),
        ErrorState(
          title: l10n.inboxLoadError,
          message: mapError(inbox.error!).message(l10n),
          onRetry: refresh,
        ),
      ];
    } else if (first == null) {
      body = const [SizedBox(height: AtchaSpace.xl), _InboxSkeleton()];
    } else if (entries.isEmpty && yourTurn.isEmpty) {
      body = [
        const SizedBox(height: AtchaSpace.x2l),
        EmptyState(
          art: const LoveScene(LoveSpot.empty, height: 150, settle: false),
          title: l10n.inboxEmptyTitle,
          message: l10n.inboxEmptyBody,
          centered: true,
        ),
      ];
    } else {
      body = [
        if (yourTurn.isNotEmpty) ...[
          for (final (i, a) in yourTurn.take(5).indexed) ...[
            if (i > 0) const SizedBox(height: AtchaSpace.sm),
            TogetherRow(
              activity: a,
              partnerName: name,
              onPressed: () => unawaited(_openTogether(a)),
            ),
          ],
          if (entries.isNotEmpty) const SizedBox(height: AtchaSpace.md),
        ],
        for (final e in entries)
          _InboxRow(entry: e, partnerName: name, onPressed: () => _open(e)),
        if (_hasMore && entries.length >= 30) ...[
          const SizedBox(height: AtchaSpace.lg),
          AtchaButton.secondary(
            label: l10n.inboxMore,
            loading: _loadingOlder,
            onPressed: _loadingOlder ? null : () => _loadOlder(entries),
          ),
        ],
      ];
    }

    return AtchaPage(
      onRefresh: refresh,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: AtchaPageTitle(
                title: l10n.inboxTitle,
                lead: l10n.inboxLead,
              ),
            ),
            const SizedBox(width: AtchaSpace.lg),
            const LinkMedal(AtchaLinkMedal.bildirim, size: 72),
          ],
        ),
        const SizedBox(height: AtchaSpace.xl),
        ...body,
      ],
    );
  }
}

/// The sentence for one inbox row. Names come from the server row; the
/// words are the app's own (no content from the event ever travels here).
String inboxSentence(AppLocalizations l10n, InboxEntry e, String partnerName) {
  final name = (e.actorName == null || e.actorName!.isEmpty)
      ? partnerName
      : e.actorName!.split(' ').first;
  return switch (e.kind) {
    'weekly_report' => l10n.inboxWeeklyReport,
    'discussion_message' =>
      e.count > 1
          ? l10n.inboxMessageMany(name, e.count)
          : l10n.inboxMessageOne(name),
    'memory_message' => l10n.inboxMemoryMessage(name),
    'talk_topic' => l10n.inboxTalkTopic(name),
    'memory_added' => l10n.inboxMemoryAdded(name),
    'partner_answered' || 'question_answered' => l10n.inboxAnswered(name),
    'reveal_ready' => l10n.inboxRevealed,
    'partner_reacted' => l10n.inboxReacted(name),
    'question_asked' => l10n.inboxAsked(name),
    'game_started' => l10n.inboxGameStarted(name),
    'game_turn' => l10n.inboxGameTurn(name),
    'game_results' => l10n.inboxGameResults,
    'guide_started' => l10n.inboxGuideStarted(name),
    'guide_turn' => l10n.inboxGuideTurn(name),
    'guide_results' => l10n.inboxGuideResults,
    'game_nudge' || 'guide_nudge' || 'question_nudge' => l10n.inboxNudge(name),
    'duel_invite' => l10n.inboxDuelInvite(name),
    'capsule_ready' => l10n.inboxCapsule,
    'partner_joined' => l10n.inboxJoined(name),
    'premium_shared' => l10n.inboxPremium(name),
    'date_plan_reminder' => l10n.inboxPlan,
    'important_date' || 'anniversary' || 'milestone' => l10n.inboxDate,
    _ => l10n.inboxOther,
  };
}

/// What a row is about, as a glyph and the hue of its section.
(IconData, AtchaHue) _markFor(InboxEntry e) => switch (e.kind) {
  'weekly_report' => (AtchaIcons.insights, AtchaHue.shared),
  'discussion_message' || 'talk_topic' => (AtchaIcons.discuss, AtchaHue.talk),
  'memory_message' || 'memory_added' => (AtchaIcons.gallery, AtchaHue.memories),
  'game_started' ||
  'game_turn' ||
  'game_results' => (AtchaIcons.games, AtchaHue.play),
  'guide_started' ||
  'guide_turn' ||
  'guide_results' => (AtchaIcons.guides, AtchaHue.journey),
  'game_nudge' ||
  'guide_nudge' ||
  'question_nudge' => (AtchaIcons.handHeart, AtchaHue.daily),
  'duel_invite' => (AtchaIcons.trophy, AtchaHue.play),
  'capsule_ready' => (AtchaIcons.letter, AtchaHue.memories),
  'partner_reacted' => (AtchaIcons.reactions, AtchaHue.talk),
  'date_plan_reminder' => (AtchaIcons.dateIdeas, AtchaHue.shared),
  'important_date' ||
  'anniversary' ||
  'milestone' => (AtchaIcons.anniversary, AtchaHue.shared),
  'partner_joined' => (AtchaIcons.heart, AtchaHue.shared),
  'premium_shared' => (AtchaIcons.crown, AtchaHue.shared),
  _ => (AtchaIcons.today, AtchaHue.daily),
};

class _InboxRow extends StatelessWidget {
  const _InboxRow({
    required this.entry,
    required this.partnerName,
    required this.onPressed,
  });

  final InboxEntry entry;
  final String partnerName;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final sentence = inboxSentence(context.l10n, entry, partnerName);
    // The shared list grammar: the source on the left, the sentence in the
    // middle, the time at the top right, the unread dot below it.
    return InboxRow(
      onPressed: onPressed,
      semanticLabel: sentence,
      title: sentence,
      titleLines: 3,
      emphasis: entry.unread,
      time: RelativeActivityLabel(at: entry.createdAt),
      leading: _KindMark(entry),
      status: entry.unread
          ? Container(
              key: const ValueKey('inbox-unread-dot'),
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.rose,
              ),
            )
          : null,
    );
  }
}

/// The source of a row: a round tint in the hue of its section with the
/// glyph of what happened.
class _KindMark extends StatelessWidget {
  const _KindMark(this.entry);

  final InboxEntry entry;

  @override
  Widget build(BuildContext context) {
    final (icon, hue) = _markFor(entry);
    final tone = context.colors.hue(hue);
    return ExcludeSemantics(
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(shape: BoxShape.circle, color: tone.tint),
        child: Icon(
          icon,
          size: AtchaIcons.scaled(context, 22),
          color: tone.ink,
        ),
      ),
    );
  }
}

class _InboxSkeleton extends StatelessWidget {
  const _InboxSkeleton();

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var i = 0; i < 5; i++)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AtchaSpace.sm),
          child: Container(
            height: 52,
            decoration: BoxDecoration(
              color: context.colors.textPrimary.withValues(alpha: 0.05),
              borderRadius: AtchaRadius.mdAll,
            ),
          ),
        ),
    ],
  );
}
