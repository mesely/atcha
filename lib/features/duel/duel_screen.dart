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
import '../play/presentation/hub/hub_cards.dart';
import '../play/presentation/play_format.dart';
import '../session/presentation/avatar_providers.dart';
import '../session/presentation/session_controller.dart';
import 'duel_data.dart';

/// The duel's own art: two glass forms facing each other (BORDO / GÜNEŞ).
class DuelArt extends StatelessWidget {
  const DuelArt({super.key, this.size = 56, this.wide = false, this.topicId});

  final double size;

  /// The topic's own scene when it has one (the newer topics).
  final String? topicId;

  /// The whole scene (two sides and the shared trophy) at [size] high,
  /// in a soft glass frame; otherwise a square crop on the trophy.
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final variant = context.colors.variant;
    final asset = (AtchaArtwork.forDuelTopic(topicId) ?? AtchaArtwork.gameDuel)
        .assetFor(variant);
    Widget fallback(BuildContext context) => ObjectGlyph(
      AtchaObject.balanceScale,
      size: size,
      color: context.colors.rose,
    );
    if (wide) {
      return GlassSurface(
        padding: const EdgeInsets.symmetric(
          horizontal: AtchaSpace.md,
          vertical: AtchaSpace.sm,
        ),
        child: SizedBox(
          height: size,
          child: Image.asset(
            asset,
            fit: BoxFit.contain,
            gaplessPlayback: true,
            excludeFromSemantics: true,
            errorBuilder: (context, _, _) => Center(child: fallback(context)),
          ),
        ),
      );
    }
    return ClipRRect(
      borderRadius: AtchaRadius.mdAll,
      child: Image.asset(
        asset,
        width: size,
        height: size,
        fit: BoxFit.cover,
        gaplessPlayback: true,
        excludeFromSemantics: true,
        errorBuilder: (context, _, _) => fallback(context),
      ),
    );
  }
}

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
    final partner = session?.partner?.firstName.isNotEmpty == true
        ? session!.partner!.firstName
        : context.l10n.partnerFallbackName;
    final lang = Localizations.localeOf(context).languageCode;
    final people = (
      me: session?.me.firstName ?? '',
      myImage: ref.watch(myAvatarImageProvider),
      partner: partner,
      partnerImage: ref.watch(partnerAvatarImageProvider),
    );
    if (m == null) {
      return AtchaPage(
        notice: _notice,
        children: [
          AtchaPageTitle(title: context.l10n.duelDuelWeek),
          const SizedBox(height: AtchaSpace.x2l),
          const SkeletonBox(height: 280, radius: AtchaRadius.lgAll),
        ],
      );
    }
    return AtchaPage(
      notice: _notice,
      children: [
        DuelArt(size: 112, wide: true, topicId: m.topicId),
        const SizedBox(height: AtchaSpace.lg),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Eyebrow(context.l10n.duelDuelWeek2),
                  const SizedBox(height: AtchaSpace.xxs),
                  Semantics(
                    header: true,
                    child: Text(
                      m.title.resolve(lang),
                      style: context.type.title2.copyWith(
                        color: context.colors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: AtchaSpace.xxs),
                  Text(
                    context.l10n.duelOptions(m.options.length),
                    key: const ValueKey('duel-count'),
                    style: context.type.subhead.copyWith(
                      color: context.colors.textSecondary,
                    ),
                  ),
                  if (m.sourceName != null)
                    Text(
                      context.l10n.weeklySource(
                        m.sourceName!,
                        m.sourceLicense ?? '',
                      ),
                      key: const ValueKey('duel-source'),
                      style: context.type.caption.copyWith(
                        color: context.colors.textTertiary,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AtchaSpace.lg),
        if (!m.started)
          _Lobby(match: m, partner: partner)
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

class _Lobby extends StatelessWidget {
  const _Lobby({required this.match, required this.partner});

  final DuelMatch match;
  final String partner;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final status = match.joinedMe && match.joinedPartner
        ? context.l10n.duelAreBothHere
        : match.joinedMe
        ? context.l10n.duelJoinedWaitingFor(partner)
        : match.joinedPartner
        ? context.l10n.duelJoinedWaitingFor2(partner)
        : context.l10n.duelWaitingForBoth;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GlassSurface(
          key: const ValueKey('duel-lobby'),
          padding: const EdgeInsets.all(AtchaSpace.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                context.l10n.duelDuelStartsWhenAre,
                style: type.subhead.copyWith(color: colors.textSecondary),
              ),
              const SizedBox(height: AtchaSpace.lg),
              Row(
                children: [
                  Icon(
                    match.joinedPartner
                        ? AtchaIcons.successFill
                        : AtchaIcons.waiting,
                    size: 18,
                    color: match.joinedPartner
                        ? colors.sage
                        : colors.textTertiary,
                  ),
                  const SizedBox(width: AtchaSpace.sm),
                  Expanded(
                    child: Text(
                      status,
                      key: const ValueKey('duel-seats'),
                      style: type.subhead.copyWith(color: colors.textPrimary),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (!match.joinedPartner) ...[
          const SizedBox(height: AtchaSpace.xl),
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
  const DuelInviteButton({super.key, required this.partner});

  final String partner;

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
            child: AtchaButton.primary(
              key: const ValueKey('duel-invite'),
              label: label,
              icon: cooling ? AtchaIcons.success : AtchaIcons.notifications,
              loading: _busy && !cooling,
              onPressed: cooling || _busy ? null : _invite,
            ),
          ),
        ),
        if (_error case final error?) ...[
          const SizedBox(height: AtchaSpace.sm),
          Text(
            error,
            textAlign: TextAlign.center,
            style: context.type.footnote.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
        ],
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
    final colors = context.colors;
    final type = context.type;
    final p = match.state!;
    final options = match.optionsIn(
      Localizations.localeOf(context).toLanguageTag(),
    );
    String label(String side) =>
        options[side == 'leader' ? p.champion : p.challenger!];
    final status = agreed
        ? context.l10n.duelAgree
        : match.conflict && mine == match.myPick
        ? context.l10n.duelDifferPickAgainUntil(
            label(match.myPick!),
            partner,
            label(match.partnerPick!),
          )
        : mine != null
        ? context.l10n.duelChoosing(partner)
        : match.partnerPicked
        ? context.l10n.duelPickedTurn(partner)
        : context.l10n.duelBothPick;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                context.l10n.duelLeaderStays,
                style: type.footnote.copyWith(color: colors.textSecondary),
              ),
            ),
            Text(
              '${p.picks + 1} / ${p.total}',
              style: type
                  .tabular(type.footnote)
                  .copyWith(color: colors.textSecondary),
            ),
          ],
        ),
        const SizedBox(height: AtchaSpace.xs),
        ClipRRect(
          borderRadius: AtchaRadius.pillAll,
          child: LinearProgressIndicator(
            value: p.picks / p.total,
            minHeight: 4,
            color: colors.rose,
            backgroundColor: colors.rose.withValues(alpha: 0.15),
          ),
        ),
        const SizedBox(height: AtchaSpace.xl),
        _Side(
          key: const ValueKey('duel-leader'),
          label: label('leader'),
          badge: (p.wins[p.champion] ?? 0) > 0
              ? context.l10n.duelLeaderWins(p.wins[p.champion]!)
              : context.l10n.duelLeader,
          leading: true,
          mine: mine == 'leader',
          pickers: [
            if (mine == 'leader') _picker(people.me, people.myImage, me: true),
            if (theirs == 'leader')
              _picker(people.partner, people.partnerImage, me: false),
          ],
          enabled: !busy,
          onPressed: () => onPick('leader'),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AtchaSpace.sm),
          child: Center(
            child: Text(
              context.l10n.duelOr,
              style: type.footnote.copyWith(
                color: colors.textTertiary,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ),
        _Side(
          key: const ValueKey('duel-challenger'),
          label: label('challenger'),
          badge: context.l10n.duelChallenger,
          leading: false,
          mine: mine == 'challenger',
          pickers: [
            if (mine == 'challenger')
              _picker(people.me, people.myImage, me: true),
            if (theirs == 'challenger')
              _picker(people.partner, people.partnerImage, me: false),
          ],
          enabled: !busy,
          onPressed: () => onPick('challenger'),
        ),
        const SizedBox(height: AtchaSpace.lg),
        AnimatedSwitcher(
          duration: context.motion.fast,
          child: Container(
            key: ValueKey(status),
            padding: const EdgeInsets.all(AtchaSpace.md),
            decoration: BoxDecoration(
              borderRadius: AtchaRadius.mdAll,
              color: match.conflict
                  ? colors.rose.withValues(alpha: 0.12)
                  : colors.glassBorder.withValues(alpha: 0.12),
            ),
            child: Semantics(
              liveRegion: true,
              child: Text(
                status,
                key: const ValueKey('duel-status'),
                textAlign: TextAlign.center,
                style: type.subhead.copyWith(color: colors.textPrimary),
              ),
            ),
          ),
        ),

        if (match.myPick != null && !match.partnerPicked) ...[
          const SizedBox(height: AtchaSpace.lg),
          DuelInviteButton(partner: partner),
        ],
      ],
    );
  }
}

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
    final colors = context.colors;
    final type = context.type;
    return AtchaPressable(
      semanticLabel: '$badge: $label',
      selected: mine,
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.lgAll,
      haptic: AtchaHaptic.selection,
      pressScale: context.motion.pressScaleSubtle,
      onPressed: enabled ? onPressed : null,
      builder: (context, state) => AnimatedContainer(
        duration: context.motion.fast,
        constraints: const BoxConstraints(minHeight: 112),
        padding: const EdgeInsets.all(AtchaSpace.lg),
        decoration: BoxDecoration(
          borderRadius: AtchaRadius.lgAll,
          color: mine
              ? colors.rose.withValues(alpha: 0.28)
              : leading
              ? colors.rose.withValues(alpha: 0.12)
              : colors.glassBorder.withValues(alpha: 0.14),
          border: Border.all(
            color: mine
                ? colors.rose
                : leading
                ? colors.rose.withValues(alpha: 0.5)
                : colors.glassBorder,
            width: mine ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Who picked this side, as small photos (both when you agree).
            AnimatedSize(
              duration: context.motion.fast,
              child: pickers.isEmpty
                  ? const SizedBox(width: double.infinity)
                  : Padding(
                      padding: const EdgeInsets.only(bottom: AtchaSpace.sm),
                      child: Row(
                        key: const ValueKey('duel-pickers'),
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (final (i, p) in pickers.indexed)
                            Padding(
                              padding: EdgeInsets.only(
                                left: i == 0 ? 0 : AtchaSpace.xs,
                              ),
                              child: p,
                            ),
                        ],
                      ),
                    ),
            ),
            Text(
              mine ? context.l10n.duelPick : badge,
              style: type.caption.copyWith(
                color: mine || leading ? colors.rose : colors.textTertiary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AtchaSpace.sm),
            Text(
              label,
              textAlign: TextAlign.center,
              style: type.title2.copyWith(color: colors.textPrimary),
              textScaler: AtchaType.displayScaler(context),
            ),
          ],
        ),
      ),
    );
  }
}

/// A picker's photo on a side: the real profile photo, the initial when
/// there is none (the shared Avatar does that).
Widget _picker(String name, ImageProvider? image, {required bool me}) => Avatar(
  key: ValueKey(me ? 'duel-picker-me' : 'duel-picker-partner'),
  initial: name,
  image: image,
  role: me ? AvatarRole.you : AvatarRole.partner,
  size: 28,
  semanticLabel: name,
);

/// The week's result: the one option you both kept choosing, with both of
/// your photos on it (the bracket only moves when you agree, so the winner
/// is always a shared pick), how long it held its place, and the four that
/// came closest. One glass card; no confetti, no score.
class _Results extends StatelessWidget {
  const _Results({required this.match, required this.people});

  final DuelMatch match;
  final _People people;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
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
          ),
        ),
        const SizedBox(height: AtchaSpace.md),
        GlassSurface(
          key: const ValueKey('duel-results'),
          padding: const EdgeInsets.fromLTRB(
            AtchaSpace.lg,
            AtchaSpace.xl,
            AtchaSpace.lg,
            AtchaSpace.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Eyebrow(l10n.duelSharedChampion, color: colors.rose),
              const SizedBox(height: AtchaSpace.md),
              Semantics(
                header: true,
                child: Text(
                  options[p.champion],
                  key: const ValueKey('duel-champion'),
                  style: type.title1.copyWith(color: colors.textPrimary),
                  textScaler: AtchaType.displayScaler(context),
                ),
              ),
              const SizedBox(height: AtchaSpace.md),
              // Both photos on the winner: the pick was yours together.
              Row(
                children: [
                  SizedBox(
                    width: 28 + 20,
                    height: 28,
                    child: Stack(
                      children: [
                        _picker(people.me, people.myImage, me: true),
                        Positioned(
                          left: 20,
                          child: _picker(
                            people.partner,
                            people.partnerImage,
                            me: false,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AtchaSpace.sm),
                  Expanded(
                    child: Text(
                      held > 0
                          ? '${l10n.duelBothChose} · ${l10n.duelChampionRounds(held)}'
                          : l10n.duelBothChose,
                      style: type.footnote.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              if (runnersUp.isNotEmpty) ...[
                const SizedBox(height: AtchaSpace.xl),
                Divider(height: 1, color: context.veil(0.08)),
                const SizedBox(height: AtchaSpace.lg),
                Eyebrow(l10n.duelRunnersUp),
                const SizedBox(height: AtchaSpace.sm),
                for (final (i, o) in runnersUp.indexed)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AtchaSpace.xs,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: AtchaSpace.xl,
                          child: Text(
                            '${i + 2}',
                            style: type
                                .tabular(type.subhead)
                                .copyWith(color: colors.textTertiary),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            options[o],
                            style: type.subhead.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AtchaSpace.lg),
        Text(
          l10n.duelNewDuelArrivesOn,
          textAlign: TextAlign.center,
          style: type.caption.copyWith(color: colors.textTertiary),
        ),
      ],
    );
  }
}

/// The card at the top of Keşfet: the whole duel scene, its name and one
/// sentence, in the same glass as the quiz and game tiles. Status, counts
/// and who joined live on the duel page.
class DuelEntry extends ConsumerWidget {
  const DuelEntry({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = ref.watch(duelProvider).value;
    if (m == null) return const SizedBox.shrink();
    final colors = context.colors;
    final type = context.type;
    final world = colors.family(AtchaFamily.thisOrThat);
    final title = context.l10n.duelDuelWeek;
    final line = context.l10n.duelNewTopicEveryWeek;
    return AtchaPressable(
      key: const ValueKey('duel-entry'),
      semanticLabel: '$title. $line',
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.lgAll,
      pressScale: context.motion.pressScaleSubtle,
      onPressed: () => unawaited(context.push(Routes.duel)),
      builder: (context, state) => AnimatedContainer(
        duration: context.motion.fast,
        clipBehavior: Clip.antiAlias,
        decoration: exploreTileDecoration(
          world,
          highlighted: state.highlighted,
        ),
        child: Stack(
          children: [
            ExploreTileSheen(world: world),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AtchaSpace.lg,
                AtchaSpace.md,
                AtchaSpace.lg,
                AtchaSpace.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    key: const ValueKey('duel-entry-art'),
                    height: 104,
                    child: _DuelScene(topicId: m.topicId),
                  ),
                  const SizedBox(height: AtchaSpace.sm),
                  Text(
                    title,
                    style: type.headline.copyWith(color: colors.textPrimary),
                  ),
                  const SizedBox(height: AtchaSpace.xs),
                  Text(
                    line,
                    key: const ValueKey('duel-entry-line'),
                    style: type.footnote.copyWith(color: colors.textSecondary),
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

/// The duel's full scene (both sides and the trophy), unframed.
class _DuelScene extends StatelessWidget {
  const _DuelScene({this.topicId});

  final String? topicId;

  @override
  Widget build(BuildContext context) => Image.asset(
    (AtchaArtwork.forDuelTopic(topicId) ?? AtchaArtwork.gameDuel).assetFor(
      context.colors.variant,
    ),
    fit: BoxFit.contain,
    gaplessPlayback: true,
    excludeFromSemantics: true,
    errorBuilder: (context, _, _) => Center(
      child: ObjectGlyph(
        AtchaObject.balanceScale,
        size: 72,
        color: context.colors.rose,
      ),
    ),
  );
}
