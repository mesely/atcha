import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../app/router.dart';
import '../../../core/analytics/analytics.dart';
import '../../../core/supabase/failure.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../guides/domain/guide.dart';
import '../../guides/presentation/guide_providers.dart';
import '../../session/presentation/session_controller.dart';
import '../domain/explore_time.dart';
import '../domain/pack_catalog.dart';
import 'hub/atolye_looks.dart';
import 'hub/bond_blocks.dart';
import 'hub/game_start.dart';
import 'hub/paper_bits.dart';
import 'hub/play_visuals.dart' show guideCategoryLabel;
import 'hub/theme_providers.dart';
import 'hub/topic_decks.dart';
import 'play_format.dart';

/// One topic (the board's `konu`): the pair in its place under an arch, the
/// topic's name with its italic "&", what it is about, where you are in it
/// (five stars, Merak to Derinlik), and then its decks (quizzes, games,
/// journeys): one tap on a deck starts a random card of it through the same
/// flow as a game's page, and "Kendim seçeyim" opens the whole deck. Quizzes
/// and games are one deck, not two.
class ThemeScreen extends ConsumerStatefulWidget {
  const ThemeScreen({super.key, required this.packId});

  final String packId;

  @override
  ConsumerState<ThemeScreen> createState() => _ThemeScreenState();
}

/// Where a deck's roll comes from (which card comes up first). Tests set a
/// seeded one so the page is the same every time.
@visibleForTesting
math.Random Function() deckRollSource = math.Random.new;

class _ThemeScreenState extends ConsumerState<ThemeScreen> {
  String _clientId = const Uuid().v4();
  String? _starting;
  AppFailure? _failure;

  /// Which card of each deck comes up this time (a roll, kept until the deck
  /// is played).
  final _rng = deckRollSource();
  final _rolled = <_DeckKind, int>{};

  @override
  void initState() {
    super.initState();
    unawaited(
      ref
          .read(analyticsProvider)
          .track(
            AnalyticsEvent.themeOpened,
            props: {AnalyticsProp.packId: widget.packId},
          ),
    );
  }

  Future<void> _start(ThemeGame game) async {
    if (_starting != null) return;
    setState(() {
      _starting = game.id;
      _failure = null;
    });
    try {
      final id = await startRound(
        ref,
        gameId: game.id,
        packId: widget.packId,
        clientId: _clientId,
      );
      if (!mounted) return;
      _clientId = const Uuid().v4();
      setState(() {
        _starting = null;
        _rolled.clear();
      });
      unawaited(context.push(Routes.session(id)));
    } on Object catch (e) {
      if (!mounted) return;
      setState(() {
        _failure = mapError(e);
        _starting = null;
      });
    }
  }

  /// The title with its "&" in the serif italic (the board's "Aileler &
  /// Kayınlar").
  TextSpan _titleSpan(String title, TextStyle style) {
    final parts = title.split('&');
    return TextSpan(
      style: style,
      children: [
        for (final (i, p) in parts.indexed) ...[
          if (i > 0)
            TextSpan(
              text: '&',
              style: style.copyWith(fontStyle: FontStyle.italic),
            ),
          TextSpan(text: p),
        ],
      ],
    );
  }

  int _roll(_DeckKind kind, int length) =>
      _rolled.putIfAbsent(kind, () => _rng.nextInt(length)) % length;

  Future<void> _chooseGame(List<ThemeGame> games, String title) async {
    final picked = await showPaperSheet<ThemeGame>(
      context,
      builder: (sheet) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: AtType.h3.copyWith(color: context.at.ink)),
          const SizedBox(height: 8),
          for (final (i, g) in games.indexed)
            _PickGameRow(
              game: g,
              last: i == games.length - 1,
              onPressed: () => Navigator.of(sheet).pop(g),
            ),
          const SizedBox(height: 8),
        ],
      ),
    );
    if (picked != null && mounted) unawaited(_start(picked));
  }

  Future<void> _chooseGuide(List<GuideSummary> guides, String title) async {
    final picked = await showPaperSheet<GuideSummary>(
      context,
      builder: (sheet) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: AtType.h3.copyWith(color: context.at.ink)),
          const SizedBox(height: 8),
          for (final (i, g) in guides.indexed)
            DeckPickRow(
              title: localized(context, g.title),
              meta: [
                guideCategoryLabel(context.l10n, g.category),
                context.l10n.guideMinutes(g.minutes),
              ].join(' · '),
              hue: journeyLook(g.category).$2,
              object: journeyLook(g.category).$1,
              last: i == guides.length - 1,
              onPressed: () => Navigator.of(sheet).pop(g),
            ),
          const SizedBox(height: 8),
        ],
      ),
    );
    if (picked != null && mounted) {
      unawaited(context.push(Routes.guide(picked.id)));
    }
  }

  /// The topic's decks: quizzes, games and journeys, each one tap to start.
  List<Widget> _decks(
    BuildContext context,
    ThemePack pack,
    List<GuideSummary> guides, {
    required bool connected,
  }) {
    final l10n = context.l10n;
    // One deck of everything you can play on this topic (quizzes and games
    // alike): "Rastgele başla" draws a card, "Kendim seçeyim" shows the list.
    final games = [...pack.games];
    // A journey you finished is not offered again here (it stays in
    // Yolculuklar); one you are in the middle of comes first.
    final journeys =
        [
          for (final g in guides)
            if (g.activeSessionId != null || g.completedCount == 0) g,
        ]..sort(
          (a, b) => (b.activeSessionId != null ? 1 : 0).compareTo(
            a.activeSessionId != null ? 1 : 0,
          ),
        );
    final locked = pack.locked;
    void premium() => context.push(Routes.premium(source: 'theme'));

    Widget gameDeck(_DeckKind kind, String title, List<ThemeGame> list) {
      final pick = list[_roll(kind, list.length)];
      final look = gameLook(pick.id);
      final questions = pick.fullRound
          ? pick.roundSize
          : pick.questionCount.clamp(1, pick.roundSize);
      return TopicDeck(
        key: ValueKey('deck-${kind.name}'),
        title: title,
        countLabel: l10n.deckCount(list.length),
        hue: look.hue,
        object: look.object,
        icon: look.object == null ? look.icon : null,
        nextUp: l10n.deckNextUp(localized(context, pick.title)),
        nextMeta: [
          playModeLabel(l10n, pick.mode),
          l10n.playRoundSize(questions),
          l10n.guideMinutes(roundMinutes(pick.mode, questions)),
        ].join(' · '),
        startLabel: l10n.deckRandomStart,
        onStart: _starting != null
            ? null
            : locked
            ? premium
            : connected
            ? () => unawaited(_start(pick))
            : null,
        chooseLabel: list.length > 1 ? l10n.deckChoose : null,
        onChoose: list.length > 1 && !locked && connected
            ? () => unawaited(_chooseGame(list, l10n.deckChooseTitle))
            : null,
      );
    }

    return [
      if (games.isNotEmpty)
        gameDeck(_DeckKind.games, l10n.deckGamesTitle, games),
      if (journeys.isNotEmpty)
        Builder(
          builder: (context) {
            final pick = journeys.first.activeSessionId != null
                ? journeys.first
                : journeys[_roll(_DeckKind.journeys, journeys.length)];
            final (object, hue) = journeyLook(pick.category);
            final resuming = pick.activeSessionId != null;
            return TopicDeck(
              key: const ValueKey('deck-journeys'),
              title: l10n.deckJourneysTitle,
              countLabel: l10n.deckCount(journeys.length),
              hue: hue,
              object: object,
              nextUp: l10n.deckNextUp(localized(context, pick.title)),
              nextMeta: [
                guideCategoryLabel(l10n, pick.category),
                l10n.guideMinutes(pick.minutes),
              ].join(' · '),
              startLabel: resuming ? l10n.guideContinue : l10n.deckRandomStart,
              onStart: locked
                  ? premium
                  : () => unawaited(
                      context.push(
                        resuming
                            ? Routes.guideSession(pick.activeSessionId!)
                            : Routes.guide(pick.id),
                      ),
                    ),
              chooseLabel: journeys.length > 1 ? l10n.deckChoose : null,
              onChoose: journeys.length > 1 && !locked
                  ? () => unawaited(
                      _chooseGuide(journeys, l10n.deckChooseJourney),
                    )
                  : null,
            );
          },
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    final async = ref.watch(packCatalogProvider);
    final data = async.value;
    final pack = data?.pack(widget.packId);

    if (data == null) {
      return AtPage(
        children: [
          if (async.hasError && !async.isLoading)
            ErrorState(
              title: l10n.themesLoadErrorTitle,
              message: mapError(async.error!).message(l10n),
              onRetry: () => ref.invalidate(packCatalogProvider),
            )
          else
            Skeleton(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SkeletonBox(
                    height: 230,
                    radius: BorderRadius.all(Radius.circular(120)),
                  ),
                  const SizedBox(height: 24),
                  const SkeletonBox(height: 34),
                  const SizedBox(height: AtchaSpace.lg),
                  SkeletonBox.lines(3),
                ],
              ),
            ),
        ],
      );
    }
    if (pack == null) {
      return AtPage(
        children: [
          EmptyState(
            title: l10n.themeNotFoundTitle,
            motif: AtchaStateKind.missing,
            message: l10n.sessionNotFoundBody,
            actionLabel: l10n.sessionBackToPlay,
            onAction: () => context.go(Routes.play),
          ),
        ],
      );
    }

    final connected = ref.watch(sessionProvider).value?.isConnected ?? false;
    final guides =
        ref.watch(guideCatalogProvider).value?.forPack(pack.id) ?? const [];
    final failure = _failure;
    final planRefusal = isPlanRefusal(failure);
    final action = failure == null || planRefusal
        ? null
        : refusalAction(context, failure);

    Widget? bottom;
    if (pack.locked) {
      bottom = AtButton(
        label: l10n.guideUnlock,
        onPressed: () => context.push(Routes.premium(source: 'theme')),
      );
    } else if (failure != null && planRefusal) {
      bottom = FreeLimitCard(failure: failure).atchaEntrance();
    } else if (action != null) {
      bottom = AtButton(
        label: action.$1,
        kind: AtButtonKind.canvas,
        onPressed: action.$2,
      );
    } else if (!connected) {
      bottom = AtButton(
        label: l10n.gameInviteAction,
        onPressed: () => context.push(Routes.connect),
      );
    }

    final look = topicLook(pack.id);
    final cini = at.hue(AtHue.cini);
    final title = localized(context, pack.title);
    final titleStyle = AtType.h2.copyWith(color: at.ivory);
    return AtPage(
      notice: planRefusal ? null : failure?.message(l10n),
      bottom: bottom,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(52, 2, 52, 0),
          child: AtStage(
            arch: true,
            height: 230,
            wall: cini.felt,
            floor: const Color(0x38000000),
            sceneHeightFactor: .85,
            scene: SizedBox.expand(
              child: Image.asset(
                look.scene.asset,
                fit: BoxFit.contain,
                gaplessPlayback: true,
                excludeFromSemantics: true,
              ),
            ),
          ).atchaEntrance(),
        ),
        const SizedBox(height: 18),
        Center(child: AtEyebrow(l10n.themeEyebrow, color: cini.deep)),
        const SizedBox(height: 6),
        Semantics(
          header: true,
          child: Text.rich(
            _titleSpan(title, titleStyle),
            textAlign: TextAlign.center,
            textScaler: AtchaType.displayScaler(context),
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 300),
            child: Text(
              localized(context, pack.description),
              textAlign: TextAlign.center,
              style: AtType.small.copyWith(color: at.ivory2),
            ),
          ),
        ),
        if (!pack.locked && connected) ...[
          const SizedBox(height: 22),
          BondSummary(pack: pack),
        ],
        if (pack.locked) ...[
          const SizedBox(height: 22),
          AtPaper(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AtTile(hue: AtHue.saffron, icon: AtIcons.key, size: 40),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.themeLockedTitle,
                        style: AtType.rowTitle.copyWith(color: at.ink),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.themeLockedBody,
                        style: AtType.cap.copyWith(color: at.ink2),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 26),
        for (final deck in _decks(context, pack, guides, connected: connected))
          Padding(padding: const EdgeInsets.only(bottom: 18), child: deck),
        // The topic's own scene when it has one (their jobs, their cooking,
        // their trips), the shared one otherwise.
        LoveInterlude(LoveSpot.play, love: loveForTopic(pack.id)),
      ],
    );
  }
}

enum _DeckKind { games, journeys }

/// A family of the "Kendim seçeyim" sheet: its object or icon, the title and
/// "Eşleşme · 5 soru · 3 dk", on the paper of the sheet.
class _PickGameRow extends StatelessWidget {
  const _PickGameRow({
    required this.game,
    required this.onPressed,
    this.last = false,
  });

  final ThemeGame game;
  final bool last;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final questions = game.fullRound
        ? game.roundSize
        : game.questionCount.clamp(1, game.roundSize);
    final look = gameLook(game.id);
    return DeckPickRow(
      title: localized(context, game.title),
      meta: [
        playModeLabel(l10n, game.mode),
        l10n.playRoundSize(questions),
        l10n.guideMinutes(roundMinutes(game.mode, questions)),
      ].join(' · '),
      hue: look.hue,
      object: look.object,
      icon: look.object == null ? look.icon : null,
      last: last,
      onPressed: onPressed,
    );
  }
}
