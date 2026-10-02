import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/offline/connectivity.dart';
import '../../../core/supabase/failure.dart';
import '../../../design/design.dart';
import '../../question/domain/activity_item.dart';
import '../../question/domain/answer_rules.dart';
import '../../question/presentation/answer_text.dart';
import '../../question/presentation/widgets/answer_composer.dart';
import '../../session/presentation/session_controller.dart';
import '../domain/game_session.dart';
import 'play_format.dart';
import 'play_providers.dart';
import 'widgets/round_results.dart';

/// How often a waiting round asks whether the partner has played.
const roundStatusPollInterval = Duration(seconds: 20);

/// A round: answer each item (and, in prediction games, guess your
/// partner's answer in the same pass), wait for your partner, then open the
/// results together. Answers go through the outbox, so the round moves on
/// offline and nothing typed is lost.
class SessionScreen extends ConsumerStatefulWidget {
  const SessionScreen({super.key, required this.activityId});

  final String activityId;

  @override
  ConsumerState<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends ConsumerState<SessionScreen> {
  final _text = TextEditingController();
  final _guessText = TextEditingController();

  String? _itemId;

  /// 0: your own answer; 1: your guess of your partner's (prediction games).
  int _step = 0;
  AnswerValue? _value;
  AnswerValue? _guess;

  Timer? _poll;
  late final AppLifecycleListener _lifecycle;

  GameRoundController get _controller =>
      ref.read(gameRoundProvider(widget.activityId).notifier);

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () => unawaited(_controller.refresh()),
    );
  }

  @override
  void dispose() {
    _poll?.cancel();
    _lifecycle.dispose();
    _text.dispose();
    _guessText.dispose();
    super.dispose();
  }

  void _syncPolling(SessionPhase? phase) {
    final polling = phase == SessionPhase.waiting;
    if (polling && _poll == null) {
      _poll = Timer.periodic(
        roundStatusPollInterval,
        (_) => unawaited(_controller.refresh()),
      );
    } else if (!polling && _poll != null) {
      _poll!.cancel();
      _poll = null;
    }
  }

  void _resetComposer(String? itemId) {
    _itemId = itemId;
    _step = 0;
    _value = null;
    _guess = null;
    _text.clear();
    _guessText.clear();
  }

  Future<void> _advance(ActivityItem item) async {
    final value = _value;
    if (value == null) return;
    if (item.mode == CompareMode.predict && _step == 0) {
      setState(() => _step = 1);
      return;
    }
    unawaited(HapticFeedback.lightImpact());
    final guess = item.mode == CompareMode.predict ? _guess : null;
    setState(() => _resetComposer(null));
    await _controller.submit(item, value, prediction: guess);
  }

  void _back() {
    if (_step == 1) {
      setState(() => _step = 0);
      return;
    }
    unawaited(Navigator.of(context).maybePop());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final round = ref.watch(gameRoundProvider(widget.activityId));
    final catalog = ref.watch(playCatalogProvider).value;
    final session = ref.watch(sessionProvider).value;
    final online = ref.watch(isOnlineProvider);
    final data = round.value;
    final phase = data?.phase;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _syncPolling(phase);
    });

    if (data == null) {
      if (round.hasError && !round.isLoading) {
        final failure = mapError(round.error!);
        final notFound = failure == const BackendFailure(BackendCode.notFound);
        return AtchaPage(
          exit: AtchaPageExit.close,
          children: [
            if (notFound)
              EmptyState(
                title: l10n.sessionNotFoundTitle,
                message: l10n.sessionNotFoundBody,
                actionLabel: l10n.sessionBackToPlay,
                onAction: () => context.go(Routes.play),
              )
            else
              ErrorState(
                title: l10n.sessionLoadErrorTitle,
                message: failure.message(l10n),
                onRetry: () =>
                    ref.invalidate(gameRoundProvider(widget.activityId)),
              ),
          ],
        );
      }
      return const AtchaPage(
        exit: AtchaPageExit.close,
        children: [_RoundSkeleton()],
      );
    }

    final game = catalog?.game(data.session.gameTypeId);
    final gameTitle = game == null
        ? l10n.timelineGame
        : localized(context, game.title);
    final partner = session?.partner?.firstName ?? '';
    final partnerName = partner.isEmpty ? l10n.partnerFallbackName : partner;
    final me = session?.me.firstName ?? '';
    final myName = me.isEmpty ? l10n.you : me;

    switch (phase!) {
      case SessionPhase.play:
        final item = nextItem(data.session, data.sent)!;
        if (_itemId != item.id) {
          if (_itemId == null) {
            _itemId = item.id;
          } else {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) setState(() => _resetComposer(item.id));
            });
          }
        }
        return _buildPlay(
          context,
          data,
          item,
          gameTitle: gameTitle,
          myName: myName,
          partnerName: partnerName,
        );
      case SessionPhase.waiting:
        return _Waiting(
          data: data,
          gameTitle: gameTitle,
          partnerName: partnerName,
          offline: !online,
          onRefresh: _controller.refresh,
        );
      case SessionPhase.results:
        return AtchaPage(
          exit: AtchaPageExit.close,
          onRefresh: _controller.refresh,
          bottom: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AtchaButton.primary(
                label: l10n.sessionPlayAgain,
                onPressed: () => context.pushReplacement(
                  Routes.game(data.session.gameTypeId),
                ),
              ),
              const SizedBox(height: AtchaSpace.sm),
              AtchaButton.tertiary(
                label: l10n.sessionBackToPlay,
                expand: true,
                onPressed: () => context.go(Routes.play),
              ),
            ],
          ),
          children: [
            RoundResults(
              data: data,
              gameTitle: gameTitle,
              myName: myName,
              partnerName: partnerName,
              onOpenItem: (id) async {
                await context.push(Routes.answer(id));
                if (mounted) unawaited(_controller.refresh());
              },
            ),
          ],
        );
    }
  }

  Widget _buildPlay(
    BuildContext context,
    GameRoundData data,
    ActivityItem item, {
    required String gameTitle,
    required String myName,
    required String partnerName,
  }) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final total = data.session.items.length;
    final index = answeredByMe(data.session, data.sent) + 1;
    final guessing = _step == 1;
    final predict = item.mode == CompareMode.predict;
    final current = guessing ? _guess : _value;
    final valid = AnswerRules.isValid(
      item,
      current == null ? null : AnswerRules.normalize(current),
    );
    final last = !predict || guessing;

    return AtchaPage(
      exit: guessing ? AtchaPageExit.back : AtchaPageExit.close,
      onExit: _back,
      bottom: AtchaButton.primary(
        label: last ? l10n.sessionSend : l10n.sessionNext,
        onPressed: valid ? () => _advance(item) : null,
      ),
      actions: [
        Semantics(
          label: l10n.sessionProgressSemantics(index, total),
          excludeSemantics: true,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ProgressDots(index: index - 1, total: total),
              const SizedBox(width: AtchaSpace.sm),
              Text(
                l10n.sessionProgress(index, total),
                style: type.caption.copyWith(color: colors.textTertiary),
              ),
              const SizedBox(width: AtchaSpace.sm),
            ],
          ),
        ),
      ],
      children: [
        Eyebrow.parts([gameTitle, toneLabel(l10n, item.tone)]),
        const SizedBox(height: AtchaSpace.xl),
        Text(
          localized(context, item.prompt),
          style: type.headline.copyWith(color: colors.textPrimary),
          textScaler: AtchaType.displayScaler(context),
        ),
        const SizedBox(height: AtchaSpace.x2l),
        AnimatedSwitcher(
          duration: context.motion.base,
          switchInCurve: context.motion.curve,
          switchOutCurve: context.motion.curve,
          child: Column(
            key: ValueKey('${item.id}-$_step'),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Eyebrow(
                guessing
                    ? l10n.sessionGuessStep(partnerName)
                    : l10n.sessionYouStep,
                color: colors.textSecondary,
              ),
              const SizedBox(height: AtchaSpace.md),
              AnswerComposer(
                item: item,
                value: current,
                textController: guessing ? _guessText : _text,
                yourName: myName,
                partnerName: partnerName,
                predicting: guessing,
                autofocus: item.format == AnswerFormat.text,
                onChanged: (v) => setState(() {
                  if (guessing) {
                    _guess = v;
                  } else {
                    _value = v;
                  }
                }),
              ),
            ],
          ),
        ),
        const SizedBox(height: AtchaSpace.xl),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              AtchaIcons.lock,
              size: AtchaIcons.scaled(context, AtchaIcons.sizeSmall),
              color: colors.textTertiary,
            ),
            const SizedBox(width: AtchaSpace.sm),
            Expanded(
              child: Text(
                l10n.sessionPrivacy,
                style: type.caption.copyWith(color: colors.textTertiary),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Your part is done: what's left is your partner's, said plainly.
class _Waiting extends StatelessWidget {
  const _Waiting({
    required this.data,
    required this.gameTitle,
    required this.partnerName,
    required this.offline,
    required this.onRefresh,
  });

  final GameRoundData data;
  final String gameTitle;
  final String partnerName;
  final bool offline;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final total = data.session.items.length;
    final done = data.session.partnerAnsweredCount;
    return AtchaPage(
      exit: AtchaPageExit.close,
      onRefresh: onRefresh,
      bottom: AtchaButton.secondary(
        label: l10n.sessionBackToPlay,
        onPressed: () => context.go(Routes.play),
      ),
      children: [
        AtchaPageTitle(
          eyebrow: Eyebrow(gameTitle),
          title: l10n.sessionWaitingTitle,
          lead: l10n.sessionWaitingBody(partnerName),
        ),
        const SizedBox(height: AtchaSpace.x2l),
        Row(
          children: [
            AtchaAvatar(
              name: partnerName,
              role: AvatarRole.partner,
              size: AtchaSpace.x2l,
            ),
            const SizedBox(width: AtchaSpace.md),
            Expanded(
              child: Text(
                l10n.sessionPartnerProgress(done, total, partnerName),
                style: type.bodyStrong.copyWith(color: colors.textPrimary),
              ),
            ),
          ],
        ),
        if (data.pending.isNotEmpty) ...[
          const SizedBox(height: AtchaSpace.xl),
          StatusLine(
            kind: offline ? StatusKind.offline : StatusKind.sending,
            label: offline ? l10n.sessionQueued : l10n.sessionSending,
          ),
        ],
      ],
    );
  }
}

class _RoundSkeleton extends StatelessWidget {
  const _RoundSkeleton();

  @override
  Widget build(BuildContext context) {
    return Skeleton(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SkeletonBox(width: 160, height: 12),
          const SizedBox(height: AtchaSpace.xl),
          const SkeletonBox(height: 30),
          const SizedBox(height: AtchaSpace.sm),
          const SkeletonBox(width: 220, height: 30),
          const SizedBox(height: AtchaSpace.x2l),
          for (var i = 0; i < 3; i++) ...[
            const SkeletonBox(height: 56, radius: AtchaRadius.mdAll),
            const SizedBox(height: AtchaSpace.sm),
          ],
        ],
      ),
    );
  }
}
