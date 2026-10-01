import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/text/tr_case.dart';
import '../theme.dart';
import '../tokens.dart';
import '../typography.dart';
import 'cards.dart';

/// Timeline date column: a serif day numeral over a small uppercase month.
class DateGutter extends StatelessWidget {
  const DateGutter({super.key, required this.date, this.width = 56});

  final DateTime date;
  final double width;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final month = trUpper(DateFormat.MMM(locale).format(date))
        .replaceAll('.', '');
    final full = DateFormat.yMMMMd(locale).format(date);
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
              style: type.headline.copyWith(color: colors.textPrimary),
              textScaler: AtchaType.displayScaler(context),
            ),
            const SizedBox(height: 2),
            Text(
              month,
              style: type.eyebrow.copyWith(color: colors.textTertiary),
            ),
          ],
        ),
      ),
    );
  }
}

/// A milestone in the timeline: a large numeral, a small label, and (where
/// one exists) a line quoted back from that day. The numeral is the screen's
/// accent.
class MilestoneEntry extends StatelessWidget {
  const MilestoneEntry({
    super.key,
    required this.numeral,
    required this.label,
    this.quote,
    this.quoteAttribution,
    this.accent = true,
  });

  /// Pre-formatted number, e.g. `812` or `100.`.
  final String numeral;

  /// Natural-case label, uppercased as an eyebrow: `gün birlikte`.
  final String label;
  final String? quote;
  final String? quoteAttribution;

  /// Set false when another accent element is already on screen.
  final bool accent;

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
            top: BorderSide(color: colors.borderSubtle),
            bottom: BorderSide(color: colors.borderSubtle),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              numeral,
              style: type.numeral.copyWith(
                color: accent ? colors.accentPrimary : colors.textPrimary,
              ),
              textScaler: AtchaType.displayScaler(context),
            ),
            const SizedBox(height: AtchaSpace.sm),
            Eyebrow(label, color: colors.textSecondary),
            if (quote != null) ...[
              const SizedBox(height: AtchaSpace.xl),
              Text(
                context.l10n.quoted(quote!),
                style: type.quote.copyWith(
                  color: colors.textPrimary,
                  fontStyle: FontStyle.italic,
                ),
              ),
              if (quoteAttribution != null) ...[
                const SizedBox(height: AtchaSpace.sm),
                Text(
                  quoteAttribution!,
                  style: type.caption.copyWith(color: colors.textTertiary),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
