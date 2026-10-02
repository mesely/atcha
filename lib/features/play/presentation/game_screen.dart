import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../app/router.dart';
import '../../../core/supabase/failure.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../question/domain/activity_item.dart';
import '../../session/presentation/session_controller.dart';
import '../domain/play_catalog.dart';
import 'hub/game_start.dart';
import 'hub/play_visuals.dart';
import 'play_format.dart';
import 'play_providers.dart';
import 'widgets/rounds/round_look.dart';

/// One game family on its own stage: the family's world and object, how
/// it works in three steps, the topics as art cards and "Başla". Locked
/// topics stay visible and open the paywall; everything is enforced again
/// by `start_game`.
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

  Future<void> _start(GameFamily game, String? pack) async {
    if (_starting) return;
    setState(() {
      _starting = true;
      _failure = null;
    });
    try {
      final id = await startRound(
        ref,
        gameId: game.id,
        packId: pack,
        clientId: _clientId,
      );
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
            const _GameSkeleton(),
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

    final colors = context.colors;
    final type = context.type;
    final world = familyWorld(context, game.id);
    final partner = session?.partner?.firstName ?? '';
    final partnerName = partner.isEmpty ? l10n.partnerFallbackName : partner;
    final connected = session?.isConnected ?? false;
    // Tahmin Et asks for the guess first (see RoundLook.guessFirst).
    final steps = switch (game.mode) {
      CompareMode.predict when RoundLook.of(game.id).guessFirst => [
        l10n.gameHowGuess1(partnerName),
        l10n.gameHowGuess2,
        l10n.gameHowPredict3,
      ],
      CompareMode.predict => [
        l10n.gameHowPredict1,
        l10n.gameHowPredict2(partnerName),
        l10n.gameHowPredict3,
      ],
      CompareMode.match => [
        l10n.gameHowMatch1,
        l10n.gameHowMatch2,
        l10n.gameHowMatch3,
      ],
      CompareMode.who => [l10n.gameHowWho1, l10n.gameHowWho2, l10n.gameHowWho3],
    };
    final open = game.openPacks;
    final selected = _pack == null || open.any((p) => p.id == _pack)
        ? _pack
        : null;
    // With one open topic, it is the choice.
    final effective = open.length == 1 ? open.single.id : selected;
    final failure = _failure;
    final planRefusal = isPlanRefusal(failure);
    final action = failure == null || planRefusal
        ? null
        : refusalAction(context, failure);

    return AtchaPage(
      backdrop: AtchaBackdropVariant.stage,
      backdropTint: world.ink,
      notice: planRefusal ? null : failure?.message(l10n),
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (failure != null && planRefusal) ...[
            FreeLimitCard(failure: failure).atchaEntrance(),
            const SizedBox(height: AtchaSpace.md),
          ],
          if (action != null) ...[
            AtchaButton.tertiary(
              label: action.$1,
              onPressed: action.$2,
              expand: true,
            ),
            const SizedBox(height: AtchaSpace.sm),
          ],
          if (!connected)
            AtchaButton.primary(
              label: l10n.gameInviteAction,
              icon: AtchaIcons.send,
              onPressed: () => context.push(Routes.connect),
            )
          else
            AtchaButton.primary(
              label: l10n.gameStart,
              trailingIcon: AtchaIcons.forward,
              loading: _starting,
              haptic: AtchaHaptic.light,
              onPressed: game.playable ? () => _start(game, effective) : null,
            ),
        ],
      ),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: AtchaSpace.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Eyebrow.parts([
                      playModeLabel(l10n, game.mode),
                      l10n.playRoundSize(game.roundSize),
                    ], color: world.ink),
                    const SizedBox(height: AtchaSpace.sm + 2),
                    Semantics(
                      header: true,
                      child: Text(
                        localized(context, game.title),
                        style: type.title1.copyWith(color: colors.textPrimary),
                        textScaler: AtchaType.displayScaler(context),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Transform.translate(
              offset: const Offset(AtchaSpace.lg, -AtchaSpace.sm),
              child: ArtObject(
                AtchaObject.forGameType(game.id),
                size: 132,
                tilt: -8,
                glowColor: world.ink,
                objectScale: 0.7,
              ),
            ).atchaEntrance(),
          ],
        ),
        const SizedBox(height: AtchaSpace.sm),
        Text(
          localized(context, game.subtitle),
          style: type.callout.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: AtchaSpace.xs),
        Text(
          l10n.gameMeta(familyQuestionCount(game), open.length),
          style: type.footnote.copyWith(color: colors.textTertiary),
        ),
        const SizedBox(height: AtchaSpace.xl),
        _HowItWorks(steps: steps, ink: world.ink),
        const SizedBox(height: atchaSectionGap),
        SectionHeader(title: l10n.gamePackPick),
        const SizedBox(height: AtchaSpace.lg),
        AtchaGrid(
          minTileWidth: 150,
          maxColumns: 3,
          children: [
            if (open.length > 1)
              PackChoiceCard(
                title: l10n.gamePackMixed,
                detail: l10n.gamePackMixedDetail,
                object: AtchaObject.gameDie,
                worldKey: 'mixed',
                selected: selected == null,
                onPressed: () => setState(() => _pack = null),
              ),
            for (final pack in game.packs)
              PackChoiceCard(
                title: localized(context, pack.title),
                detail: pack.locked
                    ? l10n.gamePackLockedHint
                    : l10n.gamePackQuestions(pack.questionCount),
                object: AtchaObject.forPack(pack.id),
                worldKey: pack.id,
                locked: pack.locked,
                selected: !pack.locked && effective == pack.id,
                onPressed: pack.locked
                    ? () => context.push(Routes.premium(source: 'pack'))
                    : () => setState(() => _pack = pack.id),
              ),
          ],
        ),
        if (!data.isPremium && connected) ...[
          const SizedBox(height: AtchaSpace.xl),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                AtchaIcons.countdown,
                size: AtchaIcons.scaled(context, AtchaIcons.sizeSmall),
                color: colors.textTertiary,
              ),
              const SizedBox(width: AtchaSpace.sm),
              Expanded(
                child: Text(
                  l10n.gameFreeToday(data.freeGamesPerDay),
                  style: type.footnote.copyWith(color: colors.textTertiary),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Three numbered steps on glass, numbers in the family's ink.
class _HowItWorks extends StatelessWidget {
  const _HowItWorks({required this.steps, required this.ink});

  final List<String> steps;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final colors = context.colors;
    return GlassSurface(
      padding: const EdgeInsets.fromLTRB(
        AtchaSpace.lg,
        AtchaSpace.lg,
        AtchaSpace.lg,
        AtchaSpace.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.gameHowTitle,
            style: type.headline.copyWith(color: colors.textPrimary),
          ),
          for (final (i, s) in steps.indexed) ...[
            const SizedBox(height: AtchaSpace.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 26,
                  height: 26,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: ink.withValues(alpha: 0.14),
                    border: Border.all(color: ink.withValues(alpha: 0.5)),
                  ),
                  child: Text(
                    '${i + 1}',
                    style: type.caption.copyWith(color: ink),
                  ),
                ),
                const SizedBox(width: AtchaSpace.md),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: AtchaSpace.xxs),
                    child: Text(
                      s,
                      style: type.callout.copyWith(color: colors.textSecondary),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _GameSkeleton extends StatelessWidget {
  const _GameSkeleton();

  @override
  Widget build(BuildContext context) {
    return Skeleton(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SkeletonBox(
            width: 120,
            height: 120,
            radius: AtchaRadius.pillAll,
          ),
          const SizedBox(height: AtchaSpace.lg),
          const SkeletonBox(width: 120, height: 12),
          const SizedBox(height: AtchaSpace.lg),
          const SkeletonBox(height: 34),
          const SizedBox(height: AtchaSpace.x2l),
          SkeletonBox.lines(4),
        ],
      ),
    );
  }
}
