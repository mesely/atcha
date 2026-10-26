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
import '../../discuss/domain/discussion.dart';
import '../../discuss/presentation/discussion_providers.dart';
import '../../discuss/presentation/widgets/contextual_conversation.dart';
import '../../notifications/presentation/widgets/activity_nudge.dart';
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
import 'widgets/answer_composer.dart';
import 'widgets/envelope.dart';
import 'widgets/flag_pick.dart';
import 'widgets/hearts_rank.dart';
import 'widgets/rank_compare.dart';
import 'widgets/reveal_ceremony.dart';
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
          prediction: data.mine?.prediction,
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
          ? _ErrorBody(
              error: asyncData.error!,
              onRetry: () => ref.invalidate(answerControllerProvider(_itemId)),
            )
          : const _LoadingBody();
    } else {
      body = _buildPhase(context, data, phase!, pending, session);
    }

    final face = data == null ? null : DailyFace.of(data.item);
    final colors = context.colors;
    final glow = phase == AnswerPhase.revealReady
        ? colors.champagne
        : (face?.accent(colors) ?? colors.rose);

    return PresenceScope(
      surface: PresenceSurface.item(_itemId),
      child: PopScope(
        canPop: !_editing,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) unawaited(_close());
        },
        child: Scaffold(
          body: Stack(
            children: [
              // The stage light, in the format's hue (champagne when the
              // envelopes are ready).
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
                      closeLabel: _editing
                          ? context.l10n.commonCancel
                          : context.l10n.commonClose,
                      trailing: data != null && phase == AnswerPhase.revealed
                          ? Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                WhyThisQuestionButton(itemId: data.item.id),
                                _saveButton(data),
                              ],
                            )
                          : null,
                    ),
                    Expanded(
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
                  ],
                ),
              ),
            ],
          ),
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
    final prompt = data.item.prompt.resolve(_lang(context));
    final header = _FaceHeader(
      face: face,
      parts: [face.label(context), eyebrow.last],
      prompt: prompt,
      date: eyebrow.first,
      itemId: data.item.id,
      // The topic's art, as on Today's card (the question takes its topic's
      // first look there); the format's object only outside the pool.
      artwork: AtchaArtwork.forTopic(data.item.packId),
    );

    String quote(AnswerValue v, {required bool mine}) => answerText(
      context,
      data.item,
      v,
      answererName: mine ? myName : partnerName,
      otherName: mine ? partnerName : myName,
    );

    if (phase == AnswerPhase.compose || _editing) {
      final valueValid = AnswerRules.isValid(data.item, _trimmed(_value));
      return _ComposeBody(
        header: header,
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
        note: data.item.format == AnswerFormat.text || !connected
            ? null
            : NoteBox(
                initial: _note,
                sealed: !data.status.revealed,
                partnerName: partnerName,
                onChanged: (v) => _note = v,
                onSave: (v) => _saveNote(data, v),
              ),
        actionLabel: _editing ? l10n.answerSaveEdit : l10n.answerSeal,
        actionIcon: _editing ? null : AtchaIcons.letter,
        onSubmit: valueValid && (!_editing || _editDirty)
            ? () => _submit(data: data, value: _value!, firstAnswer: !_editing)
            : null,
      );
    }

    switch (phase) {
      case AnswerPhase.compose:
      case AnswerPhase.locked:
        return _LockedBody(
          header: header,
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
              : l10n.presenceYouAnswered(partnerName),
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
        return _RevealReadyBody(
          header: header,
          busy: _revealBusy,
          together: together,
          onReveal: together ? _revealTogether : _reveal,
        );
      case AnswerPhase.revealed:
        final mine = data.mine;
        final theirs = data.partner;
        return _RevealedBody(
          key: ValueKey('revealed-$_itemId'),
          header: header,
          itemId: data.item.id,
          activityId: data.item.activityId,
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

// ───────────────────────────── frame ─────────────────────────────

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.onClose,
    required this.closeLabel,
    this.notice,
    this.trailing,
  });

  final VoidCallback onClose;
  final String closeLabel;
  final String? notice;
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
            icon: AtchaIcons.close,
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
    this.itemId,
    this.artwork,
    this.compact = false,
  });

  final DailyFace face;
  final AtchaArtwork? artwork;
  final List<String> parts;
  final String prompt;
  final String date;

  /// The item, for "Bu, ilişkinizi nasıl güçlendirir?" under the question.
  final String? itemId;
  final bool compact;

  _FaceHeader get small => _FaceHeader(
    face: face,
    parts: parts,
    prompt: prompt,
    date: date,
    itemId: itemId,
    artwork: artwork,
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
                  style: (compact ? type.questionCompact : type.question)
                      .copyWith(color: colors.textPrimary),
                  // The title's width is the page column minus the art
                  // slot; at large text it eases back so no word breaks.
                  textScaler: AtchaType.wordSafeDisplayScaler(
                    context,
                    text: title,
                    style: compact ? type.questionCompact : type.question,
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
          child: switch (artwork) {
            final a? => SizedBox.square(
              dimension: art,
              child: AtchaArt(a, maxHeight: art),
            ),
            null => ArtObject(
              face.object,
              size: art,
              tilt: 8,
              glowColor: accent,
            ),
          },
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

class _ComposeBody extends StatelessWidget {
  const _ComposeBody({
    required this.header,
    required this.composer,
    required this.reassurance,
    required this.actionLabel,
    required this.onSubmit,
    this.actionIcon,
    this.short = false,
    this.note,
  });

  final _FaceHeader header;
  final Widget composer;

  /// "Not ekle" under a pick (1.0.9); null for written answers.
  final Widget? note;
  final String reassurance;
  final String actionLabel;
  final IconData? actionIcon;
  final VoidCallback? onSubmit;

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
          if (note != null) ...[note!, const SizedBox(height: AtchaSpace.sm)],
          _Reassurance(text: reassurance),
          const SizedBox(height: AtchaSpace.md),
          AtchaButton.primary(
            label: actionLabel,
            icon: actionIcon,
            onPressed: onSubmit,
          ),
        ],
      ),
      children: [
        header,
        const SizedBox(height: AtchaSpace.x2l),
        if (short) const Spacer(),
        composer,
        if (short) const Spacer(),
      ],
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
    required this.partnerAnswered,
    required this.connected,
    required this.copy,
    required this.pending,
    required this.onRetry,
    required this.onEdit,
    this.note,
    required this.onDone,
    this.activityId,
    this.onPlay,
    this.onMemory,
  });

  /// Right after answering, Dürt is part of the flow while the partner
  /// hasn't answered yet.
  final String? activityId;

  final _FaceHeader header;
  final String partnerName;
  final String yourText;
  final bool partnerAnswered;
  final bool connected;
  final String copy;
  final PendingAnswer? pending;
  final VoidCallback? onRetry;
  final VoidCallback onEdit;

  /// "Not ekle" / "Notu düzenle" (1.0.9), still sealed.
  final Widget? note;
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
      bottom: AtchaButton.secondary(label: l10n.commonDone, onPressed: onDone),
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
        if (connected && !partnerAnswered && activityId != null) ...[
          const SizedBox(height: AtchaSpace.md),
          ActivityNudge(activityId: activityId!),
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
              if (note != null) ...[
                const SizedBox(height: AtchaSpace.md),
                note!,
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

// ───────────────────────────── reveal-ready ─────────────────────────────

/// Both envelopes in, lit from behind: the breath before the reveal.
class _RevealReadyBody extends StatelessWidget {
  const _RevealReadyBody({
    required this.header,
    required this.busy,
    required this.onReveal,
    this.together = false,
  });

  final _FaceHeader header;
  final bool busy;
  final VoidCallback onReveal;

  /// You are both on this question right now: one tap opens it on both
  /// phones (Şu an buradayız).
  final bool together;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    return _Page(
      bottom: AtchaButton.primary(
        key: ValueKey(together ? 'reveal-together' : 'reveal'),
        label: together ? l10n.togetherOpen : l10n.todayReveal,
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
                together ? l10n.togetherOpenHint : l10n.readyLead,
                textAlign: TextAlign.center,
                style: type.callout.copyWith(
                  color: together ? colors.rose : colors.textSecondary,
                ),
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
/// time), whether they matched, one line and four one-tap replies that
/// start the conversation, your reactions (any emoji, as many as you
/// like) and the conversation itself.
/// An answer and, right under it, the note its writer added: the context
/// stays with the voice it belongs to.
class _VoiceWithNote extends StatelessWidget {
  const _VoiceWithNote({
    required this.card,
    required this.note,
    required this.noteOwner,
    this.partner = false,
  });

  final Widget card;
  final String? note;
  final String noteOwner;
  final bool partner;

  @override
  Widget build(BuildContext context) {
    final n = note;
    if (n == null || n.isEmpty) return card;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        card,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AtchaSpace.sm),
          child: Semantics(
            label: '$noteOwner: ${context.l10n.noteSemantics(n)}',
            excludeSemantics: true,
            child: ExcludeSemantics(
              child: AnswerNoteLine(note: n, partner: partner, onGlass: true),
            ),
          ),
        ),
      ],
    );
  }
}

class _RevealedBody extends ConsumerWidget {
  const _RevealedBody({
    super.key,
    required this.header,
    required this.itemId,
    required this.activityId,
    required this.myName,
    required this.partnerName,
    required this.partnerId,
    required this.yourText,
    required this.partnerText,
    this.yourHearts,
    this.partnerHearts,
    this.yourFlag,
    this.partnerFlag,
    this.yourNote,
    this.partnerNote,
    required this.short,
    required this.same,
    required this.animate,
    required this.onRevealed,
    required this.onToggleReaction,
    this.rank,
  });

  /// A ranking question once both orders are open: shown as two lists.
  final ({ActivityItem item, List<String> mine, List<String> theirs})? rank;

  final _FaceHeader header;
  final String itemId;
  final String activityId;
  final String myName;
  final String partnerName;
  final String? partnerId;
  final String yourText;
  final String partnerText;
  final int? yourHearts;
  final int? partnerHearts;

  /// A Red/Green answer: the flag raised (`'red'` / `'green'`), drawn instead
  /// of its words.
  final String? yourFlag;
  final String? partnerFlag;

  /// The notes on the two answers (1.0.9), once both are open.
  final String? yourNote;
  final String? partnerNote;

  /// Picks (options, scale, people) rather than written answers.
  final bool short;
  final bool? same;
  final bool animate;
  final VoidCallback onRevealed;
  final void Function(String emoji, bool on) onToggleReaction;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final discussion = ref.watch(discussionProvider(activityId)).value;
    final reactions =
        discussion?.summary.reactions ?? const <ReactionSummary>[];

    final after = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (same != null) ...[
          const SizedBox(height: AtchaSpace.xl),
          AgreeLine(same: same!),
        ],
        // The two of you over the answers: landing together is a celebration,
        // otherwise a conversation about it waits.
        const SizedBox(height: AtchaSpace.lg),
        Center(
          child: LoveFigure(
            same == true
                ? pickLove(LoveSpot.result, loveClock())
                : pickLove(LoveSpot.discussEnd, loveClock()),
            height: same == true ? 168 : 128,
          ),
        ),
        const SizedBox(height: AtchaSpace.lg),
        RevealBridge(itemId: itemId, activityId: activityId),
        const SizedBox(height: AtchaSpace.xl),
        EmojiReactionBar(
          reactions: [
            for (final r in reactions)
              AtchaEmojiReaction(
                emoji: r.emoji,
                count: r.count,
                mine: r.mine,
                partner: partnerId != null && r.userIds.contains(partnerId),
              ),
          ],
          partnerName: partnerName,
          onToggle: onToggleReaction,
        ),
        const SizedBox(height: AtchaSpace.x2l),
        ContextualConversation(activityId: activityId),
      ],
    );

    // Double tap an answer: a heart, once (it never takes it back). Only the
    // answers listen, so no control is ever kept waiting for a second tap.
    final hearted = reactions.any((r) => r.mine && r.emoji == '❤️');
    Widget liked(Widget child) => _LikeOnDoubleTap(
      liked: hearted,
      onLike: () => onToggleReaction('❤️', true),
      child: child,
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
          yours: liked(
            rank == null
                ? _VoiceWithNote(
                    note: yourNote,
                    noteOwner: myName,
                    card: VoiceCard(
                      name: myName,
                      label: myName,
                      role: AvatarRole.you,
                      text: yourText,
                      short: short,
                      visual: yourHearts != null
                          ? HeartsAnswer(value: yourHearts!, size: 30)
                          : yourFlag == null
                          ? null
                          : FlagPick(flag: yourFlag!, label: yourText),
                    ),
                  )
                : _VoiceWithNote(
                    note: yourNote,
                    noteOwner: myName,
                    card: RankColumn(
                      item: rank!.item,
                      order: rank!.mine,
                      other: rank!.theirs,
                      name: myName,
                      role: AvatarRole.you,
                    ),
                  ),
          ),
          theirs: liked(
            rank == null
                ? _VoiceWithNote(
                    note: partnerNote,
                    noteOwner: partnerName,
                    partner: true,
                    card: VoiceCard(
                      name: partnerName,
                      label: partnerName,
                      role: AvatarRole.partner,
                      text: partnerText,
                      short: short,
                      visual: partnerHearts != null
                          ? HeartsAnswer(value: partnerHearts!, size: 30)
                          : partnerFlag == null
                          ? null
                          : FlagPick(flag: partnerFlag!, label: partnerText),
                    ),
                  )
                : _VoiceWithNote(
                    note: partnerNote,
                    noteOwner: partnerName,
                    partner: true,
                    card: RankColumn(
                      item: rank!.item,
                      order: rank!.theirs,
                      other: rank!.mine,
                      name: partnerName,
                      role: AvatarRole.partner,
                    ),
                  ),
          ),
          after: after,
        ),
      ],
    );
  }
}

/// An answer that takes a double tap as a like.
class _LikeOnDoubleTap extends StatelessWidget {
  const _LikeOnDoubleTap({
    required this.liked,
    required this.onLike,
    required this.child,
  });

  final bool liked;
  final VoidCallback onLike;
  final Widget child;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.translucent,
    onDoubleTap: () {
      if (liked) return;
      unawaited(AtchaHaptics.light());
      onLike();
    },
    child: child,
  );
}
