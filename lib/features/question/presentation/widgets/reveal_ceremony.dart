import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../design/art/art.dart';
import '../../../../design/art/pigments.dart';
import '../../../../design/design.dart';
import '../../../discuss/presentation/widgets/result_faces.dart';

/// The reveal: the two of you meet, your answer comes first, then your
/// partner's a beat later, then whatever sits with them (notes, reactions).
/// Calm and short (about a second), never a prize: the motion says "we are
/// finding out together". Reduced motion renders the final state and reports
/// the reveal once.
class RevealCeremony extends StatefulWidget {
  const RevealCeremony({
    super.key,
    required this.yours,
    required this.theirs,
    required this.animate,
    this.yoursNote,
    this.theirsNote,
    this.after,
    this.sideBySide = false,
    this.onRevealed,
    this.motifLabel,
  });

  final Widget yours;
  final Widget theirs;

  /// The note under each answer, when its writer added one. Side by side the
  /// notes sit in a row of their own beneath the two cards, so the cards stay
  /// the same height whichever of you wrote one.
  final Widget? yoursNote;
  final Widget? theirsNote;

  /// Shown once both answers are open.
  final Widget? after;

  /// Short picks sit side by side; written answers stack.
  final bool sideBySide;
  final bool animate;
  final VoidCallback? onRevealed;
  final String? motifLabel;

  /// Short enough to never block; long enough to be felt.
  static const duration = Duration(milliseconds: 1000);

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
  bool _theirsLanded = false;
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
    // Your partner's answer arrives: one light tap.
    if (!_theirsLanded && _t.value >= 0.58) {
      _theirsLanded = true;
      unawaited(AtchaHaptics.light());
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
        final first = _span(t, 0.12, 0.5);
        final second = _span(t, 0.42, 0.82);
        final rest = AtchaMotion.emphasizedDecelerate.transform(
          _span(t, 0.78, 1),
        );

        // When the two circles meet, a bloom of soft light opens behind
        // them and settles: the one moment of ceremony.
        final bloom = math.sin(math.pi * _span(t, 0.05, 0.75));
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
        final glow = IgnorePointer(
          child: Opacity(
            opacity: bloom.clamp(0.0, 1.0),
            child: Container(
              height: 170,
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  radius: 0.62,
                  colors: [
                    AtchaPigments.pearlRose.withValues(alpha: 0.36),
                    AtchaPigments.pearlRose.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
        );

        final yours = _Unveil(progress: first, child: widget.yours);
        final theirs = _Unveil(progress: second, child: widget.theirs);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [if (widget.animate) glow, motif],
            ),
            const SizedBox(height: AtchaSpace.lg),
            // Short picks face each other; at large text they stack like
            // written answers, so no word breaks inside itself.
            if (widget.sideBySide &&
                MediaQuery.textScalerOf(context).scale(13) <= 19.5) ...[
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: yours),
                    const SizedBox(width: AtchaSpace.md),
                    Expanded(child: theirs),
                  ],
                ),
              ),
              if (widget.yoursNote != null || widget.theirsNote != null)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _Unveil(
                        progress: first,
                        child: widget.yoursNote ?? const SizedBox.shrink(),
                      ),
                    ),
                    const SizedBox(width: AtchaSpace.md),
                    Expanded(
                      child: _Unveil(
                        progress: second,
                        child: widget.theirsNote ?? const SizedBox.shrink(),
                      ),
                    ),
                  ],
                ),
            ] else ...[
              yours,
              if (widget.yoursNote != null)
                _Unveil(progress: first, child: widget.yoursNote!),
              const SizedBox(height: AtchaSpace.lg),
              theirs,
              if (widget.theirsNote != null)
                _Unveil(progress: second, child: widget.theirsNote!),
            ],
            if (widget.after != null)
              Opacity(opacity: 0.12 + 0.88 * rest, child: widget.after),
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
    return Opacity(
      opacity: 0.12 + 0.88 * p,
      child: Transform.translate(offset: Offset(0, (1 - p) * 14), child: child),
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
    this.short = false,
    this.visual,
  });

  final String name;
  final String label;
  final AvatarRole role;
  final String text;

  /// Shown instead of [text] when the answer is a picture (Kaç Kalp?'s
  /// hearts); it carries its own semantics.
  final Widget? visual;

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
              // You read from the left, your partner mirrors to the right. The
              // face sits in a header of fixed height, so it is at the same
              // place whatever the answer below says.
              ResultVoiceHeader(
                name: name,
                label: label,
                role: role,
                nameColor: partner ? colors.roseDeep : colors.onPaperSecondary,
              ),
              SizedBox(height: short ? AtchaSpace.lg : AtchaSpace.md),
              visual ??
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
    // A soft tinted pill, not a control: a check when you landed together,
    // a sparkle when you didn't (a difference is something to talk about).
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AtchaSpace.md,
          vertical: AtchaSpace.xs + 2,
        ),
        decoration: BoxDecoration(
          color: base.withValues(alpha: context.onPaper ? 0.16 : 0.14),
          borderRadius: AtchaRadius.pillAll,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              same ? AtchaIcons.checkFill : AtchaIcons.sparkleFill,
              size: AtchaIcons.sizeSmall,
              color: ink,
            ),
            const SizedBox(width: AtchaSpace.xs + 2),
            Flexible(
              child: Text(
                same ? l10n.voicesSame : l10n.voicesDiffer,
                style: context.type.footnote.copyWith(
                  color: ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
