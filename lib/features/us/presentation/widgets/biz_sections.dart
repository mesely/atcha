import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../design/art/art.dart';
import '../../../../design/design.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../dates/domain/important_date.dart';

/// Grows a fixed-height shelf with the text size, so cards keep their
/// words at large type instead of clipping them.
double scaledShelfHeight(BuildContext context, double base) {
  final scale = MediaQuery.textScalerOf(context).scale(1);
  return base * (1 + (math.max(scale, 1) - 1) * 0.55);
}

String _locale(BuildContext context) =>
    Localizations.localeOf(context).toLanguageTag();

/// The one space above every section's title on Biz (from the foot of the
/// section before it).
const double bizSectionGap = 40;

/// A section's serif title with a quiet link at the other end. At large text
/// the link goes under the title instead of squeezing it into the word.
class BizSectionHeader extends StatelessWidget {
  const BizSectionHeader(
    this.title, {
    super.key,
    this.meta,
    this.onMeta,
    this.top = bizSectionGap,
  });

  final String title;
  final String? meta;
  final VoidCallback? onMeta;
  final double top;

  @override
  Widget build(BuildContext context) {
    final stacked = MediaQuery.textScalerOf(context).scale(14) / 14 > 1.3;
    if (!stacked || meta == null) {
      // The quiet words at the end in the full ivory: 13 pt reads as small
      // text, so it keeps well above 4.5:1.
      return AtSectionHeader(
        title,
        meta: meta,
        onMeta: onMeta,
        top: top,
        metaColor: context.at.ivory,
      );
    }
    return Padding(
      padding: EdgeInsets.only(top: top, bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AtType.section.copyWith(color: context.at.ivory)),
          const SizedBox(height: 4),
          AtLink(meta!, onPressed: onMeta),
        ],
      ),
    );
  }
}

// ───────────────────────────── Yaklaşan ─────────────────────────────

/// Months, not days, from this many days out.
const int _countdownDaysLimit = 100;
const double _daysPerMonth = 30.44;

/// Upcoming important dates as the board's rows: a tile with a paper-cut
/// object, the name, how far away it is. Or, before any exist, one
/// invitation to add them.
class UpcomingDatesShelf extends StatelessWidget {
  const UpcomingDatesShelf({
    super.key,
    required this.dates,
    required this.today,
    required this.onOpenDates,
  });

  /// Soonest first; null while loading.
  final List<ImportantDate>? dates;
  final DateTime today;
  final VoidCallback onOpenDates;

  /// Rows shown before "all dates".
  static const int shown = 3;

  @override
  Widget build(BuildContext context) {
    final list = dates;
    if (list == null) {
      return Skeleton(
        child: Column(
          children: [
            for (var i = 0; i < 2; i++) ...[
              const SkeletonBox(height: 46),
              const SizedBox(height: 24),
            ],
          ],
        ),
      );
    }
    if (list.isEmpty) {
      return _NoDates(onAdd: onOpenDates);
    }
    final rows = list.take(shown).toList();
    return Semantics(
      container: true,
      label: context.l10n.usUpcomingTitle,
      child: Column(
        children: [
          for (final d in rows)
            _DateRow(date: d, today: today, onPressed: onOpenDates),
        ],
      ),
    );
  }
}

/// The object and hue a date wears: the board's cake for the anniversary.
(String, AtHue) dateObjectFor(ImportantDate d) {
  if (d.isRelationship) return ('cake', AtHue.nar);
  return switch (d.kind) {
    DateKind.birthday => ('cake', AtHue.saffron),
    DateKind.anniversary => ('ring', AtHue.nar),
    DateKind.custom => ('star', AtHue.lav),
  };
}

class _DateRow extends StatelessWidget {
  const _DateRow({
    required this.date,
    required this.today,
    required this.onPressed,
  });

  final ImportantDate date;
  final DateTime today;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final next = date.nextOccurrence(today) ?? date.date;
    final days = daysBetween(today, next);
    // The derived anniversary carries no stored title.
    final title = date.isRelationship ? l10n.datesStoryAnniversary : date.title;
    final dayLabel = DateFormat.MMMMd(_locale(context)).format(next);
    final distance = switch (days) {
      <= 0 => l10n.datesToday,
      1 => l10n.datesTomorrow,
      < _countdownDaysLimit => '$days ${l10n.usCountdownDays(days)}',
      _ => () {
        final months = (days / _daysPerMonth).round();
        return '$months ${l10n.usCountdownMonths(months)}';
      }(),
    };
    final (object, hue) = dateObjectFor(date);
    return Semantics(
      label: l10n.usCountdownSemantics(title, dayLabel, distance),
      button: true,
      excludeSemantics: true,
      onTap: onPressed,
      child: AtRow(
        title: title,
        meta: distance,
        hue: hue,
        object: object,
        onPressed: onPressed,
      ),
    );
  }
}

/// No dates yet: one taped line that invites the first.
class _NoDates extends StatelessWidget {
  const _NoDates({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: AtPaper(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
        tapes: const [AtTapeSpec(AtHue.saffron, left: 24, tilt: -4)],
        // The two of them with their bunting stand on the button's line, at
        // the foot of the paper (the cast's own 3D art, not a flat object).
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.usDatesEmptyTitle,
                    style: AtType.lead.copyWith(
                      fontSize: 18,
                      height: 23 / 18,
                      color: at.ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.usDatesEmptyBody,
                    style: AtType.cap.copyWith(color: at.ink2),
                  ),
                  const SizedBox(height: 12),
                  AtButton(
                    label: l10n.usDatesEmptyAction,
                    small: true,
                    expand: false,
                    onPressed: onAdd,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const ExcludeSemantics(
              child: LoveFigure(AtchaLove.flags, height: 104),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Günün sorusu", "Oyun", "Rehber", "Kendi sorunuz" for an activity kind
/// (`daily`, `game`, `guide`, `custom`).
String savedKindLabel(AppLocalizations l10n, String kind) => switch (kind) {
  'game' => l10n.timelineGame,
  'guide' => l10n.timelineGuide,
  'custom' => l10n.timelineAsk,
  _ => l10n.timelineDailyQuestion,
};
