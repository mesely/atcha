import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/supabase/failure.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../discuss/presentation/widgets/konus_row.dart' show KonusTime;
import '../../guides/presentation/guide_providers.dart';
import '../../play/domain/together.dart';
import '../../play/presentation/play_providers.dart';
import '../../question/presentation/widgets/session_faces.dart';
import '../../session/presentation/session_controller.dart';
import '../data/inbox_repository.dart';
import '../domain/inbox_entry.dart';
import 'inbox_providers.dart';
import 'widgets/inbox_line.dart';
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
    final at = context.at;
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
        const SizedBox(height: 24),
        ErrorState(
          title: l10n.inboxLoadError,
          message: mapError(inbox.error!).message(l10n),
          onRetry: refresh,
        ),
      ];
    } else if (first == null) {
      body = const [SizedBox(height: 12), _InboxSkeleton()];
    } else if (entries.isEmpty && yourTurn.isEmpty) {
      body = [
        const SizedBox(height: 40),
        Center(
          child: AtStage(
            arch: true,
            wall: at.hue(AtHue.rose).felt,
            floor: const Color(0x33000000),
            width: 168,
            height: 200,
            sceneHeightFactor: .72,
            sceneBottomFactor: .07,
            scene: ExcludeSemantics(
              child: Image.asset(
                AtchaLove.phones.asset,
                height: 144,
                gaplessPlayback: true,
              ),
            ),
          ),
        ),
        const SizedBox(height: 22),
        Semantics(
          header: true,
          child: Text(
            l10n.inboxEmptyTitle,
            textAlign: TextAlign.center,
            style: AtType.h3.copyWith(color: at.ivory),
          ),
        ),
        const SizedBox(height: 10),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 290),
            child: Text(
              l10n.inboxEmptyBody,
              textAlign: TextAlign.center,
              style: AtType.small.copyWith(color: at.ivory2),
            ),
          ),
        ),
      ];
    } else {
      body = [
        if (yourTurn.isNotEmpty) ...[
          for (final a in yourTurn.take(5))
            TogetherRow(
              activity: a,
              partnerName: name,
              onPressed: () => unawaited(_openTogether(a)),
            ),
          const SizedBox(height: 6),
        ],
        for (final e in entries)
          _InboxRow(entry: e, partnerName: name, onPressed: () => _open(e)),
        if (_hasMore && entries.length >= 30) ...[
          const SizedBox(height: 20),
          Center(
            child: _loadingOlder
                ? const AtchaPairLoader()
                : AtButton(
                    label: l10n.inboxMore,
                    kind: AtButtonKind.ghost,
                    small: true,
                    expand: false,
                    onPressed: () => unawaited(_loadOlder(entries)),
                  ),
          ),
        ],
      ];
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        child: AtchaRefresh(
          onRefresh: refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              24,
              0,
              24,
              MediaQuery.paddingOf(context).bottom + 26,
            ),
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: AtIconButton(
                  AtIcons.back,
                  key: const ValueKey('inbox-back'),
                  semanticLabel: l10n.commonBack,
                  onPressed: () => unawaited(Navigator.of(context).maybePop()),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Large text grows the title, never so far that a
                        // word breaks in the middle.
                        LayoutBuilder(
                          builder: (context, c) {
                            final style = AtType.h1.copyWith(
                              fontSize: 38,
                              height: 44 / 38,
                              color: at.ivory,
                            );
                            return Semantics(
                              header: true,
                              child: Text(
                                l10n.inboxTitle,
                                style: style,
                                textScaler: AtchaType.wordSafeDisplayScaler(
                                  context,
                                  text: l10n.inboxTitle,
                                  style: style,
                                  maxWidth: c.maxWidth,
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  const LinkMedal(AtchaLinkMedal.bildirim, size: 64),
                ],
              ),
              const SizedBox(height: 14),
              ...body,
            ],
          ),
        ),
      ),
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
    'quiz_invite' => l10n.inboxQuizInvite(name),
    'capsule_ready' => l10n.inboxCapsule,
    'partner_joined' => l10n.inboxJoined(name),
    'premium_shared' => l10n.inboxPremium(name),
    'date_plan_reminder' => l10n.inboxPlan,
    'important_date' || 'anniversary' || 'milestone' => l10n.inboxDate,
    _ => l10n.inboxOther,
  };
}

/// The rows your partner's move made (their name opens the sentence): they
/// wear your partner's face, the kind of move as a small badge on it.
const _partnerKinds = {
  'discussion_message',
  'memory_message',
  'talk_topic',
  'memory_added',
  'partner_answered',
  'question_answered',
  'partner_reacted',
  'question_asked',
  'game_started',
  'game_turn',
  'guide_started',
  'guide_turn',
  'game_nudge',
  'guide_nudge',
  'question_nudge',
  'duel_invite',
  'quiz_invite',
  'partner_joined',
  'premium_shared',
};

/// What a row is about, as a thread-line glyph and the hue of its section.
(String, AtHue) _markFor(InboxEntry e) => switch (e.kind) {
  'weekly_report' => (AtIcons.star, AtHue.nar),
  'discussion_message' || 'talk_topic' => (AtIcons.talk, AtHue.rose),
  'memory_message' || 'memory_added' => (AtIcons.image, AtHue.kraft),
  'game_started' ||
  'game_turn' ||
  'game_results' => (AtIcons.puzzle, AtHue.lav),
  'guide_started' ||
  'guide_turn' ||
  'guide_results' => (AtIcons.map, AtHue.cini),
  'game_nudge' ||
  'guide_nudge' ||
  'question_nudge' => (AtIcons.hand, AtHue.saffron),
  'duel_invite' => (AtIcons.flag, AtHue.coral),
  'quiz_invite' => (AtIcons.flag, AtHue.saffron),
  'capsule_ready' => (AtIcons.envelope, AtHue.kraft),
  'partner_reacted' => (AtIcons.heart, AtHue.nar),
  'date_plan_reminder' => (AtIcons.calendar, AtHue.coral),
  'important_date' || 'anniversary' || 'milestone' => (AtIcons.gift, AtHue.nar),
  'partner_joined' => (AtIcons.us, AtHue.nar),
  'premium_shared' => (AtIcons.star, AtHue.saffron),
  _ => (AtIcons.today, AtHue.saffron),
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
    final sentence = inboxSentence(context.l10n, entry, partnerName);
    final (icon, hue) = _markFor(entry);
    final fromPartner = _partnerKinds.contains(entry.kind);
    // The shared list grammar: the source on the left (your partner's face
    // when it was their move, the kind of move on it), the sentence in the
    // middle (new ones in the row's weight, the ones you saw lighter), the
    // time on the sentence's first line in every row, the unread dot below
    // it.
    return InboxLine(
      title: sentence,
      titleWeight: entry.unread ? null : FontWeight.w500,
      leading: ExcludeSemantics(
        child: fromPartner
            ? _PartnerMark(icon: icon, hue: hue)
            : InboxTile(hue: hue, icon: icon),
      ),
      time: KonusTime(
        key: const ValueKey('inbox-time'),
        at: entry.createdAt,
        firm: true,
      ),
      dot: entry.unread,
      dotKey: const ValueKey('inbox-unread-dot'),
      onPressed: onPressed,
    );
  }
}

/// The ground of a row's kind mark: the hue's felt on the wine page; on the
/// yellow ground a stronger tint of the hue, so it never fades into the page.
/// Saffron, the page's own colour there, goes a step further, to its ink.
Color inboxSunTint(AtColors at, AtHue hue) {
  final tone = at.hue(hue);
  if (!at.sun) return tone.felt;
  if (hue == AtHue.saffron) return tone.ink;
  return Color.lerp(tone.ink, tone.felt, .35)!;
}

/// A row's kind as a tile: the hue's felt with its ink on the wine page; on
/// the yellow ground a stronger tint of the hue with the strokes in ink, so
/// it never fades into the page.
class InboxTile extends StatelessWidget {
  const InboxTile({
    super.key,
    required this.hue,
    required this.icon,
    this.size = 46,
    this.radius = 15,
  });

  final AtHue hue;
  final String icon;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final tone = at.hue(hue);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: inboxSunTint(at, hue),
        borderRadius: BorderRadius.circular(radius),
      ),
      child: AtIcon(icon, size: size * .55, color: at.sun ? at.ink : tone.ink),
    );
  }
}

/// Your partner's face, with the kind of their move as a small round badge
/// on its corner.
class _PartnerMark extends StatelessWidget {
  const _PartnerMark({required this.icon, required this.hue});

  final String icon;
  final AtHue hue;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final tone = at.hue(hue);
    return SizedBox(
      width: 46,
      height: 46,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          const SessionFace(partner: true, size: 46, ringWidth: 0),
          Positioned(
            right: -5,
            bottom: -4,
            child: Container(
              key: const ValueKey('inbox-kind-badge'),
              width: 22,
              height: 22,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: inboxSunTint(at, hue),
                border: Border.all(color: at.wine1, width: 2),
              ),
              child: AtIcon(icon, size: 12, color: at.sun ? at.ink : tone.ink),
            ),
          ),
        ],
      ),
    );
  }
}

class _InboxSkeleton extends StatelessWidget {
  const _InboxSkeleton();

  @override
  Widget build(BuildContext context) => Skeleton(
    child: Column(
      children: [
        for (var i = 0; i < 5; i++)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                SkeletonBox(width: 46, height: 46),
                SizedBox(width: 12),
                Expanded(child: SkeletonBox(height: 14)),
              ],
            ),
          ),
      ],
    ),
  );
}
