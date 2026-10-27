import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/supabase/failure.dart';
import '../../../core/time/clock.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../dates/presentation/ideas/date_ideas_controller.dart';
import '../../duel/duel_data.dart';
import '../../guides/presentation/guide_providers.dart';
import '../../monthly_review/presentation/review_entry.dart';
import '../../premium/data/entitlement_repository.dart';
import '../../session/presentation/session_controller.dart';
import '../../weekly_game/weekly_game_screen.dart';
import '../domain/play_catalog.dart';
import '../domain/topic_bond.dart';
import 'hub/bond_blocks.dart';
import 'hub/explore_blocks.dart';
import 'hub/hub_cards.dart';
import 'hub/hub_sections.dart';
import 'hub/play_visuals.dart';
import 'hub/theme_providers.dart';
import 'play_providers.dart';
import 'solo_round_screen.dart';

/// Keşfet: optional depth, layered. First something quick (the quiz and
/// game families, four at a glance, the rest one tap away), then topics to
/// talk about, then a band for when you have real time together (the
/// week's game, journeys, date ideas, the capsule, your own question).
/// Nothing here competes with Today; locked things read as locked and lead
/// to the paywall only from themselves.
class PlayScreen extends ConsumerStatefulWidget {
  const PlayScreen({super.key, this.section});

  /// `deep` opens at "Birlikte vaktiniz varsa" (from Today's Layer 3 entry).
  final String? section;

  @override
  ConsumerState<PlayScreen> createState() => _PlayScreenState();
}

class _PlayScreenState extends ConsumerState<PlayScreen> {
  final _deepKey = GlobalKey();
  bool _allFamilies = false;
  String? _scrolledFor;

  /// The quick families shown before "Tümü".
  static const _glance = 3;

  @override
  void didUpdateWidget(PlayScreen old) {
    super.didUpdateWidget(old);
    if (old.section != widget.section) _scrolledFor = null;
  }

  void _maybeScrollToDeep() {
    if (widget.section != 'deep' || _scrolledFor == widget.section) return;
    final ctx = _deepKey.currentContext;
    if (ctx == null) return;
    _scrolledFor = widget.section;
    unawaited(
      Scrollable.ensureVisible(
        ctx,
        duration: context.motion.slow,
        curve: AtchaMotion.emphasizedDecelerate,
      ),
    );
  }

  Widget _quick(
    BuildContext context, {
    required List<GameFamily> games,
    required double side,
    required bool locked,
  }) {
    final l10n = context.l10n;
    final rest = [...games];
    final shown = _allFamilies ? rest : rest.take(_glance).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: side),
          child: SectionHeader(
            hue: AtchaHue.play,
            title: l10n.exploreQuickTitle,
            subtitle: l10n.exploreQuickSubtitle,
          ),
        ),
        const SizedBox(height: AtchaSpace.sm),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: side),
          child: Column(
            children: [
              for (var i = 0; i < shown.length; i++)
                FamilyRow(
                  game: shown[i],
                  locked: locked,
                  last: i == shown.length - 1,
                  onPressed: () => context.push(
                    locked
                        ? Routes.premium(source: 'explore_family')
                        : Routes.game(shown[i].id),
                  ),
                ),
            ],
          ),
        ),
        if (rest.length > _glance) ...[
          const SizedBox(height: AtchaSpace.sm),
          Center(
            child: AtchaButton.tertiary(
              key: const ValueKey('explore-all-families'),
              label: _allFamilies
                  ? l10n.exploreFewerGames
                  : l10n.exploreAllGames(games.length),
              trailingIcon: _allFamilies
                  ? AtchaIcons.chevronUp
                  : AtchaIcons.chevronDown,
              onPressed: () => setState(() => _allFamilies = !_allFamilies),
            ),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider).value;
    final catalog = ref.watch(playCatalogProvider);
    final l10n = context.l10n;
    final side = hubSide(context);

    Future<void> refresh() async {
      ref
        ..invalidate(playCatalogProvider)
        ..invalidate(playSessionsProvider)
        ..invalidate(packCatalogProvider)
        ..invalidate(topicBondsProvider)
        ..invalidate(guideCatalogProvider)
        ..invalidate(guideSessionsProvider)
        ..invalidate(dateIdeasProvider)
        ..invalidate(duelProvider);
      await ref
          .read(playCatalogProvider.future)
          .catchError((Object _) => PlayCatalog.empty);
    }

    final connected = session?.isConnected ?? false;
    final locked = ref.watch(exploreLockedProvider);
    final data = catalog.value;
    Widget padded(Widget child) => Padding(
      padding: EdgeInsets.symmetric(horizontal: side),
      child: child,
    );
    final now = ref.watch(clockProvider)();
    final yearSeason =
        (now.month == 12 && now.day >= 20) || (now.month == 1 && now.day <= 15);
    final header = padded(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              l10n.navExplore,
              style: context.type.pageTitle.copyWith(
                color: context.colors.textPrimary,
              ),
              textScaler: AtchaType.displayScaler(context),
            ),
          ),
          const SizedBox(height: AtchaSpace.xs),
          Text(
            l10n.exploreLead,
            style: context.type.subhead.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
        ],
      ),
    );
    final List<Widget> body;
    if (data == null) {
      body = [
        header,
        if (catalog.hasError && !catalog.isLoading)
          padded(
            Padding(
              padding: const EdgeInsets.only(top: AtchaSpace.x2l),
              child: ErrorState(
                title: l10n.playLoadErrorTitle,
                message: mapError(catalog.error!).message(l10n),
                onRetry: refresh,
              ),
            ),
          )
        else
          padded(const _HubSkeleton()),
      ];
    } else {
      body = [
        header,
        if (!connected) ...[
          const SizedBox(height: AtchaSpace.xl),
          padded(const _SoloInvite()),
          const SizedBox(height: atchaSectionGap),
          padded(
            SoloGamesShelf(
              games: [
                for (final g in [...data.quizzes, ...data.rounds])
                  if (soloFamilies.contains(g.id)) (g.id, g.title),
              ],
            ),
          ),
          _TopicsShelf(side: side),
        ] else ...[
          if (locked) ...[
            const SizedBox(height: AtchaSpace.xl),
            padded(
              PaperCard(
                child: Builder(
                  builder: (context) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.exploreLockedTitle,
                        style: context.type.headline,
                      ),
                      const SizedBox(height: 8),
                      Text(l10n.exploreLockedBody, style: context.type.subhead),
                    ],
                  ),
                ),
              ),
            ),
          ],
          // The month's review (it draws nothing outside its last five days
          // and carries its own margins), then the next step: a topic, where
          // you are in it, one tap to play. Then the topics themselves, each
          // with its bond stage; the quick games come after.
          padded(const MonthlyReviewEntryCard()),
          const SizedBox(height: AtchaSpace.lg),
          padded(BondHero(locked: locked)),
          _TopicsShelf(side: side),
          const SizedBox(height: atchaSectionGap),
          _quick(
            context,
            games: [...data.quizzes, ...data.rounds],
            side: side,
            locked: locked,
          ),
        ],
        if (connected) ...[
          const SizedBox(height: AtchaSpace.x3l),
          // Layer 3: a band of its own, for an evening or a weekend.
          padded(
            KeyedSubtree(
              key: _deepKey,
              child: SectionHeader(
                hue: AtchaHue.deep,
                title: l10n.exploreDeepTitle,
                subtitle: l10n.exploreDeepSubtitle,
              ),
            ),
          ),
          const SizedBox(height: AtchaSpace.lg),
          padded(const WeeklyGameEntry()),
        ],
        _GuidesShelf(side: side),
        _IdeasShelf(side: side, catalog: data),
        if (connected) ...[
          const SizedBox(height: atchaSectionGap),
          padded(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LinkEntry(
                  key: const ValueKey('explore-capsule'),
                  title: l10n.exploreCapsuleTitle,
                  detail: l10n.exploreCapsuleBody,
                  leading: const _LinkArt(
                    AtchaArtwork.capsuleSealed,
                    hue: AtchaHue.memories,
                  ),
                  onPressed: () => context.push(Routes.capsule),
                ),
                if (yearSeason)
                  LinkEntry(
                    key: const ValueKey('explore-year'),
                    title: l10n.deepYearTitle,
                    detail: l10n.deepYearBody,
                    leading: const _LinkArt(
                      AtchaArtwork.yearInReview,
                      hue: AtchaHue.shared,
                    ),
                    onPressed: () => context.push(Routes.year),
                  ),
                LinkEntry(
                  key: const ValueKey('explore-ask'),
                  title: l10n.exploreAskTitle,
                  detail: l10n.exploreAskBody,
                  leading: const _LinkArt(
                    AtchaArtwork.customQuestion,
                    hue: AtchaHue.talk,
                  ),
                  badge: locked || !data.isPremium ? l10n.atchaPlus : null,
                  onPressed: () => context.push(
                    locked || !data.isPremium
                        ? Routes.premium(source: 'explore_ask')
                        : Routes.ask,
                  ),
                  last: true,
                ),
              ],
            ),
          ),
        ],
        if (connected && !data.isPremium && !locked) ...[
          const SizedBox(height: AtchaSpace.xl),
          padded(
            Text(
              l10n.playFreeNote(data.freeGamesPerDay),
              textAlign: TextAlign.center,
              style: context.type.caption.copyWith(
                color: context.colors.textTertiary,
              ),
            ),
          ),
        ],
        // The page ends with the two of you lying on a blanket.
        const LoveInterlude(LoveSpot.exploreEnd),
      ];
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _maybeScrollToDeep();
      });
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: AtchaRefresh(
          onRefresh: refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              0,
              AtchaSpace.lg,
              0,
              AtchaSpace.navBarHeight +
                  AtchaSpace.x3l +
                  MediaQuery.paddingOf(context).bottom,
            ),
            children: body,
          ),
        ),
      ),
    );
  }
}

/// The picture beside a link row in Keşfet: a rounded rectangle, the same
/// size as a game row's, never a medallion (a medallion is a topic).
class _LinkArt extends StatelessWidget {
  const _LinkArt(this.art, {required this.hue});

  final AtchaArtwork art;
  final AtchaHue hue;

  @override
  Widget build(BuildContext context) =>
      EditorialTile(hue: hue, paper: true, child: AtchaArt(art, maxHeight: 48));
}

/// Without a partner, games wait; the invitation takes their place.
class _SoloInvite extends StatelessWidget {
  const _SoloInvite();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PaperCard(
      padding: const EdgeInsets.fromLTRB(
        AtchaSpace.xl,
        AtchaSpace.lg,
        AtchaSpace.xl,
        AtchaSpace.xl,
      ),
      child: Builder(
        builder: (context) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(child: LoveScene(LoveSpot.us, height: 180)),
            const SizedBox(height: AtchaSpace.md),
            Eyebrow(l10n.playHubSoloEyebrow),
            const SizedBox(height: AtchaSpace.sm),
            Text(
              l10n.playSoloTitle,
              style: context.type.title2.copyWith(color: context.ink),
            ),
            const SizedBox(height: AtchaSpace.sm),
            Text(
              l10n.playSoloMessage,
              style: context.type.callout.copyWith(color: context.inkSecondary),
            ),
            const SizedBox(height: AtchaSpace.xl),
            AtchaButton.primary(
              label: l10n.playSoloAction,
              icon: AtchaIcons.send,
              onPressed: () => context.push(Routes.connect),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Sıra sende": rounds and guides waiting for you (or with results to
/// open). Nothing at all when nothing waits.
class _GuidesShelf extends ConsumerWidget {
  const _GuidesShelf({required this.side});

  final double side;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final locked = ref.watch(exploreLockedProvider);
    final guides = ref.watch(guideCatalogProvider).value?.guides ?? const [];
    final progress = ref.watch(guideProgressProvider);
    if (guides.isEmpty) return const SizedBox.shrink();
    // Open ones first, so the shelf leads with something you can start.
    final ordered = [
      ...guides.where((g) => !g.locked),
      ...guides.where((g) => g.locked),
    ];
    final wide = context.breakpoint.isWide;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: atchaSectionGap),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: side),
          child: SectionHeader(
            title: l10n.playHubGuidesTitle,
            subtitle: l10n.playHubGuidesSubtitle,
            actionLabel: l10n.commonSeeAll,
            onAction: () => context.push(Routes.guides),
          ),
        ),
        const SizedBox(height: AtchaSpace.lg),
        ShelfOrGrid(
          side: side,
          itemWidth: atchaShelfItemWidth(context, fraction: 0.62, max: 250),
          minTileWidth: 240,
          maxGridItems: 6,
          // The cards' words set the shelf's height (2x text grows it).
          runSpacing: AtchaSpace.lg,
          children: [
            for (final g in ordered)
              GuideCard(
                guide: g,
                progress: progress[g.id],
                compact: true,
                expand: !wide,
                onPressed: () => context.push(
                  g.activeSessionId != null
                      ? Routes.guideSession(g.activeSessionId!)
                      : locked
                      ? Routes.premium(source: 'explore_guide')
                      : Routes.guide(g.id),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// "Buluşma fikirleri": the header always comes with something under it —
/// a skeleton while loading, the error with a retry, an honest empty line,
/// or the ideas. Never a header over nothing.
class _IdeasShelf extends ConsumerWidget {
  const _IdeasShelf({required this.side, required this.catalog});

  final double side;
  final PlayCatalog catalog;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(dateIdeasProvider);
    final ideas = async.value?.ideas;
    const shown = 6;
    void open() => context.push(
      ref.read(exploreLockedProvider)
          ? Routes.premium(source: 'explore_ideas')
          : Routes.dateIdeas,
    );
    final growth = textGrowth(context);
    final height = 116 + 52 * growth;
    Widget inset(Widget child) => Padding(
      padding: EdgeInsets.symmetric(horizontal: side),
      child: child,
    );

    final Widget body;
    if (ideas == null && async.hasError && !async.isLoading) {
      body = inset(
        ErrorState(
          compact: true,
          message: l10n.ideasShelfError,
          onRetry: () => ref.invalidate(dateIdeasProvider),
        ),
      );
    } else if (ideas == null) {
      body = _IdeasShelfSkeleton(side: side, height: height);
    } else if (ideas.isEmpty) {
      body = inset(
        Text(
          l10n.ideasShelfEmpty,
          style: context.type.subhead.copyWith(color: context.inkTertiary),
        ),
      );
    } else {
      final more = ideas.length - shown;
      // Only this featured shelf: two picks swapped for ones that suit the
      // first glance better (the full list keeps its own order).
      const swap = {
        'di_kacis_oyunu': 'di_gece_yuruyusu',
        'di_matine_sohbeti': 'di_evde_bakim_gunu',
      };
      final featured = [
        for (final i in ideas.take(shown))
          switch (swap[i.id]) {
            final to?
                when ideas.take(shown).every((x) => x.id != to) &&
                    ideas.any((x) => x.id == to) =>
              ideas.firstWhere((x) => x.id == to),
            _ => i,
          },
      ];
      body = ShelfOrGrid(
        side: side,
        itemWidth: 132,
        minTileWidth: 140,
        maxGridItems: shown + 1,
        height: height,
        children: [
          for (final i in featured)
            IdeaTeaserCard(
              idea: i,
              onPressed: open,
              locked: ref.watch(exploreLockedProvider),
            ),
          if (more > 0)
            MoreIdeasCard(label: l10n.playHubIdeasMore(more), onPressed: open),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: atchaSectionGap),
        inset(
          SectionHeader(
            title: l10n.ideasTitle,
            subtitle: l10n.playHubIdeasSubtitle,
            actionLabel: l10n.commonSeeAll,
            onAction: open,
          ),
        ),
        const SizedBox(height: AtchaSpace.lg),
        body,
      ],
    );
  }
}

/// Three teaser-sized placeholders in the shelf's own footprint, so the
/// section keeps its shape while the ideas load.
class _IdeasShelfSkeleton extends StatelessWidget {
  const _IdeasShelfSkeleton({required this.side, required this.height});

  final double side;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.commonLoading,
      child: SizedBox(
        height: height,
        child: Skeleton(
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: side),
            itemCount: 3,
            separatorBuilder: (_, _) => const SizedBox(width: AtchaSpace.md),
            itemBuilder: (_, _) => const SkeletonBox(
              width: 132,
              height: double.infinity,
              radius: AtchaRadius.lgAll,
            ),
          ),
        ),
      ),
    );
  }
}

/// Keşfet while its catalog loads: the shape of what is coming, in the shapes
/// it will have (a scene card, round medallions, rounded game rows), so the
/// page does not jump when the content arrives.
class _HubSkeleton extends StatelessWidget {
  const _HubSkeleton();

  @override
  Widget build(BuildContext context) {
    Widget medallion() => const Column(
      children: [
        SkeletonBox(width: 88, height: 88, radius: AtchaRadius.pillAll),
        SizedBox(height: AtchaSpace.sm),
        SkeletonBox(width: 64, height: 12),
        SizedBox(height: AtchaSpace.xs),
        SkeletonBox(width: 44, height: 10),
      ],
    );
    Widget gameRow() => const Padding(
      padding: EdgeInsets.symmetric(vertical: AtchaSpace.md),
      child: Row(
        children: [
          SkeletonBox(width: 80, height: 60, radius: AtchaRadius.mdAll),
          SizedBox(width: AtchaSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox(width: 150, height: 16),
                SizedBox(height: AtchaSpace.sm),
                SkeletonBox(width: 110, height: 12),
              ],
            ),
          ),
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(top: AtchaSpace.xl),
      child: Skeleton(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SkeletonBox(height: 300, radius: AtchaRadius.xlAll),
            const SizedBox(height: atchaSectionGap),
            const SkeletonBox(width: 120, height: 20),
            const SizedBox(height: AtchaSpace.lg),
            for (var r = 0; r < 2; r++) ...[
              Row(
                children: [
                  for (var c = 0; c < 3; c++) ...[
                    if (c > 0) const SizedBox(width: AtchaSpace.md),
                    Expanded(child: medallion()),
                  ],
                ],
              ),
              const SizedBox(height: AtchaSpace.xl),
            ],
            const SizedBox(height: AtchaSpace.md),
            const SkeletonBox(width: 140, height: 20),
            const SizedBox(height: AtchaSpace.sm),
            for (var r = 0; r < 3; r++) gameRow(),
          ],
        ),
      ),
    );
  }
}

/// "Konular": the first two rows of round medallions with the stars of the
/// couple's stage in each; "Tümü" opens every topic.
class _TopicsShelf extends ConsumerWidget {
  const _TopicsShelf({required this.side});
  final double side;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(packCatalogProvider).value?.packs ?? const [];
    if (all.isEmpty) return const SizedBox.shrink();
    final packs = leadTopicsFirst(all);
    final bonds = ref.watch(topicBondsProvider).value ?? const {};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: atchaSectionGap),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: side),
          child: SectionHeader(
            hue: AtchaHue.talk,
            title: context.l10n.themesTitle,
            actionLabel: context.l10n.commonSeeAll,
            onAction: () => context.push(Routes.themes),
          ),
        ),
        const SizedBox(height: AtchaSpace.lg),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: side),
          child: TopicMedalGrid(
            packs: packs,
            glance: 6,
            bondOf: (p) =>
                TopicBond(together: bonds[p.id] ?? 0, total: p.questionCount),
            onSelected: (p) => context.push(
              p.locked
                  ? Routes.premium(source: 'explore_topic')
                  : Routes.theme(p.id),
            ),
          ),
        ),
      ],
    );
  }
}
