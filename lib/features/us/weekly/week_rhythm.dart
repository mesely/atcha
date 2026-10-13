import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../design/design.dart';
import '../../../l10n/locale_registry.dart';
import 'weekly_data.dart';

/// Birlikte ritim: the days this week on which you both answered something.
///
/// Gentle by design: a week starts empty and fills, nothing carries over,
/// nothing is lost, there is no streak to break and no reminder that a day
/// was missed. A quiet day is drawn as an open dot and read as "quiet".
class WeekRhythm extends StatelessWidget {
  const WeekRhythm(this.week, {super.key, this.today, this.compact = false});
  final WeekSummary week;

  /// One row (small dots and the sentence) for the Biz card, which must stay
  /// above the tab bar on a small phone.
  final bool compact;

  /// The couple's day (tests pass one; otherwise the phone's date).
  final DateTime? today;

  /// Days this week with at least one answer the two of you opened together.
  static int connectedDays(WeekSummary week) =>
      week.days.where((d) => ((d['count'] as num?) ?? 0) > 0).length;

  @override
  Widget build(BuildContext c) {
    // Older summaries have no per-day data: say nothing rather than "fresh".
    if (week.days.isEmpty) return const SizedBox.shrink();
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
    final footnote = c.type.footnote.copyWith(color: c.ink);
    return Semantics(
      container: true,
      label: '${c.l10n.rhythmTitle}. $summary. ${spoken.join(', ')}',
      child: ExcludeSemantics(
        child: compact
            ? Row(
                children: [
                  for (final d in days) ...[
                    _Dot(met: d.met, size: 10),
                    const SizedBox(width: 4),
                  ],
                  const SizedBox(width: 8),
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
                            footnote,
                            width: bounds.maxWidth,
                            minLines: 2,
                          ),
                        ),
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            summary,
                            style: footnote,
                            strutStyle: ReservedText.strut(footnote),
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
                  Text(
                    c.l10n.rhythmTitle,
                    style: c.type.footnote.copyWith(color: c.inkSecondary),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      for (final d in days)
                        _Day(
                          letter: initial.format(d.date),
                          met: d.met,
                          isToday:
                              DateTime(d.date.year, d.date.month, d.date.day) ==
                              todayKey,
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(summary, style: c.type.subhead.copyWith(color: c.ink)),
                ],
              ),
      ),
    );
  }
}

/// Filled vs open (not only colour) tells a shared day from a quiet one.
class _Dot extends StatelessWidget {
  const _Dot({required this.met, this.size = 22, this.emphasis = false});
  final bool met, emphasis;
  final double size;

  @override
  Widget build(BuildContext c) {
    // On a paper card the light rose would fade into the paper.
    final fill = c.onPaper ? c.colors.roseDeep : c.colors.rose;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: met ? fill : Colors.transparent,
        border: Border.all(
          color: met ? fill : c.inkSecondary.withValues(alpha: .55),
          width: emphasis ? 2.5 : 1.5,
        ),
      ),
    );
  }
}

class _Day extends StatelessWidget {
  const _Day({required this.letter, required this.met, required this.isToday});
  final String letter;
  final bool met, isToday;

  @override
  Widget build(BuildContext c) => Column(
    children: [
      _Dot(met: met, emphasis: isToday),
      const SizedBox(height: 4),
      Text(
        letter,
        style: c.type.caption.copyWith(
          color: isToday ? c.ink : c.inkSecondary,
          fontWeight: isToday ? FontWeight.w700 : null,
        ),
      ),
    ],
  );
}
