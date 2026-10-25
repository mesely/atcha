import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/analytics/analytics.dart';
import '../../../core/supabase/failure.dart';
import '../../../design/art/pigments.dart';
import '../../../design/design.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../session/presentation/session_controller.dart';
import '../../today/presentation/today_controller.dart';
import '../data/presence.dart';
import '../data/together_repository.dart';
import '../domain/together.dart';
import 'couple_faces.dart';
import 'mood_orb.dart';

/// The words of Günün hâli, in the reader's language.
extension MoodWords on AppLocalizations {
  String mood(Mood m) => switch (m) {
    Mood.bright => moodBright,
    Mood.good => moodGood,
    Mood.calm => moodCalm,
    Mood.tired => moodTired,
    Mood.heavy => moodHeavy,
  };

  String need(MoodNeed n) => switch (n) {
    MoodNeed.quiet => moodNeedQuiet,
    MoodNeed.hug => moodNeedHug,
    MoodNeed.talk => moodNeedTalk,
    MoodNeed.help => moodNeedHelp,
    MoodNeed.celebrate => moodNeedCelebrate,
  };

  String reply(MoodReply r) => switch (r) {
    MoodReply.here => moodReplyHere,
    MoodReply.tonight => moodReplyTonight,
    MoodReply.heart => moodReplyHeart,
  };
}

/// Today's "us" strip: the two of you, whether your partner is here right
/// now, and Günün hâli — your state in one tap, theirs with a one-tap reply.
/// Optional through and through: nothing nags if you never touch it.
class UsStrip extends ConsumerStatefulWidget {
  const UsStrip({super.key, required this.moods, this.statusLine});

  final DailyMoods moods;

  /// What the day looks like for the two of you (from Today), shown when
  /// your partner is not here right now.
  final String? statusLine;

  @override
  ConsumerState<UsStrip> createState() => _UsStripState();
}

class _UsStripState extends ConsumerState<UsStrip> {
  /// What this phone just chose, shown until the server copy arrives.
  DailyMoods? _local;
  bool _busy = false;

  DailyMoods get _moods => _local ?? widget.moods;

  @override
  void didUpdateWidget(UsStrip old) {
    super.didUpdateWidget(old);
    if (old.moods != widget.moods) _local = null;
  }

  Future<void> _run(Future<DailyMoods> Function() call) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final next = await call();
      if (!mounted) return;
      setState(() => _local = next);
      unawaited(ref.read(todayControllerProvider.notifier).refresh());
    } on Object catch (e) {
      if (mounted) {
        Toast.show(
          context,
          mapError(e).message(context.l10n),
          kind: ToastKind.error,
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _setMood(Mood mood) async {
    unawaited(HapticFeedback.selectionClick());
    final repo = ref.read(togetherRepositoryProvider);
    final keepNeed = _moods.mine?.mood == mood ? _moods.mine?.need : null;
    await _run(() => repo.setMood(mood, need: keepNeed));
    unawaited(ref.read(analyticsProvider).track(AnalyticsEvent.moodSet));
  }

  Future<void> _edit() async {
    final mine = _moods.mine;
    final result = await showAtchaBottomSheet<_MoodChoice>(
      context,
      title: context.l10n.moodAsk,
      builder: (context) => _MoodSheet(current: mine),
    );
    if (result == null || !mounted) return;
    final repo = ref.read(togetherRepositoryProvider);
    await _run(() => repo.setMood(result.mood, need: result.need));
  }

  Future<void> _reply(MoodReply reply) async {
    unawaited(HapticFeedback.lightImpact());
    final same = _moods.partner?.reply == reply;
    final repo = ref.read(togetherRepositoryProvider);
    await _run(() => repo.replyMood(same ? null : reply));
    if (!same) {
      unawaited(ref.read(analyticsProvider).track(AnalyticsEvent.moodReplied));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final session = ref.watch(sessionProvider).value;
    final presence = ref.watch(partnerPresenceProvider).value;
    final partnerName = session?.partner?.firstName;
    final connected = session?.isConnected ?? false;
    final here = connected && (presence?.inApp ?? false);
    final mine = _moods.mine;
    final theirs = _moods.partner;

    final line = !connected
        ? null
        : here
        ? l10n.presenceHere(partnerName ?? l10n.partnerFallbackName)
        : widget.statusLine;

    final faces = Row(
      children: [
        CoupleFaces(size: 40, partner: here ? FaceState.here : FaceState.open),
        const SizedBox(width: AtchaSpace.md),
        if (line != null)
          Expanded(
            child: Semantics(
              liveRegion: true,
              child: Text(
                line,
                style: (here ? type.bodyStrong : type.subhead).copyWith(
                  color: here ? colors.textPrimary : colors.textSecondary,
                ),
              ),
            ),
          ),
      ],
    );

    if (!connected) return faces;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        faces,
        const SizedBox(height: AtchaSpace.sm),
        // Yours: five orbs until you choose, then your state as one chip.
        if (mine == null)
          _MoodPicker(busy: _busy, onPick: _setMood)
        else
          KeyedSubtree(
            key: ValueKey('mine-${mine.mood.wire}'),
            child: _StateChip(
              mood: mine.mood,
              title: l10n.mood(mine.mood),
              detail: mine.need == null
                  ? null
                  : l10n.moodNeedLine(l10n.need(mine.need!)),
              trailing: mine.reply == null
                  ? null
                  : l10n.moodPartnerReplied(
                      partnerName ?? l10n.partnerFallbackName,
                      l10n.reply(mine.reply!),
                    ),
              semanticPrefix: l10n.moodYours,
              onPressed: _busy ? null : _edit,
            ),
          ).atchaPop(),
        if (theirs != null) ...[
          const SizedBox(height: AtchaSpace.sm),
          _StateChip(
            mood: theirs.mood,
            title: l10n.moodPartnerState(
              partnerName ?? l10n.partnerFallbackName,
              l10n.mood(theirs.mood),
            ),
            detail: theirs.need == null
                ? null
                : l10n.moodNeedLine(l10n.need(theirs.need!)),
            partner: true,
          ),
          const SizedBox(height: AtchaSpace.xs),
          Wrap(
            spacing: AtchaSpace.sm,
            runSpacing: AtchaSpace.xs,
            children: [
              for (final r in MoodReply.values)
                AtchaChip(
                  label: l10n.reply(r),
                  selected: theirs.reply == r,
                  icon: switch (r) {
                    MoodReply.here => AtchaIcons.handHeart,
                    MoodReply.tonight => AtchaIcons.moon,
                    MoodReply.heart => AtchaIcons.heart,
                  },
                  onPressed: _busy ? null : () => unawaited(_reply(r)),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

/// "Bugün nasılsın?" and the five orbs, one tap each. Unboxed and quiet:
/// an invitation beside the day, never a task competing with it.
/// "Bugün nasılsın?" with one pearl on a wire. It rests unpainted in the
/// middle; slide it and it takes the pigment of each state (lead-tin yellow,
/// madder, verdigris, ultramarine, a black pearl), let go and that is your
/// day; or touch the wire where you are. One gesture, one object, never a
/// form. Screen readers get five plain buttons.
class _MoodPicker extends StatefulWidget {
  const _MoodPicker({required this.busy, required this.onPick});

  final bool busy;
  final ValueChanged<Mood> onPick;

  @override
  State<_MoodPicker> createState() => _MoodPickerState();
}

class _MoodPickerState extends State<_MoodPicker> {
  static const double _pearl = 36;
  static const double _height = 54;

  final _wire = GlobalKey();
  double _t = 0.5;
  bool _painted = false;
  bool _dragging = false;
  int _stop = 2;

  int get _nearest => (_t * 4).round().clamp(0, 4);

  AtchaGlaze _glaze(bool light) {
    if (!_painted) return AtchaGlaze.pearl;
    final pos = (_t * 4).clamp(0.0, 4.0);
    final i = pos.floor().clamp(0, 3);
    return AtchaGlaze.lerp(
      MoodOrb.glaze(Mood.values[i], light: light),
      MoodOrb.glaze(Mood.values[i + 1], light: light),
      pos - i,
    );
  }

  void _slide(double dx) {
    final box = _wire.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || box.size.width <= _pearl) return;
    final t = ((dx - _pearl / 2) / (box.size.width - _pearl)).clamp(0.0, 1.0);
    setState(() {
      _t = t;
      _painted = true;
    });
    if (_nearest != _stop) {
      _stop = _nearest;
      unawaited(HapticFeedback.selectionClick());
    }
  }

  void _commit(int index) {
    if (widget.busy) return;
    setState(() {
      _t = index / 4;
      _painted = true;
      _dragging = false;
      _stop = index;
    });
    widget.onPick(Mood.values[index]);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final light = colors.isLight;
    final x = -1 + 2 * _t;
    final name = _painted ? l10n.mood(Mood.values[_nearest]) : l10n.moodAsk;
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AtchaSpace.lg,
        AtchaSpace.sm + 2,
        AtchaSpace.lg,
        AtchaSpace.xs,
      ),
      decoration: BoxDecoration(
        color: context.veil(0.06),
        borderRadius: AtchaRadius.lgAll,
        border: Border.all(color: colors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.moodAsk,
            style: context.type.callout.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AtchaSpace.xs),
          GestureDetector(
            key: _wire,
            behavior: HitTestBehavior.opaque,
            onHorizontalDragStart: widget.busy
                ? null
                : (d) {
                    setState(() => _dragging = true);
                    _slide(d.localPosition.dx);
                  },
            onHorizontalDragUpdate: widget.busy
                ? null
                : (d) => _slide(d.localPosition.dx),
            onHorizontalDragEnd: widget.busy ? null : (_) => _commit(_nearest),
            onHorizontalDragCancel: () => setState(() => _dragging = false),
            child: SizedBox(
              height: _height,
              child: Stack(
                children: [
                  // The state's name, in serif, above the pearl.
                  Align(
                    alignment: Alignment(x.clamp(-0.72, 0.72), -1),
                    child: ExcludeSemantics(
                      child: AnimatedOpacity(
                        duration: context.motion.fast,
                        opacity: _painted ? 1 : 0,
                        child: Text(
                          name,
                          maxLines: 1,
                          style: context.type.momentSmall.copyWith(
                            fontSize: 15,
                            height: 1.2,
                            letterSpacing: 0,
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  // The wire: a hairline in the five pigments, with a small
                  // bead of colour at each place the pearl can rest.
                  Positioned(
                    left: _pearl / 2,
                    right: _pearl / 2,
                    top: 33,
                    child: ExcludeSemantics(
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            height: 3,
                            decoration: BoxDecoration(
                              borderRadius: AtchaRadius.pillAll,
                              gradient: LinearGradient(
                                colors: [
                                  for (final m in Mood.values)
                                    MoodOrb.glaze(m, light: light).body,
                                ],
                              ),
                            ),
                          ),
                          Positioned.fill(
                            top: -2.5,
                            bottom: -2.5,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                for (final m in Mood.values)
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: MoodOrb.glaze(
                                        m,
                                        light: light,
                                      ).body,
                                      border: Border.all(
                                        color: AtchaPigments.leadWhite
                                            .withValues(alpha: 0.55),
                                        width: 0.8,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // The pearl itself.
                  ExcludeSemantics(
                    child: AnimatedAlign(
                      duration: _dragging ? Duration.zero : context.motion.base,
                      curve: Curves.easeOutBack,
                      alignment: Alignment(x, 0.83),
                      child: RepaintBoundary(
                        child: AnimatedScale(
                          duration: context.motion.fast,
                          scale: _dragging ? 1.12 : 1,
                          child: Pearl(
                            glaze: _glaze(light),
                            size: _pearl,
                            gilded: _painted && !_dragging,
                            nacre: _painted ? 0.35 : 1,
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Five touch places and five plain buttons for assistive
                  // technology; a tap on the wire is one gesture.
                  Positioned.fill(
                    child: Row(
                      children: [
                        for (var i = 0; i < Mood.values.length; i++)
                          Expanded(
                            child: Semantics(
                              button: true,
                              label: l10n.mood(Mood.values[i]),
                              onTap: widget.busy ? null : () => _commit(i),
                              child: ExcludeSemantics(
                                child: GestureDetector(
                                  key: ValueKey('mood-${Mood.values[i].wire}'),
                                  behavior: HitTestBehavior.translucent,
                                  onTap: widget.busy ? null : () => _commit(i),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One state as a quiet chip: the orb, the words, an optional line.
class _StateChip extends StatelessWidget {
  const _StateChip({
    required this.mood,
    required this.title,
    this.detail,
    this.trailing,
    this.semanticPrefix,
    this.onPressed,
    this.partner = false,
  });

  final Mood mood;
  final String title;
  final String? detail;
  final String? trailing;
  final String? semanticPrefix;
  final VoidCallback? onPressed;
  final bool partner;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final body = Row(
      children: [
        MoodOrb(mood, size: 38, selected: !partner),
        const SizedBox(width: AtchaSpace.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: type.bodyStrong.copyWith(color: colors.textPrimary),
              ),
              if (detail != null)
                Text(
                  detail!,
                  style: type.footnote.copyWith(color: colors.textSecondary),
                ),
              if (trailing != null)
                Text(
                  trailing!,
                  style: type.footnote.copyWith(color: colors.rose),
                ),
            ],
          ),
        ),
        if (onPressed != null)
          Icon(AtchaIcons.edit, size: 16, color: colors.textTertiary),
      ],
    );
    final semantics = [?semanticPrefix, title, ?detail, ?trailing].join('. ');
    final box = Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AtchaSpace.lg,
        vertical: AtchaSpace.sm + 2,
      ),
      decoration: BoxDecoration(
        color: partner
            ? colors.rose.withValues(alpha: 0.08)
            : context.veil(0.06),
        borderRadius: AtchaRadius.lgAll,
        border: Border.all(
          color: partner
              ? colors.rose.withValues(alpha: 0.25)
              : colors.borderSubtle,
        ),
      ),
      child: body,
    );
    if (onPressed == null) {
      return Semantics(label: semantics, excludeSemantics: true, child: box);
    }
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: semantics,
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.lgAll,
      pressScale: context.motion.pressScaleSubtle,
      builder: (context, _) => box,
    );
  }
}

class _MoodChoice {
  const _MoodChoice(this.mood, this.need);

  final Mood? mood;
  final MoodNeed? need;
}

/// Change your state, add what would help, or take it back.
class _MoodSheet extends StatefulWidget {
  const _MoodSheet({this.current});

  final DailyMood? current;

  @override
  State<_MoodSheet> createState() => _MoodSheetState();
}

class _MoodSheetState extends State<_MoodSheet> {
  late Mood? _mood = widget.current?.mood;
  late MoodNeed? _need = widget.current?.need;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: AtchaSpace.xs,
          runSpacing: AtchaSpace.xs,
          children: [
            for (final m in Mood.values)
              AtchaPressable(
                onPressed: () => setState(() => _mood = m),
                semanticLabel: l10n.mood(m),
                selected: _mood == m,
                excludeChildSemantics: true,
                builder: (context, _) => Padding(
                  padding: const EdgeInsets.all(AtchaSpace.xs),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      MoodOrb(m, size: 38, selected: _mood == m),
                      const SizedBox(height: AtchaSpace.xxs),
                      Text(
                        l10n.mood(m),
                        style: context.type.caption.copyWith(
                          color: _mood == m
                              ? colors.textPrimary
                              : colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: AtchaSpace.lg),
        Text(
          l10n.moodNeedPrompt,
          style: context.type.subhead.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: AtchaSpace.sm),
        Wrap(
          spacing: AtchaSpace.sm,
          runSpacing: AtchaSpace.sm,
          children: [
            for (final n in MoodNeed.values)
              AtchaChip(
                label: l10n.need(n),
                selected: _need == n,
                onPressed: () => setState(() => _need = _need == n ? null : n),
              ),
          ],
        ),
        const SizedBox(height: AtchaSpace.xl),
        AtchaButton.primary(
          label: l10n.commonSave,
          onPressed: _mood == null
              ? null
              : () => Navigator.of(context).pop(_MoodChoice(_mood, _need)),
        ),
        if (widget.current != null) ...[
          const SizedBox(height: AtchaSpace.sm),
          AtchaButton.tertiary(
            label: l10n.moodClear,
            onPressed: () =>
                Navigator.of(context).pop(const _MoodChoice(null, null)),
          ),
        ],
      ],
    );
  }
}
