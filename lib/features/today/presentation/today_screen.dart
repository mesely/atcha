import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/router.dart';
import '../../../app/top_actions.dart';
import '../../../core/analytics/analytics.dart';
import '../../../core/offline/connectivity.dart';
import '../../../core/supabase/failure.dart';
import '../../../core/time/clock.dart';
import '../../../design/art/love.dart';
import '../../../design/design.dart';
import '../../celebration/celebration.dart';
import '../../discuss/presentation/discussion_providers.dart';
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
import '../domain/daily_round.dart';
import '../domain/today_card_state.dart';
import '../domain/today_payload.dart';
import 'today_controller.dart';
import 'widgets/daily_skip.dart';
import 'widgets/today_closure.dart';
import 'widgets/today_head.dart';
import 'widgets/today_hero.dart';
import 'widgets/today_loop.dart';
import 'widgets/today_peek.dart';
import 'widgets/today_progress.dart';
import 'widgets/today_rows.dart';
import 'widgets/today_states.dart';
import 'widgets/waiting_room.dart';

/// How often Today re-checks while it is waiting on someone (states 2, 3),
/// in case the live pulse missed a change (a fallback, not the mechanism).
const todayPollInterval = Duration(seconds: 60);

/// "Bugün birlikte ne yapacağız?" — exactly three invitations: the day's
/// question (the emotional anchor), today's quiz and today's game (five
/// items each, one tap opens the whole round). The day's open step is one
/// paper card (the board's hero); the others are rows on the day's rail.
/// Nothing else competes here: more lives in Keşfet, history in Konuş.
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

  /// The day's steps as last seen, to tell when one completes in front of
  /// you (a soft tick; the rail does the rest).
  List<TodayStep>? _seenSteps;
  (DateTime?, bool, bool)? _seenFor;

  TodayController get _today => ref.read(todayControllerProvider.notifier);

  /// The decorations were rolled again: the scenes over the card and on the
  /// shelf are drawn anew.
  void _onRoll() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    loveEpoch.addListener(_onRoll);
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
    loveEpoch.removeListener(_onRoll);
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
    // The last of the day's three just closed in front of you: a party.
    final hasAll = key != null && key.$2 && key.$3;
    if (hasAll && todayAllDone(steps) && !todayAllDone(before) && _visible) {
      final day = key.$1?.toIso8601String().substring(0, 10) ?? 'today';
      unawaited(celebrateStreak(context, ref, key: 'today:$day'));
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
    final inset = MediaQuery.paddingOf(context);
    final content = _content(context, today, card, pending, session);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OfflineBanner(visible: offline && today.hasValue),
                Expanded(
                  child: AtchaRefresh(
                    onRefresh: _refreshAll,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      // The body runs under the nav shelf: the bottom inset
                      // already is its height.
                      padding: EdgeInsets.fromLTRB(
                        AtchaSpace.gutter,
                        4,
                        AtchaSpace.gutter,
                        inset.bottom + 26,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: AtchaSpace.readable,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: content.children,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            // The day is done: the two of you stand on the nav shelf.
            if (content.standing)
              AtOnBar(
                right: 10,
                child: LoveFigure(
                  pickLove(LoveSpot.dayDone, loveClock()),
                  height: 190,
                  settle: false,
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

  /// What the page is made of, and whether the pair stands on the shelf.
  ({List<Widget> children, bool standing}) _content(
    BuildContext context,
    AsyncValue<TodayView> today,
    TodayCardState? card,
    PendingAnswer? pending,
    SessionSnapshot? session,
  ) {
    final l10n = context.l10n;
    final view = today.value;
    const top = TodayTopRow();
    ({List<Widget> children, bool standing}) page(List<Widget> c) =>
        (children: c, standing: false);

    if (view == null) {
      if (today.hasError && !today.isLoading) {
        return page([
          top,
          TodayNotice(
            title: null,
            message: mapError(today.error!).message(l10n),
            actionLabel: l10n.commonRetry,
            object: 'mend',
            hue: AtHue.nar,
            onAction: () => ref.invalidate(todayControllerProvider),
          ),
        ]);
      }
      return page([
        top,
        const SizedBox(height: 18),
        TodayHead(
          date: _dateLine(context, null),
          headline: _greeting(context, session),
        ),
        const TodaySkeleton(),
      ]);
    }
    final payload = view.payload;
    final item = payload.item;
    final partnerName = session?.partner?.firstName.isNotEmpty == true
        ? session!.partner!.firstName
        : (payload.partner?.firstName.isNotEmpty == true
              ? payload.partner!.firstName
              : l10n.partnerFallbackName);
    final presence = ref.watch(partnerPresenceProvider).value;
    final date = _dateLine(context, payload.day);
    final greeting = _greeting(context, session);
    final lang = Localizations.localeOf(context).languageCode;

    // Before the partner joins: the user's own first answer, then a waiting
    // room with three things to do; no rounds.
    if (item != null && card?.stage == TodayStage.partnerNotLinked) {
      final questionLocked = payload.locked('question') && !card!.myAnswered;
      final skip = !questionLocked && !card!.myAnswered
          ? DailySkipLink(itemId: item.id, onSkipped: _today.refresh)
          : null;
      final entry = _questionEntry(
        context,
        payload,
        item,
        card,
        partnerName,
        presence,
      );
      final joining = payload.partner?.firstName;
      final waitingBody = joining == null || joining.isEmpty
          ? l10n.waitingRoomBodyAnonymous
          : l10n.waitingRoomBody(joining);
      return page([
        top,
        const SizedBox(height: 18),
        TodayHead(
          date: date,
          headline: card.myAnswered ? l10n.todayHeadWaiting : greeting,
          sub: card.myAnswered ? waitingBody : null,
        ),
        SizedBox(
          height: _peekGap(
            entry,
            card.myAnswered ? TodayHeroKind.waiting : TodayHeroKind.invite,
          ),
        ),
        TodayHero(
          entry: entry,
          kind: card.myAnswered ? TodayHeroKind.waiting : TodayHeroKind.invite,
          caption: l10n.todayInviteCaption,
          sealedTitle: l10n.todaySealedTitle,
          sealedBody: l10n.todaySealedBody,
          footer: skip,
        ),
        WaitingRoomCard(
          answered: card.myAnswered,
          partnerName: payload.partner?.firstName,
        ),
      ]);
    }

    // The day keeps its order (the question, the quiz, the game) so the
    // progress rail only ever fills; which of them is the open card is
    // decided by what matters most right now.
    final entries = <TodayEntry>[
      if (item != null && card != null)
        _questionEntry(context, payload, item, card, partnerName, presence),
      for (final (slot, round) in [
        (TodaySlot.quiz, payload.rounds?.quiz),
        (TodaySlot.game, payload.rounds?.game),
      ])
        if (round != null)
          _roundEntry(context, payload, slot, round, partnerName, presence),
    ];
    final ordered = todayOrder(
      entries,
      lead: TodayRotation.enabled
          ? todayLead(payload.day ?? ref.read(clockProvider)())
          : null,
    );
    var focus = ordered.isNotEmpty && ordered.first.actionable
        ? ordered.first
        : null;
    final question = entries
        .where((e) => e.slot == TodaySlot.question)
        .firstOrNull;
    // Your answer waits for your partner and nothing else asks for you: the
    // sealed envelope is the day's card (the board's "kapalı zarfta").
    final sealed =
        focus == null &&
        question != null &&
        card?.stage == TodayStage.youAnswered &&
        !question.locked;
    if (sealed) focus = question;

    final steps = card == null ? null : _steps(payload, card);
    final allDone =
        steps != null &&
        payload.rounds?.quiz != null &&
        payload.rounds?.game != null &&
        todayAllDone(steps);
    // The day closes on a conversation once nothing is left to open: your
    // answers waiting to be opened come first.
    final closing = allDone && focus == null;
    final rail = todayRailStates(
      [for (final e in entries) e.step],
      locked: {
        for (final (i, e) in entries.indexed)
          if (e.locked) i,
      },
    );
    final railOf = {for (final (i, e) in entries.indexed) e.slot: rail[i]};

    // The skip link, while nobody has answered; a line when your partner is
    // on the open card right now.
    final questionFresh =
        item != null &&
        card != null &&
        !card.myAnswered &&
        !card.partnerAnswered &&
        card.stage != TodayStage.revealed &&
        card.stage != TodayStage.reacted &&
        !payload.locked('question');
    Widget? footer;
    if (focus != null) {
      if (focus.slot == TodaySlot.question && questionFresh) {
        footer = DailySkipLink(itemId: item.id, onSkipped: _today.refresh);
      } else if (focus.partnerHere) {
        footer = SizedBox(
          height: 44,
          child: Center(
            child: Text(
              l10n.presenceOnThis,
              style: AtType.cap.copyWith(color: context.at.ink2),
            ),
          ),
        );
      }
    }

    // Which headline the day wears.
    final TodayHeroKind? kind;
    final String headline;
    String? sub;
    var subWidth = 300.0;
    if (closing) {
      kind = null;
      headline = l10n.todayClosureTitle;
      sub = l10n.todayClosureBody;
    } else if (focus != null && focus.slot == TodaySlot.question) {
      switch (card?.stage) {
        case TodayStage.youAnswered:
          kind = TodayHeroKind.waiting;
          headline = l10n.todayHeadWaiting;
          sub = l10n.todayHeadWaitingBody(partnerName);
          subWidth = 290;
        case TodayStage.partnerAnswered:
          kind = TodayHeroKind.partner;
          headline = l10n.todayHeadPartner(partnerName);
          sub = l10n.todayHeadPartnerBody;
        case TodayStage.bothAnswered:
          kind = TodayHeroKind.ready;
          headline = l10n.todayHeadReady;
          sub = l10n.todayHeadReadyBody;
        default:
          kind = TodayHeroKind.invite;
          headline = greeting;
      }
    } else {
      kind = focus == null ? null : TodayHeroKind.invite;
      headline = greeting;
    }
    final here = session?.isConnected == true && (presence?.inApp ?? false);
    if (sub == null && here && !closing) {
      sub = l10n.presenceHere(partnerName);
    }

    final rest = [
      for (final e in entries)
        if (e.slot != focus?.slot && !e.done) e,
    ];
    final finished = [
      for (final e in entries)
        if (e.slot != focus?.slot && e.done) e,
    ];
    List<RailState> statesOf(List<TodayEntry> list) => [
      for (final e in list) railOf[e.slot]!,
    ];
    final deep = _deepTime(context, session, allDone);
    // At large text the pair steps off the shelf: the rows take the width.
    // The pair also stays home on a short screen, where it would reach the
    // paper above it.
    final room =
        MediaQuery.textScalerOf(context).scale(1) < 1.5 &&
        MediaQuery.sizeOf(context).height >= 760;
    final stand = closing && room ? 104.0 : 0.0;
    final empty = item == null && entries.isEmpty;

    final children = <Widget>[
      top,
      const SizedBox(height: 18),
      TodayHead(
        date: date,
        headline: headline,
        sub: sub,
        subMaxWidth: subWidth,
      ),
      if (empty)
        TodayNotice(title: l10n.todayEmptyTitle, message: l10n.todayEmptyBody),
      if (closing && item != null) ...[
        const SizedBox(height: 22),
        TodayClosurePaper(
          prompt: item.prompt.resolve(lang),
          onOpen: () => unawaited(_openBestThread(payload)),
          onStarter: (text) => unawaited(_startWith(item, text)),
        ),
      ],
      if (focus != null && kind != null) ...[
        SizedBox(height: _peekGap(focus, kind)),
        TodayHero(
          entry: focus,
          kind: kind,
          caption: switch ((focus.slot, kind)) {
            (TodaySlot.question, TodayHeroKind.invite) =>
              l10n.todayInviteCaption,
            (TodaySlot.question, _) => null,
            _ => TodayRow.metaOf(context, focus),
          },
          sealedTitle: l10n.todaySealedTitle,
          sealedBody: l10n.todaySealedBody,
          footer: footer,
        ),
      ],
      if (rest.isNotEmpty) ...[
        SizedBox(height: closing ? 22 : 28),
        AtEyebrow(l10n.todayNext),
        TodayRows(entries: rest, states: statesOf(rest), endPadding: stand),
      ],
      if (finished.isNotEmpty) ...[
        SizedBox(height: rest.isNotEmpty ? 28 : 22),
        AtEyebrow(l10n.todayDoneList),
        TodayRows(
          entries: finished,
          states: statesOf(finished),
          endPadding: stand,
        ),
      ],
      // The month's review, once its window opens (draws nothing before).
      Padding(
        padding: EdgeInsetsDirectional.only(top: 6, end: stand),
        child: const MonthlyReviewTodayLine(),
      ),
      if (deep != null) ...[
        const SizedBox(height: 22),
        Padding(
          padding: EdgeInsetsDirectional.only(end: stand),
          child: deep,
        ),
      ],
      if (payload.access?.freePlan ?? false) ...[
        const SizedBox(height: 18),
        Text(
          l10n.todayFreeNote,
          textAlign: TextAlign.center,
          style: AtType.cap.copyWith(color: context.at.ivory3),
        ),
      ],
      if (payload.access?.state == 'preview') ...[
        const SizedBox(height: 10),
        Center(
          child: AtLink(switch (payload.access?.previewExpiresAt) {
            final end? when end.isAfter(DateTime.now()) =>
              '${l10n.previewTitle} · ${l10n.todayHLeft(end.difference(DateTime.now()).inHours)}',
            _ => l10n.previewTitle,
          }, onPressed: () => context.push(Routes.premium(source: 'preview'))),
        ),
      ],
      PushPromptOnFirstReveal(
        revealed:
            card?.stage == TodayStage.revealed ||
            card?.stage == TodayStage.reacted,
      ),
    ];
    return (children: children, standing: closing && room);
  }

  /// The room above the open card for the scene that looks over its edge.
  double _peekGap(TodayEntry entry, TodayHeroKind kind) =>
      TodayPeek.reserve(pickLove(LoveSpot.today, loveClock()));

  /// "24 Ekim · Cumartesi", from the couple's day (or the clock).
  String _dateLine(BuildContext context, DateTime? day) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final date = day ?? ref.read(clockProvider)();
    return '${DateFormat.MMMMd(locale).format(date)} · '
        '${DateFormat.EEEE(locale).format(date)}';
  }

  /// "İyi akşamlar, *Defne*": by the hour, with your name as the accent.
  String _greeting(BuildContext context, SessionSnapshot? session) {
    final l10n = context.l10n;
    final now = ref.read(clockProvider)();
    final greeting = switch (now.hour) {
      >= 5 && < 12 => l10n.todayGreetingMorning,
      >= 12 && < 18 => l10n.todayGreetingDay,
      >= 18 && < 23 => l10n.todayGreetingEvening,
      _ => l10n.todayGreetingNight,
    };
    final name = (session?.me.firstName ?? '').replaceAll(RegExp('[<>]'), '');
    return name.isEmpty ? greeting : l10n.todayGreetingName(greeting, name);
  }

  /// A chip of the closure: that line goes into the question's conversation,
  /// and the conversation opens with it.
  Future<void> _startWith(ActivityItem item, String text) async {
    final thread = discussionProvider(item.activityId);
    // Kept alive until the conversation is on screen (it listens itself).
    final hold = ref.listenManual(thread, (_, _) {});
    try {
      await ref.read(thread.future);
      unawaited(ref.read(thread.notifier).send(text));
    } on Object {
      // Offline or not loaded: the conversation still opens, without the line.
    }
    try {
      if (mounted) await _openTalk(item);
    } finally {
      hold.close();
    }
  }

  TodayEntry _questionEntry(
    BuildContext context,
    TodayPayload payload,
    ActivityItem item,
    TodayCardState card,
    String partnerName,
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
      TodayStage.revealed || TodayStage.reacted => l10n.todayFocusReady,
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
        return TodayDeepRow(
          title: l10n.deepAnniversaryTitle,
          detail: l10n.deepAnniversaryBody,
          object: 'letter',
          hue: AtHue.kraft,
          onPressed: () => open(Routes.capsule, 'capsule'),
        );
      }
    }
    final yearSeason =
        (now.month == 12 && now.day >= 20) || (now.month == 1 && now.day <= 15);
    if (yearSeason && session?.isConnected == true) {
      return TodayDeepRow(
        title: l10n.deepYearTitle,
        detail: l10n.deepYearBody,
        object: 'star',
        hue: AtHue.saffron,
        onPressed: () => open(Routes.year, 'year'),
      );
    }
    final weekend =
        now.weekday >= DateTime.friday && now.hour >= 17 ||
        now.weekday == DateTime.saturday ||
        now.weekday == DateTime.sunday;
    if (allDone && (weekend || now.hour >= 19)) {
      return TodayDeepRow(
        title: l10n.deepTimeTitle,
        detail: l10n.deepTimeBody,
        object: 'sunset',
        hue: AtHue.cini,
        onPressed: () => open(Routes.exploreDeep, 'explore', tab: true),
      );
    }
    return null;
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

/// A deeper thing at the right moment (Layer 3), as a board row: never more
/// than one, and only when the day's loop is not asking for anything.
class TodayDeepRow extends StatelessWidget {
  const TodayDeepRow({
    super.key,
    required this.title,
    required this.detail,
    required this.object,
    required this.hue,
    required this.onPressed,
  });

  final String title;
  final String detail;
  final String object;
  final AtHue hue;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return AtchaPressable(
      key: const ValueKey('today-deep-time'),
      onPressed: onPressed,
      semanticLabel: '$title. $detail',
      excludeChildSemantics: true,
      scaleOnPress: false,
      builder: (context, state) => AtRow(
        title: title,
        meta: detail,
        hue: hue,
        object: object,
        divider: false,
      ),
    );
  }
}
