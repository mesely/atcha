import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/offline/connectivity.dart';
import '../../../core/supabase/failure.dart';
import '../../../design/design.dart';
import '../../celebration/celebration.dart';
import '../../play/presentation/play_format.dart';
import '../../question/domain/activity_item.dart';
import '../../question/domain/answer_rules.dart';
import '../../question/presentation/widgets/answer_composer.dart';
import '../../session/presentation/session_controller.dart';
import '../domain/guide.dart';
import 'guide_providers.dart';
import 'guide_stages.dart';
import 'journey_bits.dart';
import 'journey_frame.dart';

/// How often a waiting journey asks whether the other one has written.
const guideStatusPollInterval = Duration(seconds: 20);

/// A started journey as a small adventure: the setup on a taped card, the
/// part the two of you say out loud with the phone put down, your thoughts on
/// what the other said (sent through the outbox), a warm wait for theirs and
/// then both side by side. An answer you gave is behind you: the player
/// never stops on it again.
class GuideSessionScreen extends ConsumerStatefulWidget {
  const GuideSessionScreen({super.key, required this.activityId});

  final String activityId;

  @override
  ConsumerState<GuideSessionScreen> createState() => _GuideSessionState();
}

class _GuideSessionState extends ConsumerState<GuideSessionScreen> {
  final _text = TextEditingController();
  int? _index;
  AnswerValue? _value;
  Timer? _poll;
  bool _celebrated = false;
  late final AppLifecycleListener _lifecycle;

  GuideRunController get _controller =>
      ref.read(guideRunProvider(widget.activityId).notifier);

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
    super.dispose();
  }

  void _syncPolling(bool waiting) {
    if (waiting && _poll == null) {
      _poll = Timer.periodic(
        guideStatusPollInterval,
        (_) => unawaited(_controller.refresh()),
      );
    } else if (!waiting && _poll != null) {
      _poll!.cancel();
      _poll = null;
    }
  }

  /// Whether the player stops at [i]: every step but an answer you already
  /// gave (or one the session has no item for); the end always.
  bool _stops(GuideRun run, int i) =>
      i >= run.steps.length ||
      switch (run.steps[i]) {
        final AnswerStep s => run.itemFor(s) != null && !run.answered(s),
        _ => true,
      };

  int _after(GuideRun run, int i) {
    var j = i + 1;
    while (!_stops(run, j)) {
      j++;
    }
    return j;
  }

  int? _before(GuideRun run, int i) {
    for (var j = i - 1; j >= 0; j--) {
      if (_stops(run, j)) return j;
    }
    return null;
  }

  void _go(int index) => setState(() {
    _index = index;
    _value = null;
    _text.clear();
  });

  Future<void> _submit(ActivityItem item) async {
    final value = _value;
    if (value == null) return;
    unawaited(AtchaHaptics.light());
    setState(() {
      _value = null;
      _text.clear();
    });
    await _controller.submit(item, value);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final async = ref.watch(guideRunProvider(widget.activityId));
    final run = async.value;

    if (run == null) {
      void leave() => leaveJourney(context);
      if (async.hasError && !async.isLoading) {
        final failure = mapError(async.error!);
        return JourneyFrame(
          onClose: leave,
          children: [
            if (failure == const BackendFailure(BackendCode.notFound))
              JourneyNote(
                title: l10n.guideNotFoundTitle,
                message: l10n.sessionNotFoundBody,
                actionLabel: l10n.guideLeave,
                onAction: leave,
              )
            else
              Padding(
                padding: const EdgeInsets.only(top: 32),
                child: ErrorState(
                  title: l10n.guideLoadErrorTitle,
                  message: failure.message(l10n),
                  onRetry: () =>
                      ref.invalidate(guideRunProvider(widget.activityId)),
                ),
              ),
          ],
        );
      }
      return JourneyFrame(onClose: leave, children: const [_SessionSkeleton()]);
    }

    final steps = run.steps;
    var index = _index ?? run.resumeIndex;
    // An answer refused for good is yours to give again; one given meanwhile
    // (here or on the other phone) is passed.
    if (index >= steps.length && !run.allMineAnswered) index = run.resumeIndex;
    while (!_stops(run, index)) {
      index++;
    }
    _index = index;

    final session = ref.watch(sessionProvider).value;
    final partner = session?.partner?.firstName ?? '';
    final partnerName = partner.isEmpty ? l10n.partnerFallbackName : partner;
    final me = session?.me.firstName ?? '';
    final myName = me.isEmpty ? l10n.you : me;
    final (object, hue) = journeyObject(run.session.category, run.session.art);
    final step = index < steps.length ? steps[index] : null;
    void leave() => leaveJourney(
      context,
      today: run.session.session.dailySlot == 'journey',
    );

    final waiting = step == null && !run.completed;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _syncPolling(waiting);
    });
    // Both sides are open and you are looking at them: a party, once.
    if (step == null && run.completed && !_celebrated) {
      _celebrated = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        unawaited(
          celebrateStreak(context, ref, key: 'guide:${widget.activityId}'),
        );
      });
    }

    void next() => _go(_after(run, index));
    final Widget body;
    final Widget bottom;
    // The talk and the answers side by side stand in the upper part of the
    // room; the short pages (the setup, a question, the wait) sit in its
    // middle, between the progress and the action.
    var center = false;
    switch (step) {
      case null when run.completed:
        body = RevealStage(
          answers: [
            for (final s in steps.whereType<AnswerStep>())
              if (run.itemFor(s) case final item?) (s, item),
          ],
          myName: myName,
          partnerName: partnerName,
        );
        bottom = AtButton(
          label: l10n.commonClose,
          kind: AtButtonKind.canvas,
          onPressed: leave,
        );
      case null:
        center = true;
        body = WaitingStage(
          partnerName: partnerName,
          hue: hue,
          pending: run.pending.isNotEmpty,
          online: ref.watch(isOnlineProvider),
        );
        bottom = AtButton(
          label: l10n.commonDone,
          kind: AtButtonKind.canvas,
          onPressed: leave,
        );
      case ReadStep():
        center = true;
        body = SetupCard(step: step, hue: hue, object: object);
        bottom = AtButton(
          label: l10n.guideSetupReady,
          kind: AtButtonKind.canvas,
          onPressed: next,
        );
      case TogetherStep():
        body = TalkStage(
          step: step,
          hue: hue,
          myName: myName,
          partnerName: partnerName,
        );
        bottom = AtButton(
          label: l10n.guideTalkDone,
          kind: AtButtonKind.canvas,
          icon: AtIcons.check,
          onPressed: next,
        );
      case AnswerStep():
        // A stop: the session has its item.
        final item = run.itemFor(step)!;
        final current = _value;
        center = true;
        final valid = AnswerRules.isValid(
          item,
          current == null ? null : AnswerRules.normalize(current),
        );
        body = ReflectionStage(
          prompt: localized(context, step.prompt),
          partnerName: partnerName,
          partnerAnswered: item.status.partnerAnswered,
          composer: item.hearts
              ? HeartsPick(
                  item: item,
                  value: current,
                  onChanged: (v) => setState(() => _value = v),
                )
              : AnswerComposer(
                  item: item,
                  value: current,
                  textController: _text,
                  yourName: myName,
                  partnerName: partnerName,
                  onChanged: (v) => setState(() => _value = v),
                ),
        );
        bottom = AtButton(
          label: l10n.sessionSend,
          kind: AtButtonKind.canvas,
          onPressed: valid ? () => _submit(item) : null,
        );
    }

    // Back walks to the step before (none on the first, the wait or the
    // answers); the close on the right leaves for where it was opened.
    final before = step == null ? null : _before(run, index);
    return JourneyFrame(
      onBack: before == null ? null : () => _go(before),
      onClose: leave,
      onRefresh: _controller.refresh,
      title: localized(context, run.session.title),
      steps: steps.length,
      filled: step == null ? steps.length : index + 1,
      hue: hue,
      stepsLabel: step == null
          ? null
          : l10n.guideSessionProgressSemantics(index + 1, steps.length),
      bottom: bottom,
      center: center,
      children: [
        AnimatedSwitcher(
          duration: context.motion.base,
          switchInCurve: context.motion.curve,
          switchOutCurve: context.motion.curve,
          layoutBuilder: (current, previous) => Stack(
            alignment: Alignment.topCenter,
            children: [...previous, ?current],
          ),
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween(
                begin: const Offset(0.04, 0),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          ),
          child: KeyedSubtree(
            key: ValueKey('step-$index'),
            child: SizedBox(width: double.infinity, child: body),
          ),
        ),
      ],
    );
  }
}

class _SessionSkeleton extends StatelessWidget {
  const _SessionSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Skeleton(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: 22),
          SkeletonBox(width: 120, height: 12),
          SizedBox(height: 18),
          SkeletonBox(
            height: 220,
            radius: BorderRadius.all(Radius.circular(22)),
          ),
          SizedBox(height: 28),
          SkeletonBox(height: 12),
          SizedBox(height: 10),
          SkeletonBox(width: 180, height: 12),
        ],
      ),
    );
  }
}
