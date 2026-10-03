import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/analytics/analytics.dart';
import '../../../core/offline/outbox.dart';
import '../../../core/supabase/failure.dart';
import '../../../core/time/clock.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../session/domain/session_snapshot.dart';
import '../../session/presentation/session_controller.dart';
import '../data/answer_draft_store.dart';
import '../data/answer_outbox.dart';
import '../domain/activity_item.dart';
import '../domain/answer_phase.dart';
import '../domain/answer_rules.dart';
import '../domain/item_outcome.dart';
import '../domain/pending_answer.dart';
import 'answer_controller.dart';
import 'answer_intent.dart';
import 'answer_text.dart';
import 'format_identity.dart';
import 'saved_reveals.dart';
import 'widgets/answer_composer.dart';
import 'widgets/envelope.dart';
import 'widgets/note_sheet.dart';
import 'widgets/prediction_results.dart';
import 'widgets/reveal_ceremony.dart';
import 'widgets/save_toggle.dart';
import 'widgets/talk_prompt.dart';

/// How often a locked item re-checks whether the partner answered.
const answerStatusPollInterval = Duration(seconds: 30);

/// The focused flow for one item: compose → locked → reveal-ready →
/// revealed → reacted. Close is always available; leaving keeps the draft.
class AnswerScreen extends ConsumerStatefulWidget {
  const AnswerScreen({super.key, required this.itemId});

  final String itemId;

  @override
  ConsumerState<AnswerScreen> createState() => _AnswerScreenState();
}

class _AnswerScreenState extends ConsumerState<AnswerScreen> {
  final _text = TextEditingController();
  final _predictionText = TextEditingController();

  AnswerValue? _value;
  AnswerValue? _prediction;

  /// Composer seeded from the draft / current answer.
  bool _seeded = false;
  bool _editing = false;
  bool _predicting = false;

  /// Step 2 of a prediction day's composer (your guess).
  bool _guessStep = false;

  /// What the composer held when editing started, to detect changes.
  AnswerValue? _editBaseline;

  /// Shown from the tap until the outbox reports the entry (<100 ms rule).
  PendingAnswer? _optimistic;
  String? _submittedId;
  bool _revealBusy = false;

  /// The last failure, in words (cleared by the next action).
  String? _notice;
  bool _intentHandled = false;

  Timer? _poll;
  late final AppLifecycleListener _lifecycle;

  String get _itemId => widget.itemId;

  AnswerController get _controller =>
      ref.read(answerControllerProvider(_itemId).notifier);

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
    _predictionText.dispose();
    super.dispose();
  }

  // ───────────────────────────── derived state ─────────────────────────────

  PendingAnswer? _pending(PendingAnswer? fromOutbox) {
    final optimistic = _optimistic;
    if (optimistic == null) return fromOutbox;
    if (fromOutbox != null && fromOutbox.outboxId == _submittedId) {
      return fromOutbox;
    }
    return optimistic;
  }

  String _partnerName(SessionSnapshot? session) {
    final name = session?.partner?.firstName ?? '';
    return name.isEmpty ? context.l10n.partnerFallbackName : name;
  }

  String _myName(SessionSnapshot? session) {
    final name = session?.me.firstName ?? '';
    return name.isEmpty ? context.l10n.you : name;
  }

  // ───────────────────────────── drafts ─────────────────────────────

  void _seed(AnswerData data, PendingAnswer? pending, String userId) {
    if (_seeded) return;
    _seeded = true;
    final draft = ref.read(answerDraftStoreProvider).read(userId, _itemId);
    final current = pending?.value ?? data.mine?.value;
    _setComposer(draft?.value ?? current);
    _setPrediction(
      draft?.prediction ?? pending?.prediction ?? data.mine?.prediction,
    );
  }

  void _setComposer(AnswerValue? value) {
    _value = value;
    if (value is TextAnswer) _text.text = value.text;
  }

  void _setPrediction(AnswerValue? value) {
    _prediction = value;
    if (value is TextAnswer) _predictionText.text = value.text;
  }

  void _saveDraft() {
    final userId = ref.read(sessionProvider).value?.userId;
    if (userId == null) return;
    unawaited(
      ref
          .read(answerDraftStoreProvider)
          .write(
            userId,
            _itemId,
            AnswerDraft(value: _value, prediction: _prediction),
          ),
    );
  }

  // ───────────────────────────── actions ─────────────────────────────

  Future<void> _submit({
    required AnswerData data,
    required AnswerValue value,
    AnswerValue? prediction,
    required bool firstAnswer,
  }) async {
    if (!_acceptsSubmit(firstAnswer: firstAnswer)) return;
    final normalized = AnswerRules.normalize(value);
    final guess = prediction == null ? null : AnswerRules.normalize(prediction);
    unawaited(HapticFeedback.lightImpact());
    setState(() {
      _optimistic = PendingAnswer(
        outboxId: '',
        itemId: _itemId,
        status: OutboxStatus.queued,
        value: normalized,
        prediction: guess,
      );
      _submittedId = null;
      _editing = false;
      _predicting = false;
      _guessStep = false;
    });
    final userId = ref.read(sessionProvider).value?.userId;
    if (userId != null) {
      unawaited(ref.read(answerDraftStoreProvider).clear(userId, _itemId));
    }
    final id = await ref
        .read(answerOutboxProvider)
        .submit(itemId: _itemId, value: normalized, prediction: guess);
    if (!mounted) return;
    setState(() => _submittedId = id);
    if (firstAnswer) {
      unawaited(
        ref
            .read(analyticsProvider)
            .track(
              AnalyticsEvent.activityAnswered,
              props: {AnalyticsProp.format: data.item.format.name},
            ),
      );
    }
  }

  /// Whether a tap on the composer's action is a new submission. A second
  /// tap in the same frame, or a tap on the composer while it fades out
  /// (the old button stays hit-testable during the switch), would otherwise
  /// queue the same answer again under a new client id: a second request,
  /// a second `activity_answered` event, and a needless overwrite.
  bool _acceptsSubmit({required bool firstAnswer}) {
    // Edits and predictions are submitted from their own mode, which the
    // first submission ends.
    if (!firstAnswer) return _editing || _predicting;
    if (_optimistic == null && _submittedId == null) return true;
    // Already sent from here: only a refused submission may be redone.
    final pending = ref.read(pendingAnswerProvider(_itemId)).value;
    return pending?.status == OutboxStatus.failed;
  }

  Future<void> _reveal() async {
    if (_revealBusy) return;
    setState(() => _revealBusy = true);
    final ok = await _controller.reveal();
    if (!mounted) return;
    setState(() => _revealBusy = false);
    setState(() => _notice = ok ? null : context.l10n.failureOffline);
  }

  Future<void> _react(AtchaReaction? reaction) async {
    setState(() => _notice = null);
    try {
      await _controller.react(ReactionKind.parse(reaction?.apiValue));
    } on Object catch (e) {
      if (mounted) _showFailure(e);
    }
  }

  Future<void> _editNote(String? current) async {
    final result = await showNoteSheet(context, initial: current);
    if (result == null || !mounted) return;
    try {
      await _controller.saveNote(result.note);
    } on Object catch (e) {
      if (mounted) _showFailure(e);
    }
  }

  Future<void> _judge(PredictionVerdict verdict) async {
    try {
      await _controller.judge(verdict);
    } on Object catch (e) {
      if (mounted) _showFailure(e);
    }
  }

  /// Failures show as one quiet line under the close button (a live
  /// region), never as raw error text.
  void _showFailure(Object error) =>
      setState(() => _notice = mapError(error).message(context.l10n));

  bool get _editDirty => _editing && _value != _editBaseline;

  Future<void> _close() async {
    if (_guessStep) {
      setState(() => _guessStep = false);
      return;
    }
    if (_editDirty) {
      final l10n = context.l10n;
      final discard = await showAtchaConfirm(
        context,
        title: l10n.answerDiscardTitle,
        message: l10n.answerDiscardBody,
        confirmLabel: l10n.answerDiscardConfirm,
        destructive: true,
      );
      if (!discard || !mounted) return;
      _cancelEdit();
      return;
    }
    if (_editing || _predicting) {
      _cancelEdit();
      return;
    }
    await Navigator.of(context).maybePop();
  }

  void _cancelEdit() {
    setState(() {
      if (_editing) _setComposer(_editBaseline);
      _editing = false;
      _predicting = false;
    });
    final userId = ref.read(sessionProvider).value?.userId;
    if (userId != null) {
      unawaited(ref.read(answerDraftStoreProvider).clear(userId, _itemId));
    }
  }

  void _startEdit(AnswerValue? current) {
    setState(() {
      _editing = true;
      _predicting = false;
      _setComposer(current);
      _editBaseline = current;
    });
  }

  void _startPredicting() => setState(() {
    _predicting = true;
    _editing = false;
  });

  // ───────────────────────────── lifecycle ─────────────────────────────

  void _afterBuild(AnswerPhase? phase, AnswerData? data) {
    final polling = phase == AnswerPhase.locked;
    if (polling && _poll == null) {
      _poll = Timer.periodic(
        answerStatusPollInterval,
        (_) => unawaited(_controller.refresh()),
      );
    } else if (!polling && _poll != null) {
      _poll!.cancel();
      _poll = null;
    }

    if (data == null || phase == null || _intentHandled) return;
    _intentHandled = true;
    final intent = ref.read(answerIntentProvider.notifier).take(_itemId);
    switch ((intent, phase)) {
      case (AnswerIntentKind.reveal, AnswerPhase.revealReady):
        unawaited(_reveal());
      case (AnswerIntentKind.edit, AnswerPhase.locked):
        _startEdit(_optimistic?.value ?? data.mine?.value);
      case (AnswerIntentKind.predict, AnswerPhase.locked):
        _startPredicting();
      case (_, AnswerPhase.revealReady):
        // Fetch both answers ahead so the tap on "Cevapları aç" is instant.
        unawaited(_controller.prepareReveal());
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final asyncData = ref.watch(answerControllerProvider(_itemId));
    final session = ref.watch(sessionProvider).value;
    final pendingAsync = ref.watch(pendingAnswerProvider(_itemId));

    ref.listen(pendingAnswerProvider(_itemId), (previous, next) {
      final now = next.value;
      final before = previous?.value;
      if (now == null) return;
      if (now.outboxId == _submittedId && _optimistic != null) {
        setState(() => _optimistic = null);
      }
      if (now.delivered && before?.delivered != true) {
        unawaited(_controller.refresh());
      }
      if (now.rejectedAsRevealed && before?.rejectedAsRevealed != true) {
        setState(() => _notice = now.failure!.message(context.l10n));
        unawaited(ref.read(answerOutboxProvider).discard(now));
        unawaited(_controller.refresh());
      }
    });

    final data = asyncData.value;
    final pending = _pending(pendingAsync.value);
    AnswerPhase? phase;
    if (data != null) {
      _seed(data, pending, data.userId);
      phase = answerPhase(
        status: data.status,
        pending: pending,
        openedHere: data.openedHere,
      );
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _afterBuild(phase, data);
    });

    final Widget body;
    if (data == null) {
      body = asyncData.hasError
          ? _ErrorBody(
              error: asyncData.error!,
              onRetry: () => ref.invalidate(answerControllerProvider(_itemId)),
            )
          : const _LoadingBody();
    } else {
      body = _buildPhase(context, data, phase!, pending, session);
    }

    final face = data == null ? null : DailyFace.of(data.item);
    final guessing = _predicting || _guessStep;
    final colors = context.colors;
    final glow = phase == AnswerPhase.revealReady
        ? colors.champagne
        : guessing
        ? colors.rose
        : (face?.accent(colors) ?? colors.rose);

    return PopScope(
      canPop: !_editing && !_predicting && !_guessStep,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_close());
      },
      child: Scaffold(
        body: Stack(
          children: [
            // The stage light, in the format's hue (rose while guessing,
            // champagne when the envelopes are ready).
            Positioned(
              top: -AtchaSpace.x5l,
              left: 0,
              right: 0,
              height: AtchaSpace.x5l * 6,
              child: IgnorePointer(
                child: AnimatedContainer(
                  duration: context.motion.slow,
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(0.6, -0.2),
                      radius: 0.8,
                      colors: [
                        glow.withValues(alpha: 0.16),
                        glow.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _TopBar(
                    notice: _notice,
                    onClose: _close,
                    back: _guessStep,
                    closeLabel: _guessStep
                        ? context.l10n.commonBack
                        : _editing || _predicting
                        ? context.l10n.commonCancel
                        : context.l10n.commonClose,
                    trailing: data != null && phase == AnswerPhase.revealed
                        ? _saveButton(data)
                        : null,
                  ),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: context.motion.slow,
                      switchInCurve: context.motion.curve,
                      switchOutCurve: context.motion.curve,
                      child: KeyedSubtree(
                        key: ValueKey((
                          phase,
                          _editing,
                          _predicting,
                          _guessStep,
                          data == null,
                        )),
                        child: body,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Keep a revealed answer in your shared history, confirmed in place.
  Widget _saveButton(AnswerData data) {
    final saved =
        ref.watch(savedRevealsProvider).value?.contains(data.item.id) ?? false;
    return SaveToggle(
      saved: saved,
      compact: true,
      onPressed: () async {
        try {
          await ref
              .read(savedRevealsProvider.notifier)
              .toggle(data.item.id, presentation: data.item.presentation?.wire);
        } on Object catch (e) {
          if (mounted) _showFailure(e);
        }
      },
    );
  }

  /// Prediction days ask in two steps before anything is sent: your own
  /// answer, then your guess about your partner. Only while the guess can
  /// still be blind (your partner hasn't answered).
  bool _twoStep(AnswerData data, bool connected) =>
      connected &&
      !_editing &&
      data.item.presentation == DailyPresentation.prediction &&
      data.item.allowPrediction &&
      !data.status.partnerAnswered;

  Widget _buildPhase(
    BuildContext context,
    AnswerData data,
    AnswerPhase phase,
    PendingAnswer? pending,
    SessionSnapshot? session,
  ) {
    final l10n = context.l10n;
    final today = ref.read(clockProvider)();
    final eyebrow = itemEyebrow(context, data.item, today: today);
    final face = DailyFace.of(data.item);
    final myName = _myName(session);
    final partnerName = _partnerName(session);
    final connected = session?.isConnected ?? true;
    final myValue = pending?.value ?? data.mine?.value;
    final myPrediction = pending != null
        ? pending.prediction
        : data.mine?.prediction;
    final prompt = data.item.prompt.resolve(_lang(context));
    final header = _FaceHeader(
      face: face,
      parts: [face.label(context), eyebrow.last],
      prompt: prompt,
      date: eyebrow.first,
    );

    String quote(AnswerValue v, {required bool mine}) => answerText(
      context,
      data.item,
      v,
      answererName: mine ? myName : partnerName,
      otherName: mine ? partnerName : myName,
    );

    Widget guessComposer() => AnswerComposer(
      item: data.item,
      value: _prediction,
      textController: _predictionText,
      yourName: myName,
      partnerName: partnerName,
      predicting: true,
      autofocus: data.item.format == AnswerFormat.text,
      onChanged: (v) {
        setState(() => _prediction = v);
        _saveDraft();
      },
    );

    // Guessing after you answered (question days, from the locked page).
    if (_predicting && phase == AnswerPhase.locked && myValue != null) {
      return _GuessBody(
        item: data.item,
        prompt: prompt,
        myName: myName,
        partnerName: partnerName,
        yourAnswer: quote(myValue, mine: true),
        composer: guessComposer(),
        actionLabel: l10n.guessSeal,
        onSubmit: AnswerRules.isValid(data.item, _trimmed(_prediction))
            ? () => _submit(
                data: data,
                value: myValue,
                prediction: _prediction,
                firstAnswer: false,
              )
            : null,
      );
    }

    if (phase == AnswerPhase.compose || _editing) {
      final twoStep = _twoStep(data, connected);
      final valueValid = AnswerRules.isValid(data.item, _trimmed(_value));
      // Step 2 of a prediction day: the guess, then one seal for both.
      if (twoStep && _guessStep && valueValid) {
        return _GuessBody(
          item: data.item,
          prompt: prompt,
          myName: myName,
          partnerName: partnerName,
          yourAnswer: quote(_value!, mine: true),
          step: 2,
          composer: guessComposer(),
          actionLabel: l10n.answerSeal,
          onSubmit: AnswerRules.isValid(data.item, _trimmed(_prediction))
              ? () => _submit(
                  data: data,
                  value: _value!,
                  prediction: _prediction,
                  firstAnswer: true,
                )
              : null,
          onSkip: () => _submit(data: data, value: _value!, firstAnswer: true),
        );
      }
      return _ComposeBody(
        header: header,
        step: twoStep ? 1 : null,
        short: data.item.format != AnswerFormat.text,
        composer: AnswerComposer(
          item: data.item,
          value: _value,
          textController: _text,
          yourName: myName,
          partnerName: partnerName,
          accent: face.accent(context.colors),
          autofocus: data.item.format == AnswerFormat.text,
          onChanged: (v) {
            setState(() => _value = v);
            _saveDraft();
          },
        ),
        reassurance: connected
            ? l10n.answerPrivacy(partnerName)
            : l10n.answerPrivacySolo,
        actionLabel: _editing
            ? l10n.answerSaveEdit
            : twoStep
            ? l10n.answerNextGuess
            : l10n.answerSeal,
        actionIcon: _editing || twoStep ? null : AtchaIcons.letter,
        onSubmit: valueValid && (!_editing || _editDirty)
            ? twoStep
                  ? () {
                      unawaited(AtchaHaptics.selection());
                      setState(() => _guessStep = true);
                    }
                  : () => _submit(
                      data: data,
                      value: _value!,
                      prediction: _editing ? myPrediction : null,
                      firstAnswer: !_editing,
                    )
            : null,
      );
    }

    switch (phase) {
      case AnswerPhase.compose:
      case AnswerPhase.locked:
        final canPredict =
            connected &&
            data.item.allowPrediction &&
            myPrediction == null &&
            !data.status.partnerAnswered;
        return _LockedBody(
          header: header,
          partnerName: partnerName,
          yourText: myValue == null ? '' : quote(myValue, mine: true),
          predictionText: myPrediction == null
              ? null
              : quote(myPrediction, mine: false),
          partnerAnswered: data.status.partnerAnswered,
          connected: connected,
          copy: !connected
              ? l10n.todaySoloAnsweredCopy
              : data.status.partnerAnswered
              ? l10n.todayAlmostCopy(partnerName)
              : l10n.presenceYouAnswered(partnerName),
          pending: pending,
          onRetry: pending == null || pending.outboxId.isEmpty
              ? null
              : () => unawaited(
                  ref.read(answerOutboxProvider).retry(pending.outboxId),
                ),
          onEdit: () => _startEdit(myValue),
          onEditPrediction: myPrediction == null ? null : _startPredicting,
          predictLabel: canPredict
              ? _predictLabel(data.item, partnerName)
              : null,
          onPredict: _startPredicting,
          onDone: () => unawaited(Navigator.of(context).maybePop()),
          onPlay: connected && !data.status.partnerAnswered
              ? () => context.go(Routes.play)
              : null,
          onMemory: connected && !data.status.partnerAnswered
              ? () => unawaited(context.push(Routes.newMemory))
              : null,
        );
      case AnswerPhase.revealReady:
        return _RevealReadyBody(
          header: header,
          busy: _revealBusy,
          onReveal: _reveal,
        );
      case AnswerPhase.revealed:
        final mine = data.mine;
        final theirs = data.partner;
        final myReaction = data.myReaction;
        final partnerReaction = data.partnerReaction;
        final outcome = data.outcome;
        return _RevealedBody(
          key: ValueKey('revealed-$_itemId'),
          header: header,
          myName: myName,
          partnerName: partnerName,
          yourText: mine == null ? '' : quote(mine.value, mine: true),
          partnerText: theirs == null ? '' : quote(theirs.value, mine: false),
          short: data.item.format != AnswerFormat.text,
          same: outcome?.same ?? _same(data.item, mine?.value, theirs?.value),
          animate: data.revealing,
          onRevealed: () => unawaited(_controller.revealFinished()),
          predictions: outcome == null || !outcome.hasPredictions
              ? null
              : PredictionResults(
                  partnerName: partnerName,
                  similarity: outcome.myPredictionSimilarity,
                  partnerSimilarity: outcome.partnerPredictionSimilarity,
                  mine: outcome.myPrediction == null || mine?.prediction == null
                      ? null
                      : PredictionLine(
                          caption: l10n.predictionYourGuessAbout(partnerName),
                          guess: quote(mine!.prediction!, mine: false),
                          result: outcome.myPrediction!,
                        ),
                  theirs:
                      outcome.partnerPrediction == null ||
                          theirs?.prediction == null
                      ? null
                      : PredictionLine(
                          caption: l10n.predictionTheirGuess(partnerName),
                          guess: quote(theirs!.prediction!, mine: true),
                          result: outcome.partnerPrediction!,
                        ),
                  onJudge: data.item.format == AnswerFormat.text
                      ? _judge
                      : null,
                ),
          myReaction: AtchaReaction.fromApi(myReaction?.kind?.wire),
          partnerReaction: AtchaReaction.fromApi(partnerReaction?.kind?.wire),
          myNote: myReaction?.note,
          partnerNote: partnerReaction?.note,
          followUp: outcome?.followUp?.resolve(_lang(context)),
          closing: _isToday(data.item, today)
              ? l10n.todayReactedCopy
              : l10n.revealClosingPast,
          onReact: _react,
          onNote: () => _editNote(myReaction?.note),
        );
    }
  }

  /// Both landed on the same thing (structured formats only).
  static bool? _same(ActivityItem item, AnswerValue? a, AnswerValue? b) {
    if (a == null || b == null || item.format == AnswerFormat.text) {
      return null;
    }
    if (a is WhoAnswer && b is WhoAnswer) return a.pick != b.pick;
    return a == b;
  }

  static String _lang(BuildContext context) =>
      Localizations.localeOf(context).languageCode;

  static AnswerValue? _trimmed(AnswerValue? v) =>
      v == null ? null : AnswerRules.normalize(v);

  static bool _isToday(ActivityItem item, DateTime today) {
    final day = item.day;
    return day == null ||
        (day.year == today.year &&
            day.month == today.month &&
            day.day == today.day);
  }

  String _predictLabel(ActivityItem item, String partnerName) =>
      item.format == AnswerFormat.text
      ? context.l10n.predictionCta(partnerName)
      : context.l10n.predictionCtaChoice(partnerName);
}

// ───────────────────────────── frame ─────────────────────────────

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.onClose,
    required this.closeLabel,
    this.notice,
    this.back = false,
    this.trailing,
  });

  final VoidCallback onClose;
  final String closeLabel;
  final String? notice;
  final bool back;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AtchaSpace.lg,
        AtchaSpace.sm,
        AtchaSpace.lg,
        0,
      ),
      child: Row(
        children: [
          AtchaIconButton(
            icon: back ? AtchaIcons.back : AtchaIcons.close,
            semanticLabel: closeLabel,
            style: AtchaIconButtonStyle.glass,
            onPressed: onClose,
          ),
          const SizedBox(width: AtchaSpace.sm),
          Expanded(
            child: AnimatedSwitcher(
              duration: context.motion.base,
              child: notice == null
                  ? const SizedBox.shrink()
                  : Semantics(
                      key: ValueKey(notice),
                      liveRegion: true,
                      child: Row(
                        children: [
                          Icon(
                            AtchaIcons.failed,
                            size: AtchaIcons.scaled(
                              context,
                              AtchaIcons.sizeSmall,
                            ),
                            color: context.colors.textSecondary,
                          ),
                          const SizedBox(width: AtchaSpace.sm),
                          Flexible(
                            child: Text(
                              notice!,
                              style: context.type.caption.copyWith(
                                color: context.colors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// Scrollable content over a bottom action area in the thumb zone.
class _Page extends StatelessWidget {
  const _Page({required this.children, this.bottom, this.fill = false});

  final List<Widget> children;
  final Widget? bottom;

  /// The column fills the viewport (when it fits), so [children] may use
  /// [Spacer]s to place a short composer instead of leaving a hole above
  /// the action.
  final bool fill;

  static const _padding = EdgeInsets.fromLTRB(
    AtchaSpace.gutter,
    AtchaSpace.lg,
    AtchaSpace.gutter,
    AtchaSpace.x2l,
  );

  @override
  Widget build(BuildContext context) {
    Widget column = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              if (fill) {
                column = ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight - _padding.vertical,
                  ),
                  child: IntrinsicHeight(child: column),
                );
              }
              return SingleChildScrollView(
                padding: _padding,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AtchaSpace.readable,
                    ),
                    child: column,
                  ),
                ),
              );
            },
          ),
        ),
        if (bottom != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AtchaSpace.gutter,
              AtchaSpace.md,
              AtchaSpace.gutter,
              AtchaSpace.lg,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AtchaSpace.readable,
                ),
                child: bottom,
              ),
            ),
          ),
      ],
    );
  }
}

/// The format's eyebrow and the prompt on the wine, the format's object
/// beside them. A tiny challenge shows its task small and asks its
/// reflection large.
class _FaceHeader extends StatelessWidget {
  const _FaceHeader({
    required this.face,
    required this.parts,
    required this.prompt,
    required this.date,
    this.compact = false,
  });

  final DailyFace face;
  final List<String> parts;
  final String prompt;
  final String date;
  final bool compact;

  _FaceHeader get small => _FaceHeader(
    face: face,
    parts: parts,
    prompt: prompt,
    date: date,
    compact: true,
  );

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final accent = face.accent(colors);
    final challenge = face == DailyFace.tinyChallenge
        ? splitChallenge(prompt)
        : null;
    final title = challenge?.$2 ?? prompt;
    final art = compact ? AtchaSpace.x4l : AtchaSpace.x5l;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: AtchaSpace.sm,
                    height: AtchaSpace.sm,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: accent,
                    ),
                  ),
                  const SizedBox(width: AtchaSpace.sm),
                  Flexible(child: Eyebrow.parts(parts)),
                ],
              ),
              if (challenge != null) ...[
                const SizedBox(height: AtchaSpace.md),
                Text(
                  challenge.$1,
                  style: type.subhead.copyWith(color: colors.textSecondary),
                ),
              ],
              SizedBox(height: compact ? AtchaSpace.sm : AtchaSpace.md),
              Semantics(
                header: true,
                child: Text(
                  title,
                  style: (compact ? type.title3 : type.title2).copyWith(
                    color: colors.textPrimary,
                  ),
                  // The title's width is the page column minus the art
                  // slot; at large text it eases back so no word breaks.
                  textScaler: AtchaType.wordSafeDisplayScaler(
                    context,
                    text: title,
                    style: compact ? type.title3 : type.title2,
                    maxWidth:
                        math.min(
                          MediaQuery.sizeOf(context).width -
                              AtchaSpace.gutter * 2,
                          AtchaSpace.readable,
                        ) -
                        AtchaSpace.sm -
                        art,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AtchaSpace.sm),
        Transform.translate(
          offset: const Offset(AtchaSpace.sm, -AtchaSpace.md),
          child: ArtObject(face.object, size: art, tilt: 8, glowColor: accent),
        ),
      ],
    );
  }
}

class _LoadingBody extends StatelessWidget {
  const _LoadingBody();

  @override
  Widget build(BuildContext context) {
    return _Page(
      children: [
        Skeleton(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SkeletonBox(
                width: AtchaSpace.x4l + AtchaSpace.x2l,
                height: AtchaSpace.md,
              ),
              const SizedBox(height: AtchaSpace.lg),
              SkeletonBox.lines(3, height: AtchaSpace.xl),
              const SizedBox(height: AtchaSpace.x2l),
              const SkeletonBox(
                height: AtchaSpace.x4l * 2,
                radius: AtchaRadius.mdAll,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ErrorBody extends StatelessWidget {
  const _ErrorBody({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final failure = mapError(error);
    return _Page(
      children: [
        const SizedBox(height: AtchaSpace.x3l),
        // A link to an item that isn't there (or isn't this couple's) is
        // not "something went wrong", and retrying can't help: say so, and
        // point at today's question.
        if (failure case BackendFailure(code: BackendCode.notFound))
          EmptyState(
            title: l10n.answerNotFoundTitle,
            motif: AtchaStateKind.missing,
            message: l10n.answerNotFoundBody,
            actionLabel: l10n.joinBackToToday,
            onAction: () => context.go(Routes.today),
          )
        else
          ErrorState(message: failure.message(l10n), onRetry: onRetry),
      ],
    );
  }
}

// ───────────────────────────── compose ─────────────────────────────

/// A lock and one line: what stays private until when.
class _Reassurance extends StatelessWidget {
  const _Reassurance({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(
            AtchaIcons.lock,
            size: AtchaIcons.scaled(context, AtchaIcons.sizeSmall),
            color: colors.textTertiary,
          ),
        ),
        const SizedBox(width: AtchaSpace.sm),
        Expanded(
          child: Text(
            text,
            style: context.type.caption.copyWith(color: colors.textTertiary),
          ),
        ),
      ],
    );
  }
}

/// Step badge for the two-step prediction: `1 / 2 · CEVABIN`.
class _StepEyebrow extends StatelessWidget {
  const _StepEyebrow({
    required this.step,
    required this.label,
    this.rose = false,
  });

  final int step;
  final String label;
  final bool rose;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      children: [
        for (var i = 1; i <= 2; i++) ...[
          if (i > 1) const SizedBox(width: AtchaSpace.xs),
          AnimatedContainer(
            duration: context.motion.base,
            width: i == step ? AtchaSpace.lg + AtchaSpace.xs : AtchaSpace.sm,
            height: AtchaSpace.xs + AtchaSpace.xxs,
            decoration: BoxDecoration(
              borderRadius: AtchaRadius.pillAll,
              color: i == step
                  ? (rose ? colors.rose : colors.textPrimary)
                  : colors.textPrimary.withValues(alpha: 0.2),
            ),
          ),
        ],
        const SizedBox(width: AtchaSpace.md),
        Flexible(
          child: Eyebrow.parts([
            context.l10n.answerStepOf(step, 2),
            label,
          ], color: rose ? colors.rose : null),
        ),
      ],
    );
  }
}

class _ComposeBody extends StatelessWidget {
  const _ComposeBody({
    required this.header,
    required this.composer,
    required this.reassurance,
    required this.actionLabel,
    required this.onSubmit,
    this.actionIcon,
    this.step,
    this.short = false,
  });

  final Widget header;
  final Widget composer;
  final String reassurance;
  final String actionLabel;
  final IconData? actionIcon;
  final VoidCallback? onSubmit;

  /// Set on a prediction day: this is step 1 of 2.
  final int? step;

  /// A pick (options, scale, people) rather than writing: the composer is
  /// placed in the free space, nearer the thumb.
  final bool short;

  @override
  Widget build(BuildContext context) {
    return _Page(
      fill: short,
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Reassurance(text: reassurance),
          const SizedBox(height: AtchaSpace.md),
          AtchaButton.primary(
            label: actionLabel,
            icon: actionIcon,
            trailingIcon: step != null ? AtchaIcons.forward : null,
            onPressed: onSubmit,
          ),
        ],
      ),
      children: [
        if (step != null) ...[
          _StepEyebrow(step: step!, label: context.l10n.lockedYourCopy),
          const SizedBox(height: AtchaSpace.xl),
        ],
        header,
        const SizedBox(height: AtchaSpace.x2l),
        if (short) const Spacer(),
        composer,
        if (short) const Spacer(),
      ],
    );
  }
}

/// Your guess about your partner: the rose page. Their circle and the
/// crystal ball lead and the question is asked about them; your own answer
/// sits sealed above the options, so "mine" and "what I think they chose"
/// can't be confused.
class _GuessBody extends StatelessWidget {
  const _GuessBody({
    required this.item,
    required this.prompt,
    required this.myName,
    required this.partnerName,
    required this.yourAnswer,
    required this.composer,
    required this.actionLabel,
    required this.onSubmit,
    this.step,
    this.onSkip,
  });

  final ActivityItem item;
  final String prompt;
  final String myName;
  final String partnerName;
  final String yourAnswer;
  final Widget composer;
  final String actionLabel;
  final VoidCallback? onSubmit;
  final int? step;
  final VoidCallback? onSkip;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    final inlineReassurance = MediaQuery.textScalerOf(context).scale(13) > 19.5;
    return _Page(
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!inlineReassurance) ...[
            _Reassurance(text: l10n.guessPrivacy),
            const SizedBox(height: AtchaSpace.md),
          ],
          AtchaButton.primary(
            label: actionLabel,
            icon: AtchaIcons.letter,
            onPressed: onSubmit,
          ),
          if (onSkip != null)
            AtchaButton.tertiary(
              label: l10n.answerSkipGuess,
              onPressed: onSkip,
            ),
        ],
      ),
      children: [
        if (step != null)
          _StepEyebrow(step: step!, label: l10n.lockedYourGuess, rose: true)
        else
          Eyebrow(l10n.predictionEyebrow, color: colors.rose),
        const SizedBox(height: AtchaSpace.md),
        Row(
          children: [
            SizedBox(
              width: AtchaSpace.x4l + AtchaSpace.sm,
              height: AtchaSpace.x3l + AtchaSpace.md,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: 0,
                    bottom: 0,
                    child: Avatar(
                      initial: partnerName,
                      role: AvatarRole.partner,
                      size: AtchaSpace.x3l - AtchaSpace.xs,
                    ),
                  ),
                  const Positioned(
                    right: -AtchaSpace.sm,
                    top: -AtchaSpace.sm,
                    child: ArtObject(
                      AtchaObject.crystalBall,
                      size: AtchaSpace.x3l + AtchaSpace.sm,
                      tilt: 10,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AtchaSpace.md),
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  item.format == AnswerFormat.text
                      ? l10n.guessTitleText(partnerName)
                      : l10n.guessTitleChoice(partnerName),
                  style: type.title2.copyWith(color: colors.textPrimary),
                  textScaler: AtchaType.displayScaler(context),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AtchaSpace.sm),
        Text(prompt, style: type.callout.copyWith(color: colors.textSecondary)),
        const SizedBox(height: AtchaSpace.md),
        _YourSealedAnswer(name: myName, text: yourAnswer),
        const SizedBox(height: AtchaSpace.lg),
        composer,
        if (inlineReassurance) ...[
          const SizedBox(height: AtchaSpace.lg),
          _Reassurance(text: l10n.guessPrivacy),
        ],
      ],
    );
  }
}

/// Your own answer, already decided, shown small and sealed while you
/// guess theirs: your ivory circle, "Senin cevabın", the words, a lock.
class _YourSealedAnswer extends StatelessWidget {
  const _YourSealedAnswer({required this.name, required this.text});

  final String name;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.fromLTRB(
          AtchaSpace.md,
          AtchaSpace.sm,
          AtchaSpace.md,
          AtchaSpace.sm,
        ),
        decoration: BoxDecoration(
          color: colors.glass,
          borderRadius: AtchaRadius.mdAll,
          border: Border.all(color: colors.glassBorder),
        ),
        child: Row(
          children: [
            Avatar(initial: name, size: AtchaSpace.xl + AtchaSpace.xs),
            const SizedBox(width: AtchaSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.lockedYourCopy,
                    style: type.caption.copyWith(color: colors.textTertiary),
                  ),
                  Text(
                    text,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: type.bodyStrong.copyWith(color: colors.textPrimary),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AtchaSpace.sm),
            Icon(
              AtchaIcons.lock,
              size: AtchaIcons.scaled(context, AtchaIcons.sizeSmall),
              color: colors.textTertiary,
            ),
          ],
        ),
      ),
    );
  }
}

// ───────────────────────────── locked ─────────────────────────────

/// Sealed: your envelope beside your partner's place. Your own words stay
/// readable for you (and editable) on a quiet veil below.
class _LockedBody extends StatelessWidget {
  const _LockedBody({
    required this.header,
    required this.partnerName,
    required this.yourText,
    required this.predictionText,
    required this.partnerAnswered,
    required this.connected,
    required this.copy,
    required this.pending,
    required this.onRetry,
    required this.onEdit,
    required this.onEditPrediction,
    required this.predictLabel,
    required this.onPredict,
    required this.onDone,
    this.onPlay,
    this.onMemory,
  });

  final _FaceHeader header;
  final String partnerName;
  final String yourText;
  final String? predictionText;
  final bool partnerAnswered;
  final bool connected;
  final String copy;
  final PendingAnswer? pending;
  final VoidCallback? onRetry;
  final VoidCallback onEdit;
  final VoidCallback? onEditPrediction;
  final String? predictLabel;
  final VoidCallback onPredict;
  final VoidCallback onDone;

  /// "Beklerken": something to do together while your partner hasn't
  /// answered yet. Null hides the entries (solo, or theirs is in).
  final VoidCallback? onPlay;
  final VoidCallback? onMemory;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    final status = _statusLine(context);

    return _Page(
      bottom: predictLabel != null
          ? AtchaButton.secondary(
              label: predictLabel!,
              icon: AtchaIcons.predict,
              onPressed: onPredict,
            )
          : AtchaButton.secondary(label: l10n.commonDone, onPressed: onDone),
      children: [
        header.small,
        const SizedBox(height: AtchaSpace.x2l),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = envelopeWidthFor(constraints.maxWidth);
            return Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SealedEnvelope(
                  owner: EnvelopeOwner.you,
                  width: width,
                  tilt: -0.05,
                  semanticLabel: l10n.sealedYours,
                ).atchaPop(),
                if (connected) ...[
                  const SizedBox(width: AtchaSpace.lg),
                  if (partnerAnswered)
                    SealedEnvelope(
                      owner: EnvelopeOwner.partner,
                      width: width,
                      tilt: 0.05,
                      semanticLabel: l10n.sealedTheirs(partnerName),
                    )
                  else
                    EnvelopeSlot(partnerName: partnerName, width: width),
                ],
              ],
            );
          },
        ),
        const SizedBox(height: AtchaSpace.xl),
        Semantics(
          liveRegion: true,
          child: Column(
            children: [
              Text(
                l10n.sealedYours,
                textAlign: TextAlign.center,
                style: type.title3.copyWith(color: colors.textPrimary),
              ),
              const SizedBox(height: AtchaSpace.xs),
              Text(
                copy,
                textAlign: TextAlign.center,
                style: type.callout.copyWith(color: colors.textSecondary),
              ),
            ],
          ),
        ),
        if (status != null) ...[
          const SizedBox(height: AtchaSpace.md),
          Center(child: status),
        ],
        const SizedBox(height: AtchaSpace.x2l),
        AtchaCard(
          padding: const EdgeInsets.fromLTRB(
            AtchaSpace.lg,
            AtchaSpace.md,
            AtchaSpace.sm,
            AtchaSpace.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(child: Eyebrow(l10n.lockedYourCopy)),
                  AtchaButton.tertiary(
                    label: l10n.answerEdit,
                    compact: true,
                    onPressed: onEdit,
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsetsDirectional.only(end: AtchaSpace.sm),
                child: Text(
                  yourText,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: type.body.copyWith(color: colors.textPrimary),
                ),
              ),
              if (predictionText != null) ...[
                const SizedBox(height: AtchaSpace.lg),
                _PredictionPeek(
                  text: predictionText!,
                  onEdit: onEditPrediction,
                ),
              ],
            ],
          ),
        ),
        if (onPlay != null || onMemory != null) ...[
          const SizedBox(height: AtchaSpace.x2l),
          Eyebrow(l10n.lockedWaitEyebrow),
          const SizedBox(height: AtchaSpace.sm),
          if (onPlay != null)
            LinkEntry(
              title: l10n.lockedWaitPlayTitle,
              detail: l10n.lockedWaitPlayBody,
              leading: const ArtObject(
                AtchaObject.gameDie,
                size: AtchaSpace.x3l + AtchaSpace.xs,
                tilt: -8,
              ),
              onPressed: onPlay!,
              last: onMemory == null,
            ).atchaEntrance(index: 1),
          if (onMemory != null)
            LinkEntry(
              title: l10n.lockedWaitMemoryTitle,
              detail: l10n.lockedWaitMemoryBody,
              leading: const ArtObject(
                AtchaObject.camera,
                size: AtchaSpace.x3l + AtchaSpace.xs,
                tilt: 6,
              ),
              onPressed: onMemory!,
              last: true,
            ).atchaEntrance(index: 2),
        ],
      ],
    );
  }

  Widget? _statusLine(BuildContext context) {
    final p = pending;
    if (p == null) return null;
    return switch (p.status) {
      OutboxStatus.queued ||
      OutboxStatus.sending => const StatusLine(kind: StatusKind.sending),
      OutboxStatus.sent => const StatusLine(kind: StatusKind.sent),
      OutboxStatus.waiting =>
        p.failure is OfflineFailure
            ? const StatusLine(kind: StatusKind.offline)
            : const StatusLine(kind: StatusKind.waiting),
      OutboxStatus.failed => StatusLine(
        kind: StatusKind.failed,
        detail: p.failure?.message(context.l10n),
        onRetry: onRetry,
      ),
    };
  }
}

class _PredictionPeek extends StatelessWidget {
  const _PredictionPeek({required this.text, this.onEdit});

  final String text;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsetsDirectional.only(start: AtchaSpace.md),
      decoration: BoxDecoration(
        border: BorderDirectional(
          start: BorderSide(color: colors.rose, width: AtchaSpace.xxs),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.predictionYours,
                    style: type.caption.copyWith(color: colors.rose),
                  ),
                  const SizedBox(height: AtchaSpace.xs),
                  Text(
                    l10n.quoted(text),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: type.body.copyWith(color: colors.textPrimary),
                  ),
                ],
              ),
            ),
          ),
          if (onEdit != null)
            AtchaButton.tertiary(
              label: l10n.answerEdit,
              compact: true,
              onPressed: onEdit,
            ),
        ],
      ),
    );
  }
}

// ───────────────────────────── reveal-ready ─────────────────────────────

/// Both envelopes in, lit from behind: the breath before the reveal.
class _RevealReadyBody extends StatelessWidget {
  const _RevealReadyBody({
    required this.header,
    required this.busy,
    required this.onReveal,
  });

  final _FaceHeader header;
  final bool busy;
  final VoidCallback onReveal;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    return _Page(
      bottom: AtchaButton.primary(
        label: l10n.todayReveal,
        icon: AtchaIcons.letter,
        loading: busy,
        haptic: AtchaHaptic.medium,
        onPressed: onReveal,
      ),
      children: [
        header.small,
        const SizedBox(height: AtchaSpace.x3l),
        Center(
          child: LayoutBuilder(
            builder: (context, constraints) => EnvelopePairReady(
              width: envelopeWidthFor(constraints.maxWidth) + AtchaSpace.lg,
            ),
          ),
        ),
        const SizedBox(height: AtchaSpace.x2l),
        Semantics(
          liveRegion: true,
          child: Column(
            children: [
              Text(
                l10n.readyMoment,
                textAlign: TextAlign.center,
                style: type.momentSmall.copyWith(color: colors.textPrimary),
              ),
              const SizedBox(height: AtchaSpace.md),
              Text(
                l10n.readyLead,
                textAlign: TextAlign.center,
                style: type.callout.copyWith(color: colors.textSecondary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ───────────────────────────── revealed ─────────────────────────────

/// After the reveal: the two voices (unveiled by the ceremony the first
/// time), what they share, the guesses, your reaction landing, the notes,
/// the talk prompt and the day's closing line.
class _RevealedBody extends StatelessWidget {
  const _RevealedBody({
    super.key,
    required this.header,
    required this.myName,
    required this.partnerName,
    required this.yourText,
    required this.partnerText,
    required this.short,
    required this.same,
    required this.animate,
    required this.onRevealed,
    required this.predictions,
    required this.myReaction,
    required this.partnerReaction,
    required this.myNote,
    required this.partnerNote,
    required this.followUp,
    required this.closing,
    required this.onReact,
    required this.onNote,
  });

  final _FaceHeader header;
  final String myName;
  final String partnerName;
  final String yourText;
  final String partnerText;

  /// Picks (options, scale, people) rather than written answers.
  final bool short;
  final bool? same;
  final bool animate;
  final VoidCallback onRevealed;
  final Widget? predictions;
  final AtchaReaction? myReaction;
  final AtchaReaction? partnerReaction;
  final String? myNote;
  final String? partnerNote;
  final String? followUp;
  final String closing;
  final ValueChanged<AtchaReaction?> onReact;
  final VoidCallback onNote;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    final reacted = myReaction != null || myNote != null;

    final reactions = ReactionBar(
      selected: myReaction,
      onChanged: onReact,
      partnerName: partnerName,
      partnerReaction: partnerReaction,
    );
    // Tertiary buttons carry their own inset; pull the label to the gutter.
    final note = Transform.translate(
      offset: const Offset(-AtchaSpace.md, 0),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: AtchaButton.tertiary(
          label: myNote == null ? l10n.revealAddNote : l10n.revealEditNote,
          icon: myNote == null ? AtchaIcons.add : null,
          compact: true,
          onPressed: onNote,
        ),
      ),
    );

    final after = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (same != null) ...[
          const SizedBox(height: AtchaSpace.xl),
          AgreeLine(same: same!),
        ],
        if (partnerNote != null) ...[
          const SizedBox(height: AtchaSpace.xl),
          _Note(label: [l10n.revealNoteLabel, partnerName], text: partnerNote!),
        ],
        if (myNote != null) ...[
          const SizedBox(height: AtchaSpace.xl),
          _Note(label: [l10n.revealNoteLabel, l10n.you], text: myNote!),
        ],
        if (predictions != null) ...[
          const SizedBox(height: AtchaSpace.x2l),
          GlassSurface(
            padding: const EdgeInsets.all(AtchaSpace.xl),
            child: predictions!,
          ),
        ],
        const SizedBox(height: AtchaSpace.xl),
        if (!reacted) ...[
          Text(
            l10n.todayRevealedCopy,
            style: type.bodySmall.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: AtchaSpace.md),
        ],
        reactions,
        const SizedBox(height: AtchaSpace.xs),
        note,
        if (followUp != null && followUp!.isNotEmpty) ...[
          const SizedBox(height: AtchaSpace.x2l),
          TalkPromptCard(question: followUp!),
        ],
        if (reacted) ...[
          const SizedBox(height: AtchaSpace.x2l),
          Semantics(
            liveRegion: true,
            child: Text(
              closing,
              textAlign: TextAlign.center,
              style: type.momentSmall.copyWith(
                color: colors.textPrimary,
                fontSize: type.title2.fontSize,
                height: type.title2.height,
              ),
            ),
          ),
        ],
      ],
    );

    return _Page(
      children: [
        header.small,
        const SizedBox(height: AtchaSpace.md),
        RevealCeremony(
          animate: animate,
          onRevealed: onRevealed,
          sideBySide: short,
          motifLabel: l10n.revealCompleted,
          yours: VoiceCard(
            name: myName,
            label: l10n.you,
            role: AvatarRole.you,
            text: yourText,
            reaction: myReaction,
            short: short,
          ),
          theirs: VoiceCard(
            name: partnerName,
            label: partnerName,
            role: AvatarRole.partner,
            text: partnerText,
            reaction: partnerReaction,
            short: short,
          ),
          after: after,
        ),
      ],
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.label, required this.text});

  final List<String> label;
  final String text;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Eyebrow.parts(label),
          const SizedBox(height: AtchaSpace.sm),
          Text(
            text,
            style: context.type.body.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
