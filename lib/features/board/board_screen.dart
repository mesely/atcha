import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../core/supabase/failure.dart';
import '../../design/art/art.dart';
import '../../design/design.dart';
import '../question/presentation/widgets/session_faces.dart';
import '../session/presentation/session_controller.dart';
import 'board_data.dart';
import 'widgets/board_card.dart';
import 'widgets/board_dice.dart';
import 'widgets/board_view.dart';

/// Ateş Yolu: the game for two. Everything that matters comes from the server
/// ([BoardGame]); this screen stages it: the dice the server threw, the token
/// hopping its path square by square, the card arriving face down and turning
/// over, whose turn it is, the end.
///
/// Layout: the players, the whole board (it fits the screen, no panning), one
/// action bar. A square's content is never on the board: it opens as a card
/// over the board, which can be put aside and opened again.
///
/// [test] opens the tester's own game, in which this phone holds both seats
/// (only for an account the server lists; the server checks every action).
class BoardScreen extends ConsumerStatefulWidget {
  const BoardScreen({super.key, this.test = false});

  final bool test;

  @override
  ConsumerState<BoardScreen> createState() => _BoardScreenState();
}

class _BoardScreenState extends ConsumerState<BoardScreen>
    with WidgetsBindingObserver {
  BoardGame? _game;
  bool _loaded = false;
  bool _busy = false;
  String? _notice;
  int _target = 30;

  // What is drawn: the token squares (animated), the roll being thrown.
  final Map<String, int> _tokens = {};
  BoardRoll? _throwing;
  int _animatedRoll = -1;
  bool _animating = false;
  BoardGame? _pending;
  VoidCallback? _onSettled;

  // The card was put aside for this event (its seq); the card turned over
  // (by what it shows), so it stays face up when opened again.
  int? _asideSeq;
  String? _revealed;

  // "Sıra Hilal'de": a short banner when the turn passes.
  String? _banner;
  Timer? _bannerTimer;

  // test mode: whose eyes the lobby uses (the actions are always the turn's)
  String _viewSeat = 'a';

  String? _couple;
  StreamSubscription<void>? _changes;
  Timer? _poll;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_load());
    _poll = Timer.periodic(const Duration(seconds: 8), (_) {
      final g = _game;
      if (mounted &&
          !_busy &&
          !_animating &&
          g != null &&
          (g.playing || g.status == 'lobby')) {
        unawaited(_load());
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_changes?.cancel());
    _poll?.cancel();
    _bannerTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Back from the background: whatever happened meanwhile, from the server.
    if (state == AppLifecycleState.resumed) unawaited(_load());
  }

  void _listen(String? couple) {
    if (couple == null || couple == _couple) return;
    _couple = couple;
    unawaited(_changes?.cancel());
    _changes = ref.read(boardSignalProvider).changes(couple).listen((_) {
      if (mounted) unawaited(_load());
    });
  }

  void _ping() {
    final c = _couple;
    if (c != null) ref.read(boardSignalProvider).ping(c);
  }

  Future<void> _load() async {
    try {
      final g = await ref
          .read(boardRepositoryProvider)
          .state(test: widget.test);
      if (!mounted) return;
      _apply(g);
    } on Object catch (e) {
      if (mounted) setState(() => _notice = mapError(e).message(context.l10n));
    } finally {
      if (mounted && !_loaded) setState(() => _loaded = true);
    }
  }

  /// A new snapshot: older ones are ignored; a new roll is played out first.
  void _apply(BoardGame? g) {
    final cur = _game;
    if (g != null && cur != null && g.id == cur.id && g.seq < cur.seq) return;
    if (_animating) {
      _pending = g;
      return;
    }
    final roll = g?.roll;
    if (g != null &&
        roll != null &&
        cur != null &&
        cur.id == g.id &&
        roll.n > _animatedRoll &&
        roll.n > (cur.roll?.n ?? 0)) {
      unawaited(_play(cur, g));
      return;
    }
    final justWon =
        g != null &&
        cur != null &&
        g.id == cur.id &&
        cur.playing &&
        g.status == 'finished';
    final turnPassed =
        g != null &&
        cur != null &&
        g.id == cur.id &&
        g.playing &&
        g.turn != cur.turn;
    setState(() {
      _game = g;
      _animatedRoll = roll?.n ?? -1;
      _tokens
        ..clear()
        ..addAll(g?.pos ?? const {});
      _notice = null;
    });
    if (turnPassed) _announceTurn(g);
    if (justWon) {
      final names = _names();
      unawaited(
        showAtCelebration(
          context,
          line: context.l10n.boardWinner(names[g.winner] ?? ''),
          continueLabel: context.l10n.boardOk,
          semanticsLabel: context.l10n.boardWinner(names[g.winner] ?? ''),
          hue: AtHue.coral,
        ),
      );
    }
  }

  void _announceTurn(BoardGame g) {
    final names = _names();
    final mine = g.isMyTurn() && !g.testMode;
    _bannerTimer?.cancel();
    setState(
      () => _banner = mine
          ? context.l10n.boardYourTurn
          : context.l10n.boardTurnOf(names[g.turn] ?? ''),
    );
    unawaited(AtchaHaptics.light());
    _bannerTimer = Timer(const Duration(milliseconds: 1400), () {
      if (mounted) setState(() => _banner = null);
    });
  }

  /// The dice, then the hops, then the square: the same on both phones.
  Future<void> _play(BoardGame before, BoardGame after) async {
    final roll = after.roll!;
    _animating = true;
    _animatedRoll = roll.n;
    final settled = Completer<void>();
    _onSettled = () {
      if (!settled.isCompleted) settled.complete();
    };
    setState(() {
      _throwing = roll;
      _game = before;
    });
    await settled.future.timeout(
      BoardDiceThrow.duration + const Duration(milliseconds: 700),
      onTimeout: () {},
    );
    if (!mounted) return;
    unawaited(AtchaHaptics.medium());
    await Future<void>.delayed(const Duration(milliseconds: 260));
    if (!mounted) return;
    setState(() => _throwing = null);
    for (final step in roll.path) {
      if (!mounted) return;
      setState(() => _tokens[roll.seat] = step);
      unawaited(AtchaHaptics.selection());
      await Future<void>.delayed(const Duration(milliseconds: 230));
    }
    if (!mounted) return;
    // the square may move you again (back, forward, Kafes, swap): to the server's squares
    setState(() {
      _game = after;
      _tokens
        ..clear()
        ..addAll(after.pos);
    });
    unawaited(AtchaHaptics.light());
    _animating = false;
    final p = _pending;
    _pending = null;
    if (p != null && p.seq > after.seq) _apply(p);
  }

  // ─── actions ──────────────────────────────────────────────────────────────────
  Future<void> _act(
    Future<BoardGame> Function(BoardRepository repo) call,
  ) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _notice = null;
    });
    try {
      final g = await call(ref.read(boardRepositoryProvider));
      if (!mounted) return;
      _apply(g);
      _ping();
    } on Object catch (e) {
      if (!mounted) return;
      final f = mapError(e);
      setState(() => _notice = f.message(context.l10n));
      // whatever the server has now (the partner may have moved first)
      unawaited(_load());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String? get _seatArg {
    final g = _game;
    if (g == null || !g.testMode) return null;
    return g.status == 'lobby' ? _viewSeat : g.turn;
  }

  Future<void> _open() =>
      _act((r) => r.open(test: widget.test, target: _target));

  Future<void> _ready(bool on) =>
      _act((r) => r.ready(_game!.id, ready: on, seat: _seatArg));

  Future<void> _roll() {
    unawaited(AtchaHaptics.light());
    return _act((r) => r.roll(_game!.id, boardRequestId(), seat: _seatArg));
  }

  Future<void> _resolve(String action) => _act(
    (r) => r.resolve(_game!.id, action, boardRequestId(), seat: _seatArg),
  );

  Future<void> _leave() async {
    final g = _game;
    if (g == null) return;
    final l10n = context.l10n;
    final ok = await showAtchaConfirm(
      context,
      title: l10n.boardLeaveTitle,
      message: l10n.boardLeaveBody,
      confirmLabel: l10n.boardLeaveConfirm,
      destructive: true,
    );
    if (!ok || !mounted) return;
    await _act((r) => r.leave(g.id));
    if (mounted) context.pop();
  }

  void _invite() {
    final c = _couple;
    if (c == null) return;
    ref.read(boardSignalProvider).invite(c);
    ScaffoldMessenger.maybeOf(context)
        ?.showSnackBar(SnackBar(content: Text(context.l10n.boardInviteSent)));
  }

  // ─── names and faces ────────────────────────────────────────────────────────
  Map<String, String> _names() {
    final l10n = context.l10n;
    final session = ref.read(sessionProvider).value;
    final me = session?.me.firstName;
    final partner = session?.partner?.firstName;
    final myName = me == null || me.isEmpty ? l10n.you : me;
    final theirs = partner == null || partner.isEmpty
        ? l10n.partnerFallbackName
        : partner;
    final g = _game;
    if (g == null || g.testMode) {
      return {'a': l10n.boardTestSeat('A'), 'b': l10n.boardTestSeat('B')};
    }
    return g.mySeat == 'a'
        ? {'a': myName, 'b': theirs}
        : {'a': theirs, 'b': myName};
  }

  Map<String, Widget> _faces(BoardGame g) {
    Widget face(bool partner) =>
        SessionFace(partner: partner, size: 64, ringWidth: 0);
    if (g.testMode) return {'a': face(false), 'b': face(true)};
    final mine = g.mySeat ?? 'a';
    return {mine: face(false), (mine == 'a' ? 'b' : 'a'): face(true)};
  }

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final l10n = context.l10n;
    _listen(ref.watch(sessionProvider).value?.couple?.id);
    final content = ref.watch(boardContentProvider).value;
    final g = _game;
    final names = _names();

    final Widget body;
    if (!_loaded || content == null) {
      body = const Center(child: AtchaSpinner());
    } else if (g == null || g.status == 'abandoned') {
      body = _Intro(
        target: _target,
        busy: _busy,
        test: widget.test,
        onTarget: (t) => setState(() => _target = t),
        onOpen: _open,
      );
    } else {
      final turn = g.turn ?? 'a';
      final other = turn == 'a' ? 'b' : 'a';
      final eventOpen = g.phase == 'event' && !_animating && _asideSeq != g.seq;
      final finished = g.status == 'finished';
      final view = g.phase == 'event'
          ? BoardEventView.of(
              context,
              g,
              content,
              active: names[turn]!,
              partner: names[other]!,
            )
          : null;
      Widget? sheet;
      if (finished) {
        final card = content.cards[g.event['card']];
        final w = g.winner ?? 'a';
        sheet = BoardFinale(
          winner: names[w]!,
          text: card == null
              ? null
              : boardText(
                  card.text,
                  active: names[w]!,
                  partner: names[w == 'a' ? 'b' : 'a']!,
                ),
          onNew: _busy ? null : _open,
        );
      } else if (eventOpen && view != null) {
        sheet = BoardEventSheet(
          key: ValueKey(
            'board-event-${g.event['card'] ?? g.event['kind']}-${g.roll?.n}',
          ),
          view: view,
          mine: g.isMyTurn(),
          active: names[turn]!,
          busy: _busy,
          onResolve: _resolve,
          onMinimize: () => setState(() => _asideSeq = g.seq),
          revealed: _revealed == '${g.event['card']}:${g.roll?.n}',
          onRevealed: () => _revealed = '${g.event['card']}:${g.roll?.n}',
        );
      }
      body = Column(
        children: [
          _Players(game: g, names: names, faces: _faces(g)),
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                    child: CompactBoard(
                      content: content,
                      tokens: _tokens,
                      faces: _faces(g),
                      turn: g.playing ? g.turn : null,
                      highlight: g.phase == 'event'
                          ? (g.event['square'] as num?)?.toInt()
                          : null,
                      onSquare: (s) => _showSquare(s, names),
                    ),
                  ),
                ),
                if (_throwing case final r?)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: ColoredBox(
                        color: at.wine0.withValues(alpha: .35),
                        child: Center(
                          child: BoardDiceThrow(
                            key: const ValueKey('board-dice'),
                            rollKey: r.n,
                            d1: r.d1,
                            d2: r.d2,
                            size: 72,
                            onImpact: () => unawaited(AtchaHaptics.light()),
                            onSettled: () => _onSettled?.call(),
                          ),
                        ),
                      ),
                    ),
                  ),
                if (sheet != null)
                  Positioned.fill(
                    child: _CardLayer(
                      onScrim: finished || view == null || !view.scored
                          ? null
                          : () => setState(() => _asideSeq = g.seq),
                      child: sheet,
                    ),
                  ),
                if (_banner != null)
                  Positioned(
                    top: 12,
                    left: 0,
                    right: 0,
                    child: Center(child: _TurnBanner(text: _banner!)),
                  ),
              ],
            ),
          ),
          _ActionBar(
            game: g,
            names: names,
            busy: _busy || _animating,
            notice: _notice,
            viewSeat: _viewSeat,
            cardAside: g.phase == 'event' && !_animating && _asideSeq == g.seq,
            eventLabel: view?.eyebrow,
            onReopen: () => setState(() => _asideSeq = null),
            onViewSeat: (s) => setState(() => _viewSeat = s),
            onReady: _ready,
            onInvite: _invite,
            onRoll: _roll,
          ),
        ],
      );
    }

    return Scaffold(
      backgroundColor: at.wine0,
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [at.wine1, at.wine0],
          ),
        ),
        child: Stack(
          children: [
            const Positioned.fill(child: AtchaGrain(opacity: 0.05)),
            SafeArea(
              bottom: false,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
                    child: Row(
                      children: [
                        AtIconButton(
                          AtIcons.back,
                          semanticLabel: l10n.commonBack,
                          onPressed: () => context.canPop()
                              ? context.pop()
                              : context.go(Routes.play),
                        ),
                        Expanded(
                          child: Text(
                            widget.test ? l10n.boardTestTitle : l10n.boardTitle,
                            textAlign: TextAlign.center,
                            style: AtType.cap.copyWith(
                              color: at.ivory2,
                              letterSpacing: 2,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (g != null && (g.playing || g.status == 'lobby'))
                          AtIconButton(
                            AtIcons.close,
                            key: const ValueKey('board-leave'),
                            semanticLabel: l10n.boardLeaveTitle,
                            onPressed: _busy ? null : () => unawaited(_leave()),
                          )
                        else
                          const SizedBox(width: 44),
                      ],
                    ),
                  ),
                  Expanded(child: body),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSquare(BoardSquare s, Map<String, String> names) {
    final g = _game;
    final turn = g?.turn ?? 'a';
    final other = turn == 'a' ? 'b' : 'a';
    unawaited(
      showModalBottomSheet<void>(
        context: context,
        backgroundColor: Colors.transparent,
        builder: (context) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: BoardSquareSheet(
              square: s,
              text: boardText(
                s.text,
                active: names[turn]!,
                partner: names[other]!,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The card over the board: a soft scrim (a tap on it puts the card aside),
/// the card rising from below.
class _CardLayer extends StatelessWidget {
  const _CardLayer({required this.child, this.onScrim});

  final Widget child;
  final VoidCallback? onScrim;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) => Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onTap: onScrim,
              child: ColoredBox(color: at.wine0.withValues(alpha: .6 * t)),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Transform.translate(
              offset: Offset(0, (1 - t) * 60),
              child: Opacity(
                opacity: t,
                // a tray: the card and its choices on one calm surface
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  decoration: BoxDecoration(
                    color: at.wine1,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(28),
                    ),
                    border: Border(top: BorderSide(color: at.rule)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: .4),
                        blurRadius: 24,
                        offset: const Offset(0, -6),
                      ),
                    ],
                  ),
                  child: child,
                ),
              ),
            ),
          ),
        ],
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.66,
        ),
        child: SingleChildScrollView(child: child),
      ),
    );
  }
}

class _TurnBanner extends StatelessWidget {
  const _TurnBanner({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutBack,
      builder: (context, t, child) => Transform.scale(
        scale: 0.9 + 0.1 * t,
        child: Opacity(opacity: t.clamp(0, 1), child: child),
      ),
      child: Container(
        key: const ValueKey('board-turn-banner'),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: at.hue(AtHue.saffron).deep,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .35),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Text(
          text,
          style: AtType.small.copyWith(
            color: at.wine0,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

/// Before a game: what it is, how long, "Oyunu kur".
class _Intro extends StatelessWidget {
  const _Intro({
    required this.target,
    required this.busy,
    required this.test,
    required this.onTarget,
    required this.onOpen,
  });

  final int target;
  final bool busy;
  final bool test;
  final ValueChanged<int> onTarget;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final l10n = context.l10n;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
      children: [
        const Center(
          child: LoveFigure(AtchaLove.embrace, height: 150, settle: false),
        ),
        const SizedBox(height: 12),
        Text(
          l10n.boardTitle,
          textAlign: TextAlign.center,
          style: AtType.h2.copyWith(color: at.ivory),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.boardIntro,
          textAlign: TextAlign.center,
          style: AtType.body.copyWith(color: at.ivory2, height: 1.45),
        ),
        const SizedBox(height: 18),
        AtFelt(
          padding: const EdgeInsets.all(16),
          radius: 18,
          child: Text(
            l10n.boardRules,
            style: AtType.small.copyWith(color: at.ivory2, height: 1.5),
          ),
        ),
        const SizedBox(height: 18),
        AtEyebrow(l10n.boardLegend),
        const SizedBox(height: 10),
        Wrap(
          spacing: 16,
          runSpacing: 10,
          children: [
            for (final (deck, label) in [
              ('ates', l10n.boardDeckAtes),
              ('soru', l10n.boardDeckSoru),
              ('cesaret', l10n.boardDeckCesaret),
              ('poz', l10n.boardDeckPoz),
            ])
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 18,
                    height: 24,
                    decoration: BoxDecoration(
                      color: at.hue(deckHue(deck)).deep,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Icon(deckIcon(deck), size: 12, color: at.paper),
                  ),
                  const SizedBox(width: 6),
                  Text(label, style: AtType.small.copyWith(color: at.ivory2)),
                ],
              ),
          ],
        ),
        const SizedBox(height: 18),
        AtEyebrow(l10n.boardLength),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          children: [
            for (final (t, label) in [
              (20, l10n.boardLengthShort),
              (30, l10n.boardLengthMid),
              (45, l10n.boardLengthLong),
            ])
              AtChip(
                label,
                key: ValueKey('board-length-$t'),
                on: target == t,
                hue: AtHue.coral,
                onPressed: () => onTarget(t),
              ),
          ],
        ),
        const SizedBox(height: 22),
        AtButton(
          key: const ValueKey('board-open'),
          kind: AtButtonKind.canvas,
          label: test ? l10n.boardTestOpen : l10n.boardOpen,
          onPressed: busy ? null : onOpen,
        ),
        const SizedBox(height: 10),
        Text(
          l10n.boardConsent,
          textAlign: TextAlign.center,
          style: AtType.cap.copyWith(color: at.ivory3),
        ),
      ],
    );
  }
}

/// The two players: face, name, points; whose turn it is, unmistakably.
class _Players extends StatelessWidget {
  const _Players({
    required this.game,
    required this.names,
    required this.faces,
  });

  final BoardGame game;
  final Map<String, String> names;
  final Map<String, Widget> faces;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final l10n = context.l10n;
    Widget chip(String seat) {
      final on = game.playing && game.turn == seat;
      return Expanded(
        child: AnimatedContainer(
          key: ValueKey('board-player-$seat'),
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.fromLTRB(8, 6, 10, 6),
          decoration: BoxDecoration(
            color: on
                ? at.hue(AtHue.coral).deep.withValues(alpha: .28)
                : at.felt,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: on ? at.hue(AtHue.saffron).deep : at.rule,
              width: on ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 30,
                height: 30,
                child: FittedBox(child: faces[seat]),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      names[seat]!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AtType.small.copyWith(
                        color: at.ivory,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      on
                          ? (game.testMode || seat != game.mySeat
                                ? l10n.boardTheirTurn
                                : l10n.boardTurnNow)
                          : l10n.boardAlev(game.alev[seat] ?? 0, game.target),
                      style: AtType.cap.copyWith(
                        color: on ? at.hue(AtHue.saffron).ink : at.ivory3,
                      ),
                    ),
                  ],
                ),
              ),
              if (game.caged[seat] != null && game.caged[seat]! > 0)
                Icon(AtchaIcons.boardLock, size: 16, color: at.ivory3),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
      child: Row(children: [chip('a'), const SizedBox(width: 10), chip('b')]),
    );
  }
}

/// One bar at the bottom: the lobby, the roll, whose turn it is, the card put
/// aside. Never more than one main action.
class _ActionBar extends StatelessWidget {
  const _ActionBar({
    required this.game,
    required this.names,
    required this.busy,
    required this.notice,
    required this.viewSeat,
    required this.cardAside,
    required this.eventLabel,
    required this.onReopen,
    required this.onViewSeat,
    required this.onReady,
    required this.onInvite,
    required this.onRoll,
  });

  final BoardGame game;
  final Map<String, String> names;
  final bool busy;
  final String? notice;
  final String viewSeat;
  final bool cardAside;
  final String? eventLabel;
  final VoidCallback onReopen;
  final ValueChanged<String> onViewSeat;
  final ValueChanged<bool> onReady;
  final VoidCallback onInvite;
  final VoidCallback onRoll;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final l10n = context.l10n;
    final g = game;
    final turn = g.turn ?? 'a';
    final children = <Widget>[];

    if (g.testMode && g.status != 'finished') {
      children.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            key: const ValueKey('board-test-switch'),
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                l10n.boardTestActing,
                style: AtType.cap.copyWith(color: at.ivory3),
              ),
              const SizedBox(width: 8),
              for (final s in const ['a', 'b'])
                Padding(
                  padding: const EdgeInsets.only(left: 6),
                  child: AtChip(
                    names[s]!,
                    key: ValueKey('board-test-seat-$s'),
                    on: g.status == 'lobby' ? viewSeat == s : turn == s,
                    hue: AtHue.lav,
                    onPressed: g.status == 'lobby' ? () => onViewSeat(s) : null,
                  ),
                ),
            ],
          ),
        ),
      );
    }

    if (g.status == 'lobby') {
      final meSeat = g.testMode ? viewSeat : (g.mySeat ?? 'a');
      final imReady = g.ready.contains(meSeat);
      children.addAll([
        Text(
          l10n.boardLobbyLine,
          textAlign: TextAlign.center,
          style: AtType.small.copyWith(color: at.ivory2),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (final s in const ['a', 'b'])
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  '${names[s]} · ${g.ready.contains(s) ? l10n.boardReadyYes : l10n.boardReadyNo}',
                  key: ValueKey('board-ready-$s'),
                  style: AtType.cap.copyWith(
                    color: g.ready.contains(s)
                        ? at.hue(AtHue.sage).ink
                        : at.ivory3,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        AtButton(
          key: const ValueKey('board-ready'),
          label: imReady ? l10n.boardNotReady : l10n.boardReady,
          kind: imReady ? AtButtonKind.ghost : AtButtonKind.canvas,
          onPressed: busy ? null : () => onReady(!imReady),
        ),
        if (!g.testMode) ...[
          const SizedBox(height: 6),
          Center(
            child: AtLink(
              l10n.boardInvite(names[g.mySeat == 'a' ? 'b' : 'a']!),
              onPressed: onInvite,
            ),
          ),
        ],
      ]);
    } else if (cardAside) {
      children.add(
        AtButton(
          key: const ValueKey('board-reopen'),
          kind: AtButtonKind.canvas,
          label: l10n.boardOpenCard(eventLabel ?? ''),
          onPressed: onReopen,
        ),
      );
    } else if (g.playing && g.phase == 'roll') {
      final last = g.event;
      final gain = (last['gain'] as num?)?.toInt() ?? 0;
      if (last['kind'] == 'resolved' && gain > 0) {
        children.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              l10n.boardGained(names[last['seat']] ?? '', gain),
              key: const ValueKey('board-gained'),
              textAlign: TextAlign.center,
              style: AtType.small.copyWith(
                color: at.hue(AtHue.saffron).ink,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        );
      }
      if (last['again'] == true) {
        children.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              l10n.boardAgainLine(names[turn]!),
              textAlign: TextAlign.center,
              style: AtType.small.copyWith(color: at.ivory2),
            ),
          ),
        );
      }
      if (g.isMyTurn()) {
        children.add(
          AtButton(
            key: const ValueKey('board-roll'),
            kind: AtButtonKind.canvas,
            label: g.testMode ? l10n.boardRollAs(names[turn]!) : l10n.boardRoll,
            onPressed: busy ? null : onRoll,
          ),
        );
      } else {
        children.add(
          SizedBox(
            height: 52,
            child: Center(
              child: Text(
                l10n.boardWaitingRoll(names[turn]!),
                key: const ValueKey('board-waiting'),
                textAlign: TextAlign.center,
                style: AtType.body.copyWith(color: at.ivory2),
              ),
            ),
          ),
        );
      }
    } else if (g.playing) {
      // the dice are rolling or the card is open: a calm line keeps the bar's height
      children.add(
        SizedBox(
          height: 52,
          child: Center(
            child: Text(
              g.isMyTurn() && !g.testMode
                  ? l10n.boardYourTurn
                  : l10n.boardTurnOf(names[turn]!),
              style: AtType.small.copyWith(color: at.ivory3),
            ),
          ),
        ),
      );
    }
    if (notice != null) {
      children.add(
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            notice!,
            textAlign: TextAlign.center,
            style: AtType.cap.copyWith(color: at.hue(AtHue.coral).ink),
          ),
        ),
      );
    }
    if (children.isEmpty) {
      return SizedBox(height: MediaQuery.paddingOf(context).bottom);
    }
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        12 + MediaQuery.paddingOf(context).bottom,
      ),
      decoration: BoxDecoration(
        color: at.wine1,
        border: Border(top: BorderSide(color: at.rule)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}
