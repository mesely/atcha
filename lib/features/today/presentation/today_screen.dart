import 'dart:async';
import 'dart:math' as math;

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
import '../../monthly_review/presentation/review_entry.dart';
import '../../notifications/presentation/push_prompt.dart';
import '../../play/presentation/play_format.dart';
import '../../question/data/answer_outbox.dart';
import '../../question/domain/activity_item.dart';
import '../../question/domain/pending_answer.dart';
import '../../question/presentation/answer_intent.dart';
import '../../session/domain/session_snapshot.dart';
import '../../session/presentation/session_controller.dart';
import '../../together/data/presence.dart';
import '../../together/presentation/couple_faces.dart';
import '../../together/presentation/us_strip.dart';
import '../domain/daily_round.dart';
import '../domain/today_card_state.dart';
import '../domain/today_payload.dart';
import 'today_controller.dart';
import 'widgets/daily_question_invitation.dart';
import 'widgets/daily_skip.dart';
import 'widgets/today_loop.dart';
import 'widgets/today_progress.dart';
import 'widgets/waiting_room.dart';

/// How often Today re-checks while it is waiting on someone (states 2, 3),
/// in case the live pulse missed a change (a fallback, not the mechanism).
const todayPollInterval = Duration(seconds: 60);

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
  Timer? _rhythmTimer;
  bool _showRhythm = false;
  bool _resumed = true;
  bool _sessionNudged = false;

  /// The day's steps as last seen, to tell when one completes in front of
  /// you (a soft tick; the rail does the rest).
  List<TodayStep>? _seenSteps;
  (DateTime?, bool, bool)? _seenFor;

  TodayController get _today => ref.read(todayControllerProvider.notifier);

  @override
  void initState() {
    super.initState();
    // The week's rhythm is read once Today is on screen, never at start.
    _rhythmTimer = Timer(const Duration(milliseconds: 1800), () {
      if (mounted) setState(() => _showRhythm = true);
    });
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
    _rhythmTimer?.cancel();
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

  /// A step of the day moved forward while Today is on screen: one light
  /// tick, no confetti. The first read of a day, a refresh that changes
  /// nothing and changes that happened while another screen was in front
  /// stay silent.
  void _noteSteps(List<TodayStep>? steps, (DateTime?, bool, bool)? key) {
    final before = _seenSteps;
    final sameDay = _seenFor == key;
    _seenSteps = steps;
    _seenFor = key;
    if (steps == null || before == null || !sameDay) return;
    final advanced = [
      for (var i = 0; i < steps.length; i++)
        if (steps[i].index > before[i].index) i,
    ];
    if (advanced.isNotEmpty && _visible) unawaited(AtchaHaptics.light());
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

  /// A locked experience opens Atcha+ directly; closing it returns here.
  /// After a verified purchase Today refreshes and the requested experience
  /// opens.
  bool _openingPaywall = false;

  Future<void> _openAtchaPlus(
    String slot,
    Future<void> Function() thenOpen,
  ) async {
    if (_openingPaywall) return;
    _openingPaywall = true;
    final expected = ref.read(todayControllerProvider).value?.payload;
    final bought = await context.push<bool>(
      Routes.premium(source: 'today_$slot', returnOnSuccess: true),
    );
    _openingPaywall = false;
    if (!mounted || bought != true) return;
    await _today.refresh();
    final current = ref.read(todayControllerProvider).value;
    if (!mounted || current == null || current.lastError != null) return;
    if (current.payload.day != expected?.day || current.payload.locked(slot)) {
      return;
    }
    if (slot == 'question' && current.payload.item?.id != expected?.item?.id) {
      return;
    }
    await thenOpen();
  }

  /// Today's question's conversation.
  Future<void> _openTalk(ActivityItem item) async {
    await context.push(Routes.discussion(item.activityId, focus: true));
    if (mounted) unawaited(_today.refresh());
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

    // Your partner walks in: one soft tick, nothing else.
    ref.listen(partnerPresenceProvider, (previous, next) {
      if ((next.value?.inApp ?? false) && !(previous?.value?.inApp ?? false)) {
        unawaited(AtchaHaptics.selection());
      }
    });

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
    final stepsNow = view == null || card == null
        ? null
        : _steps(view.payload, card);
    final stepsFor = view == null
        ? null
        : (
            view.payload.day,
            view.payload.rounds?.quiz != null,
            view.payload.rounds?.game != null,
          );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _syncPolling(card?.stage);
      _noteSteps(stepsNow, stepsFor);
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
                // The day fills the screen: on a tall phone the spare height
                // goes between the sections (each gap grows up to a cap), not
                // into one blank block under the game card. When the words
                // outgrow the screen (2× text, short phones) it scrolls.
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverFillRemaining(
                      hasScrollBody: false,
                      // Padding inside the fill, so the bottom inset
                      // (which already clears the floating tab bar) is
                      // part of the screen, not added after it.
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          AtchaSpace.gutter,
                          AtchaSpace.md,
                          AtchaSpace.gutter,
                          AtchaSpace.lg + bottomInset,
                        ),
                        child: Align(
                          alignment: Alignment.topCenter,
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
                                ),
                                const SizedBox(height: AtchaSpace.lg),
                                ..._content(
                                  context,
                                  today,
                                  card,
                                  pending,
                                  session,
                                ),
                                // Whatever the caps leave stays at the end,
                                // under the last card.
                                const Spacer(),
                              ],
                            ),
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
    final payload = view.payload;
    final item = payload.item;
    final partnerName = session?.partner?.firstName.isNotEmpty == true
        ? session!.partner!.firstName
        : (payload.partner?.firstName.isNotEmpty == true
              ? payload.partner!.firstName
              : l10n.partnerFallbackName);
    final art = _art(payload);
    final presence = ref.watch(partnerPresenceProvider).value;

    // Before the partner joins: the user's own first answer, then a waiting
    // room with three things to do; no rounds, no strip.
    if (item != null && card?.stage == TodayStage.partnerNotLinked) {
      final questionLocked = payload.locked('question') && !card!.myAnswered;
      final skip = !questionLocked && !card!.myAnswered
          ? DailySkipLink(itemId: item.id, onSkipped: _today.refresh)
          : null;
      return [
        DailyQuestionInvitation(
          prompt: item.prompt.resolve(
            Localizations.localeOf(context).languageCode,
          ),
          art: art[0],
          status: card.myAnswered ? l10n.todayAnswerKept : l10n.todayAnswer,
          waiting: card.myAnswered,
          locked: questionLocked,
          onPressed: () => questionLocked
              ? unawaited(_openAtchaPlus('question', () => _openItem(item)))
              : unawaited(_openItem(item)),
        ),
        ?skip,
        const SizedBox(height: 14),
        WaitingRoomCard(
          answered: card.myAnswered,
          partnerName: payload.partner?.firstName,
        ),
      ];
    }

    // The day keeps its order (the question, the quiz, the game) so the
    // progress rail only ever fills; which of them is open as a card is
    // decided by what matters most right now.
    final entries = <TodayEntry>[
      if (item != null && card != null)
        _questionEntry(
          context,
          payload,
          item,
          card,
          partnerName,
          art[0],
          presence,
        ),
      for (final (slot, round, a) in [
        (TodaySlot.quiz, payload.rounds?.quiz, art[1]),
        (TodaySlot.game, payload.rounds?.game, art[2]),
      ])
        if (round != null)
          _roundEntry(context, payload, slot, round, partnerName, a, presence),
    ];
    final ordered = todayOrder(entries);
    final focus = ordered.isNotEmpty && ordered.first.actionable
        ? ordered.first
        : null;
    // What the free plan keeps closed follows what is open to you; both keep
    // the day's own order.
    final day = [
      for (final e in entries)
        if (!e.locked) e,
      for (final e in entries)
        if (e.locked) e,
    ];
    final steps = card == null ? null : _steps(payload, card);
    final allDone =
        steps != null &&
        payload.rounds?.quiz != null &&
        payload.rounds?.game != null &&
        todayAllDone(steps);
    final questionFresh =
        item != null &&
        card != null &&
        !card.myAnswered &&
        !card.partnerAnswered &&
        card.stage != TodayStage.revealed &&
        card.stage != TodayStage.reacted &&
        !payload.locked('question');
    final skip = questionFresh
        ? DailySkipLink(itemId: item.id, onSkipped: _today.refresh)
        : null;
    final deep = _deepTime(context, session, allDone);
    final status = steps == null
        ? null
        : todaySummary(
            steps,
            language: Localizations.localeOf(context).toLanguageTag(),
            partnerName: partnerName,
            complete:
                payload.rounds?.quiz != null && payload.rounds?.game != null,
          );

    // Quiet extras under an entry: the skip link under the question, a line
    // when your partner is on the focus right now.
    Widget? footerFor(TodayEntry e) {
      final isFocus = e.slot == focus?.slot;
      if (e.slot == TodaySlot.question && skip != null) {
        return isFocus
            ? Padding(
                padding: const EdgeInsets.only(top: AtchaSpace.sm),
                child: Center(child: skip),
              )
            : Align(alignment: AlignmentDirectional.centerEnd, child: skip);
      }
      if (isFocus && e.partnerHere) {
        return Padding(
          padding: const EdgeInsets.only(top: AtchaSpace.sm),
          child: Center(
            child: Text(
              l10n.presenceOnThis,
              style: context.type.footnote.copyWith(
                color: context.colors.todayQuestionAccent,
              ),
            ),
          ),
        );
      }
      return null;
    }

    final footers = <TodaySlot, Widget>{
      for (final e in entries) e.slot: ?footerFor(e),
    };

    return [
      UsStrip(statusLine: status),
      if (item == null && entries.isEmpty)
        EmptyState(
          title: l10n.todayEmptyTitle,
          message: l10n.todayEmptyBody,
          art: const LoveScene(LoveSpot.empty, height: 140, settle: false),
        ),
      // All three done: the day closes on a conversation, and the rail below
      // is full.
      if (allDone) ...[
        TodayClosureCard(
          onOpenConversation: () => unawaited(_openBestThread(payload)),
        ),
        const SizedBox(height: AtchaSpace.lg),
      ],
      if (day.isNotEmpty)
        TodayRailList(entries: day, focus: focus?.slot, footers: footers),
      // The month's review, once its window opens (draws nothing before).
      const Padding(
        padding: EdgeInsets.only(top: AtchaSpace.sm),
        child: MonthlyReviewTodayLine(),
      ),
      // Not done yet: the week so far, quietly, so there is a reason to come
      // back (the closure card carries it once the day is done).
      if (_showRhythm && !allDone && session?.isConnected == true) ...[
        const SizedBox(height: AtchaSpace.lg),
        const TodayRhythmFooter(),
      ],
      if (deep != null) ...[const SizedBox(height: AtchaSpace.lg), deep],
      if (payload.access?.freePlan ?? false) ...[
        const SizedBox(height: AtchaSpace.md),
        Text(
          l10n.todayFreeNote,
          textAlign: TextAlign.center,
          style: context.type.footnote.copyWith(
            color: context.colors.textTertiary,
          ),
        ),
      ],
      if (payload.access?.state == 'preview') ...[
        const SizedBox(height: AtchaSpace.sm),
        Center(
          child: TextButton(
            onPressed: () => context.push(Routes.premium(source: 'preview')),
            child: Text(switch (payload.access?.previewExpiresAt) {
              final end? when end.isAfter(DateTime.now()) =>
                '${l10n.previewTitle} · ${context.l10n.todayHLeft(end.difference(DateTime.now()).inHours)}',
              _ => l10n.previewTitle,
            }, style: context.type.footnote),
          ),
        ),
      ],
      // The page ends with the pair of the hour: a kitchen in the morning, a
      // picnic by day, a blanket in the evening, asleep at night.
      if (!(item == null && entries.isEmpty))
        const LoveInterlude(LoveSpot.today, tallHeight: 180, wideHeight: 132),
      PushPromptOnFirstReveal(
        revealed:
            card?.stage == TodayStage.revealed ||
            card?.stage == TodayStage.reacted,
      ),
    ];
  }

  TodayEntry _questionEntry(
    BuildContext context,
    TodayPayload payload,
    ActivityItem item,
    TodayCardState card,
    String partnerName,
    AtchaArtwork? art,
    PartnerHere? presence,
  ) {
    final l10n = context.l10n;
    final revealed =
        card.stage == TodayStage.revealed || card.stage == TodayStage.reacted;
    final ready = card.stage == TodayStage.bothAnswered;
    final locked =
        payload.locked('question') && !card.myAnswered && !card.partnerAnswered;
    final here = presence?.on(PresenceSurface.item(item.id)) ?? false;
    final status = switch (card.stage) {
      TodayStage.bothAnswered => l10n.todayFocusReady,
      TodayStage.revealed || TodayStage.reacted => l10n.todayRoundDone,
      _ when card.myAnswered => l10n.todayRoundWaiting(partnerName),
      _ when card.partnerAnswered => l10n.todayPartnerWaitingOnYou(partnerName),
      _ => l10n.todayFocusQuestionOpen,
    };
    return TodayEntry(
      slot: TodaySlot.question,
      label: l10n.todayQuestionLabel,
      title: item.prompt.resolve(Localizations.localeOf(context).languageCode),
      status: status,
      cta: locked
          ? l10n.todayLockedStatus
          : ready
          ? l10n.todayReveal
          : revealed
          ? l10n.todayOpenConversation
          : card.myAnswered
          ? status
          : l10n.todayAnswer,
      step: _questionStep(card),
      you: card.myAnswered ? FaceState.done : FaceState.open,
      partner: here
          ? FaceState.here
          : card.partnerAnswered
          ? FaceState.done
          : FaceState.open,
      waitingForPartner: card.myAnswered && !card.partnerAnswered,
      partnerStarted: card.partnerAnswered && !card.myAnswered,
      ready: ready,
      done: revealed,
      partnerHere: here,
      locked: locked,
      unread: payload.discussion?.unreadCount ?? 0,
      art: art,
      onOpen: () => locked
          ? unawaited(_openAtchaPlus('question', () => _openItem(item)))
          : revealed
          ? unawaited(_openTalk(item))
          : unawaited(
              _openItem(item, intent: ready ? AnswerIntentKind.reveal : null),
            ),
    );
  }

  TodayEntry _roundEntry(
    BuildContext context,
    TodayPayload payload,
    TodaySlot slot,
    DailyRound round,
    String partnerName,
    AtchaArtwork? art,
    PartnerHere? presence,
  ) {
    final l10n = context.l10n;
    final quiz = slot == TodaySlot.quiz;
    final state = round.state;
    final locked =
        payload.locked(round.slot) &&
        round.myAnswered == 0 &&
        round.partnerAnswered == 0;
    // The topic of the round, so the row says what it is about before it
    // opens (never a question). Not repeated when the title already says it.
    final title = localized(context, round.title);
    final topicName = round.packTitle == null
        ? ''
        : localized(context, round.packTitle!).trim();
    final showTopic =
        topicName.isNotEmpty &&
        !title.toLowerCase().contains(topicName.toLowerCase());
    final here =
        presence?.on(PresenceSurface.activity(round.activityId)) ?? false;
    final partnerAhead = round.partnerAnswered > round.myAnswered;
    final status = switch (state) {
      DailyRoundState.done => l10n.todayRoundDone,
      DailyRoundState.waitingForPartner =>
        round.partnerAnswered > 0
            ? l10n.todayRoundPartnerProgress(
                partnerName,
                round.partnerAnswered,
                round.total,
              )
            : l10n.todayRoundWaiting(partnerName),
      DailyRoundState.yourTurn when partnerAhead =>
        l10n.todayPartnerWaitingOnYou(partnerName),
      DailyRoundState.yourTurn when round.myAnswered > 0 =>
        l10n.todayRoundYourProgress(round.myAnswered, round.total),
      DailyRoundState.yourTurn => l10n.todayRoundSize(round.total),
    };
    return TodayEntry(
      slot: slot,
      label: quiz ? l10n.todayQuizLabel : l10n.todayGameLabel,
      title: title,
      subtitle: showTopic ? topicName : null,
      topicId: showTopic ? round.packId : null,
      step: _roundStep(round),
      status: status,
      cta: locked
          ? l10n.todayLockedStatus
          : switch (state) {
              DailyRoundState.done => l10n.todayOpenConversation,
              DailyRoundState.waitingForPartner => status,
              DailyRoundState.yourTurn when round.myAnswered > 0 =>
                l10n.commonContinue,
              DailyRoundState.yourTurn => l10n.playStart,
            },
      you: round.total > 0 && round.myAnswered >= round.total
          ? FaceState.done
          : FaceState.open,
      partner: here
          ? FaceState.here
          : round.total > 0 && round.partnerAnswered >= round.total
          ? FaceState.done
          : FaceState.open,
      waitingForPartner: state == DailyRoundState.waitingForPartner,
      partnerStarted: state == DailyRoundState.yourTurn && partnerAhead,
      myStarted: round.myAnswered > 0,
      done: state == DailyRoundState.done,
      partnerHere: here,
      locked: locked,
      unread: round.unreadCount,
      art: art,
      gameTypeId: round.gameTypeId,
      onOpen: () => unawaited(
        locked
            ? _openAtchaPlus(round.slot, () => _openRound(round))
            : _openRound(round),
      ),
    );
  }

  /// The day's conversation to open from the closure: the question's if it
  /// is open, else a round with something unread, else the game.
  String? _bestThread(TodayPayload payload) {
    final item = payload.item;
    final rounds = [?payload.rounds?.quiz, ?payload.rounds?.game];
    if (item != null && item.status.revealed) return item.activityId;
    for (final r in rounds) {
      if (r.unreadCount > 0) return r.activityId;
    }
    return rounds.isEmpty ? item?.activityId : rounds.last.activityId;
  }

  Future<void> _openBestThread(TodayPayload payload) async {
    final id = _bestThread(payload);
    if (id == null) return;
    await context.push(Routes.discussion(id, focus: true));
    if (mounted) unawaited(_today.refresh());
  }

  /// Layer 3 at the right moment, one at most and only once the loop asks
  /// for nothing: the anniversary week → a time capsule; the year's turn →
  /// Bizim yılımız; a free evening or weekend after the day is done →
  /// something longer together.
  Widget? _deepTime(
    BuildContext context,
    SessionSnapshot? session,
    bool allDone,
  ) {
    final l10n = context.l10n;
    final now = ref.read(clockProvider)();
    final start = session?.couple?.relationshipStart;
    void open(String route, String kind, {bool tab = false}) {
      unawaited(
        ref
            .read(analyticsProvider)
            .track(
              AnalyticsEvent.deepTimeOpened,
              props: {AnalyticsProp.kind: kind},
            ),
      );
      if (tab) {
        context.go(route);
      } else {
        unawaited(context.push(route));
      }
    }

    if (start != null && session?.isConnected == true) {
      var next = DateTime(now.year, start.month, start.day);
      if (next.isBefore(DateTime(now.year, now.month, now.day))) {
        next = DateTime(now.year + 1, start.month, start.day);
      }
      final days = next
          .difference(DateTime(now.year, now.month, now.day))
          .inDays;
      if (days <= 7 && next.year > start.year) {
        return DeepTimeEntry(
          title: l10n.deepAnniversaryTitle,
          detail: l10n.deepAnniversaryBody,
          art: AtchaArtwork.capsuleSealed,
          onPressed: () => open(Routes.capsule, 'capsule'),
        );
      }
    }
    final yearSeason =
        (now.month == 12 && now.day >= 20) || (now.month == 1 && now.day <= 15);
    if (yearSeason && session?.isConnected == true) {
      return DeepTimeEntry(
        title: l10n.deepYearTitle,
        detail: l10n.deepYearBody,
        art: AtchaArtwork.yearInReview,
        onPressed: () => open(Routes.year, 'year'),
      );
    }
    final weekend =
        now.weekday >= DateTime.friday && now.hour >= 17 ||
        now.weekday == DateTime.saturday ||
        now.weekday == DateTime.sunday;
    if (allDone && (weekend || now.hour >= 19)) {
      return DeepTimeEntry(
        title: l10n.deepTimeTitle,
        detail: l10n.deepTimeBody,
        art: AtchaArtwork.timeTogether,
        onPressed: () => open(Routes.exploreDeep, 'explore', tab: true),
      );
    }
    return null;
  }

  /// The art of the day's question, quiz and game: three different looks,
  /// even when all three come from one topic.
  static List<AtchaArtwork?> _art(TodayPayload payload) {
    final rounds = payload.rounds;
    return AtchaArtwork.forToday([
      (packId: payload.item?.packId, fallback: AtchaArtwork.dailyQuestion),
      for (final r in [rounds?.quiz, rounds?.game])
        (packId: r?.packId, fallback: AtchaArtwork.forGameType(r?.gameTypeId)),
    ]);
  }

  /// Where each of you is with the question, the quiz and the game, from
  /// the server's progress for both sides.
  static List<TodayStep> _steps(TodayPayload payload, TodayCardState card) {
    final rounds = payload.rounds;
    return [
      _questionStep(card),
      _roundStep(rounds?.quiz),
      _roundStep(rounds?.game),
    ];
  }

  static TodayStep _questionStep(TodayCardState card) => !card.myAnswered
      ? TodayStep.open
      : card.partnerAnswered
      ? TodayStep.both
      : TodayStep.mine;

  static TodayStep _roundStep(DailyRound? r) {
    if (r == null || r.total == 0 || r.myAnswered < r.total) {
      return TodayStep.open;
    }
    return r.partnerAnswered >= r.total ? TodayStep.both : TodayStep.mine;
  }
}

/// A gap in Today's vertical rhythm: at least [min] (short phones, large
/// text), growing with the screen's spare height up to [max]. Gaps share
/// the spare height in proportion to their minimums. (A flex factor equal
/// to the minimum also keeps the column's intrinsic height exact, which
/// the fill-the-screen sliver measures.)
class TodayGap extends StatelessWidget {
  const TodayGap({super.key, required this.min, required this.max});

  final double min;
  final double max;

  @override
  Widget build(BuildContext context) => Flexible(
    flex: math.max(1, min.round()),
    child: ConstrainedBox(
      constraints: BoxConstraints(minHeight: min, maxHeight: max),
      child: const SizedBox.expand(),
    ),
  );
}

/// The date as a quiet eyebrow and a warm greeting by name. The bell and
/// the two of you sit in the shell's pinned top actions.
class _Header extends ConsumerWidget {
  const _Header({required this.day, required this.session});

  final DateTime? day;
  final SessionSnapshot? session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final now = ref.read(clockProvider)();
    final date = day ?? now;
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
                  // The one personal line of the app, set in the serif.
                  style: context.type.moment.copyWith(
                    fontSize: 31,
                    height: 1.12,
                    fontWeight: FontWeight.w400,
                    letterSpacing: -0.6,
                    color: context.colors.textPrimary,
                  ),
                  textScaler: AtchaType.displayScaler(context),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
