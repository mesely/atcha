import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/supabase/failure.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../session/presentation/avatar_providers.dart';
import '../../session/presentation/session_controller.dart';
import '../domain/review_items.dart';
import '../domain/review_models.dart';
import '../domain/review_reveal.dart';
import '../domain/review_stage.dart';
import 'card_view.dart';
import 'monthly_review_providers.dart';
import 'widgets/reveal_view.dart';
import 'widgets/review_path.dart';
import 'widgets/review_stages.dart';
import 'widgets/stage_env.dart';

/// "Bu Ay Biz": the monthly review, from the first look to the sealed
/// postcard. A calm flow in stages (intro, private steps, the envelope, the
/// opening, a topic, the talk off the phone, a wish, the postcard); the
/// server's state decides the earliest stage you can land on and your own
/// taps move you on. Nothing here counts, scores or nags.
class MonthlyReviewScreen extends ConsumerStatefulWidget {
  const MonthlyReviewScreen({super.key, this.monthKey});

  /// `2026-10`; the window's month when null.
  final String? monthKey;

  @override
  ConsumerState<MonthlyReviewScreen> createState() =>
      _MonthlyReviewScreenState();
}

class _MonthlyReviewScreenState extends ConsumerState<MonthlyReviewScreen> {
  ReviewStage? _stage;

  /// The answers just opened on this screen: play the entrance once.
  bool _freshReveal = false;

  /// The seal has just been earned on this screen: let it land.
  bool _freshSeal = false;
  bool _busy = false;
  String? _notice;
  Timer? _poll;

  @override
  void initState() {
    super.initState();
    // While your answers are in the envelope, look again now and then (no
    // realtime channel for this feature; a pull to refresh also works).
    _poll = Timer.periodic(const Duration(seconds: 20), (_) {
      if (_stage == ReviewStage.waiting && mounted) {
        final key = _monthKey;
        if (key != null) {
          unawaited(ref.read(reviewFlowProvider(key).notifier).refresh());
        }
      }
    });
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  String? get _monthKey =>
      widget.monthKey ??
      (ref.read(reviewWindowProvider).month == null
          ? null
          : ref.read(reviewWindowProvider).monthKey);

  void _go(ReviewStage stage) {
    if (!mounted) return;
    setState(() {
      _stage = stage;
      _notice = null;
    });
  }

  void _exit() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.explore);
    }
  }

  Future<void> _guard(Future<void> Function() run) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _notice = null;
    });
    try {
      await run();
    } on Object catch (e) {
      if (mounted) setState(() => _notice = reviewFailureMessage(context, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _onServer(ReviewState? before, ReviewState next) {
    // The partner finished while you waited: the answers open.
    if (_stage == ReviewStage.waiting &&
        next.revealed &&
        !(before?.revealed ?? false)) {
      _freshReveal = true;
      unawaited(AtchaHaptics.success());
      _go(ReviewStage.reveal);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final key = _monthKey;
    final session = ref.watch(sessionProvider).value;
    if (key == null) {
      return _Note(
        title: l10n.monthlyTitle,
        message: l10n.monthlyClosedNote,
        onExit: _exit,
      );
    }
    if (session == null || !session.isConnected) {
      return _Note(
        title: l10n.monthlyNeedPartnerTitle,
        message: l10n.monthlyNeedPartnerBody,
        actionLabel: l10n.monthlyClosedAction,
        onAction: _exit,
        onExit: _exit,
      );
    }
    final env = StageEnv(
      myName: session.me.firstName,
      partnerName: session.partner?.firstName,
      myImage: ref.watch(myAvatarImageProvider),
      partnerImage: ref.watch(partnerAvatarImageProvider),
      onExit: _exit,
    );
    ref.listen(reviewFlowProvider(key), (prev, next) {
      final server = next.value?.server;
      if (server != null) _onServer(prev?.value?.server, server);
    });
    final async = ref.watch(reviewFlowProvider(key));
    final flow = async.value;
    if (flow == null) {
      if (async.hasError) {
        return AtchaPage(
          exit: AtchaPageExit.close,
          onExit: _exit,
          children: [
            ErrorState(
              title: l10n.monthlyErrorTitle,
              message: mapError(async.error!).message(l10n),
              onRetry: () => ref.invalidate(reviewFlowProvider(key)),
            ),
          ],
        );
      }
      return AtchaPage(
        exit: AtchaPageExit.close,
        onExit: _exit,
        children: const [Skeleton(child: SkeletonBox(height: 360))],
      );
    }
    final server = flow.server;
    final month = server.month;
    final window = ref.watch(reviewWindowProvider);
    final open =
        window.month != null &&
        window.monthKey == server.monthKey &&
        !window.isNone;
    final controller = ref.read(reviewFlowProvider(key).notifier);

    // The window is closed and nothing was begun: say so quietly.
    if (!server.started && !open) {
      return _Note(
        title: l10n.monthlyTitle,
        message: l10n.monthlyClosedNote,
        actionLabel: l10n.monthlyClosedAction,
        onAction: _exit,
        onExit: _exit,
      );
    }

    final stage = _stage ??= initialStage(server);
    final plan = [for (final k in server.plan) ?reviewItemOf(k)];

    final Widget body = switch (stage) {
      ReviewStage.intro => IntroStage(
        month: month,
        env: env,
        busy: _busy,
        notice: _notice,
        openUntil: open ? DateTime.utc(month.year, month.month + 1, 2) : null,
        onStart: () => _guard(() async {
          await controller.start();
          final next = ref.read(reviewFlowProvider(key)).value;
          _go(
            next != null && next.server.submitted
                ? initialStage(next.server)
                : ReviewStage.answering,
          );
        }),
      ),
      ReviewStage.answering => StepStage(
        items: plan,
        draft: flow.draft,
        startIndex: flow.resumeStep,
        env: env,
        onCommit: controller.answer,
        onFinish: () async {
          await controller.submit();
          final next = ref.read(reviewFlowProvider(key)).value?.server;
          if (next != null && next.revealed) {
            _freshReveal = true;
            unawaited(AtchaHaptics.success());
            _go(ReviewStage.reveal);
          } else {
            unawaited(AtchaHaptics.light());
            _go(ReviewStage.waiting);
          }
        },
      ),
      ReviewStage.waiting => WaitingStage(
        env: env,
        total: server.plan.length,
        partnerProgress: server.partnerProgress,
        onRefresh: controller.refresh,
      ),
      ReviewStage.reveal => _RevealStage(
        server: server,
        env: env,
        fresh: _freshReveal,
        onNext: () => _go(ReviewStage.topic),
        onRefresh: controller.refresh,
      ),
      ReviewStage.topic => TopicStage(
        suggestions: suggestTopics(server),
        initial: server.topic,
        env: env,
        onBack: () => _go(ReviewStage.reveal),
        onChoose: (topic) async {
          await controller.chooseTopic(topic);
          _go(ReviewStage.pause);
        },
      ),
      ReviewStage.pause => PauseStage(
        topic: server.topic == null || server.topic == 'none'
            ? null
            : reviewItemOf(server.topic!),
        env: env,
        busy: _busy,
        notice: _notice,
        onDone: () => _guard(() async {
          await controller.done();
          unawaited(AtchaHaptics.light());
          _go(ReviewStage.afterTalk);
        }),
      ),
      ReviewStage.afterTalk => AfterTalkStage(
        env: env,
        initial: {
          for (final k in afterItemKeys) k: ?flow.server.mineByKey[k]?.body,
        },
        onContinue: (lines, {required shared}) async {
          await controller.saveAfter(lines, shared: shared);
          _freshSeal = true;
          _go(ReviewStage.summary);
        },
      ),
      ReviewStage.summary => CardView(
        state: server,
        env: env,
        fresh: _freshSeal,
        showPath: true,
        onKeep: () {
          ref.invalidate(monthlyCardsProvider);
          Toast.show(context, l10n.monthlySavedToast);
          context.go(Routes.us);
        },
        onRefresh: controller.refresh,
      ),
    };

    return AnimatedSwitcher(
      duration: context.motion.durationStandard,
      switchInCurve: context.motion.curveShared,
      // Only whole stages cross-fade; the private steps move inside theirs.
      child: KeyedSubtree(key: ValueKey(stage), child: body),
    );
  }
}

/// A line of calm text when there is nothing to do here.
class _Note extends StatelessWidget {
  const _Note({
    required this.title,
    required this.message,
    required this.onExit,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) => AtchaPage(
    exit: AtchaPageExit.close,
    onExit: onExit,
    children: [
      const SizedBox(height: AtchaSpace.x2l),
      Center(
        child: EmptyState(
          title: title,
          message: message,
          actionLabel: actionLabel,
          onAction: onAction,
          art: const LoveFigure(AtchaLove.blanket, height: 130),
          centered: true,
        ),
      ),
    ],
  );
}

/// The answers, opened.
class _RevealStage extends StatelessWidget {
  const _RevealStage({
    required this.server,
    required this.env,
    required this.fresh,
    required this.onNext,
    required this.onRefresh,
  });

  final ReviewState server;
  final StageEnv env;
  final bool fresh;
  final VoidCallback onNext;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final sections = buildReveal(server);
    return AtchaPage(
      exit: AtchaPageExit.close,
      onExit: env.onExit,
      onRefresh: onRefresh,
      bottom: AtchaButton.primary(
        key: const ValueKey('monthly-reveal-next'),
        label: l10n.monthlyRevealNext,
        haptic: AtchaHaptic.light,
        onPressed: onNext,
      ),
      children: [
        const ReviewPath(stage: ReviewStage.reveal),
        const SizedBox(height: AtchaSpace.xl),
        LoveBand(
          love: AtchaLove.cheers,
          height: 150,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  l10n.monthlyRevealTitle,
                  style: type.pageTitle.copyWith(color: colors.textPrimary),
                  textScaler: AtchaType.displayScaler(context),
                ),
              ),
              const SizedBox(height: AtchaSpace.sm),
              Text(
                l10n.monthlyRevealLead,
                style: type.subhead.copyWith(color: colors.textSecondary),
              ),
            ],
          ),
        ),
        if (sections.isEmpty) ...[
          const SizedBox(height: AtchaSpace.x2l),
          Text(
            l10n.monthlyRevealEmpty,
            style: type.body.copyWith(color: colors.textSecondary),
          ),
        ] else
          RevealSections(sections: sections, env: env, entrance: fresh),
      ],
    );
  }
}
