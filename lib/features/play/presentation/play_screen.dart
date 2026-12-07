import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollCacheExtent;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/top_actions.dart';
import '../../../core/supabase/failure.dart';
import '../../../core/time/clock.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../dates/presentation/ideas/date_ideas_controller.dart';
import '../../duel/duel_data.dart';
import '../../guides/presentation/guide_providers.dart';
import '../../monthly_review/presentation/review_entry.dart';
import '../../premium/data/entitlement_repository.dart';
import '../../quiz/quiz_data.dart';
import '../../quiz/quiz_entry.dart';
import '../../session/presentation/session_controller.dart';
import '../../weekly_game/weekly_game_data.dart';
import '../../weekly_game/weekly_game_screen.dart';
import '../domain/play_catalog.dart';
import '../domain/topic_bond.dart';
import 'hub/bond_blocks.dart';
import 'hub/explore_blocks.dart';
import 'hub/explore_header.dart';
import 'hub/explore_search.dart';
import 'hub/play_visuals.dart';
import 'hub/theme_providers.dart';
import 'hub/today_topic_continue.dart';
import 'hub/together_suggestion.dart';
import 'hub/topic_tiles.dart';
import 'play_providers.dart';
import 'solo_round_screen.dart';

/// Keşfet (the board's `kesfet-top`, `kesfet-konular`, `kesfet-dates`):
/// the next step first (a topic, its stars, one full-width button to play
/// it: the page's one primary action), then the topics, a few games (your own
/// question last among them), and a band of its own for when you have real
/// time together (one block: the suggested journey or idea and the way to the
/// rest; then the week's game). Few choices at a time (Hick-Hyman): three
/// games before "Tüm oyunlar", one suggestion in the band. Every row and card
/// is one whole target of 48 pt or more (Fitts). The time capsule lives on
/// Biz, not here. No counts, minutes or kinds of round
/// anywhere on the page. Nothing here competes with Today; locked things read
/// as locked and lead to the paywall only from themselves.
class PlayScreen extends ConsumerStatefulWidget {
  const PlayScreen({super.key, this.section});

  /// `deep` opens at "Birlikte" (from Today's Layer 3 entry).
  final String? section;

  @override
  ConsumerState<PlayScreen> createState() => _PlayScreenState();
}

class _PlayScreenState extends ConsumerState<PlayScreen> {
  final _deepKey = GlobalKey();
  bool _allFamilies = false;
  String? _scrolledFor;

  /// The quick families shown before "Tüm oyunlar".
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

  /// "Oyunlar": a few games as rows, each row one whole target; the rest
  /// open in place under "Tüm oyunlar" (and stay open: no "Daha az göster").
  Widget _quick(
    BuildContext context, {
    required List<GameFamily> games,
    required double side,
    required bool locked,
    required bool plus,
  }) {
    final l10n = context.l10n;
    final shown = _allFamilies ? games : games.take(_glance).toList();
    final more = !_allFamilies && games.length > _glance;
    // Your own question is a row like the games, the last of them; a plain
    // Atcha+ badge on it until you have Plus (it never competes with "Oyna").
    final askLocked = locked || !plus;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: side),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExploreSectionHeader(l10n.exploreQuickTitle),
          for (var i = 0; i < shown.length; i++)
            FamilyRow(
              game: shown[i],
              locked: locked,
              onPressed: () => context.push(
                locked
                    ? Routes.premium(source: 'explore_family')
                    : Routes.game(shown[i].id),
              ),
            ),
          Semantics(
            button: true,
            container: true,
            label: [
              l10n.exploreAskTitle,
              if (askLocked) l10n.atchaPlus,
            ].join('. '),
            onTap: () => context.push(
              askLocked ? Routes.premium(source: 'explore_ask') : Routes.ask,
            ),
            child: ExcludeSemantics(
              child: AtRow(
                key: const ValueKey('explore-ask'),
                title: l10n.exploreAskTitle,
                hue: AtHue.rose,
                // Your own words: a speech bubble (the bell is for
                // notifications).
                icon: AtIcons.talk,
                // Inset like the chevrons of the rows above it, so the
                // right edges line up.
                trailing: askLocked ? const PlusTrailing() : null,
                divider: false,
                onPressed: () => context.push(
                  askLocked
                      ? Routes.premium(source: 'explore_ask')
                      : Routes.ask,
                ),
              ),
            ),
          ),
          if (more)
            Center(
              child: AtLink(
                l10n.exploreQuickMore,
                key: const ValueKey('explore-all-families'),
                onPressed: () => setState(() => _allFamilies = true),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider).value;
    final catalog = ref.watch(playCatalogProvider);
    final l10n = context.l10n;
    final at = context.at;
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
        ..invalidate(duelProvider)
        ..invalidate(quizSummaryProvider);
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
      final games = [...data.quizzes, ...data.rounds];
      body = [
        if (!connected) ...[
          const SizedBox(height: AtchaSpace.xl),
          padded(const _SoloInvite()),
          const SizedBox(height: atchaSectionGap),
          padded(
            SoloGamesShelf(
              games: [
                for (final g in games)
                  if (soloFamilies.contains(g.id)) (g.id, g.title),
              ],
            ),
          ),
          _TopicsShelf(side: side),
        ] else ...[
          if (locked) ...[
            const SizedBox(height: AtchaSpace.lg),
            padded(
              AtPaper(
                padding: const EdgeInsets.fromLTRB(22, 20, 22, 18),
                tapes: const [AtTapeSpec(AtHue.cini, right: 28, tilt: 4)],
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.exploreLockedTitle,
                      style: AtType.lead.copyWith(
                        color: at.ink,
                        fontSize: 22,
                        height: 27 / 22,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.exploreLockedBody,
                      style: AtType.small.copyWith(color: at.ink2),
                    ),
                  ],
                ),
              ),
            ),
          ],
          // The month's review (it draws nothing outside its last five days
          // and carries its own margins), then the next step: a topic, its
          // stars, one tap to play. Haftanın Quizi heads the page until this
          // week's is played. (Atchapoly moved to Biz.)
          padded(const QuizEntry.top()),
          padded(const MonthlyReviewEntryCard()),
          const SizedBox(height: 12),
          padded(const TodayTopicContinue()),
          const SizedBox(height: 9),
          padded(BondHero(locked: locked)),
          _TopicsShelf(side: side),
          _quick(
            context,
            games: games,
            side: side,
            locked: locked,
            plus: data.isPremium,
          ),
        ],
        _Together(
          connected: connected,
          side: side,
          deepKey: _deepKey,
          catalog: data,
          locked: locked,
          yearSeason: yearSeason,
        ),
        // The page ends with the two of you lying on a blanket.
        const LoveInterlude(
          LoveSpot.exploreEnd,
          tallHeight: 120,
          wideHeight: 88,
        ),
      ];
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _maybeScrollToDeep();
      });
    }

    final inset = MediaQuery.paddingOf(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AtchaRefresh(
        onRefresh: refresh,
        edgeOffset: inset.top + AtTabHeader.bar,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          // The page is short and everything on it is built up front, so
          // nothing arrives late as you scroll (the shelves used to start
          // loading only when they came near the screen).
          scrollCacheExtent: const ScrollCacheExtent.pixels(6000),
          slivers: [
            AtTabHeader(
              title: l10n.navExplore,
              side: side,
              // The big title stands clear of the round buttons above it.
              titleGap: 16,
              leading: const BellTopButton(scope: 'explore'),
              trailing: AtIconButton(
                AtIcons.search,
                key: const ValueKey('explore-search'),
                semanticLabel: l10n.exploreSearchLabel,
                onPressed: () => unawaited(showExploreSearch(context)),
              ),
            ),
            // The closing couple carries its own air below it.
            SliverPadding(
              padding: EdgeInsets.only(bottom: inset.bottom + 4),
              sliver: SliverList(delegate: SliverChildListDelegate(body)),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Birlikte": the band for an evening or a weekend (the board's
/// `kesfet-dates`): one block (the suggested journey or idea, and under it the
/// way to every journey and date idea), then the week's game; in the last
/// weeks of the year, your year.
class _Together extends ConsumerWidget {
  const _Together({
    required this.connected,
    required this.side,
    required this.deepKey,
    required this.catalog,
    required this.locked,
    required this.yearSeason,
  });

  final bool connected;
  final double side;
  final GlobalKey deepKey;
  final PlayCatalog catalog;
  final bool locked;
  final bool yearSeason;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final at = context.at;
    Widget inset(Widget child) => Padding(
      padding: EdgeInsets.symmetric(horizontal: side),
      child: child,
    );
    // Whether the week's game draws a card (it draws nothing in a week
    // without one), so no empty gap is left where it would be.
    final game = ref.watch(weeklyGameProvider).value;
    final duel = ref.watch(duelProvider).value;
    final weekly =
        (game != null && game.kind != WeeklyKind.duel) || duel != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 10),
        // The same heading as "Konular" and "Oyunlar".
        inset(
          KeyedSubtree(
            key: deepKey,
            child: ExploreSectionHeader(l10n.exploreTogetherTitle),
          ),
        ),
        const SizedBox(height: 6),
        inset(const TogetherSuggestion()),
        if (connected) ...[
          if (weekly) const SizedBox(height: 28),
          inset(const WeeklyGameEntry()),
          // Its own 14 above when it shows (hidden before this week's play).
          inset(const QuizEntry.after()),
          if (yearSeason) ...[
            const SizedBox(height: 20),
            inset(
              _FeltLink(
                key: const ValueKey('explore-year'),
                title: l10n.deepYearTitle,
                object: 'star',
                hue: AtHue.nar,
                onPressed: () => context.push(Routes.year),
              ),
            ),
          ],
        ],
        // The page's last band: the free plan's one line (only here, never
        // again on a game's page), then the couple, a section's gap below
        // the cards like every other band.
        if (connected && !catalog.isPremium && !locked) ...[
          const SizedBox(height: atchaSectionGap),
          inset(
            Text(
              l10n.playFreeNote(catalog.freeGamesPerDay),
              textAlign: TextAlign.center,
              style: AtType.cap.copyWith(color: at.ivory3),
            ),
          ),
        ] else
          const SizedBox(height: atchaSectionGap - AtchaSpace.xl),
      ],
    );
  }
}

/// A felt row that leads somewhere (the year's page in its season): a
/// paper-cut object on a tile, a name, a chevron.
class _FeltLink extends StatelessWidget {
  const _FeltLink({
    super.key,
    required this.title,
    required this.object,
    required this.hue,
    required this.onPressed,
  });

  final String title;
  final String object;
  final AtHue hue;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return Semantics(
      button: true,
      container: true,
      label: title,
      onTap: onPressed,
      child: ExcludeSemantics(
        child: AtFelt(
          flat: true,
          radius: 18,
          padding: const EdgeInsets.all(14),
          onPressed: onPressed,
          child: Row(
            children: [
              AtTile(hue: hue, object: object, size: 50),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  title,
                  style: AtType.rowTitle.copyWith(
                    color: at.ivory,
                    height: 1.25,
                  ),
                ),
              ),
              AtIcon(AtIcons.chevR, size: 20, color: at.ivory3),
            ],
          ),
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
    final at = context.at;
    return Padding(
      padding: const EdgeInsets.only(top: 76),
      child: AtPaper(
        padding: const EdgeInsets.fromLTRB(22, 28, 22, 20),
        tapes: const [AtTapeSpec(AtHue.cini, left: 24, tilt: -4)],
        under: const [AtPeek(top: -66)],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AtEyebrow(l10n.playHubSoloEyebrow, onPaper: true),
            const SizedBox(height: 10),
            Text(l10n.playSoloTitle, style: AtType.h3.copyWith(color: at.ink)),
            const SizedBox(height: 8),
            Text(
              l10n.playSoloMessage,
              style: AtType.small.copyWith(color: at.ink2),
            ),
            const SizedBox(height: 20),
            AtButton(
              label: l10n.playSoloAction,
              onPressed: () => context.push(Routes.connect),
            ),
          ],
        ),
      ),
    );
  }
}

/// Keşfet while its catalog loads: the shape of what is coming, in the shapes
/// it will have (a paper card, topic tiles, game rows), so the page does not
/// jump when the content arrives.
class _HubSkeleton extends StatelessWidget {
  const _HubSkeleton();

  @override
  Widget build(BuildContext context) {
    Widget tile() => const Padding(
      padding: EdgeInsets.only(right: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeletonBox(
            width: 96,
            height: 112,
            radius: BorderRadius.all(Radius.circular(22)),
          ),
          SizedBox(height: 10),
          SkeletonBox(width: 64, height: 14),
        ],
      ),
    );
    Widget gameRow() => const Padding(
      padding: EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          SkeletonBox(
            width: 46,
            height: 46,
            radius: BorderRadius.all(Radius.circular(15)),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox(width: 150, height: 16),
                SizedBox(height: 8),
                SkeletonBox(width: 110, height: 12),
              ],
            ),
          ),
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Skeleton(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SkeletonBox(width: 220, height: 16),
            const SizedBox(height: 14),
            const SkeletonBox(
              height: 252,
              radius: BorderRadius.all(Radius.circular(22)),
            ),
            const SizedBox(height: 26),
            const SkeletonBox(width: 120, height: 22),
            const SizedBox(height: 14),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              child: Row(children: [tile(), tile(), tile()]),
            ),
            const SizedBox(height: 26),
            const SkeletonBox(width: 140, height: 22),
            const SizedBox(height: 6),
            for (var r = 0; r < 3; r++) gameRow(),
          ],
        ),
      ),
    );
  }
}

/// "Konular": a row of topic tiles with the stars of the couple's stage in
/// each; "Tümü" opens every topic.
class _TopicsShelf extends ConsumerWidget {
  const _TopicsShelf({required this.side});
  final double side;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(packCatalogProvider).value?.packs ?? const [];
    if (all.isEmpty) return const SizedBox.shrink();
    final bonds = ref.watch(topicBondsProvider).value ?? const {};
    // The topics you have gone deepest in first, the same order as "Tümü".
    final packs = sortedByStars(leadTopicsFirst(all), bonds);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: side),
          child: ExploreSectionHeader(
            context.l10n.themesTitle,
            meta: context.l10n.commonSeeAll,
            onMeta: () => context.push(Routes.themes),
          ),
        ),
        TopicShelf(
          side: side,
          packs: packs,
          bondOf: (p) =>
              TopicBond(together: bonds[p.id] ?? 0, total: p.questionCount),
          onSelected: (p) => context.push(
            p.locked
                ? Routes.premium(source: 'explore_topic')
                : Routes.theme(p.id),
          ),
        ),
      ],
    );
  }
}
