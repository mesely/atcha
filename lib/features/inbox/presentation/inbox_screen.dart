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
import '../../play/domain/together.dart';
import '../../play/presentation/play_providers.dart';
import '../../session/presentation/session_controller.dart';
import '../data/inbox_repository.dart';
import '../domain/inbox_entry.dart';
import 'inbox_providers.dart';
import 'widgets/together_row.dart';

/// Bildirimler: what is waiting for you ("Sıra sende", moved here from
/// Keşfet) and your partner's latest moves, grouped as Mesajlar and Çift
/// etkinlikleri, newest first with when they really happened. Every row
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

  void _open(InboxEntry entry) {
    if (!entry.available) {
      Toast.show(context, context.l10n.inboxUnavailable);
    }
    unawaited(context.push(entry.route));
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
        ..invalidate(playSessionsProvider);
      await ref
          .read(inboxProvider.future)
          .catchError((Object _) => const <InboxEntry>[]);
      unawaited(_markSeen());
    }

    final first = inbox.value;
    final entries = [...?first, ..._older];
    final messages = entries
        .where((e) => e.section == InboxSection.messages)
        .toList();
    final activity = entries
        .where((e) => e.section != InboxSection.messages)
        .toList();
    // Everything open between you (as Keşfet's "Birlikte devam edin" was),
    // your move first; partner-next rows keep their Dürt.
    final yourTurn = [
      ...together.where((a) => a.needsYou),
      ...together.where((a) => !a.needsYou),
    ];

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
          art: const AtchaEmptyStateArt(
            AtchaArtwork.conversation,
            maxHeight: 150,
          ),
          title: l10n.inboxEmptyTitle,
          message: l10n.inboxEmptyBody,
          centered: true,
        ),
      ];
    } else {
      body = [
        if (yourTurn.isNotEmpty) ...[
          SectionHeader(title: l10n.togetherTitle),
          const SizedBox(height: AtchaSpace.md),
          for (final (i, a) in yourTurn.take(5).indexed) ...[
            if (i > 0) const SizedBox(height: AtchaSpace.sm),
            TogetherRow(
              activity: a,
              partnerName: name,
              onPressed: () => context.push(
                a.kind == TogetherKind.guide
                    ? Routes.guideSession(a.id)
                    : Routes.session(a.id),
              ),
            ),
          ],
          const SizedBox(height: AtchaSpace.x2l),
        ],
        if (messages.isNotEmpty) ...[
          SectionHeader(title: l10n.inboxMessages),
          const SizedBox(height: AtchaSpace.sm),
          for (final e in messages)
            _InboxRow(entry: e, partnerName: name, onPressed: () => _open(e)),
          const SizedBox(height: AtchaSpace.x2l),
        ],
        if (activity.isNotEmpty) ...[
          SectionHeader(title: l10n.inboxActivities),
          const SizedBox(height: AtchaSpace.sm),
          for (final e in activity)
            _InboxRow(entry: e, partnerName: name, onPressed: () => _open(e)),
        ],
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
        AtchaPageTitle(title: l10n.inboxTitle, lead: l10n.inboxLead),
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
    'discussion_message' =>
      e.count > 1
          ? l10n.inboxMessageMany(name, e.count)
          : l10n.inboxMessageOne(name),
    'memory_message' => l10n.inboxMemoryMessage(name),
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
    'partner_joined' => l10n.inboxJoined(name),
    'premium_shared' => l10n.inboxPremium(name),
    'date_plan_reminder' => l10n.inboxPlan,
    'important_date' || 'anniversary' || 'milestone' => l10n.inboxDate,
    _ => l10n.inboxOther,
  };
}

IconData _iconFor(InboxEntry e) => switch (e.kind) {
  'discussion_message' || 'memory_message' => AtchaIcons.discuss,
  'memory_added' => AtchaIcons.timeline,
  'game_started' ||
  'game_turn' ||
  'game_results' ||
  'game_nudge' => AtchaIcons.games,
  'guide_started' ||
  'guide_turn' ||
  'guide_results' ||
  'guide_nudge' => AtchaIcons.guides,
  'question_nudge' => AtchaIcons.handHeart,
  'partner_reacted' => AtchaIcons.heart,
  'date_plan_reminder' ||
  'important_date' ||
  'anniversary' ||
  'milestone' => AtchaIcons.calendar,
  'partner_joined' || 'premium_shared' => AtchaIcons.us,
  _ => AtchaIcons.today,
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
    final type = context.type;
    final sentence = inboxSentence(context.l10n, entry, partnerName);
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: sentence,
      builder: (context, state) => Padding(
        padding: const EdgeInsets.symmetric(
          vertical: AtchaSpace.md,
          horizontal: AtchaSpace.xs,
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.textPrimary.withValues(alpha: 0.06),
              ),
              child: Icon(
                _iconFor(entry),
                size: AtchaIcons.scaled(context, 20),
                color: entry.unread ? colors.rose : colors.textSecondary,
              ),
            ),
            const SizedBox(width: AtchaSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    sentence,
                    style: type.subhead.copyWith(
                      color: colors.textPrimary,
                      fontWeight: entry.unread
                          ? FontWeight.w600
                          : FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 2),
                  RelativeActivityLabel(at: entry.createdAt),
                ],
              ),
            ),
            if (entry.unread)
              Container(
                key: const ValueKey('inbox-unread-dot'),
                width: 8,
                height: 8,
                margin: const EdgeInsets.only(left: AtchaSpace.sm),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.rose,
                ),
              ),
          ],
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
