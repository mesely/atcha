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
import '../../../design/design.dart';
import '../../notifications/presentation/push_prompt.dart';
import '../../question/data/answer_outbox.dart';
import '../../question/domain/activity_item.dart';
import '../../question/domain/pending_answer.dart';
import '../../question/presentation/answer_intent.dart';
import '../../question/presentation/answer_text.dart';
import '../../session/domain/session_snapshot.dart';
import '../../session/presentation/session_controller.dart';
import '../domain/today_card_state.dart';
import '../domain/today_payload.dart';
import 'today_controller.dart';
import 'widgets/today_hero.dart';

/// How often Today re-checks while it is waiting on someone (states 2, 3).
const todayPollInterval = Duration(seconds: 30);

/// "What can we do together today?" — one dominant card, at most one quiet
/// line under it.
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
            AnalyticsEvent.dailyActivityOpened,
            props: {
              AnalyticsProp.source: 'today',
              AnalyticsProp.format: item.format.name,
            },
          ),
    );
    await context.push(Routes.answer(item.id));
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
        myAnswer: view.payload.answerOf(session.userId),
        myReacted: view.payload.reactionOf(session.userId) != null,
      );
      _maybeRefreshSession(view.payload, session);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _syncPolling(card?.stage);
    });

    final offline = !online || (view?.offline ?? false);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            OfflineBanner(visible: offline && today.hasValue),
            Expanded(
              child: AtchaRefresh(
                onRefresh: _today.refresh,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(
                    AtchaSpace.gutter,
                    AtchaSpace.lg,
                    AtchaSpace.gutter,
                    AtchaSpace.x3l,
                  ),
                  children: [
                    Center(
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
                            ..._content(context, today, card, pending, session),
                          ],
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
        EmptyState(title: l10n.todayEmptyTitle, message: l10n.todayEmptyBody),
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
    final partnerReaction = view.payload.reactionOf(session.partner?.id ?? '');
    final now = ref.read(clockProvider)();

    final hero = TodayHero(
      card: card,
      eyebrow: itemEyebrow(context, item, today: view.payload.day ?? now),
      prompt: item.prompt.resolve(Localizations.localeOf(context).languageCode),
      partnerName: partnerName,
      yourName: session.me.firstName,
      yourText: quote(myValue, isMine: true),
      partnerText: quote(theirs?.value, isMine: false),
      partnerReaction: AtchaReaction.fromApi(partnerReaction?.kind?.wire),
      onAnswer: () => _openItem(item),
      onReveal: () => _openItem(item, intent: AnswerIntentKind.reveal),
      onOpen: () => _openItem(item),
      onEdit: () => _openItem(item, intent: AnswerIntentKind.edit),
      onRetry: card.pending == null
          ? null
          : () => unawaited(
              ref.read(answerOutboxProvider).retry(card.pending!.outboxId),
            ),
    );

    final secondary = _secondary(context, card, item, view, partnerName);
    return [
      hero,
      if (secondary != null) ...[
        const SizedBox(height: AtchaSpace.lg),
        secondary,
      ],
      PushPromptOnFirstReveal(
        revealed:
            card.stage == TodayStage.revealed ||
            card.stage == TodayStage.reacted,
      ),
    ];
  }

  /// At most one quiet line under the hero.
  Widget? _secondary(
    BuildContext context,
    TodayCardState card,
    ActivityItem item,
    TodayView view,
    String partnerName,
  ) {
    final l10n = context.l10n;
    final open = view.payload.openCount;
    if (card.stage == TodayStage.partnerNotLinked) {
      return TodaySecondaryLine(
        label: l10n.todayInvite,
        onPressed: () => context.push(Routes.connect),
      );
    }
    if (card.stage == TodayStage.youAnswered && card.canPredict) {
      return TodaySecondaryLine(
        label: item.format == AnswerFormat.text
            ? l10n.todayPredictLine(partnerName)
            : l10n.todayPredictLineChoice(partnerName),
        onPressed: () => _openItem(item, intent: AnswerIntentKind.predict),
      );
    }
    if (open > 0) {
      return TodaySecondaryLine(
        label: l10n.todayOpenCount(open),
        onPressed: () => context.push(Routes.open),
      );
    }
    if (card.stage == TodayStage.reacted) {
      return TodaySecondaryLine(
        label: l10n.todayPlayMore,
        onPressed: () => context.go(Routes.play),
      );
    }
    return null;
  }
}

/// Quiet date eyebrow on the left, the couple mark on the right.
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
    final locale = Localizations.localeOf(context).toLanguageTag();
    final date = day ?? ref.read(clockProvider)();
    final partner = session?.partner?.firstName;
    return Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            label: DateFormat.yMMMMEEEEd(locale).format(date),
            excludeSemantics: true,
            child: Eyebrow.parts([
              DateFormat.MMMMd(locale).format(date),
              DateFormat.EEEE(locale).format(date),
            ]),
          ),
        ),
        // The mark carries its own 8 dp hit slop; pull it to the gutter.
        Transform.translate(
          offset: const Offset(AtchaSpace.sm, 0),
          child: CoupleMark(
            yourName: session?.me.firstName ?? '',
            partnerName: partner == null || partner.isEmpty ? null : partner,
            onPressed: onMark,
          ),
        ),
      ],
    );
  }
}
