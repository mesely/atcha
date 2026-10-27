import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/router.dart';
import '../../core/supabase/failure.dart';
import '../../design/art/art.dart';
import '../../design/design.dart';
import '../duel/duel_data.dart';
import '../duel/duel_screen.dart' show DuelEntry;
import '../play/presentation/hub/paper_bits.dart';
import '../session/data/session_repository.dart';
import '../session/presentation/avatar_providers.dart';
import '../session/presentation/session_controller.dart';
import 'deep_game_card.dart';
import 'weekly_game_data.dart';

/// What a weekly game that is not the duel wears: its hue, the paper-cut
/// object that stands for it and the scene of the pair that fronts it.
@immutable
class _Look {
  const _Look(this.hue, this.object, this.scene);

  final AtHue hue;
  final String object;
  final AtchaLove scene;
}

_Look _lookOf(WeeklyKind kind) => switch (kind) {
  WeeklyKind.auction => const _Look(AtHue.saffron, 'piggy', AtchaLove.point),
  _ => const _Look(AtHue.kraft, 'star', AtchaLove.think),
};

String weeklyEyebrow(BuildContext context, WeeklyKind kind) => switch (kind) {
  WeeklyKind.duel => context.l10n.duelDuelWeek,
  WeeklyKind.ranking => context.l10n.weeklyRankingName,
  WeeklyKind.auction => context.l10n.weeklyAuctionName,
};

/// Haftanın Sıralama Oyunu and Haftanın Açık Artırması: played apart, shown
/// together. The duel has its own screen; asking for it here hands over.
class WeeklyGameScreen extends ConsumerStatefulWidget {
  const WeeklyGameScreen({super.key});

  @override
  ConsumerState<WeeklyGameScreen> createState() => _WeeklyGameScreenState();
}

class _WeeklyGameScreenState extends ConsumerState<WeeklyGameScreen> {
  WeeklyGame? _game;
  String? _notice;
  bool _busy = false;
  Timer? _poll;
  StreamSubscription<void>? _signal;
  String? _couple;

  /// Your order of the ranking game and your picks of Açık Artırma. They live
  /// here (not in the boards) so the button that sends them can stay at the
  /// bottom of the page, and they survive a refresh of the week.
  List<String>? _order;
  DateTime? _orderWeek;
  final _chosen = <String>[];

  static const picks = 5;

  @override
  void initState() {
    super.initState();
    unawaited(_refresh());
    // Realtime tells us at once; this is only the fallback.
    _poll = Timer.periodic(const Duration(seconds: 15), (_) {
      if (mounted && !(_game?.finished ?? false)) unawaited(_refresh());
    });
  }

  @override
  void dispose() {
    _poll?.cancel();
    unawaited(_signal?.cancel());
    super.dispose();
  }

  void _listen(String? couple) {
    if (couple == null || couple == _couple) return;
    _couple = couple;
    unawaited(_signal?.cancel());
    _signal = ref.read(duelSignalProvider).changes(couple).listen((_) {
      if (mounted) unawaited(_refresh());
    });
  }

  void _ping() {
    final couple = _couple;
    if (couple != null) ref.read(duelSignalProvider).ping(couple);
  }

  Future<void> _refresh() async {
    try {
      final g = await ref.read(weeklyGameRepositoryProvider).current();
      if (mounted) setState(() => _game = g);
    } on Object catch (e) {
      if (mounted && _game == null) {
        setState(() => _notice = mapError(e).message(context.l10n));
      }
    }
  }

  Future<void> _run(Future<WeeklyGame> Function() action) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _notice = null;
    });
    try {
      final g = await action();
      if (mounted) setState(() => _game = g);
      _ping();
      ref.invalidate(weeklyGameProvider);
    } on Object catch (e) {
      if (mounted) setState(() => _notice = mapError(e).message(context.l10n));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _move(int from, int to) {
    final order = _order;
    if (order == null || to < 0 || to >= order.length || from == to) return;
    setState(() => order.insert(to, order.removeAt(from)));
    unawaited(HapticFeedback.selectionClick());
  }

  void _toggle(String id) {
    setState(() {
      if (!_chosen.remove(id)) _chosen.add(id);
    });
    unawaited(HapticFeedback.selectionClick());
  }

  int _spent(WeeklyGame g) =>
      _chosen.fold(0, (sum, id) => sum + (g.item(id)?.price ?? 0));

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider).value;
    _listen(session?.couple?.id);
    final g = _game;
    final l10n = context.l10n;
    final at = context.at;
    if (g == null) {
      return AtPage(
        notice: _notice,
        children: const [
          Skeleton(
            child: SkeletonBox(
              height: 280,
              radius: BorderRadius.all(Radius.circular(22)),
            ),
          ),
        ],
      );
    }
    final lang = Localizations.localeOf(context).languageCode;
    final partnerName = session?.partner?.firstName.isNotEmpty == true
        ? session!.partner!.firstName
        : l10n.partnerFallbackName;
    final myId = ref.watch(sessionRepositoryProvider).currentUserId ?? '';
    final people = _People(
      meId: myId,
      meName: (session?.me.firstName.isNotEmpty ?? false)
          ? session!.me.firstName
          : l10n.you,
      partnerName: partnerName,
      myImage: ref.watch(myAvatarImageProvider),
      partnerImage: ref.watch(partnerAvatarImageProvider),
    );
    if (g.kind == WeeklyKind.duel || g.empty) {
      return AtPage(
        title: weeklyEyebrow(context, g.kind),
        notice: _notice,
        children: [
          AtPaper(
            padding: const EdgeInsets.fromLTRB(22, 28, 22, 24),
            tapes: const [AtTapeSpec(AtHue.kraft, left: 28, tilt: -4)],
            child: Text(
              g.empty ? l10n.weeklyEmpty : l10n.duelNewTopicEveryWeek,
              style: AtType.lead.copyWith(color: at.ink),
            ),
          ),
        ],
      );
    }

    final look = _lookOf(g.kind);
    final ranking = g.kind == WeeklyKind.ranking;
    final playing = !g.revealed && !g.answered;
    if (ranking && playing) {
      // A new week starts from the list's own order.
      if (_order == null || _orderWeek != g.week) {
        _order = [for (final i in g.items) i.id];
        _orderWeek = g.week;
      }
    }
    final left = (g.budget ?? 100) - _spent(g);
    final over = left < 0;

    Widget? bottom;
    if (playing && ranking) {
      bottom = AtButton(
        key: const ValueKey('rank-confirm'),
        label: l10n.heartsThisMyOrder,
        kind: AtButtonKind.canvas,
        onPressed: _busy
            ? null
            : () {
                final order = _order;
                if (order == null) return;
                unawaited(
                  _run(
                    () => ref
                        .read(weeklyGameRepositoryProvider)
                        .submit(WeeklyKind.ranking, List.of(order)),
                  ),
                );
              },
      );
    } else if (playing) {
      bottom = AtButton(
        key: const ValueKey('auction-confirm'),
        label: l10n.weeklyAuctionConfirm,
        kind: AtButtonKind.canvas,
        onPressed: _busy || over || _chosen.length != picks
            ? null
            : () => unawaited(
                _run(
                  () => ref
                      .read(weeklyGameRepositoryProvider)
                      .submit(WeeklyKind.auction, List.of(_chosen)),
                ),
              ),
      );
    }

    final Widget body;
    if (g.revealed) {
      body = ranking
          ? _RankingResult(game: g, people: people, look: look)
          : _AuctionResult(
              game: g,
              people: people,
              look: look,
              busy: _busy,
              onVote: (id) =>
                  _run(() => ref.read(weeklyGameRepositoryProvider).vote(id)),
            );
    } else if (g.answered) {
      body = _Waiting(game: g, partner: partnerName, look: look);
    } else if (ranking) {
      body = _RankingBoard(
        game: g,
        people: people,
        look: look,
        order: _order!,
        onMove: _move,
      );
    } else {
      body = _AuctionBoard(
        game: g,
        people: people,
        look: look,
        chosen: _chosen,
        left: left,
        picks: picks,
        onToggle: _toggle,
      );
    }
    return AtPage(
      title: weeklyEyebrow(context, g.kind),
      notice: _notice,
      bottom: bottom,
      children: [
        _GameHeader(
          title: g.title.resolve(lang),
          subtitle: g.subtitle.resolve(lang),
          look: look,
          stage: playing,
        ),
        const SizedBox(height: 24),
        body,
        const SizedBox(height: 28),
        _SourceLine(game: g),
        const SizedBox(height: 10),
        Text(
          l10n.weeklyNextWeek,
          textAlign: TextAlign.center,
          style: AtType.cap.copyWith(color: at.ivory3),
        ),
      ],
    );
  }
}

@immutable
class _People {
  const _People({
    required this.meId,
    required this.meName,
    required this.partnerName,
    required this.myImage,
    required this.partnerImage,
  });

  final String meId;
  final String meName;
  final String partnerName;
  final ImageProvider? myImage;
  final ImageProvider? partnerImage;

  /// The round photo of [id]'s owner (the cast's avatar when there is none).
  Widget face(
    String id, {
    double size = 24,
    bool onPaper = true,
    bool dim = false,
  }) => AtFace(
    image: id == meId ? myImage : partnerImage,
    partner: id != meId,
    size: size,
    onPaper: onPaper,
    dim: dim,
  );
}

/// The week's list: its name in the serif, what to do with it, and, while you
/// play, the pair in a small place of their own beside it. Where there is no
/// room (large text, a narrow window) the words take the line and the scene
/// yields: it never sits on them.
class _GameHeader extends StatelessWidget {
  const _GameHeader({
    required this.title,
    required this.subtitle,
    required this.look,
    required this.stage,
  });

  final String title;
  final String subtitle;
  final _Look look;
  final bool stage;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return LayoutBuilder(
      builder: (context, c) {
        final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
        final staged = stage && c.maxWidth >= 330 && scale <= 1.3;
        final texts = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(
                title,
                key: const ValueKey('weekly-title'),
                style: AtType.h3.copyWith(
                  fontSize: 28,
                  height: 34 / 28,
                  color: at.ivory,
                ),
                textScaler: AtchaType.displayScaler(context),
              ),
            ),
            const SizedBox(height: 8),
            Text(subtitle, style: AtType.small.copyWith(color: at.ivory2)),
          ],
        );
        if (!staged) return texts;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: texts),
            const SizedBox(width: 16),
            AtStage(
              arch: true,
              radius: 18,
              width: 88,
              height: 116,
              wall: at.hue(look.hue).felt,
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
          ],
        );
      },
    );
  }
}

/// "Kaynak: Wikidata · CC0 1.0": where the list comes from, a link when the
/// source has a page.
class _SourceLine extends StatelessWidget {
  const _SourceLine({required this.game});

  final WeeklyGame game;

  @override
  Widget build(BuildContext context) {
    final name = game.sourceName;
    if (name == null) return const SizedBox.shrink();
    final at = context.at;
    final lang = Localizations.localeOf(context).languageCode;
    final note = game.sourceNote?.resolve(lang);
    final url = game.sourceUrl;
    final text = [
      context.l10n.weeklySource(name, game.sourceLicense ?? ''),
      ?note,
    ].join(' · ');
    if (url == null) {
      return Text(
        text,
        key: const ValueKey('weekly-source'),
        textAlign: TextAlign.center,
        style: AtType.cap.copyWith(color: at.ivory3),
      );
    }
    return AtLink(
      text,
      key: const ValueKey('weekly-source'),
      onPressed: () => unawaited(
        launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
      ),
    );
  }
}

/// "Hilal cevapladı. Sıra sende.": a quiet line with their face.
class _PartnerAnswered extends StatelessWidget {
  const _PartnerAnswered({required this.people});

  final _People people;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: AtFelt(
        flat: true,
        radius: 16,
        padding: const EdgeInsets.fromLTRB(12, 10, 16, 10),
        child: Row(
          children: [
            AtFace(image: people.partnerImage, partner: true),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                context.l10n.weeklyPartnerAnswered(people.partnerName),
                key: const ValueKey('weekly-partner-answered'),
                style: AtType.small.copyWith(color: at.ivory),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Your answer is sealed: it opens when your partner has answered too. The
/// pair peeks over the paper; your own order or roster stays readable on it.
class _Waiting extends StatelessWidget {
  const _Waiting({
    required this.game,
    required this.partner,
    required this.look,
  });

  final WeeklyGame game;
  final String partner;
  final _Look look;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final mine = game.myAnswer ?? const [];
    // The heads over the paper's top edge need their own room.
    return Padding(
      padding: const EdgeInsets.only(top: 56),
      child: AtPaper(
        key: const ValueKey('weekly-waiting'),
        padding: const EdgeInsets.fromLTRB(22, 26, 22, 14),
        tapes: [AtTapeSpec(look.hue, right: 28, tilt: 4, width: 72)],
        under: const [AtPeek(top: -66)],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(14, 14, 16, 14),
              decoration: BoxDecoration(
                color: at.ink.withValues(alpha: .06),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  const AtObject('letter', AtHue.rose, size: 44),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.weeklyAnswerSealed,
                          style: AtType.rowTitle.copyWith(
                            color: at.ink,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.weeklyWaitingFor(partner),
                          style: AtType.small.copyWith(color: at.ink2),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            for (final (i, id) in mine.indexed)
              DashedRuleBelow(
                color: i == mine.length - 1
                    ? const Color(0x00000000)
                    : at.ink.withValues(alpha: .14),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 28,
                        child: Text(
                          '${i + 1}.',
                          style: AtType.small.copyWith(
                            color: at.ink3,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          game.item(id)?.label.resolve(lang) ?? '',
                          style: AtType.body.copyWith(
                            color: at.ink,
                            fontWeight: FontWeight.w500,
                            height: 22 / 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ── Sıralama ────────────────────────────────────────────────────────────────

/// The list on one taped paper, a numbered line each: hold a line to drag it,
/// or use the two arrows. The one you think comes first is on top.
class _RankingBoard extends StatelessWidget {
  const _RankingBoard({
    required this.game,
    required this.people,
    required this.look,
    required this.order,
    required this.onMove,
  });

  final WeeklyGame game;
  final _People people;
  final _Look look;
  final List<String> order;
  final void Function(int from, int to) onMove;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final tone = at.hue(look.hue);
    // Large text: the two arrows go under the name instead of squeezing it.
    final compact = MediaQuery.textScalerOf(context).scale(14) / 14 > 1.3;
    const gap = SizedBox(width: 14);
    Widget coin(int i) => Container(
      width: 30,
      height: 30,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: i == 0 ? tone.ink : at.ink.withValues(alpha: .08),
      ),
      child: Text(
        '${i + 1}',
        textScaler: TextScaler.noScaling,
        style: AtType.cap.copyWith(
          fontWeight: FontWeight.w600,
          fontFeatures: const [FontFeature.tabularFigures()],
          color: i == 0 ? const Color(0xFF2B0B17) : at.ink2,
        ),
      ),
    );
    Widget label(String id) => Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(
          game.item(id)?.label.resolve(lang) ?? '',
          style: AtType.body.copyWith(
            color: at.ink,
            fontWeight: FontWeight.w500,
            height: 22 / 16,
          ),
        ),
      ),
    );
    List<Widget> nudges(int i) => [
      _Nudge(
        up: true,
        label: l10n.heartsMoveUp,
        onPressed: i == 0 ? null : () => onMove(i, i - 1),
      ),
      _Nudge(
        up: false,
        label: l10n.heartsMoveDown,
        onPressed: i == order.length - 1 ? null : () => onMove(i, i + 1),
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (game.partnerAnswered) _PartnerAnswered(people: people),
        Text(
          l10n.weeklyRankingHint,
          style: AtType.small.copyWith(color: at.ivory2),
        ),
        const SizedBox(height: 22),
        AtPaper(
          tapes: [AtTapeSpec(look.hue, left: 28, tilt: -4, width: 72)],
          padding: const EdgeInsets.fromLTRB(18, 14, 8, 8),
          child: ReorderableListView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            buildDefaultDragHandles: false,
            onReorderItem: onMove,
            proxyDecorator: (child, index, animation) => AnimatedBuilder(
              animation: animation,
              builder: (context, child) {
                final t = Curves.easeOut.transform(animation.value);
                return Transform.scale(
                  scale: 1 + .02 * t,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: at.paper2,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: Color.fromRGBO(10, 0, 5, .35 * t),
                          offset: Offset(0, 8 * t),
                          blurRadius: 16 * t,
                        ),
                      ],
                    ),
                    child: child,
                  ),
                );
              },
              child: child,
            ),
            children: [
              for (final (i, id) in order.indexed)
                KeyedSubtree(
                  key: ValueKey('rank-$id'),
                  child: ReorderableDelayedDragStartListener(
                    index: i,
                    child: DashedRuleBelow(
                      color: i == order.length - 1
                          ? const Color(0x00000000)
                          : at.ink.withValues(alpha: .14),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 60),
                        child: compact
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Row(children: [coin(i), gap, label(id)]),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: nudges(i),
                                  ),
                                ],
                              )
                            : Row(
                                children: [
                                  coin(i),
                                  gap,
                                  label(id),
                                  ...nudges(i),
                                ],
                              ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// One of the two arrows of a line of the list (on paper).
class _Nudge extends StatelessWidget {
  const _Nudge({
    required this.up,
    required this.label,
    required this.onPressed,
  });

  final bool up;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: label,
      excludeChildSemantics: true,
      borderRadius: BorderRadius.circular(16),
      focusRingColor: at.ink,
      minSize: const Size(44, 48),
      builder: (context, state) => SizedBox(
        width: 44,
        height: 48,
        child: Center(
          child: RotatedBox(
            quarterTurns: up ? 2 : 0,
            child: AtIcon(
              AtIcons.chevD,
              size: 22,
              color: onPressed == null
                  ? at.ink3.withValues(alpha: .5)
                  : at.ink2,
            ),
          ),
        ),
      ),
    );
  }
}

/// Where the two of you stand on the list: points and how many were exactly
/// in place, then the real order with who got each right.
class _RankingResult extends StatelessWidget {
  const _RankingResult({
    required this.game,
    required this.people,
    required this.look,
  });

  final WeeklyGame game;
  final _People people;
  final _Look look;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final r = game.result!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final nf = NumberFormat.decimalPattern(locale);
    final partnerId = r.answers.keys.firstWhere(
      (k) => k != people.meId,
      orElse: () => '',
    );
    final mine = r.answers[people.meId] ?? const [];
    final theirs = r.answers[partnerId] ?? const [];
    Widget score(String name, String id) => Expanded(
      child: Column(
        children: [
          people.face(id, size: 44),
          const SizedBox(height: 8),
          Text(
            name,
            textAlign: TextAlign.center,
            style: AtType.cap.copyWith(color: at.ink2),
          ),
          const SizedBox(height: 2),
          Text(
            l10n.weeklyPoints(r.scores[id] ?? 0),
            key: ValueKey('weekly-score-$id'),
            textAlign: TextAlign.center,
            style: AtType.h2.copyWith(color: at.ink),
            textScaler: AtchaType.displayScaler(context),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.weeklyRankingExact(r.exact[id] ?? 0),
            textAlign: TextAlign.center,
            style: AtType.cap.copyWith(color: at.ink3),
          ),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The two of you over the score.
        Center(
          child: LoveFigure(
            pickLove(LoveSpot.result, loveClock()),
            height: 150,
            settle: false,
          ),
        ),
        const SizedBox(height: 16),
        AtPaper(
          key: const ValueKey('weekly-ranking-result'),
          tapes: [AtTapeSpec(look.hue, left: 28, tilt: -4, width: 72)],
          padding: const EdgeInsets.fromLTRB(16, 28, 16, 20),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                score(people.meName, people.meId),
                VerticalDivider(
                  width: 1,
                  thickness: 1.2,
                  color: at.ink.withValues(alpha: .14),
                ),
                score(people.partnerName, partnerId),
              ],
            ),
          ),
        ),
        const SizedBox(height: 28),
        AtEyebrow(l10n.weeklyRankingTruth),
        const SizedBox(height: 14),
        AtPaper(
          tapes: [AtTapeSpec(look.hue, right: 28, tilt: 4, width: 72)],
          padding: const EdgeInsets.fromLTRB(18, 12, 14, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, id) in r.truth.indexed)
                DashedRuleBelow(
                  color: i == r.truth.length - 1
                      ? const Color(0x00000000)
                      : at.ink.withValues(alpha: .14),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 28,
                          child: Text(
                            '${i + 1}',
                            style: AtType.small.copyWith(
                              color: at.ink3,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                game.item(id)?.label.resolve(lang) ?? '',
                                style: AtType.body.copyWith(
                                  color: at.ink,
                                  fontWeight: FontWeight.w500,
                                  height: 22 / 16,
                                ),
                              ),
                              if (r.facts[id] case (final n, final u)?)
                                Text(
                                  u == 'year' ? '$n' : '${nf.format(n)} $u',
                                  style: AtType.cap.copyWith(color: at.ink2),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        _Mark(
                          hit: i < mine.length && mine[i] == id,
                          label: people.meName,
                          face: people.face(
                            people.meId,
                            dim: !(i < mine.length && mine[i] == id),
                          ),
                        ),
                        const SizedBox(width: 6),
                        _Mark(
                          hit: i < theirs.length && theirs[i] == id,
                          label: people.partnerName,
                          face: people.face(
                            partnerId,
                            dim: !(i < theirs.length && theirs[i] == id),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Whose line it was: their face, full when they had it right, faint when
/// not, a small tick on it for the right ones.
class _Mark extends StatelessWidget {
  const _Mark({required this.hit, required this.label, required this.face});

  final bool hit;
  final String label;
  final Widget face;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return Semantics(
      label: '$label: ${hit ? '✓' : '–'}',
      excludeSemantics: true,
      child: SizedBox(
        width: 28,
        height: 28,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(left: 0, top: 0, child: face),
            if (hit)
              Positioned(
                right: -3,
                bottom: -3,
                child: Container(
                  width: 14,
                  height: 14,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: at.hue(AtHue.sage).ink,
                    border: Border.all(color: at.paper, width: 1.4),
                  ),
                  child: const AtIcon(
                    AtIcons.check,
                    size: 9,
                    color: Color(0xFF2B0B17),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ── Açık Artırma ────────────────────────────────────────────────────────────

/// The budget on a taped paper, and the list as felt tiles: the five you pick
/// turn to paper. The button that sends the roster waits at the bottom.
class _AuctionBoard extends StatelessWidget {
  const _AuctionBoard({
    required this.game,
    required this.people,
    required this.look,
    required this.chosen,
    required this.left,
    required this.picks,
    required this.onToggle,
  });

  final WeeklyGame game;
  final _People people;
  final _Look look;
  final List<String> chosen;
  final int left;
  final int picks;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final tone = at.hue(look.hue);
    final budget = game.budget ?? 100;
    final over = left < 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (game.partnerAnswered) _PartnerAnswered(people: people),
        AtPaper(
          tapes: [AtTapeSpec(look.hue, left: 28, tilt: -4, width: 72)],
          padding: const EdgeInsets.fromLTRB(20, 26, 20, 20),
          child: Row(
            children: [
              AtObject(look.object, look.hue, size: 48),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.weeklyAuctionBudget(left, budget),
                      key: const ValueKey('auction-budget'),
                      style: AtType.lead.copyWith(
                        fontSize: 21,
                        height: 26 / 21,
                        color: over ? AtField.errorOnPaper : at.ink,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        for (var i = 0; i < picks; i++) ...[
                          if (i > 0) const SizedBox(width: 6),
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: i < chosen.length
                                  ? tone.ink
                                  : at.ink.withValues(alpha: .14),
                            ),
                          ),
                        ],
                        const SizedBox(width: 10),
                        Flexible(
                          child: Text(
                            l10n.weeklyAuctionPicked(chosen.length, picks),
                            style: AtType.cap.copyWith(color: at.ink2),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        for (final item in game.items)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _AuctionTile(
              key: ValueKey('auction-${item.id}'),
              label: item.label.resolve(lang),
              price: item.price ?? 0,
              hue: look.hue,
              selected: chosen.contains(item.id),
              enabled: chosen.contains(item.id) || chosen.length < picks,
              onTap: () => onToggle(item.id),
            ),
          ),
        if (over)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: AtIcon(
                    AtIcons.info,
                    size: 16,
                    color: at.hue(AtHue.nar).deep,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.weeklyAuctionOverBudget,
                    style: AtType.small.copyWith(color: at.hue(AtHue.nar).deep),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// One item of the auction: a felt tile with its price; paper once picked.
class _AuctionTile extends StatelessWidget {
  const _AuctionTile({
    super.key,
    required this.label,
    required this.price,
    required this.hue,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final int price;
  final AtHue hue;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final tone = at.hue(hue);
    final motion = context.motion;
    return AtchaPressable(
      semanticLabel: '$label, ${context.l10n.weeklyPoints(price)}',
      selected: selected,
      onPressed: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(16),
      pressScale: motion.pressScaleSubtle,
      builder: (context, state) => Opacity(
        opacity: enabled ? 1 : .5,
        child: AnimatedContainer(
          duration: motion.fast,
          constraints: const BoxConstraints(minHeight: 58),
          padding: const EdgeInsets.fromLTRB(18, 10, 14, 10),
          decoration: BoxDecoration(
            color: selected ? at.paper : at.felt,
            borderRadius: BorderRadius.circular(16),
            boxShadow: selected
                ? const [
                    BoxShadow(color: Color(0xFFB99F90), offset: Offset(0, 3)),
                    BoxShadow(
                      color: Color(0x80000000),
                      offset: Offset(0, 10),
                      blurRadius: 14,
                      spreadRadius: -8,
                    ),
                  ]
                : const [
                    BoxShadow(
                      color: Color(0x99000000),
                      offset: Offset(0, 8),
                      blurRadius: 14,
                      spreadRadius: -10,
                    ),
                  ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: AtType.body.copyWith(
                    fontWeight: FontWeight.w600,
                    height: 22 / 16,
                    color: selected ? at.ink : at.ivory,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: selected ? tone.ink : at.ivory.withValues(alpha: .12),
                ),
                child: Text(
                  '$price',
                  style: AtType.cap.copyWith(
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                    color: selected ? const Color(0xFF2B0B17) : at.ivory,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 22,
                child: selected
                    ? AtIcon(AtIcons.check, size: 22, color: at.ink)
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The two rosters as papers on the table (a little askew, each held by its
/// own tape), then the vote: which of the two is better. The roster that won
/// carries a star.
class _AuctionResult extends StatelessWidget {
  const _AuctionResult({
    required this.game,
    required this.people,
    required this.look,
    required this.busy,
    required this.onVote,
  });

  final WeeklyGame game;
  final _People people;
  final _Look look;
  final bool busy;
  final ValueChanged<String> onVote;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final r = game.result!;
    final partnerId = r.answers.keys.firstWhere(
      (k) => k != people.meId,
      orElse: () => '',
    );
    String nameOf(String id) =>
        id == people.meId ? people.meName : people.partnerName;
    Widget roster(String id, {required bool first}) => FractionallySizedBox(
      alignment: first ? Alignment.centerLeft : Alignment.centerRight,
      widthFactor: .92,
      child: Padding(
        padding: EdgeInsets.only(top: first ? 14 : 0, bottom: 18),
        child: AtPaper(
          key: ValueKey('roster-$id'),
          tilt: first ? -1.4 : 1.2,
          padding: const EdgeInsets.fromLTRB(18, 24, 18, 12),
          tapes: [
            AtTapeSpec(
              first ? AtHue.rose : AtHue.cini,
              left: first ? 20 : null,
              right: first ? null : 22,
              top: -11,
              tilt: first ? -4 : 5,
              width: 64,
            ),
          ],
          over: [
            if (r.winner == id)
              Positioned(
                right: first ? -6 : 98,
                top: -20,
                child: const AtSticker(
                  tilt: 8,
                  child: AtObject('star', AtHue.saffron, size: 50),
                ),
              ),
          ],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  people.face(id, size: 32),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: r.winner == id && first ? 36 : 0,
                      ),
                      child: Text(
                        l10n.weeklyRosterOf(nameOf(id)),
                        style: AtType.rowTitle.copyWith(
                          color: at.ink,
                          height: 1.25,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              for (final pick in r.answers[id] ?? const <String>[])
                DashedRuleBelow(
                  color: at.ink.withValues(alpha: .14),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Text(
                      game.item(pick)?.label.resolve(lang) ?? '',
                      style: AtType.body.copyWith(
                        color: at.ink,
                        fontWeight: FontWeight.w500,
                        height: 22 / 16,
                      ),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  l10n.weeklyPoints(r.totals[id] ?? 0),
                  textAlign: TextAlign.end,
                  style: AtType.cap.copyWith(color: at.ink2),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    final voted = game.myVote != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        roster(people.meId, first: true),
        roster(partnerId, first: false),
        const SizedBox(height: 10),
        if (r.allVoted)
          AtPaper(
            key: const ValueKey('weekly-auction-verdict'),
            padding: const EdgeInsets.fromLTRB(18, 18, 20, 18),
            child: Row(
              children: [
                if (r.winner == null)
                  const AtObject('flags', AtHue.sage, size: 44)
                else
                  const AtObject('star', AtHue.saffron, size: 44),
                const SizedBox(width: 18),
                Expanded(
                  child: Text.rich(
                    atRich(
                      r.winner == null
                          ? l10n.weeklyAuctionSplit
                          : l10n.weeklyAuctionWinner(nameOf(r.winner!)),
                      AtType.lead.copyWith(color: at.ink),
                    ),
                  ),
                ),
              ],
            ),
          )
        else ...[
          Semantics(
            header: true,
            child: Text(
              l10n.weeklyAuctionVoteTitle,
              style: AtType.h3.copyWith(color: at.ivory),
              textScaler: AtchaType.displayScaler(context),
            ),
          ),
          const SizedBox(height: 16),
          if (voted)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AtFace(image: people.partnerImage, partner: true),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.weeklyAuctionVoted(people.partnerName),
                    key: const ValueKey('weekly-voted'),
                    style: AtType.small.copyWith(color: at.ivory2),
                  ),
                ),
              ],
            )
          else ...[
            _VoteTile(
              key: const ValueKey('vote-mine'),
              label: l10n.weeklyRosterOf(people.meName),
              face: people.face(people.meId, size: 34, onPaper: false),
              onPressed: busy ? null : () => onVote(people.meId),
            ),
            const SizedBox(height: 10),
            _VoteTile(
              key: const ValueKey('vote-theirs'),
              label: l10n.weeklyRosterOf(people.partnerName),
              face: people.face(partnerId, size: 34, onPaper: false),
              onPressed: busy ? null : () => onVote(partnerId),
            ),
          ],
        ],
      ],
    );
  }
}

/// One roster you can vote for: a felt line with its owner's face.
class _VoteTile extends StatelessWidget {
  const _VoteTile({
    super.key,
    required this.label,
    required this.face,
    required this.onPressed,
  });

  final String label;
  final Widget face;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return Semantics(
      button: true,
      container: true,
      label: label,
      onTap: onPressed,
      child: ExcludeSemantics(
        child: AtFelt(
          radius: 18,
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
          onPressed: onPressed,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40),
            child: Row(
              children: [
                face,
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    label,
                    style: AtType.rowTitle.copyWith(
                      color: at.ivory,
                      height: 1.3,
                    ),
                  ),
                ),
                AtIcon(AtIcons.chevR, size: 20, color: at.ivory3),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The card on Keşfet for this week's game: a taped paper in the game's hue,
/// its name in the serif, one sentence, the pair beside it. The duel weeks
/// keep the duel's own card.
class WeeklyGameEntry extends ConsumerWidget {
  const WeeklyGameEntry({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(weeklyGameProvider).value;
    if (game == null || game.kind == WeeklyKind.duel) {
      return const DuelEntry();
    }
    final l10n = context.l10n;
    final look = _lookOf(game.kind);
    return DeepGameCard(
      key: const ValueKey('weekly-entry'),
      title: weeklyEyebrow(context, game.kind),
      line: game.kind == WeeklyKind.ranking
          ? l10n.weeklyEntryRankingLine
          : l10n.weeklyEntryAuctionLine,
      hue: look.hue,
      scene: look.scene,
      artKey: const ValueKey('weekly-entry-art'),
      lineKey: const ValueKey('weekly-entry-line'),
      onPressed: () => unawaited(context.push(Routes.weeklyGame)),
    );
  }
}
