import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/analytics/analytics.dart';
import '../../../core/supabase/failure.dart';
import '../../../design/design.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../session/presentation/session_controller.dart';
import '../../today/presentation/today_controller.dart';
import '../data/presence.dart';
import '../data/together_repository.dart';
import '../domain/together.dart';
import 'couple_faces.dart';

/// A small glass orb, one tint per [Mood]: the same material as Atcha's
/// glass spheres, drawn here so it follows both themes without an asset.
class MoodOrb extends StatelessWidget {
  const MoodOrb(this.mood, {super.key, this.size = 28, this.selected = false});

  final Mood mood;
  final double size;
  final bool selected;

  static Color tint(BuildContext context, Mood mood) {
    final light = context.colors.isLight;
    return switch (mood) {
      Mood.bright => light ? const Color(0xFFE9A92B) : const Color(0xFFF0C890),
      Mood.good => light ? const Color(0xFFD9694F) : const Color(0xFFF4A9BA),
      Mood.calm => light ? const Color(0xFF5E9A86) : const Color(0xFF9CC8B4),
      Mood.tired => light ? const Color(0xFF8D7BB8) : const Color(0xFFB9A7DE),
      Mood.heavy => light ? const Color(0xFF6B4A5A) : const Color(0xFF8E6A7C),
    };
  }

  @override
  Widget build(BuildContext context) {
    final color = tint(context, mood);
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _OrbPainter(
          color: color,
          shadow: context.colors.shade(0.35),
          ring: selected ? context.ink : null,
        ),
      ),
    );
  }
}

class _OrbPainter extends CustomPainter {
  _OrbPainter({required this.color, required this.shadow, this.ring});

  final Color color;
  final Color shadow;
  final Color? ring;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.shortestSide / 2;
    final c = size.center(Offset.zero);
    final orb = r * 0.82;
    // Contact shadow.
    canvas.drawOval(
      Rect.fromCenter(
        center: c.translate(0, orb * 0.92),
        width: orb * 1.5,
        height: orb * 0.36,
      ),
      Paint()
        ..color = shadow
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, orb * 0.18),
    );
    // Body: lit from the top left, deepening toward the bottom right.
    final body = Rect.fromCircle(center: c, radius: orb);
    canvas.drawCircle(
      c,
      orb,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.45),
          radius: 1.05,
          colors: [
            Color.lerp(color, Colors.white, 0.55)!,
            color,
            Color.lerp(color, Colors.black, 0.32)!,
          ],
          stops: const [0, 0.55, 1],
        ).createShader(body),
    );
    // Inner rim light.
    canvas.drawCircle(
      c,
      orb * 0.94,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = orb * 0.08
        ..shader = LinearGradient(
          begin: Alignment.bottomRight,
          end: Alignment.topLeft,
          colors: [
            Colors.white.withValues(alpha: 0.35),
            Colors.white.withValues(alpha: 0),
          ],
        ).createShader(body),
    );
    // Specular highlight.
    canvas.drawOval(
      Rect.fromCenter(
        center: c.translate(-orb * 0.32, -orb * 0.42),
        width: orb * 0.62,
        height: orb * 0.36,
      ),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.7)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, orb * 0.06),
    );
    if (ring != null) {
      canvas.drawCircle(
        c,
        r - 1,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = ring!,
      );
    }
  }

  @override
  bool shouldRepaint(_OrbPainter old) =>
      old.color != color || old.ring != ring || old.shadow != shadow;
}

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
        const SizedBox(height: AtchaSpace.md),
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
class _MoodPicker extends StatelessWidget {
  const _MoodPicker({required this.busy, required this.onPick});

  final bool busy;
  final ValueChanged<Mood> onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AtchaSpace.lg,
        AtchaSpace.md,
        AtchaSpace.lg,
        AtchaSpace.sm,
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
          const SizedBox(height: AtchaSpace.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final m in Mood.values)
                Flexible(
                  child: AtchaPressable(
                    key: ValueKey('mood-${m.wire}'),
                    onPressed: busy ? null : () => onPick(m),
                    semanticLabel: l10n.mood(m),
                    excludeChildSemantics: true,
                    builder: (context, state) => Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AtchaSpace.xxs,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AnimatedScale(
                            scale: state.highlighted ? 1.18 : 1,
                            duration: context.motion.fast,
                            curve: Curves.easeOutBack,
                            child: MoodOrb(m, size: 34),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.mood(m),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            style: context.type.caption.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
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
        MoodOrb(mood, size: 30),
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
