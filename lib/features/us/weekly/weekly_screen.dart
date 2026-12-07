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

String weekRange(BuildContext c, DateTime start, {bool long = false}) {
  final locale = Localizations.localeOf(c).toString();
  final end = start.add(const Duration(days: 6));
  // [long]: the months in full ("28 Eylül – 4 Ekim"), and once when the
  // week stays in one month ("5 – 11 Ekim").
  final day = DateFormat(long ? 'd MMMM' : 'd MMM', locale);
  if (long && start.month == end.month) {
    return '${start.day} – ${day.format(end)}';
  }
  return '${day.format(start)} – ${day.format(end)}';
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

/// The week's three counts as three equal plates (the board's plate: a
/// rounded paper in the count's own colour, a hand-cut icon on a blob, the
/// number in the serif). A plate is the same size in every language: the
/// label block is measured against the labels of all seven languages (two
/// lines at least), so "Ortak cevap" on one line and "Gemeinsame Antworten"
/// on two leave the icons, the numbers and the plates in the same place on
/// any phone. At large text the plates stack, each a full row.
class _Moments extends StatelessWidget {
  const _Moments(this.week);
  final WeekSummary week;

  static const double _gap = 10;
  static const EdgeInsets _padding = EdgeInsets.symmetric(
    horizontal: 8,
    vertical: 12,
  );

  @override
  Widget build(BuildContext c) {
    // Only what happened: a zero is not a count worth showing, and one or
    // two plates share the row equally (never a lone plate and two gaps).
    final items = [
      for (final item in [
        (week.answers, c.l10n.weeklySharedAnswers, AtIcons.quote, AtHue.rose),
        (week.games, c.l10n.weeklyGames, AtIcons.puzzle, AtHue.coral),
        (week.journeys, c.l10n.weeklyJourneys, AtIcons.map, AtHue.cini),
      ])
        if (item.$1 > 0) item,
    ];
    if (items.isEmpty) return const SizedBox.shrink();
    final at = c.at;
    final number = AtType.h3.copyWith(color: at.ink);
    final label = AtType.cap.copyWith(color: at.ink2);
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
        Widget plate(int index, (int, String, String, AtHue) item) =>
            MergeSemantics(
              key: ValueKey('week-stat-$index'),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: at.hue(item.$4).paper,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: const [
                    BoxShadow(color: Color(0x2614020A), offset: Offset(0, 2)),
                  ],
                ),
                child: Padding(
                  padding: _padding,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ExcludeSemantics(
                        child: AtIcon(
                          item.$3,
                          size: 20,
                          color: at.ink,
                          blob: 'a',
                          blobColor: at.hue(item.$4).ink,
                        ),
                      ),
                      const SizedBox(height: 6),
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
                plate(i, item),
              ],
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, item) in items.indexed) ...[
              if (i > 0) const SizedBox(width: _gap),
              Expanded(child: plate(i, item)),
            ],
          ],
        );
      },
    );
  }
}

/// A count-based distribution, including unassessed open answers. No
/// relationship score, and no colour of "good" or "bad": the same answers
/// and the different ones are two calm hues side by side.
class WeeklyAlignment extends StatelessWidget {
  const WeeklyAlignment({
    super.key,
    required this.same,
    required this.different,
    required this.openText,
    this.compact = false,
    this.unavailable = false,
    this.onPaper,
  });
  final int same, different, openText;
  final bool compact, unavailable;

  /// On paper (ink) or on the canvas (ivory); null reads the surrounding
  /// old-style paper scope.
  final bool? onPaper;
  @override
  Widget build(BuildContext c) {
    final total = same + different + openText;
    final at = c.at;
    final paper = onPaper ?? c.onPaper;
    final fg = paper ? at.ink : at.ivory;
    final fg2 = paper ? at.ink2 : at.ivory2;
    final sameColor = at.hue(AtHue.nar).ink;
    final differentColor = at.hue(AtHue.cini).ink;
    final neutral = (paper ? at.ink3 : at.ivory3).withValues(alpha: .45);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!compact && total > 0) ...[
          Text(
            c.l10n.weeklyColorsOurAnswers,
            style: AtType.lead.copyWith(color: fg),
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
                              child: ColoredBox(color: sameColor),
                            ),
                          if (different > 0)
                            Expanded(
                              flex: different,
                              child: ColoredBox(color: differentColor),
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
            style: AtType.cap.copyWith(color: fg2),
          )
        else
          Wrap(
            spacing: 14,
            runSpacing: 8,
            children: [
              for (final item in [
                if (same > 0) (same, c.l10n.weeklySame, sameColor),
                if (different > 0)
                  (different, c.l10n.weeklyDifferent, differentColor),
                if (openText > 0) (openText, c.l10n.weeklyOpenAnswers, neutral),
              ])
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: item.$3,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${item.$1} ${item.$2}',
                      style: AtType.cap.copyWith(color: fg),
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
          child: HeroScope(inverse: false, child: _content(onPaper: false)),
        ),
      );
    }
    return AtPaper(
      padding: const EdgeInsets.all(18),
      tapes: const [AtTapeSpec(AtHue.nar, left: 22, tilt: -4)],
      onPressed: onPressed,
      semanticLabel: context.l10n.weeklyOurWeek,
      child: _content(onPaper: true),
    );
  }

  Widget _content({required bool onPaper}) {
    return Builder(
      builder: (c) {
        final at = c.at;
        final fg = onPaper ? at.ink : at.ivory;
        final fg2 = onPaper ? at.ink2 : at.ivory2;
        final art = ClipRRect(
          key: const ValueKey('weekly-card-art'),
          borderRadius: BorderRadius.circular(14),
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
                        style: AtType.lead.copyWith(color: fg),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        weekRange(c, week.start),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AtType.cap.copyWith(color: fg2),
                      ),
                    ],
                  ),
                ),
                trailing ??
                    AtIcon(
                      AtIcons.chevR,
                      color: onPaper ? at.ink3 : at.ivory3,
                      size: 20,
                    ),
              ],
            ),
            const SizedBox(height: 12),
            if (expandArt) Expanded(child: art) else art,
            const SizedBox(height: 12),
            _Moments(week),
            const SizedBox(height: 12),
            WeekRhythm(week, compact: true, onPaper: onPaper),
          ],
        );
      },
    );
  }
}

enum _WeekTab { overview, topics, learned }

/// "Bu hafta biz" (and an archived past week): the dates in the serif, the
/// pair looking over the paper that holds the week's counts, its rhythm and
/// how your answers fell; topics and what you learned a chip away.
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
    final at = c.at;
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

    final showsPaper =
        week != null &&
        !(reportId == null && tab != _WeekTab.overview) &&
        !(tab == _WeekTab.learned && reportId == null);
    return AtPage(
      title: reportId == null
          ? c.l10n.weeklyTitleThisWeek
          : c.l10n.weeklyTitlePastWeek,
      onRefresh: () async => refresh(),
      children: [
        if (week != null)
          Semantics(
            header: true,
            child: Text(
              weekRange(c, week.start),
              style: AtType.h2.copyWith(color: at.ivory),
              textScaler: AtchaType.displayScaler(c),
            ),
          ),
        // The pair looks over the paper's top edge: the gap above the paper is
        // theirs, so the chips sit above it (never under the pair).
        if (reportId == null) ...[
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              AtChip(
                c.l10n.weeklyOurWeek,
                on: tab == _WeekTab.overview,
                hue: AtHue.nar,
                onPressed: () => setState(() => tab = _WeekTab.overview),
              ),
              AtChip(
                c.l10n.weeklyTopics,
                on: tab == _WeekTab.topics,
                hue: AtHue.nar,
                onPressed: () => setState(() => tab = _WeekTab.topics),
              ),
              AtChip(
                c.l10n.weeklyDiscoveries,
                on: tab == _WeekTab.learned,
                hue: AtHue.nar,
                onPressed: () => setState(() => tab = _WeekTab.learned),
              ),
            ],
          ),
          SizedBox(height: showsPaper ? 74 : 20),
        ] else
          SizedBox(height: showsPaper ? 74 : 16),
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
              style: AtType.body.copyWith(color: at.ivory),
            )
          else
            const SkeletonBox(height: 260, radius: AtchaRadius.lgAll)
        else if (tab == _WeekTab.topics && reportId == null)
          _WeekTopics(week)
        else
          _WeekPaper(week),
        if (tab == _WeekTab.overview &&
            reportId == null &&
            overview.value != null) ...[
          const SizedBox(height: 22),
          if (overview.value!.history.isNotEmpty)
            _QuietDisclosure(
              title: c.l10n.weeklyOurPastWeeks,
              children: [
                for (final (i, report) in overview.value!.history.indexed)
                  AtRow(
                    title: weekRange(
                      c,
                      DateTime.parse(report['week_start'] as String),
                    ),
                    divider: i < overview.value!.history.length - 1,
                    onPressed: () => c.push('/us/weeks/${report['id']}'),
                  ),
              ],
            )
          else
            Text(
              c.l10n.weeklyWhenWeekEndsThis,
              style: AtType.cap.copyWith(color: at.ivory2),
            ),
        ],
      ],
    );
  }
}

/// The week on paper: the counts, the rhythm and how the answers fell, or
/// (a week that has not started) one line in words: no zeros, no empty bar.
class _WeekPaper extends StatelessWidget {
  const _WeekPaper(this.week);
  final WeekSummary week;

  @override
  Widget build(BuildContext c) {
    final at = c.at;
    return LayoutBuilder(
      builder: (c, bounds) => AtPaper(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
        tapes: const [AtTapeSpec(AtHue.nar, left: 22, tilt: -4)],
        under: [
          if (bounds.maxWidth >= 300)
            AtPeek(left: bounds.maxWidth - 190, top: -64, size: 92, tilt: 4),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: week.hasActivity
              ? [
                  _Moments(week),
                  const SizedBox(height: 20),
                  WeekRhythm(week, onPaper: true),
                  const SizedBox(height: 22),
                  WeeklyAlignment(
                    same: week.same,
                    different: week.different,
                    openText: week.openText,
                    onPaper: true,
                  ),
                ]
              : [
                  Text(
                    c.l10n.weeklyQuietWeek,
                    key: const ValueKey('week-quiet'),
                    style: AtType.lead.copyWith(
                      color: at.ink,
                      fontSize: 21,
                      height: 28 / 21,
                    ),
                  ),
                  const SizedBox(height: 18),
                  WeekRhythm(week, onPaper: true),
                ],
        ),
      ),
    );
  }
}

/// This week's topics only (what you both answered since Monday), shown
/// for reading: each with its medal and the week's same/different split.
/// Deliberately not tappable; the original game lives in Keşfet.
class _WeekTopics extends StatelessWidget {
  const _WeekTopics(this.week);
  final WeekSummary week;
  @override
  Widget build(BuildContext c) {
    final at = c.at;
    final rows = [
      for (final row in week.topics)
        if (weekInt(row, 'count') > 0) row,
    ]..sort((a, b) => weekInt(b, 'count').compareTo(weekInt(a, 'count')));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          c.l10n.weeklyTopicsFromThisWeek,
          style: AtType.section.copyWith(color: at.ivory),
        ),
        const SizedBox(height: 4),
        Text(
          weekRange(c, week.start),
          style: AtType.cap.copyWith(color: at.ivory2),
        ),
        const SizedBox(height: 16),
        if (rows.isEmpty)
          Text(
            c.l10n.weeklyNoTopicAnsweredBy,
            style: AtType.body.copyWith(color: at.ivory2),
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
    final at = c.at;
    final id = row['id'] as String?;
    final same = weekInt(row, 'same'), different = weekInt(row, 'different');
    final count = weekInt(row, 'count');
    final open = row.containsKey('open_text')
        ? weekInt(row, 'open_text')
        : (count - same - different).clamp(0, count);
    return AtFelt(
      key: ValueKey('week-topic-${id ?? 'custom'}'),
      padding: const EdgeInsets.all(14),
      radius: 18,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: SizedBox(
              width: 56,
              height: 56,
              child: id == null
                  ? const Center(child: AtObject('cards', AtHue.lav, size: 44))
                  : TopicMedal(id, size: 56),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  weekTitle(c, row['title'], c.l10n.weeklyQuestions),
                  style: AtType.rowTitle.copyWith(color: at.ivory),
                ),
                const SizedBox(height: 10),
                WeeklyAlignment(
                  same: same,
                  different: different,
                  openText: open,
                  compact: true,
                  onPaper: false,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A felt that opens on a small list (the past weeks).
class _QuietDisclosure extends StatefulWidget {
  const _QuietDisclosure({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  State<_QuietDisclosure> createState() => _QuietDisclosureState();
}

class _QuietDisclosureState extends State<_QuietDisclosure> {
  var _open = false;

  @override
  Widget build(BuildContext c) {
    final at = c.at;
    return AtFelt(
      radius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AtchaPressable(
            onPressed: () => setState(() => _open = !_open),
            semanticLabel: widget.title,
            excludeChildSemantics: true,
            borderRadius: BorderRadius.circular(18),
            scaleOnPress: false,
            builder: (context, state) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.title,
                      style: AtType.rowTitle.copyWith(color: at.ivory),
                    ),
                  ),
                  AnimatedRotation(
                    turns: _open ? .5 : 0,
                    duration: c.motion.fast,
                    child: AtIcon(AtIcons.chevD, color: at.ivory3, size: 20),
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: c.motion.base,
            curve: c.motion.curve,
            alignment: Alignment.topCenter,
            child: _open
                ? Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Column(children: widget.children),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}
