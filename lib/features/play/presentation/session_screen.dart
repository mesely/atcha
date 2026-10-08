import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/analytics/analytics.dart';
import '../../../core/offline/connectivity.dart';
import '../../../core/supabase/failure.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../discuss/presentation/discussion_screen.dart';
import '../../question/domain/activity_item.dart';
import '../../question/domain/answer_rules.dart';
import '../../session/presentation/session_controller.dart';
import '../data/play_repository.dart';
import '../domain/game_session.dart';
import 'play_format.dart';
import 'play_providers.dart';
import 'widgets/rounds/round_composer.dart';
import 'widgets/rounds/round_look.dart';
import 'widgets/rounds/round_stage.dart';
import 'widgets/rounds/round_turn.dart';
import 'widgets/rounds/round_waiting.dart';

/// How often a round with answers still on their way re-checks.
const roundStatusPollInterval = Duration(seconds: 20);

/// A round of five: one screen, one item after another (each family in its
/// own grammar), a light `2/5` in the corner. Once your answers are in, the
/// same screen becomes the round's result: both answers side by side (your
/// partner's as they arrive), reactions and your conversation about it.
/// Answers go through the outbox, so the round moves on offline and
/// nothing picked is lost.
class SessionScreen extends ConsumerStatefulWidget {
  const SessionScreen({super.key, required this.activityId});

  final String activityId;

  @override
  ConsumerState<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends ConsumerState<SessionScreen> {
  // Everything typed or picked is kept per item, so the next card never
  // starts with the last one's choice, even for a frame.
  final _values = <String, AnswerValue?>{};
  final _texts = <String, TextEditingController>{};
  final _sending = <String>{};

  Timer? _poll;
  Timer? _advance;
  int? _position;
  bool _finished = false;
  bool _finishing = false;
  final _skipped = <String>{};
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
    _advance?.cancel();
    _poll?.cancel();
    _lifecycle.dispose();
    for (final t in _texts.values) {
      t.dispose();
    }
    super.dispose();
  }

  /// Polls only while your own answers are still on their way; after that
  /// the result screen follows the partner itself.
  void _syncPolling(bool waitingForDelivery) {
    if (waitingForDelivery && _poll == null) {
      _poll = Timer.periodic(
        roundStatusPollInterval,
        (_) => unawaited(_controller.refresh()),
      );
    } else if (!waitingForDelivery && _poll != null) {
      _poll!.cancel();
      _poll = null;
    }
  }

  TextEditingController _text(String itemId) =>
      _texts.putIfAbsent(itemId, TextEditingController.new);

  Future<void> _send(ActivityItem item) async {
    final value = _values[item.id];
    if (value == null || _sending.contains(item.id)) return;
    setState(() => _sending.add(item.id));
    try {
      await _controller.submit(item, AnswerRules.normalize(value));
      _skipped.remove(item.id);
      unawaited(
        ref
            .read(analyticsProvider)
            .track(
              AnalyticsEvent.roundItemAnswered,
              props: {AnalyticsProp.format: item.format.name},
            ),
      );
      if (mounted) await _next();
    } on Object catch (e) {
      if (mounted) {
        Toast.show(
          context,
          mapError(e).message(context.l10n),
          kind: ToastKind.error,
        );
      }
    } finally {
      if (mounted) setState(() => _sending.remove(item.id));
    }
  }

  void _pick(ActivityItem item, AnswerValue? value) {
    if (_sending.contains(item.id) || item.status.revealed) return;
    _advance?.cancel();
    setState(() => _values[item.id] = value);
    if (item.format != AnswerFormat.text && value != null) {
      _advance = Timer(const Duration(milliseconds: 230), () {
        if (mounted) unawaited(_send(item));
      });
    }
  }

  Future<void> _next({bool skipped = false}) async {
    _advance?.cancel();
    final data = ref.read(gameRoundProvider(widget.activityId)).value;
    if (data == null || _finishing) return;
    final pos = _position ?? 0;
    if (skipped &&
        !data.session.items[pos].status.myAnswered &&
        !data.sent.contains(data.session.items[pos].id)) {
      _skipped.add(data.session.items[pos].id);
      unawaited(
        ref.read(analyticsProvider).track(AnalyticsEvent.roundItemSkipped),
      );
    }
    if (pos < data.session.items.length - 1) {
      setState(() => _position = pos + 1);
      return;
    }
    final unanswered = data.session.items
        .where((i) => !i.status.myAnswered && !data.sent.contains(i.id))
        .map((i) => i.id)
        .toList();
    if (unanswered.isNotEmpty) {
      final yes = await showAtchaConfirm(
        context,
        title: context.l10n.roundSkippedTitle,
        message: context.l10n.roundSkippedBody(unanswered.length),
        confirmLabel: context.l10n.roundFinish,
        cancelLabel: context.l10n.roundReturn,
      );
      if (!mounted) return;
      if (!yes) {
        setState(
          () => _position = data.session.items.indexWhere(
            (i) => unanswered.contains(i.id),
          ),
        );
        return;
      }
      setState(() => _finishing = true);
      try {
        await ref
            .read(playRepositoryProvider)
            .skipItems(widget.activityId, unanswered);
      } catch (e) {
        if (mounted) {
          Toast.show(
            context,
            mapError(e).message(context.l10n),
            kind: ToastKind.error,
          );
        }
        return;
      } finally {
        if (mounted) setState(() => _finishing = false);
      }
    }
    if (mounted) {
      unawaited(
        ref.read(analyticsProvider).track(AnalyticsEvent.roundCompleted),
      );
      setState(() => _finished = true);
    }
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
    final delivering =
        phase != null && phase != SessionPhase.play && data!.pending.isNotEmpty;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _syncPolling(delivering);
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
                actionLabel: l10n.commonDone,
                onAction: () => context.go(Routes.today),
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

    if (_position == null && phase == SessionPhase.play) {
      _position = data.session.items.indexOf(
        nextItem(data.session, data.sent)!,
      );
    }
    final Widget body;
    if (!_finished && _position != null) {
      final item = data.session.items[_position!];
      _values.putIfAbsent(item.id, () => data.mine(item.id)?.value);
      final stored = _values[item.id];
      if (item.format == AnswerFormat.text &&
          _text(item.id).text.isEmpty &&
          stored is TextAnswer) {
        _text(item.id).text = stored.text;
      }
      body = _buildPlay(
        context,
        data,
        item,
        look: look,
        gameTitle: gameTitle,
        myName: myName,
        partnerName: partnerName,
      );
    } else if (delivering) {
      // Your last answers are still on their way: the result opens once
      // the server has them all.
      body = RoundWaiting(
        look: look,
        gameTitle: gameTitle,
        partnerName: partnerName,
        total: data.session.items.length,
        partnerDone: data.session.partnerAnsweredCount,
        pending: true,
        offline: !online,
        onExit: () => unawaited(Navigator.of(context).maybePop()),
        bottom: AtchaButton.secondary(
          label: l10n.commonDone,
          onPressed: () => unawaited(Navigator.of(context).maybePop()),
        ),
      );
    } else {
      body = DiscussionScreen(activityId: widget.activityId);
    }
    // The hand-off from the last card to the result: a short cross-fade.
    return AnimatedSwitcher(
      duration: context.motion.base,
      switchInCurve: AtchaMotion.emphasizedDecelerate,
      switchOutCurve: AtchaMotion.emphasizedAccelerate,
      child: KeyedSubtree(
        key: ValueKey(
          !_finished && _position != null
              ? 'play'
              : (delivering ? 'wait' : 'done'),
        ),
        child: body,
      ),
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
    final index = (_position ?? answered) + 1;
    final current = _values[item.id];
    final valid = AnswerRules.isValid(
      item,
      current == null ? null : AnswerRules.normalize(current),
    );
    final last = index == total;
    // Quick-fire sends by itself; with a screen reader a button sends.
    final quick = item.format != AnswerFormat.text;

    final turn = RoundTurn(
      look: look,
      item: item,
      value: current,
      onChanged: (v) => _pick(item, v),
      textController: _text(item.id),
      myName: myName,
      partnerName: partnerName,
      index: index,
      total: total,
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
      onExit: () => unawaited(Navigator.of(context).maybePop()),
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
                  ? () => _send(item)
                  : null,
            ),
            const SizedBox(height: AtchaSpace.md),
          ],
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              AtchaButton.tertiary(
                label: l10n.roundPrevious,
                onPressed: index > 1 && _sending.isEmpty
                    ? () {
                        _advance?.cancel();
                        setState(() => _position = index - 2);
                      }
                    : null,
              ),
              AtchaButton.tertiary(
                label: last ? l10n.roundFinish : l10n.roundSkip,
                loading: _finishing,
                onPressed: _finishing || _sending.isNotEmpty
                    ? null
                    : () => _next(skipped: true),
              ),
            ],
          ),
          privacy,
        ],
      ),
      child: RoundSwitcher(
        child: KeyedSubtree(
          key: ValueKey(item.id),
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
          const SkeletonBox(height: 26),
          const SizedBox(height: AtchaSpace.sm),
          const SkeletonBox(width: 220, height: 26),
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
