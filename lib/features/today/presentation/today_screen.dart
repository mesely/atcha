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
import '../../notifications/presentation/push_prompt.dart';
import '../../question/data/answer_outbox.dart';
import '../../question/domain/activity_item.dart';
import '../../question/domain/pending_answer.dart';
import '../../question/presentation/answer_intent.dart';
import '../../session/domain/session_snapshot.dart';
import '../../session/presentation/session_controller.dart';
import '../domain/daily_round.dart';
import '../domain/today_card_state.dart';
import '../domain/today_payload.dart';
import 'today_controller.dart';
import 'widgets/daily_question_invitation.dart';
import 'widgets/daily_round_card.dart';
import 'widgets/daily_skip.dart';
import 'widgets/today_hero.dart';
import 'widgets/today_progress.dart';
import 'widgets/waiting_room.dart';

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

    final allDone =
        card != null &&
        view != null &&
        todayAllDone(_steps(view.payload, card));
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
                                // Both of you done with all three: the
                                // line under the greeting points to Keşfet
                                // (the footprint the day's line had).
                                // Otherwise that height joins the gap below.
                                if (allDone) ...[
                                  const TodayGap(min: 8, max: 14),
                                  const _ExploreCta(),
                                ],
                                TodayGap(min: 16, max: allDone ? 36 : 76),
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
        if (session != null)
          ..._rounds(context, view, session, art: _art(view.payload)),
      ];
    }

    final partnerName = session.partner?.firstName.isNotEmpty == true
        ? session.partner!.firstName
        : (view.payload.partner?.firstName.isNotEmpty == true
              ? view.payload.partner!.firstName
              : l10n.partnerFallbackName);
    final revealed =
        card.stage == TodayStage.revealed || card.stage == TodayStage.reacted;
    final label = switch (card.stage) {
      TodayStage.bothAnswered => l10n.todayReveal,
      TodayStage.revealed || TodayStage.reacted => l10n.todayRoundDone,
      _ when card.myAnswered => l10n.todayRoundWaiting(partnerName),
      _ when card.partnerAnswered => l10n.todayPartnerAnsweredCopy(partnerName),
      _ => l10n.todayAnswer,
    };
    final questionLocked =
        view.payload.locked('question') &&
        !card.myAnswered &&
        !card.partnerAnswered;
    final art = _art(view.payload);
    final hero = DailyQuestionInvitation(
      ordinal: (view.payload.access?.order.indexOf('question') ?? 0) + 1,
      prompt: item.prompt.resolve(Localizations.localeOf(context).languageCode),
      art: art[0],
      status: label,
      unreadCount: view.payload.discussion?.unreadCount ?? 0,
      waiting: card.stage == TodayStage.youAnswered,
      complete: revealed,
      locked: questionLocked,
      onPressed: () => questionLocked
          ? unawaited(_openAtchaPlus('question', () => _openItem(item)))
          : revealed
          ? unawaited(_openTalk(item))
          : unawaited(
              _openItem(
                item,
                intent: card.stage == TodayStage.bothAnswered
                    ? AnswerIntentKind.reveal
                    : null,
              ),
            ),
    );

    // Nobody has answered yet: the question can still be swapped.
    final skip =
        !questionLocked &&
            !card.myAnswered &&
            !card.partnerAnswered &&
            !revealed
        ? DailySkipLink(itemId: item.id, onSkipped: _today.refresh)
        : null;

    final steps = _steps(view.payload, card);
    final complete =
        view.payload.rounds?.quiz != null && view.payload.rounds?.game != null;
    // Before the partner joins: the user's own first answer, then a waiting
    // room with three things to do; no x/3 progress and no locked rounds.
    if (card.stage == TodayStage.partnerNotLinked) {
      final invited = view.payload.partner?.firstName;
      return [
        hero,
        ?skip,
        const SizedBox(height: 14),
        WaitingRoomCard(answered: card.myAnswered, partnerName: invited),
      ];
    }
    return [
      // "Bu soruyu geç" shares the progress line instead of taking a row of
      // its own, so the three cards fit on one screen.
      if (MediaQuery.textScalerOf(context).scale(1) >= 1.5) ...[
        TodayProgressLabel(
          steps: steps,
          partnerName: partnerName,
          complete: complete,
        ),
        if (skip != null) Align(alignment: Alignment.centerRight, child: skip),
      ] else
        Row(
          children: [
            Expanded(
              child: TodayProgressLabel(
                steps: steps,
                partnerName: partnerName,
                complete: complete,
              ),
            ),
            // Bounded, so a refusal notice under the link wraps.
            if (skip != null)
              Flexible(
                child: Align(alignment: Alignment.centerRight, child: skip),
              ),
          ],
        ),
      TodayGap(min: skip == null ? AtchaSpace.md : AtchaSpace.xs, max: 20),
      ..._rounds(
        context,
        view,
        session,
        steps: steps,
        question: hero,
        art: art,
      ),
      if (view.payload.access?.state == 'preview') ...[
        const TodayGap(min: 8, max: 14),
        Center(
          child: TextButton(
            onPressed: () => context.push(Routes.premium(source: 'preview')),
            child: Text(switch (view.payload.access?.previewExpiresAt) {
              final end? when end.isAfter(DateTime.now()) =>
                '${l10n.previewTitle} · ${context.l10n.todayHLeft(end.difference(DateTime.now()).inHours)}',
              _ => l10n.previewTitle,
            }, style: context.type.footnote),
          ),
        ),
      ],
      PushPromptOnFirstReveal(revealed: revealed),
    ];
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
    final question = !card.myAnswered
        ? TodayStep.open
        : card.partnerAnswered
        ? TodayStep.both
        : TodayStep.mine;
    final rounds = payload.rounds;
    return [question, _roundStep(rounds?.quiz), _roundStep(rounds?.game)];
  }

  static TodayStep _roundStep(DailyRound? r) {
    if (r == null || r.total == 0 || r.myAnswered < r.total) {
      return TodayStep.open;
    }
    return r.partnerAnswered >= r.total ? TodayStep.both : TodayStep.mine;
  }

  /// Bugünün Quiz'i and Bugünün Oyunu: one card each, or a quiet note
  /// while there is no partner (or no round).
  List<Widget> _rounds(
    BuildContext context,
    TodayView view,
    SessionSnapshot session, {
    List<TodayStep>? steps,
    Widget? question,
    List<AtchaArtwork?> art = const [null, null, null],
  }) {
    final l10n = context.l10n;
    final rounds =
        view.payload.rounds ??
        TodayRounds(partnerRequired: !session.isConnected);
    final partner = session.partner?.firstName;
    final partnerName = partner == null || partner.isEmpty
        ? l10n.partnerFallbackName
        : partner;
    Widget block(String label, DailyRound? round, AtchaArtwork? art) {
      if (round != null) {
        final locked =
            view.payload.locked(round.slot) &&
            round.myAnswered == 0 &&
            round.partnerAnswered == 0;
        return DailyRoundCard(
          label: label,
          round: round,
          partnerName: partnerName,
          ordinal:
              (view.payload.access?.order.indexOf(round.slot) ??
                  (round.slot == 'quiz' ? 1 : 2)) +
              1,
          locked: locked,
          art: art,
          onPressed: () => unawaited(
            locked
                ? _openAtchaPlus(round.slot, () => _openRound(round))
                : _openRound(round),
          ),
        );
      }
      return DailyRoundPlaceholder(
        label: label,
        message: rounds.partnerRequired
            ? l10n.todayRoundNeedsPartner
            : l10n.todayRoundNone,
      );
    }

    // Dürt lives in the flow right after answering, not on Bugün's cards.
    Widget railed(int i, Widget child) =>
        steps == null ? child : TodayRailRow(step: steps[i], child: child);

    // Least effort first: quiz, game, then the question (server order).
    final order =
        view.payload.access?.order ?? const ['quiz', 'game', 'question'];
    final slots = [
      ...order.where(
        (s) =>
            s == 'quiz' || s == 'game' || (s == 'question' && question != null),
      ),
    ];
    return [
      for (final (i, slot) in slots.indexed) ...[
        if (i > 0 || question == null) const TodayGap(min: 10, max: 26),
        switch (slot) {
          'question' => railed(0, question!),
          'quiz' => railed(1, block(l10n.todayQuizLabel, rounds.quiz, art[1])),
          _ => railed(2, block(l10n.todayGameLabel, rounds.game, art[2])),
        },
      ],
      if (view.payload.access?.freePlan ?? false) ...[
        const TodayGap(min: 10, max: 18),
        Text(
          l10n.todayFreeNote,
          textAlign: TextAlign.center,
          style: context.type.footnote.copyWith(
            color: context.colors.textTertiary,
          ),
        ),
      ],
    ];
  }
}

/// "Daha fazla oyun için Keşfet'e göz atın": a quiet link to Keşfet once
/// you have both finished the day.
class _ExploreCta extends StatelessWidget {
  const _ExploreCta();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final label = context.l10n.todayExploreCta;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: AtchaPressable(
        key: const ValueKey('today-explore-cta'),
        semanticLabel: label,
        excludeChildSemantics: true,
        onPressed: () => context.go(Routes.explore),
        builder: (context, state) => Padding(
          padding: const EdgeInsets.symmetric(vertical: AtchaSpace.xxs),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  label,
                  style: context.type.moment.copyWith(
                    fontSize: 15,
                    height: 21 / 15,
                    letterSpacing: 0,
                    color: state.highlighted
                        ? colors.textSecondary
                        : colors.textPrimary,
                  ),
                  textScaler: AtchaType.displayScaler(context),
                ),
              ),
              const SizedBox(width: AtchaSpace.xs),
              Icon(
                AtchaIcons.forward,
                size: AtchaIcons.scaled(context, 16),
                color: colors.rose,
              ),
            ],
          ),
        ),
      ),
    );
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
                  style: context.type.title3.copyWith(
                    fontFamily: AtchaType.sansFamily,
                    letterSpacing: 0,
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
