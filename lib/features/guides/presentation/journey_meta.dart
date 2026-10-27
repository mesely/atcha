import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../design/design.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../play/presentation/hub/atolye_looks.dart';
import '../../premium/presentation/widgets/atcha_plus_pill.dart';
import '../domain/guide.dart';

/// The facts of a journey, in the same places on every card.
///
/// [JourneyFacts] are two chips in fixed slots, the same width whatever the
/// words: **how long** first (with the clock), **how many steps** second, on
/// one baseline, never wrapping, with tabular figures so "5 dk" and "15 dk"
/// keep their digits in one column. [JourneyStateBadge] is where the couple
/// is, kept apart: nothing when they have not begun, a ring and "3/7" (or
/// "Devam ediyor 3/7") while a session is open, a check when they finished,
/// the Atcha+ pill when it is locked. The hierarchy of a card is title, why,
/// how long, how many steps, where we are; these are its last three, quiet by
/// design.
///
/// [JourneyMeta] is the two together in one place (a list row, the featured
/// paper and the intro page). Nothing here reads the width it is given (so it
/// lives inside intrinsic-height rows): when large text leaves too little
/// room, the facts shrink as one piece instead of wrapping.
class JourneyFacts extends StatelessWidget {
  const JourneyFacts({
    super.key,
    required this.minutes,
    required this.steps,
    this.center = false,
    this.onPaper = false,
    this.dense = false,
  });

  final int minutes;
  final int steps;

  /// Centred (the intro page) instead of leading.
  final bool center;

  /// On paper (ink on a light ground) instead of on the canvas.
  final bool onPaper;

  /// Plain words in the same two slots, no chips: for a list row.
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: center ? Alignment.center : AlignmentDirectional.centerStart,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _FactChip(
            icon: AtIcons.clock,
            text: l10n.guideMinutes(minutes),
            sample: l10n.guideMinutes(88),
            onPaper: onPaper,
            dense: dense,
          ),
          SizedBox(width: dense ? 14 : 10),
          _FactChip(
            text: l10n.guideStepCount(steps),
            sample: l10n.guideStepCount(88),
            onPaper: onPaper,
            dense: dense,
          ),
        ],
      ),
    );
  }
}

/// One fact as a chip whose width is its widest plausible words ("88 dk",
/// "88 adım"), so the second chip starts at the same x on every card.
class _FactChip extends StatelessWidget {
  const _FactChip({
    required this.text,
    required this.sample,
    required this.onPaper,
    required this.dense,
    this.icon,
  });

  final String text;
  final String sample;
  final String? icon;
  final bool onPaper;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final fg = onPaper ? at.ink : at.ivory;
    final style = AtType.cap.copyWith(
      color: dense ? (onPaper ? at.ink2 : at.ivory3) : fg,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    double measure(String s) {
      final p = TextPainter(
        text: TextSpan(text: s, style: style),
        textDirection: TextDirection.ltr,
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      )..layout();
      final w = p.width;
      p.dispose();
      return w;
    }

    final words = math.max(measure(sample), measure(text));
    if (dense) {
      // Plain words in a slot as wide as the widest plausible ones.
      return SizedBox(
        width: (icon == null ? 0 : 20) + words,
        child: Row(
          children: [
            if (icon != null) ...[
              AtIcon(icon!, size: 14, color: style.color),
              const SizedBox(width: 6),
            ],
            Text(text, maxLines: 1, softWrap: false, style: style),
          ],
        ),
      );
    }
    final inner = (icon == null ? 0 : 22) + words;
    // 30 high, and taller when the text is: a chip never cuts its words.
    return Container(
      constraints: const BoxConstraints(minHeight: 30),
      width: inner + (icon == null ? 28 : 24),
      padding: const EdgeInsets.symmetric(vertical: 4),
      alignment: Alignment.center,
      decoration: ShapeDecoration(
        color: fg.withValues(alpha: onPaper ? .06 : .08),
        shape: StadiumBorder(
          side: BorderSide(color: fg.withValues(alpha: .2), width: 1.2),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            AtIcon(icon!, size: 16, color: onPaper ? at.ink2 : at.ivory2),
            const SizedBox(width: 6),
          ],
          Text(text, maxLines: 1, softWrap: false, style: style),
        ],
      ),
    );
  }
}

/// Where the couple is in a journey: draws nothing when there is nothing to
/// say. [wide] spells it out ("Devam ediyor 3/7", "Tamamladınız"); otherwise
/// it is the ring and "3/7", or a check.
class JourneyStateBadge extends StatelessWidget {
  const JourneyStateBadge({
    super.key,
    this.progress,
    this.done = false,
    this.locked = false,
    this.wide = false,
    this.onPaper = false,
    this.hue = AtHue.cini,
  });

  /// Set while a session is open (counts may be unknown: then only the word).
  final JourneyProgress? progress;

  /// Finished at least once.
  final bool done;

  /// Premium and not open to this couple.
  final bool locked;
  final bool wide;
  final bool onPaper;

  /// The journey's own hue (a ring and a tint).
  final AtHue hue;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    final p = progress;
    if (locked) return AtchaPlusPill(onPaper: onPaper, dense: true);
    final tone = at.hue(hue);
    final fg = onPaper ? at.ink : at.ivory;
    if (p != null) {
      final counts = p.known ? l10n.journeyProgress(p.done, p.total) : null;
      return Container(
        height: 26,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: tone.ink.withValues(alpha: onPaper ? .22 : .18),
          borderRadius: BorderRadius.circular(13),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (counts != null) ...[
              _Ring(
                value: p.value,
                color: onPaper ? at.ink : tone.ink,
                size: 14,
              ),
              const SizedBox(width: 6),
            ],
            Text(
              [
                if (wide || counts == null) l10n.guideInProgressBadge,
                ?counts,
              ].join(' '),
              maxLines: 1,
              softWrap: false,
              style: AtType.cap.copyWith(
                color: fg,
                fontWeight: FontWeight.w600,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      );
    }
    if (done) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AtIcon(AtIcons.check, size: 18, color: onPaper ? at.ink2 : tone.deep),
          if (wide) ...[
            const SizedBox(width: 6),
            Text(
              l10n.guideCompletedBadge,
              maxLines: 1,
              softWrap: false,
              style: AtType.cap.copyWith(color: onPaper ? at.ink2 : at.ivory2),
            ),
          ],
        ],
      );
    }
    return const SizedBox.shrink();
  }
}

/// The facts and the state of a journey in one place: how long and how many
/// steps in their fixed slots, the state at the trailing end (or under them
/// when [center]ed), and, with [showBar], a hairline of progress.
class JourneyMeta extends StatelessWidget {
  const JourneyMeta({
    super.key,
    required this.minutes,
    required this.steps,
    this.progress,
    this.done = false,
    this.locked = false,
    this.center = false,
    this.wide = false,
    this.showBar = false,
    this.onPaper = false,
    this.dense = false,
    this.hue = AtHue.cini,
  });

  /// The facts of a catalogued journey.
  JourneyMeta.of(
    GuideSummary guide, {
    Key? key,
    JourneyProgress? progress,
    bool center = false,
    bool wide = false,
    bool showBar = false,
    bool onPaper = false,
    bool dense = false,
  }) : this(
         key: key,
         minutes: guide.minutes,
         steps: guide.stepCount,
         progress: guide.activeSessionId == null
             ? null
             : (progress ?? const JourneyProgress(done: 0, total: 0)),
         done: guide.activeSessionId == null && guide.completedCount > 0,
         locked: guide.locked && guide.activeSessionId == null,
         center: center,
         wide: wide,
         showBar: showBar,
         onPaper: onPaper,
         dense: dense,
         hue: journeyLook(guide.category).$2,
       );

  final int minutes;
  final int steps;
  final JourneyProgress? progress;
  final bool done;
  final bool locked;
  final bool center;

  /// Spell the state out ("Devam ediyor 3/7") rather than ring and "3/7".
  final bool wide;
  final bool showBar;
  final bool onPaper;

  /// Plain words instead of chips for the facts (a list row).
  final bool dense;
  final AtHue hue;

  bool get _hasState => locked || progress != null || done;

  /// What a screen reader says for the facts and the state.
  String semanticLabel(AppLocalizations l10n) => [
    l10n.guideMinutes(minutes),
    l10n.guideStepCount(steps),
    ?stateLabel(l10n, progress: progress, done: done, locked: locked),
  ].join(', ');

  /// The state in words, or null when there is none.
  static String? stateLabel(
    AppLocalizations l10n, {
    JourneyProgress? progress,
    bool done = false,
    bool locked = false,
  }) {
    if (locked) return l10n.playLockedPremium;
    if (progress != null) {
      return progress.known
          ? l10n.journeyProgressSemantics(progress.done, progress.total)
          : l10n.guideInProgressBadge;
    }
    if (done) return l10n.guideCompletedBadge;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final facts = JourneyFacts(
      minutes: minutes,
      steps: steps,
      center: center,
      onPaper: onPaper,
      dense: dense,
    );
    final state = JourneyStateBadge(
      progress: progress,
      done: done,
      locked: locked,
      wide: wide,
      onPaper: onPaper,
      hue: hue,
    );
    final p = progress;
    final Widget row = center || !_hasState
        ? Column(
            crossAxisAlignment: center
                ? CrossAxisAlignment.center
                : CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              facts,
              if (_hasState) ...[const SizedBox(height: 10), state],
            ],
          )
        // The state goes to the far end of the line; when large text leaves
        // no room for both, it takes a line of its own (the facts never
        // shrink to make way for it).
        : Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 8,
            children: [facts, state],
          );
    return Semantics(
      container: true,
      label: semanticLabel(context.l10n),
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          row,
          if (showBar && p != null && p.known)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Align(
                alignment: center
                    ? Alignment.center
                    : AlignmentDirectional.centerStart,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: center ? 240 : 1000),
                  child: JourneyBar(value: p.value, hue: hue, onPaper: onPaper),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A thin line of progress: a track and the part done in the journey's hue
/// (the board's step segments, as one piece).
class JourneyBar extends StatelessWidget {
  const JourneyBar({
    super.key,
    required this.value,
    this.hue = AtHue.cini,
    this.onPaper = false,
  });

  /// 0 to 1.
  final double value;
  final AtHue hue;
  final bool onPaper;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final tone = at.hue(hue);
    return ExcludeSemantics(
      child: Container(
        height: 4,
        decoration: BoxDecoration(
          color: (onPaper ? at.ink : at.ivory).withValues(alpha: .14),
          borderRadius: BorderRadius.circular(2),
        ),
        alignment: AlignmentDirectional.centerStart,
        child: FractionallySizedBox(
          widthFactor: value.clamp(0.0, 1.0),
          heightFactor: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: onPaper ? at.ink2 : tone.ink,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
      ),
    );
  }
}

/// A small ring that fills as the journey goes on.
class _Ring extends StatelessWidget {
  const _Ring({required this.value, required this.color, required this.size});

  final double value;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: CustomPaint(painter: _RingPainter(value, color)),
  );
}

class _RingPainter extends CustomPainter {
  const _RingPainter(this.value, this.color);

  final double value;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 2.0;
    final rect = (Offset.zero & size).deflate(stroke / 2);
    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = color.withValues(alpha: 0.32);
    canvas.drawArc(rect, 0, math.pi * 2, false, track);
    if (value <= 0) return;
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = stroke
      ..color = color;
    canvas.drawArc(rect, -math.pi / 2, math.pi * 2 * value, false, arc);
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.value != value || old.color != color;
}
