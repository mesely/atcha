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
