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
import '../../question/presentation/answer_text.dart';
import '../../quiz/quiz_entry.dart';
import '../../session/domain/session_snapshot.dart';
import '../../session/presentation/session_controller.dart';
import '../../together/data/presence.dart';
import '../../together/presentation/couple_faces.dart';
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

  /// One thing done together marks the day (a firm tick); the warm-up and
  /// the opened question make it a full day: the party, once a day, the
  /// first time Today shows it done.
  void _noteDay(DateTime? day, {required bool counted, required bool full}) {
    final before = _seenDay;
    _seenDay = (day, counted, full);
    if (!_visible) return;
    if (full && (before == null || before.$1 != day || !before.$3)) {
      final key = day?.toIso8601String().substring(0, 10) ?? 'today';
      unawaited(
        celebrateStreak(
          context,
          ref,
          key: 'today-full:$key',
          line: context.l10n.celebrateDayDone,
        ),
      );
    } else if (before != null && before.$1 == day && counted && !before.$2) {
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
                  child: LayoutBuilder(
                    builder: (context, box) {
                      // The body runs under the nav shelf: the bottom inset
                      // already is its height.
                      final padding = EdgeInsets.fromLTRB(
                        AtchaSpace.gutter,
                        4,
                        AtchaSpace.gutter,
                        inset.bottom + 26,
                      );
                      final centred = content.centred;
                      return AtchaRefresh(
                        onRefresh: _refreshAll,
                        child: SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: padding,
                          child: Center(
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth: AtchaSpace.readable,
                                minHeight: centred == null
                                    ? 0
                                    : (box.maxHeight - padding.vertical).clamp(
                                        0,
                                        double.infinity,
                                      ),
                              ),
                              child: centred == null
                                  ? Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: content.children,
                                    )
                                  // The children at the top, the block in the
                                  // middle of the room left under them.
                                  : Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.stretch,
                                          children: content.children,
                                        ),
                                        centred,
                                        // As much as the block keeps over
                                        // the card, so it reads centred.
                                        const SizedBox(height: 28),
                                      ],
                                    ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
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
  _TodayPage _content(
    BuildContext context,
    AsyncValue<TodayView> today,
    TodayCardState? card,
    PendingAnswer? pending,
    SessionSnapshot? session,
  ) {
    final l10n = context.l10n;
    final view = today.value;
    final short = todayShort(context);
    final top = TodayTopRow(date: _dateLine(context, view?.payload.day));
    // Under the top row, and between the headline and the week.
    // A short phone wins the card's air from the header, never from the
    // question.
    final gap = SizedBox(height: short ? 6 : 14);
    final weekGap = SizedBox(height: short ? 10 : 18);
    _TodayPage page(List<Widget> c, {Widget? centred}) =>
        (children: c, counted: false, full: false, centred: centred);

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
        gap,
        TodayHead(headline: _greeting(context, session), compact: short),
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
    final greeting = _greeting(context, session);
    final lang = Localizations.localeOf(context).languageCode;
    final topicLine = payload.topic == null
        ? null
        : _topicLine(context, payload.topic!);

    // Before the partner joins: the user's own first answer, and under it
    // the invitation; no rounds, and no couple's scene over the card.
    if (item != null && card?.stage == TodayStage.partnerNotLinked) {
      final entry = _questionEntry(
        context,
        payload,
        item,
        card!,
        partnerName,
        presence,
      );
      // The invitation is the one main action: the card's own answer is a
      // quiet link, and the two sit in the middle of the room under the
      // greeting.
      return page(
        [
          top,
          gap,
          TodayHead(headline: greeting, sub: topicLine, compact: short),
        ],
        centred: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Room for the tape and the sticker that lean out of its top.
            SizedBox(height: short ? 28 : 36),
            TodayHero(
              entry: entry,
              kind: card.myAnswered
                  ? TodayHeroKind.waiting
                  : TodayHeroKind.invite,
              sealedTitle: l10n.todaySealedTitle,
              quietCta: true,
            ),
            TodayInvite(answered: card.myAnswered),
          ],
        ),
      );
    }

    // The day is one path on the day's topic: a warm-up game, then the day's
    // question, opened together and talked about. The journey step sits at
    // the foot of the card as something to talk about; the day is done
    // without it.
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
    final warmMineDone =
        quiz == null || (quiz.total > 0 && quiz.myAnswered >= quiz.total);
    final warmBoth = wEntry != null && wEntry.done;
    final journey = payload.journey;
    final dayOf = payload.day ?? ref.read(clockProvider)();
    final todayIdx = dayOf.weekday - 1;
    final week = payload.week;
    // Any one thing done together marks the day (the rhythm goes on); the
    // warm-up and the opened question together make it a full day.
    final counted =
        (week != null && todayIdx < week.days.length && week.days[todayIdx]) ||
        revealed ||
        warmBoth;
    final full =
        (week?.fullOn(todayIdx) ?? false) ||
        (revealed && (quiz == null || warmBoth));

    // Where each step stands, on the thread that fills as the day goes.
    final rail = todayRailStates([
      if (wEntry != null) _roundStep(quiz),
      if (qEntry != null) _questionStep(card!),
    ]);
    var railAt = 0;
    final flow = <TodayFlowStep>[
      if (wEntry != null)
        TodayFlowStep(
          kind: TodayFlowKind.warmup,
          label: l10n.todayFlowWarmup(_gameName(context, quiz!)),
          state: rail[railAt++],
          onOpen: !warmMineDone
              ? () => unawaited(
                  _openRound(quiz, then: myQuestionDone ? null : item?.id),
                )
              : wEntry.onOpen,
        ),
      if (qEntry != null)
        TodayFlowStep(
          kind: TodayFlowKind.question,
          label: l10n.todayFlowShortQuestion,
          // Both answered but not opened: the opening is still this step's.
          state: ready ? RailState.current : rail[railAt++],
          onOpen: qEntry.onOpen,
        ),
    ];

    // The one action: always the next open step of the path.
    String? cta;
    VoidCallback? onCta;
    // While the action is the warm-up, the question under the path says it
    // comes after it.
    String? questionNote;
    var questionAhead = false;
    if (ready && qEntry != null) {
      cta = l10n.todayReveal;
      onCta = qEntry.onOpen;
    } else if (wEntry != null && !warmMineDone && !myQuestionDone) {
      cta = quiz.myAnswered > 0 ? l10n.commonContinue : l10n.todayFlowStart;
      onCta = () => unawaited(_openRound(quiz, then: item?.id));
      questionNote = l10n.todayFlowQuestionNext;
      questionAhead = true;
    } else if (qEntry != null && !myQuestionDone) {
      cta = wEntry == null ? l10n.todayAnswer : l10n.todayFlowToQuestion;
      onCta = qEntry.onOpen;
    } else if (wEntry != null && !warmMineDone) {
      // Your question is in: the warm-up is still yours to finish.
      cta = l10n.todayFlowWarmupFinish;
      onCta = () => unawaited(_openRound(quiz));
      questionNote = l10n.todayFlowQuestionAnswered;
    }

    // One line on where the two of you are, only when there is news.
    String? status;
    if (ready) status = l10n.todayFlowBothIn;
    if (!revealed && !ready && partnerQuestionDone && !myQuestionDone) {
      status = l10n.todayPartnerWaitingOnYou(partnerName);
    }

    // The skip link, while nobody has touched the question; a line when your
    // partner is on the path right now.
    final questionFresh =
        item != null &&
        card != null &&
        !myQuestionDone &&
        !partnerQuestionDone &&
        (quiz == null || quiz.myAnswered == 0);
    final partnerHere =
        (qEntry?.partnerHere ?? false) || (wEntry?.partnerHere ?? false);
    Widget? footer;
    if (cta != null && questionFresh) {
      footer = DailySkipLink(itemId: item.id, onSkipped: _today.refresh);
    } else if (partnerHere && !full) {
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

    // The headline: the greeting; the line under it, what the day is about
    // (or, once the day is done, that it is).
    final Widget? sub;
    if (full) {
      sub = TodaySubLine(l10n.todayFullBody);
    } else if (topicLine != null) {
      sub = topicLine;
    } else if (!(short && week != null)) {
      sub = TodaySubLine(l10n.todayThemeLine(_theme(context, dayOf)));
    } else {
      sub = null;
    }

    final deep = _deepTime(context, session, full);
    // The day's end: at the card's foot, so it is seen above the tab bar; on
    // a short phone (no room in the card) under it, as before.
    final tomorrow = !full
        ? null
        : payload.topic != null
        ? l10n.todayTomorrowTopic
        : l10n.todayTomorrow(
            _theme(context, dayOf.add(const Duration(days: 1))),
          );
    final tomorrowInCard = tomorrow != null && qEntry != null && !short;
    final empty = item == null && wEntry == null && journey == null;

    // Both answers inside the card, once the question is opened.
    TodayFlowReveal? reveal;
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
      reveal = TodayFlowReveal(
        myName: myName,
        partnerName: partnerName,
        mine: said(mineRec, myName, partnerName),
        theirs: said(theirsRec, partnerName, myName),
        talk: talk == null || talk.trim().isEmpty ? null : talk,
        openLabel: unread > 0
            ? l10n.todayUnreadMessages(unread)
            : l10n.todayOpenConversation,
        onOpen: () => unawaited(_openTalk(item)),
        onStarter: (text) => unawaited(_startWith(item, text)),
      );
    }

    final children = <Widget>[
      top,
      gap,
      TodayHead(headline: greeting, sub: sub, compact: short),
      if (week != null && week.days.length == 7) ...[
        weekGap,
        _weekStrip(context, week, dayOf, counted: counted, full: full),
      ],
      if (empty)
        TodayNotice(title: l10n.todayEmptyTitle, message: l10n.todayEmptyBody),
      if (qEntry != null) ...[
        // While you wait or read the answers, the scene steps aside so the
        // card's words stay above the fold.
        // (Room for the tape and the sticker that lean out of its top.)
        SizedBox(
          height: short || revealed
              ? (short ? 24 : 36)
              : TodayPeek.reserve(pickLove(LoveSpot.today, loveClock())),
        ),
        TodayFlowCard(
          peek: !short && !revealed,
          eyebrow: l10n.todayQuestionLabel,
          questionNote: questionNote,
          questionAhead: questionAhead,
          prompt: item!.prompt.resolve(lang),
          steps: flow,
          status: status,
          cta: cta,
          onCta: onCta,
          footer: footer,
          reveal: reveal,
          settled: full,
          journey: journey == null ? null : _journeyOf(context, journey),
          tomorrow: tomorrowInCard ? tomorrow : null,
          topicId: item.packId,
        ),
      ],
      // The month's review, once its window opens (draws nothing before).
      const Padding(
        padding: EdgeInsets.only(top: 6),
        child: MonthlyReviewTodayLine(),
      ),
      // Haftanın Quizi on the weekend, while it waits (draws nothing else).
      const QuizTodayLine(),
      if (deep != null) ...[const SizedBox(height: 22), deep],
      if (tomorrow != null && !tomorrowInCard) ...[
        const SizedBox(height: 22),
        TodayTomorrowLine(text: tomorrow),
      ],
      PushPromptOnFirstReveal(revealed: revealed),
    ];
    return (children: children, counted: counted, full: full, centred: null);
  }

  /// The warm-up's game, by its own name ("Merdiven", "Hızlı Tur").
  static String _gameName(BuildContext context, DailyRound round) =>
      localized(context, round.title);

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

  /// What the day is about, on one line beside the topic's object.
  static TodayTopicLine _topicLine(BuildContext context, TodayTopic topic) {
    final line = topic.describe(Localizations.localeOf(context).languageCode);
    final (object, hue) = topicSticker(topic.id);
    return TodayTopicLine(
      line: line,
      object: object,
      hue: hue,
      semanticLabel: context.l10n.todayTopicLine(line),
    );
  }

  /// The journey step as the card's foot: its name and the way into its
  /// guide session (spoken together, a short line written afterwards).
  TodayFlowJourney _journeyOf(BuildContext context, TodayJourney j) {
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final parent = j.parentTitle?.resolve(lang).trim();
    return TodayFlowJourney(
      eyebrow: parent == null || parent.isEmpty
          ? l10n.todayJourneyEyebrow
          : '${l10n.todayJourneyEyebrow} · $parent',
      title: j.title.resolve(lang),
      action: j.opened ? l10n.todayJourneyDone : l10n.todayJourneyDo,
      done: j.opened,
      onOpen: () => unawaited(_openJourney(j)),
    );
  }

  Future<void> _openJourney(TodayJourney j) async {
    await context.push(Routes.guideSession(j.activityId));
    if (mounted) unawaited(_today.refresh());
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
    final rhythm = ref.read(todayControllerProvider).value?.payload.rhythm;
    // The run, while it is one: said without its length (no day counts in
    // the app's words). Today joins the run the moment it counts (the
    // server's number follows on the next refresh).
    final run = rhythm == null
        ? null
        : rhythm +
              (counted && !(at < server.days.length && server.days[at])
                  ? 1
                  : 0);
    return TodayWeekStrip(
      days: week.days,
      full: week.full,
      rhythm: run != null && run >= 2 ? l10n.todayRhythmOn : null,
      todayIndex: today.weekday - 1,
      labels: l10n.todayWeekDays.split(','),
      semanticLabel: names.isEmpty
          ? l10n.todayWeekSemanticsNone
          : l10n.todayWeekSemantics(names.join(', ')),
    );
  }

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
      cta: ready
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
      unread: payload.discussion?.unreadCount ?? 0,
      onOpen: () => revealed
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
      cta: switch (state) {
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
      unread: round.unreadCount,
      gameTypeId: round.gameTypeId,
      onOpen: () => unawaited(_openRound(round)),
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

/// What Today's page is made of: its children, whether the day counts and is
/// full, and a block centred in the room left under them (state 0).
typedef _TodayPage = ({
  List<Widget> children,
  bool counted,
  bool full,
  Widget? centred,
});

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
