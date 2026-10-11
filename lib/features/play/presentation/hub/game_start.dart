import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/analytics/analytics.dart';
import '../../../../core/supabase/failure.dart';
import '../../../../design/art/art.dart';
import '../../../../design/design.dart';
import '../../data/play_repository.dart';
import '../play_providers.dart';
import 'play_visuals.dart';

/// Starts a round of [gameId] (in [packId], or mixed) and returns its
/// activity id. [clientId] makes a retried tap return the same round; the
/// server enforces premium, the free daily limit and the partner.
Future<String> startRound(
  WidgetRef ref, {
  required String gameId,
  required String? packId,
  required String clientId,
}) async {
  final id = await ref
      .read(playRepositoryProvider)
      .startGame(gameTypeId: gameId, packId: packId, clientId: clientId);
  unawaited(
    ref
        .read(analyticsProvider)
        .track(
          AnalyticsEvent.gameStarted,
          props: {
            AnalyticsProp.gameType: gameId,
            AnalyticsProp.packId: packId ?? 'mixed',
          },
        ),
  );
  ref.invalidate(playSessionsProvider);
  return id;
}

/// A refusal the free plan explains kindly (the limit or a premium pack).
bool isPlanRefusal(AppFailure? f) =>
    f == const BackendFailure(BackendCode.freeLimitReached) ||
    f == const BackendFailure(BackendCode.premiumRequired);

/// The one way forward a refusal offers, if any.
(String, VoidCallback)? refusalAction(BuildContext context, AppFailure f) =>
    switch (f) {
      BackendFailure(code: BackendCode.freeLimitReached) ||
      BackendFailure(code: BackendCode.premiumRequired) => (
        context.l10n.gameFreeLimitAction,
        () => context.push(Routes.premium(source: 'game_limit')),
      ),
      BackendFailure(code: BackendCode.partnerRequired) => (
        context.l10n.gameInviteAction,
        () => context.push(Routes.connect),
      ),
      _ => null,
    };

/// Today's free rounds are used up: an hourglass, the server's words and
/// a way to Premium. Kind, never a wall.
class FreeLimitCard extends StatelessWidget {
  const FreeLimitCard({super.key, required this.failure});

  final AppFailure failure;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final type = context.type;
    final colors = context.colors;
    final action = refusalAction(context, failure);
    return GlassSurface(
      tint: colors.champagne.withValues(alpha: 0.08),
      padding: const EdgeInsets.fromLTRB(
        AtchaSpace.md,
        AtchaSpace.md,
        AtchaSpace.lg,
        AtchaSpace.lg,
      ),
      child: Semantics(
        liveRegion: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                ArtObject(
                  AtchaObject.hourglass,
                  size: 64,
                  glowColor: colors.champagne,
                ),
                const SizedBox(width: AtchaSpace.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.gameLimitTitle,
                        style: type.headline.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: AtchaSpace.xxs),
                      Text(
                        failure.message(l10n),
                        style: type.footnote.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (action != null) ...[
              const SizedBox(height: AtchaSpace.md),
              AtchaButton.premium(
                label: action.$1,
                icon: AtchaIcons.sparkle,
                compact: true,
                onPressed: action.$2,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A pack (topic) to pick for a round: its object on a tinted panel, the
/// title and the question count. Selected wears an ivory ring; locked shows
/// the champagne lock and leads to the paywall.
class PackChoiceCard extends StatelessWidget {
  const PackChoiceCard({
    super.key,
    required this.title,
    required this.detail,
    required this.object,
    required this.worldKey,
    required this.onPressed,
    this.selected = false,
    this.locked = false,
  });

  final String title;
  final String detail;
  final AtchaObject object;

  /// Picks the panel tint (stable per pack).
  final String worldKey;
  final VoidCallback onPressed;
  final bool selected;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final colors = context.colors;
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: '$title. $detail',
      selected: locked ? null : selected,
      inMutuallyExclusiveGroup: !locked,
      excludeChildSemantics: true,
      selectionHaptic: !locked,
      borderRadius: AtchaRadius.lgAll,
      pressScale: context.motion.pressScaleSubtle,
      builder: (context, state) => AnimatedContainer(
        duration: context.motion.fast,
        curve: context.motion.curve,
        decoration: BoxDecoration(
          borderRadius: AtchaRadius.lgAll,
          border: Border.all(
            color: selected ? colors.paperHighlight : colors.borderSubtle,
            width: selected ? 2 : 1,
          ),
          boxShadow: selected
              ? colors.glowShadow(colors.paperHighlight, strength: 0.5)
              : null,
        ),
        child: SizedBox(
          height: 128 * textGrowth(context, max: 1.6),
          child: ClipRRect(
            borderRadius: AtchaRadius.lgAll,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ColoredBox(color: colors.backgroundSecondary),
                Positioned(
                  top: 0,
                  right: 0,
                  child: TopicArt(worldKey, width: 88, maxHeight: 76),
                ),
                if (locked)
                  const Positioned(
                    top: AtchaSpace.sm,
                    left: AtchaSpace.sm,
                    child: LockBadge(),
                  )
                else if (selected)
                  Positioned(
                    top: AtchaSpace.sm,
                    left: AtchaSpace.sm,
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: colors.selectedFill,
                      ),
                      child: Icon(
                        AtchaIcons.checkFill,
                        size: 16,
                        color: colors.onSelected,
                      ),
                    ).atchaPop(),
                  ),
                Positioned(
                  left: AtchaSpace.md,
                  right: AtchaSpace.md,
                  bottom: AtchaSpace.md,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: type.headline.copyWith(
                          color: locked
                              ? colors.textSecondary
                              : colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: AtchaSpace.xxs),
                      Text(
                        detail,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: type.footnote.copyWith(
                          color: locked
                              ? colors.textTertiary
                              : colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
