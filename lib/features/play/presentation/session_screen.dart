import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/offline/connectivity.dart';
import '../../../core/supabase/failure.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../question/domain/activity_item.dart';
import '../../question/domain/answer_rules.dart';
import '../../session/presentation/session_controller.dart';
import '../domain/game_session.dart';
import 'play_format.dart';
import 'play_providers.dart';
import 'widgets/round_results.dart';
import 'widgets/rounds/round_composer.dart';
import 'widgets/rounds/round_look.dart';
import 'widgets/rounds/round_stage.dart';
import 'widgets/rounds/round_turn.dart';
import 'widgets/rounds/round_waiting.dart';

/// How often a waiting round asks whether the partner has played.
const roundStatusPollInterval = Duration(seconds: 20);

/// A round: each family plays in its own grammar (split halves, the two of
/// you, flags, a story, a meter…); prediction items take your answer and
/// your guess of your partner's in two clearly different steps. Then you
/// wait for your partner and open the results together, card by card.
/// Answers go through the outbox, so the round moves on offline and nothing
/// typed is lost.
class SessionScreen extends ConsumerStatefulWidget {
  const SessionScreen({super.key, required this.activityId});

  final String activityId;

  @override
  ConsumerState<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends ConsumerState<SessionScreen> {
  // Everything typed or picked is kept per item and step, so the next card
  // never starts with the last one's choice, even for a frame.
  final _values = <(String, RoundStep), AnswerValue?>{};
  final _texts = <(String, RoundStep), TextEditingController>{};
  final _steps = <String, int>{};
  final _sending = <String>{};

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
    for (final t in _texts.values) {
      t.dispose();
    }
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

  TextEditingController _text(String itemId, RoundStep step) =>
      _texts.putIfAbsent((itemId, step), TextEditingController.new);

  Future<void> _advance(RoundLook look, ActivityItem item) async {
    final steps = roundSteps(look, item);
    final at = (_steps[item.id] ?? 0).clamp(0, steps.length - 1);
    if (_values[(item.id, steps[at])] == null || _sending.contains(item.id)) {
      return;
    }
    if (at < steps.length - 1) {
      unawaited(AtchaHaptics.selection());
      setState(() => _steps[item.id] = at + 1);
      return;
    }
    final value = _values[(item.id, RoundStep.answer)];
    if (value == null) return;
    final guess = item.mode == CompareMode.predict
        ? _values[(item.id, RoundStep.guess)]
        : null;
    unawaited(AtchaHaptics.light());
    setState(() => _sending.add(item.id));
    await _controller.submit(
      item,
      AnswerRules.normalize(value),
      prediction: guess == null ? null : AnswerRules.normalize(guess),
    );
    // A refused answer makes the item answerable again.
    if (mounted) setState(() => _sending.remove(item.id));
  }

  void _back(ActivityItem? item) {
    final at = item == null ? 0 : (_steps[item.id] ?? 0);
    if (item != null && at > 0) {
      setState(() => _steps[item.id] = at - 1);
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
                motif: AtchaStateKind.missing,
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
    final first = data.session.items.isEmpty ? null : data.session.items.first;
    final look = RoundLook.of(
      data.session.gameTypeId,
      mode: data.session.mode,
      format: first?.format,
    );

    final Widget body;
    switch (phase!) {
      case SessionPhase.play:
        final item = nextItem(data.session, data.sent)!;
        body = _buildPlay(
          context,
          data,
          item,
          look: look,
          gameTitle: gameTitle,
          myName: myName,
          partnerName: partnerName,
        );
      case SessionPhase.waiting:
        body = RoundWaiting(
          look: look,
          gameTitle: gameTitle,
          partnerName: partnerName,
          total: data.session.items.length,
          partnerDone: data.session.partnerAnsweredCount,
          pending: data.pending.isNotEmpty,
          offline: !online,
          onExit: () => unawaited(Navigator.of(context).maybePop()),
          bottom: AtchaButton.secondary(
            label: l10n.sessionBackToPlay,
            onPressed: () => context.go(Routes.play),
          ),
        );
      case SessionPhase.results:
        body = RoundResults(
          data: data,
          look: look,
          gameTitle: gameTitle,
          myName: myName,
          partnerName: partnerName,
          onRefresh: _controller.refresh,
          onPlayAgain: () =>
              context.pushReplacement(Routes.game(data.session.gameTypeId)),
          onBackToPlay: () => context.go(Routes.play),
          onOpenItem: (id) async {
            await context.push(Routes.answer(id));
            if (mounted) unawaited(_controller.refresh());
          },
        );
    }
    // The turn hand-off: the last card gives way to the sealed deck, the
    // deck to the results.
    return AnimatedSwitcher(
      duration: context.motion.slower,
      switchInCurve: AtchaMotion.emphasizedDecelerate,
      switchOutCurve: AtchaMotion.emphasizedAccelerate,
      child: KeyedSubtree(key: ValueKey(phase), child: body),
    );
  }

  Widget _buildPlay(
    BuildContext context,
    GameRoundData data,
    ActivityItem item, {
    required RoundLook look,
    required String gameTitle,
    required String myName,
    required String partnerName,
  }) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final total = data.session.items.length;
    final answered = answeredByMe(data.session, data.sent);
    final index = answered + 1;
    final steps = roundSteps(look, item);
    final stepIndex = (_steps[item.id] ?? 0).clamp(0, steps.length - 1);
    final step = steps[stepIndex];
    final current = _values[(item.id, step)];
    final valid = AnswerRules.isValid(
      item,
      current == null ? null : AnswerRules.normalize(current),
    );
    final last = stepIndex == steps.length - 1;
    // Quick-fire sends by itself; with a screen reader a button sends.
    final quick =
        look.quickFire &&
        steps.length == 1 &&
        !MediaQuery.accessibleNavigationOf(context);

    final turn = RoundTurn(
      look: look,
      item: item,
      step: step,
      value: current,
      onChanged: (v) => setState(() => _values[(item.id, step)] = v),
      textController: _text(item.id, step),
      myName: myName,
      partnerName: partnerName,
      index: index,
      total: total,
      sealed: stepIndex > 0 ? _values[(item.id, steps[0])] : null,
      onCommit: quick ? () => _advance(look, item) : null,
    );

    final privacy = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          AtchaIcons.lock,
          size: AtchaIcons.scaled(context, AtchaIcons.sizeSmall),
          color: colors.textTertiary,
        ),
        const SizedBox(width: AtchaSpace.sm),
        Flexible(
          child: Text(
            l10n.sessionPrivacy,
            textAlign: TextAlign.center,
            style: type.caption.copyWith(color: colors.textTertiary),
          ),
        ),
      ],
    );

    return RoundStage(
      look: look,
      title: gameTitle,
      back: stepIndex > 0,
      onExit: () => _back(item),
      presence: PartnerPresence(
        partnerName: partnerName,
        done: data.session.partnerAnsweredCount,
        total: total,
      ),
      trailing: RoundOrbit(
        index: index,
        total: total,
        mine: answered,
        partner: data.session.partnerAnsweredCount,
      ),
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!quick) ...[
            AtchaButton.primary(
              label: last ? l10n.sessionSend : l10n.sessionNext,
              onPressed: valid && !_sending.contains(item.id)
                  ? () => _advance(look, item)
                  : null,
            ),
            const SizedBox(height: AtchaSpace.md),
          ],
          privacy,
        ],
      ),
      child: RoundSwitcher(
        child: KeyedSubtree(
          key: ValueKey('${item.id}-${step.name}'),
          child: RoundComposer(turn: turn),
        ),
      ),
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
