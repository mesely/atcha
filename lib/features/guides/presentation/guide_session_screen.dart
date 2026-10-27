import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/analytics/analytics.dart';
import '../../../core/offline/connectivity.dart';
import '../../../core/supabase/failure.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../discuss/presentation/widgets/contextual_conversation.dart';
import '../../discuss/presentation/widgets/result_faces.dart' show ResultFace;
import '../../play/presentation/play_format.dart';
import '../../question/domain/activity_item.dart';
import '../../question/domain/answer_rules.dart';
import '../../question/presentation/answer_controller.dart';
import '../../question/presentation/answer_text.dart';
import '../../question/presentation/widgets/answer_composer.dart';
import '../../saved/data/saved_items_repository.dart';
import '../../session/presentation/avatar_providers.dart';
import '../../session/presentation/session_controller.dart';
import '../domain/guide.dart';
import 'guide_providers.dart';
import 'guide_screen.dart' show stepIcon;

/// How often a waiting guide asks whether the partner has answered.
const guideStatusPollInterval = Duration(seconds: 20);

/// A started guide, one step at a time: read steps typeset on paper,
/// together steps with an optional gentle timer, answer steps sent
/// through the outbox, sealed until both answered, then revealed together
/// with reactions and saving. Progress across steps, and a completion
/// moment at the end.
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

  void _go(int index) {
    setState(() {
      _index = index;
      _value = null;
      _text.clear();
    });
  }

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
      if (async.hasError && !async.isLoading) {
        final failure = mapError(async.error!);
        final notFound = failure == const BackendFailure(BackendCode.notFound);
        return AtchaPage(
          exit: AtchaPageExit.close,
          children: [
            const SizedBox(height: AtchaSpace.x2l),
            if (notFound)
              EmptyState(
                title: l10n.guideNotFoundTitle,
                motif: AtchaStateKind.missing,
                message: l10n.sessionNotFoundBody,
                actionLabel: l10n.guideBackToGuides,
                onAction: () => context.go(Routes.guides),
              )
            else
              ErrorState(
                title: l10n.guideLoadErrorTitle,
                message: failure.message(l10n),
                onRetry: () =>
                    ref.invalidate(guideRunProvider(widget.activityId)),
              ),
          ],
        );
      }
      return const AtchaPage(
        exit: AtchaPageExit.close,
        children: [_SessionSkeleton()],
      );
    }

    final steps = run.steps;
    final index = (_index ??= run.resumeIndex).clamp(0, steps.length);
    final session = ref.watch(sessionProvider).value;
    final partner = session?.partner?.firstName ?? '';
    final partnerName = partner.isEmpty ? l10n.partnerFallbackName : partner;
    final me = session?.me.firstName ?? '';
    final myName = me.isEmpty ? l10n.you : me;
    final last = index >= steps.length - 1;
    final online = ref.watch(isOnlineProvider);

    // Waiting on your partner: poll gently.
    final step = index < steps.length ? steps[index] : null;
    final waiting =
        (step is AnswerStep &&
            run.answered(step) &&
            !(run.itemFor(step)?.status.bothAnswered ?? false)) ||
        (step == null && !run.completed);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _syncPolling(waiting);
    });

    final Widget body;
    final Widget? bottom;
    void next() => _go(index + 1);
    final nextLabel = last ? l10n.guideFinish : l10n.guideNext;

    switch (step) {
      case null:
        body = _Completion(run: run, myName: myName, partnerName: partnerName);
        bottom = Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AtchaButton.primary(
              label: l10n.guideBackToGuides,
              onPressed: () => context.go(Routes.guides),
            ),
            const SizedBox(height: AtchaSpace.sm),
            AtchaButton.tertiary(
              label: l10n.guideBackToPlay,
              expand: true,
              onPressed: () => context.go(Routes.play),
            ),
          ],
        );
      case ReadStep():
        body = _ReadView(step: step);
        bottom = AtchaButton.primary(
          label: nextLabel,
          trailingIcon: AtchaIcons.forward,
          onPressed: next,
        );
      case TogetherStep():
        body = _TogetherView(step: step, key: ValueKey('together-$index'));
        bottom = AtchaButton.primary(
          label: nextLabel,
          trailingIcon: AtchaIcons.forward,
          onPressed: next,
        );
      case AnswerStep():
        final item = run.itemFor(step);
        if (item == null) {
          body = _ReadView(
            step: ReadStep(position: index, body: step.prompt),
          );
          bottom = AtchaButton.primary(label: nextLabel, onPressed: next);
        } else if (!run.answered(step)) {
          final current = _value;
          final valid = AnswerRules.isValid(
            item,
            current == null ? null : AnswerRules.normalize(current),
          );
          body = Column(
            key: ValueKey('compose-${item.id}'),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _StepEyebrow(
                icon: AtchaIcons.lock,
                label: l10n.guideAnswerEyebrow,
                accent: true,
              ),
              const SizedBox(height: AtchaSpace.sm),
              Text(
                l10n.guideAnswerInstruction(partnerName),
                style: context.type.subhead.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
              const SizedBox(height: AtchaSpace.lg),
              Text(
                localized(context, step.prompt),
                style: context.type.title2.copyWith(
                  color: context.colors.textPrimary,
                ),
                textScaler: AtchaType.displayScaler(context),
              ),
              const SizedBox(height: AtchaSpace.lg),
              AnswerComposer(
                item: item,
                value: current,
                textController: _text,
                yourName: myName,
                partnerName: partnerName,
                onChanged: (v) => setState(() => _value = v),
              ),
            ],
          );
          bottom = AtchaButton.primary(
            label: l10n.sessionSend,
            icon: AtchaIcons.send,
            onPressed: valid ? () => _submit(item) : null,
          );
        } else if (!item.status.bothAnswered && !item.status.revealed) {
          body = _Sealed(
            key: ValueKey('sealed-${item.id}'),
            prompt: localized(context, step.prompt),
            partnerName: partnerName,
            myName: myName,
            pending: run.pending.contains(item.id),
            online: online,
          );
          bottom = AtchaButton.primary(
            label: nextLabel,
            trailingIcon: AtchaIcons.forward,
            onPressed: next,
          );
        } else {
          body = _Reveal(
            key: ValueKey('reveal-${item.id}'),
            activityId: widget.activityId,
            itemId: item.id,
            prompt: localized(context, step.prompt),
            myName: myName,
            partnerName: partnerName,
          );
          bottom = AtchaButton.primary(
            label: nextLabel,
            trailingIcon: AtchaIcons.forward,
            onPressed: next,
          );
        }
    }

    return AtchaPage(
      exit: index > 0 ? AtchaPageExit.back : AtchaPageExit.close,
      onExit: index > 0
          ? () => _go(index - 1)
          : () => Navigator.of(context).maybePop(),
      onRefresh: _controller.refresh,
      backdropTint: context.colors.rose,
      actions: [
        if (step != null)
          Semantics(
            label: l10n.guideSessionProgressSemantics(index + 1, steps.length),
            excludeSemantics: true,
            child: Padding(
              padding: const EdgeInsets.only(right: AtchaSpace.sm),
              child: Text(
                l10n.guideSessionProgress(index + 1, steps.length),
                style: context.type.footnote.copyWith(
                  color: context.colors.textTertiary,
                ),
              ),
            ),
          ),
      ],
      bottom: bottom,
      children: [
        _StepProgress(steps: steps, index: index, run: run),
        const SizedBox(height: AtchaSpace.lg),
        Text(
          localized(context, run.session.title),
          style: context.type.title3.copyWith(
            color: context.colors.textPrimary,
          ),
        ),
        if (run.answerTotal > 0) ...[
          const SizedBox(height: AtchaSpace.xxs),
          _PartnerProgress(run: run, partnerName: partnerName),
        ],
        const SizedBox(height: AtchaSpace.xl),
        // The step sits in the middle of the screen's attention: on a tall
        // screen a short step is centred a little above the middle instead
        // of floating at the top over an empty band.
        ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: math.max(0, MediaQuery.sizeOf(context).height - 420),
          ),
          child: Align(
            alignment: const Alignment(0, -0.3),
            child: AnimatedSwitcher(
              duration: context.motion.base,
              switchInCurve: context.motion.curve,
              switchOutCurve: context.motion.curve,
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
              child: KeyedSubtree(key: ValueKey('step-$index'), child: body),
            ),
          ),
        ),
      ],
    );
  }
}

/// Where your partner is, live (the couple pulse refreshes the run):
/// not started, answering (x/y), or done.
class _PartnerProgress extends StatelessWidget {
  const _PartnerProgress({required this.run, required this.partnerName});

  final GuideRun run;
  final String partnerName;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final done = run.partnerAnswered;
    final total = run.answerTotal;
    final text = done == 0
        ? l10n.guidePartnerNotStarted(partnerName)
        : done >= total
        ? l10n.guidePartnerDone(partnerName)
        : l10n.guidePartnerAnswering(partnerName, done, total);
    return Semantics(
      liveRegion: true,
      child: Text(
        text,
        style: context.type.footnote.copyWith(
          color: done >= total
              ? context.colors.rose
              : context.colors.textTertiary,
        ),
      ),
    );
  }
}

/// One segment per step: done steps filled, the current one bright,
/// answer steps in rose.
class _StepProgress extends StatelessWidget {
  const _StepProgress({
    required this.steps,
    required this.index,
    required this.run,
  });

  final List<GuideStep> steps;
  final int index;
  final GuideRun run;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ExcludeSemantics(
      child: Row(
        children: [
          for (final (i, s) in steps.indexed) ...[
            if (i > 0) const SizedBox(width: AtchaSpace.xs),
            Expanded(
              child: AnimatedContainer(
                duration: context.motion.base,
                height: 4,
                decoration: BoxDecoration(
                  borderRadius: AtchaRadius.pillAll,
                  color: i < index
                      ? (s is AnswerStep ? colors.rose : colors.textSecondary)
                      : i == index
                      ? colors.textPrimary
                      : colors.borderSubtle,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StepEyebrow extends StatelessWidget {
  const _StepEyebrow({
    required this.icon,
    required this.label,
    this.accent = false,
  });

  final IconData icon;
  final String label;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final color = accent ? context.colors.rose : context.colors.textSecondary;
    return Row(
      children: [
        Icon(icon, size: AtchaIcons.scaled(context, 16), color: color),
        const SizedBox(width: AtchaSpace.sm),
        Flexible(child: Eyebrow(label, color: color)),
      ],
    );
  }
}

/// A read step: the text on paper, set for reading.
class _ReadView extends StatelessWidget {
  const _ReadView({required this.step});

  final ReadStep step;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _StepEyebrow(icon: stepIcon(step), label: l10n.guideReadEyebrow),
        const SizedBox(height: AtchaSpace.lg),
        PaperCard(
          padding: const EdgeInsets.fromLTRB(
            AtchaSpace.xl,
            AtchaSpace.x2l,
            AtchaSpace.xl,
            AtchaSpace.x2l,
          ),
          child: Builder(
            builder: (context) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  AtchaIcons.quote,
                  size: 28,
                  color: context.colors.roseDeep.withValues(alpha: 0.5),
                ),
                const SizedBox(height: AtchaSpace.md),
                if (step.title case final t?) ...[
                  Text(
                    localized(context, t),
                    style: context.type.title2.copyWith(color: context.ink),
                  ),
                  const SizedBox(height: AtchaSpace.md),
                ],
                Text(
                  localized(context, step.body),
                  style: context.type.quote.copyWith(color: context.ink),
                ),
              ],
            ),
          ),
        ).atchaEntrance(),
      ],
    );
  }
}

/// A together step: what to do or say, and a gentle optional timer.
class _TogetherView extends StatelessWidget {
  const _TogetherView({super.key, required this.step});

  final TogetherStep step;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final type = context.type;
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _StepEyebrow(icon: stepIcon(step), label: l10n.guideTogetherEyebrow),
        const SizedBox(height: AtchaSpace.lg),
        if (step.title case final t?) ...[
          Text(
            localized(context, t),
            style: type.title1.copyWith(color: colors.textPrimary),
            textScaler: AtchaType.displayScaler(context),
          ),
          const SizedBox(height: AtchaSpace.md),
        ],
        Text(
          localized(context, step.body),
          style: type.quote.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: AtchaSpace.x2l),
        if (step.timer case final timer?)
          Center(child: _GentleTimer(total: timer))
        else
          const Center(
            child: AtchaEmptyStateArt(
              AtchaArtwork.conversation,
              maxHeight: 140,
              fallback: AtchaStateMotif(
                AtchaStateKind.success,
                size: AtchaStateMotifSize.state,
              ),
            ),
          ),
      ],
    );
  }
}

/// A suggested duration as an orbit that empties softly. Start, pause,
/// resume; never an alarm.
class _GentleTimer extends StatefulWidget {
  const _GentleTimer({required this.total});

  final Duration total;

  @override
  State<_GentleTimer> createState() => _GentleTimerState();
}

class _GentleTimerState extends State<_GentleTimer> {
  Timer? _ticker;
  late Duration _left = widget.total;
  bool _running = false;

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _toggle() {
    if (_left == Duration.zero) return;
    setState(() => _running = !_running);
    _ticker?.cancel();
    if (_running) {
      unawaited(AtchaHaptics.selection());
      _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        setState(() {
          _left -= const Duration(seconds: 1);
          if (_left <= Duration.zero) {
            _left = Duration.zero;
            _running = false;
            _ticker?.cancel();
            unawaited(AtchaHaptics.success());
          }
        });
      });
    }
  }

  String _format(Duration d) {
    final m = d.inMinutes;
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final done = _left == Duration.zero;
    final started = _left != widget.total;
    final progress = widget.total.inSeconds == 0
        ? 0.0
        : _left.inSeconds / widget.total.inSeconds;
    return Column(
      children: [
        Semantics(
          label: l10n.guideTimerSemantics(_format(_left)),
          excludeSemantics: true,
          liveRegion: done,
          child: ProgressOrbit(
            progress: progress,
            size: 188,
            color: colors.rose,
            center: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // The time is drawn inside the ring: it grows a little
                // with text size (like the hero numeral) and never wraps.
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AtchaSpace.xl,
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      done ? l10n.guideTimerDone : _format(_left),
                      maxLines: 1,
                      textScaler: AtchaType.heroNumeralScaler(context),
                      style:
                          (done ? context.type.headline : context.type.numeral)
                              .copyWith(color: colors.textPrimary),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AtchaSpace.lg),
        if (!done)
          AtchaButton.secondary(
            label: _running
                ? l10n.guideTimerPause
                : started
                ? l10n.guideTimerResume
                : l10n.guideTimerStart,
            icon: _running ? AtchaIcons.pause : AtchaIcons.timer,
            expand: false,
            compact: true,
            onPressed: _toggle,
          ),
      ],
    );
  }
}

/// You answered; your partner hasn't: the answer folded into a sealed
/// paper, the two of you, and whose move it is.
class _Sealed extends ConsumerWidget {
  const _Sealed({
    super.key,
    required this.prompt,
    required this.myName,
    required this.partnerName,
    required this.pending,
    required this.online,
  });

  final String prompt;
  final String myName;
  final String partnerName;
  final bool pending;
  final bool online;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PaperCard(
          stack: 2,
          padding: const EdgeInsets.fromLTRB(
            AtchaSpace.xl,
            AtchaSpace.x2l,
            AtchaSpace.xl,
            AtchaSpace.xl,
          ),
          child: Builder(
            builder: (context) => Column(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colors.roseDeep.withValues(alpha: 0.1),
                  ),
                  child: Icon(
                    AtchaIcons.lockFill,
                    size: 24,
                    color: colors.roseDeep,
                  ),
                ).atchaPop(),
                const SizedBox(height: AtchaSpace.lg),
                Text(
                  l10n.guideSealedTitle,
                  textAlign: TextAlign.center,
                  style: context.type.title3.copyWith(color: context.ink),
                ),
                const SizedBox(height: AtchaSpace.sm),
                Text(
                  prompt,
                  textAlign: TextAlign.center,
                  style: context.type.subhead.copyWith(
                    color: context.inkTertiary,
                  ),
                ),
              ],
            ),
          ),
        ).atchaEntrance(),
        const SizedBox(height: AtchaSpace.x2l),
        Row(
          children: [
            PairedAvatars(
              yourName: myName,
              partnerName: partnerName,
              yourImage: ref.watch(myAvatarImageProvider),
              partnerImage: ref.watch(partnerAvatarImageProvider),
              partnerWaiting: true,
            ),
            const SizedBox(width: AtchaSpace.md),
            Expanded(
              child: Text(
                l10n.guideSealedBody(partnerName),
                style: context.type.subhead.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ),
          ],
        ),
        if (pending) ...[
          const SizedBox(height: AtchaSpace.lg),
          StatusLine(
            kind: online ? StatusKind.sending : StatusKind.offline,
            label: online ? l10n.sessionSending : l10n.sessionQueued,
          ),
        ],
      ],
    );
  }
}

/// Both answered: open together, then both answers side by side, your
/// reactions, and keeping it.
class _Reveal extends ConsumerStatefulWidget {
  const _Reveal({
    super.key,
    required this.activityId,
    required this.itemId,
    required this.prompt,
    required this.myName,
    required this.partnerName,
  });

  /// The journey's own conversation, which opens under every revealed step.
  final String activityId;
  final String itemId;
  final String prompt;
  final String myName;
  final String partnerName;

  @override
  ConsumerState<_Reveal> createState() => _RevealState();
}

class _RevealState extends ConsumerState<_Reveal> {
  bool _busy = false;
  bool? _saved;
  String? _notice;

  AnswerController get _controller =>
      ref.read(answerControllerProvider(widget.itemId).notifier);

  Future<void> _open() async {
    if (_busy) return;
    setState(() => _busy = true);
    final ok = await _controller.reveal();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _notice = ok ? null : context.l10n.failureOffline;
    });
    if (ok) {
      unawaited(AtchaHaptics.success());
      await _controller.revealFinished();
    }
  }

  Future<void> _toggleSave() async {
    final next = !(_saved ?? false);
    setState(() {
      _saved = next;
      _notice = null;
    });
    try {
      await ref
          .read(savedItemsRepositoryProvider)
          .setSaved(widget.itemId, saved: next);
      if (next) {
        unawaited(ref.read(analyticsProvider).track(AnalyticsEvent.itemSaved));
      }
    } on Object catch (e) {
      if (!mounted) return;
      setState(() {
        _saved = !next;
        _notice = mapError(e).message(context.l10n);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final type = context.type;
    final colors = context.colors;
    final async = ref.watch(answerControllerProvider(widget.itemId));
    final data = async.value;
    final myImage = ref.watch(myAvatarImageProvider);
    final partnerImage = ref.watch(partnerAvatarImageProvider);

    if (data == null) {
      return async.hasError
          ? ErrorState(
              compact: true,
              message: mapError(async.error!).message(l10n),
              onRetry: () =>
                  ref.invalidate(answerControllerProvider(widget.itemId)),
            )
          : const Center(child: AtchaSpinner());
    }

    final opened = data.status.myOpened || data.openedHere;
    final mine = data.mine;
    final partner = data.partner;
    if (!opened || mine == null || partner == null || data.revealing) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: PairedAvatars(
              yourName: widget.myName,
              partnerName: widget.partnerName,
              yourImage: myImage,
              partnerImage: partnerImage,
              size: 64,
            ),
          ).atchaBreathe(),
          const SizedBox(height: AtchaSpace.xl),
          Text(
            l10n.guideReadyTitle,
            textAlign: TextAlign.center,
            style: type.title2.copyWith(color: colors.textPrimary),
          ),
          const SizedBox(height: AtchaSpace.sm),
          Text(
            widget.prompt,
            textAlign: TextAlign.center,
            style: type.callout.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: AtchaSpace.sm),
          Text(
            l10n.guideReadyBody,
            textAlign: TextAlign.center,
            style: type.footnote.copyWith(color: colors.textTertiary),
          ),
          const SizedBox(height: AtchaSpace.xl),
          Center(
            child: AtchaButton.secondary(
              label: l10n.guideReveal,
              icon: AtchaIcons.visible,
              expand: false,
              loading: _busy || data.revealing,
              onPressed: _open,
            ),
          ),
          if (_notice != null) ...[
            const SizedBox(height: AtchaSpace.md),
            Text(
              _notice!,
              textAlign: TextAlign.center,
              style: type.caption.copyWith(color: colors.textSecondary),
            ),
          ],
        ],
      );
    }

    final item = data.item;
    String quote(AnswerValue v, {required bool me}) => answerText(
      context,
      item,
      v,
      answererName: me ? widget.myName : widget.partnerName,
      otherName: me ? widget.partnerName : widget.myName,
    );
    final saved = _saved ?? false;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.prompt,
          style: type.title3.copyWith(color: colors.textPrimary),
        ),
        const SizedBox(height: AtchaSpace.xl),
        _AnswerPaper(
          name: widget.myName,
          image: myImage,
          role: AvatarRole.you,
          text: quote(mine.value, me: true),
        ).atchaEntrance(),
        const SizedBox(height: AtchaSpace.md),
        _AnswerPaper(
          name: widget.partnerName,
          image: partnerImage,
          role: AvatarRole.partner,
          text: quote(partner.value, me: false),
        ).atchaEntrance(index: 1),
        const SizedBox(height: AtchaSpace.xl),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: AtchaButton.tertiary(
            label: saved ? l10n.guideSaved : l10n.guideSave,
            icon: saved ? AtchaIcons.saved : AtchaIcons.save,
            haptic: AtchaHaptic.selection,
            onPressed: _toggleSave,
          ),
        ),
        if (_notice != null)
          Text(
            _notice!,
            style: type.caption.copyWith(color: colors.textSecondary),
          ),
        // The result is also where you talk about it: the journey's
        // conversation, or (until you have answered every step) a quiet
        // line saying when it opens.
        const SizedBox(height: AtchaSpace.xl),
        ContextualConversation(
          activityId: widget.activityId,
          waitingNote: l10n.convoGuideLater,
        ),
      ],
    );
  }
}

/// One answer on paper, its author's avatar at the corner.
class _AnswerPaper extends StatelessWidget {
  const _AnswerPaper({
    required this.name,
    required this.image,
    required this.role,
    required this.text,
  });

  final String name;
  final ImageProvider? image;
  final AvatarRole role;
  final String text;

  @override
  Widget build(BuildContext context) {
    return PaperCard(
      padding: const EdgeInsets.all(AtchaSpace.lg + 2),
      child: Builder(
        builder: (context) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Avatar(
              initial: name,
              image: image,
              role: role,
              size: ResultFace.voice,
            ),
            const SizedBox(width: AtchaSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: context.type.footnote.copyWith(
                      color: role == AvatarRole.partner
                          ? context.colors.roseDeep
                          : context.inkTertiary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AtchaSpace.xxs),
                  Text(
                    text,
                    style: context.type.quote.copyWith(color: context.ink),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The end: together, a short celebration; otherwise, your part is done
/// and your partner's progress.
class _Completion extends ConsumerWidget {
  const _Completion({
    required this.run,
    required this.myName,
    required this.partnerName,
  });

  final GuideRun run;
  final String myName;
  final String partnerName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final type = context.type;
    final colors = context.colors;
    final avatars = PairedAvatars(
      yourName: myName,
      partnerName: partnerName,
      yourImage: ref.watch(myAvatarImageProvider),
      partnerImage: ref.watch(partnerAvatarImageProvider),
      size: 56,
      partnerWaiting: !run.completed,
    );
    if (run.completed) {
      return Column(
        children: [
          const SizedBox(height: AtchaSpace.lg),
          const AtchaArt(AtchaArtwork.conversation, maxHeight: 88),
          const SizedBox(height: AtchaSpace.lg),
          avatars,
          const SizedBox(height: AtchaSpace.xl),
          Semantics(
            header: true,
            liveRegion: true,
            child: Text(
              l10n.guideDoneTitle,
              textAlign: TextAlign.center,
              style: type.momentSmall.copyWith(color: colors.textPrimary),
            ),
          ),
          const SizedBox(height: AtchaSpace.md),
          Text(
            l10n.guideDoneBody(run.revealedCount),
            textAlign: TextAlign.center,
            style: type.callout.copyWith(color: colors.textSecondary),
          ),
        ],
      );
    }
    return Column(
      children: [
        const SizedBox(height: AtchaSpace.x2l),
        avatars,
        const SizedBox(height: AtchaSpace.xl),
        Text(
          l10n.guideWaitingTitle,
          textAlign: TextAlign.center,
          style: type.title1.copyWith(color: colors.textPrimary),
        ),
        const SizedBox(height: AtchaSpace.md),
        Text(
          l10n.guideWaitingBody(partnerName),
          textAlign: TextAlign.center,
          style: type.callout.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: AtchaSpace.xl),
        Text(
          l10n.guidePartnerProgress(
            partnerName,
            run.partnerAnswered,
            run.answerTotal,
          ),
          style: type.subhead.copyWith(color: colors.rose),
        ),
        const SizedBox(height: AtchaSpace.x2l),
        GlassSurface(
          padding: const EdgeInsets.all(AtchaSpace.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.guideAnswersTitle,
                style: type.headline.copyWith(color: colors.textPrimary),
              ),
              for (final step in run.steps.whereType<AnswerStep>())
                if (run.itemFor(step) case final item?) ...[
                  const SizedBox(height: AtchaSpace.md),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          localized(context, step.prompt),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: type.subhead.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                      const SizedBox(width: AtchaSpace.md),
                      _Dot(filled: run.answered(step), color: colors.you),
                      const SizedBox(width: AtchaSpace.xs),
                      _Dot(
                        filled: item.status.partnerAnswered,
                        color: colors.partner,
                      ),
                    ],
                  ),
                ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Answered (filled) or not yet (ring), in the person's color.
class _Dot extends StatelessWidget {
  const _Dot({required this.filled, required this.color});

  final bool filled;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AtchaSpace.xs),
    child: Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: filled ? color : null,
        border: Border.all(color: color, width: 1.5),
      ),
    ),
  );
}

class _SessionSkeleton extends StatelessWidget {
  const _SessionSkeleton();

  @override
  Widget build(BuildContext context) {
    return Skeleton(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SkeletonBox(height: 4),
          const SizedBox(height: AtchaSpace.x2l),
          const SkeletonBox(width: 120, height: 12),
          const SizedBox(height: AtchaSpace.lg),
          const SkeletonBox(height: 220, radius: AtchaRadius.lgAll),
          const SizedBox(height: AtchaSpace.xl),
          SkeletonBox.lines(2),
        ],
      ),
    );
  }
}
