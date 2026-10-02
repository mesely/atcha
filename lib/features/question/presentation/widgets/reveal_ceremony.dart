import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../../design/art/art.dart';
import '../../../../design/design.dart';

/// The reveal, as a ceremony rather than a database result.
///
///   0.00–0.35  the two circles drift together (a medium haptic as they
///              touch), the lens lights in champagne
///   0.35–0.62  your answer unveils: it rises, sharpens and settles
///   0.55–0.85  your partner's answer unveils beside it
///   0.85–1.00  what follows (agree/differ, guesses, reactions) arrives,
///              with the success haptic
///
/// Without [animate] (opened earlier) it renders its end state at once.
/// Under reduced motion it does too, and [onRevealed] still fires once.
class RevealCeremony extends StatefulWidget {
  const RevealCeremony({
    super.key,
    required this.yours,
    required this.theirs,
    required this.animate,
    this.after,
    this.sideBySide = false,
    this.onRevealed,
    this.motifLabel,
  });

  final Widget yours;
  final Widget theirs;

  /// Shown once both answers are open.
  final Widget? after;

  /// Short picks sit side by side; written answers stack.
  final bool sideBySide;
  final bool animate;
  final VoidCallback? onRevealed;
  final String? motifLabel;

  /// The full ceremony, standard motion.
  static const duration = Duration(milliseconds: 2600);

  @override
  State<RevealCeremony> createState() => _RevealCeremonyState();
}

class _RevealCeremonyState extends State<RevealCeremony>
    with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(
    vsync: this,
    duration: RevealCeremony.duration,
  );
  bool _met = false;
  bool _done = false;
  bool _played = false;

  @override
  void initState() {
    super.initState();
    _t.addListener(_beats);
    _t.addStatusListener((status) {
      if (status == AnimationStatus.completed && _played) _finish();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_t.isAnimating || _done || _t.value > 0) return;
    final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (widget.animate && !reduced) {
      _played = true;
      unawaited(_t.forward());
    } else {
      _t.value = 1;
      // Opened earlier: nothing to report. Reduced motion: the reveal
      // still happened, said once the end state is on screen.
      if (widget.animate) {
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => Future.microtask(_finish),
        );
      } else {
        _done = true;
      }
    }
  }

  void _beats() {
    if (!_met && _t.value >= 0.3) {
      _met = true;
      unawaited(AtchaHaptics.medium());
    }
  }

  void _finish() {
    if (_done || !mounted) return;
    _done = true;
    if (widget.animate) unawaited(AtchaHaptics.success());
    widget.onRevealed?.call();
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  static double _span(double t, double from, double to) =>
      ((t - from) / (to - from)).clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _t,
      builder: (context, _) {
        final t = _t.value;
        final meet = AtchaMotion.emphasizedDecelerate.transform(
          _span(t, 0, 0.35),
        );
        final first = _span(t, 0.35, 0.62);
        final second = _span(t, 0.55, 0.85);
        final rest = _span(t, 0.82, 1);

        final motif = Center(
          child: AtchaRevealMotif(
            progress: meet,
            size: const Size(
              AtchaSpace.x5l * 2 + AtchaSpace.x2l,
              AtchaSpace.x5l + AtchaSpace.lg,
            ),
            semanticLabel: widget.motifLabel,
          ),
        );

        final yours = _Unveil(progress: first, child: widget.yours);
        final theirs = _Unveil(progress: second, child: widget.theirs);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            motif,
            const SizedBox(height: AtchaSpace.lg),
            if (widget.sideBySide)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: yours),
                    const SizedBox(width: AtchaSpace.md),
                    Expanded(child: theirs),
                  ],
                ),
              )
            else ...[
              yours,
              const SizedBox(height: AtchaSpace.lg),
              theirs,
            ],
            if (widget.after != null)
              Opacity(
                opacity: rest,
                child: Transform.translate(
                  offset: Offset(0, (1 - rest) * AtchaSpace.lg),
                  child: widget.after,
                ),
              ),
          ],
        );
      },
    );
  }
}

/// One answer coming out of its envelope: from soft and low to sharp and
/// in place. Excluded from semantics until it starts to show.
class _Unveil extends StatelessWidget {
  const _Unveil({required this.progress, required this.child});

  final double progress;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = AtchaMotion.emphasizedDecelerate.transform(progress);
    if (p >= 1) return child;
    final blur = (1 - p) * AtchaSpace.md;
    return ExcludeSemantics(
      excluding: p < 0.5,
      child: Opacity(
        opacity: p,
        child: Transform.translate(
          offset: Offset(0, (1 - p) * AtchaSpace.x2l),
          child: Transform.scale(
            scale: 0.94 + 0.06 * p,
            child: ImageFiltered(
              imageFilter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

/// One revealed answer, as a voice: a sheet of paper with its owner's
/// circle. Yours is ivory and leans left; your partner's is warmed with
/// rose and leans right, the partner columns in paper.
class VoiceCard extends StatelessWidget {
  const VoiceCard({
    super.key,
    required this.name,
    required this.label,
    required this.role,
    required this.text,
    this.reaction,
    this.short = false,
  });

  final String name;
  final String label;
  final AvatarRole role;
  final String text;
  final AtchaReaction? reaction;

  /// A pick (option, scale, person): set large; text reads as a quote.
  final bool short;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final partner = role == AvatarRole.partner;
    final card = Container(
      padding: const EdgeInsets.fromLTRB(
        AtchaSpace.lg,
        AtchaSpace.lg,
        AtchaSpace.lg,
        AtchaSpace.xl,
      ),
      decoration: BoxDecoration(
        borderRadius: AtchaRadius.lgAll,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: partner
              ? [colors.blush, Color.lerp(colors.paper, colors.blush, 0.5)!]
              : [colors.paperHighlight, colors.paper],
        ),
        border: Border.all(
          color: partner
              ? colors.roseDeep.withValues(alpha: 0.25)
              : colors.paperBorder,
        ),
        boxShadow: colors.paperShadow,
      ),
      child: HeroScope(
        child: MergeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Avatar(initial: name, role: role, size: AtchaSpace.x2l),
                  const SizedBox(width: AtchaSpace.sm),
                  Expanded(
                    child: Text(
                      label,
                      style: type.caption.copyWith(
                        color: partner
                            ? colors.roseDeep
                            : colors.onPaperSecondary,
                      ),
                    ),
                  ),
                  if (reaction != null)
                    Semantics(
                      label: reaction!.label(context),
                      child: ArtObject(
                        AtchaObject.forReaction(reaction!.apiValue),
                        size: AtchaSpace.x2l + AtchaSpace.xs,
                        glow: false,
                        shadow: false,
                        objectScale: 0.82,
                        tilt: 0,
                      ).atchaPop(),
                    ),
                ],
              ),
              SizedBox(height: short ? AtchaSpace.lg : AtchaSpace.md),
              Text(
                text,
                style: (short ? type.title3 : type.quote).copyWith(
                  color: colors.onPaper,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (short) return card;
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: partner ? AtchaSpace.xl : 0,
        end: partner ? 0 : AtchaSpace.xl,
      ),
      child: Transform.rotate(angle: partner ? 0.008 : -0.008, child: card),
    );
  }
}

/// Agree / differ, said once and gently: sage when you landed on the same
/// thing, terracotta when you didn't. Ink-darkened so it reads on paper.
class AgreeLine extends StatelessWidget {
  const AgreeLine({super.key, required this.same});

  final bool same;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final base = same ? colors.sage : colors.terracotta;
    final ink = context.onPaper
        ? Color.lerp(base, colors.onPaper, 0.55)!
        : base;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        LensGlyph(together: same, color: ink),
        const SizedBox(width: AtchaSpace.sm),
        Text(
          same ? l10n.voicesSame : l10n.voicesDiffer,
          style: context.type.footnote.copyWith(
            color: ink,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

/// The brand's two circles as a tiny glyph: overlapping when you landed on
/// the same thing, apart when you didn't.
class LensGlyph extends StatelessWidget {
  const LensGlyph({super.key, required this.together, required this.color});

  final bool together;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final h = AtchaIcons.scaled(context, AtchaIcons.sizeSmall);
    return CustomPaint(
      size: Size(h * 2, h),
      painter: _LensPainter(together: together, color: color),
    );
  }
}

class _LensPainter extends CustomPainter {
  const _LensPainter({required this.together, required this.color});

  final bool together;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    // Two equal rings, the brand's two circles. Together they overlap and
    // the lens between them fills; apart they stand a gap from each other.
    final stroke = size.height * 0.1;
    final r = size.height / 2 - stroke;
    final cy = size.height / 2;
    final gap = together ? r * 1.1 : r * 2 + stroke * 3;
    final mid = size.width / 2;
    final a = Offset(mid - gap / 2, cy);
    final b = Offset(mid + gap / 2, cy);
    final ring = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    if (together) {
      final lens = Path.combine(
        PathOperation.intersect,
        Path()..addOval(Rect.fromCircle(center: a, radius: r)),
        Path()..addOval(Rect.fromCircle(center: b, radius: r)),
      );
      canvas.drawPath(lens, Paint()..color = color.withValues(alpha: 0.7));
    }
    canvas.drawCircle(a, r, ring);
    canvas.drawCircle(b, r, ring);
  }

  @override
  bool shouldRepaint(_LensPainter old) =>
      old.together != together || old.color != color;
}

/// Your reaction landing: the animated emoji plays once beside what you
/// said, your partner's reaction a quiet line under it.
class ReactionMoment extends StatelessWidget {
  const ReactionMoment({
    super.key,
    required this.reaction,
    required this.partnerName,
    this.partnerReaction,
  });

  final AtchaReaction reaction;
  final String partnerName;
  final AtchaReaction? partnerReaction;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    return Row(
      children: [
        AtchaLottie(
          AtchaAnimation.forReaction(reaction.apiValue),
          key: ValueKey(reaction),
          size: AtchaSpace.x4l,
          repeat: false,
          semanticLabel: reaction.label(context),
        ),
        const SizedBox(width: AtchaSpace.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.reactionYouSaid(reaction.label(context)),
                style: type.headline.copyWith(color: colors.textPrimary),
              ),
              if (partnerReaction != null)
                Text(
                  l10n.reactionPartnerSaid(
                    partnerName,
                    partnerReaction!.label(context),
                  ),
                  style: type.subhead.copyWith(color: colors.rose),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
