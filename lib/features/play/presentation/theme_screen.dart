import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../app/router.dart';
import '../../../core/analytics/analytics.dart';
import '../../../core/supabase/failure.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../guides/presentation/guide_providers.dart';
import '../../session/presentation/session_controller.dart';
import '../domain/explore_time.dart';
import '../domain/pack_catalog.dart';
import 'hub/atolye_looks.dart';
import 'hub/bond_blocks.dart';
import 'hub/explore_header.dart';
import 'hub/game_start.dart';
import 'hub/hub_cards.dart';
import 'hub/theme_providers.dart';
import 'play_format.dart';

/// One topic (the board's `konu`): the pair in its place under an arch, the
/// topic's name with its italic "&", what it is about, where you are in it
/// (five stars, Merak to Derinlik), and then "Oyunlar": every family that has
/// questions in it (a tap starts the round, through the same flow as a game's
/// page), and the topic's journeys.
class ThemeScreen extends ConsumerStatefulWidget {
  const ThemeScreen({super.key, required this.packId});

  final String packId;

  @override
  ConsumerState<ThemeScreen> createState() => _ThemeScreenState();
}

class _ThemeScreenState extends ConsumerState<ThemeScreen> {
  String _clientId = const Uuid().v4();
  String? _starting;
  AppFailure? _failure;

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
      setState(() => _starting = null);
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
    final progress = ref.watch(guideProgressProvider);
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
        if (pack.games.isNotEmpty) ...[
          ExploreSectionHeader(
            l10n.exploreGamesTitle,
            meta: '${pack.games.length}',
            top: 20,
          ),
          for (final (i, g) in pack.games.indexed)
            _GameRow(
              game: g,
              starting: _starting == g.id,
              last: i == pack.games.length - 1,
              onPressed: pack.locked
                  ? () => context.push(Routes.premium(source: 'theme'))
                  : connected
                  ? () => _start(g)
                  : null,
            ),
        ],
        if (guides.isNotEmpty) ...[
          ExploreSectionHeader(l10n.themeGuidesTitle, top: 30, bottom: 18),
          for (final g in guides) ...[
            GuideCard(
              guide: g,
              progress: progress[g.id],
              onPressed: () => context.push(Routes.guide(g.id)),
            ),
            const SizedBox(height: 22),
          ],
        ],
        const LoveInterlude(LoveSpot.play),
      ],
    );
  }
}

/// A family to play the topic with, as a row on the canvas: its object or
/// icon on a felt tile, the title, "Eşleşme · 5 soru · 3 dk", a dashed rule.
class _GameRow extends StatelessWidget {
  const _GameRow({
    required this.game,
    required this.starting,
    required this.onPressed,
    this.last = false,
  });

  final ThemeGame game;
  final bool starting;
  final bool last;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final title = localized(context, game.title);
    final questions = game.fullRound
        ? game.roundSize
        : game.questionCount.clamp(1, game.roundSize);
    final meta = [
      playModeLabel(l10n, game.mode),
      l10n.playRoundSize(questions),
      l10n.guideMinutes(roundMinutes(game.mode, questions)),
    ].join(' · ');
    final look = gameLook(game.id);
    return Semantics(
      button: true,
      container: true,
      enabled: onPressed != null,
      label: '$title. $meta',
      onTap: onPressed,
      child: ExcludeSemantics(
        child: AtRow(
          title: title,
          meta: meta,
          hue: look.hue,
          object: look.object,
          icon: look.icon,
          divider: !last,
          trailing: starting ? const AtchaSpinner() : null,
          onPressed: onPressed,
        ),
      ),
    );
  }
}
