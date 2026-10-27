import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/text/tr_case.dart';
import '../../../../design/design.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../play/presentation/hub/paper_bits.dart' show DashedRuleBelow;
import '../../domain/important_date.dart';

String distanceText(AppLocalizations l10n, Distance d) => switch (d) {
  DistanceToday() => l10n.datesToday,
  DistanceTomorrow() => l10n.datesTomorrow,
  DistanceDays(:final count) => l10n.datesInDays(count),
  DistanceWeeks(:final count) => l10n.datesInWeeks(count),
  DistanceMonths(:final count) => l10n.datesInMonths(count),
};

String dateKindLabel(AppLocalizations l10n, DateKind k) => switch (k) {
  DateKind.anniversary => l10n.datesKindAnniversary,
  DateKind.birthday => l10n.datesKindBirthday,
  DateKind.custom => l10n.datesKindCustom,
};

/// The thread-line icon ([AtIcons] name) of a kind of day.
String dateKindIcon(DateKind k) => switch (k) {
  DateKind.anniversary => AtIcons.heart,
  DateKind.birthday => AtIcons.gift,
  DateKind.custom => AtIcons.calendar,
};

/// The paper-cut object and hue of a kind of day.
(String, AtHue) dateKindLook(DateKind k) => switch (k) {
  DateKind.anniversary => ('ring', AtHue.rose),
  DateKind.birthday => ('cake', AtHue.coral),
  DateKind.custom => ('balloons', AtHue.saffron),
};

/// "3 Kasım, Salı": a day in words.
String dayInWords(BuildContext context, DateTime day, {bool year = false}) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  final date = year
      ? DateFormat.yMMMMd(locale).format(day)
      : DateFormat.MMMMd(locale).format(day);
  return '$date, ${DateFormat.EEEE(locale).format(day)}';
}

/// A tear-off calendar leaf: the month on a band of the kind's hue, the day
/// below on paper. [muted] for days that have passed.
class CalendarTile extends StatelessWidget {
  const CalendarTile({
    super.key,
    required this.date,
    this.hue = AtHue.nar,
    this.muted = false,
    this.width = 52,
  });

  final DateTime date;
  final AtHue hue;
  final bool muted;
  final double width;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final month = localUpper(
      context,
      DateFormat.MMM(locale).format(date).replaceAll('.', ''),
    );
    return ExcludeSemantics(
      child: Container(
        width: width,
        decoration: BoxDecoration(
          color: muted ? at.paper2 : at.paper,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [
            BoxShadow(color: Color(0x4714020A), offset: Offset(0, 2)),
            BoxShadow(
              color: Color(0x800A0005),
              offset: Offset(0, 8),
              blurRadius: 12,
              spreadRadius: -8,
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: double.infinity,
              color: muted ? at.hue(hue).felt : at.hue(hue).ink,
              padding: const EdgeInsets.symmetric(vertical: 3),
              alignment: Alignment.center,
              child: Text(
                month,
                maxLines: 1,
                style: AtType.eyebrow.copyWith(
                  fontSize: 10,
                  height: 12 / 10,
                  color: muted ? at.ivory : const Color(0xFF2B0B17),
                ),
                textScaler: TextScaler.noScaling,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Text(
                '${date.day}',
                style: AtType.lead.copyWith(
                  fontSize: 24,
                  height: 28 / 24,
                  color: muted ? at.ink2 : at.ink,
                ),
                textScaler: AtchaType.displayScaler(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The next day, made to matter: a paper held by tape, the count in the big
/// serif numeral, the kind's object leaning off the corner, the title and
/// the day in words.
class CountdownHero extends StatelessWidget {
  const CountdownHero({super.key, required this.day, required this.onPressed});

  final UpcomingDay day;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    final when = [
      dayInWords(context, day.next),
      if (day.years case final y?) l10n.datesYearCount(y),
      day.recurring ? l10n.datesEveryYear : l10n.datesOnce,
    ].join('  ·  ');
    final semantic = [
      l10n.datesNextUp,
      day.title,
      switch (day.days) {
        0 => l10n.datesToday,
        1 => l10n.datesTomorrow,
        _ => '${day.days} ${l10n.datesDaysLeft(day.days)}',
      },
      when,
    ].join(', ');
    final (object, hue) = dateKindLook(day.kind);
    // The object leans off the corner; the words keep clear of it.
    const clear = 76.0;
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: semantic,
      excludeChildSemantics: true,
      borderRadius: BorderRadius.circular(22),
      pressScale: context.motion.pressScaleSubtle,
      builder: (context, state) => AtPaper(
        color: state.pressed ? at.paper2 : null,
        padding: const EdgeInsets.fromLTRB(24, 22, 24, 22),
        tapes: const [
          AtTapeSpec(
            AtHue.nar,
            left: 24,
            top: -10,
            tilt: -4,
            width: 72,
            height: 22,
          ),
        ],
        over: [
          Positioned(
            top: -26,
            right: -6,
            child: ExcludeSemantics(child: AtObject(object, hue, size: 84)),
          ),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(right: clear),
              child: AtEyebrow(l10n.datesNextUp, onPaper: true),
            ),
            const SizedBox(height: 6),
            if (day.days <= 1)
              Padding(
                padding: const EdgeInsets.only(right: clear),
                child: Text(
                  day.days == 0 ? l10n.datesToday : l10n.datesTomorrow,
                  style: AtType.display.copyWith(color: at.ink),
                  textScaler: AtchaType.displayScaler(context),
                ),
              )
            else
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    '${day.days}',
                    style: AtType.numXl.copyWith(color: at.ink),
                    textScaler: AtchaType.heroNumeralScaler(context),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      l10n.datesDaysLeft(day.days),
                      style: AtType.body.copyWith(
                        color: at.ink2,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 14),
            Text(
              day.title,
              style: AtType.h3.copyWith(color: at.ink),
              textScaler: AtchaType.displayScaler(context),
            ),
            const SizedBox(height: 4),
            Text(
              day.days == 0 ? l10n.datesTodayCheer : when,
              style: AtType.small.copyWith(color: at.ink2),
            ),
          ],
        ),
      ),
    );
  }
}

/// One upcoming (or passed) day: a calendar leaf, the title, how far it is,
/// and the kind's object. Rows sit on the canvas with the board's dashed rule
/// under them.
class DateRow extends StatelessWidget {
  const DateRow({
    super.key,
    required this.title,
    required this.date,
    required this.kind,
    required this.distance,
    required this.recurring,
    required this.onPressed,
    this.past = false,
    this.soon = false,
    this.years,
  });

  final String title;

  /// The day the leaf shows (the next occurrence, or the passed day).
  final DateTime date;
  final DateKind kind;
  final String distance;
  final bool recurring;
  final VoidCallback onPressed;
  final bool past;

  /// Within a week: the distance warms to the nar of Biz.
  final bool soon;
  final int? years;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    final (object, hue) = dateKindLook(kind);
    final tail = [
      if (years case final y?) l10n.datesYearCount(y),
      recurring ? l10n.datesEveryYear : l10n.datesOnce,
    ].join('  ·  ');
    final row = AtchaPressable(
      onPressed: onPressed,
      semanticLabel: '$title, $distance, ${dayInWords(context, date)}, $tail',
      excludeChildSemantics: true,
      scaleOnPress: false,
      borderRadius: BorderRadius.circular(14),
      builder: (context, state) => DashedRuleBelow(
        color: at.ivory.withValues(alpha: .12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              CalendarTile(date: date, hue: hue, muted: past),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AtType.rowTitle.copyWith(color: at.ivory),
                    ),
                    const SizedBox(height: 2),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: distance,
                            style: TextStyle(
                              color: soon ? at.hue(AtHue.nar).deep : at.ivory2,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          TextSpan(
                            text: '  ·  $tail',
                            style: TextStyle(color: at.ivory3),
                          ),
                        ],
                      ),
                      style: AtType.small,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              ExcludeSemantics(child: AtObject(object, hue, size: 38)),
            ],
          ),
        ),
      ),
    );
    return past ? Opacity(opacity: 0.6, child: row) : row;
  }
}

/// The couple's own anniversary: a felt row, the ring, the year it will be.
/// It lives in Settings, so the row says so and goes there.
class AnniversaryRow extends StatelessWidget {
  const AnniversaryRow({
    super.key,
    required this.day,
    required this.since,
    required this.onPressed,
  });

  final UpcomingDay day;
  final DateTime since;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final distance = distanceText(l10n, Distance.of(day.days));
    final sinceText = l10n.datesStorySince(
      DateFormat.yMMMMd(locale).format(since),
    );
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: [
        day.title,
        distance,
        if (day.years case final y?) l10n.datesYearCount(y),
        sinceText,
        l10n.datesAnniversaryHint,
      ].join(', '),
      excludeChildSemantics: true,
      borderRadius: BorderRadius.circular(18),
      pressScale: context.motion.pressScaleSubtle,
      builder: (context, _) => AtFelt(
        flat: true,
        radius: 18,
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            const AtTile(hue: AtHue.rose, object: 'ring', size: 52, radius: 16),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    day.title,
                    style: AtType.rowTitle.copyWith(
                      fontSize: 16,
                      color: at.ivory,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: distance,
                          style: TextStyle(
                            color: at.hue(AtHue.rose).deep,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (day.years case final y?)
                          TextSpan(
                            text: '  ·  ${l10n.datesYearCount(y)}',
                            style: TextStyle(color: at.ivory2),
                          ),
                      ],
                    ),
                    style: AtType.small,
                  ),
                  const SizedBox(height: 2),
                  Text(sinceText, style: AtType.cap.copyWith(color: at.ivory3)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            AtIcon(AtIcons.chevR, size: 20, color: at.ivory3),
          ],
        ),
      ),
    );
  }
}

/// A kind of day as a tile of a paper sheet: its object over its name. The
/// chosen one is lit with its hue and outlined in ink.
class KindTile extends StatelessWidget {
  const KindTile({
    super.key,
    required this.kind,
    required this.selected,
    required this.onPressed,
    this.horizontal = false,
  });

  final DateKind kind;
  final bool selected;
  final VoidCallback? onPressed;

  /// The object beside the label, full width: the large-text form, where
  /// three tiles in a row would break their words.
  final bool horizontal;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final label = dateKindLabel(context.l10n, kind);
    final (name, hue) = dateKindLook(kind);
    Widget object(double size) => AnimatedScale(
      scale: selected ? 1.08 : 1,
      duration: context.motion.base,
      curve: context.motion.snapCurve,
      child: ExcludeSemantics(child: AtObject(name, hue, size: size)),
    );
    Widget text(TextAlign align) => Text(
      label,
      textAlign: align,
      maxLines: 2,
      style: AtType.small.copyWith(
        color: at.ink,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
      ),
    );
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: label,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      excludeChildSemantics: true,
      selectionHaptic: true,
      borderRadius: BorderRadius.circular(18),
      builder: (context, state) => AnimatedContainer(
        duration: context.motion.base,
        curve: context.motion.curve,
        padding: horizontal
            ? const EdgeInsets.symmetric(horizontal: 14, vertical: 10)
            : const EdgeInsets.fromLTRB(6, 12, 6, 10),
        decoration: BoxDecoration(
          color: selected ? at.hue(hue).paper : at.ink.withValues(alpha: .06),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? at.ink : Colors.transparent,
            width: 1.6,
          ),
        ),
        child: horizontal
            ? Row(
                children: [
                  object(40),
                  const SizedBox(width: 14),
                  Expanded(child: text(TextAlign.start)),
                ],
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  object(52),
                  const SizedBox(height: 8),
                  text(TextAlign.center),
                ],
              ),
      ),
    );
  }
}
