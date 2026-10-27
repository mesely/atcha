import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../../app/router.dart';
import '../../../../core/supabase/failure.dart';
import '../../../../core/time/clock.dart';
import '../../../../design/art/art.dart';
import '../../../../design/design.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/pack_catalog.dart';
import '../../domain/suggestion_reasons.dart';
import '../../domain/topic_bond.dart';
import '../play_format.dart';
import 'atolye_looks.dart';
import 'explore_time_chips.dart';
import 'game_start.dart';
import 'paper_bits.dart';
import 'theme_providers.dart';
import 'topic_tiles.dart';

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
  return l10n.bondRemaining(bond.remaining);
}

/// Keşfet's "Sıradaki adım" (the board's `kesfet-top`): a taped paper with
/// the topic's stage on its left (the pair in its place, under an arch), the
/// topic's name, the stars of the couple's bond and what is left to the next
/// one, one tap to play it, and two quiet links: why this, and less of it.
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

  /// Topics you asked to see less of, for as long as the page is open.
  final _less = <String>{};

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
    final time = ref.watch(exploreTimeProvider);
    final after = _after ?? widget.after;
    final fresh = [
      for (final p in packs)
        if (!_less.contains(p.id)) p,
    ];
    final suggestion = suggestBond(
      packs: fresh.isEmpty ? packs : fresh,
      together: together,
      now: ref.watch(clockProvider)(),
      after: after,
      nudge: _nudge,
      time: time,
    );
    if (suggestion == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final at = context.at;
    final topic = localized(context, suggestion.pack.title);
    final stage = bondStageName(l10n, suggestion.bond.stage);
    final game = localized(context, suggestion.game.title);
    final count = suggestion.game.roundSize;
    final look = topicLook(suggestion.pack.id);
    final lead = after == null
        ? null
        : packs.where((p) => p.id == after).firstOrNull;
    void another() => setState(() {
      _less.add(suggestion.pack.id);
      _nudge++;
      _after = null;
    });

    final card = LayoutBuilder(
      builder: (context, c) {
        // Large text or a narrow window: the words take the card, and the
        // stage (art) yields.
        final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
        final staged = c.maxWidth >= 330 && scale <= 1.3;
        final texts = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              topic,
              style: AtType.h3.copyWith(height: 29 / 25, color: at.ink),
              textScaler: AtchaType.displayScaler(context),
            ),
            const SizedBox(height: 10),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: [
                StarRow(
                  suggestion.bond.stage.index + 1,
                  size: 14,
                  onPaper: true,
                ),
                Text(stage, style: AtType.cap.copyWith(color: at.ink2)),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              bondNextText(l10n, suggestion.bond),
              style: AtType.small.copyWith(color: at.ink2),
            ),
            const SizedBox(height: 16),
            AtButton(
              key: const ValueKey('bond-play'),
              label: l10n.bondPlayNow,
              semanticLabel:
                  '${l10n.bondPlayNow}. ${l10n.bondPlaying(game, count)}',
              small: true,
              onPressed: _busy ? null : () => _play(suggestion),
            ),
          ],
        );
        final links = Padding(
          padding: const EdgeInsets.fromLTRB(22, 0, 22, 2),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AtIcon(AtIcons.info, size: 16, color: at.ink2),
                  const SizedBox(width: 6),
                  AtLink(
                    l10n.bondWhy,
                    key: const ValueKey('bond-why'),
                    onPaper: true,
                    onPressed: () => showBondWhy(
                      context,
                      suggestion: suggestion,
                      after: lead,
                      onAnother: _busy ? null : another,
                    ),
                  ),
                ],
              ),
              AtLink(
                l10n.bondLess,
                key: const ValueKey('bond-another'),
                onPaper: true,
                onPressed: _busy ? null : another,
              ),
            ],
          ),
        );
        return Semantics(
          container: true,
          child: AtPaper(
            padding: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (staged)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 18, 0, 18),
                        child: AtStage(
                          arch: true,
                          radius: 18,
                          width: 128,
                          height: 200,
                          wall: at.hue(AtHue.cini).felt,
                          floor: const Color(0x33000000),
                          sceneHeightFactor: .92,
                          sceneBottomFactor: .04,
                          scene: SizedBox.expand(
                            child: Image.asset(
                              look.scene.asset,
                              fit: BoxFit.contain,
                              gaplessPlayback: true,
                              excludeFromSemantics: true,
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(18, 22, 20, 6),
                          child: texts,
                        ),
                      ),
                    ],
                  )
                else
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 22, 22, 6),
                    child: texts,
                  ),
                links,
              ],
            ),
          ),
        );
      },
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AtEyebrow(l10n.bondHeroEyebrow),
        const SizedBox(height: 12),
        card,
      ],
    );
  }
}

/// "Neden bu?" (the board's `neden`): a paper sheet that says, in two or
/// three short lines, what the suggestion rests on: only what you did in
/// Atcha (see [explainSuggestion]). [after] is the topic just played, when
/// there is one; [onAnother] (null: not offered) asks for less of this topic
/// and closes.
Future<void> showBondWhy(
  BuildContext context, {
  required BondSuggestion suggestion,
  required VoidCallback? onAnother,
  ThemePack? after,
}) {
  final reasons = explainSuggestion(suggestion, after: after);
  return showPaperSheet<void>(
    context,
    sheetKey: const ValueKey('bond-why-sheet'),
    builder: (sheet) => BondWhyBody(
      reasons: reasons,
      onAnother: onAnother == null
          ? null
          : () {
              Navigator.of(sheet).pop();
              onAnother();
            },
    ),
  );
}

/// The content of the "Neden bu?" sheet: the title with its
/// italic word and the pair beside it, the sentence, the reasons as icon-tile
/// rows, "Anladım" and "Daha az göster".
class BondWhyBody extends StatelessWidget {
  const BondWhyBody({super.key, required this.reasons, this.onAnother});

  final List<SuggestionReason> reasons;
  final VoidCallback? onAnother;

  (String, String) _words(BuildContext context, SuggestionReason r) {
    final l10n = context.l10n;
    return switch (r.signal) {
      SuggestionSignal.kin => (
        l10n.bondWhyKinTitle(
          r.topic == null ? '' : localized(context, r.topic!.title),
        ),
        l10n.bondWhyKinDetail,
      ),
      SuggestionSignal.nearNext => (
        l10n.bondWhyNearTitle,
        l10n.bondRemaining(r.remaining),
      ),
      SuggestionSignal.started => (
        l10n.bondWhyStartedTitle,
        l10n.bondWhyStartedDetail(bondStageName(l10n, r.stage!)),
      ),
      SuggestionSignal.fresh => (
        l10n.bondWhyFreshTitle,
        l10n.bondWhyFreshDetail,
      ),
      SuggestionSignal.deepest => (
        l10n.bondWhyDeepestTitle,
        l10n.bondWhyDeepestDetail,
      ),
      SuggestionSignal.variety => (
        l10n.bondWhyVarietyTitle,
        l10n.bondWhyVarietyDetail,
      ),
      SuggestionSignal.fitsTime => (
        l10n.bondWhyTimeTitle,
        l10n.bondWhyTimeDetail(r.minutes),
      ),
    };
  }

  static (String, AtHue) _tile(SuggestionSignal s) => switch (s) {
    SuggestionSignal.kin => (AtIcons.link, AtHue.cini),
    SuggestionSignal.nearNext => (AtIcons.star, AtHue.saffron),
    SuggestionSignal.started => (AtIcons.book, AtHue.kraft),
    SuggestionSignal.fresh => (AtIcons.sprout, AtHue.sage),
    SuggestionSignal.deepest => (AtIcons.heart, AtHue.nar),
    SuggestionSignal.variety => (AtIcons.shuffle, AtHue.lav),
    SuggestionSignal.fitsTime => (AtIcons.clock, AtHue.cini),
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AtEyebrow(l10n.bondWhy, onPaper: true),
                  const SizedBox(height: 6),
                  Semantics(
                    header: true,
                    child: Text.rich(
                      atRich(
                        l10n.bondWhySheetTitle,
                        AtType.h3.copyWith(
                          fontSize: 28,
                          height: 33 / 28,
                          color: at.ink,
                        ),
                      ),
                      textScaler: AtchaType.displayScaler(context),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            const LoveFigure(AtchaLove.point, height: 96, settle: false),
          ],
        ),
        const SizedBox(height: 8),
        Text(l10n.bondWhyLead, style: AtType.small.copyWith(color: at.ink2)),
        const SizedBox(height: 8),
        for (final r in reasons)
          _ReasonRow(
            icon: _tile(r.signal).$1,
            hue: _tile(r.signal).$2,
            title: _words(context, r).$1,
            detail: _words(context, r).$2,
          ),
        const SizedBox(height: 20),
        AtButton(
          key: const ValueKey('bond-why-close'),
          label: l10n.bondWhyClose,
          onPressed: () => Navigator.of(context).pop(),
        ),
        if (onAnother != null) ...[
          const SizedBox(height: 4),
          Center(
            child: AtLink(
              l10n.bondLess,
              key: const ValueKey('bond-why-another'),
              onPaper: true,
              onPressed: onAnother,
            ),
          ),
        ],
      ],
    );
  }
}

class _ReasonRow extends StatelessWidget {
  const _ReasonRow({
    required this.icon,
    required this.hue,
    required this.title,
    required this.detail,
  });

  final String icon;
  final AtHue hue;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return Semantics(
      container: true,
      child: DashedRuleBelow(
        color: at.ink.withValues(alpha: .14),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              AtTile(hue: hue, icon: icon, size: 40, radius: 13),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AtType.rowTitle.copyWith(
                        fontSize: 14,
                        color: at.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(detail, style: AtType.cap.copyWith(color: at.ink2)),
                  ],
                ),
              ),
            ],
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
      now: ref.watch(clockProvider)(),
      after: widget.after,
      excluding: widget.after,
      time: ref.watch(exploreTimeProvider),
    );
    if (s == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final at = context.at;
    final topic = localized(context, s.pack.title);
    return AtFelt(
      key: const ValueKey('next-bond'),
      flat: true,
      radius: 18,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          TopicMedal(s.pack.id, size: 52),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AtEyebrow(l10n.bondKeepGoing),
                const SizedBox(height: 2),
                Text(
                  l10n.bondNextTopic(topic),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AtType.rowTitle.copyWith(color: at.ivory),
                ),
                const SizedBox(height: 2),
                Text(
                  bondNextText(l10n, s.bond),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AtType.cap.copyWith(color: at.ivory3),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          AtIconButton(
            AtIcons.forward,
            key: const ValueKey('next-bond-play'),
            semanticLabel: l10n.bondPlayNow,
            onPressed: _busy ? null : () => _play(s),
          ),
        ],
      ),
    );
  }
}

/// A topic's bond on its own page (the board's `konu` panel): the five stages
/// as five stars, each with its name (the one you are in is lit and bright),
/// and a line that says the stars are not a grade. At large text the names
/// would not fit five across, so the panel falls back to the stars and the
/// stage you are in.
class BondSummary extends ConsumerWidget {
  const BondSummary({super.key, required this.pack});

  final ThemePack pack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final together = ref.watch(topicBondsProvider).value?[pack.id] ?? 0;
    final bond = TopicBond(together: together, total: pack.questionCount);
    final l10n = context.l10n;
    final at = context.at;
    final lit = litStars(bond);
    final spelled = MediaQuery.textScalerOf(context).scale(11) <= 14;
    final saffron = at.hue(AtHue.saffron).deep;
    Widget star(int i) => AtIcon(
      AtIcons.star,
      size: 22,
      color: i < lit ? saffron : at.ivory.withValues(alpha: .3),
    );
    final stages = [for (final s in BondStage.values) bondStageName(l10n, s)];
    return Semantics(
      container: true,
      label:
          '${l10n.bondStageLine(bondStageName(l10n, bond.stage))}. '
          '${bondNextText(l10n, bond)}',
      excludeSemantics: true,
      child: AtFelt(
        key: const ValueKey('bond-summary'),
        flat: true,
        radius: 20,
        padding: const EdgeInsets.fromLTRB(8, 14, 8, 12),
        child: Column(
          children: [
            if (spelled)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final stage in BondStage.values)
                    Expanded(
                      child: Column(
                        children: [
                          star(stage.index),
                          const SizedBox(height: 6),
                          Text(
                            stages[stage.index],
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AtType.cap.copyWith(
                              color: stage == bond.stage ? at.ivory : at.ivory3,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              )
            else ...[
              StarRow(lit, size: 20),
              const SizedBox(height: 8),
              Text(
                l10n.bondStageLine(bondStageName(l10n, bond.stage)),
                textAlign: TextAlign.center,
                style: AtType.small.copyWith(
                  color: at.ivory,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 10),
            Text(
              l10n.bondStarsCaption,
              textAlign: TextAlign.center,
              style: AtType.cap.copyWith(color: at.ivory2),
            ),
          ],
        ),
      ),
    );
  }
}
