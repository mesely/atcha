import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/analytics/analytics.dart';
import '../../../core/offline/outbox.dart';
import '../../../core/supabase/failure.dart';
import '../../../core/time/clock.dart';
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
import 'widgets/answer_composer.dart';
import 'widgets/note_sheet.dart';
import 'widgets/prediction_results.dart';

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

    return PopScope(
      canPop: !_editing && !_predicting,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_close());
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _TopBar(
                notice: _notice,
                onClose: _close,
                closeLabel: _editing || _predicting
                    ? context.l10n.commonCancel
                    : context.l10n.commonClose,
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: context.motion.base,
                  switchInCurve: context.motion.curve,
                  switchOutCurve: context.motion.curve,
                  child: KeyedSubtree(
                    key: ValueKey((phase, _editing, _predicting, data == null)),
                    child: body,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPhase(
    BuildContext context,
    AnswerData data,
    AnswerPhase phase,
    PendingAnswer? pending,
    SessionSnapshot? session,
  ) {
    final today = ref.read(clockProvider)();
    final eyebrow = itemEyebrow(context, data.item, today: today);
    final myName = _myName(session);
    final partnerName = _partnerName(session);
    final you = AnswerSide(
      name: context.l10n.you,
      role: AvatarRole.you,
      initial: myName,
    );
    final partner = AnswerSide(name: partnerName, role: AvatarRole.partner);
    final connected = session?.isConnected ?? true;
    final myValue = pending?.value ?? data.mine?.value;
    final myPrediction = pending != null
        ? pending.prediction
        : data.mine?.prediction;

    String quote(AnswerValue v, {required bool mine}) => answerText(
      context,
      data.item,
      v,
      answererName: mine ? myName : partnerName,
      otherName: mine ? partnerName : myName,
    );

    if (_predicting && phase == AnswerPhase.locked && myValue != null) {
      return _ComposeBody(
        eyebrow: [context.l10n.predictionEyebrow, eyebrow.last],
        prompt: data.item.prompt.resolve(_lang(context)),
        lead: context.l10n.predictionLead(partnerName),
        composer: AnswerComposer(
          item: data.item,
          value: _prediction,
          textController: _predictionText,
          yourName: myName,
          partnerName: partnerName,
          predicting: true,
          autofocus: true,
          onChanged: (v) {
            setState(() => _prediction = v);
            _saveDraft();
          },
        ),
        reassurance: context.l10n.predictionPrivacy,
        actionLabel: context.l10n.predictionSave,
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
      return _ComposeBody(
        eyebrow: [...eyebrow, if (_editing) context.l10n.answerEditingEyebrow],
        prompt: data.item.prompt.resolve(_lang(context)),
        composer: AnswerComposer(
          item: data.item,
          value: _value,
          textController: _text,
          yourName: myName,
          partnerName: partnerName,
          autofocus: data.item.format == AnswerFormat.text,
          onChanged: (v) {
            setState(() => _value = v);
            _saveDraft();
          },
        ),
        reassurance: connected
            ? context.l10n.answerPrivacy(partnerName)
            : context.l10n.answerPrivacySolo,
        actionLabel: _editing
            ? context.l10n.answerSaveEdit
            : context.l10n.answerSubmit,
        onSubmit:
            AnswerRules.isValid(data.item, _trimmed(_value)) &&
                (!_editing || _editDirty)
            ? () => _submit(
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
          eyebrow: eyebrow,
          prompt: data.item.prompt.resolve(_lang(context)),
          you: you,
          partner: partner,
          yourText: myValue == null ? '' : quote(myValue, mine: true),
          predictionText: myPrediction == null
              ? null
              : quote(myPrediction, mine: false),
          partnerAnswered: data.status.partnerAnswered,
          connected: connected,
          copy: !connected
              ? context.l10n.todaySoloAnsweredCopy
              : data.status.partnerAnswered
              ? context.l10n.todayAlmostCopy(partnerName)
              : context.l10n.todayYouAnsweredCopy(partnerName),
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
        );
      case AnswerPhase.revealReady:
        return _RevealReadyBody(
          eyebrow: eyebrow,
          prompt: data.item.prompt.resolve(_lang(context)),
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
          eyebrow: eyebrow,
          prompt: data.item.prompt.resolve(_lang(context)),
          you: you,
          partner: partner,
          yourText: mine == null ? '' : quote(mine.value, mine: true),
          partnerText: theirs == null ? '' : quote(theirs.value, mine: false),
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
                          caption: context.l10n.predictionYourGuessAbout(
                            partnerName,
                          ),
                          guess: quote(mine!.prediction!, mine: false),
                          result: outcome.myPrediction!,
                        ),
                  theirs:
                      outcome.partnerPrediction == null ||
                          theirs?.prediction == null
                      ? null
                      : PredictionLine(
                          caption: context.l10n.predictionTheirGuess(
                            partnerName,
                          ),
                          guess: quote(theirs!.prediction!, mine: true),
                          result: outcome.partnerPrediction!,
                        ),
                  onJudge: data.item.format == AnswerFormat.text
                      ? _judge
                      : null,
                ),
          myReaction: AtchaReaction.fromApi(myReaction?.kind?.wire),
          partnerReaction: AtchaReaction.fromApi(partnerReaction?.kind?.wire),
          partnerName: partnerName,
          myNote: myReaction?.note,
          partnerNote: partnerReaction?.note,
          closing: _isToday(data.item, today)
              ? context.l10n.todayReactedCopy
              : context.l10n.revealClosingPast,
          onReact: _react,
          onNote: () => _editNote(myReaction?.note),
        );
    }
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
  const _TopBar({required this.onClose, required this.closeLabel, this.notice});

  final VoidCallback onClose;
  final String closeLabel;
  final String? notice;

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
            icon: AtchaIcons.close,
            semanticLabel: closeLabel,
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
        ],
      ),
    );
  }
}

/// Scrollable content over a bottom action area in the thumb zone.
class _Page extends StatelessWidget {
  const _Page({required this.children, this.bottom});

  final List<Widget> children;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AtchaSpace.gutter,
              AtchaSpace.lg,
              AtchaSpace.gutter,
              AtchaSpace.x2l,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AtchaSpace.readable,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: children,
                ),
              ),
            ),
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

/// Eyebrow + serif prompt, the header every phase shares.
class _PromptHeader extends StatelessWidget {
  const _PromptHeader({required this.eyebrow, required this.prompt});

  final List<String> eyebrow;
  final String prompt;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Eyebrow.parts(eyebrow),
        const SizedBox(height: AtchaSpace.lg),
        Semantics(
          header: true,
          child: Text(
            prompt,
            style: context.type.title2.copyWith(color: colors.textPrimary),
            textScaler: AtchaType.displayScaler(context),
          ),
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

class _ComposeBody extends StatelessWidget {
  const _ComposeBody({
    required this.eyebrow,
    required this.prompt,
    required this.composer,
    required this.reassurance,
    required this.actionLabel,
    required this.onSubmit,
    this.lead,
  });

  final List<String> eyebrow;
  final String prompt;
  final String? lead;
  final Widget composer;
  final String reassurance;
  final String actionLabel;
  final VoidCallback? onSubmit;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    return _Page(
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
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
                  reassurance,
                  style: type.caption.copyWith(color: colors.textTertiary),
                ),
              ),
            ],
          ),
          const SizedBox(height: AtchaSpace.md),
          AtchaButton.primary(label: actionLabel, onPressed: onSubmit),
        ],
      ),
      children: [
        QuestionCard(
          eyebrow: eyebrow,
          prompt: prompt,
          hero: false,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (lead != null) ...[
                Text(
                  lead!,
                  style: type.body.copyWith(color: colors.textSecondary),
                ),
                const SizedBox(height: AtchaSpace.lg),
              ],
              composer,
            ],
          ),
        ),
      ],
    );
  }
}

// ───────────────────────────── locked ─────────────────────────────

class _LockedBody extends StatelessWidget {
  const _LockedBody({
    required this.eyebrow,
    required this.prompt,
    required this.you,
    required this.partner,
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
  });

  final List<String> eyebrow;
  final String prompt;
  final AnswerSide you;
  final AnswerSide partner;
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
              icon: AtchaIcons.didntKnow,
              onPressed: onPredict,
            )
          : AtchaButton.secondary(label: l10n.commonDone, onPressed: onDone),
      children: [
        QuestionCard(
          eyebrow: eyebrow,
          prompt: prompt,
          hero: false,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AnswerQuote(
                side: you,
                text: yourText,
                maxLines: 4,
                trailing: AtchaButton.tertiary(
                  label: l10n.answerEdit,
                  compact: true,
                  onPressed: onEdit,
                ),
              ),
              if (status != null) ...[
                const SizedBox(height: AtchaSpace.md),
                status,
              ],
              if (predictionText != null) ...[
                const SizedBox(height: AtchaSpace.lg),
                _PredictionPeek(
                  text: predictionText!,
                  onEdit: onEditPrediction,
                ),
              ],
              if (connected) ...[
                const SizedBox(height: AtchaSpace.x2l),
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    start: AtchaSpace.x3l,
                  ),
                  child: LockedAnswer(side: partner, answered: partnerAnswered),
                ),
              ],
              const SizedBox(height: AtchaSpace.xl),
              Text(
                copy,
                style: type.bodySmall.copyWith(color: colors.textSecondary),
              ),
            ],
          ),
        ),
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
      padding: const EdgeInsetsDirectional.only(start: AtchaSpace.lg),
      decoration: BoxDecoration(
        border: BorderDirectional(
          start: BorderSide(color: colors.borderSubtle),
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
                    style: type.caption.copyWith(color: colors.textTertiary),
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

/// The screen's single inverse surface, full height so "Cevapları aç" sits
/// in the thumb zone; one oxblood hairline is the only accent.
class _RevealReadyBody extends StatelessWidget {
  const _RevealReadyBody({
    required this.eyebrow,
    required this.prompt,
    required this.busy,
    required this.onReveal,
  });

  final List<String> eyebrow;
  final String prompt;
  final bool busy;
  final VoidCallback onReveal;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AtchaSpace.gutter,
        AtchaSpace.lg,
        AtchaSpace.gutter,
        AtchaSpace.lg,
      ),
      child: HeroCard(
        padding: const EdgeInsets.fromLTRB(
          AtchaSpace.xl,
          AtchaSpace.x2l,
          AtchaSpace.xl,
          AtchaSpace.xl,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Eyebrow.parts(
                      eyebrow,
                      color: colors.textOnInverseSecondary,
                    ),
                    const SizedBox(height: AtchaSpace.lg),
                    Semantics(
                      header: true,
                      child: Text(
                        prompt,
                        style: type.display.copyWith(
                          color: colors.textOnInverse,
                        ),
                        textScaler: AtchaType.displayScaler(context),
                      ),
                    ),
                    const Spacer(),
                    const SizedBox(height: AtchaSpace.x2l),
                    // Both answers, still closed: the lines the reveal
                    // dissolves into words. Position tells you from them.
                    const ExcludeSemantics(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          PlaceholderLines(),
                          SizedBox(height: AtchaSpace.lg),
                          Padding(
                            padding: EdgeInsetsDirectional.only(
                              start: AtchaSpace.x3l,
                            ),
                            child: PlaceholderLines(),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    const SizedBox(height: AtchaSpace.x2l),
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        l10n.todayBothAnsweredCopy,
                        style: type.body.copyWith(
                          color: colors.textOnInverseSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(height: AtchaSpace.xl),
                    const AccentRule(),
                    const SizedBox(height: AtchaSpace.x2l),
                    AtchaButton.primary(
                      label: l10n.todayReveal,
                      loading: busy,
                      onPressed: onReveal,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ───────────────────────────── revealed ─────────────────────────────

/// Largest text scale at which the reactions stay pinned in the thumb zone.
const double _pinReactionsUpToScale = 1.3;

class _RevealedBody extends StatelessWidget {
  const _RevealedBody({
    super.key,
    required this.eyebrow,
    required this.prompt,
    required this.you,
    required this.partner,
    required this.yourText,
    required this.partnerText,
    required this.animate,
    required this.onRevealed,
    required this.predictions,
    required this.myReaction,
    required this.partnerReaction,
    required this.partnerName,
    required this.myNote,
    required this.partnerNote,
    required this.closing,
    required this.onReact,
    required this.onNote,
  });

  final List<String> eyebrow;
  final String prompt;
  final AnswerSide you;
  final AnswerSide partner;
  final String yourText;
  final String partnerText;
  final bool animate;
  final VoidCallback onRevealed;
  final Widget? predictions;
  final AtchaReaction? myReaction;
  final AtchaReaction? partnerReaction;
  final String partnerName;
  final String? myNote;
  final String? partnerNote;
  final String closing;
  final ValueChanged<AtchaReaction?> onReact;
  final VoidCallback onNote;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    final reacted = myReaction != null || myNote != null;
    // At large text sizes a pinned 4-row reaction stack would leave no room
    // for the answers; the reactions then follow the pair inline.
    final pinned =
        !reacted &&
        MediaQuery.textScalerOf(context).scale(1) <= _pinReactionsUpToScale;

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

    return _Page(
      // Before you react, the reactions wait in the thumb zone. After, the
      // page settles into one calm read that ends on the closing line.
      bottom: !pinned
          ? null
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.todayRevealedCopy,
                  style: type.bodySmall.copyWith(color: colors.textSecondary),
                ),
                const SizedBox(height: AtchaSpace.md),
                reactions,
                const SizedBox(height: AtchaSpace.xs),
                note,
              ],
            ),
      children: [
        _PromptHeader(eyebrow: eyebrow, prompt: prompt),
        const SizedBox(height: AtchaSpace.x2l),
        RevealPair(
          you: you,
          yourAnswer: yourText,
          partner: partner,
          partnerAnswer: partnerText,
          animate: animate,
          accentRule: myReaction == null,
          onRevealed: onRevealed,
        ),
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
          predictions!,
        ],
        if (!pinned && !reacted) ...[
          const SizedBox(height: AtchaSpace.x2l),
          Text(
            l10n.todayRevealedCopy,
            style: type.bodySmall.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: AtchaSpace.md),
          reactions,
          const SizedBox(height: AtchaSpace.xs),
          note,
        ],
        if (reacted) ...[
          const SizedBox(height: AtchaSpace.x2l),
          reactions,
          const SizedBox(height: AtchaSpace.xs),
          note,
          const SizedBox(height: AtchaSpace.x2l),
          Semantics(
            liveRegion: true,
            child: Text(
              closing,
              style: type.quote.copyWith(color: colors.textPrimary),
            ),
          ),
        ],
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
