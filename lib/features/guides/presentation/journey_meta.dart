import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../design/design.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../play/presentation/hub/atolye_looks.dart';
import '../../premium/presentation/widgets/atcha_plus_pill.dart';
import '../domain/guide.dart';

/// Where the couple is in a journey, the same on every card.
///
/// [JourneyStateBadge] draws nothing when they have not begun, a ring that
/// fills (and "Devam ediyor") while a session is open, a check when they
/// finished, the Atcha+ pill when it is locked. How long a journey takes and
/// how many steps it has are not spelled out.
///
/// [JourneyMeta] is the badge or, on [showBar] with counts known, a hairline
/// of progress in its place (the featured paper and the intro page). [JourneyMeta.visible]
/// says whether it draws anything, so a caller leaves no gap for it.
/// Where the couple is in a journey: draws nothing when there is nothing to
/// say. A ring and "Devam ediyor" while open; a check, and with [wide]
/// "Tamamladınız", when done. Never a count in words.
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
            if (p.known) ...[
              _Ring(
                value: p.value,
                color: onPaper ? at.ink : tone.ink,
                size: 14,
              ),
              const SizedBox(width: 6),
            ],
            Text(
              l10n.guideInProgressBadge,
              maxLines: 1,
              softWrap: false,
              style: AtType.cap.copyWith(
                color: fg,
                fontWeight: FontWeight.w600,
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

/// The state of a journey (leading, or [center]ed) and, with [showBar], a
/// hairline of progress under it.
class JourneyMeta extends StatelessWidget {
  const JourneyMeta({
    super.key,
    this.progress,
    this.done = false,
    this.locked = false,
    this.center = false,
    this.wide = false,
    this.showBar = false,
    this.onPaper = false,
    this.hue = AtHue.cini,
  });

  /// The state of a catalogued journey.
  JourneyMeta.of(
    GuideSummary guide, {
    Key? key,
    JourneyProgress? progress,
    bool center = false,
    bool wide = false,
    bool showBar = false,
    bool onPaper = false,
  }) : this(
         key: key,
         progress: guide.activeSessionId == null
             ? null
             : (progress ?? const JourneyProgress(done: 0, total: 0)),
         done: guide.activeSessionId == null && guide.completedCount > 0,
         locked: guide.locked && guide.activeSessionId == null,
         center: center,
         wide: wide,
         showBar: showBar,
         onPaper: onPaper,
         hue: journeyLook(guide.category).$2,
       );

  final JourneyProgress? progress;
  final bool done;
  final bool locked;
  final bool center;

  /// Spell the state out ("Devam ediyor 3/7") rather than ring and "3/7".
  final bool wide;
  final bool showBar;
  final bool onPaper;
  final AtHue hue;

  /// Draws something: the journey is open, done or locked.
  bool get visible => locked || progress != null || done;

  /// What a screen reader says for the state, or null when there is none.
  String? semanticLabel(AppLocalizations l10n) =>
      stateLabel(l10n, progress: progress, done: done, locked: locked);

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
    if (!visible) return const SizedBox.shrink();
    final state = JourneyStateBadge(
      progress: progress,
      done: done,
      locked: locked,
      wide: wide,
      onPaper: onPaper,
      hue: hue,
    );
    final p = progress;
    // A bar that shows how far you are says "in progress" on its own: the
    // word would only repeat it.
    final bar = showBar && p != null && p.known;
    return Semantics(
      container: true,
      label: semanticLabel(context.l10n),
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: center
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (bar)
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: center ? 240 : 1000),
              child: JourneyBar(value: p.value, hue: hue, onPaper: onPaper),
            )
          else
            state,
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
