import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';

import '../../../design/design.dart';
import '../../../l10n/locale_registry.dart';
import 'weekly_data.dart';

/// Birlikte ritim: the days this week on which you both answered something.
///
/// Gentle by design: a week starts empty and fills, nothing carries over,
/// nothing is lost, there is no streak to break and no reminder that a day
/// was missed. A day you answered together is a small hand-cut heart on a
/// blob of the section's colour; a quiet day is a stitched ring, nothing
/// more. It is read as "quiet".
class WeekRhythm extends StatelessWidget {
  const WeekRhythm(
    this.week, {
    super.key,
    this.today,
    this.compact = false,
    this.onPaper,
  });
  final WeekSummary week;

  /// One row (small marks and the sentence) for the Biz card, which must
  /// stay above the tab bar on a small phone.
  final bool compact;

  /// The couple's day (tests pass one; otherwise the phone's date).
  final DateTime? today;

  /// Drawn on a paper (ink) or on the canvas (ivory). Null reads the
  /// surrounding old-style paper scope; the Atölye paper says so itself.
  final bool? onPaper;

  /// Days this week with at least one answer the two of you opened together.
  static int connectedDays(WeekSummary week) =>
      week.days.where((d) => ((d['count'] as num?) ?? 0) > 0).length;

  @override
  Widget build(BuildContext c) {
    // Older summaries have no per-day data: say nothing rather than "fresh".
    if (week.days.isEmpty) return const SizedBox.shrink();
    final at = c.at;
    final paper = onPaper ?? c.onPaper;
    final fg = paper ? at.ink : at.ivory;
    final fg2 = paper ? at.ink2 : at.ivory2;
    final fg3 = paper ? at.ink3 : at.ivory3;
    final locale = Localizations.localeOf(c).toString();
    final now = today ?? DateTime.now();
    final todayKey = DateTime(now.year, now.month, now.day);
    final days = [
      for (var i = 0; i < 7; i++)
        (
          date: week.start.add(Duration(days: i)),
          met:
              i < week.days.length &&
              ((week.days[i]['count'] as num?) ?? 0) > 0,
        ),
    ];
    final count = days.where((d) => d.met).length;
    final summary = count == 0 ? c.l10n.rhythmFresh : c.l10n.rhythmDays(count);
    final dayName = DateFormat('EEEE', locale);
    final initial = DateFormat('EEEEE', locale);
    final spoken = [
      for (final d in days)
        d.met
            ? c.l10n.rhythmDayMet(dayName.format(d.date))
            : c.l10n.rhythmDayQuiet(dayName.format(d.date)),
    ];
    final sentence = AtType.small.copyWith(color: fg, fontSize: 13);
    return Semantics(
      container: true,
      label: '${c.l10n.rhythmTitle}. $summary. ${spoken.join(', ')}',
      child: ExcludeSemantics(
        child: compact
            ? Row(
                children: [
                  for (final (i, d) in days.indexed) ...[
                    if (i > 0) const SizedBox(width: 5),
                    _Mark(met: d.met, size: 14, index: i, quiet: fg3),
                  ],
                  const SizedBox(width: 10),
                  // The sentence keeps the room its longest translation
                  // needs here, so the card is one height in every
                  // language on this phone.
                  Expanded(
                    child: LayoutBuilder(
                      builder: (c, bounds) => ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: ReservedText.sharedHeight(
                            c,
                            [
                              for (final l in everyAtchaL10n)
                                count == 0
                                    ? l.rhythmFresh
                                    : l.rhythmDays(count),
                            ],
                            sentence,
                            width: bounds.maxWidth,
                            minLines: 2,
                          ),
                        ),
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            summary,
                            style: sentence,
                            strutStyle: ReservedText.strut(sentence),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AtEyebrow(c.l10n.rhythmTitle, color: fg2),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      for (final (i, d) in days.indexed)
                        _Day(
                          letter: initial.format(d.date),
                          met: d.met,
                          index: i,
                          isToday:
                              DateTime(d.date.year, d.date.month, d.date.day) ==
                              todayKey,
                          fg: fg,
                          fg2: fg2,
                          quiet: fg3,
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    summary,
                    style: AtType.small.copyWith(color: fg),
                    textScaler: MediaQuery.textScalerOf(c)
                        .clamp(maxScaleFactor: 1.6),
                  ),
                ],
              ),
      ),
    );
  }
}

/// A day. Met or quiet is told by shape (a heart on a blob against a
/// stitched ring), never by colour alone.
class _Mark extends StatelessWidget {
  const _Mark({
    required this.met,
    required this.size,
    required this.index,
    required this.quiet,
    this.emphasis = false,
  });

  final bool met;
  final bool emphasis;
  final double size;
  final int index;
  final Color quiet;

  static const _blobs = ['a', 'b', 'c', 'd', 'a', 'c', 'b'];

  @override
  Widget build(BuildContext c) {
    final at = c.at;
    final hue = at.hue(AtHue.nar).ink;
    if (!met) {
      return SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _StitchRing(color: quiet, width: emphasis ? 2 : 1.4),
        ),
      );
    }
    final blob = _blobs[index % _blobs.length];
    if (size < 20) {
      return SizedBox(
        width: size,
        height: size,
        child: SvgPicture.asset(
          'assets/atcha/icons/blob_$blob.svg',
          colorFilter: ColorFilter.mode(hue, BlendMode.srcIn),
        ),
      );
    }
    return SizedBox(
      width: size,
      height: size,
      child: AtIcon(
        AtIcons.heart,
        size: size * .74,
        color: at.ink,
        blob: blob,
        blobColor: hue,
      ),
    );
  }
}

/// A dashed ring, the stitching of a paper bent into a circle.
class _StitchRing extends CustomPainter {
  const _StitchRing({required this.color, required this.width});

  final Color color;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final r = (math.min(size.width, size.height) - width) / 2;
    final path = Path()
      ..addOval(Rect.fromCircle(center: size.center(Offset.zero), radius: r));
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    final dash = math.max(2.4, r * .34);
    final gap = math.max(2.0, r * .26);
    for (final m in path.computeMetrics()) {
      var d = 0.0;
      while (d < m.length) {
        canvas.drawPath(m.extractPath(d, math.min(d + dash, m.length)), paint);
        d += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(_StitchRing old) =>
      old.color != color || old.width != width;
}

class _Day extends StatelessWidget {
  const _Day({
    required this.letter,
    required this.met,
    required this.index,
    required this.isToday,
    required this.fg,
    required this.fg2,
    required this.quiet,
  });
  final String letter;
  final bool met, isToday;
  final int index;
  final Color fg, fg2, quiet;

  @override
  Widget build(BuildContext c) => Column(
    children: [
      _Mark(met: met, size: 28, index: index, quiet: quiet, emphasis: isToday),
      const SizedBox(height: 4),
      Text(
        letter,
        style: AtType.cap.copyWith(
          color: isToday ? fg : fg2,
          fontWeight: isToday ? FontWeight.w700 : null,
        ),
        textScaler: MediaQuery.textScalerOf(c).clamp(maxScaleFactor: 1.4),
      ),
    ],
  );
}
