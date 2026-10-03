import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/text/tr_case.dart';
import '../../../../design/art/art.dart';
import '../../../../design/design.dart';
import '../../../../l10n/generated/app_localizations.dart';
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

IconData dateKindIcon(DateKind k) => switch (k) {
  DateKind.anniversary => AtchaIcons.anniversary,
  DateKind.birthday => AtchaIcons.birthday,
  DateKind.custom => AtchaIcons.calendar,
};

/// "3 Kasım, Salı": a day in words.
String dayInWords(BuildContext context, DateTime day, {bool year = false}) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  final date = year
      ? DateFormat.yMMMMd(locale).format(day)
      : DateFormat.MMMMd(locale).format(day);
  return '$date, ${DateFormat.EEEE(locale).format(day)}';
}

/// A tear-off calendar leaf: the month on a wine band, the day below on
/// paper. [muted] for days that have passed.
class CalendarTile extends StatelessWidget {
  const CalendarTile({
    super.key,
    required this.date,
    this.muted = false,
    this.width = 52,
  });

  final DateTime date;
  final bool muted;
  final double width;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final month = trUpper(
      DateFormat.MMM(locale).format(date).replaceAll('.', ''),
    );
    return ExcludeSemantics(
      child: Container(
        width: width,
        decoration: BoxDecoration(
          color: muted ? colors.paperShade : colors.paper,
          borderRadius: AtchaRadius.smAll,
          boxShadow: muted ? null : colors.paperShadow,
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: double.infinity,
              color: muted ? colors.wine600 : colors.roseDeep,
              padding: const EdgeInsets.symmetric(vertical: AtchaSpace.xxs),
              alignment: Alignment.center,
              child: Text(
                month,
                maxLines: 1,
                style: type.overline.copyWith(color: colors.textPrimary),
                textScaler: TextScaler.noScaling,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AtchaSpace.xs),
              child: Text(
                '${date.day}',
                style: type
                    .tabular(type.title2)
                    .copyWith(color: colors.onPaper),
                textScaler: TextScaler.noScaling,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The next day, made to matter: a big Fraunces count on paper, the kind's
/// object leaning off the corner, the title and the day in words.
class CountdownHero extends StatelessWidget {
  const CountdownHero({super.key, required this.day, required this.onPressed});

  final UpcomingDay day;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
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
    final object = day.days == 0
        ? AtchaObject.partyPopper
        : AtchaObject.forDateKind(day.kind);
    return LayoutBuilder(
      builder: (context, box) {
        final objectSize = (box.maxWidth * 0.38).clamp(112.0, 168.0);
        return PaperCard(
          tilt: -0.01,
          padding: EdgeInsets.zero,
          onPressed: onPressed,
          semanticLabel: semantic,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              PositionedDirectional(
                top: -objectSize * 0.22,
                end: -objectSize * 0.1,
                child: ArtObject(
                  object,
                  size: objectSize,
                  glowColor: day.days == 0
                      ? context.colors.champagne
                      : context.colors.roseLight,
                  tilt: 10,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AtchaSpace.xl,
                  AtchaSpace.xl,
                  AtchaSpace.xl,
                  AtchaSpace.xl,
                ),
                child: Builder(
                  builder: (context) {
                    final type = context.type;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.datesNextUp,
                          style: type.caption.copyWith(
                            color: context.inkTertiary,
                          ),
                        ),
                        const SizedBox(height: AtchaSpace.sm),
                        if (day.days <= 1)
                          Padding(
                            padding: EdgeInsetsDirectional.only(
                              end: objectSize * 0.55,
                            ),
                            child: Text(
                              day.days == 0
                                  ? l10n.datesToday
                                  : l10n.datesTomorrow,
                              style: type.moment.copyWith(color: context.ink),
                              textScaler: AtchaType.displayScaler(context),
                            ),
                          )
                        else ...[
                          Text(
                            '${day.days}',
                            style: type.heroNumeral.copyWith(
                              color: context.ink,
                            ),
                            textScaler: AtchaType.heroNumeralScaler(context),
                          ),
                          Text(
                            l10n.datesDaysLeft(day.days),
                            style: type.headline.copyWith(
                              color: context.inkSecondary,
                            ),
                          ),
                        ],
                        const SizedBox(height: AtchaSpace.xl),
                        Text(
                          day.title,
                          style: type.title2.copyWith(color: context.ink),
                          textScaler: AtchaType.displayScaler(context),
                        ),
                        const SizedBox(height: AtchaSpace.xs),
                        Text(
                          day.days == 0 ? l10n.datesTodayCheer : when,
                          style: type.subhead.copyWith(
                            color: context.inkSecondary,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// One upcoming (or passed) day: a calendar leaf, the title, how far it is,
/// and the kind's object. Rows sit on bare wine, never in boxes.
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

  /// Within a week: the distance warms to rose.
  final bool soon;
  final int? years;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final tail = [
      if (years case final y?) l10n.datesYearCount(y),
      recurring ? l10n.datesEveryYear : l10n.datesOnce,
    ].join('  ·  ');
    final row = AtchaPressable(
      onPressed: onPressed,
      semanticLabel: '$title, $distance, ${dayInWords(context, date)}, $tail',
      excludeChildSemantics: true,
      pressScale: context.motion.pressScaleSubtle,
      builder: (context, state) => Padding(
        padding: const EdgeInsets.symmetric(vertical: AtchaSpace.sm),
        child: Row(
          children: [
            CalendarTile(date: date, muted: past),
            const SizedBox(width: AtchaSpace.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: type.headline.copyWith(color: colors.textPrimary),
                  ),
                  const SizedBox(height: AtchaSpace.xxs),
                  Wrap(
                    children: [
                      Text(
                        distance,
                        style: type.subhead.copyWith(
                          color: soon ? colors.rose : colors.textSecondary,
                        ),
                      ),
                      Text(
                        '  ·  $tail',
                        style: type.subhead.copyWith(
                          color: colors.textTertiary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: AtchaSpace.sm),
            ArtObject(
              AtchaObject.forDateKind(kind),
              size: 48,
              glow: false,
              objectScale: 0.86,
            ),
          ],
        ),
      ),
    );
    return past ? Opacity(opacity: 0.55, child: row) : row;
  }
}

/// The couple's own anniversary: glass, the two circles, the year it will
/// be. It lives in Settings, so the row says so and goes there.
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
    final colors = context.colors;
    final type = context.type;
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
      borderRadius: AtchaRadius.lgAll,
      pressScale: context.motion.pressScaleSubtle,
      builder: (context, _) => GlassSurface(
        tint: Color.alphaBlend(
          colors.champagne.withValues(alpha: 0.07),
          colors.glass,
        ),
        padding: const EdgeInsets.all(AtchaSpace.lg),
        child: Row(
          children: [
            ArtObject(
              AtchaObject.heartWithRibbon,
              size: 64,
              glowColor: colors.champagne,
            ),
            const SizedBox(width: AtchaSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    day.title,
                    style: type.headline.copyWith(color: colors.textPrimary),
                  ),
                  const SizedBox(height: AtchaSpace.xxs),
                  Wrap(
                    children: [
                      Text(
                        distance,
                        style: type.subhead.copyWith(color: colors.champagne),
                      ),
                      if (day.years case final y?)
                        Text(
                          '  ·  ${l10n.datesYearCount(y)}',
                          style: type.subhead.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AtchaSpace.xxs),
                  Text(
                    sinceText,
                    style: type.caption.copyWith(color: colors.textTertiary),
                  ),
                ],
              ),
            ),
            Icon(
              AtchaIcons.chevron,
              size: AtchaIcons.sizeSmall,
              color: colors.textTertiary,
            ),
          ],
        ),
      ),
    );
  }
}

/// A kind of day as an art tile: its object over its name. Selected turns
/// to paper on a spring.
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
    final colors = context.colors;
    final label = dateKindLabel(context.l10n, kind);
    Widget object(double size) => AnimatedScale(
      scale: selected ? 1.08 : 1,
      duration: context.motion.base,
      curve: context.motion.snapCurve,
      child: ArtObject(
        AtchaObject.forDateKind(kind),
        size: size,
        glow: !selected,
        objectScale: 0.72,
      ),
    );
    Widget text(TextAlign align) => Text(
      label,
      textAlign: align,
      maxLines: 2,
      style: context.type.subhead.copyWith(
        color: selected ? colors.onPaper : colors.textSecondary,
        fontWeight: selected ? context.type.bodyStrong.fontWeight : null,
      ),
    );
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: label,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      excludeChildSemantics: true,
      selectionHaptic: true,
      builder: (context, state) => AnimatedContainer(
        duration: context.motion.base,
        curve: context.motion.curve,
        padding: horizontal
            ? const EdgeInsets.symmetric(
                horizontal: AtchaSpace.md,
                vertical: AtchaSpace.sm,
              )
            : const EdgeInsets.fromLTRB(
                AtchaSpace.xs,
                AtchaSpace.sm,
                AtchaSpace.xs,
                AtchaSpace.md,
              ),
        decoration: BoxDecoration(
          color: selected ? colors.paper : colors.glass,
          borderRadius: AtchaRadius.mdAll,
          border: Border.all(
            color: selected ? colors.paperHighlight : colors.borderSubtle,
          ),
          boxShadow: selected ? colors.paperShadow : null,
        ),
        child: horizontal
            ? Row(
                children: [
                  object(44),
                  const SizedBox(width: AtchaSpace.md),
                  Expanded(child: text(TextAlign.start)),
                ],
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  object(64),
                  const SizedBox(height: AtchaSpace.xs),
                  text(TextAlign.center),
                ],
              ),
      ),
    );
  }
}
