import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../core/storage/preferences.dart';
import '../../core/supabase/failure.dart';
import '../../core/time/clock.dart';
import '../../design/art/art.dart';
import '../../design/design.dart';
import '../play/presentation/hub/paper_bits.dart';
import '../play/presentation/play_format.dart';
import '../session/presentation/avatar_providers.dart';
import '../session/presentation/session_controller.dart';
import '../weekly_game/deep_game_card.dart';
import 'duel_data.dart';

/// The duel's hue (the board's coral of `gameLook('duel')`) and the scene of
/// the pair that fronts it.
const AtHue _duelHue = AtHue.coral;
const AtchaLove _duelScene = AtchaLove.chase;

/// Haftanın Düellosu, together: both join, then each round the two of you
/// pick on your own phones. It moves on only when you both chose the same
/// side; different picks stay open until you agree. The other phone hears
/// every change at once (Realtime), with a short refresh as a fallback.
class DuelScreen extends ConsumerStatefulWidget {
  const DuelScreen({super.key});

  @override
  ConsumerState<DuelScreen> createState() => _DuelScreenState();
}

class _DuelScreenState extends ConsumerState<DuelScreen> {
  DuelMatch? _match;
  String? _notice;
  bool _busy = false;
  Timer? _poll;
  StreamSubscription<void>? _signal;
  String? _couple;

  /// Your own tap, shown at once while the server confirms it. The
  /// partner's pick is never guessed: it comes only from the server.
  String? _myPending;

  /// The round you just agreed on, held for a moment with both of your
  /// photos on the chosen side before the next round shows.
  (DuelMatch, String)? _agreed;
  Timer? _agreedTimer;

  /// Realtime refetches at once; this slow refresh is only the fallback
  /// for a dropped channel (it used to run every 4 s next to Realtime).
  static const fallbackRefresh = Duration(seconds: 15);
  static const agreedHold = Duration(milliseconds: 900);

  @override
  void initState() {
    super.initState();
    unawaited(_join());
    _poll = Timer.periodic(fallbackRefresh, (_) {
      final m = _match;
      if (mounted && (m == null || !m.finished)) unawaited(_refresh());
    });
  }

  @override
  void dispose() {
    _poll?.cancel();
    _agreedTimer?.cancel();
    unawaited(_signal?.cancel());
    super.dispose();
  }

  /// Takes a match from the server. When it shows the open round has
  /// moved on, the previous round stays on screen briefly with both of
  /// your photos on the side you agreed on.
  void _show(DuelMatch next) {
    final prev = _match;
    final before = prev?.state;
    final after = next.state;
    if (prev != null &&
        before != null &&
        after != null &&
        prev.started &&
        !prev.finished &&
        after.next > before.next) {
      final side = _myPending ?? prev.myPick ?? prev.partnerPick;
      if (side != null) {
        _agreedTimer?.cancel();
        _agreed = (prev, side);
        _agreedTimer = Timer(agreedHold, () {
          if (mounted) setState(() => _agreed = null);
        });
      }
    }
    _match = next;
    _myPending = null;
  }

  /// One Realtime subscription for this screen, for the couple in the
  /// session. Called from build too: the session may still be loading when
  /// the screen opens, and a new couple replaces the old subscription.
  void _listen(String? couple) {
    if (couple == null || couple == _couple) return;
    _couple = couple;
    unawaited(_signal?.cancel());
    _signal = ref.read(duelSignalProvider).changes(couple).listen((_) {
      if (mounted) unawaited(_refresh());
    });
  }

  void _ping() {
    final couple = _couple;
    if (couple != null) ref.read(duelSignalProvider).ping(couple);
  }

  Future<void> _join() async {
    _listen(ref.read(sessionProvider).value?.couple?.id);
    try {
      final m = await ref.read(duelRepositoryProvider).join();
      if (mounted) setState(() => _show(m));
      _ping();
    } on Object catch (e) {
      if (mounted) setState(() => _notice = mapError(e).message(context.l10n));
    }
  }

  Future<void> _refresh() async {
    try {
      final m = await ref.read(duelRepositoryProvider).match();
      if (mounted) setState(() => _show(m));
    } on Object {
      // The next refresh or signal tries again.
    }
  }

  Future<void> _pick(String side) async {
    final m = _match;
    final state = m?.state;
    if (m == null || state == null || _busy || m.finished) return;
    setState(() {
      _busy = true;
      _notice = null;
      _myPending = side;
    });
    try {
      final next = await ref
          .read(duelRepositoryProvider)
          .pick(state.next, side);
      if (mounted) setState(() => _show(next));
      _ping();
      if (next.finished) ref.invalidate(duelProvider);
    } on Object catch (e) {
      if (mounted) {
        setState(() {
          _myPending = null;
          _notice = mapError(e).message(context.l10n);
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = _match;
    final session = ref.watch(sessionProvider).value;
    _listen(session?.couple?.id);
    final l10n = context.l10n;
    final partner = session?.partner?.firstName.isNotEmpty == true
        ? session!.partner!.firstName
        : l10n.partnerFallbackName;
    final lang = Localizations.localeOf(context).languageCode;
    final people = (
      me: session?.me.firstName ?? '',
      myImage: ref.watch(myAvatarImageProvider),
      partner: partner,
      partnerImage: ref.watch(partnerAvatarImageProvider),
    );
    if (m == null) {
      return AtPage(
        title: l10n.duelDuelWeek,
        notice: _notice,
        children: const [
          Skeleton(
            child: SkeletonBox(
              height: 280,
              radius: BorderRadius.all(Radius.circular(22)),
            ),
          ),
        ],
      );
    }
    return AtPage(
      title: l10n.duelDuelWeek,
      notice: _notice,
      children: [
        _Header(match: m, lang: lang),
        const SizedBox(height: 26),
        if (!m.started)
          _Lobby(match: m, partner: partner, people: people)
        else if (m.finished)
          _Results(match: m, people: people)
        else if (_agreed case (final agreedMatch, final side))
          _Round(
            match: agreedMatch,
            partner: partner,
            people: people,
            mine: side,
            theirs: side,
            agreed: true,
            busy: true,
            onPick: _pick,
          )
        else
          _Round(
            match: m,
            partner: partner,
            people: people,
            mine: _myPending ?? m.myPick,
            theirs: m.partnerPick,
            busy: _busy,
            onPick: _pick,
          ),
      ],
    );
  }
}

typedef _People = ({
  String me,
  ImageProvider? myImage,
  String partner,
  ImageProvider? partnerImage,
});

/// A picker's photo on a side: the real profile photo, the cast's avatar when
/// there is none.
Widget _face(
  _People people, {
  required bool me,
  required bool onPaper,
  double size = 28,
}) => AtFace(
  key: ValueKey(me ? 'duel-picker-me' : 'duel-picker-partner'),
  image: me ? people.myImage : people.partnerImage,
  partner: !me,
  size: size,
  onPaper: onPaper,
  semanticLabel: me ? people.me : people.partner,
);

/// The two of you as overlapping round photos; one is faint while not here.
class _Pair extends StatelessWidget {
  const _Pair({
    required this.people,
    this.meDim = false,
    this.partnerDim = false,
  });

  final _People people;
  final bool meDim;
  final bool partnerDim;

  static const double size = 40;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size * 2 - 10,
    height: size,
    child: Stack(
      children: [
        Positioned(
          left: 0,
          child: AtFace(
            image: people.myImage,
            size: size,
            onPaper: true,
            dim: meDim,
          ),
        ),
        Positioned(
          left: size - 10,
          child: AtFace(
            image: people.partnerImage,
            partner: true,
            size: size,
            onPaper: true,
            dim: partnerDim,
          ),
        ),
      ],
    ),
  );
}

/// The week's topic: its name in the serif, how many options, where they
/// come from; and, when there is room, the pair in a small place of their own
/// beside it (never behind the words).
class _Header extends StatelessWidget {
  const _Header({required this.match, required this.lang});

  final DuelMatch match;
  final String lang;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final l10n = context.l10n;
    return LayoutBuilder(
      builder: (context, c) {
        final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
        final staged = c.maxWidth >= 330 && scale <= 1.3;
        final texts = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(
                match.title.resolve(lang),
                style: AtType.h3.copyWith(
                  fontSize: 28,
                  height: 34 / 28,
                  color: at.ivory,
                ),
                textScaler: AtchaType.displayScaler(context),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.duelOptions(match.options.length),
              key: const ValueKey('duel-count'),
              style: AtType.small.copyWith(color: at.ivory2),
            ),
            if (match.sourceName != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  l10n.weeklySource(
                    match.sourceName!,
                    match.sourceLicense ?? '',
                  ),
                  key: const ValueKey('duel-source'),
                  style: AtType.cap.copyWith(color: at.ivory3),
                ),
              ),
          ],
        );
        if (!staged) return texts;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: texts),
            const SizedBox(width: 16),
            AtStage(
              arch: true,
              radius: 18,
              width: 92,
              height: 116,
              wall: at.hue(_duelHue).felt,
              floor: const Color(0x33000000),
              sceneHeightFactor: .92,
              sceneBottomFactor: .04,
              scene: SizedBox.expand(
                child: Image.asset(
                  _duelScene.asset,
                  fit: BoxFit.contain,
                  gaplessPlayback: true,
                  excludeFromSemantics: true,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Lobby extends StatelessWidget {
  const _Lobby({
    required this.match,
    required this.partner,
    required this.people,
  });

  final DuelMatch match;
  final String partner;
  final _People people;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final l10n = context.l10n;
    final status = match.joinedMe && match.joinedPartner
        ? l10n.duelAreBothHere
        : match.joinedMe
        ? l10n.duelJoinedWaitingFor(partner)
        : match.joinedPartner
        ? l10n.duelJoinedWaitingFor2(partner)
        : l10n.duelWaitingForBoth;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AtPaper(
          key: const ValueKey('duel-lobby'),
          padding: const EdgeInsets.fromLTRB(22, 30, 22, 24),
          tapes: const [AtTapeSpec(_duelHue, left: 28, tilt: -4, width: 72)],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.duelDuelStartsWhenAre,
                style: AtType.small.copyWith(color: at.ink2),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  _Pair(
                    people: people,
                    meDim: !match.joinedMe,
                    partnerDim: !match.joinedPartner,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      status,
                      key: const ValueKey('duel-seats'),
                      style: AtType.rowTitle.copyWith(
                        color: at.ink,
                        height: 1.3,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (!match.joinedPartner) ...[
          const SizedBox(height: 24),
          DuelInviteButton(partner: partner),
        ],
      ],
    );
  }
}

/// "Hilal'i davet et": one duel_invite notification through the usual
/// pipeline, then the button rests for 10 minutes. The end of the rest is
/// kept on the device (and enforced by the server), so leaving and coming
/// back does not re-enable it early.
class DuelInviteButton extends ConsumerStatefulWidget {
  const DuelInviteButton({
    super.key,
    required this.partner,
    this.kind = AtButtonKind.canvas,
  });

  final String partner;

  /// The invitation is the page's one action while waiting for your partner
  /// (a paper button), and a quiet reminder once you have picked (an outline).
  final AtButtonKind kind;

  @override
  ConsumerState<DuelInviteButton> createState() => _DuelInviteButtonState();
}

class _DuelInviteButtonState extends ConsumerState<DuelInviteButton> {
  bool _busy = false;
  String? _error;
  Timer? _wake;

  String get _key =>
      'duel_invite_until:${ref.read(sessionProvider).value?.couple?.id ?? ''}';

  DateTime? _until() {
    try {
      final raw = ref.read(sharedPreferencesProvider).getString(_key);
      return raw == null ? null : DateTime.tryParse(raw);
    } on Object {
      return null;
    }
  }

  void _setUntil(DateTime? at) {
    try {
      final prefs = ref.read(sharedPreferencesProvider);
      if (at == null) {
        unawaited(prefs.remove(_key));
      } else {
        unawaited(prefs.setString(_key, at.toUtc().toIso8601String()));
      }
    } on Object {
      // Memory only: the server still keeps the 10 minutes.
    }
    _schedule(at);
  }

  void _schedule(DateTime? at) {
    _wake?.cancel();
    if (at == null) return;
    final left = at.difference(ref.read(clockProvider)());
    if (left > Duration.zero) {
      _wake = Timer(left, () {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _schedule(_until());
  }

  @override
  void dispose() {
    _wake?.cancel();
    super.dispose();
  }

  Future<void> _invite() async {
    if (_busy) return;
    final now = ref.read(clockProvider)();
    // Disabled at once; a failure gives the button back.
    setState(() {
      _busy = true;
      _error = null;
    });
    _setUntil(now.add(duelInviteCooldown));
    unawaited(AtchaHaptics.light());
    try {
      final next = await ref.read(duelRepositoryProvider).invite();
      _setUntil(next);
    } on Object catch (e) {
      _setUntil(null);
      if (mounted) setState(() => _error = mapError(e).message(context.l10n));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final until = _until();
    final cooling = until != null && until.isAfter(ref.read(clockProvider)());
    final partner = widget.partner;
    final label = cooling
        ? (context.l10n.duelNotificationSent(
            partner,
            turkishCase(partner, TurkishCase.dative),
          ))
        : (context.l10n.duelInvite(
            partner,
            turkishCase(partner, TurkishCase.accusative),
          ));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: AtButton(
              key: const ValueKey('duel-invite'),
              label: label,
              kind: widget.kind,
              icon: cooling ? AtIcons.check : AtIcons.bell,
              onPressed: cooling || _busy ? null : _invite,
            ),
          ),
        ),
        if (_error case final error?) ...[
          const SizedBox(height: 12),
          Text(
            error,
            textAlign: TextAlign.center,
            style: AtType.cap.copyWith(color: at.ivory2),
          ),
        ],
      ],
    );
  }
}

class _Round extends StatelessWidget {
  const _Round({
    required this.match,
    required this.partner,
    required this.people,
    required this.mine,
    required this.theirs,
    required this.busy,
    required this.onPick,
    this.agreed = false,
  });

  final DuelMatch match;
  final String partner;
  final _People people;

  /// Your side for the open round (your tap shows at once).
  final String? mine;

  /// Your partner's side, from the server only.
  final String? theirs;

  /// Both picked the same side; the next round follows in a moment.
  final bool agreed;
  final bool busy;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final l10n = context.l10n;
    final p = match.state!;
    final options = match.optionsIn(
      Localizations.localeOf(context).toLanguageTag(),
    );
    String label(String side) =>
        options[side == 'leader' ? p.champion : p.challenger!];
    final status = agreed
        ? l10n.duelAgree
        : match.conflict && mine == match.myPick
        ? l10n.duelDifferPickAgainUntil(
            label(match.myPick!),
            partner,
            label(match.partnerPick!),
          )
        : mine != null
        ? l10n.duelChoosing(partner)
        : match.partnerPicked
        ? l10n.duelPickedTurn(partner)
        : l10n.duelBothPick;
    List<Widget> pickers(String side) => [
      if (mine == side) _face(people, me: true, onPaper: true),
      if (theirs == side) _face(people, me: false, onPaper: mine == side),
    ];
    final small = AtType.small.copyWith(color: at.ivory2);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(l10n.duelLeaderStays, style: small)),
            Text(
              '${p.picks + 1} / ${p.total}',
              style: small.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _Track(value: p.picks / p.total),
        const SizedBox(height: 24),
        _Side(
          key: const ValueKey('duel-leader'),
          label: label('leader'),
          badge: (p.wins[p.champion] ?? 0) > 0
              ? l10n.duelLeaderWins(p.wins[p.champion]!)
              : l10n.duelLeader,
          leading: true,
          mine: mine == 'leader',
          pickers: pickers('leader'),
          enabled: !busy,
          onPressed: () => onPick('leader'),
        ),
        // "ya da": a coin on the seam between the two sides.
        SizedBox(
          height: 14,
          child: OverflowBox(
            minHeight: 46,
            maxHeight: 46,
            child: Center(child: _OrCoin(l10n.duelOr)),
          ),
        ),
        _Side(
          key: const ValueKey('duel-challenger'),
          label: label('challenger'),
          badge: l10n.duelChallenger,
          leading: false,
          mine: mine == 'challenger',
          pickers: pickers('challenger'),
          enabled: !busy,
          onPressed: () => onPick('challenger'),
        ),
        const SizedBox(height: 20),
        AnimatedSwitcher(
          duration: context.motion.fast,
          child: KeyedSubtree(
            key: ValueKey(status),
            child: AtFelt(
              flat: true,
              radius: 16,
              color: match.conflict
                  ? at.hue(AtHue.nar).felt.withValues(alpha: .8)
                  : null,
              padding: const EdgeInsets.all(16),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  status,
                  key: const ValueKey('duel-status'),
                  textAlign: TextAlign.center,
                  style: AtType.small.copyWith(color: at.ivory),
                ),
              ),
            ),
          ),
        ),
        if (match.myPick != null && !match.partnerPicked) ...[
          const SizedBox(height: 16),
          DuelInviteButton(partner: partner, kind: AtButtonKind.ghost),
        ],
      ],
    );
  }
}

/// How far the bracket is: a thin track in the duel's hue.
class _Track extends StatelessWidget {
  const _Track({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return ExcludeSemantics(
      child: Container(
        height: 5,
        decoration: BoxDecoration(
          color: at.ivory.withValues(alpha: .12),
          borderRadius: BorderRadius.circular(3),
        ),
        child: FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: value.clamp(0.0, 1.0),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: at.hue(_duelHue).ink,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ),
      ),
    );
  }
}

/// The saffron coin between two options ("ya da"), as on every choice of two.
class _OrCoin extends StatelessWidget {
  const _OrCoin(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return IgnorePointer(
      child: Container(
        width: 46,
        height: 46,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: at.hue(AtHue.saffron).ink,
          border: Border.all(color: at.sun ? at.wine2 : at.wine1, width: 4),
        ),
        child: Text(
          text,
          textScaler: TextScaler.noScaling,
          style: AtType.cap.copyWith(
            fontWeight: FontWeight.w600,
            color: const Color(0xFF2B0B17),
          ),
        ),
      ),
    );
  }
}

/// One of the two options of the round: a felt card, and, once you chose it,
/// paper (the stitching comes back). Who chose it shows as their photos.
class _Side extends StatelessWidget {
  const _Side({
    super.key,
    required this.label,
    required this.badge,
    required this.leading,
    required this.mine,
    required this.enabled,
    required this.onPressed,
    this.pickers = const [],
  });

  /// The photos of whoever picked this side (yours, your partner's).
  final List<Widget> pickers;

  final String label;
  final String badge;
  final bool leading;
  final bool mine;
  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final motion = context.motion;
    final tone = at.hue(_duelHue);
    return AtchaPressable(
      semanticLabel: '$badge: $label',
      selected: mine,
      excludeChildSemantics: true,
      borderRadius: BorderRadius.circular(22),
      haptic: AtchaHaptic.selection,
      pressScale: motion.pressScaleSubtle,
      onPressed: enabled ? onPressed : null,
      builder: (context, state) => AnimatedContainer(
        duration: motion.fast,
        constraints: const BoxConstraints(minHeight: 116),
        decoration: BoxDecoration(
          color: mine ? at.paper : at.felt,
          borderRadius: BorderRadius.circular(22),
          boxShadow: mine
              ? const [
                  BoxShadow(color: Color(0x4714020A), offset: Offset(0, 2)),
                  BoxShadow(
                    color: Color(0xB30A0005),
                    offset: Offset(0, 16),
                    blurRadius: 24,
                    spreadRadius: -14,
                  ),
                ]
              : const [
                  BoxShadow(
                    color: Color(0x99000000),
                    offset: Offset(0, 8),
                    blurRadius: 14,
                    spreadRadius: -10,
                  ),
                ],
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: AnimatedOpacity(
                duration: motion.fast,
                opacity: mine ? 1 : 0,
                child: const CustomPaint(
                  painter: AtStitchPainter(
                    color: Color(0x5C7A5560),
                    radius: 14,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Who picked this side, as small photos (both when you
                  // agree).
                  AnimatedSize(
                    duration: motion.fast,
                    child: pickers.isEmpty
                        ? const SizedBox(width: double.infinity)
                        : Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Row(
                              key: const ValueKey('duel-pickers'),
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                for (final (i, p) in pickers.indexed)
                                  Padding(
                                    padding: EdgeInsets.only(
                                      left: i == 0 ? 0 : 6,
                                    ),
                                    child: p,
                                  ),
                              ],
                            ),
                          ),
                  ),
                  Text(
                    mine ? context.l10n.duelPick : badge,
                    textAlign: TextAlign.center,
                    style: AtType.cap.copyWith(
                      color: mine
                          ? at.ink2
                          : leading
                          ? tone.deep
                          : at.ivory3,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: AtType.h3.copyWith(color: mine ? at.ink : at.ivory),
                    textScaler: AtchaType.displayScaler(context),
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

/// The week's result: the one option you both kept choosing, with both of
/// your photos on it (the bracket only moves when you agree, so the winner
/// is always a shared pick), how long it held its place, and the four that
/// came closest. One taped paper; no confetti, no score.
class _Results extends StatelessWidget {
  const _Results({required this.match, required this.people});

  final DuelMatch match;
  final _People people;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final l10n = context.l10n;
    final p = match.state!;
    final options = match.optionsIn(
      Localizations.localeOf(context).toLanguageTag(),
    );
    final held = p.wins[p.champion] ?? 0;
    final runnersUp = p.top(5).skip(1).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Your pick, together: the two of you over it.
        Center(
          child: LoveFigure(
            pickLove(LoveSpot.result, loveClock()),
            height: 150,
            settle: false,
          ),
        ),
        const SizedBox(height: 14),
        AtPaper(
          key: const ValueKey('duel-results'),
          padding: const EdgeInsets.fromLTRB(22, 28, 22, 16),
          tapes: const [AtTapeSpec(_duelHue, left: 28, tilt: -4, width: 72)],
          over: const [
            Positioned(
              right: -4,
              top: -20,
              child: AtSticker(
                tilt: 8,
                child: AtObject('star', AtHue.saffron, size: 52),
              ),
            ),
          ],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 44),
                child: AtEyebrow(l10n.duelSharedChampion, onPaper: true),
              ),
              const SizedBox(height: 12),
              Semantics(
                header: true,
                child: Text(
                  options[p.champion],
                  key: const ValueKey('duel-champion'),
                  style: AtType.h2.copyWith(color: at.ink),
                  textScaler: AtchaType.displayScaler(context),
                ),
              ),
              const SizedBox(height: 14),
              // Both photos on the winner: the pick was yours together.
              Row(
                children: [
                  SizedBox(
                    width: 28 + 20,
                    height: 28,
                    child: Stack(
                      children: [
                        _face(people, me: true, onPaper: true),
                        Positioned(
                          left: 20,
                          child: _face(people, me: false, onPaper: true),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      held > 0
                          ? '${l10n.duelBothChose} · ${l10n.duelChampionRounds(held)}'
                          : l10n.duelBothChose,
                      style: AtType.small.copyWith(color: at.ink2),
                    ),
                  ),
                ],
              ),
              if (runnersUp.isNotEmpty) ...[
                const SizedBox(height: 20),
                DashedRuleBelow(
                  color: at.ink.withValues(alpha: .14),
                  child: const SizedBox(height: 1, width: double.infinity),
                ),
                const SizedBox(height: 18),
                AtEyebrow(l10n.duelRunnersUp, onPaper: true),
                const SizedBox(height: 4),
                for (final (i, o) in runnersUp.indexed)
                  DashedRuleBelow(
                    color: i == runnersUp.length - 1
                        ? const Color(0x00000000)
                        : at.ink.withValues(alpha: .14),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 30,
                            child: Text(
                              '${i + 2}',
                              style: AtType.small.copyWith(
                                color: at.ink3,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              options[o],
                              style: AtType.body.copyWith(
                                color: at.ink,
                                fontSize: 15,
                                height: 22 / 15,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(
          l10n.duelNewDuelArrivesOn,
          textAlign: TextAlign.center,
          style: AtType.cap.copyWith(color: at.ivory3),
        ),
      ],
    );
  }
}

/// The card on Keşfet for the duel: a taped paper, the week's name, one
/// sentence, the pair beside it. Status, counts and who joined live on the
/// duel page.
class DuelEntry extends ConsumerWidget {
  const DuelEntry({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = ref.watch(duelProvider).value;
    if (m == null) return const SizedBox.shrink();
    return DeepGameCard(
      key: const ValueKey('duel-entry'),
      title: context.l10n.duelDuelWeek,
      line: context.l10n.duelNewTopicEveryWeek,
      hue: _duelHue,
      scene: _duelScene,
      artKey: const ValueKey('duel-entry-art'),
      lineKey: const ValueKey('duel-entry-line'),
      onPressed: () => unawaited(context.push(Routes.duel)),
    );
  }
}
