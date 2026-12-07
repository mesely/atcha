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
import '../../capsule/capsule_nudge.dart';
import '../../celebration/celebration.dart';
import '../../discuss/domain/discussion.dart';
import '../../discuss/presentation/discussion_providers.dart';
import '../../discuss/presentation/widgets/conversation_scope.dart';
import '../../play/presentation/hub/atolye_looks.dart';
import '../../play/presentation/hub/paper_bits.dart';
import '../../play/presentation/play_format.dart';
import '../../question/domain/activity_item.dart';
import '../../question/domain/answer_rules.dart';
import '../../question/presentation/answer_controller.dart';
import '../../question/presentation/answer_text.dart';
import '../../question/presentation/widgets/answer_composer.dart';
import '../../question/presentation/widgets/queued_pill.dart';
import '../../question/presentation/widgets/reveal_reactions.dart';
import '../../question/presentation/widgets/save_toggle.dart';
import '../../question/presentation/widgets/why_this_question.dart';
import '../../saved/data/saved_items_repository.dart';
import '../../session/presentation/avatar_providers.dart';
import '../../session/presentation/session_controller.dart';
import '../domain/guide.dart';
import 'guide_providers.dart';
import 'journey_bits.dart';
import 'journey_frame.dart';

/// How often a waiting guide asks whether the partner has answered.
const guideStatusPollInterval = Duration(seconds: 20);

/// You and your partner in the journey's colours: warm saffron and cool çini,
/// two tones that read apart without leaning on either's gender.
const _meHue = AtHue.saffron;
const _partnerHue = AtHue.cini;

/// A started guide, one step at a time: read steps typeset on a taped paper,
/// together steps with an optional gentle timer, answer steps sent through the
/// outbox, sealed until both answered, then revealed together with saving and
/// the journey's conversation under them. Thin segments of progress across
/// the steps, and a completion moment at the end.
class GuideSessionScreen extends ConsumerStatefulWidget {
  const GuideSessionScreen({super.key, required this.activityId});

  final String activityId;

  @override
  ConsumerState<GuideSessionScreen> createState() => _GuideSessionState();
}

class _GuideSessionState extends ConsumerState<GuideSessionScreen> {
  final _text = TextEditingController();

  /// The docked message field, so the speech bubble under an opened answer
  /// can put the cursor in it.
  final _talkScope = FocusScopeNode(debugLabel: 'journey-composer');
  int? _index;
  AnswerValue? _value;
  Timer? _poll;
  bool _celebrated = false;
  late final AppLifecycleListener _lifecycle;

  /// Revealed answers kept in your shared history (the bookmark in the bar),
  /// by item, as confirmed here; and the last failure to keep one, in words.
  final _saved = <String, bool>{};
  String? _saveNotice;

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
    _talkScope.dispose();
    super.dispose();
  }

  Future<void> _toggleReaction(String emoji, {required bool on}) async {
    setState(() => _saveNotice = null);
    try {
      await ref
          .read(discussionProvider(widget.activityId).notifier)
          .toggleReaction(emoji, on: on);
    } on Object catch (e) {
      if (mounted) {
        setState(() => _saveNotice = mapError(e).message(context.l10n));
      }
    }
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

  Future<void> _toggleSave(String itemId) async {
    final next = !(_saved[itemId] ?? false);
    setState(() {
      _saved[itemId] = next;
      _saveNotice = null;
    });
    try {
      await ref
          .read(savedItemsRepositoryProvider)
          .setSaved(itemId, saved: next);
      if (next) {
        unawaited(ref.read(analyticsProvider).track(AnalyticsEvent.itemSaved));
      }
    } on Object catch (e) {
      if (!mounted) return;
      setState(() {
        _saved[itemId] = !next;
        _saveNotice = mapError(e).message(context.l10n);
      });
    }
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
        return JourneyFrame(
          close: true,
          children: [
            if (notFound)
              JourneyNote(
                title: l10n.guideNotFoundTitle,
                message: l10n.sessionNotFoundBody,
                actionLabel: l10n.guideBackToGuides,
                onAction: () => context.go(Routes.guides),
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
      return const JourneyFrame(close: true, children: [_SessionSkeleton()]);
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
    final hue = journeyLook(run.session.category).$2;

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
    // The journey is done and you are on its last page: a party, once.
    if (step == null && run.completed && !_celebrated) {
      _celebrated = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        unawaited(
          celebrateStreak(context, ref, key: 'guide:${widget.activityId}'),
        );
      });
    }

    Widget body;
    Widget? bottom;
    var pause = false;
    // A revealed question: its conversation is held around the whole page,
    // the thread under the answers and the field docked over "Devam".
    ActivityItem? revealed;
    void next() => _go(index + 1);
    final nextLabel = last ? l10n.guideFinish : l10n.guideNext;
    Widget nextButton() =>
        AtButton(label: nextLabel, kind: AtButtonKind.canvas, onPressed: next);

    switch (step) {
      case null:
        // Finished together, the capsule's paper holds the one filled
        // button; the way back is an outline under it. The close button
        // leaves the journey for where it was opened: no second way out.
        final ways = AtButton(
          label: l10n.guideBackToGuides,
          kind: run.completed ? AtButtonKind.ghost : AtButtonKind.canvas,
          onPressed: () => context.go(Routes.guides),
        );
        body = _Completion(
          run: run,
          myName: myName,
          partnerName: partnerName,
          hue: hue,
          ways: run.completed ? ways : null,
        );
        // Together, the ways out follow the capsule on the page instead of
        // pinning over it.
        bottom = run.completed ? null : ways;
        pause = !run.completed;
      case ReadStep():
        body = _ReadView(step: step, hue: hue);
        bottom = nextButton();
      case TogetherStep():
        body = _TogetherView(
          step: step,
          hue: hue,
          love: journeyScene(run.session.category),
          key: ValueKey('together-$index'),
        );
        bottom = nextButton();
      case AnswerStep():
        final item = run.itemFor(step);
        if (item == null) {
          body = _ReadView(
            step: ReadStep(position: index, body: step.prompt),
            hue: hue,
          );
          bottom = nextButton();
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
              AtEyebrow(l10n.guideAnswerEyebrow),
              const SizedBox(height: 8),
              Text(
                localized(context, step.prompt),
                style: AtType.h3.copyWith(
                  color: context.at.ivory,
                  fontSize: 27,
                  height: 33 / 27,
                ),
                textScaler: AtchaType.displayScaler(context),
              ),
              const SizedBox(height: 20),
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
          bottom = AtButton(
            label: l10n.sessionSend,
            kind: AtButtonKind.canvas,
            onPressed: valid ? () => _submit(item) : null,
          );
        } else if (!item.status.bothAnswered && !item.status.revealed) {
          body = _Sealed(
            key: ValueKey('sealed-${item.id}'),
            prompt: localized(context, step.prompt),
            partnerName: partnerName,
            myName: myName,
            hue: hue,
            pending: run.pending.contains(item.id),
            online: online,
          );
          bottom = nextButton();
          pause = true;
        } else {
          revealed = item;
          body = const SizedBox.shrink();
          bottom = nextButton();
        }
    }

    Widget frame({Widget? trailing}) => JourneyFrame(
      // On the completion page "back" would walk you back through the steps
      // you just finished: it leaves the journey instead, back to where it
      // was opened (Bugün's journey step), else to Keşfet.
      close: index == 0 || step == null,
      onExit: step == null
          ? () => context.canPop() ? context.pop() : context.go(Routes.play)
          : index > 0
          ? () => _go(index - 1)
          : () => Navigator.of(context).maybePop(),
      onRefresh: _controller.refresh,
      title: localized(context, run.session.title),
      trailing: trailing,
      notice: _saveNotice,
      steps: steps.length,
      filled: step == null ? steps.length : index + 1,
      hue: hue,
      stepsLabel: step == null
          ? null
          : l10n.guideSessionProgressSemantics(index + 1, steps.length),
      bottom: bottom,
      // A pause (sealed, or your part done) and the finished journey are
      // short pages: they sit in the middle of the room rather than under
      // the bar.
      center: pause || (step == null && run.completed),
      children: [
        // News only: your partner has answered the question in front of
        // you. Where they are otherwise is not narrated.
        if (step is AnswerStep &&
            !run.answered(step) &&
            (run.itemFor(step)?.status.partnerAnswered ?? false)) ...[
          _PartnerAnswered(partnerName: partnerName),
          const SizedBox(height: 18),
        ] else
          const SizedBox(height: 4),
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

    final item = revealed;
    if (item == null || step is! AnswerStep) return frame();
    final prompt = localized(context, step.prompt);
    final typing = MediaQuery.viewInsetsOf(context).bottom > 0;
    return ConversationScope(
      activityId: widget.activityId,
      builder: (context, parts) {
        final data = ref.watch(answerControllerProvider(item.id)).value;
        final open =
            data != null &&
            (data.status.myOpened || data.openedHere) &&
            data.mine != null &&
            data.partner != null &&
            !data.revealing;
        final detail = ref.watch(discussionProvider(widget.activityId)).value;
        final hasThread = detail?.messages.isNotEmpty ?? false;
        final field = open ? parts.composer : null;
        final composer = field == null
            ? null
            : FocusScope(node: _talkScope, child: field);
        final partnerId = session?.partner?.id;
        body = _Reveal(
          key: ValueKey('reveal-${item.id}'),
          itemId: item.id,
          activityId: widget.activityId,
          prompt: prompt,
          myName: myName,
          partnerName: partnerName,
          hue: hue,
          thread: open && hasThread ? parts.thread : null,
          // Once you can talk about it, the answers take a reaction and a
          // starter, the same row and chips as an opened question.
          reactions: composer == null
              ? null
              : [
                  for (final r
                      in detail?.summary.reactions ?? const <ReactionSummary>[])
                    AtchaEmojiReaction(
                      emoji: r.emoji,
                      count: r.count,
                      mine: r.mine,
                      partner:
                          partnerId != null && r.userIds.contains(partnerId),
                    ),
                ],
          onToggleReaction: (emoji, on) =>
              unawaited(_toggleReaction(emoji, on: on)),
          onTalk: _talkScope.nextFocus,
          // Until every step is answered the conversation is not open yet:
          // one quiet line says when it is.
          waitingNote: open && detail != null && !detail.canDiscuss
              ? l10n.convoGuideLater
              : null,
        );
        bottom = composer == null
            ? nextButton()
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  composer,
                  // While you type, the field rides above the keyboard
                  // alone.
                  if (!typing) ...[const SizedBox(height: 12), nextButton()],
                ],
              );
        return frame(
          trailing: open
              ? SaveToggle(
                  saved: _saved[item.id] ?? false,
                  compact: true,
                  onPressed: () => unawaited(_toggleSave(item.id)),
                )
              : null,
        );
      },
    );
  }
}

/// Your partner has answered the question in front of you: their face and
/// "{name} cevapladı, sıra sende", one quiet line under the progress.
class _PartnerAnswered extends ConsumerWidget {
  const _PartnerAnswered({required this.partnerName});

  final String partnerName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final at = context.at;
    return Semantics(
      liveRegion: true,
      child: Row(
        children: [
          JourneyFace(
            name: partnerName,
            image: ref.watch(partnerAvatarImageProvider),
            size: 22,
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              context.l10n.todayPartnerWaitingOnYou(partnerName),
              style: AtType.cap.copyWith(color: at.ivory2),
            ),
          ),
        ],
      ),
    );
  }
}

/// A read step: the text on a taped paper, set for reading.
class _ReadView extends StatelessWidget {
  const _ReadView({required this.step, required this.hue});

  final ReadStep step;
  final AtHue hue;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AtEyebrow(l10n.guideReadEyebrow),
        const SizedBox(height: 18),
        AtPaper(
          padding: const EdgeInsets.fromLTRB(24, 26, 24, 30),
          tapes: [AtTapeSpec(hue, left: 28, top: -11, tilt: -4, width: 76)],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AtIcon(AtIcons.quote, size: 22, color: at.ink3),
              const SizedBox(height: 12),
              if (step.title case final t?) ...[
                Text(
                  localized(context, t),
                  style: AtType.h3.copyWith(color: at.ink),
                  textScaler: AtchaType.displayScaler(context),
                ),
                const SizedBox(height: 12),
              ],
              Text(
                localized(context, step.body),
                style: AtType.lead.copyWith(color: at.ink),
                textScaler: AtchaType.displayScaler(context),
              ),
            ],
          ),
        ).atchaEntrance(),
      ],
    );
  }
}

/// A together step: what to do or say, and a gentle optional timer.
class _TogetherView extends StatelessWidget {
  const _TogetherView({
    super.key,
    required this.step,
    required this.hue,
    required this.love,
  });

  final TogetherStep step;
  final AtHue hue;
  final AtchaLove love;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AtEyebrow(l10n.guideTogetherEyebrow),
        const SizedBox(height: 8),
        if (step.title case final t?) ...[
          Text(
            localized(context, t),
            style: AtType.h2.copyWith(color: at.ivory),
            textScaler: AtchaType.displayScaler(context),
          ),
          const SizedBox(height: 12),
        ],
        Text(
          localized(context, step.body),
          style: AtType.lead.copyWith(color: at.ivory2),
          textScaler: AtchaType.displayScaler(context),
        ),
        const SizedBox(height: 28),
        if (step.timer case final timer?)
          Center(
            child: _GentleTimer(total: timer, hue: hue),
          )
        else
          Center(child: JourneyScene(love, height: 168)),
      ],
    );
  }
}

/// A suggested duration as a ring that empties softly, on felt. Start, pause,
/// resume; never an alarm.
class _GentleTimer extends StatefulWidget {
  const _GentleTimer({required this.total, required this.hue});

  final Duration total;
  final AtHue hue;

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
    final at = context.at;
    final tone = at.hue(widget.hue);
    final done = _left == Duration.zero;
    final started = _left != widget.total;
    final progress = widget.total.inSeconds == 0
        ? 0.0
        : _left.inSeconds / widget.total.inSeconds;
    return AtFelt(
      radius: 30,
      padding: const EdgeInsets.fromLTRB(28, 28, 28, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            label: l10n.guideTimerSemantics(_format(_left)),
            excludeSemantics: true,
            liveRegion: done,
            child: SizedBox(
              width: 184,
              height: 184,
              child: CustomPaint(
                painter: _RingPainter(
                  progress: progress,
                  track: at.ivory.withValues(alpha: .12),
                  color: tone.ink,
                ),
                child: Center(
                  // The time is drawn inside the ring: it grows a little
                  // with text size and never wraps.
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 26),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        done ? l10n.guideTimerDone : _format(_left),
                        maxLines: 1,
                        textScaler: AtchaType.heroNumeralScaler(context),
                        style: (done ? AtType.h3 : AtType.display).copyWith(
                          color: at.ivory,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (!done) ...[
            const SizedBox(height: 22),
            AtButton(
              label: _running
                  ? l10n.guideTimerPause
                  : started
                  ? l10n.guideTimerResume
                  : l10n.guideTimerStart,
              kind: AtButtonKind.canvas,
              expand: false,
              small: true,
              onPressed: _toggle,
            ),
          ],
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.track,
    required this.color,
  });

  final double progress;
  final Color track;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 8.0;
    final rect = (Offset.zero & size).deflate(stroke / 2);
    canvas.drawArc(
      rect,
      0,
      math.pi * 2,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = track,
    );
    if (progress <= 0) return;
    canvas.drawArc(
      rect,
      -math.pi / 2,
      math.pi * 2 * progress.clamp(0.0, 1.0),
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = stroke
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.color != color || old.track != track;
}

/// The pair's own place for a pause: an arch with the two of them in it and a
/// paper-cut object stuck on its shoulder (the board's `bab-wait`).
class _PauseStage extends StatelessWidget {
  const _PauseStage({
    required this.love,
    required this.hue,
    this.object = 'letter',
    this.height = 236,
    this.inset = 52,
  });

  final AtchaLove love;
  final AtHue hue;
  final String object;
  final double height;

  /// The air on each side of the arch.
  final double inset;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final h = math.min(height, MediaQuery.sizeOf(context).height * .36);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: inset),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          AtStage(
            arch: true,
            height: h,
            wall: at.felt,
            floor: const Color(0x33000000),
            sceneHeightFactor: love.rests ? .6 : .84,
            scene: SizedBox.expand(
              child: Image.asset(
                love.asset,
                fit: BoxFit.contain,
                gaplessPlayback: true,
                excludeFromSemantics: true,
              ),
            ),
          ),
          Positioned(
            right: 16,
            top: 22,
            child: AtSticker(tilt: 8, child: AtObject(object, hue, size: 62)),
          ),
        ],
      ),
    );
  }
}

/// A title in the serif with its accent word in the italic (`<i>…</i>`).
class _Title extends StatelessWidget {
  const _Title(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text.rich(
      atRich(text, AtType.h2.copyWith(color: context.at.ivory)),
      textAlign: TextAlign.center,
      textScaler: AtchaType.displayScaler(context),
    ),
  );
}

/// A short line under a title, centred and narrow.
class _Lead extends StatelessWidget {
  const _Lead(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 300),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: AtType.small.copyWith(color: context.at.ivory2),
      ),
    ),
  );
}

/// You answered; your partner hasn't: the answer folded into a sealed
/// envelope, the two of you, and whose move it is.
class _Sealed extends ConsumerWidget {
  const _Sealed({
    super.key,
    required this.prompt,
    required this.myName,
    required this.partnerName,
    required this.hue,
    required this.pending,
    required this.online,
  });

  final String prompt;
  final String myName;
  final String partnerName;
  final AtHue hue;
  final bool pending;
  final bool online;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final at = context.at;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Title(l10n.guideSealedTitle).atchaEntrance(),
        const SizedBox(height: 24),
        // The pair fills the pause: a larger arch, so the page holds no
        // empty band under the progress.
        _PauseStage(love: AtchaLove.backrest, hue: hue, height: 300, inset: 28),
        const SizedBox(height: 22),
        AtFelt(
          flat: true,
          radius: 18,
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Row(
            children: [
              JourneyFace(
                name: partnerName,
                image: ref.watch(partnerAvatarImageProvider),
                size: 38,
              ),
              const SizedBox(width: 12),
              // Whose move it is, and under it, small, the question waiting
              // for them.
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.guideSealedTurn(
                        turkishCase(partnerName, TurkishCase.locative),
                      ),
                      style: AtType.rowTitle.copyWith(color: at.ivory),
                    ),
                    const SizedBox(height: 2),
                    // The question, quoted: it is theirs to answer now.
                    Text(
                      '“$prompt”',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AtType.cap.copyWith(
                        color: at.ivory2,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              AtIcon(AtIcons.hourglass, size: 22, color: at.ivory3),
            ],
          ),
        ),
        if (pending) ...[
          const SizedBox(height: 16),
          Center(
            child: QueuedPill(
              label: online ? l10n.sessionSending : l10n.answerQueuedOffline,
              offline: !online,
            ),
          ),
        ],
      ],
    );
  }
}

/// Both answered: open together, then both answers side by side and the
/// journey's conversation under them (its field is docked over "Devam", the
/// bookmark that keeps them is in the bar).
class _Reveal extends ConsumerStatefulWidget {
  const _Reveal({
    super.key,
    required this.itemId,
    required this.activityId,
    required this.prompt,
    required this.myName,
    required this.partnerName,
    required this.hue,
    required this.onToggleReaction,
    required this.onTalk,
    this.reactions,
    this.thread,
    this.waitingNote,
  });

  /// The journey's reactions, once its conversation is open; null hides the
  /// reaction row and the starters.
  final List<AtchaEmojiReaction>? reactions;
  final void Function(String emoji, bool on) onToggleReaction;

  /// The speech bubble: put the cursor in the docked field.
  final VoidCallback onTalk;
  final String activityId;

  /// The journey's own conversation under the answers, once it has messages.
  final Widget? thread;

  /// Said in place of the conversation while it is not open yet.
  final String? waitingNote;
  final String itemId;
  final String prompt;
  final String myName;
  final String partnerName;
  final AtHue hue;

  @override
  ConsumerState<_Reveal> createState() => _RevealState();
}

class _RevealState extends ConsumerState<_Reveal> {
  bool _busy = false;
  String? _notice;

  AnswerController get _controller =>
      ref.read(answerControllerProvider(widget.itemId).notifier);

  Future<void> _pickOther(List<AtchaEmojiReaction> reactions) async {
    final mine = {
      for (final r in reactions)
        if (r.mine) r.emoji,
    };
    final picked = await showEmojiPicker(context, selected: mine);
    if (picked == null) return;
    widget.onToggleReaction(picked, !mine.contains(picked));
  }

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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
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
          _Title(l10n.guideReadyTitle).atchaEntrance(),
          const SizedBox(height: 10),
          _Lead(widget.prompt),
          const SizedBox(height: 24),
          _PauseStage(love: AtchaLove.cheers, hue: widget.hue),
          const SizedBox(height: 20),
          Center(
            child: AtButton(
              label: l10n.guideReveal,
              kind: AtButtonKind.hue,
              hue: widget.hue,
              icon: AtIcons.eye,
              expand: false,
              small: true,
              onPressed: _busy || data.revealing ? null : _open,
            ),
          ),
          if (_notice != null) ...[
            const SizedBox(height: 12),
            Text(
              _notice!,
              textAlign: TextAlign.center,
              style: AtType.cap.copyWith(color: at.ivory2),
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
    // A pick or a number is a few words: its slip is as wide as they are
    // (never narrower than a slip), not a page of empty paper.
    final short = item.format != AnswerFormat.text;
    Widget slip(Widget paper, Alignment side) => short
        ? Align(
            alignment: side,
            child: LayoutBuilder(
              builder: (context, c) => ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: math.min(220, c.maxWidth * .9),
                  maxWidth: c.maxWidth * .9,
                ),
                child: IntrinsicWidth(child: paper),
              ),
            ),
          )
        : FractionallySizedBox(alignment: side, widthFactor: .9, child: paper);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.prompt,
          style: AtType.lead.copyWith(
            color: at.ivory,
            fontSize: 22,
            height: 28 / 22,
          ),
          textScaler: AtchaType.displayScaler(context),
        ),
        const SizedBox(height: 26),
        // Two slips, one over the other's foot: the first leaves a margin
        // under its words for the second to rest on.
        slip(
          _AnswerPaper(
            name: widget.myName,
            image: myImage,
            hue: _meHue,
            tilt: -1.4,
            text: quote(mine.value, me: true),
            bottomRoom: short ? 8 : 18,
          ).atchaEntrance(),
          Alignment.centerLeft,
        ),
        Transform.translate(
          offset: Offset(0, short ? -8 : -14),
          child: slip(
            _AnswerPaper(
              name: widget.partnerName,
              image: partnerImage,
              hue: _partnerHue,
              tilt: 1.2,
              text: quote(partner.value, me: false),
              tapeAtEnd: true,
            ).atchaEntrance(index: 1),
            Alignment.centerRight,
          ),
        ),
        // The result is also where you talk about it: a reaction, a starter,
        // the journey's conversation, or (until you have answered every
        // step) a quiet line saying when it opens.
        if (widget.reactions case final reactions?) ...[
          const SizedBox(height: 6),
          RevealReactions(
            reactions: reactions,
            partnerName: widget.partnerName,
            onToggle: widget.onToggleReaction,
            onTalk: widget.onTalk,
            onPickOther: () => unawaited(_pickOther(reactions)),
          ),
          const SizedBox(height: 18),
          RevealBridge(itemId: widget.itemId, activityId: widget.activityId),
        ],
        if (widget.thread case final thread?) ...[
          const SizedBox(height: 20),
          thread,
        ] else if (widget.waitingNote case final note?) ...[
          const SizedBox(height: 20),
          Text(
            note,
            key: const ValueKey('conversation-waiting'),
            textAlign: TextAlign.center,
            style: AtType.small.copyWith(color: at.ivory2),
          ),
        ],
      ],
    );
  }
}

/// One answer on a taped slip, its author's face and name above the words.
class _AnswerPaper extends StatelessWidget {
  const _AnswerPaper({
    required this.name,
    required this.image,
    required this.hue,
    required this.tilt,
    required this.text,
    this.bottomRoom = 0,
    this.tapeAtEnd = false,
  });

  final String name;
  final ImageProvider? image;
  final AtHue hue;
  final double tilt;
  final String text;

  /// Empty paper under the words, for a slip that rests on this one.
  final double bottomRoom;
  final bool tapeAtEnd;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return AtPaper(
      tilt: tilt,
      padding: EdgeInsets.fromLTRB(20, 18, 20, 20 + bottomRoom),
      tapes: [
        AtTapeSpec(
          hue,
          left: tapeAtEnd ? null : 20,
          right: tapeAtEnd ? 20 : null,
          top: -11,
          tilt: tapeAtEnd ? 4 : -4,
          width: 64,
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              JourneyFace(name: name, image: image, size: 28, onPaper: true),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AtType.rowTitle.copyWith(color: at.ink, fontSize: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            text,
            style: AtType.lead.copyWith(color: at.ink),
            textScaler: AtchaType.displayScaler(context),
          ),
        ],
      ),
    );
  }
}

/// The end: together, a short celebration; otherwise, your part is done and
/// your partner's progress.
class _Completion extends ConsumerWidget {
  const _Completion({
    required this.run,
    required this.myName,
    required this.partnerName,
    required this.hue,
    this.ways,
  });

  final GuideRun run;
  final String myName;
  final String partnerName;
  final AtHue hue;

  /// The ways out, under the capsule (finished together only).
  final Widget? ways;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final at = context.at;
    if (run.completed) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 4),
          _PauseStage(
            love: AtchaLove.cheers,
            hue: hue,
            object: 'star',
            height: 260,
            inset: 36,
          ).atchaEntrance(),
          const SizedBox(height: 22),
          _Title(l10n.guideDoneTitle),
          const SizedBox(height: 26),
          const CapsuleNudge(source: 'guide'),
          if (ways != null) ...[const SizedBox(height: 28), ways!],
        ],
      );
    }
    final answers = [
      for (final step in run.steps.whereType<AnswerStep>())
        if (run.itemFor(step) case final item?) (step, item),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Title(l10n.guideWaitingTitle),
        const SizedBox(height: 24),
        _PauseStage(love: AtchaLove.backrest, hue: hue),
        const SizedBox(height: 22),
        AtFelt(
          flat: true,
          radius: 18,
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Row(
            children: [
              JourneyFace(
                name: partnerName,
                image: ref.watch(partnerAvatarImageProvider),
                size: 38,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  l10n.guidePartnerProgress(
                    partnerName,
                    run.partnerAnswered,
                    run.answerTotal,
                  ),
                  style: AtType.rowTitle.copyWith(color: at.ivory),
                ),
              ),
              AtIcon(AtIcons.hourglass, size: 22, color: at.ivory3),
            ],
          ),
        ),
        if (answers.isNotEmpty) ...[
          const SizedBox(height: 26),
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    l10n.guideAnswersTitle,
                    style: AtType.section.copyWith(color: at.ivory),
                    textScaler: AtchaType.displayScaler(context),
                  ),
                ),
              ),
              // Who the two dots of each row are: you, then your partner.
              _DotSlot(
                child: JourneyFace(
                  name: myName,
                  image: ref.watch(myAvatarImageProvider),
                  size: 20,
                ),
              ),
              const SizedBox(width: 8),
              _DotSlot(
                child: JourneyFace(
                  name: partnerName,
                  image: ref.watch(partnerAvatarImageProvider),
                  size: 20,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          for (final (i, (step, item)) in answers.indexed)
            DashedRuleBelow(
              color: i == answers.length - 1
                  ? Colors.transparent
                  : at.ivory.withValues(alpha: .12),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        localized(context, step.prompt),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AtType.small.copyWith(color: at.ivory2),
                      ),
                    ),
                    const SizedBox(width: 14),
                    _DotSlot(
                      child: _Dot(filled: run.answered(step), hue: _meHue),
                    ),
                    const SizedBox(width: 8),
                    _DotSlot(
                      child: _Dot(
                        filled: item.status.partnerAnswered,
                        hue: _partnerHue,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ],
    );
  }
}

/// A 20 pt column the two dots (and the two faces over them) share.
class _DotSlot extends StatelessWidget {
  const _DotSlot({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      SizedBox(width: 20, child: Center(child: child));
}

/// Answered (filled) or not yet (ring), in the person's tone.
class _Dot extends StatelessWidget {
  const _Dot({required this.filled, required this.hue});

  final bool filled;
  final AtHue hue;

  @override
  Widget build(BuildContext context) {
    final color = context.at.hue(hue).deep;
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: filled ? color : null,
          border: Border.all(color: color, width: 1.6),
        ),
      ),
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
