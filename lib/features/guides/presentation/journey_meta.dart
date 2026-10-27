import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../design/design.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../premium/presentation/widgets/atcha_plus_pill.dart';
import '../domain/guide.dart';

/// The facts of a journey, in the same places on every card.
///
/// [JourneyFacts] are two fixed slots, the same width whatever the words:
/// **how long** first, **how many steps** second, on one baseline, never
/// wrapping, with tabular figures so "5 dk" and "15 dk" keep their digits in
/// one column. [JourneyStateBadge] is where the couple is, kept apart: nothing
/// when they have not begun, a ring and "3/7" (or "Devam ediyor 3/7") while a
/// session is open, a check when they finished, the Atcha+ pill when it is
/// locked. The hierarchy of a card is title, why, how long, how many steps,
/// where we are; these are its last three, quiet by design.
///
/// [JourneyMeta] is the two together in one row (the featured card, the list
/// row and the intro page). The shelf card draws the facts at its foot and the
/// state in its eyebrow row, so the facts sit at the same height on every
/// card. Nothing here reads the width it is given (so it lives inside
/// intrinsic-height shelves): when large text leaves too little room, the
/// facts shrink as one piece instead of wrapping.
class JourneyFacts extends StatelessWidget {
  const JourneyFacts({
    super.key,
    required this.minutes,
    required this.steps,
    this.center = false,
  });

  final int minutes;
  final int steps;

  /// Centred (the intro page) instead of leading.
  final bool center;

  static const double _gap = AtchaSpace.md;
  static const double _iconGap = AtchaSpace.xs;

  static double _textWidth(BuildContext context, String text, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final w = painter.width;
    painter.dispose();
    return w;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fg = context.inkTertiary;
    final style = context.type.footnote.copyWith(
      color: fg,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final icon = AtchaIcons.scaled(context, 14);

    // A slot is as wide as its widest plausible words ("88 dk", "88 adım"),
    // so the second slot starts at the same x on every card.
    Widget slot(IconData glyph, String actual, String sample) {
      final width =
          icon +
          _iconGap +
          math.max(
            _textWidth(context, sample, style),
            _textWidth(context, actual, style),
          );
      return SizedBox(
        width: width,
        child: Row(
          children: [
            Icon(glyph, size: icon, color: fg),
            const SizedBox(width: _iconGap),
            Expanded(
              child: Text(
                actual,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.clip,
                style: style,
              ),
            ),
          ],
        ),
      );
    }

    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: center ? Alignment.center : AlignmentDirectional.centerStart,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          slot(
            AtchaIcons.waiting,
            l10n.guideMinutes(minutes),
            l10n.guideMinutes(88),
          ),
          const SizedBox(width: _gap),
          slot(
            AtchaIcons.steps,
            l10n.guideStepCount(steps),
            l10n.guideStepCount(88),
          ),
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
  });

  /// Set while a session is open (counts may be unknown: then only the word).
  final JourneyProgress? progress;

  /// Finished at least once.
  final bool done;

  /// Premium and not open to this couple.
  final bool locked;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final p = progress;
    if (locked) return AtchaPlusPill(onPaper: context.onPaper, dense: true);
    if (p != null) {
      final accent = context.onPaper
          ? colors.accentOnInverse
          : colors.accentPrimary;
      final counts = p.known ? l10n.journeyProgress(p.done, p.total) : null;
      return Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AtchaSpace.sm,
          vertical: AtchaSpace.xxs + 1,
        ),
        decoration: BoxDecoration(
          color: accent.withValues(alpha: 0.14),
          borderRadius: AtchaRadius.pillAll,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (counts != null) ...[
              _Ring(
                value: p.value,
                color: accent,
                size: AtchaIcons.scaled(context, 14),
              ),
              const SizedBox(width: AtchaSpace.xs),
            ],
            Text(
              [
                if (wide || counts == null) l10n.guideInProgressBadge,
                ?counts,
              ].join(' '),
              maxLines: 1,
              softWrap: false,
              style: type.caption.copyWith(
                color: accent,
                fontWeight: FontWeight.w700,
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
          Icon(
            AtchaIcons.successFill,
            size: AtchaIcons.scaled(context, 16),
            color: context.onPaper ? colors.onPaperSecondary : colors.sage,
          ),
          if (wide) ...[
            const SizedBox(width: AtchaSpace.xs),
            Text(
              l10n.guideCompletedBadge,
              maxLines: 1,
              softWrap: false,
              style: type.footnote.copyWith(color: context.inkTertiary),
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
  });

  /// The facts of a catalogued journey.
  JourneyMeta.of(
    GuideSummary guide, {
    Key? key,
    JourneyProgress? progress,
    bool center = false,
    bool wide = false,
    bool showBar = false,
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
    final facts = JourneyFacts(minutes: minutes, steps: steps, center: center);
    final state = JourneyStateBadge(
      progress: progress,
      done: done,
      locked: locked,
      wide: wide,
    );
    final p = progress;
    final accent = context.onPaper
        ? context.colors.accentOnInverse
        : context.colors.accentPrimary;
    final Widget row = center || !_hasState
        ? Column(
            crossAxisAlignment: center
                ? CrossAxisAlignment.center
                : CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              facts,
              if (_hasState) ...[const SizedBox(height: AtchaSpace.sm), state],
            ],
          )
        // The state goes to the far end of the line; when large text leaves
        // no room for both, it takes a line of its own (the facts never
        // shrink to make way for it).
        : Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AtchaSpace.sm,
            runSpacing: AtchaSpace.sm,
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
              padding: const EdgeInsets.only(top: AtchaSpace.sm),
              child: Align(
                alignment: center
                    ? Alignment.center
                    : AlignmentDirectional.centerStart,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: center ? 240 : 1000),
                  child: AtchaProgressBar(
                    value: p.value,
                    color: accent,
                    height: 3,
                  ),
                ),
              ),
            ),
        ],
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
      ..color = color.withValues(alpha: 0.28);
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
