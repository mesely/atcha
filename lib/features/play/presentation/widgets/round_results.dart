import 'dart:async';
import 'dart:math' as math;

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../design/design.dart';
import '../../../question/data/answer_repository.dart';
import '../../../question/domain/activity_item.dart';
import '../../../question/domain/item_outcome.dart';
import '../../domain/game_session.dart';
import '../../domain/round_result.dart';
import '../play_providers.dart';
import 'rounds/reveal_card.dart';
import 'rounds/round_look.dart';
import 'rounds/round_stage.dart';
import 'rounds/round_summary.dart';

/// Reactions on one revealed round item (readable only after the reveal).
final roundItemReactionsProvider = FutureProvider.autoDispose
    .family<List<ReactionRecord>, String>(
      (ref, itemId) =>
          ref.watch(answerRepositoryProvider).fetchReactions(itemId),
    );

/// The end of a round as a deck you step through together: each card
/// starts sealed and flips open to both answers (and how each guess went);
/// a free-text guess about you waits for your verdict ("Bildi / Çok yakın
/// / Bilemedi", half a point for close); each card takes a reaction. The
/// last card is the summary: what you found out, never who won.
class RoundResults extends ConsumerStatefulWidget {
  const RoundResults({
    super.key,
    required this.data,
    required this.look,
    required this.gameTitle,
    required this.myName,
    required this.partnerName,
    required this.onOpenItem,
    required this.onRefresh,
    required this.onPlayAgain,
    required this.onBackToPlay,
  });

  final GameRoundData data;
  final RoundLook look;
  final String gameTitle;
  final String myName;
  final String partnerName;
  final ValueChanged<String> onOpenItem;
  final Future<void> Function() onRefresh;
  final VoidCallback onPlayAgain;
  final VoidCallback onBackToPlay;

  @override
  ConsumerState<RoundResults> createState() => _RoundResultsState();
}

class _RoundResultsState extends ConsumerState<RoundResults> {
  final _pages = PageController();
  final _confetti = ConfettiController(
    duration: const Duration(milliseconds: 900),
  );
  late final Set<String> _opened = {
    for (final i in widget.data.session.items)
      if (i.status.myOpened) i.id,
  };
  final _verdicts = <String, PredictionResult>{};
  final _judging = <String>{};

  /// Your reaction per item, set here before the server confirms it.
  final _myReactions = <String, ReactionKind?>{};
  int _index = 0;
  bool _celebrated = false;

  AnswerRepository get _repo => ref.read(answerRepositoryProvider);

  List<ActivityItem> get _items => widget.data.session.items;

  @override
  void dispose() {
    _pages.dispose();
    _confetti.dispose();
    super.dispose();
  }

  /// The round with your verdicts applied.
  GameSession get _session {
    final s = widget.data.session;
    if (_verdicts.isEmpty) return s;
    return GameSession(
      id: s.id,
      gameTypeId: s.gameTypeId,
      packId: s.packId,
      items: s.items,
      outcomes: {
        ...s.outcomes,
        for (final e in _verdicts.entries)
          e.key: (s.outcomes[e.key] ?? const ItemOutcome())
              .withPartnerPrediction(e.value),
      },
      createdAt: s.createdAt,
      completedAt: s.completedAt,
      createdByMe: s.createdByMe,
    );
  }

  void _open(ActivityItem item) {
    if (_opened.contains(item.id)) return;
    unawaited(AtchaHaptics.success());
    setState(() => _opened.add(item.id));
    unawaited(() async {
      try {
        await _repo.markOpened(item.id);
      } on Object {
        // Bookkeeping only; the card is open on screen.
      }
    }());
  }

  void _go(int page) {
    if (context.reduceMotion) {
      _pages.jumpToPage(page);
    } else {
      unawaited(
        _pages.animateToPage(
          page,
          duration: context.motion.slow,
          curve: AtchaMotion.emphasized,
        ),
      );
    }
  }

  void _onPage(int page) {
    setState(() => _index = page);
    if (page == _items.length && !_celebrated) {
      _celebrated = true;
      if (_celebrates() && !context.reduceMotion) _confetti.play();
    }
  }

  /// Rare on purpose: a round where you knew each other (almost) by heart,
  /// or landed together on everything.
  bool _celebrates() {
    final r = RoundResult.of(_session);
    if (r.isPrediction) {
      return r.togetherOutOf >= 4 &&
          r.togetherHalfPoints >= 0.8 * 2 * r.togetherOutOf;
    }
    return r.compared >= 3 && r.same == r.compared;
  }

  Future<void> _judge(ActivityItem item, PredictionVerdict verdict) async {
    if (_judging.contains(item.id)) return;
    setState(() => _judging.add(item.id));
    try {
      await _repo.judgePrediction(item.id, verdict);
      if (!mounted) return;
      unawaited(AtchaHaptics.selection());
      setState(() {
        _verdicts[item.id] = switch (verdict) {
          PredictionVerdict.exact => PredictionResult.hit,
          PredictionVerdict.close => PredictionResult.close,
          PredictionVerdict.miss => PredictionResult.miss,
        };
      });
      unawaited(widget.onRefresh());
    } on Object {
      if (mounted) {
        Toast.show(context, context.l10n.deckSaveFailed, kind: ToastKind.error);
      }
    } finally {
      if (mounted) setState(() => _judging.remove(item.id));
    }
  }

  Future<void> _react(
    ActivityItem item,
    AtchaReaction? reaction,
    String? note,
  ) async {
    final had = _myReactions.containsKey(item.id);
    final before = _myReactions[item.id];
    final kind = ReactionKind.parse(reaction?.apiValue);
    setState(() => _myReactions[item.id] = kind);
    try {
      await _repo.react(item.id, kind: kind, note: note);
    } on Object {
      if (!mounted) return;
      setState(() {
        if (had) {
          _myReactions[item.id] = before;
        } else {
          _myReactions.remove(item.id);
        }
      });
      Toast.show(context, context.l10n.deckSaveFailed, kind: ToastKind.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final items = _items;
    final pages = items.length + 1;
    final onSummary = _index >= items.length;
    final world = widget.look.world(context);
    final session = _session;

    final Widget bottom;
    if (onSummary) {
      bottom = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AtchaButton.primary(
            label: l10n.sessionPlayAgain,
            onPressed: widget.onPlayAgain,
          ),
          const SizedBox(height: AtchaSpace.sm),
          AtchaButton.tertiary(
            label: l10n.sessionBackToPlay,
            expand: true,
            onPressed: widget.onBackToPlay,
          ),
        ],
      );
    } else {
      final item = items[_index];
      final opened = _opened.contains(item.id);
      final last = _index == items.length - 1;
      bottom = Row(
        children: [
          AtchaIconButton(
            icon: AtchaIcons.back,
            style: AtchaIconButtonStyle.glass,
            semanticLabel: l10n.deckPrevious,
            onPressed: _index == 0 ? null : () => _go(_index - 1),
          ),
          const SizedBox(width: AtchaSpace.md),
          Expanded(
            child: AtchaButton.primary(
              label: !opened
                  ? l10n.deckOpen
                  : last
                  ? l10n.deckToSummary
                  : l10n.deckNext,
              onPressed: !opened ? () => _open(item) : () => _go(_index + 1),
            ),
          ),
        ],
      );
    }

    return Stack(
      children: [
        RoundStage(
          look: widget.look,
          title: widget.gameTitle,
          onExit: () => unawaited(Navigator.of(context).maybePop()),
          scroll: false,
          presence: _DeckPips(
            count: pages,
            index: _index,
            opened: [for (final i in items) _opened.contains(i.id), true],
            color: world.ink,
          ),
          bottom: bottom,
          child: PageView.builder(
            key: const ValueKey('round-deck'),
            controller: _pages,
            itemCount: pages,
            onPageChanged: _onPage,
            itemBuilder: (context, page) {
              if (page == items.length) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: AtchaSpace.xl),
                  child: RoundSummary(
                    data: widget.data,
                    session: session,
                    look: widget.look,
                    myName: widget.myName,
                    partnerName: widget.partnerName,
                  ),
                );
              }
              return _ItemPage(
                key: ValueKey(items[page].id),
                state: this,
                item: items[page],
                number: page + 1,
                session: session,
              );
            },
          ),
        ),
        Align(
          alignment: Alignment.topCenter,
          child: ConfettiWidget(
            confettiController: _confetti,
            blastDirectionality: BlastDirectionality.explosive,
            emissionFrequency: 0.05,
            numberOfParticles: 14,
            maxBlastForce: 18,
            minBlastForce: 6,
            gravity: 0.25,
            minimumSize: const Size(6, 4),
            maximumSize: const Size(12, 6),
            colors: [colors.champagne, colors.rose, colors.paperHighlight],
            createParticlePath: _petal,
          ),
        ),
      ],
    );
  }
}

/// A small rounded petal instead of the default rectangle.
Path _petal(Size size) {
  final w = size.width;
  final h = size.height;
  return Path()
    ..addOval(Rect.fromCenter(center: Offset.zero, width: w, height: h))
    ..transform(Matrix4.rotationZ(math.pi / 6).storage);
}

class _ItemPage extends ConsumerWidget {
  const _ItemPage({
    super.key,
    required this.state,
    required this.item,
    required this.number,
    required this.session,
  });

  final _RoundResultsState state;
  final ActivityItem item;
  final int number;
  final GameSession session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final widget = state.widget;
    final data = widget.data;
    final opened = state._opened.contains(item.id);
    final mine = data.mine(item.id);
    final theirs = data.partner(item.id);
    final outcome = session.outcomes[item.id];
    final reactions =
        ref.watch(roundItemReactionsProvider(item.id)).value ?? const [];
    ReactionRecord? myRecord;
    ReactionRecord? partnerRecord;
    for (final r in reactions) {
      if (r.userId == data.userId) {
        myRecord = r;
      } else {
        partnerRecord = r;
      }
    }
    final myKind = state._myReactions.containsKey(item.id)
        ? state._myReactions[item.id]
        : myRecord?.kind;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(0, AtchaSpace.sm, 0, AtchaSpace.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RevealCard(
            look: widget.look,
            item: item,
            number: number,
            total: data.session.items.length,
            mine: mine?.value,
            theirs: theirs?.value,
            myGuess: mine?.prediction,
            theirGuess: theirs?.prediction,
            outcome: outcome,
            myName: widget.myName,
            partnerName: widget.partnerName,
            opened: opened,
            onOpen: () => state._open(item),
            judging: state._judging.contains(item.id),
            onJudge: outcome?.partnerPrediction == PredictionResult.pending
                ? (v) => state._judge(item, v)
                : null,
          ),
          AnimatedSize(
            duration: context.motion.slow,
            curve: context.motion.curve,
            alignment: Alignment.topCenter,
            child: !opened
                ? const SizedBox(width: double.infinity)
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: AtchaSpace.xl),
                      ReactionBar(
                        selected: AtchaReaction.fromApi(myKind?.wire),
                        onChanged: (r) => state._react(item, r, myRecord?.note),
                        partnerName: widget.partnerName,
                        partnerReaction: AtchaReaction.fromApi(
                          partnerRecord?.kind?.wire,
                        ),
                      ),
                      const SizedBox(height: AtchaSpace.sm),
                      Center(
                        child: AtchaButton.tertiary(
                          label: l10n.deckLeaveNote,
                          icon: AtchaIcons.chat,
                          onPressed: () => widget.onOpenItem(item.id),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

/// One pip per card; opened ones lit in the family ink, the current one
/// long.
class _DeckPips extends StatelessWidget {
  const _DeckPips({
    required this.count,
    required this.index,
    required this.opened,
    required this.color,
  });

  final int count;
  final int index;
  final List<bool> opened;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final motion = context.motion;
    return ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < count; i++)
            AnimatedContainer(
              duration: motion.slow,
              curve: motion.snapCurve,
              width: i == index ? 18 : 6,
              height: 6,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                borderRadius: AtchaRadius.pillAll,
                color: i == index
                    ? colors.textPrimary
                    : opened[i]
                    ? color
                    : colors.textPrimary.withValues(alpha: 0.18),
              ),
            ),
        ],
      ),
    );
  }
}
