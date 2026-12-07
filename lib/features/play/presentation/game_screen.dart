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
import '../../../l10n/generated/app_localizations.dart';
import '../../question/presentation/widgets/session_faces.dart';
import '../../session/presentation/session_controller.dart';
import '../data/play_repository.dart';
import '../domain/play_catalog.dart';
import 'hub/atolye_looks.dart';
import 'hub/play_visuals.dart' show LockDot;
import 'hub/topic_tiles.dart';
import 'play_format.dart';
import 'play_providers.dart';
import 'widgets/rounds/round_look.dart';

/// One game family: how it works and "Başla", with a topic as an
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
    final at = context.at;

    if (data == null) {
      return AtPage(
        children: [
          if (catalog.hasError && !catalog.isLoading)
            ErrorState(
              title: l10n.playLoadErrorTitle,
              message: mapError(catalog.error!).message(l10n),
              onRetry: () => ref.invalidate(playCatalogProvider),
            )
          else
            // The shape of the page: the pair's place, the name, the promise,
            // the three steps of a round.
            Skeleton(
              child: Column(
                children: [
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 52),
                    child: SkeletonBox(
                      height: 230,
                      radius: BorderRadius.vertical(
                        top: Radius.circular(999),
                        bottom: Radius.circular(22),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const SkeletonBox(width: 120, height: 12),
                  const SizedBox(height: 12),
                  const SkeletonBox(width: 250, height: 32),
                  const SizedBox(height: 12),
                  const SkeletonBox(width: 220, height: 14),
                  const SizedBox(height: 32),
                  Row(
                    children: [
                      for (var i = 0; i < 3; i++) ...[
                        if (i > 0) const SizedBox(width: 18),
                        const Expanded(
                          child: Column(
                            children: [
                              SkeletonBox(
                                width: 72,
                                height: 88,
                                radius: BorderRadius.all(Radius.circular(16)),
                              ),
                              SizedBox(height: 10),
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
      return AtPage(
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
    final connected = session?.isConnected ?? false;
    final look = RoundLook.of(game.id, mode: game.mode);
    final tone = at.hue(look.hue);
    final open = game.openPacks;
    final selected = _pack == null || open.any((p) => p.id == _pack)
        ? _pack
        : null;
    final chosen = selected == null
        ? (open.length == 1 ? open.single : null)
        : open.firstWhere((p) => p.id == selected);
    final failure = _failure;
    final blocked = failure == null ? null : _actionFor(failure);
    final love = loveForGame(game.id);

    return AtPage(
      notice: failure?.message(l10n),
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // A refusal with a way forward (the free rounds are used up, a
          // partner is needed): that way is the action; starting again
          // could only be refused again.
          if (blocked != null)
            AtButton(
              label: blocked.$1,
              kind: AtButtonKind.canvas,
              onPressed: blocked.$2,
            )
          else if (!connected)
            AtButton(
              label: l10n.gameInviteAction,
              kind: AtButtonKind.canvas,
              onPressed: () => context.push(Routes.connect),
            )
          else ...[
            AtButton(
              label: ourQuiz
                  ? l10n.gameStartOurQuiz
                  : chosen == null
                  ? l10n.gameStartMixed
                  : l10n.gameStartWithTheme(localized(context, chosen.title)),
              kind: AtButtonKind.canvas,
              onPressed: game.playable && !_starting
                  ? () => _start(game)
                  : null,
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SessionAvPair(size: 22),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    l10n.introWithPartner(partnerName),
                    style: AtType.cap.copyWith(color: at.ivory2),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
      children: [
        // The pair, in the place this game plays them (the board's `konu`).
        Padding(
          padding: const EdgeInsets.fromLTRB(52, 2, 52, 0),
          child: AtStage(
            arch: true,
            height: 236,
            // A step lighter than the felt, so the arch stands off the
            // page's plum instead of melting into it; one wall, with a soft
            // shade where the two of them stand.
            wall: Color.lerp(tone.felt, const Color(0xFFFFFFFF), .08),
            floor: const Color(0x52000000),
            softFloor: true,
            sceneHeightFactor: love.rests ? .72 : .92,
            scene: SizedBox.expand(
              child: Image.asset(
                love.asset,
                fit: BoxFit.contain,
                gaplessPlayback: true,
                excludeFromSemantics: true,
              ),
            ),
          ).atchaEntrance(),
        ),
        const SizedBox(height: 18),
        Center(
          child: AtEyebrow(playModeLabel(l10n, game.mode), color: tone.deep),
        ),
        const SizedBox(height: 6),
        Semantics(
          header: true,
          child: Text(
            localized(context, game.title),
            textAlign: TextAlign.center,
            style: AtType.h2.copyWith(color: at.ivory),
            textScaler: AtchaType.displayScaler(context),
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: _EvenLines(
              gameLine(l10n, game.id) ?? localized(context, game.subtitle),
              style: AtType.small.copyWith(color: at.ivory2),
            ),
          ),
        ),
        const SizedBox(height: 28),
        _HowItWorks(look: look, partnerName: partnerName),
        // Bizim Quizimiz is made of the couple's own answers: no topic.
        if (!ourQuiz) ...[
          const SizedBox(height: 14),
          AtRow(
            title: l10n.gameThemeOptional,
            meta: chosen == null
                ? l10n.gamePackMixed
                : localized(context, chosen.title),
            hue: AtHue.cini,
            icon: AtIcons.shuffle,
            divider: _themesOpen,
            trailing: AnimatedRotation(
              duration: context.motion.base,
              turns: _themesOpen ? .5 : 0,
              child: AtIcon(AtIcons.chevD, size: 22, color: at.ivory3),
            ),
            onPressed: () => setState(() => _themesOpen = !_themesOpen),
          ),
          if (_themesOpen) ...[
            const SizedBox(height: 22),
            LayoutBuilder(
              builder: (context, c) {
                final columns = TopicGrid.columnsFor(context, c.maxWidth);
                const gap = 14.0;
                // The tile of Keşfet's "Konular" (never wider), so a topic is
                // one size wherever it is chosen; a short last row starts at
                // the left, as in Konular.
                final fit = ((c.maxWidth - gap * (columns - 1)) / columns)
                    .floorToDouble();
                final big =
                    MediaQuery.textScalerOf(context).scale(12) / 12 >= 1.4;
                final cell = fit.clamp(
                  0.0,
                  big ? TopicShelf.tileLarge : TopicShelf.tile,
                );
                final lines = topicNameLines(context, [
                  l10n.gamePackMixed,
                  for (final p in game.packs) localized(context, p.title),
                ], cell);
                // The tiles keep their size; the row's spare room goes
                // between them, so a full row still spans the page.
                final spread = columns > 1
                    ? (c.maxWidth - cell * columns) / (columns - 1)
                    : gap;
                return Wrap(
                  spacing: spread.floorToDouble(),
                  runSpacing: 22,
                  children: [
                    if (open.length > 1)
                      _PackTile(
                        title: l10n.gamePackMixed,
                        width: cell,
                        lines: lines,
                        selected: selected == null,
                        onPressed: () => setState(() => _pack = null),
                      ),
                    for (final pack in game.packs)
                      _PackTile(
                        key: ValueKey('topic-${pack.id}'),
                        title: localized(context, pack.title),
                        topicId: pack.id,
                        width: cell,
                        lines: lines,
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
                );
              },
            ),
          ],
        ],
        // The free plan's line lives on Keşfet only; a refused start says
        // it again, with the way forward, when it matters.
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

/// What a family is, in a line, without counts (the catalog's own lines
/// open with "Beş soru"). Null for a family the app has no line for: the
/// catalog's line stands.
String? gameLine(AppLocalizations l10n, String gameId) => switch (gameId) {
  'predict' => l10n.gameLinePredict,
  'who_more' => l10n.gameLineWhoMore,
  'this_or_that' => l10n.gameLineThisOrThat,
  'would_you_rather' => l10n.gameLineWouldYouRather,
  'what_would_you_do' => l10n.gameLineWhatWouldYouDo,
  'hizli_tur' => l10n.gameLineHizliTur,
  'red_green' => l10n.gameLineRedGreen,
  'bize_gore' => l10n.gameLineBizeGore,
  'fark_ettim' => l10n.gameLineFarkEttim,
  _ => null,
};

/// A centred line of text whose lines come out about even: as narrow as it
/// can be without taking another line, so no last word sits alone.
class _EvenLines extends StatelessWidget {
  const _EvenLines(this.text, {required this.style});

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    return LayoutBuilder(
      builder: (context, c) {
        final painter = TextPainter(
          text: TextSpan(text: text, style: style),
          textDirection: Directionality.of(context),
          textScaler: scaler,
        )..layout(maxWidth: c.maxWidth);
        final lines = painter.computeLineMetrics().length;
        var width = c.maxWidth;
        if (lines > 1) {
          var lo = c.maxWidth / 2;
          var hi = c.maxWidth;
          for (var i = 0; i < 12; i++) {
            final mid = (lo + hi) / 2;
            painter.layout(maxWidth: mid);
            if (painter.computeLineMetrics().length > lines) {
              lo = mid;
            } else {
              hi = mid;
            }
          }
          width = hi.ceilToDouble().clamp(0, c.maxWidth);
        }
        painter.dispose();
        return Center(
          child: SizedBox(
            width: width,
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: style,
              textScaler: scaler,
            ),
          ),
        );
      },
    );
  }
}

/// How a round of this family goes, drawn rather than listed (the board's
/// `reveal` papers): your card, your partner's, then the letter the two of you
/// open together.
class _HowItWorks extends StatelessWidget {
  const _HowItWorks({required this.look, required this.partnerName});

  final RoundLook look;
  final String partnerName;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    final answers =
        look.grammar == RoundGrammar.predict ||
        look.grammar == RoundGrammar.scenario ||
        look.grammar == RoundGrammar.guess;
    final tile = gameLook(look.gameTypeId);
    final steps = [
      _MiniStep(
        card: _MiniCard(partner: false, tile: tile, tape: AtHue.rose),
        caption: answers ? l10n.introStepYouAnswer : l10n.introStepYouPick,
      ),
      _MiniStep(
        card: _MiniCard(partner: true, tile: tile, tape: AtHue.cini),
        caption: l10n.introStepThenPartner(partnerName),
      ),
      _MiniStep(card: const _LetterCard(), caption: l10n.introStepReveal),
    ];
    return Semantics(
      container: true,
      label:
          '${l10n.introHowTitle}. ${steps.map((s) => s.caption).join(', ')}.',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AtEyebrow(l10n.introHowTitle),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, step) in steps.indexed) ...[
                if (i > 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 34),
                    child: AtIcon(AtIcons.chevR, size: 20, color: at.ivory3),
                  ),
                Expanded(child: step.atchaEntrance(index: i + 1)),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniStep extends StatelessWidget {
  const _MiniStep({required this.card, required this.caption});

  final Widget card;
  final String caption;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      card,
      const SizedBox(height: 10),
      Text(
        caption,
        textAlign: TextAlign.center,
        style: AtType.cap.copyWith(color: context.at.ivory),
      ),
    ],
  );
}

/// A small taped card of paper with its owner's face and the family's mark.
class _MiniCard extends StatelessWidget {
  const _MiniCard({
    required this.partner,
    required this.tile,
    required this.tape,
  });

  final bool partner;
  final TileLook tile;
  final AtHue tape;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final tone = at.hue(tile.hue);
    return SizedBox(
      width: 72,
      height: 88,
      child: AtPaper(
        radius: 16,
        stitched: false,
        grain: false,
        padding: EdgeInsets.zero,
        tilt: partner ? 2.5 : -2.5,
        tapes: [
          AtTapeSpec.centre(
            tape,
            top: -7,
            tilt: partner ? 4 : -4,
            width: 34,
            height: 14,
          ),
        ],
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SessionFace(partner: partner, size: 36, onPaper: true),
              const SizedBox(height: 8),
              if (tile.object != null)
                AtObject(tile.object!, tile.hue, size: 24)
              else
                AtIcon(tile.icon!, size: 22, color: tone.deep),
            ],
          ),
        ),
      ),
    );
  }
}

/// The third step's card: the letter the two of you open, on a card of paper
/// like the two before it (upright, under a saffron tape: it is shared).
class _LetterCard extends StatelessWidget {
  const _LetterCard();

  @override
  Widget build(BuildContext context) => const SizedBox(
    width: 72,
    height: 88,
    child: AtPaper(
      radius: 16,
      stitched: false,
      grain: false,
      padding: EdgeInsets.zero,
      tapes: [
        AtTapeSpec.centre(
          AtHue.saffron,
          top: -7,
          tilt: 2,
          width: 34,
          height: 14,
        ),
      ],
      child: Center(child: AtObject('letter', AtHue.rose, size: 50)),
    ),
  );
}

/// A topic to play, cut from paper as on Keşfet: the pair's medallion on a
/// tile of the topic's tint, its name in the serif under it. Chosen
/// it wears a ring in the topic's hue and a tick; a premium topic a free
/// couple can see stays visible with a quiet lock and leads to the paywall,
/// never to a dead end. "Karışık" is a plain tile with a shuffle mark.
class _PackTile extends StatelessWidget {
  const _PackTile({
    super.key,
    required this.title,
    required this.selected,
    required this.onPressed,
    required this.width,
    required this.lines,
    this.topicId,
    this.locked = false,
  });

  final String title;
  final bool selected;
  final VoidCallback onPressed;
  final double width;
  final int lines;
  final String? topicId;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final motion = context.motion;
    final mixed = topicId == null;
    final look = mixed ? null : topicLook(topicId!);
    final hue = look?.hue ?? AtHue.cini;
    // One cut for every tile, as on Keşfet and in Konular.
    final shape = TopicTile.cut.radius;
    final tone = at.hue(hue);
    final nameStyle = AtType.lead.copyWith(
      fontSize: 17,
      height: 20 / 17,
      color: locked ? at.ivory2 : at.ivory,
    );
    return AtchaPressable(
      onPressed: onPressed,
      selected: locked ? null : selected,
      inMutuallyExclusiveGroup: !locked,
      selectionHaptic: !locked,
      semanticLabel: locked
          ? '$title. ${context.l10n.gamePackLockedHint}'
          : title,
      excludeChildSemantics: true,
      borderRadius: shape,
      pressScale: motion.pressScaleSubtle,
      builder: (context, state) => SizedBox(
        width: width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                AnimatedContainer(
                  duration: motion.fast,
                  curve: motion.curve,
                  width: width,
                  height: TopicTile.height,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: tone.paper,
                    borderRadius: shape,
                    border: selected
                        ? Border.all(color: tone.deep, width: 3)
                        : null,
                    boxShadow: const [
                      BoxShadow(color: Color(0x4714020A), offset: Offset(0, 2)),
                      BoxShadow(
                        color: Color(0x990A0005),
                        offset: Offset(0, 12),
                        blurRadius: 16,
                        spreadRadius: -10,
                      ),
                    ],
                  ),
                  child: mixed
                      ? Container(
                          width: 72,
                          height: 72,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: tone.ink.withValues(alpha: .28),
                          ),
                          child: AtIcon(
                            AtIcons.shuffle,
                            size: 32,
                            color: at.ink,
                          ),
                        )
                      : TopicMedal(topicId!, size: TopicTile.medal),
                ),
                if (locked)
                  const Positioned(right: 4, top: 4, child: LockDot())
                else
                  // Inside the tile's rounded corner, clear of its edge.
                  Positioned(
                    right: 12,
                    bottom: 12,
                    child: AnimatedScale(
                      duration: motion.slow,
                      curve: motion.snapCurve,
                      scale: selected ? 1 : 0,
                      child: Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: tone.ink,
                        ),
                        child: const AtIcon(
                          AtIcons.check,
                          size: 16,
                          color: RoundLook.onHue,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(2, 10, 2, 0),
              child: SizedBox(
                height: nameStyle.height! * 17 * lines,
                child: Text(
                  title,
                  maxLines: lines,
                  overflow: TextOverflow.ellipsis,
                  style: nameStyle,
                  textScaler: AtchaType.displayScaler(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
