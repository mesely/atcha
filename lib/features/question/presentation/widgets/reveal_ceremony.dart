import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../design/design.dart';
import 'session_faces.dart';
import 'stacked_pair.dart';

/// The reveal: the two of you meet, your answer comes first, then your
/// partner's a beat later, then whatever sits with them (notes, reactions).
/// Calm and short (about a second), never a prize: the motion says "we are
/// finding out together". The answers are two taped papers, yours a little
/// aslant to the left, your partner's to the right, the second tucked under
/// the first's lower edge. Reduced motion renders the final state and reports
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

  /// Two equal cards in a row instead of the stacked pair (a surface that has
  /// no room for the tilt).
  final bool sideBySide;
  final bool animate;
  final VoidCallback? onRevealed;

  /// Said once to a screen reader when the answers open.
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
        final first = _span(t, 0.12, 0.5);
        final second = _span(t, 0.42, 0.82);
        final rest = AtchaMotion.emphasizedDecelerate.transform(
          _span(t, 0.78, 1),
        );
        final yours = _Unveil(progress: first, child: widget.yours);
        final theirs = _Unveil(progress: second, child: widget.theirs);
        final large = MediaQuery.textScalerOf(context).scale(13) > 19.5;

        final Widget pair;
        if (widget.sideBySide && !large) {
          pair = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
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
            ],
          );
        } else {
          // The board's papers are 262 px on a 342 px column; at large text
          // they take the width, so no word breaks inside itself.
          pair = LayoutBuilder(
            builder: (context, c) {
              final w = large
                  ? c.maxWidth - 24
                  : (c.maxWidth * 0.766).clamp(220.0, 300.0);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  StackedPair(
                    overlap: 12,
                    first: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: SizedBox(width: w, child: yours),
                    ),
                    second: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: SizedBox(width: w, child: theirs),
                    ),
                  ),
                  if (widget.yoursNote != null)
                    _Unveil(progress: first, child: widget.yoursNote!),
                  if (widget.theirsNote != null)
                    _Unveil(progress: second, child: widget.theirsNote!),
                ],
              );
            },
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.motifLabel != null && widget.animate)
              Semantics(
                liveRegion: true,
                label: widget.motifLabel,
                child: const SizedBox(height: 0),
              ),
            pair,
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

/// One revealed answer, as a voice: a sheet of paper held by a strip of tape,
/// with its owner's round face and name over what they said. Yours leans a
/// little to the left under a rose tape, your partner's to the right under a
/// çini one.
class VoiceCard extends StatelessWidget {
  const VoiceCard({
    super.key,
    required this.name,
    required this.label,
    required this.role,
    required this.text,
    this.short = false,
    this.visual,
    this.note,
    this.tilt,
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

  /// The note its writer left under the answer, inside the paper.
  final Widget? note;

  /// Degrees; the paper's own lean when null (−2 for you, +1.6 for them).
  final double? tilt;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final partner = role == AvatarRole.partner;
    return AtPaper(
      tilt: tilt ?? (partner ? 1.6 : -2),
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      tapes: [
        if (partner)
          const AtTapeSpec(AtHue.cini, right: 22, top: -11, tilt: 5, width: 64)
        else
          const AtTapeSpec(AtHue.rose, left: 20, top: -11, tilt: -4, width: 64),
      ],
      child: HeroScope(
        child: MergeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // The face sits in a header of fixed height, so it is at the
              // same place whatever the answer below says.
              SizedBox(
                height: 28,
                child: Row(
                  children: [
                    SessionFace(partner: partner, size: 28, onPaper: true),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AtType.rowTitle.copyWith(
                          fontSize: 13,
                          height: 18 / 13,
                          color: at.ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: short ? 14 : 10),
              visual ??
                  Text(
                    text,
                    style: short
                        ? AtType.h3.copyWith(
                            fontSize: 24,
                            height: 30 / 24,
                            color: at.ink,
                          )
                        : AtType.lead.copyWith(
                            fontSize: 19,
                            height: 26 / 19,
                            color: at.ink,
                          ),
                  ),
              if (note != null) ...[const SizedBox(height: 10), note!],
            ],
          ),
        ),
      ),
    );
  }
}

/// Agree / differ, said once and gently, in a quiet chip: a check when you
/// landed on the same thing, a smile when you didn't (a difference is
/// something to talk about).
class AgreeLine extends StatelessWidget {
  const AgreeLine({super.key, required this.same});

  final bool same;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Center(
      child: AtChip(
        same ? l10n.voicesSame : l10n.voicesDiffer,
        icon: same ? AtIcons.check : AtIcons.smile,
      ),
    );
  }
}
