import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../app/router.dart';
import '../../../core/analytics/analytics.dart';
import '../../../core/supabase/failure.dart';
import '../../../core/text/tr_case.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../session/presentation/session_controller.dart';
import '../data/play_repository.dart';
import '../domain/play_catalog.dart';
import 'hub/play_visuals.dart';
import 'play_format.dart';
import 'play_providers.dart';
import 'widgets/rounds/round_look.dart';

/// One game family: how it works and "Karışık başla", with a topic as an
/// optional choice folded under it. Locked topics stay visible (once the
/// choice is open) and open the paywall; everything else is enforced again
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

  /// Null = mixed (every open topic), the default.
  String? _pack;

  /// The topic choice, folded until asked for.
  bool _themesOpen = false;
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
            motif: AtchaStateKind.missing,
            message: l10n.sessionNotFoundBody,
            actionLabel: l10n.sessionBackToPlay,
            onAction: () => context.go(Routes.play),
          ),
        ],
      );
    }

    final partner = session?.partner?.firstName ?? '';
    final partnerName = partner.isEmpty ? l10n.partnerFallbackName : partner;
    final me = session?.me.firstName ?? '';
    final connected = session?.isConnected ?? false;
    final look = RoundLook.of(game.id, mode: game.mode);
    final world = look.world(context);
    final object = ArtObject(
      look.object,
      size: 144,
      tilt: -8,
      glowColor: world.ink,
    );
    final open = game.openPacks;
    final selected = _pack == null || open.any((p) => p.id == _pack)
        ? _pack
        : null;
    final chosen = selected == null
        ? (open.length == 1 ? open.single : null)
        : open.firstWhere((p) => p.id == selected);
    final failure = _failure;
    final blocked = failure == null ? null : _actionFor(failure);
    final colors = context.colors;
    final type = context.type;

    return AtchaPage(
      notice: failure?.message(l10n),
      backdrop: AtchaBackdropVariant.stage,
      backdropTint: world.ink,
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // A refusal with a way forward (the free rounds are used up, a
          // partner is needed): that way is the action; starting again
          // could only be refused again.
          if (blocked != null)
            AtchaButton.primary(label: blocked.$1, onPressed: blocked.$2)
          else if (!connected)
            AtchaButton.primary(
              label: l10n.gameInviteAction,
              onPressed: () => context.push(Routes.connect),
            )
          else ...[
            AtchaButton.primary(
              label: chosen == null
                  ? l10n.gameStartMixed
                  : l10n.gameStartWithTheme(localized(context, chosen.title)),
              loading: _starting,
              onPressed: game.playable ? () => _start(game) : null,
            ),
            const SizedBox(height: AtchaSpace.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                PairedAvatars(
                  yourName: me.isEmpty ? l10n.you : me,
                  partnerName: partnerName,
                  size: 22,
                ),
                const SizedBox(width: AtchaSpace.sm),
                Flexible(
                  child: Text(
                    l10n.introWithPartner(partnerName),
                    style: type.caption.copyWith(color: colors.textSecondary),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
      children: [
        // The hero: the family's bespoke art (or, until it is built, its
        // object on its glow), the name, the promise.
        Center(
          child: switch (AtchaArtwork.forGameType(game.id)) {
            final art? => AtchaArt(art, maxHeight: 190, fallback: object),
            null => object,
          }.atchaEntrance(),
        ),
        const SizedBox(height: AtchaSpace.md),
        Text(
          trUpper(
            [
              playModeLabel(l10n, game.mode),
              l10n.playRoundSize(game.roundSize),
            ].join('  ·  '),
          ),
          textAlign: TextAlign.center,
          style: type.overline.copyWith(color: world.ink),
        ),
        const SizedBox(height: AtchaSpace.sm),
        Semantics(
          header: true,
          child: Text(
            localized(context, game.title),
            textAlign: TextAlign.center,
            style: type.title1.copyWith(color: colors.textPrimary),
            textScaler: AtchaType.displayScaler(context),
          ),
        ),
        const SizedBox(height: AtchaSpace.sm),
        Text(
          localized(context, game.subtitle),
          textAlign: TextAlign.center,
          style: type.callout.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: AtchaSpace.xs),
        Text(
          l10n.gameMeta(familyQuestionCount(game), game.openPacks.length),
          textAlign: TextAlign.center,
          style: type.footnote.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: AtchaSpace.xl),
        _HowItWorks(
          look: look,
          myName: me.isEmpty ? l10n.you : me,
          partnerName: partnerName,
        ),
        const SizedBox(height: AtchaSpace.xl),
        SectionHeader(
          title: l10n.gameThemeOptional,
          subtitle: chosen == null
              ? l10n.gameThemeMixedNow
              : l10n.gameThemeChosen(localized(context, chosen.title)),
          actionLabel: _themesOpen ? l10n.gameThemeHide : l10n.gameThemeChoose,
          onAction: () => setState(() => _themesOpen = !_themesOpen),
        ),
        if (_themesOpen) ...[
          const SizedBox(height: AtchaSpace.md),
          LayoutBuilder(
            builder: (context, c) {
              final columns = c.maxWidth >= 520 ? 3 : 2;
              final width =
                  (c.maxWidth - AtchaSpace.md * (columns - 1)) / columns;
              return Wrap(
                spacing: AtchaSpace.md,
                runSpacing: AtchaSpace.md,
                children: [
                  if (open.length > 1)
                    SizedBox(
                      width: width,
                      child: _PackTile(
                        title: l10n.gamePackMixed,
                        detail: l10n.gamePackMixedShort,
                        selected: selected == null,
                        ink: world.ink,
                        onPressed: () => setState(() => _pack = null),
                      ),
                    ),
                  for (final pack in game.packs)
                    SizedBox(
                      width: width,
                      child: _PackTile(
                        title: localized(context, pack.title),
                        detail: pack.locked
                            ? l10n.gamePackLockedHint
                            : l10n.gamePackQuestions(pack.questionCount),
                        object: AtchaObject.forPack(pack.id),
                        locked: pack.locked,
                        ink: world.ink,
                        selected:
                            !pack.locked &&
                            (selected == pack.id ||
                                (open.length == 1 && selected == null)),
                        onPressed: pack.locked
                            ? () => context.push(Routes.premium(source: 'pack'))
                            : () => setState(() => _pack = pack.id),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
        if (!data.isPremium && connected) ...[
          const SizedBox(height: AtchaSpace.lg),
          Text(
            l10n.playFreeNote(data.freeGamesPerDay),
            textAlign: TextAlign.center,
            style: type.caption.copyWith(color: colors.textTertiary),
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

/// How a round of this family goes, drawn rather than listed: your card
/// (ivory), your partner's (rose), then the two circles meeting for the
/// reveal. Guess plays the rose card first. One line under it says what
/// makes this family different.
class _HowItWorks extends StatelessWidget {
  const _HowItWorks({
    required this.look,
    required this.myName,
    required this.partnerName,
  });

  final RoundLook look;
  final String myName;
  final String partnerName;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final ink = look.world(context).ink;
    final predicts =
        look.grammar == RoundGrammar.predict ||
        look.grammar == RoundGrammar.scenario;
    final you = _MiniStep(
      card: _MiniCard(
        role: AvatarRole.you,
        name: myName,
        glyph: _glyph(look.family),
        ink: ink,
      ),
      caption: look.guessFirst
          ? l10n.introStepThenYou
          : predicts
          ? l10n.introStepYouAnswer
          : l10n.introStepYouPick,
    );
    final partner = _MiniStep(
      card: _MiniCard(
        role: AvatarRole.partner,
        name: partnerName,
        glyph: _glyph(look.family),
        ink: ink,
      ),
      caption: look.guessFirst
          ? l10n.introStepGuessFirst
          : predicts
          ? l10n.introStepGuessThem
          : l10n.introStepThenPartner(partnerName),
    );
    final reveal = _MiniStep(
      card: const SizedBox(
        height: 84,
        child: Center(child: AtchaMotif(size: 44)),
      ),
      caption: l10n.introStepReveal,
    );
    final steps = look.guessFirst
        ? [partner, you, reveal]
        : [you, partner, reveal];
    final tip = switch (look.grammar) {
      RoundGrammar.predict ||
      RoundGrammar.scenario => l10n.introPredict2(partnerName),
      RoundGrammar.guess => l10n.introGuess1(partnerName),
      RoundGrammar.wouldYouRather => l10n.introSecret,
      RoundGrammar.thisOrThat => l10n.introTot1,
      RoundGrammar.whoMore => l10n.introWho2,
      RoundGrammar.flags => l10n.introFlags2,
    };

    return Semantics(
      container: true,
      label:
          '${l10n.introHowTitle}. ${steps.map((s) => s.caption).join(', ')}. $tip',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, step) in steps.indexed) ...[
                if (i > 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 40),
                    child: Icon(
                      AtchaIcons.chevron,
                      size: AtchaIcons.sizeSmall,
                      color: ink.withValues(alpha: 0.7),
                    ),
                  ),
                Expanded(child: step.atchaEntrance(index: i + 1)),
              ],
            ],
          ),
          const SizedBox(height: AtchaSpace.lg),
          Text(
            tip,
            textAlign: TextAlign.center,
            style: type.subhead.copyWith(color: colors.textSecondary),
          ),
        ],
      ),
    );
  }

  static IconData _glyph(AtchaFamily family) => switch (family) {
    AtchaFamily.predict => AtchaIcons.predict,
    AtchaFamily.whoMore => AtchaIcons.whoMore,
    AtchaFamily.wouldYouRather => AtchaIcons.wouldYouRather,
    AtchaFamily.thisOrThat => AtchaIcons.thisOrThat,
    AtchaFamily.whatWouldYouDo => AtchaIcons.whatWouldYouDo,
    AtchaFamily.redGreen => AtchaIcons.redGreen,
    AtchaFamily.guess => AtchaIcons.guess,
    AtchaFamily.guides => AtchaIcons.guides,
  };
}

class _MiniStep extends StatelessWidget {
  const _MiniStep({required this.card, required this.caption});

  final Widget card;
  final String caption;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      card,
      const SizedBox(height: AtchaSpace.sm),
      Text(
        caption,
        textAlign: TextAlign.center,
        style: context.type.caption.copyWith(color: context.colors.textPrimary),
      ),
    ],
  );
}

/// A tiny card in the round's grammar: ivory paper for you, rose for your
/// partner, each with its owner's mark.
class _MiniCard extends StatelessWidget {
  const _MiniCard({
    required this.role,
    required this.name,
    required this.glyph,
    required this.ink,
  });

  final AvatarRole role;
  final String name;
  final IconData glyph;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final mine = role == AvatarRole.you;
    return Transform.rotate(
      angle: mine ? -0.06 : 0.06,
      child: Container(
        width: 64,
        height: 84,
        decoration: BoxDecoration(
          borderRadius: AtchaRadius.smAll,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: mine
                ? [colors.paperHighlight, colors.paper]
                : [colors.roseLight, colors.roseFill],
          ),
          boxShadow: colors.paperShadow,
        ),
        child: HeroScope(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Avatar(initial: name, role: role, size: 30),
              const SizedBox(height: AtchaSpace.sm),
              Icon(
                glyph,
                size: AtchaIcons.sizeSmall,
                color: mine ? colors.onPaperTertiary : colors.wine700,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A topic: its object, its name and size. Chosen it turns to paper; a
/// premium topic a free couple can see stays visible with a quiet lock and
/// leads to the paywall, never to a dead end.
class _PackTile extends StatelessWidget {
  const _PackTile({
    required this.title,
    required this.detail,
    required this.selected,
    required this.ink,
    required this.onPressed,
    this.object,
    this.locked = false,
  });

  final String title;
  final String detail;
  final bool selected;
  final Color ink;
  final VoidCallback onPressed;
  final AtchaObject? object;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final motion = context.motion;
    return AtchaPressable(
      onPressed: onPressed,
      selected: locked ? null : selected,
      inMutuallyExclusiveGroup: !locked,
      selectionHaptic: !locked,
      semanticLabel: '$title. $detail',
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.lgAll,
      builder: (context, state) => AnimatedContainer(
        duration: motion.slow,
        curve: motion.snapCurve,
        constraints: const BoxConstraints(minHeight: 148),
        padding: const EdgeInsets.all(AtchaSpace.lg),
        decoration: BoxDecoration(
          borderRadius: AtchaRadius.lgAll,
          gradient: selected
              ? LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [colors.paperHighlight, colors.paper],
                )
              : null,
          color: selected
              ? null
              : colors.textPrimary.withValues(
                  alpha: state.highlighted ? 0.09 : 0.05,
                ),
          border: Border.all(
            color: selected ? colors.paperBorder : colors.borderSubtle,
          ),
          boxShadow: selected ? colors.paperShadow : null,
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Opacity(
              opacity: locked ? 0.55 : 1,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (object != null)
                    ArtObject(
                      object!,
                      size: 52,
                      glow: false,
                      shadow: false,
                      objectScale: 0.82,
                    )
                  else
                    SizedBox(
                      height: 52,
                      child: Icon(
                        AtchaIcons.shuffle,
                        size: AtchaIcons.sizeFeature,
                        color: selected ? colors.wine700 : ink,
                      ),
                    ),
                  const SizedBox(height: AtchaSpace.lg),
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: type.bodyStrong.copyWith(
                      color: selected ? colors.onPaper : colors.textPrimary,
                    ),
                  ),
                  Text(
                    detail,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: type.caption.copyWith(
                      color: selected
                          ? colors.onPaperSecondary
                          : colors.textTertiary,
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: 0,
              right: 0,
              child: locked
                  ? Icon(
                      AtchaIcons.lock,
                      size: AtchaIcons.sizeSmall,
                      color: colors.champagne,
                    )
                  : AnimatedScale(
                      duration: motion.slow,
                      curve: motion.snapCurve,
                      scale: selected ? 1 : 0,
                      child: Icon(
                        AtchaIcons.checkFill,
                        size: AtchaIcons.size,
                        color: colors.wine700,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
