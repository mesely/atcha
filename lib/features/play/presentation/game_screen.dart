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
import '../../question/domain/activity_item.dart';
import '../../session/presentation/session_controller.dart';
import '../data/play_repository.dart';
import '../domain/play_catalog.dart';
import 'play_format.dart';
import 'play_providers.dart';
import 'widgets/rounds/round_look.dart';

/// One game family: how it works, which topic, and "Başla". Locked topics
/// stay visible and open the paywall; everything else is enforced again by
/// `start_game`.
class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({super.key, required this.gameTypeId});

  final String gameTypeId;

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen> {
  /// One id per visit: a retried or doubled tap returns the same round.
  String _clientId = const Uuid().v4();

  /// Null = mixed (every open topic).
  String? _pack;
  bool _starting = false;
  AppFailure? _failure;

  @override
  void initState() {
    super.initState();
    // Locks are the server's call and may have changed since the tab
    // loaded (the partner subscribed): read the catalog fresh.
    unawaited(Future.microtask(() => ref.invalidate(playCatalogProvider)));
  }

  Future<void> _start(GameFamily game) async {
    if (_starting) return;
    setState(() {
      _starting = true;
      _failure = null;
    });
    try {
      final id = await ref
          .read(playRepositoryProvider)
          .startGame(gameTypeId: game.id, packId: _pack, clientId: _clientId);
      unawaited(
        ref
            .read(analyticsProvider)
            .track(
              AnalyticsEvent.gameStarted,
              props: {
                AnalyticsProp.gameType: game.id,
                AnalyticsProp.packId: _pack ?? 'mixed',
              },
            ),
      );
      ref.invalidate(playSessionsProvider);
      if (!mounted) return;
      // The next visit (a new round) gets a new id.
      _clientId = const Uuid().v4();
      context.pushReplacement(Routes.session(id));
    } on Object catch (e) {
      if (!mounted) return;
      setState(() {
        _failure = mapError(e);
        _starting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final catalog = ref.watch(playCatalogProvider);
    final session = ref.watch(sessionProvider).value;
    final data = catalog.value;
    final game = data?.game(widget.gameTypeId);

    if (data == null) {
      return AtchaPage(
        children: [
          if (catalog.hasError && !catalog.isLoading)
            ErrorState(
              title: l10n.playLoadErrorTitle,
              message: mapError(catalog.error!).message(l10n),
              onRetry: () => ref.invalidate(playCatalogProvider),
            )
          else
            Skeleton(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SkeletonBox(width: 120, height: 12),
                  const SizedBox(height: AtchaSpace.lg),
                  const SkeletonBox(height: 34),
                  const SizedBox(height: AtchaSpace.x2l),
                  SkeletonBox.lines(4),
                ],
              ),
            ),
        ],
      );
    }
    if (game == null) {
      return AtchaPage(
        children: [
          EmptyState(
            title: l10n.gameNotFoundTitle,
            message: l10n.sessionNotFoundBody,
            actionLabel: l10n.sessionBackToPlay,
            onAction: () => context.go(Routes.play),
          ),
        ],
      );
    }

    final partner = session?.partner?.firstName ?? '';
    final partnerName = partner.isEmpty ? l10n.partnerFallbackName : partner;
    final connected = session?.isConnected ?? false;
    final look = RoundLook.of(game.id);
    final how = look.guessFirst
        ? l10n.gameHowGuessFirst(partnerName)
        : switch (game.mode) {
            CompareMode.predict => l10n.gameHowPredict(partnerName),
            CompareMode.match => l10n.gameHowMatch,
            CompareMode.who => l10n.gameHowWho,
          };
    final open = game.openPacks;
    final selected = _pack == null || open.any((p) => p.id == _pack)
        ? _pack
        : null;
    final failure = _failure;

    return AtchaPage(
      notice: failure?.message(l10n),
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (failure != null && _actionFor(failure) != null) ...[
            AtchaButton.tertiary(
              label: _actionFor(failure)!.$1,
              onPressed: _actionFor(failure)!.$2,
              expand: true,
            ),
            const SizedBox(height: AtchaSpace.sm),
          ],
          if (!connected)
            AtchaButton.primary(
              label: l10n.gameInviteAction,
              onPressed: () => context.push(Routes.connect),
            )
          else
            AtchaButton.primary(
              label: l10n.gameStart,
              loading: _starting,
              onPressed: game.playable ? () => _start(game) : null,
            ),
        ],
      ),
      children: [
        Row(
          children: [
            Expanded(
              child: Eyebrow.parts([
                playModeLabel(l10n, game.mode),
                l10n.playRoundSize(game.roundSize),
              ]),
            ),
            ArtObject(
              AtchaObject.forGameType(game.id),
              tilt: 8,
              glowColor: look.world(context).ink,
            ),
          ],
        ),
        AtchaPageTitle(title: localized(context, game.title), lead: how),
        const SizedBox(height: AtchaSpace.x2l),
        SectionHeader(title: l10n.gamePackTitle),
        const SizedBox(height: AtchaSpace.md),
        if (open.length > 1) ...[
          ChoiceOption(
            label: l10n.gamePackMixed,
            detail: l10n.gamePackMixedDetail,
            selected: selected == null,
            onPressed: () => setState(() => _pack = null),
          ),
          const SizedBox(height: AtchaSpace.sm),
        ],
        for (final pack in game.packs) ...[
          if (pack.locked)
            _LockedPack(pack: pack, gameId: game.id)
          else
            ChoiceOption(
              label: localized(context, pack.title),
              detail: l10n.gamePackQuestions(pack.questionCount),
              selected:
                  selected == pack.id || (open.length == 1 && selected == null),
              onPressed: () => setState(() => _pack = pack.id),
            ),
          const SizedBox(height: AtchaSpace.sm),
        ],
        if (!data.isPremium && connected) ...[
          const SizedBox(height: AtchaSpace.lg),
          Text(
            l10n.playFreeNote(data.freeGamesPerDay),
            style: context.type.caption.copyWith(
              color: context.colors.textTertiary,
            ),
          ),
        ],
      ],
    );
  }

  /// The one way forward a refusal offers, if any.
  (String, VoidCallback)? _actionFor(AppFailure failure) => switch (failure) {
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
}

/// A premium topic a free couple can see but not open: the row leads to
/// the paywall, never to a dead end.
class _LockedPack extends StatelessWidget {
  const _LockedPack({required this.pack, required this.gameId});

  final PackOption pack;
  final String gameId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final title = localized(context, pack.title);
    return AtchaPressable(
      onPressed: () => context.push(Routes.premium(source: 'pack')),
      semanticLabel: '$title. ${l10n.gamePackLockedHint}',
      excludeChildSemantics: true,
      builder: (context, state) => AnimatedContainer(
        duration: context.motion.fast,
        padding: const EdgeInsets.symmetric(
          horizontal: AtchaSpace.lg,
          vertical: AtchaSpace.md,
        ),
        decoration: BoxDecoration(
          color: state.highlighted ? colors.pressOverlay : null,
          borderRadius: AtchaRadius.mdAll,
          border: Border.all(color: colors.borderSubtle),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: type.body.copyWith(color: colors.textSecondary),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.gamePackLockedHint,
                    style: type.bodySmall.copyWith(color: colors.textTertiary),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AtchaSpace.md),
            Icon(
              AtchaIcons.lock,
              size: AtchaIcons.scaled(context, AtchaIcons.sizeSmall),
              color: colors.textTertiary,
            ),
          ],
        ),
      ),
    );
  }
}
