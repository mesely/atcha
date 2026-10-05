import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../app/router.dart';
import '../../../core/supabase/failure.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../dates/presentation/ideas/date_ideas_controller.dart';
import '../../guides/domain/guide.dart';
import '../../guides/presentation/guide_providers.dart';
import '../../session/domain/session_snapshot.dart';
import '../../session/presentation/avatar_providers.dart';
import '../../session/presentation/session_controller.dart';
import '../domain/game_session.dart';
import '../domain/play_catalog.dart';
import 'hub/game_start.dart';
import 'hub/hub_cards.dart';
import 'hub/hub_sections.dart';
import 'hub/play_visuals.dart';
import 'hub/theme_providers.dart';
import 'play_format.dart';
import 'play_providers.dart';

/// Oyna, a content destination: what waits for you, one featured game on
/// its own stage, all seven families, themes, guides, date ideas and
/// asking your own question. Secondary shelves stay secondary; locked
/// things read as locked and lead to the paywall only from themselves.
class PlayScreen extends ConsumerWidget {
  const PlayScreen({super.key});

  /// One tap to a mixed round of [game]; a refusal (the free rounds are
  /// used up, a partner is needed) is said and offers its way forward.
  static Future<void> _quickStart(
    BuildContext context,
    WidgetRef ref,
    GameFamily game,
  ) async {
    try {
      final id = await startRound(
        ref,
        gameId: game.id,
        packId: null,
        clientId: const Uuid().v4(),
      );
      if (context.mounted) await context.push(Routes.session(id));
    } on Object catch (e) {
      if (!context.mounted) return;
      final failure = mapError(e);
      final action = refusalAction(context, failure);
      if (action != null) {
        action.$2();
      } else {
        Toast.show(
          context,
          failure.message(context.l10n),
          kind: ToastKind.error,
        );
      }
    }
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
          _YourTurn(catalog: data, side: side),
          if (data.featured case final featured?) ...[
            const SizedBox(height: AtchaSpace.xl),
            padded(
              FeaturedGameHero(
                game: featured,
                onPressed: () => context.push(Routes.game(featured.id)),
                onQuickStart: featured.playable
                    ? () => _quickStart(context, ref, featured)
                    : null,
              ),
            ),
          ],
          const SizedBox(height: atchaSectionGap),
          padded(
            SectionHeader(
              title: l10n.playHubGamesTitle,
              subtitle: l10n.playHubGamesSubtitle,
            ),
          ),
          const SizedBox(height: AtchaSpace.lg),
          padded(
            AtchaGrid(
              // Large text: one family per row, so titles break between
              // words, never inside one.
              minTileWidth: MediaQuery.textScalerOf(context).scale(13) > 19.5
                  ? 300
                  : 150,
              maxColumns: 4,
              children: [
                for (final g in data.others)
                  FamilyTile(
                    game: g,
                    onPressed: () => context.push(Routes.game(g.id)),
                  ),
              ],
            ),
          ),
        ],
        _ThemesShelf(side: side),
        _GuidesShelf(side: side),
        _IdeasShelf(side: side, catalog: data),
        if (connected) ...[
          const SizedBox(height: atchaSectionGap),
          padded(
            AskEntry(
              locked: !data.isPremium,
              onPressed: () => context.push(Routes.ask),
            ),
          ),
        ],
        if (connected && !data.isPremium) ...[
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
            children: [
              padded(_Header(session: session)),
              ...body,
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header({required this.session});

  final SessionSnapshot? session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final partner = session?.partner?.firstName;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  l10n.playTitle,
                  style: context.type.title1.copyWith(
                    color: context.colors.textPrimary,
                  ),
                  textScaler: AtchaType.displayScaler(context),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AtchaSpace.md),
        Transform.translate(
          offset: const Offset(AtchaSpace.xs, 0),
          child: PairedAvatars(
            yourName: session?.me.firstName ?? '',
            partnerName: partner == null || partner.isEmpty ? null : partner,
            yourImage: ref.watch(myAvatarImageProvider),
            partnerImage: ref.watch(partnerAvatarImageProvider),
            onPressed: () => context.push(Routes.settings),
          ),
        ),
      ],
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
class _YourTurn extends ConsumerWidget {
  const _YourTurn({required this.catalog, required this.side});

  final PlayCatalog catalog;
  final double side;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final rounds = ref.watch(playSessionsProvider).value ?? const [];
    final guides = ref.watch(guideSessionsProvider).value ?? const [];
    final entries = [
      for (final r in rounds) ?_roundEntry(context, r),
      for (final g in guides) ?_guideEntry(context, g),
    ]..sort((a, b) => a.yourTurn == b.yourTurn ? 0 : (a.yourTurn ? -1 : 1));
    if (entries.isEmpty) return const SizedBox.shrink();

    final cards = [
      for (final e in entries.take(6))
        TurnCard(entry: e, onPressed: () => context.push(e.route)),
    ];
    final growth = textGrowth(context, max: 1.6);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AtchaSpace.xl),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: side),
          child: SectionHeader(
            title: l10n.playHubYourTurnTitle,
            icon: AtchaIcons.sparkle,
          ),
        ),
        const SizedBox(height: AtchaSpace.md),
        if (cards.length == 1 || context.breakpoint.isWide)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: side),
            child: AtchaGrid(minTileWidth: 300, maxColumns: 3, children: cards),
          )
        else
          AtchaShelf.children(
            itemWidth: atchaShelfItemWidth(context, fraction: 0.8, max: 340),
            height: 96 * growth,
            padding: EdgeInsets.symmetric(horizontal: side),
            children: cards,
          ),
      ],
    );
  }

  TurnEntry? _roundEntry(BuildContext context, SessionSummary s) {
    if (s.completed || s.total == 0) return null;
    final l10n = context.l10n;
    final ready = s.myAnswered >= s.total && s.partnerAnswered >= s.total;
    if (!s.yourTurn && !ready) return null;
    final game = catalog.game(s.gameTypeId);
    return TurnEntry(
      id: s.id,
      kind: l10n.playHubKindRound,
      title: game == null ? l10n.timelineGame : localized(context, game.title),
      object: AtchaObject.forGameType(s.gameTypeId),
      ink: familyWorld(context, s.gameTypeId).ink,
      status: ready
          ? l10n.playResultsReady
          : l10n.playYourTurn(s.myAnswered, s.total),
      progress: s.total == 0 ? 0 : s.myAnswered / s.total,
      route: Routes.session(s.id),
      yourTurn: !ready,
    );
  }

  TurnEntry? _guideEntry(BuildContext context, GuideSessionSummary g) {
    if (g.completed || g.total == 0) return null;
    final l10n = context.l10n;
    final ready = g.myAnswered >= g.total && g.partnerAnswered >= g.total;
    if (!g.yourTurn && !ready) return null;
    return TurnEntry(
      id: g.id,
      kind: l10n.playHubKindGuide,
      title: localized(context, g.title),
      object: guideObject(g.art, g.category),
      ink: context.colors.rose,
      status: ready
          ? l10n.playResultsReady
          : l10n.playYourTurn(g.myAnswered, g.total),
      progress: g.myAnswered / g.total,
      route: Routes.guideSession(g.id),
      yourTurn: !ready,
    );
  }
}

class _ThemesShelf extends ConsumerWidget {
  const _ThemesShelf({required this.side});

  final double side;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final packs = ref.watch(packCatalogProvider).value?.packs ?? const [];
    if (packs.isEmpty) return const SizedBox.shrink();
    final growth = textGrowth(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: atchaSectionGap),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: side),
          child: SectionHeader(
            title: l10n.playHubThemesTitle,
            subtitle: l10n.playHubThemesSubtitle,
            actionLabel: l10n.commonSeeAll,
            onAction: () => context.push(Routes.themes),
          ),
        ),
        const SizedBox(height: AtchaSpace.lg),
        ShelfOrGrid(
          side: side,
          itemWidth: 148,
          minTileWidth: 150,
          height: 132 + 54 * growth,
          children: [
            for (final p in packs)
              ThemeCard(
                pack: p,
                onPressed: () => context.push(Routes.theme(p.id)),
              ),
          ],
        ),
      ],
    );
  }
}

class _GuidesShelf extends ConsumerWidget {
  const _GuidesShelf({required this.side});

  final double side;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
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
                onPressed: () => context.push(Routes.guide(g.id)),
              ),
          ],
        ),
      ],
    );
  }
}

class _IdeasShelf extends ConsumerWidget {
  const _IdeasShelf({required this.side, required this.catalog});

  final double side;
  final PlayCatalog catalog;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final ideas = ref.watch(dateIdeasProvider).value?.ideas ?? const [];
    const shown = 6;
    void open() => context.push(Routes.dateIdeas);
    final growth = textGrowth(context);
    final more = ideas.length - shown;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: atchaSectionGap),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: side),
          child: SectionHeader(
            title: l10n.ideasTitle,
            subtitle: l10n.playHubIdeasSubtitle,
            actionLabel: l10n.commonSeeAll,
            onAction: open,
          ),
        ),
        const SizedBox(height: AtchaSpace.lg),
        if (ideas.isNotEmpty)
          ShelfOrGrid(
            side: side,
            itemWidth: 132,
            minTileWidth: 140,
            maxGridItems: shown + 1,
            height: 116 + 52 * growth,
            children: [
              for (final i in ideas.take(shown))
                IdeaTeaserCard(idea: i, onPressed: open),
              if (more > 0)
                MoreIdeasCard(
                  label: l10n.playHubIdeasMore(more),
                  onPressed: open,
                ),
            ],
          ),
      ],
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
