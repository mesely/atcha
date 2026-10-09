import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/supabase/failure.dart';
import '../../../core/time/relative_activity_time.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../dates/presentation/ideas/date_ideas_controller.dart';
import '../../guides/presentation/guide_providers.dart';
import '../../notifications/presentation/widgets/activity_nudge.dart';
import '../../premium/data/entitlement_repository.dart';
import '../../session/presentation/session_controller.dart';
import '../domain/play_catalog.dart';
import '../domain/together.dart';
import 'hub/hub_cards.dart';
import 'hub/hub_sections.dart';
import 'hub/play_visuals.dart';
import 'hub/theme_providers.dart';
import 'play_format.dart';
import 'play_providers.dart';

/// Keşfet: optional depth, for when you want more than Today's three. What
/// waits for you, then plain consumer categories: quizzes, games, topics,
/// guides, date ideas and asking your own question. Nothing here is
/// featured over the rest; locked things read as locked and lead to the
/// paywall only from themselves.
class PlayScreen extends ConsumerWidget {
  const PlayScreen({super.key});

  /// One category as a section: its families as tiles, each opening the
  /// family (a mixed round in one tap, or a topic).
  static List<Widget> _families(
    BuildContext context, {
    required String title,
    required String subtitle,
    required List<GameFamily> games,
    required Widget Function(Widget) padded,
    bool locked = false,
  }) {
    if (games.isEmpty) return const [];
    return [
      const SizedBox(height: atchaSectionGap),
      padded(SectionHeader(title: title, subtitle: subtitle)),
      const SizedBox(height: AtchaSpace.lg),
      padded(
        AtchaGrid(
          // Large text: one family per row, so titles break between words,
          // never inside one.
          minTileWidth: MediaQuery.textScalerOf(context).scale(13) > 19.5
              ? 300
              : 150,
          maxColumns: 4,
          fillLastRow: true,
          children: [
            for (final g in games)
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
    ];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
        ..invalidate(dateIdeasProvider);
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

    final List<Widget> body;
    if (data == null) {
      body = [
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
        if (!connected) ...[
          const SizedBox(height: AtchaSpace.xl),
          padded(const _SoloInvite()),
        ] else ...[
          padded(const _TogetherSection()),
          if (locked)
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
          ..._families(
            context,
            title: l10n.exploreQuizzesTitle,
            subtitle: l10n.exploreQuizzesSubtitle,
            games: data.quizzes,
            locked: locked,
            padded: padded,
          ),
          ..._families(
            context,
            title: l10n.exploreGamesTitle,
            subtitle: l10n.exploreGamesSubtitle,
            games: data.rounds,
            locked: locked,
            padded: padded,
          ),
        ],
        _TopicsShelf(side: side),
        _GuidesShelf(side: side),
        _IdeasShelf(side: side, catalog: data),
        if (connected) ...[
          const SizedBox(height: atchaSectionGap),
          padded(
            AskEntry(
              locked: locked || !data.isPremium,
              onPressed: () => context.push(
                locked ? Routes.premium(source: 'explore_ask') : Routes.ask,
              ),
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
            children: [padded(const _Header()), ...body],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.exploreTitle,
            style: context.type.title1.copyWith(
              color: context.colors.textPrimary,
            ),
            textScaler: AtchaType.displayScaler(context),
          ),
        ),
        const SizedBox(height: AtchaSpace.xs),
        Text(
          l10n.exploreSubtitle,
          style: context.type.subhead.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
      ],
    );
  }
}

/// "Birlikte devam edin": optional rounds and guides that are open for the
/// two of you — above all one your partner started. Not a daily to-do list:
/// it appears only while something is open and disappears when it ends.
class _TogetherSection extends ConsumerWidget {
  const _TogetherSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final open = ref.watch(togetherProvider);
    if (open.isEmpty) return const SizedBox.shrink();
    final l10n = context.l10n;
    final partner = ref.watch(
      sessionProvider.select((s) => s.value?.partner?.firstName),
    );
    final name = partner == null || partner.isEmpty
        ? l10n.partnerFallbackName
        : partner;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AtchaSpace.xl),
        SectionHeader(title: l10n.togetherTitle),
        const SizedBox(height: AtchaSpace.md),
        for (final (i, a) in open.take(3).indexed) ...[
          if (i > 0) const SizedBox(height: AtchaSpace.sm),
          TogetherRow(
            activity: a,
            partnerName: name,
            onPressed: () => context.push(
              a.kind == TogetherKind.guide
                  ? Routes.guideSession(a.id)
                  : Routes.session(a.id),
            ),
          ),
        ],
      ],
    );
  }
}

/// One open activity: its type in a quiet glyph, the title, whose move.
class TogetherRow extends StatelessWidget {
  const TogetherRow({
    super.key,
    required this.activity,
    required this.partnerName,
    required this.onPressed,
  });

  final TogetherActivity activity;
  final String partnerName;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final kind = switch (activity.kind) {
      TogetherKind.quiz => l10n.togetherKindQuiz,
      TogetherKind.game => l10n.togetherKindGame,
      TogetherKind.guide => l10n.togetherKindGuide,
    };
    final status = switch (activity.state) {
      TogetherState.partnerStarted => l10n.togetherPartnerStarted(partnerName),
      TogetherState.yourPartLeft => l10n.togetherYouStarted,
      TogetherState.partnerNext => l10n.togetherPartnerNext(partnerName),
      TogetherState.resultsReady => l10n.togetherResultsReady,
    };
    final title = localized(context, activity.title);
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: l10n.togetherSemantics(kind, title, status),
      borderRadius: AtchaRadius.lgAll,
      builder: (context, state) => Container(
        padding: const EdgeInsets.fromLTRB(
          AtchaSpace.md,
          AtchaSpace.md,
          AtchaSpace.sm,
          AtchaSpace.md,
        ),
        decoration: BoxDecoration(
          color: colors.surfaceElevated.withValues(alpha: 0.55),
          borderRadius: AtchaRadius.lgAll,
          border: Border.all(
            color: activity.needsYou
                ? colors.rose.withValues(alpha: 0.45)
                : colors.borderSubtle,
          ),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 64,
              height: 56,
              child: activity.kind == TogetherKind.guide
                  ? ArtObject(
                      AtchaObject.forArtKey(activity.art),
                      size: 56,
                      glow: false,
                    )
                  : AtchaArt(
                      AtchaArtwork.forGameType(activity.gameTypeId) ??
                          AtchaArtwork.miniQuiz,
                      maxHeight: 56,
                    ),
            ),
            const SizedBox(width: AtchaSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    kind,
                    style: type.caption.copyWith(color: colors.textTertiary),
                  ),
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: type.headline.copyWith(color: colors.textPrimary),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    status,
                    style: type.footnote.copyWith(
                      color: activity.needsYou
                          ? colors.rose
                          : colors.textSecondary,
                    ),
                  ),
                  if (activity.partnerActionAt != null)
                    RelativeActivityLabel(at: activity.partnerActionAt!),
                  if (activity.canNudge) ActivityNudge(activityId: activity.id),
                ],
              ),
            ),
            Icon(
              AtchaIcons.chevron,
              size: AtchaIcons.scaled(context, 18),
              color: colors.textTertiary,
            ),
          ],
        ),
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
          itemWidth: atchaShelfItemWidth(context, fraction: 0.78, max: 320),
          minTileWidth: 300,
          maxGridItems: 6,
          // The cards' words set the shelf's height (2x text grows it).
          runSpacing: AtchaSpace.lg,
          children: [
            for (final g in ordered)
              GuideCard(
                guide: g,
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
      body = ShelfOrGrid(
        side: side,
        itemWidth: 132,
        minTileWidth: 140,
        maxGridItems: shown + 1,
        height: height,
        children: [
          for (final i in ideas.take(shown))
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
    final packs = ref.watch(packCatalogProvider).value?.packs ?? const [];
    if (packs.isEmpty) return const SizedBox.shrink();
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
            minTileWidth: 150,
            maxColumns: 4,
            children: [
              for (final p in packs.take(4))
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
