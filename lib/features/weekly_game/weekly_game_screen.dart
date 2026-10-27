import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/router.dart';
import '../../core/supabase/failure.dart';
import '../../design/art/art.dart';
import '../../design/design.dart';
import '../duel/duel_data.dart';
import '../duel/duel_screen.dart' show DuelEntry;
import '../play/presentation/hub/hub_cards.dart';
import '../session/data/session_repository.dart';
import '../session/presentation/avatar_providers.dart';
import '../session/presentation/session_controller.dart';
import 'weekly_game_data.dart';

/// The art of a weekly game that is not the duel: the scene when built,
/// the glass object when not. The ranking game's podium is stored under the
/// artwork id `weekly_predict`, a file name from before it was renamed.
class WeeklyGameArt extends StatelessWidget {
  const WeeklyGameArt({super.key, required this.kind, this.height = 112});

  final WeeklyKind kind;
  final double height;

  AtchaArtwork get artwork => switch (kind) {
    WeeklyKind.auction => AtchaArtwork.gameAuction,
    _ => AtchaArtwork.gameWeeklyPredict,
  };

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SizedBox(
      height: height,
      child: Image.asset(
        artwork.assetFor(colors.variant),
        fit: BoxFit.contain,
        gaplessPlayback: true,
        excludeFromSemantics: true,
        errorBuilder: (context, _, _) => Center(
          child: ObjectGlyph(
            kind == WeeklyKind.auction
                ? AtchaObject.balanceScale
                : AtchaObject.gameDie,
            size: 72,
            color: colors.rose,
          ),
        ),
      ),
    );
  }
}

String weeklyEyebrow(BuildContext context, WeeklyKind kind) => switch (kind) {
  WeeklyKind.duel => context.l10n.duelDuelWeek,
  WeeklyKind.ranking => context.l10n.weeklyRankingName,
  WeeklyKind.auction => context.l10n.weeklyAuctionName,
};

/// Haftanın Sıralama Oyunu and Haftanın Açık Artırması: played apart, shown
/// together. The duel has its own screen; asking for it here hands over.
class WeeklyGameScreen extends ConsumerStatefulWidget {
  const WeeklyGameScreen({super.key});

  @override
  ConsumerState<WeeklyGameScreen> createState() => _WeeklyGameScreenState();
}

class _WeeklyGameScreenState extends ConsumerState<WeeklyGameScreen> {
  WeeklyGame? _game;
  String? _notice;
  bool _busy = false;
  Timer? _poll;
  StreamSubscription<void>? _signal;
  String? _couple;

  @override
  void initState() {
    super.initState();
    unawaited(_refresh());
    // Realtime tells us at once; this is only the fallback.
    _poll = Timer.periodic(const Duration(seconds: 15), (_) {
      if (mounted && !(_game?.finished ?? false)) unawaited(_refresh());
    });
  }

  @override
  void dispose() {
    _poll?.cancel();
    unawaited(_signal?.cancel());
    super.dispose();
  }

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

  Future<void> _refresh() async {
    try {
      final g = await ref.read(weeklyGameRepositoryProvider).current();
      if (mounted) setState(() => _game = g);
    } on Object catch (e) {
      if (mounted && _game == null) {
        setState(() => _notice = mapError(e).message(context.l10n));
      }
    }
  }

  Future<void> _run(Future<WeeklyGame> Function() action) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _notice = null;
    });
    try {
      final g = await action();
      if (mounted) setState(() => _game = g);
      _ping();
      ref.invalidate(weeklyGameProvider);
    } on Object catch (e) {
      if (mounted) setState(() => _notice = mapError(e).message(context.l10n));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider).value;
    _listen(session?.couple?.id);
    final g = _game;
    final l10n = context.l10n;
    if (g == null) {
      return AtchaPage(
        notice: _notice,
        children: const [
          SizedBox(height: AtchaSpace.x2l),
          SkeletonBox(height: 280, radius: AtchaRadius.lgAll),
        ],
      );
    }
    final lang = Localizations.localeOf(context).languageCode;
    final partnerName = session?.partner?.firstName.isNotEmpty == true
        ? session!.partner!.firstName
        : l10n.partnerFallbackName;
    final myId = ref.watch(sessionRepositoryProvider).currentUserId ?? '';
    final people = _People(
      meId: myId,
      meName: session?.me.firstName ?? '',
      partnerName: partnerName,
      myImage: ref.watch(myAvatarImageProvider),
      partnerImage: ref.watch(partnerAvatarImageProvider),
    );
    if (g.kind == WeeklyKind.duel || g.empty) {
      return AtchaPage(
        notice: _notice,
        children: [
          AtchaPageTitle(title: weeklyEyebrow(context, g.kind)),
          const SizedBox(height: AtchaSpace.lg),
          Text(
            g.empty ? l10n.weeklyEmpty : l10n.duelNewTopicEveryWeek,
            style: context.type.callout.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
        ],
      );
    }
    return AtchaPage(
      notice: _notice,
      children: [
        WeeklyGameArt(kind: g.kind),
        const SizedBox(height: AtchaSpace.lg),
        Eyebrow(weeklyEyebrow(context, g.kind)),
        const SizedBox(height: AtchaSpace.xxs),
        Semantics(
          header: true,
          child: Text(
            g.title.resolve(lang),
            key: const ValueKey('weekly-title'),
            style: context.type.title2.copyWith(
              color: context.colors.textPrimary,
            ),
          ),
        ),
        const SizedBox(height: AtchaSpace.xs),
        Text(
          g.subtitle.resolve(lang),
          style: context.type.subhead.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
        const SizedBox(height: AtchaSpace.lg),
        if (g.revealed)
          (g.kind == WeeklyKind.ranking
              ? _RankingResult(game: g, people: people)
              : _AuctionResult(
                  game: g,
                  people: people,
                  busy: _busy,
                  onVote: (id) => _run(
                    () => ref.read(weeklyGameRepositoryProvider).vote(id),
                  ),
                ))
        else if (g.answered)
          _Waiting(game: g, partner: partnerName)
        else if (g.kind == WeeklyKind.ranking)
          _RankingBoard(
            game: g,
            partner: partnerName,
            busy: _busy,
            onSubmit: (ids) => _run(
              () => ref
                  .read(weeklyGameRepositoryProvider)
                  .submit(WeeklyKind.ranking, ids),
            ),
          )
        else
          _AuctionBoard(
            game: g,
            partner: partnerName,
            busy: _busy,
            onSubmit: (ids) => _run(
              () => ref
                  .read(weeklyGameRepositoryProvider)
                  .submit(WeeklyKind.auction, ids),
            ),
          ),
        const SizedBox(height: AtchaSpace.xl),
        _SourceLine(game: g),
        const SizedBox(height: AtchaSpace.sm),
        Text(
          l10n.weeklyNextWeek,
          textAlign: TextAlign.center,
          style: context.type.caption.copyWith(
            color: context.colors.textTertiary,
          ),
        ),
      ],
    );
  }
}

@immutable
class _People {
  const _People({
    required this.meId,
    required this.meName,
    required this.partnerName,
    required this.myImage,
    required this.partnerImage,
  });

  final String meId;
  final String meName;
  final String partnerName;
  final ImageProvider? myImage;
  final ImageProvider? partnerImage;
}

class _SourceLine extends StatelessWidget {
  const _SourceLine({required this.game});

  final WeeklyGame game;

  @override
  Widget build(BuildContext context) {
    final name = game.sourceName;
    if (name == null) return const SizedBox.shrink();
    final lang = Localizations.localeOf(context).languageCode;
    final note = game.sourceNote?.resolve(lang);
    final url = game.sourceUrl;
    final text = [
      context.l10n.weeklySource(name, game.sourceLicense ?? ''),
      ?note,
    ].join(' · ');
    return Semantics(
      link: url != null,
      child: GestureDetector(
        onTap: url == null
            ? null
            : () => unawaited(
                launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
              ),
        child: Text(
          text,
          key: const ValueKey('weekly-source'),
          textAlign: TextAlign.center,
          style: context.type.caption.copyWith(
            color: context.colors.textTertiary,
            decoration: url == null ? null : TextDecoration.underline,
          ),
        ),
      ),
    );
  }
}

class _Waiting extends StatelessWidget {
  const _Waiting({required this.game, required this.partner});

  final WeeklyGame game;
  final String partner;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final mine = game.myAnswer ?? const [];
    return GlassSurface(
      key: const ValueKey('weekly-waiting'),
      padding: const EdgeInsets.all(AtchaSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Eyebrow(l10n.weeklyAnswerSealed, color: colors.rose),
          const SizedBox(height: AtchaSpace.sm),
          Text(
            l10n.weeklyWaitingFor(partner),
            style: context.type.callout.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: AtchaSpace.lg),
          for (final (i, id) in mine.indexed)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AtchaSpace.xxs),
              child: Text(
                '${i + 1}. ${game.item(id)?.label.resolve(lang) ?? ''}',
                style: context.type.subhead.copyWith(color: colors.textPrimary),
              ),
            ),
        ],
      ),
    );
  }
}

// ── Sıralama ────────────────────────────────────────────────────────────────

class _RankingBoard extends StatefulWidget {
  const _RankingBoard({
    required this.game,
    required this.partner,
    required this.busy,
    required this.onSubmit,
  });

  final WeeklyGame game;
  final String partner;
  final bool busy;
  final ValueChanged<List<String>> onSubmit;

  @override
  State<_RankingBoard> createState() => _RankingBoardState();
}

class _RankingBoardState extends State<_RankingBoard> {
  late final List<String> _order = [for (final i in widget.game.items) i.id];

  void _move(int from, int to) {
    if (to < 0 || to >= _order.length || from == to) return;
    setState(() => _order.insert(to, _order.removeAt(from)));
    unawaited(HapticFeedback.selectionClick());
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.game.partnerAnswered)
          Padding(
            padding: const EdgeInsets.only(bottom: AtchaSpace.sm),
            child: Text(
              l10n.weeklyPartnerAnswered(widget.partner),
              key: const ValueKey('weekly-partner-answered'),
              style: type.footnote.copyWith(color: colors.rose),
            ),
          ),
        Text(
          l10n.weeklyRankingHint,
          style: type.footnote.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: AtchaSpace.sm),
        ReorderableListView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          buildDefaultDragHandles: false,
          onReorderItem: _move,
          children: [
            for (final (i, id) in _order.indexed)
              Padding(
                key: ValueKey('rank-$id'),
                padding: const EdgeInsets.only(bottom: AtchaSpace.sm),
                child: ReorderableDelayedDragStartListener(
                  index: i,
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 56),
                    padding: const EdgeInsets.only(left: AtchaSpace.md),
                    decoration: BoxDecoration(
                      borderRadius: AtchaRadius.mdAll,
                      color: colors.textPrimary.withValues(alpha: 0.06),
                      border: Border.all(
                        color: i == 0
                            ? colors.rose.withValues(alpha: 0.7)
                            : colors.textPrimary.withValues(alpha: 0.14),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: i == 0
                                ? colors.rose
                                : colors.textPrimary.withValues(alpha: 0.12),
                          ),
                          child: Text(
                            '${i + 1}',
                            style: type.footnote.copyWith(
                              color: i == 0
                                  ? colors.onAction
                                  : colors.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: AtchaSpace.md),
                        Expanded(
                          child: Text(
                            widget.game.item(id)?.label.resolve(lang) ?? '',
                            style: type.bodyStrong.copyWith(
                              color: colors.textPrimary,
                            ),
                          ),
                        ),
                        AtchaIconButton(
                          icon: AtchaIcons.chevronUp,
                          semanticLabel: l10n.heartsMoveUp,
                          onPressed: i == 0 ? null : () => _move(i, i - 1),
                        ),
                        AtchaIconButton(
                          icon: AtchaIcons.chevronDown,
                          semanticLabel: l10n.heartsMoveDown,
                          onPressed: i == _order.length - 1
                              ? null
                              : () => _move(i, i + 1),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: AtchaSpace.sm),
        AtchaButton.primary(
          key: const ValueKey('rank-confirm'),
          label: l10n.heartsThisMyOrder,
          icon: AtchaIcons.check,
          loading: widget.busy,
          onPressed: widget.busy
              ? null
              : () => widget.onSubmit(List.of(_order)),
        ),
      ],
    );
  }
}

class _RankingResult extends StatelessWidget {
  const _RankingResult({required this.game, required this.people});

  final WeeklyGame game;
  final _People people;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final r = game.result!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final nf = NumberFormat.decimalPattern(locale);
    final partnerId = r.answers.keys.firstWhere(
      (k) => k != people.meId,
      orElse: () => '',
    );
    final mine = r.answers[people.meId] ?? const [];
    final theirs = r.answers[partnerId] ?? const [];
    Widget score(String name, String id) => Expanded(
      child: Column(
        children: [
          Text(
            l10n.weeklyPoints(r.scores[id] ?? 0),
            key: ValueKey('weekly-score-$id'),
            style: type.title2.copyWith(color: colors.textPrimary),
          ),
          const SizedBox(height: AtchaSpace.xxs),
          Text(
            name,
            style: type.footnote.copyWith(color: colors.textSecondary),
          ),
          Text(
            l10n.weeklyRankingExact(r.exact[id] ?? 0),
            style: type.caption.copyWith(color: colors.textTertiary),
          ),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The two of you over the score.
        Center(
          child: LoveFigure(
            pickLove(LoveSpot.result, loveClock()),
            height: 150,
          ),
        ),
        const SizedBox(height: AtchaSpace.md),
        GlassSurface(
          key: const ValueKey('weekly-ranking-result'),
          padding: const EdgeInsets.all(AtchaSpace.lg),
          child: Row(
            children: [
              score(people.meName, people.meId),
              score(people.partnerName, partnerId),
            ],
          ),
        ),
        const SizedBox(height: AtchaSpace.lg),
        Eyebrow(l10n.weeklyRankingTruth, color: colors.rose),
        const SizedBox(height: AtchaSpace.sm),
        for (final (i, id) in r.truth.indexed)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AtchaSpace.xs),
            child: Row(
              children: [
                SizedBox(
                  width: AtchaSpace.xl,
                  child: Text(
                    '${i + 1}',
                    style: type
                        .tabular(type.subhead)
                        .copyWith(color: colors.textTertiary),
                  ),
                ),
                Expanded(
                  child: Text(
                    [
                      game.item(id)?.label.resolve(lang) ?? '',
                      if (r.facts[id] case (final n, final u)?)
                        u == 'year' ? '$n' : '${nf.format(n)} $u',
                    ].join(' · '),
                    style: type.subhead.copyWith(color: colors.textPrimary),
                  ),
                ),
                _Mark(
                  hit: i < mine.length && mine[i] == id,
                  label: people.meName,
                ),
                const SizedBox(width: AtchaSpace.xs),
                _Mark(
                  hit: i < theirs.length && theirs[i] == id,
                  label: people.partnerName,
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Mark extends StatelessWidget {
  const _Mark({required this.hit, required this.label});

  final bool hit;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      label: '$label: ${hit ? '✓' : '–'}',
      excludeSemantics: true,
      child: Container(
        width: 22,
        height: 22,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: hit
              ? colors.rose.withValues(alpha: 0.9)
              : colors.textPrimary.withValues(alpha: 0.08),
        ),
        child: hit
            ? Icon(AtchaIcons.check, size: 14, color: colors.onAction)
            : null,
      ),
    );
  }
}

// ── Açık Artırma ────────────────────────────────────────────────────────────

class _AuctionBoard extends StatefulWidget {
  const _AuctionBoard({
    required this.game,
    required this.partner,
    required this.busy,
    required this.onSubmit,
  });

  final WeeklyGame game;
  final String partner;
  final bool busy;
  final ValueChanged<List<String>> onSubmit;

  @override
  State<_AuctionBoard> createState() => _AuctionBoardState();
}

class _AuctionBoardState extends State<_AuctionBoard> {
  static const picks = 5;
  final _chosen = <String>[];

  int get _spent =>
      _chosen.fold(0, (sum, id) => sum + (widget.game.item(id)?.price ?? 0));

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final budget = widget.game.budget ?? 100;
    final left = budget - _spent;
    final over = left < 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.game.partnerAnswered)
          Padding(
            padding: const EdgeInsets.only(bottom: AtchaSpace.sm),
            child: Text(
              l10n.weeklyPartnerAnswered(widget.partner),
              key: const ValueKey('weekly-partner-answered'),
              style: type.footnote.copyWith(color: colors.rose),
            ),
          ),
        GlassSurface(
          padding: const EdgeInsets.symmetric(
            horizontal: AtchaSpace.lg,
            vertical: AtchaSpace.md,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.weeklyAuctionBudget(left, budget),
                  key: const ValueKey('auction-budget'),
                  style: type.headline.copyWith(
                    color: over ? colors.error : colors.textPrimary,
                  ),
                ),
              ),
              Text(
                l10n.weeklyAuctionPicked(_chosen.length, picks),
                style: type.footnote.copyWith(color: colors.textSecondary),
              ),
            ],
          ),
        ),
        const SizedBox(height: AtchaSpace.md),
        for (final item in widget.game.items)
          Padding(
            padding: const EdgeInsets.only(bottom: AtchaSpace.sm),
            child: _AuctionTile(
              key: ValueKey('auction-${item.id}'),
              label: item.label.resolve(lang),
              price: item.price ?? 0,
              selected: _chosen.contains(item.id),
              enabled: _chosen.contains(item.id) || _chosen.length < picks,
              onTap: () => setState(() {
                if (!_chosen.remove(item.id)) _chosen.add(item.id);
                unawaited(HapticFeedback.selectionClick());
              }),
            ),
          ),
        if (over)
          Padding(
            padding: const EdgeInsets.only(bottom: AtchaSpace.sm),
            child: Text(
              l10n.weeklyAuctionOverBudget,
              style: type.footnote.copyWith(color: colors.error),
            ),
          ),
        AtchaButton.primary(
          key: const ValueKey('auction-confirm'),
          label: l10n.weeklyAuctionConfirm,
          icon: AtchaIcons.check,
          loading: widget.busy,
          onPressed: widget.busy || over || _chosen.length != picks
              ? null
              : () => widget.onSubmit(List.of(_chosen)),
        ),
      ],
    );
  }
}

class _AuctionTile extends StatelessWidget {
  const _AuctionTile({
    super.key,
    required this.label,
    required this.price,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final int price;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    return AtchaPressable(
      semanticLabel: '$label, ${context.l10n.weeklyPoints(price)}',
      onPressed: enabled ? onTap : null,
      builder: (context, state) => AnimatedContainer(
        duration: context.motion.fast,
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(
          horizontal: AtchaSpace.md,
          vertical: AtchaSpace.sm,
        ),
        decoration: BoxDecoration(
          borderRadius: AtchaRadius.mdAll,
          color: selected
              ? colors.rose.withValues(alpha: 0.16)
              : colors.textPrimary.withValues(alpha: enabled ? 0.06 : 0.03),
          border: Border.all(
            color: selected
                ? colors.rose.withValues(alpha: 0.8)
                : colors.textPrimary.withValues(alpha: 0.14),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: type.bodyStrong.copyWith(
                  color: enabled ? colors.textPrimary : colors.textTertiary,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AtchaSpace.sm,
                vertical: AtchaSpace.xxs,
              ),
              decoration: BoxDecoration(
                borderRadius: AtchaRadius.smAll,
                color: colors.textPrimary.withValues(alpha: 0.10),
              ),
              child: Text(
                '$price',
                style: type
                    .tabular(type.footnote)
                    .copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
            const SizedBox(width: AtchaSpace.sm),
            Icon(
              selected ? AtchaIcons.check : null,
              size: 18,
              color: colors.rose,
            ),
          ],
        ),
      ),
    );
  }
}

class _AuctionResult extends StatelessWidget {
  const _AuctionResult({
    required this.game,
    required this.people,
    required this.busy,
    required this.onVote,
  });

  final WeeklyGame game;
  final _People people;
  final bool busy;
  final ValueChanged<String> onVote;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final r = game.result!;
    final partnerId = r.answers.keys.firstWhere(
      (k) => k != people.meId,
      orElse: () => '',
    );
    String nameOf(String id) =>
        id == people.meId ? people.meName : people.partnerName;
    Widget roster(String id) => Expanded(
      child: GlassSurface(
        key: ValueKey('roster-$id'),
        padding: const EdgeInsets.all(AtchaSpace.md),
        tint: r.winner == id ? colors.rose.withValues(alpha: 0.12) : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.weeklyRosterOf(nameOf(id)),
              style: type.footnote.copyWith(
                color: colors.rose,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AtchaSpace.sm),
            for (final pick in r.answers[id] ?? const <String>[])
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AtchaSpace.xxs),
                child: Text(
                  game.item(pick)?.label.resolve(lang) ?? '',
                  style: type.subhead.copyWith(color: colors.textPrimary),
                ),
              ),
            const SizedBox(height: AtchaSpace.xs),
            Text(
              l10n.weeklyPoints(r.totals[id] ?? 0),
              style: type.caption.copyWith(color: colors.textTertiary),
            ),
          ],
        ),
      ),
    );
    final voted = game.myVote != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            roster(people.meId),
            const SizedBox(width: AtchaSpace.md),
            roster(partnerId),
          ],
        ),
        const SizedBox(height: AtchaSpace.xl),
        if (r.allVoted)
          GlassSurface(
            key: const ValueKey('weekly-auction-verdict'),
            padding: const EdgeInsets.all(AtchaSpace.lg),
            child: Text(
              r.winner == null
                  ? l10n.weeklyAuctionSplit
                  : l10n.weeklyAuctionWinner(nameOf(r.winner!)),
              textAlign: TextAlign.center,
              style: type.headline.copyWith(color: colors.textPrimary),
            ),
          )
        else ...[
          Eyebrow(l10n.weeklyAuctionVoteTitle, color: colors.rose),
          const SizedBox(height: AtchaSpace.sm),
          if (voted)
            Text(
              l10n.weeklyAuctionVoted(people.partnerName),
              key: const ValueKey('weekly-voted'),
              style: type.callout.copyWith(color: colors.textSecondary),
            )
          else ...[
            AtchaButton.secondary(
              key: const ValueKey('vote-mine'),
              label: l10n.weeklyRosterOf(people.meName),
              loading: busy,
              onPressed: busy ? null : () => onVote(people.meId),
            ),
            const SizedBox(height: AtchaSpace.sm),
            AtchaButton.secondary(
              key: const ValueKey('vote-theirs'),
              label: l10n.weeklyRosterOf(people.partnerName),
              loading: busy,
              onPressed: busy ? null : () => onVote(partnerId),
            ),
          ],
        ],
      ],
    );
  }
}

/// The card at the top of Keşfet: this week's game. The duel weeks keep the
/// duel's own card; the other two get theirs, in the same glass.
class WeeklyGameEntry extends ConsumerWidget {
  const WeeklyGameEntry({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(weeklyGameProvider).value;
    if (game == null || game.kind == WeeklyKind.duel) {
      return const DuelEntry();
    }
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    final world = colors.family(AtchaFamily.thisOrThat);
    final title = weeklyEyebrow(context, game.kind);
    final line = game.kind == WeeklyKind.ranking
        ? l10n.weeklyEntryRankingLine
        : l10n.weeklyEntryAuctionLine;
    return AtchaPressable(
      key: const ValueKey('weekly-entry'),
      semanticLabel: '$title. $line',
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.lgAll,
      pressScale: context.motion.pressScaleSubtle,
      onPressed: () => unawaited(context.push(Routes.weeklyGame)),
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
                  WeeklyGameArt(
                    key: const ValueKey('weekly-entry-art'),
                    kind: game.kind,
                    height: 104,
                  ),
                  const SizedBox(height: AtchaSpace.sm),
                  Text(
                    title,
                    style: type.headline.copyWith(color: colors.textPrimary),
                  ),
                  const SizedBox(height: AtchaSpace.xs),
                  Text(
                    line,
                    key: const ValueKey('weekly-entry-line'),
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
