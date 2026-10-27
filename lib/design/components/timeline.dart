import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/text/tr_case.dart';
import '../theme.dart';
import '../tokens.dart';
import '../typography.dart';
import 'cards.dart';
import 'surfaces.dart';

/// Timeline date column: a day numeral over a small uppercase month,
/// or over the weekday when [showWeekday] is set (inside a month section,
/// where repeating the month would be noise: `12 / PZT`).
class DateGutter extends StatelessWidget {
  const DateGutter({
    super.key,
    required this.date,
    this.width = defaultWidth,
    this.showWeekday = false,
  });

  static const double defaultWidth = 56;

  final DateTime date;
  final double width;
  final bool showWeekday;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final under = localUpper(
      context,
      (showWeekday ? DateFormat.E(locale) : DateFormat.MMM(locale)).format(
        date,
      ),
    ).replaceAll('.', '');
    final full = showWeekday
        ? DateFormat.yMMMMEEEEd(locale).format(date)
        : DateFormat.yMMMMd(locale).format(date);
    return Semantics(
      label: full,
      excludeSemantics: true,
      child: SizedBox(
        width: width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${date.day}',
              style: type.tabular(type.title2).copyWith(color: context.ink),
              textScaler: AtchaType.displayScaler(context),
            ),
            const SizedBox(height: AtchaSpace.xxs),
            Text(
              under,
              style: type.overline.copyWith(color: context.inkTertiary),
            ),
          ],
        ),
      ),
    );
  }
}

/// A milestone in the timeline: a large numeral, a small label, the date it
/// happened, and (where one exists) a line quoted back from that day. The
/// numeral is the screen's accent (rose).
///
/// Milestones are set off by hairlines above and below. Consecutive
/// milestones share one: pass [ruleAbove] false for the second, so the
/// timeline never draws two rules a gap apart.
class MilestoneEntry extends StatelessWidget {
  const MilestoneEntry({
    super.key,
    required this.numeral,
    required this.label,
    this.date,
    this.quote,
    this.quoteAttribution,
    this.accent = true,
    this.ruleAbove = true,
    this.ruleBelow = true,
  });

  /// Pre-formatted number, e.g. `812` or `100.`.
  final String numeral;

  /// Natural-case label, uppercased as an eyebrow: `gün birlikte`.
  final String label;

  /// Pre-formatted date line under the label, e.g. `24 Ekim 2026`.
  final String? date;
  final String? quote;
  final String? quoteAttribution;

  /// Set false when another accent element is already on screen.
  final bool accent;

  final bool ruleAbove;
  final bool ruleBelow;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    return MergeSemantics(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: AtchaSpace.x2l),
        decoration: BoxDecoration(
          border: Border(
            top: ruleAbove
                ? BorderSide(color: context.hairline)
                : BorderSide.none,
            bottom: ruleBelow
                ? BorderSide(color: context.hairline)
                : BorderSide.none,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              numeral,
              style: type.numeral.copyWith(
                color: accent
                    ? (context.onPaper
                          ? colors.accentOnInverse
                          : colors.accentPrimary)
                    : context.ink,
              ),
              textScaler: AtchaType.displayScaler(context),
            ),
            const SizedBox(height: AtchaSpace.sm),
            Eyebrow(label, color: context.inkSecondary),
            if (date != null) ...[
              const SizedBox(height: AtchaSpace.xs),
              Text(
                date!,
                style: type.caption.copyWith(color: context.inkTertiary),
              ),
            ],
            if (quote != null) ...[
              const SizedBox(height: AtchaSpace.xl),
              Text(
                context.l10n.quoted(quote!),
                style: type.quote.copyWith(
                  color: context.ink,
                  fontStyle: FontStyle.italic,
                ),
              ),
              if (quoteAttribution != null) ...[
                const SizedBox(height: AtchaSpace.sm),
                Text(
                  quoteAttribution!,
                  style: type.caption.copyWith(color: context.inkTertiary),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
