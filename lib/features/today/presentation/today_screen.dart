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
import '../../notifications/presentation/push_prompt.dart';
import '../../question/data/answer_draft_store.dart';
import '../../question/data/answer_outbox.dart';
import '../../question/data/answer_repository.dart';
import '../../question/domain/activity_item.dart';
import '../../question/domain/pending_answer.dart';
import '../../question/presentation/answer_intent.dart';
import '../../question/presentation/answer_text.dart';
import '../../question/presentation/saved_reveals.dart';
import '../../question/presentation/widgets/talk_prompt.dart';
import '../../session/domain/session_snapshot.dart';
import '../../session/presentation/avatar_providers.dart';
import '../../session/presentation/session_controller.dart';
import '../data/today_menu_repository.dart';
import '../domain/today_card_state.dart';
import '../domain/today_payload.dart';
import 'today_controller.dart';
import 'widgets/secondary_line.dart';
import 'widgets/today_hero.dart';
import 'widgets/today_menu_section.dart';
import 'widgets/today_revealed.dart';
import 'widgets/together_modules.dart';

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
        ref.invalidate(todayMenuProvider);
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

  /// Pull to refresh: the daily question and the day's menu together.
  Future<void> _refreshAll() async {
    ref.invalidate(todayMenuProvider);
    await Future.wait([
      _today.refresh(),
      ref.read(todayMenuProvider.future).then<void>((_) {}, onError: (_) {}),
    ]);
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

  /// Your reaction as you just tapped it, until Today's next read has it.
  (String, AtchaReaction?)? _reactionOverride;

  /// Reacting right on Today: optimistic, reverted (and said) on failure.
  Future<void> _react(
    ActivityItem item,
    AtchaReaction? reaction, {
    String? note,
  }) async {
    final before = _reactionOverride;
    setState(() => _reactionOverride = (item.id, reaction));
    try {
      await ref
          .read(answerRepositoryProvider)
          .react(
            item.id,
            kind: ReactionKind.parse(reaction?.apiValue),
            note: note,
          );
      if (reaction != null) {
        unawaited(
          ref
              .read(analyticsProvider)
              .track(
                AnalyticsEvent.reactionAdded,
                props: {AnalyticsProp.format: item.format.name},
              ),
        );
      }
      await _today.refresh();
    } on Object catch (e) {
      if (!mounted) return;
      setState(() => _reactionOverride = before);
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
        myAnswer: view.payload.answerOf(session.userId),
        myReacted: view.payload.reactionOf(session.userId) != null,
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
        const SizedBox(height: AtchaSpace.x2l),
        const TodayMenuSection(),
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
    final myReaction = view.payload.reactionOf(session.userId);
    final myReactionShown = _reactionOverride?.$1 == item.id
        ? _reactionOverride!.$2
        : AtchaReaction.fromApi(myReaction?.kind?.wire);
    final partnerReaction = view.payload.reactionOf(
      session.partner?.id ?? theirs?.userId ?? '',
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
      hero = TodayRevealed(
        item: item,
        eyebrow: [eyebrow.last],
        prompt: prompt,
        yourName: myName,
        partnerName: partnerName,
        yourText: quote(myValue, isMine: true) ?? '',
        partnerText: quote(theirs?.value, isMine: false) ?? '',
        same: same,
        myReaction: myReactionShown,
        partnerReaction: AtchaReaction.fromApi(partnerReaction?.kind?.wire),
        partnerNote: partnerReaction?.note,
        saved: saved,
        onToggleSave: () => unawaited(_toggleSave(item)),
        onReact: (r) => unawaited(_react(item, r, note: myReaction?.note)),
        onOpen: () => _openItem(item),
      );
    } else {
      hero = TodayHero(
        card: card,
        item: item,
        // The day is in the header; the paper keeps the register only.
        eyebrow: [eyebrow.last],
        prompt: item.prompt.resolve(
          Localizations.localeOf(context).languageCode,
        ),
        yourName: myName,
        partnerName: partnerName,
        yourText: quote(myValue, isMine: true),
        partnerText: quote(theirs?.value, isMine: false),
        same: revealed ? _same(item, myValue, theirs?.value) : null,
        myReaction: AtchaReaction.fromApi(myReaction?.kind?.wire),
        partnerReaction: AtchaReaction.fromApi(partnerReaction?.kind?.wire),
        partnerNote: partnerReaction?.note,
        saved: saved,
        onToggleSave: revealed ? () => unawaited(_toggleSave(item)) : null,
        onAnswer: () => _openItem(item),
        onPick: (value) => unawaited(_pick(item, value)),
        onReveal: () => _openItem(item, intent: AnswerIntentKind.reveal),
        onOpen: () => _openItem(item),
        onEdit: () => _openItem(item, intent: AnswerIntentKind.edit),
        onPredict: () => _openItem(item, intent: AnswerIntentKind.predict),
        onRetry: card.pending == null
            ? null
            : () => unawaited(
                ref.read(answerOutboxProvider).retry(card.pending!.outboxId),
              ),
      );
    }

    final followUp = view.payload.followUp?.resolve(lang);
    final secondary = _secondary(context, card, view);
    return [
      hero,
      if (revealed && followUp != null && followUp.isNotEmpty) ...[
        const SizedBox(height: AtchaSpace.x2l),
        TalkPromptCard(question: followUp).atchaEntrance(index: 1),
      ],
      if (card.stage == TodayStage.reacted || myReactionShown != null) ...[
        const SizedBox(height: AtchaSpace.x2l),
        Text(
          l10n.todayReactedCopy,
          textAlign: TextAlign.center,
          style: context.type.momentSmall.copyWith(
            color: context.colors.textSecondary,
            fontSize: context.type.title3.fontSize,
            height: context.type.title3.height,
          ),
        ),
      ],
      if (secondary != null) ...[
        const SizedBox(height: AtchaSpace.lg),
        secondary,
      ],
      const SizedBox(height: AtchaSpace.x2l),
      const TodayMenuSection(),
      const SizedBox(height: AtchaSpace.x2l),
      TogetherModules(connected: session.isConnected),
      PushPromptOnFirstReveal(revealed: revealed),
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

  /// At most one quiet line under the hero.
  Widget? _secondary(
    BuildContext context,
    TodayCardState card,
    TodayView view,
  ) {
    final l10n = context.l10n;
    final open = view.payload.openCount;
    if (card.stage == TodayStage.partnerNotLinked) {
      return TodaySecondaryLine(
        label: l10n.todayInvite,
        onPressed: () => context.push(Routes.connect),
      );
    }
    if (open > 0) {
      return TodaySecondaryLine(
        label: l10n.todayOpenCount(open),
        onPressed: () => context.push(Routes.open),
      );
    }
    return null;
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
