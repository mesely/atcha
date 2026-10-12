import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/supabase/failure.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../discuss/domain/discussion.dart';
import '../../discuss/presentation/discussion_providers.dart';
import '../../insights/presentation/insights_providers.dart';
import 'monthly_checkin.dart';
import 'weekly_data.dart';
import 'weekly_shared_insights.dart';

String wt(BuildContext c, String tr, String en) =>
    Localizations.localeOf(c).languageCode == 'en' ? en : tr;
String weekRange(BuildContext c, DateTime start) {
  final locale = Localizations.localeOf(c).languageCode;
  final end = start.add(const Duration(days: 6));
  return '${DateFormat('d MMM', locale).format(start)} – ${DateFormat('d MMM', locale).format(end)}';
}

String weekTitle(BuildContext c, Object? title, [String fallback = '']) {
  if (title is! Map) return fallback;
  return '${title[Localizations.localeOf(c).languageCode] ?? title['tr'] ?? fallback}';
}

// The untouched masters (background keying erased parts of the glass forms),
// re-encoded at 1080 px (1.0.7: 3.1 MB of 2048 px JPEG → ~0.1 MB).
class _WeeklyArt extends StatelessWidget {
  const _WeeklyArt();
  @override
  Widget build(BuildContext c) => ClipRRect(
    borderRadius: AtchaRadius.mdAll,
    child: AspectRatio(
      aspectRatio: 1.5,
      child: Image.asset(
        'assets/art/backdrops/weekly_moment_${c.colors.variant == AtchaThemeVariant.red ? 'red' : 'sun'}.webp',
        width: double.infinity,
        fit: BoxFit.cover,
        cacheWidth: 720,
        excludeFromSemantics: true,
      ),
    ),
  );
}

class _Moments extends StatelessWidget {
  const _Moments(this.week);
  final WeekSummary week;
  @override
  Widget build(BuildContext c) => LayoutBuilder(
    builder: (c, bounds) {
      final wide = MediaQuery.textScalerOf(c).scale(14) > 21;
      final width = wide ? bounds.maxWidth : (bounds.maxWidth - 16) / 3;
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final item in [
            (
              week.answers,
              wt(c, 'Ortak cevap', 'Shared answers'),
              AtchaIcons.quote,
            ),
            (week.games, wt(c, 'Oyun', 'Games'), AtchaIcons.play),
            (week.journeys, wt(c, 'Yolculuk', 'Journeys'), AtchaIcons.forward),
          ])
            Container(
              width: width,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
              decoration: BoxDecoration(
                color: c.ink.withValues(alpha: .045),
                borderRadius: AtchaRadius.mdAll,
              ),
              child: Column(
                children: [
                  Icon(item.$3, color: c.inkSecondary, size: 18),
                  const SizedBox(height: 6),
                  Text(
                    '${item.$1}',
                    style: c.type.title1.copyWith(color: c.ink),
                  ),
                  Text(
                    item.$2,
                    textAlign: TextAlign.center,
                    style: c.type.caption.copyWith(color: c.inkSecondary),
                  ),
                ],
              ),
            ),
        ],
      );
    },
  );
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
    String percent(int count) =>
        total == 0 ? '0%' : '${(100 * count / total).round()}%';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!compact && total > 0) ...[
          Text(
            wt(c, 'Cevaplarımızın renkleri', 'The colors of our answers'),
            style: c.type.title3.copyWith(color: c.ink),
          ),
          const SizedBox(height: 14),
        ],
        Semantics(
          label: wt(
            c,
            '$same aynı, $different farklı, $openText açık uçlu cevap',
            '$same same, $different different, $openText open answers',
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
            wt(
              c,
              unavailable
                  ? 'Bu eski haftada dağılım kaydedilmemiş.'
                  : 'Henüz ortak cevap yok.',
              unavailable
                  ? 'This past week has no saved distribution.'
                  : 'No shared answers yet.',
            ),
            style: c.type.caption.copyWith(color: c.inkSecondary),
          )
        else
          Wrap(
            spacing: 14,
            runSpacing: 8,
            children: [
              for (final item in [
                (same, wt(c, 'Aynı', 'Same'), green),
                (different, wt(c, 'Farklı', 'Different'), red),
                if (openText > 0)
                  (
                    openText,
                    wt(c, 'Açık uçlu', 'Open answers'),
                    c.inkSecondary,
                  ),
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
                      '${item.$1} ${item.$2}${compact ? '' : ' · ${percent(item.$1)}'}',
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
          message: wt(context, 'Tekrar deneyebilirsin.', 'You can try again.'),
          title: wt(
            context,
            'Haftanız yüklenemedi.',
            'Could not load your week.',
          ),
          onRetry: () => ref.invalidate(weeklyOverviewProvider),
        );
      }
      return const SkeletonBox(height: 220, radius: AtchaRadius.lgAll);
    }
    return PaperCard(
      padding: const EdgeInsets.all(16),
      onPressed: () => context.push('/us/week'),
      child: Builder(
        builder: (c) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    wt(c, 'Bu hafta biz', 'Our week'),
                    style: c.type.title2.copyWith(color: c.ink),
                  ),
                ),
                Icon(AtchaIcons.forward, color: c.inkSecondary, size: 20),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              weekRange(c, data.current.start),
              style: c.type.footnote.copyWith(color: c.inkSecondary),
            ),

            const SizedBox(height: 12),
            const SizedBox(
              width: double.infinity,
              height: 160,
              child: _WeeklyArt(),
            ),
            const SizedBox(height: 12),
            _Moments(data.current),
          ],
        ),
      ),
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
      ref.invalidate(checkinProvider);
      ref.invalidate(discussionHistoryProvider(DiscussionFilter.questions));
      if (reportId != null) {
        ref.invalidate(weeklyReportProvider(reportId!));
      }
    }

    return AtchaPage(
      onRefresh: () async => refresh(),
      children: [
        AtchaPageTitle(
          title: wt(
            c,
            reportId == null ? 'Bu hafta biz' : 'Birlikte geçen haftamız',
            reportId == null ? 'Our week' : 'Our week together',
          ),
          lead: week == null ? null : weekRange(c, week.start),
        ),
        const SizedBox(height: 24),
        if (reportId == null) ...[
          SegmentedControl<_WeekTab>(
            segments: [
              Segment(
                value: _WeekTab.overview,
                label: wt(c, 'Haftamız', 'Our week'),
              ),
              Segment(
                value: _WeekTab.topics,
                label: wt(c, 'Konular', 'Topics'),
              ),
              Segment(
                value: _WeekTab.learned,
                label: wt(c, 'Öğrendiklerimiz', 'Discoveries'),
              ),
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
              wt(
                c,
                'Eşleştiğinizde haftanız burada birlikte şekillenecek.',
                'Your week takes shape here once you connect.',
              ),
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
                children: [
                  const _WeeklyArt(),
                  const SizedBox(height: 18),
                  _Moments(week),
                  const SizedBox(height: 24),
                  WeeklyAlignment(
                    same: week.same,
                    different: week.different,
                    openText: week.openText,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          _QuietDisclosure(
            title: wt(c, 'Etkinlik bazlı uyum', 'By activity'),
            children: [
              for (final row in week.formats)
                _AlignmentDetail(row, activity: true),
              if (week.formats.isEmpty) const _NoDetails(),
            ],
          ),
          const SizedBox(height: 12),
          _QuietDisclosure(
            title: wt(c, 'Konu bazlı uyum', 'By topic'),
            children: [
              for (final row in week.topics) _AlignmentDetail(row),
              if (week.topics.isEmpty) const _NoDetails(),
            ],
          ),
          // Optional, once a month, under the week.
          if (reportId == null) ...[
            const SizedBox(height: 20),
            const MonthlyCheckinCard(),
          ],
        ],
        if (tab == _WeekTab.overview &&
            reportId == null &&
            overview.value != null) ...[
          const SizedBox(height: 20),
          if (overview.value!.history.isNotEmpty)
            _QuietDisclosure(
              title: wt(c, 'Geçmiş haftalarımız', 'Our past weeks'),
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
              wt(
                c,
                'Hafta bitince bu küçük özet geçmişinizde kalacak.',
                'When the week ends, this little recap stays in your history.',
              ),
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
          wt(c, 'Bu hafta konuştuğunuz konular', 'Topics from this week'),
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
            wt(
              c,
              'Bu hafta ikinizin de cevapladığı bir konu henüz yok.',
              'No topic answered by you both this week yet.',
            ),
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
                  weekTitle(
                    c,
                    row['title'],
                    wt(c, 'Kendi sorularınız', 'Your questions'),
                  ),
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

class _NoDetails extends StatelessWidget {
  const _NoDetails();
  @override
  Widget build(BuildContext c) =>
      const WeeklyAlignment(same: 0, different: 0, openText: 0, compact: true);
}

class _AlignmentDetail extends StatelessWidget {
  const _AlignmentDetail(this.row, {this.activity = false});
  final Map<String, dynamic> row;
  final bool activity;
  @override
  Widget build(BuildContext c) {
    final same = weekInt(row, 'same'), different = weekInt(row, 'different');
    final count = weekInt(row, activity ? 'answers' : 'count');
    final open = row.containsKey('open_text')
        ? weekInt(row, 'open_text')
        : (count - same - different).clamp(0, count);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            weekTitle(
              c,
              row['title'],
              wt(c, 'Kendi sorularınız', 'Your questions'),
            ),
            style: c.type.headline.copyWith(color: c.ink),
          ),
          const SizedBox(height: 10),
          WeeklyAlignment(
            same: same,
            different: different,
            openText: open,
            compact: true,
            unavailable: activity && !row.containsKey('answers'),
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
