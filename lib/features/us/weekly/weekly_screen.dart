import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/supabase/failure.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../../l10n/locale_registry.dart';
import '../../discuss/domain/discussion.dart';
import '../../discuss/presentation/discussion_providers.dart';
import '../../insights/presentation/insights_providers.dart';
import 'week_rhythm.dart';
import 'weekly_data.dart';
import 'weekly_shared_insights.dart';

String weekRange(BuildContext c, DateTime start) {
  final locale = Localizations.localeOf(c).toString();
  final end = start.add(const Duration(days: 6));
  return '${DateFormat('d MMM', locale).format(start)} – ${DateFormat('d MMM', locale).format(end)}';
}

String weekTitle(BuildContext c, Object? title, [String fallback = '']) {
  if (title is! Map) return fallback;
  final values = {
    for (final e in title.entries)
      if (e.value is String) '${e.key}': e.value as String,
  };
  return values.isEmpty
      ? fallback
      : resolveContent(values, Localizations.localeOf(c).languageCode);
}

// "Bu hafta biz": the two of you as glass spheres, the week's seven days as
// beads in front (some lit), one per world. A wide 1024 × 434 band whose
// subject sits in the middle, so it crops cleanly from the Biz card to the
// 4:1 home-screen widget. Sources: art_sources/weekly_us.
/// The week's art filling the box it is given (the widget's small faces).
class WeeklyArt extends StatelessWidget {
  const WeeklyArt({super.key});

  @override
  Widget build(BuildContext context) => const _WeeklyArt(fill: true);
}

class _WeeklyArt extends StatelessWidget {
  const _WeeklyArt({this.fill = false});

  /// Fills the box it is given (the Biz card sizes it).
  final bool fill;

  /// The art's own width over height (1024 × 434).
  static const double _artAspect = 1024 / 434;

  @override
  Widget build(BuildContext c) {
    final image = Image.asset(
      'assets/art/backdrops/weekly_us_${c.colors.variant == AtchaThemeVariant.red ? 'red' : 'sun'}.webp',
      width: double.infinity,
      fit: BoxFit.cover,
      excludeFromSemantics: true,
    );
    return ClipRRect(
      borderRadius: AtchaRadius.mdAll,
      child: fill
          // In a band much wider than the art (the 4:1 widget), the art
          // leans in on its centre so the two of you stay the subject.
          ? LayoutBuilder(
              builder: (c, box) {
                final aspect = box.maxWidth / box.maxHeight;
                final lean = aspect > _artAspect * 1.2
                    ? (aspect / _artAspect * 0.8).clamp(1.0, 1.6)
                    : 1.0;
                return SizedBox.expand(
                  child: Transform.scale(scale: lean, child: image),
                );
              },
            )
          : AspectRatio(aspectRatio: 1.5, child: image),
    );
  }
}

/// The week's three counts as three equal tiles. A tile is the same size
/// in every language: the label block is measured against the labels of
/// all seven languages (two lines at least), so "Ortak cevap" on one line
/// and "Gemeinsame Antworten" on two leave the icons, the numbers and the
/// tiles in the same place on any phone. At large text the tiles stack,
/// each a full row.
class _Moments extends StatelessWidget {
  const _Moments(this.week);
  final WeekSummary week;

  static const double _gap = AtchaSpace.sm;
  static const EdgeInsets _padding = EdgeInsets.symmetric(
    horizontal: AtchaSpace.sm,
    vertical: AtchaSpace.sm + AtchaSpace.xxs,
  );

  @override
  Widget build(BuildContext c) {
    // Only what happened: a zero is not a count worth showing, and one or
    // two tiles share the row equally (never a lone tile and two gaps).
    final items = [
      for (final item in [
        (week.answers, c.l10n.weeklySharedAnswers, AtchaIcons.quote),
        (week.games, c.l10n.weeklyGames, AtchaIcons.play),
        (week.journeys, c.l10n.weeklyJourneys, AtchaIcons.forward),
      ])
        if (item.$1 > 0) item,
    ];
    if (items.isEmpty) return const SizedBox.shrink();
    final number = c.type.tabular(c.type.title2).copyWith(color: c.ink);
    final label = c.type.caption.copyWith(color: c.inkSecondary);
    return LayoutBuilder(
      builder: (c, bounds) {
        final stacked = MediaQuery.textScalerOf(c).scale(14) > 21;
        final width = stacked
            ? bounds.maxWidth
            : (bounds.maxWidth - (items.length - 1) * _gap) / items.length;
        final labelHeight = ReservedText.sharedHeight(
          c,
          [
            for (final l in everyAtchaL10n) ...[
              l.weeklySharedAnswers,
              l.weeklyGames,
              l.weeklyJourneys,
            ],
            for (final i in items) i.$2,
          ],
          label,
          width: width - _padding.horizontal,
          minLines: stacked ? 1 : 2,
          textAlign: TextAlign.center,
        );
        Widget tile(int index, (int, String, IconData) item) => MergeSemantics(
          key: ValueKey('week-stat-$index'),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: c.ink.withValues(alpha: .045),
              borderRadius: AtchaRadius.mdAll,
            ),
            child: Padding(
              padding: _padding,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ExcludeSemantics(
                    child: Icon(item.$3, color: c.inkSecondary, size: 16),
                  ),
                  const SizedBox(height: AtchaSpace.xs),
                  Text(
                    '${item.$1}',
                    maxLines: 1,
                    textAlign: TextAlign.center,
                    style: number,
                    strutStyle: ReservedText.strut(number),
                  ),
                  SizedBox(
                    key: ValueKey('week-stat-label-$index'),
                    width: double.infinity,
                    height: labelHeight,
                    child: Text(
                      item.$2,
                      textAlign: TextAlign.center,
                      style: label,
                      strutStyle: ReservedText.strut(label),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
        if (stacked) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, item) in items.indexed) ...[
                if (i > 0) const SizedBox(height: _gap),
                tile(i, item),
              ],
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, item) in items.indexed) ...[
              if (i > 0) const SizedBox(width: _gap),
              Expanded(child: tile(i, item)),
            ],
          ],
        );
      },
    );
  }
}

/// A count-based distribution, including unassessed open answers. No relationship score.
class WeeklyAlignment extends StatelessWidget {
  const WeeklyAlignment({
    super.key,
    required this.same,
    required this.different,
    required this.openText,
    this.compact = false,
    this.unavailable = false,
  });
  final int same, different, openText;
  final bool compact, unavailable;
  @override
  Widget build(BuildContext c) {
    final total = same + different + openText;
    final colors = c.colors;
    final green = colors.roseDeep;
    final red = colors.blush;
    final neutral = colors.onPaperSecondary.withValues(alpha: .25);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!compact && total > 0) ...[
          Text(
            c.l10n.weeklyColorsOurAnswers,
            style: c.type.title3.copyWith(color: c.ink),
          ),
          const SizedBox(height: 14),
        ],
        Semantics(
          label: c.l10n.weeklySameDifferentOpenAnswers(
            same,
            different,
            openText,
          ),
          child: ExcludeSemantics(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: SizedBox(
                height: compact ? 8 : 16,
                child: total == 0 || unavailable
                    ? ColoredBox(color: neutral)
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (same > 0)
                            Expanded(
                              flex: same,
                              child: ColoredBox(color: green),
                            ),
                          if (different > 0)
                            Expanded(
                              flex: different,
                              child: ColoredBox(color: red),
                            ),
                          if (openText > 0)
                            Expanded(
                              flex: openText,
                              child: ColoredBox(color: neutral),
                            ),
                        ],
                      ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        if (unavailable || total == 0)
          Text(
            unavailable
                ? c.l10n.weeklyNoDistributionSaved
                : c.l10n.weeklyNoSharedAnswersYet,
            style: c.type.caption.copyWith(color: c.inkSecondary),
          )
        else
          Wrap(
            spacing: 14,
            runSpacing: 8,
            children: [
              for (final item in [
                if (same > 0) (same, c.l10n.weeklySame, green),
                if (different > 0) (different, c.l10n.weeklyDifferent, red),
                if (openText > 0)
                  (openText, c.l10n.weeklyOpenAnswers, c.inkSecondary),
              ])
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: item.$3,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      '${item.$1} ${item.$2}',
                      style: c.type.caption.copyWith(color: c.ink),
                    ),
                  ],
                ),
            ],
          ),
      ],
    );
  }
}

class WeeklyCard extends ConsumerWidget {
  const WeeklyCard({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(weeklyOverviewProvider);
    final data = async.value;
    if (data == null) {
      if (async.hasValue) return const SizedBox.shrink();
      if (async.hasError) {
        return ErrorState(
          message: context.l10n.weeklyCanTryAgain,
          title: context.l10n.weeklyCouldNotLoadWeek,
          onRetry: () => ref.invalidate(weeklyOverviewProvider),
        );
      }
      return const SkeletonBox(height: 220, radius: AtchaRadius.lgAll);
    }
    return WeeklyCardFace(
      week: data.current,
      onPressed: () => context.push('/us/week'),
    );
  }
}

/// The face of "Bu hafta biz": title and dates, the week's art, the three
/// counts and the rhythm. Biz shows it as a card; the home-screen widget
/// draws this same face (with [trailing] in place of the arrow and the art
/// [expandArt] to fill the widget's height), so both read as one design.
class WeeklyCardFace extends StatelessWidget {
  const WeeklyCardFace({
    super.key,
    required this.week,
    this.onPressed,
    this.trailing,
    this.expandArt = false,
    this.world = false,
  });

  final WeekSummary week;
  final VoidCallback? onPressed;

  /// Beside the title instead of the arrow (the widget's faces and count).
  final Widget? trailing;

  /// The art takes whatever height the face is given (a fixed-size
  /// widget); otherwise it is sized by the screen.
  final bool expandArt;

  /// Set on the world's own tone (deep wine, or cream in the sun) instead
  /// of paper, so the art flows into the card: the home-screen widget,
  /// where the card stands alone.
  final bool world;

  @override
  Widget build(BuildContext context) {
    if (world) {
      final tones = context.colors.tones;
      return DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: AtchaRadius.lgAll,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [tones.worldTop, tones.worldBottom],
          ),
          border: Border.all(color: context.colors.glassBorder),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: HeroScope(inverse: false, child: _content()),
        ),
      );
    }
    return PaperCard(
      padding: const EdgeInsets.all(16),
      onPressed: onPressed,
      child: _content(),
    );
  }

  Widget _content() {
    return Builder(
      builder: (c) {
        final art = ClipRRect(
          key: const ValueKey('weekly-card-art'),
          borderRadius: AtchaRadius.mdAll,
          child: SizedBox(
            width: double.infinity,
            // The art gives way on shorter phones so the calendar under
            // the card stays on the first screen.
            height: expandArt
                ? double.infinity
                : (MediaQuery.sizeOf(c).height * 0.15).clamp(96.0, 136.0),
            child: const _WeeklyArt(fill: true),
          ),
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        c.l10n.weeklyOurWeek,
                        style: c.type.title3.copyWith(color: c.ink),
                      ),
                      const SizedBox(height: AtchaSpace.xs),
                      Text(
                        weekRange(c, week.start),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: c.type.footnote.copyWith(color: c.inkSecondary),
                      ),
                    ],
                  ),
                ),
                trailing ??
                    Icon(AtchaIcons.forward, color: c.inkSecondary, size: 20),
              ],
            ),
            const SizedBox(height: 12),
            if (expandArt) Expanded(child: art) else art,
            const SizedBox(height: 12),
            _Moments(week),
            const SizedBox(height: 12),
            WeekRhythm(week, compact: true),
          ],
        );
      },
    );
  }
}

enum _WeekTab { overview, topics, learned }

class WeeklyScreen extends ConsumerStatefulWidget {
  const WeeklyScreen({super.key, this.reportId});
  final String? reportId;
  @override
  ConsumerState<WeeklyScreen> createState() => _WeeklyScreenState();
}

class _WeeklyScreenState extends ConsumerState<WeeklyScreen> {
  _WeekTab tab = _WeekTab.overview;
  String? get reportId => widget.reportId;
  @override
  Widget build(BuildContext c) {
    final overview = ref.watch(weeklyOverviewProvider);
    final archived = reportId == null
        ? null
        : ref.watch(weeklyReportProvider(reportId!));
    final week = reportId == null ? overview.value?.current : archived?.value;
    final error = reportId == null ? overview.error : archived?.error;
    void refresh() {
      ref.invalidate(weeklyOverviewProvider);
      ref.invalidate(insightsOverviewProvider);
      ref.invalidate(discussionHistoryProvider(DiscussionFilter.questions));
      if (reportId != null) {
        ref.invalidate(weeklyReportProvider(reportId!));
      }
    }

    return AtchaPage(
      onRefresh: () async => refresh(),
      children: [
        // The week's page: the title and the dates, with the couple of this
        // week standing beside them.
        LoveBand(
          love: pickLove(LoveSpot.week, loveClock()),
          height: 140,
          child: AtchaPageTitle(
            title: reportId == null
                ? c.l10n.weeklyTitleThisWeek
                : c.l10n.weeklyTitlePastWeek,
            lead: week == null ? null : weekRange(c, week.start),
          ),
        ),
        const SizedBox(height: 16),
        if (reportId == null) ...[
          SegmentedControl<_WeekTab>(
            segments: [
              Segment(value: _WeekTab.overview, label: c.l10n.weeklyOurWeek),
              Segment(value: _WeekTab.topics, label: c.l10n.weeklyTopics),
              Segment(value: _WeekTab.learned, label: c.l10n.weeklyDiscoveries),
            ],
            selected: tab,
            onChanged: (v) => setState(() => tab = v),
          ),
          const SizedBox(height: 20),
        ],
        if (tab == _WeekTab.learned && reportId == null)
          const WeeklySharedInsights()
        else if (week == null)
          if (error != null)
            ErrorState(
              message: mapError(error).message(c.l10n),
              onRetry: refresh,
            )
          else if (reportId == null && overview.hasValue)
            Text(
              c.l10n.weeklyWeekTakesShapeHere,
              style: c.type.body.copyWith(color: c.ink),
            )
          else
            const SkeletonBox(height: 260, radius: AtchaRadius.lgAll)
        else if (tab == _WeekTab.topics && reportId == null)
          _WeekTopics(week)
        else ...[
          PaperCard(
            child: Builder(
              builder: (p) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: week.hasActivity
                    ? [
                        _Moments(week),
                        const SizedBox(height: AtchaSpace.lg),
                        WeekRhythm(week),
                        const SizedBox(height: AtchaSpace.xl),
                        WeeklyAlignment(
                          same: week.same,
                          different: week.different,
                          openText: week.openText,
                        ),
                      ]
                    // A week that has not started says so in words: no
                    // zeros, no empty bar.
                    : [
                        Text(
                          p.l10n.weeklyQuietWeek,
                          key: const ValueKey('week-quiet'),
                          style: p.type.question.copyWith(
                            color: p.ink,
                            fontSize: 21,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: AtchaSpace.lg),
                        WeekRhythm(week),
                      ],
              ),
            ),
          ),
        ],
        if (tab == _WeekTab.overview &&
            reportId == null &&
            overview.value != null) ...[
          const SizedBox(height: 20),
          if (overview.value!.history.isNotEmpty)
            _QuietDisclosure(
              title: c.l10n.weeklyOurPastWeeks,
              children: [
                for (final report in overview.value!.history)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      weekRange(
                        c,
                        DateTime.parse(report['week_start'] as String),
                      ),
                      style: c.type.subhead,
                    ),
                    trailing: const Icon(AtchaIcons.forward),
                    onTap: () => c.push('/us/weeks/${report['id']}'),
                  ),
              ],
            )
          else
            Text(
              c.l10n.weeklyWhenWeekEndsThis,
              style: c.type.caption.copyWith(color: c.inkSecondary),
            ),
        ],
      ],
    );
  }
}

/// This week's topics only (what you both answered since Monday), shown
/// for reading: each with its art and the week's same/different split.
/// Deliberately not tappable; the original game lives in Keşfet.
class _WeekTopics extends StatelessWidget {
  const _WeekTopics(this.week);
  final WeekSummary week;
  @override
  Widget build(BuildContext c) {
    final rows = [
      for (final row in week.topics)
        if (weekInt(row, 'count') > 0) row,
    ]..sort((a, b) => weekInt(b, 'count').compareTo(weekInt(a, 'count')));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          c.l10n.weeklyTopicsFromThisWeek,
          style: c.type.title3.copyWith(color: c.ink),
        ),
        const SizedBox(height: 4),
        Text(
          weekRange(c, week.start),
          style: c.type.caption.copyWith(color: c.inkSecondary),
        ),
        const SizedBox(height: 16),
        if (rows.isEmpty)
          Text(
            c.l10n.weeklyNoTopicAnsweredBy,
            style: c.type.body.copyWith(color: c.inkSecondary),
          ),
        for (final (i, row) in rows.indexed) ...[
          if (i > 0) const SizedBox(height: 12),
          _WeekTopicRow(row),
        ],
      ],
    );
  }
}

class _WeekTopicRow extends StatelessWidget {
  const _WeekTopicRow(this.row);
  final Map<String, dynamic> row;
  @override
  Widget build(BuildContext c) {
    final id = row['id'] as String?;
    final same = weekInt(row, 'same'), different = weekInt(row, 'different');
    final count = weekInt(row, 'count');
    final open = row.containsKey('open_text')
        ? weekInt(row, 'open_text')
        : (count - same - different).clamp(0, count);
    return GlassSurface(
      key: ValueKey('week-topic-${id ?? 'custom'}'),
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: SizedBox(
              width: 76,
              height: 60,
              child: id == null
                  ? const CatalogArt(CatalogVisual.conversation, maxHeight: 60)
                  : TopicArt(id, width: 76, maxHeight: 60),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  weekTitle(c, row['title'], c.l10n.weeklyQuestions),
                  style: c.type.headline.copyWith(color: c.ink),
                ),
                const SizedBox(height: 8),
                WeeklyAlignment(
                  same: same,
                  different: different,
                  openText: open,
                  compact: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuietDisclosure extends StatelessWidget {
  const _QuietDisclosure({required this.title, required this.children});
  final String title;
  final List<Widget> children;
  @override
  Widget build(BuildContext c) => GlassSurface(
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
    child: Material(
      type: MaterialType.transparency,
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        childrenPadding: const EdgeInsets.only(bottom: 16),
        shape: const Border(),
        collapsedShape: const Border(),
        trailing: Icon(AtchaIcons.expand, color: c.inkSecondary),
        title: Text(title, style: c.type.headline.copyWith(color: c.ink)),
        children: children,
      ),
    ),
  );
}
