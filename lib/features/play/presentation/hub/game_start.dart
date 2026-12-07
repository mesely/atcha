import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/analytics/analytics.dart';
import '../../../../core/supabase/failure.dart';
import '../../../../design/design.dart';
import '../../data/play_repository.dart';
import '../play_providers.dart';

/// Starts a round of [gameId] (in [packId], or mixed) and returns its
/// activity id. [clientId] makes a retried tap return the same round; the
/// server checks the partner.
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

/// The one way forward a refusal offers, if any.
(String, VoidCallback)? refusalAction(BuildContext context, AppFailure f) =>
    switch (f) {
      BackendFailure(code: BackendCode.partnerRequired) => (
        context.l10n.gameInviteAction,
        () => context.push(Routes.connect),
      ),
      _ => null,
    };
