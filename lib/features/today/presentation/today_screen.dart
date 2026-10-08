import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/router.dart';
import '../../../core/analytics/analytics.dart';
import '../../../core/offline/connectivity.dart';
import '../../../core/supabase/failure.dart';
import '../../../core/time/clock.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../discuss/data/discussion_repository.dart';
import '../../discuss/domain/discussion.dart';
import '../../notifications/presentation/push_prompt.dart';
import '../../question/data/answer_draft_store.dart';
import '../../question/data/answer_outbox.dart';
import '../../question/domain/activity_item.dart';
import '../../question/domain/pending_answer.dart';
import '../../question/presentation/answer_intent.dart';
import '../../question/presentation/answer_text.dart';
import '../../question/presentation/saved_reveals.dart';
import '../../session/domain/session_snapshot.dart';
import '../../session/presentation/avatar_providers.dart';
import '../../session/presentation/session_controller.dart';
import '../domain/daily_round.dart';
import '../domain/today_card_state.dart';
import '../domain/today_payload.dart';
import 'today_controller.dart';
import 'widgets/daily_round_card.dart';
import 'widgets/secondary_line.dart';
import 'widgets/today_hero.dart';
import 'widgets/today_revealed.dart';

/// How often Today re-checks while it is waiting on someone (states 2, 3).
const todayPollInterval = Duration(seconds: 30);

/// "Bugün birlikte ne yapacağız?" — exactly three invitations: the day's
/// question (the emotional anchor, dominant), today's quiz and today's
/// game (five items each, one tap opens the whole round). Nothing else
/// competes here: more lives in Keşfet, history in Konuş.
class TodayScreen extends ConsumerStatefulWidget {
  const TodayScreen({super.key});

  @override
  ConsumerState<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends ConsumerState<TodayScreen> {
  late final AppLifecycleListener _lifecycle;
  Timer? _poll;
  bool _resumed = true;
  bool _sessionNudged = false;

  TodayController get _today => ref.read(todayControllerProvider.notifier);

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        _resumed = true;
        unawaited(_today.refresh());
      },
      onHide: () => _resumed = false,
    );
  }

  @override
  void dispose() {
    _poll?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  /// Pull to refresh: the question and both rounds come in one call.
  Future<void> _refreshAll() => _today.refresh();

  /// Polls only while waiting on someone, in the foreground, and while Today
  /// is the visible route.
  void _syncPolling(TodayStage? stage) {
    final waiting =
        stage == TodayStage.youAnswered || stage == TodayStage.partnerAnswered;
    if (waiting && _poll == null) {
      _poll = Timer.periodic(todayPollInterval, (_) {
        if (_resumed && _visible) unawaited(_today.refresh());
      });
    } else if (!waiting && _poll != null) {
      _poll!.cancel();
      _poll = null;
    }
  }

  bool get _visible {
    if (!mounted || !TickerMode.valuesOf(context).enabled) return false;
    final router = GoRouter.maybeOf(context);
    if (router == null) return true;
    return router.routerDelegate.currentConfiguration.uri.path == Routes.today;
  }

  Future<void> _openItem(ActivityItem item, {AnswerIntentKind? intent}) async {
    if (intent != null) {
      ref.read(answerIntentProvider.notifier).set(item.id, intent);
    }
    unawaited(
      ref
          .read(analyticsProvider)
          .track(
            AnalyticsEvent.todayQuestionOpened,
            props: {
              AnalyticsProp.source: 'today',
              AnalyticsProp.format: item.format.name,
            },
          ),
    );
    await context.push(Routes.answer(item.id));
    if (mounted) unawaited(_today.refresh());
  }

  /// One of Today's rounds: the round itself until both finished, then its
  /// result and conversation.
  Future<void> _openRound(DailyRound round) async {
    final quiz = round.slot == 'quiz';
    unawaited(
      ref
          .read(analyticsProvider)
          .track(
            quiz
                ? AnalyticsEvent.todayQuizOpened
                : AnalyticsEvent.todayGameOpened,
            props: {
              AnalyticsProp.gameType: round.gameTypeId,
              AnalyticsProp.packId: round.packId,
              AnalyticsProp.slot: round.slot,
            },
          ),
    );
    await context.push(
      round.state == DailyRoundState.done
          ? Routes.discussion(round.activityId)
          : Routes.session(round.activityId),
    );
    if (mounted) unawaited(_today.refresh());
  }

  /// Today's question's conversation.
  Future<void> _openTalk(ActivityItem item) async {
    await context.push(Routes.discussion(item.activityId, focus: true));
    if (mounted) unawaited(_today.refresh());
  }

  /// Tapping an option on the paper: the composer opens with it chosen
  /// (a draft, so nothing is sent until you seal it).
  Future<void> _pick(ActivityItem item, AnswerValue value) async {
    final userId = ref.read(sessionProvider).value?.userId;
    if (userId != null) {
      await ref
          .read(answerDraftStoreProvider)
          .write(userId, item.id, AnswerDraft(value: value));
    }
    if (mounted) await _openItem(item);
  }

  /// Your reactions as you just changed them, until Today's next read has
  /// them (keyed by activity).
  (String, List<ReactionSummary>)? _reactionsOverride;

  /// Reacting right on Today: optimistic, reverted (and said) on failure.
  Future<void> _toggleReaction(
    ActivityItem item,
    List<ReactionSummary> current,
    String emoji, {
    required bool on,
  }) async {
    final userId = ref.read(sessionProvider).value?.userId;
    if (userId == null) return;
    final before = _reactionsOverride;
    setState(
      () => _reactionsOverride = (
        item.activityId,
        toggledReactions(current, emoji, on: on, userId: userId),
      ),
    );
    try {
      final after = await ref
          .read(discussionRepositoryProvider)
          .toggleReaction(item.activityId, emoji, on: on);
      if (!mounted) return;
      setState(() => _reactionsOverride = (item.activityId, after));
      unawaited(
        ref
            .read(analyticsProvider)
            .track(
              on ? AnalyticsEvent.reactionAdded : AnalyticsEvent.reactionRemoved,
              props: {AnalyticsProp.category: 'question'},
            ),
      );
    } on Object catch (e) {
      if (!mounted) return;
      setState(() => _reactionsOverride = before);
      Toast.show(
        context,
        mapError(e).message(context.l10n),
        kind: ToastKind.error,
      );
    }
  }

  Future<void> _toggleSave(ActivityItem item) async {
    try {
      await ref
          .read(savedRevealsProvider.notifier)
          .toggle(item.id, presentation: item.presentation?.wire);
    } on Object catch (e) {
      if (mounted) {
        Toast.show(
          context,
          mapError(e).message(context.l10n),
          kind: ToastKind.error,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final today = ref.watch(todayControllerProvider);
    final session = ref.watch(sessionProvider).value;
    final online = ref.watch(isOnlineProvider);
    final view = today.value;
    final item = view?.payload.item;
    final pending = item == null
        ? null
        : ref.watch(pendingAnswerProvider(item.id)).value;

    if (item != null) {
      ref.listen(pendingAnswerProvider(item.id), (previous, next) {
        final now = next.value;
        if (now != null &&
            now.delivered &&
            previous?.value?.delivered != true) {
          unawaited(_today.refresh());
        }
      });
    }

    TodayCardState? card;
    if (view != null && session != null) {
      card = todayCardState(
        item,
        session,
        pending,
        myReacted:
            view.payload.discussion?.reactions.any((r) => r.mine) ?? false,
      );
      _maybeRefreshSession(view.payload, session);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _syncPolling(card?.stage);
    });

    final offline = !online || (view?.offline ?? false);
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            OfflineBanner(visible: offline && today.hasValue),
            Expanded(
              child: AtchaRefresh(
                onRefresh: _refreshAll,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    0,
                    AtchaSpace.lg,
                    0,
                    AtchaSpace.x3l + bottomInset,
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AtchaSpace.gutter,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: AtchaSpace.readable,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _Header(
                                day: view?.payload.day,
                                session: session,
                                onMark: () => context.push(Routes.settings),
                              ),
                              const SizedBox(height: AtchaSpace.x2l),
                              ..._content(
                                context,
                                today,
                                card,
                                pending,
                                session,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _maybeRefreshSession(TodayPayload payload, SessionSnapshot session) {
    // The partner joined since the session was read: catch the session up
    // once so names and state 0 resolve without a restart.
    if (_sessionNudged || session.isConnected || payload.partner == null) {
      return;
    }
    _sessionNudged = true;
    unawaited(Future.microtask(ref.read(sessionProvider.notifier).refresh));
  }

  List<Widget> _content(
    BuildContext context,
    AsyncValue<TodayView> today,
    TodayCardState? card,
    PendingAnswer? pending,
    SessionSnapshot? session,
  ) {
    final l10n = context.l10n;
    final view = today.value;
    if (view == null) {
      if (today.hasError && !today.isLoading) {
        return [
          const SizedBox(height: AtchaSpace.x2l),
          ErrorState(
            message: mapError(today.error!).message(l10n),
            onRetry: () => ref.invalidate(todayControllerProvider),
          ),
        ];
      }
      return const [TodayHeroSkeleton()];
    }
    final item = view.payload.item;
    if (item == null || card == null || session == null) {
      return [
        const SizedBox(height: AtchaSpace.x2l),
        EmptyState(
          title: l10n.todayEmptyTitle,
          message: l10n.todayEmptyBody,
          art: const ArtObject(
            AtchaObject.hourglass,
            size: AtchaSpace.x5l * 1.5,
          ),
        ),
        if (session != null) ..._rounds(context, view, session),
      ];
    }

    final partnerName = session.partner?.firstName.isNotEmpty == true
        ? session.partner!.firstName
        : (view.payload.partner?.firstName.isNotEmpty == true
              ? view.payload.partner!.firstName
              : l10n.partnerFallbackName);
    final myName = session.me.firstName.isEmpty
        ? l10n.you
        : session.me.firstName;
    final mine = view.payload.answerOf(session.userId);
    AnswerRecord? theirs;
    for (final a in view.payload.answers) {
      if (a.userId != session.userId) theirs = a;
    }
    // A delivered entry still quotes the answer until the refreshed
    // payload (with your row) arrives.
    final myValue = card.pending?.value ?? mine?.value ?? pending?.value;
    String? quote(AnswerValue? v, {required bool isMine}) => v == null
        ? null
        : answerText(
            context,
            item,
            v,
            answererName: isMine ? myName : partnerName,
            otherName: isMine ? partnerName : myName,
          );
    final revealed =
        card.stage == TodayStage.revealed || card.stage == TodayStage.reacted;
    final saved =
        revealed &&
        (ref.watch(savedRevealsProvider).value?.contains(item.id) ?? false);
    final eyebrow = itemEyebrow(
      context,
      item,
      today: view.payload.day ?? ref.read(clockProvider)(),
    );

    final lang = Localizations.localeOf(context).languageCode;
    final prompt = item.prompt.resolve(lang);
    final same = revealed ? _same(item, myValue, theirs?.value) : null;
    final Widget hero;
    if (revealed) {
      final serverReactions = view.payload.discussion?.reactions ?? const [];
      final reactions = _reactionsOverride?.$1 == item.activityId
          ? _reactionsOverride!.$2
          : serverReactions;
      final partnerId = session.partner?.id ?? theirs?.userId;
      hero = TodayRevealed(
        item: item,
        eyebrow: [eyebrow.last],
        prompt: prompt,
        yourName: myName,
        partnerName: partnerName,
        yourText: quote(myValue, isMine: true) ?? '',
        partnerText: quote(theirs?.value, isMine: false) ?? '',
        same: same,
        reactions: [
          for (final r in reactions)
            AtchaEmojiReaction(
              emoji: r.emoji,
              count: r.count,
              mine: r.mine,
              partner: partnerId != null && r.userIds.contains(partnerId),
            ),
        ],
        onToggleReaction: (emoji, on) =>
            unawaited(_toggleReaction(item, reactions, emoji, on: on)),
        messageCount: view.payload.discussion?.messageCount ?? 0,
        onTalk: () => unawaited(_openTalk(item)),
        saved: saved,
        onToggleSave: () => unawaited(_toggleSave(item)),
      );
    } else {
      hero = TodayHero(
        card: card,
        item: item,
        // The day is in the header; the paper keeps the register only.
        eyebrow: [eyebrow.last],
        prompt: prompt,
        yourName: myName,
        partnerName: partnerName,
        yourText: quote(myValue, isMine: true),
        partnerText: quote(theirs?.value, isMine: false),
        saved: saved,
        onAnswer: () => _openItem(item),
        onPick: (value) => unawaited(_pick(item, value)),
        onReveal: () => _openItem(item, intent: AnswerIntentKind.reveal),
        onOpen: () => _openItem(item),
        onEdit: () => _openItem(item, intent: AnswerIntentKind.edit),
        onRetry: card.pending == null
            ? null
            : () => unawaited(
                ref.read(answerOutboxProvider).retry(card.pending!.outboxId),
              ),
      );
    }

    return [
      hero,
      if (card.stage == TodayStage.partnerNotLinked) ...[
        const SizedBox(height: AtchaSpace.lg),
        TodaySecondaryLine(
          label: l10n.todayInvite,
          onPressed: () => context.push(Routes.connect),
        ),
      ],
      ..._rounds(context, view, session),
      PushPromptOnFirstReveal(revealed: revealed),
    ];
  }

  /// Bugünün Quiz'i and Bugünün Oyunu: one card each, or a quiet note
  /// while there is no partner (or no round).
  List<Widget> _rounds(
    BuildContext context,
    TodayView view,
    SessionSnapshot session,
  ) {
    final l10n = context.l10n;
    final rounds = view.payload.rounds;
    if (rounds == null) return const [];
    final partner = session.partner?.firstName;
    final partnerName = partner == null || partner.isEmpty
        ? l10n.partnerFallbackName
        : partner;
    Widget block(String label, DailyRound? round) {
      if (round != null) {
        return DailyRoundCard(
          label: label,
          round: round,
          partnerName: partnerName,
          onPressed: () => unawaited(_openRound(round)),
        );
      }
      return DailyRoundPlaceholder(
        label: label,
        message: rounds.partnerRequired
            ? l10n.todayRoundNeedsPartner
            : l10n.todayRoundNone,
        actionLabel: rounds.partnerRequired ? l10n.todayInvite : null,
        onAction: rounds.partnerRequired
            ? () => context.push(Routes.connect)
            : null,
      );
    }

    // A solo space shows one note, not two identical ones.
    if (rounds.partnerRequired && rounds.quiz == null && rounds.game == null) {
      return [
        const SizedBox(height: AtchaSpace.x2l),
        DailyRoundPlaceholder(
          label: l10n.todayRoundsSoloLabel,
          message: l10n.todayRoundNeedsPartner,
        ),
      ];
    }
    return [
      const SizedBox(height: AtchaSpace.x2l),
      block(l10n.todayQuizLabel, rounds.quiz).atchaEntrance(index: 1),
      const SizedBox(height: AtchaSpace.md),
      block(l10n.todayGameLabel, rounds.game).atchaEntrance(index: 2),
    ];
  }

  /// Both landed on the same thing (structured formats only).
  static bool? _same(ActivityItem item, AnswerValue? a, AnswerValue? b) {
    if (a == null || b == null || item.format == AnswerFormat.text) {
      return null;
    }
    if (a is WhoAnswer && b is WhoAnswer) return a.pick != b.pick;
    return a == b;
  }

}

/// The date as a quiet eyebrow, a warm greeting by name, and the two of
/// you as overlapping circles (the way into profile and settings).
class _Header extends ConsumerWidget {
  const _Header({
    required this.day,
    required this.session,
    required this.onMark,
  });

  final DateTime? day;
  final SessionSnapshot? session;
  final VoidCallback onMark;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final now = ref.read(clockProvider)();
    final date = day ?? now;
    final partner = session?.partner?.firstName;
    final name = session?.me.firstName ?? '';
    final greeting = switch (now.hour) {
      >= 5 && < 12 => l10n.todayGreetingMorning,
      >= 12 && < 18 => l10n.todayGreetingDay,
      >= 18 && < 23 => l10n.todayGreetingEvening,
      _ => l10n.todayGreetingNight,
    };
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                label: DateFormat.yMMMMEEEEd(locale).format(date),
                excludeSemantics: true,
                child: Eyebrow.parts([
                  DateFormat.MMMMd(locale).format(date),
                  DateFormat.EEEE(locale).format(date),
                ]),
              ),
              const SizedBox(height: AtchaSpace.xs),
              Semantics(
                header: true,
                child: Text(
                  name.isEmpty ? greeting : l10n.todayGreeting(greeting, name),
                  style: context.type.title2.copyWith(
                    color: context.colors.textPrimary,
                  ),
                  textScaler: AtchaType.displayScaler(context),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AtchaSpace.md),
        PairedAvatars(
          yourName: name,
          partnerName: partner == null || partner.isEmpty ? null : partner,
          yourImage: ref.watch(myAvatarImageProvider),
          partnerImage: partner == null || partner.isEmpty
              ? null
              : ref.watch(partnerAvatarImageProvider),
          onPressed: onMark,
        ),
      ],
    );
  }
}
