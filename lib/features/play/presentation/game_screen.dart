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
import '../../session/presentation/avatar_providers.dart';
import '../../session/presentation/session_controller.dart';
import '../data/play_repository.dart';
import '../domain/play_catalog.dart';
import 'hub/explore_blocks.dart';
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
    final ourQuiz = widget.gameTypeId == 'bizim_quiz';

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
            // The shape of the page: the two of you, the name, the promise,
            // the three steps of a round.
            Skeleton(
              child: Column(
                children: [
                  const SkeletonBox(
                    width: 110,
                    height: 190,
                    radius: AtchaRadius.xlAll,
                  ),
                  const SizedBox(height: AtchaSpace.lg),
                  const SkeletonBox(width: 140, height: 12),
                  const SizedBox(height: AtchaSpace.md),
                  const SkeletonBox(width: 260, height: 32),
                  const SizedBox(height: AtchaSpace.md),
                  const SkeletonBox(width: 220, height: 14),
                  const SizedBox(height: AtchaSpace.x2l),
                  Row(
                    children: [
                      for (var i = 0; i < 3; i++) ...[
                        if (i > 0) const SizedBox(width: AtchaSpace.lg),
                        const Expanded(
                          child: Column(
                            children: [
                              SkeletonBox(width: 64, height: 84),
                              SizedBox(height: AtchaSpace.sm),
                              SkeletonBox(width: 56, height: 12),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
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
              label: ourQuiz
                  ? (context.l10n.gameStartOurQuiz)
                  : chosen == null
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
        // The hero: the two of you, playing this game; then its name and promise.
        Center(
          child: LoveFigure(
            loveForGame(game.id),
            height: loveForGame(game.id).rests ? 150 : 204,
            settle: false,
          ).atchaEntrance(),
        ),
        const SizedBox(height: AtchaSpace.md),
        Text(
          localUpper(
            context,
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
            style: type.pageTitle.copyWith(color: colors.textPrimary),
            textScaler: AtchaType.displayScaler(context),
          ),
        ),
        const SizedBox(height: AtchaSpace.sm),
        Text(
          localized(context, game.subtitle),
          textAlign: TextAlign.center,
          style: type.callout.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: AtchaSpace.xl),
        _HowItWorks(
          look: look,
          myName: me.isEmpty ? l10n.you : me,
          partnerName: partnerName,
        ),
        // Bizim Quizimiz is made of the couple's own answers: no topic.
        if (!ourQuiz) ...[
          const SizedBox(height: AtchaSpace.xl),
          AtchaListTile(
            title: l10n.gameThemeOptional,
            value: chosen == null
                ? l10n.gamePackMixed
                : localized(context, chosen.title),
            onPressed: () => setState(() => _themesOpen = !_themesOpen),
          ),
          if (_themesOpen) ...[
            const SizedBox(height: AtchaSpace.md),
            LayoutBuilder(
              builder: (context, c) => BalancedGrid(
                columns: TopicMedalGrid.columnsFor(context, c.maxWidth),
                minTileWidth: 72,
                runSpacing: AtchaSpace.lg,
                evenRows: true,
                partialRow: PartialRow.center,
                children: [
                  if (open.length > 1)
                    _PackTile(
                      title: l10n.gamePackMixed,
                      selected: selected == null,
                      onPressed: () => setState(() => _pack = null),
                    ),
                  for (final pack in game.packs)
                    _PackTile(
                      title: localized(context, pack.title),
                      topicId: pack.id,
                      locked: pack.locked,
                      selected:
                          !pack.locked &&
                          (selected == pack.id ||
                              (open.length == 1 && selected == null)),
                      onPressed: pack.locked
                          ? () => context.push(Routes.premium(source: 'pack'))
                          : () => setState(() => _pack = pack.id),
                    ),
                ],
              ),
            ),
          ],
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
/// reveal. One line under it says what makes this family different.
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
    final answers =
        look.grammar == RoundGrammar.predict ||
        look.grammar == RoundGrammar.scenario ||
        look.grammar == RoundGrammar.guess;
    final you = _MiniStep(
      card: _MiniCard(
        role: AvatarRole.you,
        name: myName,
        glyph: _glyph(look.family),
        ink: ink,
      ),
      caption: answers ? l10n.introStepYouAnswer : l10n.introStepYouPick,
    );
    final partner = _MiniStep(
      card: _MiniCard(
        role: AvatarRole.partner,
        name: partnerName,
        glyph: _glyph(look.family),
        ink: ink,
      ),
      caption: l10n.introStepThenPartner(partnerName),
    );
    final reveal = _MiniStep(
      card: const SizedBox(
        height: 84,
        child: Center(child: AtchaMotif(size: 44)),
      ),
      caption: l10n.introStepReveal,
    );
    final steps = [you, partner, reveal];
    // How Alike Are We? already says it in its own line above.
    final tip = switch (look.grammar) {
      RoundGrammar.predict => null,
      RoundGrammar.scenario || RoundGrammar.guess => l10n.introSideBySide,
      RoundGrammar.wouldYouRather => l10n.introSecret,
      RoundGrammar.thisOrThat => l10n.introTot1,
      RoundGrammar.whoMore => l10n.introWho2,
      RoundGrammar.flags => l10n.introFlags2,
    };

    return Semantics(
      container: true,
      label:
          '${l10n.introHowTitle}. ${steps.map((s) => s.caption).join(', ')}.${tip == null ? '' : ' $tip'}',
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
          if (tip != null) ...[
            const SizedBox(height: AtchaSpace.lg),
            Text(
              tip,
              textAlign: TextAlign.center,
              style: type.subhead.copyWith(color: colors.textSecondary),
            ),
          ],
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
    return Container(
      width: 64,
      height: 84,
      decoration: BoxDecoration(
        borderRadius: AtchaRadius.smAll,
        color: mine ? colors.paper : colors.roseFill,
      ),
      child: HeroScope(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SessionAvatar(initial: name, role: role, size: 30),
            const SizedBox(height: AtchaSpace.sm),
            Icon(
              glyph,
              size: AtchaIcons.sizeSmall,
              color: mine ? colors.onPaperTertiary : colors.wine700,
            ),
          ],
        ),
      ),
    );
  }
}

/// A topic to play: the pair's medallion in the topic's hue and its name.
/// Chosen it wears a solid ring and a check; a premium topic a free couple
/// can see stays visible with a quiet lock and leads to the paywall, never
/// to a dead end. "Karışık" is a plain disc with a shuffle mark.
class _PackTile extends StatelessWidget {
  const _PackTile({
    required this.title,
    required this.selected,
    required this.onPressed,
    this.topicId,
    this.locked = false,
  });

  final String title;
  final bool selected;
  final VoidCallback onPressed;
  final String? topicId;
  final bool locked;

  static const _medal = 72.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final motion = context.motion;
    final mixed = topicId == null;
    final tone = colors.hue(AtchaHue.play);
    return AtchaPressable(
      onPressed: onPressed,
      selected: locked ? null : selected,
      inMutuallyExclusiveGroup: !locked,
      selectionHaptic: !locked,
      semanticLabel: locked
          ? '$title. ${context.l10n.gamePackLockedHint}'
          : title,
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.lgAll,
      pressScale: motion.pressScaleSubtle,
      builder: (context, state) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              if (mixed)
                AnimatedContainer(
                  duration: motion.fast,
                  curve: motion.curve,
                  width: _medal,
                  height: _medal,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: tone.tint,
                    border: Border.all(
                      color: selected
                          ? tone.ink
                          : tone.ink.withValues(alpha: 0.6),
                      width: selected ? 3 : 1.5,
                    ),
                  ),
                  child: Icon(
                    AtchaIcons.shuffle,
                    size: AtchaIcons.sizeFeature,
                    color: tone.ink,
                  ),
                )
              else
                TopicMedal(topicId!, size: _medal, selected: selected),
              if (locked)
                const Positioned(right: -2, top: -2, child: LockDot())
              else
                Positioned(
                  right: -2,
                  bottom: -2,
                  child: AnimatedScale(
                    duration: motion.slow,
                    curve: motion.snapCurve,
                    scale: selected ? 1 : 0,
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: colors.selectedFill,
                      ),
                      child: Icon(
                        AtchaIcons.checkFill,
                        size: 14,
                        color: colors.onSelected,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AtchaSpace.sm),
          Text(
            title,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: type.footnote.copyWith(
              color: locked ? colors.textSecondary : colors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
