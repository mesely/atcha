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
import '../../discuss/presentation/discussion_providers.dart';
import '../../session/domain/session_snapshot.dart';
import '../../session/presentation/session_controller.dart';
import '../../together/data/presence.dart';
import '../../together/data/together_repository.dart';
import '../../together/presentation/notes.dart';
import '../data/answer_draft_store.dart';
import '../data/answer_outbox.dart';
import '../domain/activity_item.dart';
import '../domain/answer_phase.dart';
import '../domain/answer_rules.dart';
import '../domain/pending_answer.dart';
import 'answer_controller.dart';
import 'answer_intent.dart';
import 'answer_text.dart';
import 'format_identity.dart';
import 'saved_reveals.dart';
import 'widgets/answer_bodies.dart';
import 'widgets/answer_composer.dart';
import 'widgets/answer_frame.dart';
import 'widgets/flag_pick.dart';
import 'widgets/reveal_body.dart';
import 'widgets/save_toggle.dart';
import 'widgets/why_this_question.dart';

/// How often a locked item re-checks whether the partner answered.
const answerStatusPollInterval = Duration(seconds: 30);

/// The focused flow for one item: compose → locked → reveal-ready →
/// revealed (reactions, then the conversation). Close is always available;
/// leaving keeps the draft.
class AnswerScreen extends ConsumerStatefulWidget {
  const AnswerScreen({super.key, required this.itemId});

  final String itemId;

  @override
  ConsumerState<AnswerScreen> createState() => _AnswerScreenState();
}

class _AnswerScreenState extends ConsumerState<AnswerScreen> {
  final _text = TextEditingController();

  AnswerValue? _value;

  /// Composer seeded from the draft / current answer.
  bool _seeded = false;
  bool _editing = false;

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
    unawaited(_togetherSub?.cancel());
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
  }

  void _setComposer(AnswerValue? value) {
    _value = value;
    if (value is TextAnswer) _text.text = value.text;
  }

  void _saveDraft() {
    final userId = ref.read(sessionProvider).value?.userId;
    if (userId == null) return;
    unawaited(
      ref
          .read(answerDraftStoreProvider)
          .write(userId, _itemId, AnswerDraft(value: _value)),
    );
  }

  // ───────────────────────────── actions ─────────────────────────────

  Future<void> _submit({
    required AnswerData data,
    required AnswerValue value,
    required bool firstAnswer,
  }) async {
    if (!_acceptsSubmit(firstAnswer: firstAnswer)) return;
    final normalized = AnswerRules.normalize(value);
    unawaited(HapticFeedback.lightImpact());
    setState(() {
      _optimistic = PendingAnswer(
        outboxId: '',
        itemId: _itemId,
        status: OutboxStatus.queued,
        value: normalized,
      );
      _submittedId = null;
      _editing = false;
    });
    final userId = ref.read(sessionProvider).value?.userId;
    if (userId != null) {
      unawaited(ref.read(answerDraftStoreProvider).clear(userId, _itemId));
    }
    final id = await ref
        .read(answerOutboxProvider)
        .submit(
          itemId: _itemId,
          value: normalized,
          questionId: data.item.questionId,
          note: (_note ?? '').isEmpty ? null : _note,
        );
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
      if (data.item.presentation != null) {
        unawaited(
          ref
              .read(analyticsProvider)
              .track(
                AnalyticsEvent.todayQuestionAnswered,
                props: {
                  AnalyticsProp.presentation: data.item.presentation!.wire,
                },
              ),
        );
      }
    }
  }

  /// Whether a tap on the composer's action is a new submission. A second
  /// tap in the same frame, or a tap on the composer while it fades out
  /// (the old button stays hit-testable during the switch), would otherwise
  /// queue the same answer again under a new client id: a second request,
  /// a second `activity_answered` event, and a needless overwrite.
  bool _acceptsSubmit({required bool firstAnswer}) {
    // Edits are submitted from their own mode, which the submission ends.
    if (!firstAnswer) return _editing;
    if (_optimistic == null && _submittedId == null) return true;
    // Already sent from here: only a refused submission may be redone.
    final pending = ref.read(pendingAnswerProvider(_itemId)).value;
    return pending?.status == OutboxStatus.failed;
  }

  /// The optional note on a pick (1.0.9). Before you answer it rides with
  /// the answer; after, it is saved on its own, still sealed until your
  /// partner answered.
  String? _note;
  bool _noteSeeded = false;
  StreamSubscription<void>? _togetherSub;

  /// Commits the note box: kept with the answer before you answer, saved on
  /// its own after (still sealed until your partner answered).
  Future<bool> _saveNote(AnswerData data, String note) async {
    setState(() => _note = note);
    if (!data.status.myAnswered) return true;
    try {
      await ref.read(togetherRepositoryProvider).setAnswerNote(_itemId, note);
      if (note.isNotEmpty) {
        unawaited(
          ref
              .read(analyticsProvider)
              .track(
                AnalyticsEvent.answerNoteAdded,
                props: {AnalyticsProp.format: data.item.format.name},
              ),
        );
      }
      return true;
    } on Object catch (e) {
      if (mounted) _showFailure(e);
      return false;
    }
  }

  /// "Birlikte açın": your partner opened it for both of you.
  void _listenTogether() {
    _togetherSub ??= ref
        .read(togetherRevealProvider)
        .opened(PresenceSurface.item(_itemId))
        .listen((_) {
          if (!mounted) return;
          final data = ref.read(answerControllerProvider(_itemId)).value;
          if (data == null) return;
          final phase = answerPhase(status: data.status);
          if (phase == AnswerPhase.revealReady) unawaited(_reveal());
        });
  }

  Future<void> _revealTogether() async {
    ref.read(togetherRevealProvider).open(PresenceSurface.item(_itemId));
    unawaited(ref.read(analyticsProvider).track(AnalyticsEvent.togetherReveal));
    await _reveal();
  }

  Future<void> _reveal() async {
    if (_revealBusy) return;
    setState(() => _revealBusy = true);
    final ok = await _controller.reveal();
    if (!mounted) return;
    setState(() => _revealBusy = false);
    setState(() => _notice = ok ? null : context.l10n.failureOffline);
  }

  Future<void> _toggleReaction(
    String activityId,
    String emoji, {
    required bool on,
  }) async {
    setState(() => _notice = null);
    try {
      await ref
          .read(discussionProvider(activityId).notifier)
          .toggleReaction(emoji, on: on);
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
    if (_editing) {
      _cancelEdit();
      return;
    }
    await Navigator.of(context).maybePop();
  }

  void _cancelEdit() {
    setState(() {
      if (_editing) _setComposer(_editBaseline);
      _editing = false;
    });
    final userId = ref.read(sessionProvider).value?.userId;
    if (userId != null) {
      unawaited(ref.read(answerDraftStoreProvider).clear(userId, _itemId));
    }
  }

  void _startEdit(AnswerValue? current) {
    setState(() {
      _editing = true;
      _setComposer(current);
      _editBaseline = current;
    });
  }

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
      if (!_noteSeeded) {
        _noteSeeded = true;
        _note = data.mine?.note;
      }
      _listenTogether();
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
          ? AnswerErrorBody(
              error: asyncData.error!,
              onRetry: () => ref.invalidate(answerControllerProvider(_itemId)),
            )
          : const AnswerLoadingBody();
    } else {
      body = _buildPhase(context, data, phase!, pending, session);
    }

    final l10n = context.l10n;
    final bar = AnswerTopBar(
      notice: _notice,
      onBack: _close,
      backLabel: _editing ? l10n.commonCancel : l10n.commonClose,
      close: _editing,
      title: data == null ? null : _barTitle(context, data, phase!),
      trailing: data == null ? const [] : _barActions(context, data, phase!),
    );

    return PresenceScope(
      surface: PresenceSurface.item(_itemId),
      child: PopScope(
        canPop: !_editing,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) unawaited(_close());
        },
        child: Scaffold(
          body: AnswerChrome(
            bar: bar,
            child: AnimatedSwitcher(
              duration: context.motion.slow,
              switchInCurve: context.motion.curve,
              switchOutCurve: context.motion.curve,
              child: KeyedSubtree(
                key: ValueKey((phase, _editing, data == null)),
                child: body,
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The small centred line of the top bar: what this page is.
  String _barTitle(BuildContext context, AnswerData data, AnswerPhase phase) {
    final l10n = context.l10n;
    if (phase == AnswerPhase.revealed && !_editing) return l10n.revealCompleted;
    final today = ref.read(clockProvider)();
    final eyebrow = itemEyebrow(context, data.item, today: today);
    final label = DailyFace.of(data.item).label(context);
    // An earlier question says which day it was asked.
    return eyebrow.first == l10n.todayEyebrowToday
        ? label
        : '$label · ${eyebrow.first}';
  }

  /// Round actions on the right of the bar.
  List<Widget> _barActions(
    BuildContext context,
    AnswerData data,
    AnswerPhase phase,
  ) {
    final l10n = context.l10n;
    if (phase == AnswerPhase.revealed && !_editing) {
      return [WhyThisQuestionButton(itemId: data.item.id), _saveButton(data)];
    }
    return [
      AnswerBarButton(
        AtIcons.more,
        semanticLabel: l10n.answerMoreWhy,
        onPressed: () => unawaited(
          showAtchaBottomSheet<void>(
            context,
            title: l10n.whyTitle,
            builder: (_) => UncontrolledProviderScope(
              container: ProviderScope.containerOf(context),
              child: WhyThisQuestionSheet(itemId: data.item.id),
            ),
          ),
        ),
      ),
    ];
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

  Widget _buildPhase(
    BuildContext context,
    AnswerData data,
    AnswerPhase phase,
    PendingAnswer? pending,
    SessionSnapshot? session,
  ) {
    final l10n = context.l10n;
    final face = DailyFace.of(data.item);
    final myName = _myName(session);
    final partnerName = _partnerName(session);
    final connected = session?.isConnected ?? true;
    final myValue = pending?.value ?? data.mine?.value;
    final prompt = data.item.prompt.resolve(_lang(context));
    final challenge = face == DailyFace.tinyChallenge
        ? splitChallenge(prompt)
        : null;
    // A tiny challenge asks its reflection large; the task rides along as a
    // line of its own.
    final title = challenge?.$2 ?? prompt;

    String quote(AnswerValue v, {required bool mine}) => answerText(
      context,
      data.item,
      v,
      answererName: mine ? myName : partnerName,
      otherName: mine ? partnerName : myName,
    );

    if (phase == AnswerPhase.compose || _editing) {
      final valueValid = AnswerRules.isValid(data.item, _trimmed(_value));
      final isText = data.item.format == AnswerFormat.text;
      // The composer pushes the button up with the keyboard; the Scaffold
      // below has already made room for it, so the inset is read above.
      final keyboardUp = MediaQuery.viewInsetsOf(this.context).bottom > 0;
      return ComposeBody(
        prompt: title,
        face: face,
        keyboardUp: keyboardUp,
        composer: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (challenge != null) ...[
              Text(
                challenge.$1,
                style: AtType.small.copyWith(color: context.at.ivory2),
              ),
              const SizedBox(height: 14),
            ],
            AnswerComposer(
              item: data.item,
              value: _value,
              textController: _text,
              yourName: myName,
              partnerName: partnerName,
              accent: face.accent(context.colors),
              autofocus: isText,
              onChanged: (v) {
                setState(() => _value = v);
                _saveDraft();
              },
            ),
          ],
        ),
        hint: isText ? l10n.answerHint : null,
        reassurance: connected
            ? l10n.answerPrivacy(partnerName)
            : l10n.answerPrivacySolo,
        note: isText || !connected
            ? null
            : NoteBox(
                initial: _note,
                sealed: !data.status.revealed,
                partnerName: partnerName,
                onChanged: (v) => _note = v,
                onSave: (v) => _saveNote(data, v),
              ),
        actionLabel: _editing ? l10n.answerSaveEdit : l10n.answerSeal,
        onSubmit: valueValid && (!_editing || _editDirty)
            ? () => _submit(data: data, value: _value!, firstAnswer: !_editing)
            : null,
        onLater: _editing ? null : () => unawaited(_close()),
      );
    }

    switch (phase) {
      case AnswerPhase.compose:
      case AnswerPhase.locked:
        return SealedBody(
          face: face,
          prompt: title,
          partnerName: partnerName,
          yourText: myValue == null ? '' : quote(myValue, mine: true),
          partnerAnswered: data.status.partnerAnswered,
          connected: connected,
          activityId: data.item.activityId.isEmpty
              ? null
              : data.item.activityId,
          copy: !connected
              ? l10n.todaySoloAnsweredCopy
              : data.status.partnerAnswered
              ? l10n.todayAlmostCopy(partnerName)
              : l10n.answerSealedBody(partnerName),
          pending: pending,
          onRetry: pending == null || pending.outboxId.isEmpty
              ? null
              : () => unawaited(
                  ref.read(answerOutboxProvider).retry(pending.outboxId),
                ),
          onEdit: () => _startEdit(myValue),
          note: data.item.format == AnswerFormat.text || !connected
              ? null
              : NoteBox(
                  initial: _note,
                  sealed: !data.status.revealed,
                  partnerName: partnerName,
                  onChanged: (v) => _note = v,
                  onSave: (v) => _saveNote(data, v),
                ),
          onDone: () => unawaited(Navigator.of(context).maybePop()),
          onPlay: connected && !data.status.partnerAnswered
              ? () => context.go(Routes.play)
              : null,
          onMemory: connected && !data.status.partnerAnswered
              ? () => unawaited(context.push(Routes.newMemory))
              : null,
        );
      case AnswerPhase.revealReady:
        final together =
            ref
                .watch(partnerPresenceProvider)
                .value
                ?.on(PresenceSurface.item(_itemId)) ??
            false;
        return ReadyBody(
          face: face,
          prompt: title,
          busy: _revealBusy,
          together: together,
          onReveal: together ? _revealTogether : _reveal,
        );
      case AnswerPhase.revealed:
        final mine = data.mine;
        final theirs = data.partner;
        return RevealedBody(
          key: ValueKey('revealed-$_itemId'),
          itemId: data.item.id,
          activityId: data.item.activityId,
          prompt: title,
          myName: myName,
          partnerName: partnerName,
          partnerId: session?.partner?.id ?? theirs?.userId,
          yourText: mine == null ? '' : quote(mine.value, mine: true),
          partnerText: theirs == null ? '' : quote(theirs.value, mine: false),
          yourHearts: _hearts(data.item, mine?.value),
          partnerHearts: _hearts(data.item, theirs?.value),
          yourFlag: flagOf(data.item, mine?.value),
          partnerFlag: flagOf(data.item, theirs?.value),
          yourNote: _note ?? mine?.note,
          partnerNote: theirs?.note,
          short: data.item.format != AnswerFormat.text,
          rank: mine?.value is RankAnswer && theirs?.value is RankAnswer
              ? (
                  item: data.item,
                  mine: (mine!.value as RankAnswer).order,
                  theirs: (theirs!.value as RankAnswer).order,
                )
              : null,
          same: _same(data.item, mine?.value, theirs?.value),
          animate: data.revealing,
          onRevealed: () => unawaited(_controller.revealFinished()),
          onToggleReaction: (emoji, on) =>
              unawaited(_toggleReaction(data.item.activityId, emoji, on: on)),
        );
    }
  }

  /// A Kaç Kalp? answer's hearts, or null for any other answer.
  static int? _hearts(ActivityItem item, AnswerValue? v) =>
      item.hearts && v is ScaleAnswer ? v.value : null;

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
}
