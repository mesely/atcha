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
import '../domain/pack_catalog.dart';
import 'hub/bond_blocks.dart';
import 'hub/game_start.dart';
import 'hub/hub_cards.dart';
import 'hub/play_visuals.dart';
import 'hub/theme_providers.dart';
import 'play_format.dart';

/// One theme: its object and promise, then "play this theme as…" every
/// family that has questions in it (a tap starts the round, through the
/// same flow as a game's page), and the theme's guides.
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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final async = ref.watch(packCatalogProvider);
    final data = async.value;
    final pack = data?.pack(widget.packId);

    if (data == null) {
      return AtchaPage(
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SkeletonBox(
                    width: 140,
                    height: 140,
                    radius: AtchaRadius.pillAll,
                  ),
                  const SizedBox(height: AtchaSpace.xl),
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
      return AtchaPage(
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

    final colors = context.colors;
    final type = context.type;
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
      bottom = AtchaButton.premium(
        label: l10n.guideUnlock,
        icon: AtchaIcons.sparkle,
        onPressed: () => context.push(Routes.premium(source: 'theme')),
      );
    } else if (failure != null && planRefusal) {
      bottom = FreeLimitCard(failure: failure).atchaEntrance();
    } else if (action != null) {
      bottom = AtchaButton.secondary(label: action.$1, onPressed: action.$2);
    } else if (!connected) {
      bottom = AtchaButton.primary(
        label: l10n.gameInviteAction,
        icon: AtchaIcons.send,
        onPressed: () => context.push(Routes.connect),
      );
    }

    final (_, hue) = topicMedal(pack.id);
    return AtchaPage(
      notice: planRefusal ? null : failure?.message(l10n),
      bottom: bottom,
      children: [
        Center(child: TopicMedal(pack.id, size: 132)).atchaEntrance(),
        const SizedBox(height: AtchaSpace.xl),
        Semantics(
          header: true,
          child: Text(
            localized(context, pack.title),
            textAlign: TextAlign.center,
            style: type.pageTitle.copyWith(color: colors.textPrimary),
            textScaler: AtchaType.displayScaler(context),
          ),
        ),
        const SizedBox(height: AtchaSpace.sm),
        Text(
          localized(context, pack.description),
          textAlign: TextAlign.center,
          style: type.callout.copyWith(color: colors.textSecondary),
        ),
        if (!pack.locked && connected) ...[
          const SizedBox(height: AtchaSpace.lg),
          BondSummary(pack: pack),
        ],
        if (pack.locked) ...[
          const SizedBox(height: AtchaSpace.x2l),
          GlassSurface(
            tint: colors.champagne.withValues(alpha: 0.08),
            padding: const EdgeInsets.all(AtchaSpace.lg),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const LockBadge(size: 36),
                const SizedBox(width: AtchaSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.themeLockedTitle,
                        style: type.headline.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: AtchaSpace.xxs),
                      Text(
                        l10n.themeLockedBody,
                        style: type.footnote.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
        if (pack.games.isNotEmpty) ...[
          const SizedBox(height: atchaSectionGap),
          SectionHeader(hue: hue, title: l10n.themePlayAsTitle),
          const SizedBox(height: AtchaSpace.sm),
          for (final (i, g) in pack.games.indexed)
            _FamilyRow(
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
          const SizedBox(height: atchaSectionGap),
          SectionHeader(hue: AtchaHue.journey, title: l10n.themeGuidesTitle),
          const SizedBox(height: AtchaSpace.lg),
          for (final g in guides) ...[
            GuideCard(
              guide: g,
              progress: progress[g.id],
              onPressed: () => context.push(Routes.guide(g.id)),
            ),
            const SizedBox(height: AtchaSpace.lg),
          ],
        ],
        const LoveInterlude(LoveSpot.play),
      ],
    );
  }
}

/// A family to play the theme with, as a row on the canvas: its art, the
/// title, how long it is, a hairline under it. No box.
class _FamilyRow extends StatelessWidget {
  const _FamilyRow({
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
    final type = context.type;
    final colors = context.colors;
    final title = localized(context, game.title);
    final detail = game.fullRound ? l10n.themeFullRound : l10n.themeShortRound;
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: '$title. $detail',
      excludeChildSemantics: true,
      builder: (context, state) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AtchaSpace.md),
            child: Row(
              children: [
                // The family's bespoke art, as on Keşfet, in the same rounded
                // rectangle; its object until built.
                EditorialTile(
                  paper: true,
                  child: switch (AtchaArtwork.forGameType(game.id)) {
                    final a? => AtchaArt(a, maxHeight: 48),
                    null => ObjectGlyph(
                      AtchaObject.forGameType(game.id),
                      color: context.colors.roseDeep,
                    ),
                  },
                ),
                const SizedBox(width: AtchaSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: type.headline.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: AtchaSpace.xxs),
                      Text(
                        detail,
                        style: type.footnote.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AtchaSpace.sm),
                if (starting)
                  const AtchaSpinner()
                else
                  Icon(
                    AtchaIcons.chevron,
                    size: AtchaIcons.scaled(context, 18),
                    color: onPressed == null
                        ? colors.textTertiary.withValues(alpha: 0.5)
                        : colors.textTertiary,
                  ),
              ],
            ),
          ),
          if (!last) const CanvasRule(),
        ],
      ),
    );
  }
}
