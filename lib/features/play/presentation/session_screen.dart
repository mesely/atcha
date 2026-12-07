import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/analytics/analytics.dart';
import '../../../core/offline/connectivity.dart';
import '../../../core/supabase/failure.dart';
import '../../../design/art/art.dart' show AtchaStateKind;
import '../../../design/design.dart';
import '../../question/data/answer_draft_store.dart';
import '../../question/domain/activity_item.dart';
import '../../question/domain/answer_rules.dart';
import '../../session/presentation/session_controller.dart';
import '../../together/data/presence.dart';
import '../../together/presentation/notes.dart';
import '../data/play_repository.dart';
import '../domain/game_session.dart';
import 'game_result_screen.dart';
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
  const SessionScreen({super.key, required this.activityId, this.thenItemId});

  final String activityId;

  /// Today's flow (1.2): the warm-up hands over to the day's question. Once
  /// your last card is sent, the round offers this item next instead of its
  /// result (which is still one tap away on Today).
  final String? thenItemId;

  @override
  ConsumerState<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends ConsumerState<SessionScreen> {
  // Everything typed or picked is kept per item, so the next card never
  // starts with the last one's choice, even for a frame.
  final _values = <String, AnswerValue?>{};
  final _texts = <String, TextEditingController>{};

  /// Items whose pick changed on this screen (drafts to send at the end).
  final _changed = <String>{};

  /// The optional note per item (1.0.9), sealed with its answer.
  final _notes = <String, String>{};

  Timer? _poll;
  Timer? _advance;
  int? _position;
  bool _finished = false;
  bool _finishing = false;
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

  AnswerDraftStore get _drafts => ref.read(answerDraftStoreProvider);

  /// A pick is a draft until you finish the round: you can go back and
  /// change any answer that has not opened yet. Drafts live on the phone
  /// (a restart keeps them) and go out together at the end.
  void _pick(GameRoundData data, ActivityItem item, AnswerValue? value) {
    if (_finishing || item.status.revealed) return;
    _advance?.cancel();
    setState(() {
      _values[item.id] = value;
      _changed.add(item.id);
    });
    unawaited(
      _drafts.write(
        data.userId,
        item.id,
        AnswerDraft(value: value, note: _notes[item.id]),
      ),
    );
    final last = _position == data.session.items.length - 1;
    // Quick picks move on by themselves, except on the last card (it waits
    // for "Gönder", so the whole round can still be looked over) and on a
    // card with a note (you are taking your time there).
    final noted = (_notes[item.id] ?? '').isNotEmpty;
    if (_quick(item) && value != null && !last && !noted) {
      _advance = Timer(const Duration(milliseconds: 230), () {
        if (mounted) unawaited(_next());
      });
    }
  }

  /// The note box of this card: the optional context for it. Sealed with the
  /// answer until your partner has answered it too. Entering the box stops the
  /// card from moving on by itself.
  Future<bool> _saveNote(
    GameRoundData data,
    ActivityItem item,
    String note,
  ) async {
    setState(() {
      _notes[item.id] = note;
      _changed.add(item.id);
    });
    unawaited(
      _drafts.write(
        data.userId,
        item.id,
        AnswerDraft(value: _values[item.id], note: note),
      ),
    );
    return true;
  }

  /// A card answered with one tap moves on by itself; words and a ladder
  /// are finished with a button.
  bool _quick(ActivityItem item) =>
      item.format != AnswerFormat.text && item.format != AnswerFormat.rank;

  bool _valid(ActivityItem item) {
    final v = _values[item.id];
    return AnswerRules.isValid(
      item,
      v == null ? null : AnswerRules.normalize(v),
    );
  }

  /// Answered, as far as this screen knows: on the server, on its way, or
  /// a draft that is ready to send.
  bool _answered(GameRoundData data, ActivityItem item) =>
      item.status.myAnswered || data.sent.contains(item.id) || _valid(item);

  Future<void> _next({bool skipped = false}) async {
    _advance?.cancel();
    final data = ref.read(gameRoundProvider(widget.activityId)).value;
    if (data == null || _finishing) return;
    final pos = _position ?? 0;
    final current = data.session.items[pos];
    if (skipped && !_answered(data, current)) {
      unawaited(
        ref.read(analyticsProvider).track(AnalyticsEvent.roundItemSkipped),
      );
    }
    if (pos < data.session.items.length - 1) {
      setState(() => _position = pos + 1);
      return;
    }
    await _finish(data);
  }

  /// The end of the round: every draft goes out through the outbox (the
  /// server stays the judge of what is final), and what was left blank is
  /// skipped after asking once.
  Future<void> _finish(GameRoundData data) async {
    final items = data.session.items;
    final unanswered = [
      for (final i in items)
        if (!_answered(data, i)) i.id,
    ];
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
          () => _position = items.indexWhere((i) => unanswered.contains(i.id)),
        );
        return;
      }
    }
    setState(() => _finishing = true);
    try {
      for (final item in items) {
        final value = _values[item.id];
        if (value == null || item.status.revealed || !_valid(item)) continue;
        final fresh = !item.status.myAnswered && !data.sent.contains(item.id);
        if (!fresh && !_changed.contains(item.id)) continue;
        await _controller.submit(
          item,
          AnswerRules.normalize(value),
          note: _notes[item.id],
        );
        unawaited(_drafts.clear(data.userId, item.id));
        unawaited(
          ref
              .read(analyticsProvider)
              .track(
                AnalyticsEvent.roundItemAnswered,
                props: {AnalyticsProp.format: item.format.name},
              ),
        );
      }
      if (unanswered.isNotEmpty) {
        await ref
            .read(playRepositoryProvider)
            .skipItems(widget.activityId, unanswered);
      }
    } on Object catch (e) {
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
        return AtPage(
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
      return const AtPage(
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
      _values.putIfAbsent(
        item.id,
        () =>
            _drafts.read(data.userId, item.id)?.value ??
            data.mine(item.id)?.value,
      );
      if (!_notes.containsKey(item.id)) {
        final draftNote = _drafts.read(data.userId, item.id)?.note;
        final note = draftNote ?? item.myNote;
        if (note != null) _notes[item.id] = note;
      }
      final stored = _values[item.id];
      if (item.format == AnswerFormat.text &&
          _text(item.id).text.isEmpty &&
          stored is TextAnswer) {
        // The caret after the words: a selection set here keeps a drag
        // handle from showing under a draft that was only reopened.
        _text(item.id).value = TextEditingValue(
          text: stored.text,
          selection: TextSelection.collapsed(offset: stored.text.length),
        );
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
    } else if (_finished && widget.thenItemId != null) {
      body = _FlowBridge(
        onNext: () =>
            context.pushReplacement(Routes.answer(widget.thenItemId!)),
        onLater: () => unawaited(Navigator.of(context).maybePop()),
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
        bottom: AtButton(
          label: l10n.commonDone,
          kind: AtButtonKind.canvas,
          onPressed: () => unawaited(Navigator.of(context).maybePop()),
        ),
      );
    } else {
      body = GameResultScreen(activityId: widget.activityId);
    }
    // The hand-off from the last card to the result: a short cross-fade.
    // The round is announced to your partner while it is open (presence).
    return PresenceScope(
      surface: PresenceSurface.activity(widget.activityId),
      child: AnimatedSwitcher(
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
    final total = data.session.items.length;
    final index = (_position ?? 0) + 1;
    final current = _values[item.id];
    final valid = _valid(item);
    final last = index == total;
    // Quick picks move on by themselves; text, a ladder and the last card
    // have a button (and so does a card with a note: it no longer moves on
    // alone).
    final button = !_quick(item) || last;
    // With the keyboard up the button rides above it alone; the two quiet
    // ways around it come back with the room.
    final typing = MediaQuery.viewInsetsOf(context).bottom > 0;

    final turn = RoundTurn(
      look: look,
      item: item,
      value: current,
      onChanged: (v) => _pick(data, item, v),
      textController: _text(item.id),
      myName: myName,
      partnerName: partnerName,
      index: index,
      total: total,
    );

    return RoundStage(
      look: look,
      title: gameTitle,
      onExit: () => unawaited(Navigator.of(context).maybePop()),
      // A short card sits in the middle of the page, not under the bar with
      // a band of empty canvas beneath it.
      center: true,
      // A ladder ends close to the "Devam" it fills.
      lean: item.format == AnswerFormat.rank ? .7 : 0,
      // Your partner shows up once they have played a card; before that
      // there is nothing to say.
      presence: data.session.partnerAnsweredCount == 0
          ? null
          : PartnerPresence(
              partnerName: partnerName,
              done: data.session.partnerAnsweredCount,
              total: total,
            ),
      trailing: RoundOrbit(
        look: look,
        index: index,
        total: total,
        partner: data.session.partnerAnsweredCount,
      ),
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (button || (_notes[item.id] ?? '').isNotEmpty)
            AtButton(
              label: last && _finishing
                  ? l10n.sessionSending
                  : last
                  ? l10n.sessionSend
                  : l10n.sessionNext,
              kind: AtButtonKind.canvas,
              onPressed: valid && !_finishing ? _next : null,
            ),
          if (!typing) ...[
            const SizedBox(height: 4),
            // Side by side while both fit; stacked (long words, large text)
            // instead of running off the screen.
            OverflowBar(
              alignment: MainAxisAlignment.spaceBetween,
              overflowAlignment: OverflowBarAlignment.center,
              children: [
                // On the first card there is nowhere back to: no link at
                // all rather than a dead one ("Atla" keeps its side).
                if (index > 1)
                  _RoundLink(
                    label: l10n.roundPrevious,
                    onPressed: _finishing
                        ? null
                        : () {
                            _advance?.cancel();
                            setState(() => _position = index - 2);
                          },
                  )
                else
                  const SizedBox.shrink(),
                _RoundLink(
                  label: last ? l10n.roundFinish : l10n.roundSkip,
                  onPressed: _finishing ? null : () => _next(skipped: true),
                ),
              ],
            ),
          ],
        ],
      ),
      child: RoundSwitcher(
        child: KeyedSubtree(
          key: ValueKey(item.id),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              RoundComposer(turn: turn),
              // "Not ekle" sits with the card (it scrolls with it), never
              // in the fixed bar where it would crowd the main action. A
              // ladder takes one once it is whole: until then its own line
              // under it says what a tap does.
              if (item.format != AnswerFormat.text &&
                  !item.status.revealed &&
                  (item.format != AnswerFormat.rank ||
                      valid ||
                      (_notes[item.id] ?? item.myNote ?? '').isNotEmpty))
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Align(
                    alignment: AlignmentDirectional.center,
                    child: NoteBox(
                      key: ValueKey('note-${item.id}'),
                      initial: _notes[item.id] ?? item.myNote,
                      sealed: !item.status.revealed,
                      partnerName: partnerName,
                      enabled: !_finishing,
                      onFocus: () => _advance?.cancel(),
                      onChanged: (v) {
                        _notes[item.id] = v;
                        _changed.add(item.id);
                      },
                      onSave: (v) => _saveNote(data, item, v),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A quiet way around the round ("Önceki", "Atla"): the board's dashed link,
/// dimmed while there is nowhere to go.
/// The warm-up is done: the day's question is next. An invitation with one
/// way on and one way out, never an automatic jump.
class _FlowBridge extends StatelessWidget {
  const _FlowBridge({required this.onNext, required this.onLater});

  final VoidCallback onNext;
  final VoidCallback onLater;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    return AtPage(
      key: const ValueKey('flow-bridge'),
      exit: AtchaPageExit.close,
      children: [
        const SizedBox(height: 24),
        const Center(child: AtObject('letter', AtHue.saffron, size: 96)),
        const SizedBox(height: 22),
        AtEyebrow(l10n.flowBridgeEyebrow),
        const SizedBox(height: 8),
        Text.rich(
          atRich(l10n.flowBridgeTitle, AtType.h2.copyWith(color: at.ivory)),
          textScaler: AtchaType.displayScaler(context),
        ),
        const SizedBox(height: 28),
        AtButton(
          key: const ValueKey('flow-bridge-next'),
          label: l10n.flowBridgeNext,
          kind: AtButtonKind.canvas,
          onPressed: onNext,
        ),
        const SizedBox(height: 6),
        Center(child: AtLink(l10n.flowBridgeLater, onPressed: onLater)),
      ],
    );
  }
}

class _RoundLink extends StatelessWidget {
  const _RoundLink({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: onPressed == null ? .38 : 1,
    child: AtLink(label, onPressed: onPressed),
  );
}

class _RoundSkeleton extends StatelessWidget {
  const _RoundSkeleton();

  @override
  Widget build(BuildContext context) {
    return Skeleton(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SkeletonBox(width: 120, height: 12),
          const SizedBox(height: 14),
          const SkeletonBox(height: 28),
          const SizedBox(height: 8),
          const SkeletonBox(width: 220, height: 28),
          const SizedBox(height: 32),
          for (var i = 0; i < 3; i++) ...[
            const SkeletonBox(
              height: 60,
              radius: BorderRadius.all(Radius.circular(18)),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}
