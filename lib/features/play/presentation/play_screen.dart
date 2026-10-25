import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/supabase/failure.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../dates/presentation/ideas/date_ideas_controller.dart';
import '../../duel/duel_data.dart';
import '../../guides/presentation/guide_providers.dart';
import '../../premium/data/entitlement_repository.dart';
import '../../session/presentation/session_controller.dart';
import '../../weekly_game/weekly_game_screen.dart';
import '../domain/play_catalog.dart';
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
  static const _glance = 4;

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
    final shown = _allFamilies ? games : games.take(_glance).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: side),
          child: SectionHeader(
            title: l10n.exploreQuickTitle,
            subtitle: l10n.exploreQuickSubtitle,
          ),
        ),
        const SizedBox(height: AtchaSpace.lg),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: side),
          child: AtchaGrid(
            // Large text: one family per row, so titles break between words.
            minTileWidth: MediaQuery.textScalerOf(context).scale(13) > 19.5
                ? 300
                : 150,
            maxColumns: 4,
            fillLastRow: true,
            children: [
              for (final g in shown)
                FamilyTile(
                  game: g,
                  locked: locked,
                  onPressed: () => context.push(
                    locked
                        ? Routes.premium(source: 'explore_family')
                        : Routes.game(g.id),
                  ),
                ),
            ],
          ),
        ),
        if (games.length > _glance) ...[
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
    final now = DateTime.now();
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
          const SizedBox(height: atchaSectionGap),
          _quick(
            context,
            games: [...data.quizzes, ...data.rounds],
            side: side,
            locked: locked,
          ),
        ],
        _TopicsShelf(side: side),
        if (connected) ...[
          const SizedBox(height: atchaSectionGap + AtchaSpace.lg),
          // Layer 3: a band of its own, for an evening or a weekend.
          padded(
            KeyedSubtree(
              key: _deepKey,
              child: _DeepBandHeader(
                title: l10n.exploreDeepTitle,
                subtitle: l10n.exploreDeepSubtitle,
              ),
            ),
          ),
          const SizedBox(height: AtchaSpace.xl),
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
                  leading: const _LinkArt(AtchaArtwork.capsuleSealed),
                  onPressed: () => context.push(Routes.capsule),
                ),
                if (yearSeason)
                  LinkEntry(
                    key: const ValueKey('explore-year'),
                    title: l10n.deepYearTitle,
                    detail: l10n.deepYearBody,
                    leading: const _LinkArt(AtchaArtwork.yearInReview),
                    onPressed: () => context.push(Routes.year),
                  ),
                LinkEntry(
                  key: const ValueKey('explore-ask'),
                  title: l10n.exploreAskTitle,
                  detail: l10n.exploreAskBody,
                  leading: const _LinkArt(AtchaArtwork.dailyQuestion),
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

/// The heading of Keşfet's Layer 3 band: larger than a shelf's, with its
/// own object, so "we have an hour" reads differently from "something
/// quick".
/// The picture beside a link row in Keşfet: always from the one art family.
class _LinkArt extends StatelessWidget {
  const _LinkArt(this.art);

  final AtchaArtwork art;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(width: 52, height: 44, child: AtchaArt(art, maxHeight: 44)),
  );
}

class _DeepBandHeader extends StatelessWidget {
  const _DeepBandHeader({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(AtchaSpace.lg),
      decoration: BoxDecoration(
        borderRadius: AtchaRadius.lgAll,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colors.rose.withValues(alpha: colors.isLight ? 0.26 : 0.17),
            context.veil(0.05),
          ],
        ),
        border: Border.all(color: colors.rose.withValues(alpha: 0.45)),
      ),
      child: Row(
        children: [
          const ExcludeSemantics(
            child: SizedBox(
              width: 76,
              height: 88,
              child: AtchaArt(AtchaArtwork.timeTogether, maxHeight: 88),
            ),
          ),
          const SizedBox(width: AtchaSpace.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: context.type.momentSmall.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: AtchaSpace.xs),
                Text(
                  subtitle,
                  style: context.type.subhead.copyWith(
                    color: colors.textSecondary,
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
            const AtchaArtWindow(
              AtchaArtwork.invite,
              fallback: Center(
                child: AtchaScene(AtchaIllustration.connect, height: 150),
              ),
            ),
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

class _HubSkeleton extends StatelessWidget {
  const _HubSkeleton();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AtchaSpace.xl),
      child: Skeleton(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SkeletonBox(height: 380, radius: AtchaRadius.xlAll),
            const SizedBox(height: atchaSectionGap),
            const SkeletonBox(width: 120, height: 20),
            const SizedBox(height: AtchaSpace.lg),
            for (var r = 0; r < 2; r++) ...[
              const Row(
                children: [
                  Expanded(
                    child: SkeletonBox(height: 200, radius: AtchaRadius.lgAll),
                  ),
                  SizedBox(width: AtchaSpace.md),
                  Expanded(
                    child: SkeletonBox(height: 200, radius: AtchaRadius.lgAll),
                  ),
                ],
              ),
              const SizedBox(height: AtchaSpace.md),
            ],
          ],
        ),
      ),
    );
  }
}

class _TopicsShelf extends ConsumerWidget {
  const _TopicsShelf({required this.side});
  final double side;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(packCatalogProvider).value?.packs ?? const [];
    if (all.isEmpty) return const SizedBox.shrink();
    // The first six, hand-set (and already diagonal dark/light in BORDO):
    // Günlük, Derin, Eğlenceli / Flörtöz, Romantik, İletişim.
    const lead = [
      'gunluk',
      'derin',
      'eglenceli',
      'flortoz',
      'romantik',
      'iletisim',
    ];
    final packs = [
      for (final id in lead) ...all.where((p) => p.id == id),
      ...all.where((p) => !lead.contains(p.id)),
    ];
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: side),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: atchaSectionGap),
          SectionHeader(
            title: context.l10n.themesTitle,
            actionLabel: context.l10n.commonSeeAll,
            onAction: () => context.push(Routes.themes),
          ),
          const SizedBox(height: AtchaSpace.md),
          AtchaGrid(
            minTileWidth: 96,
            maxColumns: 3,
            children: [
              for (final p in packs.take(6))
                ThemeCard(
                  pack: p,
                  onPressed: () => context.push(
                    p.locked
                        ? Routes.premium(source: 'explore_topic')
                        : Routes.theme(p.id),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
