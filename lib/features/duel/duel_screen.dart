import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../core/supabase/failure.dart';
import '../../design/art/art.dart';
import '../../design/design.dart';
import '../session/presentation/session_controller.dart';
import 'duel_data.dart';

String _t(BuildContext c, String tr, String en) =>
    Localizations.localeOf(c).languageCode == 'en' ? en : tr;

/// The duel's own art: two glass forms facing each other (BORDO / GÜNEŞ).
class DuelArt extends StatelessWidget {
  const DuelArt({super.key, this.size = 56, this.wide = false});

  final double size;

  /// The whole scene (two sides and the shared trophy) at [size] high,
  /// in a soft glass frame; otherwise a square crop on the trophy.
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final variant = context.colors.variant;
    final asset = AtchaArtwork.gameDuel.assetFor(variant);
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

  @override
  void initState() {
    super.initState();
    unawaited(_join());
    _poll = Timer.periodic(const Duration(seconds: 4), (_) {
      final m = _match;
      if (mounted && (m == null || !m.finished)) unawaited(_refresh());
    });
  }

  @override
  void dispose() {
    _poll?.cancel();
    unawaited(_signal?.cancel());
    super.dispose();
  }

  void _listen() {
    final couple = ref.read(sessionProvider).value?.couple?.id;
    if (couple == null || couple == _couple) return;
    _couple = couple;
    _signal = ref.read(duelSignalProvider).changes(couple).listen((_) {
      if (mounted) unawaited(_refresh());
    });
  }

  void _ping() {
    final couple = _couple;
    if (couple != null) ref.read(duelSignalProvider).ping(couple);
  }

  Future<void> _join() async {
    _listen();
    try {
      final m = await ref.read(duelRepositoryProvider).join();
      if (mounted) setState(() => _match = m);
      _ping();
    } on Object catch (e) {
      if (mounted) setState(() => _notice = mapError(e).message(context.l10n));
    }
  }

  Future<void> _refresh() async {
    try {
      final m = await ref.read(duelRepositoryProvider).match();
      if (mounted) setState(() => _match = m);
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
    });
    try {
      final next = await ref
          .read(duelRepositoryProvider)
          .pick(state.next, side);
      if (mounted) setState(() => _match = next);
      _ping();
      if (next.finished) ref.invalidate(duelProvider);
    } on Object catch (e) {
      if (mounted) setState(() => _notice = mapError(e).message(context.l10n));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = _match;
    final session = ref.watch(sessionProvider).value;
    final partner = session?.partner?.firstName.isNotEmpty == true
        ? session!.partner!.firstName
        : context.l10n.partnerFallbackName;
    final lang = Localizations.localeOf(context).languageCode;
    if (m == null) {
      return AtchaPage(
        notice: _notice,
        children: [
          AtchaPageTitle(
            title: _t(context, 'Haftanın Düellosu', 'Duel of the week'),
          ),
          const SizedBox(height: AtchaSpace.x2l),
          const SkeletonBox(height: 280, radius: AtchaRadius.lgAll),
        ],
      );
    }
    return AtchaPage(
      notice: _notice,
      children: [
        const DuelArt(size: 112, wide: true),
        const SizedBox(height: AtchaSpace.lg),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Eyebrow(_t(context, 'HAFTANIN DÜELLOSU', 'DUEL OF THE WEEK')),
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
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AtchaSpace.lg),
        if (!m.started)
          _Lobby(match: m, partner: partner)
        else if (m.finished)
          _Results(match: m)
        else
          _Round(match: m, partner: partner, busy: _busy, onPick: _pick),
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
    Widget seat(String who, bool inside) => Row(
      children: [
        Icon(
          inside ? AtchaIcons.successFill : AtchaIcons.waiting,
          size: 18,
          color: inside ? colors.sage : colors.textTertiary,
        ),
        const SizedBox(width: AtchaSpace.sm),
        Text(
          inside
              ? _t(context, '$who katıldı', '$who joined')
              : _t(context, '$who bekleniyor', 'Waiting for $who'),
          style: type.subhead.copyWith(color: colors.textPrimary),
        ),
      ],
    );
    return GlassSurface(
      key: const ValueKey('duel-lobby'),
      padding: const EdgeInsets.all(AtchaSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _t(
              context,
              'Düello ikiniz de buradayken başlar. Her turda ikiniz de aynı seçeneği seçince ilerlersiniz.',
              'The duel starts when you are both here. Each round moves on when you both pick the same side.',
            ),
            style: type.subhead.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: AtchaSpace.lg),
          seat(context.l10n.you, match.joinedMe),
          const SizedBox(height: AtchaSpace.sm),
          seat(partner, match.joinedPartner),
        ],
      ),
    );
  }
}

class _Round extends StatelessWidget {
  const _Round({
    required this.match,
    required this.partner,
    required this.busy,
    required this.onPick,
  });

  final DuelMatch match;
  final String partner;
  final bool busy;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final p = match.state!;
    final options = match.options;
    String label(String side) =>
        options[side == 'leader' ? p.champion : p.challenger!];
    final status = match.conflict
        ? _t(
            context,
            'Farklı seçtiniz: sen “${label(match.myPick!)}”, $partner “${label(match.partnerPick!)}”. Anlaşana kadar yeniden seçin.',
            'You differ: you “${label(match.myPick!)}”, $partner “${label(match.partnerPick!)}”. Pick again until you agree.',
          )
        : match.myPick != null
        ? _t(context, '$partner seçiyor…', '$partner is choosing…')
        : match.partnerPicked
        ? _t(
            context,
            '$partner seçti, sıra sende',
            '$partner picked, your turn',
          )
        : _t(context, 'İkiniz de seçin', 'Both of you pick');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                _t(context, 'Lider devam eder', 'The leader stays'),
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
              ? _t(
                  context,
                  'Lider · ${p.wins[p.champion]} galibiyet',
                  'Leader · ${p.wins[p.champion]} wins',
                )
              : _t(context, 'Lider', 'Leader'),
          leading: true,
          mine: match.myPick == 'leader',
          enabled: !busy,
          onPressed: () => onPick('leader'),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AtchaSpace.sm),
          child: Center(
            child: Text(
              _t(context, 'ya da', 'or'),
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
          badge: _t(context, 'Rakip', 'Challenger'),
          leading: false,
          mine: match.myPick == 'challenger',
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
  });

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
            Text(
              mine ? _t(context, 'Senin seçimin', 'Your pick') : badge,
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

class _Results extends StatelessWidget {
  const _Results({required this.match});

  final DuelMatch match;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final p = match.state!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GlassSurface(
          padding: const EdgeInsets.all(AtchaSpace.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _t(context, 'Ortak şampiyonunuz', 'Your shared champion'),
                style: type.caption.copyWith(color: colors.textTertiary),
              ),
              const SizedBox(height: AtchaSpace.xs),
              Text(
                match.options[p.champion],
                style: type.title1.copyWith(color: colors.textPrimary),
              ),
              const SizedBox(height: AtchaSpace.md),
              for (final (i, o) in p.top(5).skip(1).indexed)
                Padding(
                  padding: const EdgeInsets.only(top: AtchaSpace.xxs),
                  child: Text(
                    '${i + 2}. ${match.options[o]}',
                    style: type.subhead.copyWith(color: colors.textSecondary),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: AtchaSpace.lg),
        Text(
          _t(
            context,
            'Yeni düello pazartesi geliyor.',
            'A new duel arrives on Monday.',
          ),
          textAlign: TextAlign.center,
          style: type.caption.copyWith(color: colors.textTertiary),
        ),
      ],
    );
  }
}

/// The row at the top of Keşfet: this week's duel in a quiet glass frame,
/// the size of a settings row, with its own art.
class DuelEntry extends ConsumerWidget {
  const DuelEntry({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = ref.watch(duelProvider).value;
    if (m == null) return const SizedBox.shrink();
    final colors = context.colors;
    final type = context.type;
    final lang = Localizations.localeOf(context).languageCode;
    final partner =
        ref.watch(sessionProvider).value?.partner?.firstName ??
        context.l10n.partnerFallbackName;
    final p = m.state;
    final status = m.finished && p != null
        ? _t(
            context,
            'Şampiyonunuz: ${m.options[p.champion]}',
            'Your champion: ${m.options[p.champion]}',
          )
        : m.started && p != null
        ? _t(
            context,
            'Devam edin · ${p.picks}/${p.total}',
            'Continue · ${p.picks}/${p.total}',
          )
        : m.joinedPartner && !m.joinedMe
        ? _t(context, '$partner katıldı, seni bekliyor', '$partner is waiting')
        : _t(context, '64 seçenek · ikiniz birlikte', '64 options · together');
    return AtchaPressable(
      key: const ValueKey('duel-entry'),
      semanticLabel:
          '${_t(context, 'Haftanın Düellosu', 'Duel of the week')}: ${m.title.resolve(lang)}. $status',
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.lgAll,
      pressScale: context.motion.pressScaleSubtle,
      onPressed: () => unawaited(context.push(Routes.duel)),
      builder: (context, state) => GlassSurface(
        tint: colors.rose.withValues(alpha: state.highlighted ? 0.1 : 0.05),
        padding: const EdgeInsets.symmetric(
          horizontal: AtchaSpace.md,
          vertical: AtchaSpace.sm + 2,
        ),
        child: Row(
          children: [
            const DuelArt(size: 48),
            const SizedBox(width: AtchaSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${_t(context, 'Haftanın Düellosu', 'Duel of the week')} · ${m.title.resolve(lang)}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: type.subhead.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    status,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: type.caption.copyWith(color: colors.textSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AtchaSpace.sm),
            Icon(
              AtchaIcons.chevron,
              size: AtchaIcons.scaled(context, 16),
              color: colors.textTertiary,
            ),
          ],
        ),
      ),
    );
  }
}
