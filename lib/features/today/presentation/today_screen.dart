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
import '../../personalization/personalization_screen.dart';
import '../../play/presentation/play_format.dart';
import '../../question/data/answer_outbox.dart';
import '../../question/domain/activity_item.dart';
import '../../question/domain/pending_answer.dart';
import '../../question/presentation/answer_intent.dart';
import '../../question/presentation/answer_text.dart';
import '../../session/domain/session_snapshot.dart';
import '../../session/presentation/session_controller.dart';
import '../../together/data/presence.dart';
import '../../together/presentation/couple_faces.dart';
import '../data/together_repository.dart';
import '../domain/daily_round.dart';
import '../domain/today_card_state.dart';
import '../domain/today_payload.dart';
import 'today_controller.dart';
import 'widgets/daily_skip.dart';
import 'widgets/today_flow.dart';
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
  final _togetherKey = GlobalKey(debugLabel: 'today-together');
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
    if (steps == null ||
        before == null ||
        !sameDay ||
        steps.length != before.length) {
      return;
    }
    final advanced = [
      for (var i = 0; i < steps.length; i++)
        if (steps[i].index > before[i].index) i,
    ];
    if (advanced.isNotEmpty && _visible) unawaited(AtchaHaptics.light());
  }

  /// The day as last seen: counted (one thing done together) and full (all
  /// three), so the moment it changes in front of you is felt once.
  (DateTime?, bool, bool)? _seenDay;

  /// One thing done together marks the day (a firm tick); all three make it
  /// a full day (the celebration, once a day).
  void _noteDay(DateTime? day, {required bool counted, required bool full}) {
    final before = _seenDay;
    _seenDay = (day, counted, full);
    if (before == null || before.$1 != day || !_visible) return;
    if (full && !before.$3) {
      final key = day?.toIso8601String().substring(0, 10) ?? 'today';
      unawaited(celebrateStreak(context, ref, key: 'today-full:$key'));
    } else if (counted && !before.$2) {
      unawaited(AtchaHaptics.medium());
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
  Future<void> _openRound(DailyRound round, {String? then}) async {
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
          : Routes.session(round.activityId, then: then),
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
        : (view.payload.day, view.payload.item != null, true);
    final content = _content(context, today, card, pending, session);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _syncPolling(card?.stage);
      _noteSteps(stepsNow, stepsFor);
      _noteDay(view?.payload.day, counted: content.counted, full: content.full);
    });

    final offline = !online || (view?.offline ?? false);
    final inset = MediaQuery.paddingOf(context);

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
  ({List<Widget> children, bool standing, bool counted, bool full}) _content(
    BuildContext context,
    AsyncValue<TodayView> today,
    TodayCardState? card,
    PendingAnswer? pending,
    SessionSnapshot? session,
  ) {
    final l10n = context.l10n;
    final view = today.value;
    const top = TodayTopRow();
    ({List<Widget> children, bool standing, bool counted, bool full}) page(
      List<Widget> c,
    ) => (children: c, standing: false, counted: false, full: false);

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

    // 1.2: the day is one path (docs/release-1.2/ATCHA_1.2_BUGUN.md): a short
    // warm-up leads into the day's question, the two of you open it together
    // and talk; the game is an optional "bir tur daha" after it.
    final quiz = payload.rounds?.quiz;
    final qEntry = item != null && card != null
        ? _questionEntry(context, payload, item, card, partnerName, presence)
        : null;
    final wEntry = quiz == null
        ? null
        : _roundEntry(
            context,
            payload,
            TodaySlot.quiz,
            quiz,
            partnerName,
            presence,
          );

    final revealed =
        card?.stage == TodayStage.revealed || card?.stage == TodayStage.reacted;
    final ready = card?.stage == TodayStage.bothAnswered;
    final myQuestionDone = card?.myAnswered ?? false;
    final partnerQuestionDone = card?.partnerAnswered ?? false;
    final warmUsable = wEntry != null && !wEntry.locked;
    final warmMineDone =
        quiz == null || (quiz.total > 0 && quiz.myAnswered >= quiz.total);
    final questionLocked = qEntry?.locked ?? false;
    final together = payload.together;
    final dayOf = payload.day ?? ref.read(clockProvider)();
    final todayIdx = dayOf.weekday - 1;
    final week = payload.week;
    // 1.2 Neşter III: any one thing the two of you did today marks the day
    // (the rhythm goes on); all three make it a full day. Nothing on the page
    // says the rest is owed.
    final warmBoth = wEntry != null && wEntry.done;
    final counted =
        (week != null && todayIdx < week.days.length && week.days[todayIdx]) ||
        revealed ||
        warmBoth ||
        (together?.done ?? false);
    final full =
        (week?.fullOn(todayIdx) ?? false) ||
        (revealed &&
            (quiz == null || wEntry!.locked || warmBoth) &&
            (together == null || together.done));
    final closing = full;

    final waiting = myQuestionDone && !partnerQuestionDone && !revealed;

    // Where each step stands, on the thread that fills as the day goes.
    final pathSteps = [
      if (wEntry != null) _roundStep(quiz),
      if (qEntry != null) _questionStep(card!),
    ];
    final pathRail = todayRailStates(
      pathSteps,
      locked: {if (wEntry != null && wEntry.locked) 0},
    );
    var railAt = 0;
    final flow = <TodayFlowStep>[
      if (wEntry != null)
        TodayFlowStep(
          kind: TodayFlowKind.warmup,
          short: l10n.todayFlowShortWarmup,
          title: l10n.todayFlowWarmup(wEntry.title),
          status: TodayRow.metaOf(context, wEntry),
          line: '${wEntry.title} · ${TodayRow.metaOf(context, wEntry)}',
          state: pathRail[railAt++],
          locked: wEntry.locked,
          onOpen: wEntry.locked || !warmMineDone
              ? () => unawaited(
                  wEntry.locked
                      ? _openAtchaPlus('quiz', () => _openRound(quiz!))
                      : _openRound(
                          quiz!,
                          then: myQuestionDone ? null : item?.id,
                        ),
                )
              : wEntry.onOpen,
        ),
      if (qEntry != null)
        TodayFlowStep(
          kind: TodayFlowKind.question,
          short: l10n.todayFlowShortQuestion,
          title: l10n.todayFlowQuestion,
          // The opening is part of the question: sealed, ready, or opened.
          status: questionLocked
              ? l10n.todayLockedStatus
              : ready
              ? l10n.todayFlowRevealReady
              : (myQuestionDone && !partnerQuestionDone)
              ? l10n.todayFlowQuestionSealed(partnerName)
              : qEntry.status,
          // Both answered but not opened: the opening is still this step's.
          state: ready ? RailState.current : pathRail[railAt++],
          locked: questionLocked,
          onOpen: qEntry.onOpen,
        ),
      if (together != null)
        TodayFlowStep(
          kind: TodayFlowKind.together,
          short: l10n.todayFlowShortTogether,
          title: l10n.todayFlowTogether(together.title.resolve(lang)),
          status: together.done
              ? l10n.togetherDoneShort
              : '${l10n.togetherMinutes(together.minutes)} · ${_settingOf(context, together.setting)}',
          // One step is highlighted at a time: tonight's only once the rest of
          // your part is done (the panel could not tell which step was next).
          state: together.done
              ? RailState.both
              : ((revealed || waiting || qEntry == null) &&
                    (!warmUsable || warmMineDone))
              ? RailState.current
              : RailState.upcoming,
          onOpen: _showTogether,
        ),
    ];

    // The one action: always the next open step of the path.
    String? cta;
    VoidCallback? onCta;
    var ctaLocked = false;
    if (ready && qEntry != null) {
      cta = l10n.todayReveal;
      onCta = qEntry.onOpen;
    } else if (warmUsable && !warmMineDone && !myQuestionDone) {
      cta = quiz.myAnswered > 0 ? l10n.commonContinue : l10n.todayFlowStart;
      onCta = () => unawaited(_openRound(quiz, then: item?.id));
    } else if (qEntry != null && !myQuestionDone) {
      cta = questionLocked
          ? l10n.todayLockedStatus
          : (wEntry == null ? l10n.todayAnswer : l10n.todayFlowToQuestion);
      ctaLocked = questionLocked;
      onCta = qEntry.onOpen;
    }
    // Your question is sealed and the warm-up is not finished: the envelope
    // stays the card's main thing; the warm-up is offered, never owed.
    final warmOffer = cta == null && warmUsable && !warmMineDone
        ? AtLink(
            l10n.todayFlowWarmupOptional,
            key: const ValueKey('today-flow-warmup-offer'),
            onPressed: () => unawaited(_openRound(quiz)),
          )
        : null;

    // The skip link, while nobody has touched the question; a line when your
    // partner is on the path right now.
    final questionFresh =
        item != null &&
        card != null &&
        !myQuestionDone &&
        !partnerQuestionDone &&
        !questionLocked &&
        (quiz == null || quiz.myAnswered == 0);
    final partnerHere =
        (qEntry?.partnerHere ?? false) || (wEntry?.partnerHere ?? false);
    // While you wait: the warm-up if it is left, else tonight's idea.
    Widget? footer = waiting
        ? (warmOffer ??
              (together != null && !together.done
                  ? AtLink(
                      l10n.todayFlowSeeTonight,
                      key: const ValueKey('today-flow-see-tonight'),
                      onPressed: _showTogether,
                    )
                  : null))
        : null;
    if (cta != null && questionFresh) {
      footer = DailySkipLink(itemId: item.id, onSkipped: _today.refresh);
    } else if (cta != null && partnerHere) {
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

    // Which headline the day wears.
    String headline = greeting;
    String? sub;
    var subWidth = 300.0;
    if (closing) {
      headline = l10n.todayFullTitle;
      sub = l10n.todayFullBody;
    } else if (ready) {
      headline = l10n.todayHeadReady;
      sub = l10n.todayHeadReadyBody;
    } else if (waiting) {
      headline = l10n.todayHeadWaiting;
      sub = l10n.todayHeadWaitingBody(partnerName);
      subWidth = 290;
    } else if (partnerQuestionDone && !myQuestionDone && !questionLocked) {
      headline = l10n.todayHeadPartner(partnerName);
      sub = l10n.todayHeadPartnerBody;
    }
    if (sub == null && counted) {
      sub = l10n.todayCountedBody;
    }
    final here = session?.isConnected == true && (presence?.inApp ?? false);
    if (sub == null && here && !closing) {
      sub = l10n.presenceHere(partnerName);
    }
    final short = MediaQuery.sizeOf(context).height < 760;
    if (sub == null && !(short && payload.week != null)) {
      // Tonight's idea is named on the first screen (the panel did not find
      // the card below the fold).
      sub = together != null && !together.done
          ? l10n.todayThemeTonight(
              _theme(context, dayOf),
              together.title.resolve(lang),
            )
          : l10n.todayThemeLine(_theme(context, dayOf));
    }

    // After the path: what is left of the day, then what you finished.
    final rest = [if (revealed && wEntry != null && !wEntry.done) wEntry];
    final finished = [if (revealed && wEntry != null && wEntry.done) wEntry];
    final railOf = <TodaySlot, RailState>{
      if (wEntry != null) TodaySlot.quiz: _railOf(_roundStep(quiz), wEntry),
    };
    List<RailState> statesOf(List<TodayEntry> list) => [
      for (final e in list) railOf[e.slot]!,
    ];
    final deep = _deepTime(context, session, closing);
    // At large text the pair steps off the shelf: the rows take the width.
    // The pair also stays home on a short screen, where it would reach the
    // paper above it.
    final room =
        MediaQuery.textScalerOf(context).scale(1) < 1.5 &&
        MediaQuery.sizeOf(context).height >= 760;
    // The pair stands on the shelf once the day is done, unless the opened
    // answers fill the page (they would stand on the paper).
    final standing = closing && room && !revealed;
    final stand = standing ? 104.0 : 0.0;
    final empty = item == null && wEntry == null && together == null;

    // The reveal on Today itself: both answers, the question's own line.
    Widget? revealPaper;
    if (revealed && item != null && session != null) {
      final myName = session.me.firstName.isEmpty
          ? l10n.you
          : session.me.firstName;
      String? said(AnswerRecord? r, String by, String other) => r == null
          ? null
          : answerText(
              context,
              item,
              r.value,
              answererName: by,
              otherName: other,
            ).trim();
      final mineRec = payload.answerOf(session.userId);
      final theirsRec = payload.answers
          .where((a) => a.userId != session.userId)
          .firstOrNull;
      final unread = payload.discussion?.unreadCount ?? 0;
      final talk = (item.followUp ?? payload.followUp)?.resolve(lang);
      revealPaper = TodayRevealPaper(
        eyebrow: l10n.todayRevealEyebrow,
        prompt: item.prompt.resolve(lang),
        myName: myName,
        partnerName: partnerName,
        mine: said(mineRec, myName, partnerName),
        theirs: said(theirsRec, partnerName, myName),
        talk: talk == null || talk.trim().isEmpty ? null : talk,
        openLabel: unread > 0
            ? '${l10n.todayOpenConversation} · ${l10n.todayUnreadMessages(unread)}'
            : l10n.todayOpenConversation,
        onOpen: () => unawaited(_openTalk(item)),
        onStarter: (text) => unawaited(_startWith(item, text)),
      );
    }

    final children = <Widget>[
      top,
      const SizedBox(height: 18),
      TodayHead(
        date: date,
        headline: headline,
        sub: sub,
        subMaxWidth: subWidth,
      ),
      if (week != null && week.days.length == 7) ...[
        const SizedBox(height: 18),
        _weekStrip(context, week, dayOf, counted: counted, full: full),
      ],
      if (empty)
        TodayNotice(title: l10n.todayEmptyTitle, message: l10n.todayEmptyBody),
      if (revealPaper != null) ...[
        const SizedBox(height: 22),
        revealPaper,
      ] else if (qEntry != null) ...[
        SizedBox(
          height: short
              ? 22
              : TodayPeek.reserve(pickLove(LoveSpot.today, loveClock())),
        ),
        TodayFlowCard(
          peek: !short,
          eyebrow: l10n.todayFlowEyebrow,
          meta: l10n.todayFlowMeta(flow.length),
          prompt: item!.prompt.resolve(lang),
          steps: flow,
          cta: cta,
          onCta: onCta,
          ctaLocked: ctaLocked,
          sealedTitle: waiting ? l10n.todaySealedTitle : null,
          // The header already says who opens it next; the envelope says how.
          sealedBody: waiting ? l10n.todaySealedBody : null,
          footer: footer,
          topicId: item.packId,
        ),
      ],
      if (together != null) ...[
        const SizedBox(height: 26),
        KeyedSubtree(
          key: _togetherKey,
          child: _togetherCard(context, together),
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
      if (counted) ...[
        const SizedBox(height: 22),
        Padding(
          padding: EdgeInsetsDirectional.only(end: stand),
          child: TodayTomorrowLine(
            text: l10n.todayTomorrow(
              _theme(context, dayOf.add(const Duration(days: 1))),
            ),
          ),
        ),
        if (room && closing)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Center(
              child: LoveFigure(
                pickLove(LoveSpot.dayDone, loveClock()),
                height: 170,
                settle: false,
              ),
            ),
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
      PushPromptOnFirstReveal(revealed: revealed),
    ];
    return (
      children: children,
      standing: standing,
      counted: counted,
      full: full,
    );
  }

  /// A row's place on the thread: both done, your part done, or open.
  static RailState _railOf(TodayStep step, TodayEntry e) => switch (step) {
    TodayStep.both => RailState.both,
    TodayStep.mine => RailState.mine,
    _ => e.locked ? RailState.upcoming : RailState.current,
  };

  /// What the weekday is about (the daily arc, docs/release-1.2 §6).
  static String _theme(BuildContext context, DateTime day) {
    final l10n = context.l10n;
    return switch (day.weekday) {
      DateTime.monday => l10n.todayThemeMon,
      DateTime.tuesday => l10n.todayThemeTue,
      DateTime.wednesday => l10n.todayThemeWed,
      DateTime.thursday => l10n.todayThemeThu,
      DateTime.friday => l10n.todayThemeFri,
      DateTime.saturday => l10n.todayThemeSat,
      _ => l10n.todayThemeSun,
    };
  }

  /// Where tonight's idea happens, in a few words.
  static String _settingOf(BuildContext context, String setting) {
    final l10n = context.l10n;
    return switch (setting) {
      'evde' => l10n.togetherAtHome,
      'disarida' => l10n.togetherOutside,
      'uzaktan' => l10n.togetherRemote,
      _ => l10n.togetherAnywhere,
    };
  }

  /// The path's third step: brings tonight's card into view.
  void _showTogether() {
    final target = _togetherKey.currentContext;
    if (target == null) return;
    unawaited(
      Scrollable.ensureVisible(
        target,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
        alignment: .1,
      ),
    );
  }

  /// Tonight's thing to do together, with its actions.
  Widget _togetherCard(BuildContext context, TodayTogether t) {
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final title = t.title.resolve(lang);
    // A long-distance couple reads that it works on a call.
    final far =
        (ref.read(sessionProvider).value?.couple?.longDistance ?? false) ||
        (ref.watch(livesApartProvider).value ?? false);
    final where = far && t.remote
        ? l10n.togetherOnCall
        : _settingOf(context, t.setting);
    return TodayTogetherCard(
      eyebrow:
          '${l10n.togetherEyebrow} · ${l10n.togetherMinutes(t.minutes)} · $where',
      title: title,
      body: t.body.resolve(lang),
      setting: t.setting,
      done: t.done,
      doneLabel: l10n.togetherDone,
      onDone: () => unawaited(_markTogether(done: true)),
      doneLine: l10n.togetherDidLine,
      onSwap: t.swapsLeft > 0 ? () => unawaited(_swapTogether()) : null,
      swapLabel: l10n.togetherSwap,
      onPhoto: t.photo
          ? () => unawaited(context.push(Routes.newMemoryTitled(title)))
          : null,
      photoLabel: l10n.togetherPhoto,
      onUndo: t.doneByMe ? () => unawaited(_markTogether(done: false)) : null,
      undoLabel: l10n.togetherUndo,
    );
  }

  Future<void> _markTogether({required bool done}) async {
    try {
      await ref.read(togetherRepositoryProvider).mark(done: done);
      if (done) unawaited(AtchaHaptics.medium());
    } on Object catch (e) {
      if (mounted) _say(mapError(e).message(context.l10n));
    }
    if (mounted) await _today.refresh();
  }

  void _say(String message) =>
      ScaffoldMessenger.maybeOf(context)
          ?.showSnackBar(SnackBar(content: Text(message)));

  Future<void> _swapTogether() async {
    try {
      await ref.read(togetherRepositoryProvider).swap();
    } on Object catch (e) {
      if (mounted) _say(mapError(e).message(context.l10n));
    }
    if (mounted) await _today.refresh();
  }

  Widget _weekStrip(
    BuildContext context,
    TodayWeek server,
    DateTime today, {
    required bool counted,
    required bool full,
  }) {
    final l10n = context.l10n;
    // Today as this screen knows it (the server's week lags a refresh behind
    // a step just finished in front of you).
    final at = today.weekday - 1;
    final week = TodayWeek(
      start: server.start,
      days: [
        for (var i = 0; i < server.days.length; i++)
          server.days[i] || (i == at && counted),
      ],
      full: [for (var i = 0; i < 7; i++) server.fullOn(i) || (i == at && full)],
    );
    final locale = Localizations.localeOf(context).toLanguageTag();
    final start =
        week.start ?? today.subtract(Duration(days: today.weekday - 1));
    final names = [
      for (var i = 0; i < 7; i++)
        if (week.days[i])
          DateFormat.EEEE(locale).format(start.add(Duration(days: i))),
    ];
    final payload = ref.read(todayControllerProvider).value?.payload;
    final rhythm = payload?.rhythm;
    final month = payload?.monthDays;
    // The run while it is a run; otherwise this month's days, a number that
    // only grows (two quiet days never read as a loss).
    // Today joins the run the moment it counts (the server's number follows
    // on the next refresh).
    final run = rhythm == null
        ? null
        : rhythm +
              (counted && !(at < server.days.length && server.days[at])
                  ? 1
                  : 0);
    final line = run != null && run >= 2
        ? l10n.todayRhythm(run)
        : (month != null && month >= 2 ? l10n.todayMonthDays(month) : null);
    return TodayWeekStrip(
      days: week.days,
      full: week.full,
      rhythm: line,
      todayIndex: today.weekday - 1,
      labels: l10n.todayWeekDays.split(','),
      semanticLabel: names.isEmpty
          ? l10n.todayWeekSemanticsNone
          : l10n.todayWeekSemantics(names.join(', ')),
    );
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
      if (rounds?.quiz != null) _roundStep(rounds?.quiz),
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
