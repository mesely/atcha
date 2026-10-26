import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../../app/router.dart';
import '../../../../core/supabase/failure.dart';
import '../../../../core/text/tr_case.dart';
import '../../../../design/art/art.dart';
import '../../../../design/design.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/pack_catalog.dart';
import '../../domain/topic_bond.dart';
import '../play_format.dart';
import 'game_start.dart';
import 'theme_providers.dart';

/// The name of a bond stage, in the reader's language.
String bondStageName(AppLocalizations l10n, BondStage stage) => switch (stage) {
  BondStage.curiosity => l10n.bondStageCuriosity,
  BondStage.closeness => l10n.bondStageCloseness,
  BondStage.trust => l10n.bondStageTrust,
  BondStage.secureBase => l10n.bondStageSecureBase,
  BondStage.deepBond => l10n.bondStageDeepBond,
};

/// What is left to the next stage, said to invite one more round; at the
/// deepest stage, what you have reached.
String bondNextText(AppLocalizations l10n, TopicBond bond) {
  final next = bond.nextStage;
  if (next == null) return l10n.bondDeepest;
  return l10n.bondNextLine(bond.remaining, bondStageName(l10n, next));
}

/// Five stars, one per stage: the ones you have reached are lit (a topic you
/// have only begun has one), and the next one fills as it gets closer.
class BondStars extends StatelessWidget {
  const BondStars({
    super.key,
    required this.bond,
    required this.color,
    this.size = 14,
    this.onPaper = false,
  });

  final TopicBond bond;
  final Color color;
  final double size;
  final bool onPaper;

  @override
  Widget build(BuildContext context) {
    final off = (onPaper ? context.colors.onPaper : context.colors.textPrimary)
        .withValues(alpha: 0.28);
    final reached = bond.stage.index;
    return ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < BondStage.values.length; i++)
            Padding(
              padding: EdgeInsets.only(left: i == 0 ? 0 : size * 0.12),
              child: Icon(
                i <= reached ? AtchaIcons.starFill : AtchaIcons.star,
                size: size,
                color: i <= reached
                    ? color
                    : i == reached + 1
                    ? Color.lerp(off, color, bond.progress * 0.85)
                    : off,
              ),
            ),
        ],
      ),
    );
  }
}

/// Keşfet's first card: one topic to go on with, where you are in it, and one
/// tap to play it. After a round the next suggestion is a kindred topic; the
/// second button suggests another one at once.
class BondHero extends ConsumerStatefulWidget {
  const BondHero({super.key, required this.locked, this.after});

  /// The free plan is used up or Keşfet is locked: the button leads to Plus.
  final bool locked;

  /// The topic just played (tests start from it).
  final String? after;

  @override
  ConsumerState<BondHero> createState() => _BondHeroState();
}

class _BondHeroState extends ConsumerState<BondHero> {
  int _nudge = 0;
  String? _after;
  bool _busy = false;
  String _clientId = const Uuid().v4();

  Future<void> _play(BondSuggestion s) async {
    if (widget.locked) {
      unawaited(context.push(Routes.premium(source: 'explore_hero')));
      return;
    }
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final id = await startRound(
        ref,
        gameId: s.game.id,
        packId: s.pack.id,
        clientId: _clientId,
      );
      _clientId = const Uuid().v4();
      if (!mounted) return;
      // When you come back, the next suggestion is a kindred topic and the
      // stages have moved.
      setState(() {
        _after = s.pack.id;
        _nudge = 0;
      });
      await context.push(Routes.session(id));
      ref.invalidate(topicBondsProvider);
    } on Object catch (e) {
      if (!mounted) return;
      final failure = mapError(e);
      if (isPlanRefusal(failure)) {
        unawaited(context.push(Routes.premium(source: 'game_limit')));
      } else {
        Toast.show(
          context,
          failure.message(context.l10n),
          kind: ToastKind.error,
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final packs = ref.watch(packCatalogProvider).value?.packs ?? const [];
    final together = ref.watch(topicBondsProvider).value ?? const {};
    final suggestion = suggestBond(
      packs: packs,
      together: together,
      now: DateTime.now(),
      after: _after ?? widget.after,
      nudge: _nudge,
    );
    if (suggestion == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final tone = colors.hue(AtchaHue.talk);
    final topic = localized(context, suggestion.pack.title);
    final stage = bondStageName(l10n, suggestion.bond.stage);
    final game = localized(context, suggestion.game.title);
    final count = suggestion.game.roundSize;
    return LovePerch(
      love: pickLove(LoveSpot.explore, loveClock()),
      card: Semantics(
        container: true,
        child: PaperCard(
          hue: AtchaHue.talk,
          borderRadius: AtchaRadius.xlAll,
          child: Builder(
            builder: (context) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  localUpper(context, l10n.bondHeroEyebrow),
                  style: type.overline.copyWith(color: tone.deepInk),
                ),
                const SizedBox(height: AtchaSpace.md),
                Row(
                  children: [
                    TopicMedal(suggestion.pack.id, size: 60),
                    const SizedBox(width: AtchaSpace.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            topic,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: type.moment.copyWith(
                              fontSize: 24,
                              height: 1.12,
                              color: colors.onPaper,
                            ),
                          ),
                          const SizedBox(height: AtchaSpace.xs),
                          Row(
                            children: [
                              BondStars(
                                bond: suggestion.bond,
                                color: tone.deepInk,
                                onPaper: true,
                              ),
                              const SizedBox(width: AtchaSpace.sm),
                              Flexible(
                                child: Text(
                                  l10n.bondStageLine(stage),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: type.footnote.copyWith(
                                    color: colors.onPaperSecondary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AtchaSpace.md),
                Text(
                  bondNextText(l10n, suggestion.bond),
                  style: type.callout.copyWith(color: colors.onPaper),
                ),
                const SizedBox(height: AtchaSpace.xxs),
                Text(
                  l10n.bondTopicPrompt(topic),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: type.footnote.copyWith(color: colors.onPaperSecondary),
                ),
                const SizedBox(height: AtchaSpace.md),
                Text(
                  l10n.bondPlaying(game, count),
                  style: type.caption.copyWith(
                    color: tone.deepInk,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AtchaSpace.sm),
                Row(
                  children: [
                    Expanded(
                      child: AtchaButton.primary(
                        key: const ValueKey('bond-play'),
                        label: l10n.bondPlayNow,
                        trailingIcon: AtchaIcons.forward,
                        loading: _busy,
                        onPressed: () => _play(suggestion),
                      ),
                    ),
                    const SizedBox(width: AtchaSpace.sm),
                    AtchaIconButton(
                      key: const ValueKey('bond-another'),
                      icon: AtchaIcons.shuffle,
                      semanticLabel: l10n.bondAnother,
                      onPressed: _busy
                          ? null
                          : () => setState(() {
                              _nudge++;
                              _after = null;
                            }),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Under a result: the next step, one tap to play it (a kindred topic of the
/// one just played), so one round leads to the next.
class NextBondCard extends ConsumerStatefulWidget {
  const NextBondCard({super.key, required this.after});

  /// The topic just played.
  final String after;

  @override
  ConsumerState<NextBondCard> createState() => _NextBondCardState();
}

class _NextBondCardState extends ConsumerState<NextBondCard> {
  bool _busy = false;
  String _clientId = const Uuid().v4();

  Future<void> _play(BondSuggestion s) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final id = await startRound(
        ref,
        gameId: s.game.id,
        packId: s.pack.id,
        clientId: _clientId,
      );
      _clientId = const Uuid().v4();
      if (!mounted) return;
      ref.invalidate(topicBondsProvider);
      context.pushReplacement(Routes.session(id));
    } on Object catch (e) {
      if (!mounted) return;
      final failure = mapError(e);
      if (isPlanRefusal(failure)) {
        unawaited(context.push(Routes.premium(source: 'game_limit')));
      } else {
        Toast.show(
          context,
          failure.message(context.l10n),
          kind: ToastKind.error,
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final packs = ref.watch(packCatalogProvider).value?.packs ?? const [];
    final together = ref.watch(topicBondsProvider).value ?? const {};
    final s = suggestBond(
      packs: packs,
      together: together,
      now: DateTime.now(),
      after: widget.after,
      excluding: widget.after,
    );
    if (s == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final topic = localized(context, s.pack.title);
    return GlassSurface(
      key: const ValueKey('next-bond'),
      padding: const EdgeInsets.all(AtchaSpace.md),
      child: Row(
        children: [
          TopicMedal(s.pack.id, size: 56),
          const SizedBox(width: AtchaSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.bondKeepGoing,
                  style: type.overline.copyWith(color: colors.textTertiary),
                ),
                const SizedBox(height: AtchaSpace.xxs),
                Text(
                  l10n.bondNextTopic(topic),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: type.headline.copyWith(color: colors.textPrimary),
                ),
                const SizedBox(height: AtchaSpace.xxs),
                Text(
                  bondNextText(l10n, s.bond),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: type.footnote.copyWith(color: colors.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(width: AtchaSpace.sm),
          AtchaIconButton(
            key: const ValueKey('next-bond-play'),
            icon: AtchaIcons.forward,
            semanticLabel: l10n.bondPlayNow,
            style: AtchaIconButtonStyle.glass,
            onPressed: _busy ? null : () => _play(s),
          ),
        ],
      ),
    );
  }
}

/// A topic's bond, in words: its stage, the pips, what is left to the next one.
/// On the topic page.
class BondSummary extends ConsumerWidget {
  const BondSummary({super.key, required this.pack});

  final ThemePack pack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final together = ref.watch(topicBondsProvider).value?[pack.id] ?? 0;
    final bond = TopicBond(together: together, total: pack.questionCount);
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    return Column(
      key: const ValueKey('bond-summary'),
      children: [
        BondStars(bond: bond, color: colors.hue(AtchaHue.talk).ink, size: 20),
        const SizedBox(height: AtchaSpace.sm),
        Text(
          l10n.bondStageLine(bondStageName(l10n, bond.stage)),
          textAlign: TextAlign.center,
          style: type.subhead.copyWith(
            color: colors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AtchaSpace.xxs),
        Text(
          bondNextText(l10n, bond),
          textAlign: TextAlign.center,
          style: type.footnote.copyWith(color: colors.textSecondary),
        ),
      ],
    );
  }
}
