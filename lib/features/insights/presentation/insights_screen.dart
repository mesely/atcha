import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/router.dart';
import '../../../core/analytics/analytics.dart';
import '../../../core/supabase/failure.dart';
import '../../../core/time/clock.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../domain/insights_overview.dart';
import 'insights_providers.dart';

/// "Sizden notlar": what the two of you did together, described warmly
/// and plainly. Counts, this month's shared days, the themes you spend
/// time in, where you choose alike, what you learned, and the question it
/// all began with. Never a score, never one of you against the other.
class InsightsScreen extends ConsumerStatefulWidget {
  const InsightsScreen({super.key});

  @override
  ConsumerState<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends ConsumerState<InsightsScreen> {
  @override
  void initState() {
    super.initState();
    unawaited(ref.read(analyticsProvider).track(AnalyticsEvent.insightsViewed));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final overview = ref.watch(insightsOverviewProvider);

    Future<void> refresh() async {
      ref.invalidate(insightsOverviewProvider);
      await ref
          .read(insightsOverviewProvider.future)
          .catchError((Object _) => null);
    }

    final data = overview.value;
    final List<Widget> body;
    if (data == null) {
      body = overview.hasError && !overview.isLoading
          ? [
              ErrorState(
                title: l10n.insightsErrorTitle,
                message: mapError(overview.error!).message(l10n),
                onRetry: () => ref.invalidate(insightsOverviewProvider),
              ),
            ]
          : [
              Skeleton(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SkeletonBox(width: 120, height: 52),
                    const SizedBox(height: AtchaSpace.xl),
                    SkeletonBox.lines(3),
                    const SizedBox(height: AtchaSpace.x2l),
                    const SkeletonBox(height: 180, radius: AtchaRadius.lgAll),
                  ],
                ),
              ),
            ];
    } else if (data.totals.answeredTogether < insightsMinimumAnswered) {
      body = [_Sparse(overview: data)];
    } else {
      body = _rich(context, data);
    }

    // The large page title below names the page; a top-bar title would
    // repeat it.
    return AtchaPage(
      onRefresh: refresh,
      children: [
        AtchaPageTitle(title: l10n.insightsTitle, lead: l10n.insightsLead),
        const SizedBox(height: AtchaSpace.x2l),
        ...body,
      ],
    );
  }

  List<Widget> _rich(BuildContext context, InsightsOverview data) {
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final alike = [
      for (final p in data.packs)
        if (p.sameTotal >= insightsMinimumSameTotal) p,
    ];
    final themes = data.themesOverall;
    return [
      _Totals(totals: data.totals),
      const SizedBox(height: atchaSectionGap),
      SectionHeader(title: l10n.insightsMonthTitle),
      const SizedBox(height: AtchaSpace.md),
      _MonthDays(month: data.thisMonth),
      if (themes.isNotEmpty) ...[
        const SizedBox(height: atchaSectionGap),
        SectionHeader(
          title: l10n.insightsThemesTitle,
          subtitle: data.themesThisMonth.isEmpty
              ? null
              : l10n.insightsThemesThisMonth(
                  data.themesThisMonth.first.title.resolve(lang),
                ),
        ),
        const SizedBox(height: AtchaSpace.lg),
        _Themes(themes: themes),
      ],
      const SizedBox(height: atchaSectionGap),
      SectionHeader(
        title: l10n.insightsAlikeTitle,
        subtitle: l10n.insightsAlikeNote,
      ),
      const SizedBox(height: AtchaSpace.lg),
      if (alike.isEmpty)
        Text(
          l10n.insightsAlikeWaiting,
          style: context.type.subhead.copyWith(
            color: context.colors.textTertiary,
          ),
        )
      else
        _Alike(packs: alike),
      const SizedBox(height: atchaSectionGap),
      SectionHeader(
        title: l10n.insightsLearnedTitle,
        subtitle: l10n.insightsLearnedNote,
      ),
      const SizedBox(height: AtchaSpace.lg),
      _Learned(learned: data.learned),
      if (data.firstAnswer case final first?) ...[
        const SizedBox(height: atchaSectionGap),
        _FirstAnswer(first: first),
      ],
      const SizedBox(height: AtchaSpace.x2l),
    ];
  }
}

String _number(BuildContext context, int n) =>
    NumberFormat.decimalPattern(Localizations.localeOf(context).toLanguageTag())
        .format(n);

/// The big honest numbers: answered together leads, the rest follow in a
/// quiet grid divided by hairlines.
class _Totals extends StatelessWidget {
  const _Totals({required this.totals});

  final InsightTotals totals;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    final rest = [
      (
        AtchaObject.gameDie,
        totals.games,
        l10n.insightsTotalGames(totals.games),
        null,
      ),
      (
        AtchaObject.openBook,
        totals.guides,
        l10n.insightsTotalGuides(totals.guides),
        null,
      ),
      (
        AtchaObject.camera,
        totals.memories,
        l10n.insightsTotalMemories(totals.memories),
        totals.photos > 0
            ? '${_number(context, totals.photos)} '
                  '${l10n.insightsTotalPhotos(totals.photos)}'
            : null,
      ),
      (
        AtchaObject.bookmark,
        totals.saved,
        l10n.insightsTotalSaved(totals.saved),
        null,
      ),
    ];
    final answered = totals.answeredTogether;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          label: '$answered ${l10n.insightsTotalAnswered(answered)}',
          excludeSemantics: true,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _number(context, answered),
                      style: type.numeral.copyWith(
                        color: colors.textPrimary,
                        fontSize: type.numeral.fontSize! * 1.3,
                      ),
                      textScaler: AtchaType.displayScaler(context),
                    ),
                    Text(
                      l10n.insightsTotalAnswered(answered),
                      style: type.callout.copyWith(color: colors.textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(
                width: 104,
                height: 96,
                child: AtchaArt(AtchaArtwork.sharedHistory, maxHeight: 96),
              ),
            ],
          ),
        ),
        const SizedBox(height: AtchaSpace.xl),
        AtchaGrid(
          minTileWidth: 140,
          maxColumns: MediaQuery.textScalerOf(context).scale(13) > 19.5 ? 1 : 4,
          children: [
            for (final (object, n, label, detail) in rest)
              MergeSemantics(
                child: GlassSurface(
                  borderRadius: AtchaRadius.mdAll,
                  padding: const EdgeInsets.fromLTRB(
                    AtchaSpace.lg,
                    AtchaSpace.md,
                    AtchaSpace.md,
                    AtchaSpace.lg,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ObjectGlyph(object, size: 36),
                      const SizedBox(height: AtchaSpace.sm),
                      Text(
                        _number(context, n),
                        style: type.number.copyWith(color: colors.textPrimary),
                      ),
                      Text(
                        label,
                        style: type.footnote.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                      if (detail != null)
                        Text(
                          detail,
                          style: type.caption.copyWith(
                            color: colors.textTertiary,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

const double _dayDot = 30;

/// This month as a small calendar: the days you both answered are filled,
/// the others are just days. Nothing to keep, nothing to lose.
class _MonthDays extends ConsumerWidget {
  const _MonthDays({required this.month});

  final MonthTogether month;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final now = ref.watch(clockProvider)();
    final first = month.month ?? DateTime(now.year, now.month);
    final days = DateTime(first.year, first.month + 1, 0).day;
    final together = {
      for (final d in month.togetherDays)
        if (d.year == first.year && d.month == first.month) d.day,
    };
    final isThisMonth = now.year == first.year && now.month == first.month;
    // Monday-first weeks, as Turkish calendars are.
    final lead = (DateTime(first.year, first.month).weekday - 1) % 7;
    final weekdays = [
      for (var i = 0; i < 7; i++)
        DateFormat.E(locale).format(DateTime(2024, 1, 1 + i)),
    ];

    Widget cell(int day) {
      final on = together.contains(day);
      final future = isThisMonth && day > now.day;
      final today = isThisMonth && day == now.day;
      final date = DateTime(first.year, first.month, day);
      return Semantics(
        label: on
            ? l10n.insightsMonthDaySemantics(
                DateFormat.MMMMd(locale).format(date),
              )
            : null,
        excludeSemantics: true,
        child: Center(
          child: Container(
            width: _dayDot,
            height: _dayDot,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: on ? colors.rose : null,
              border: today && !on
                  ? Border.all(color: colors.textSecondary)
                  : null,
            ),
            child: Text(
              '$day',
              style: type.caption.copyWith(
                color: on
                    ? colors.onRose
                    : (future
                          ? colors.textTertiary.withValues(alpha: 0.5)
                          : colors.textTertiary),
                fontWeight: on ? FontWeight.w600 : FontWeight.w400,
              ),
              textScaler: TextScaler.noScaling,
            ),
          ),
        ),
      );
    }

    final cells = <Widget>[
      for (var i = 0; i < lead; i++) const SizedBox.shrink(),
      for (var d = 1; d <= days; d++) cell(d),
    ];
    return GlassSurface(
      padding: const EdgeInsets.all(AtchaSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.insightsMonthDays(together.length),
            style: type.headline.copyWith(color: colors.textPrimary),
          ),
          const SizedBox(height: AtchaSpace.xs),
          Text(
            l10n.insightsMonthExtras(month.games, month.guides, month.memories),
            style: type.footnote.copyWith(color: colors.textTertiary),
          ),
          const SizedBox(height: AtchaSpace.lg),
          ExcludeSemantics(
            child: Row(
              children: [
                for (final w in weekdays)
                  Expanded(
                    child: Text(
                      w,
                      textAlign: TextAlign.center,
                      style: type.caption.copyWith(color: colors.textTertiary),
                      textScaler: TextScaler.noScaling,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AtchaSpace.sm),
          GridView.count(
            crossAxisCount: 7,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: AtchaSpace.xs,
            childAspectRatio: 1.15,
            padding: EdgeInsets.zero,
            children: cells,
          ),
        ],
      ),
    );
  }
}

/// The themes you spend most time in: each with its object, a count and a
/// bar measured against the first (relative, never a target).
class _Themes extends StatelessWidget {
  const _Themes({required this.themes});

  final List<ThemeCount> themes;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final top = themes.first.count == 0 ? 1 : themes.first.count;
    return Column(
      children: [
        for (final (i, t) in themes.indexed) ...[
          if (i > 0) const SizedBox(height: AtchaSpace.md),
          MergeSemantics(
            child: Row(
              children: [
                ObjectGlyph(AtchaObject.forPack(t.packId)),
                const SizedBox(width: AtchaSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              t.title.resolve(lang),
                              style: type.headline.copyWith(
                                color: colors.textPrimary,
                              ),
                            ),
                          ),
                          Text(
                            l10n.insightsThemeCount(t.count),
                            style: type.footnote.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AtchaSpace.sm),
                      AtchaProgressBar(
                        value: t.count / top,
                        color: i == 0
                            ? colors.rose
                            : colors.rose.withValues(alpha: 0.55),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Per theme, how often you picked the same thing, always with its
/// denominator. Same and different are both good news: sage and rose.
class _Alike extends StatelessWidget {
  const _Alike({required this.packs});

  final List<PackInsight> packs;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    return GlassSurface(
      padding: const EdgeInsets.fromLTRB(
        AtchaSpace.lg,
        AtchaSpace.sm,
        AtchaSpace.lg,
        AtchaSpace.sm,
      ),
      child: Column(
        children: [
          for (final (i, p) in packs.indexed) ...[
            if (i > 0)
              Container(
                height: AtchaSpace.hairline,
                color: colors.borderSubtle,
              ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AtchaSpace.md),
              child: MergeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            p.title.resolve(lang),
                            style: type.subhead.copyWith(
                              color: colors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          _alikeTag(l10n, p.same / p.sameTotal),
                          style: type.footnote.copyWith(
                            color: p.same / p.sameTotal >= _similar
                                ? colors.sage
                                : (p.same / p.sameTotal <= _surprise
                                      ? colors.rose
                                      : colors.textSecondary),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AtchaSpace.sm),
                    _SplitBar(same: p.same, total: p.sameTotal),
                    const SizedBox(height: AtchaSpace.xs),
                    Text(
                      l10n.insightsAlikeLine(p.same, p.sameTotal),
                      style: type.caption.copyWith(color: colors.textTertiary),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

const double _similar = 0.6;
const double _surprise = 0.4;

String _alikeTag(AppLocalizations l10n, double ratio) => ratio >= _similar
    ? l10n.insightsAlikeSimilar
    : ratio <= _surprise
    ? l10n.insightsAlikeSurprise
    : l10n.insightsAlikeMixed;

/// Same on the left in sage, different on the right in rose, with a small
/// gap: two colours of good, not a fill against a track.
class _SplitBar extends StatelessWidget {
  const _SplitBar({required this.same, required this.total});

  final int same;
  final int total;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final differ = total - same;
    return ExcludeSemantics(
      child: SizedBox(
        height: AtchaSpace.sm - AtchaSpace.xxs,
        child: Row(
          children: [
            if (same > 0)
              Expanded(
                flex: same,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.sage,
                    borderRadius: AtchaRadius.pillAll,
                  ),
                ),
              ),
            if (same > 0 && differ > 0) const SizedBox(width: AtchaSpace.xs),
            if (differ > 0)
              Expanded(
                flex: differ,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.rose.withValues(alpha: 0.7),
                    borderRadius: AtchaRadius.pillAll,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// What you learned about each other: the count, then recent examples on
/// paper, each opening its answers.
class _Learned extends StatelessWidget {
  const _Learned({required this.learned});

  final LearnedTogether learned;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    if (learned.count == 0) {
      return Text(
        l10n.insightsLearnedEmpty,
        style: context.type.subhead.copyWith(
          color: context.colors.textTertiary,
        ),
      );
    }
    return PaperCard(
      tilt: -0.006,
      child: Builder(
        builder: (context) {
          final type = context.type;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.insightsLearnedCount(learned.count),
                      style: type.title2.copyWith(color: context.ink),
                    ),
                  ),
                  const ObjectGlyph(
                    AtchaObject.lightBulb,
                    size: 40,
                    onPaper: true,
                  ),
                ],
              ),
              for (final r in learned.recent) ...[
                const SizedBox(height: AtchaSpace.md),
                Container(height: AtchaSpace.hairline, color: context.hairline),
                const SizedBox(height: AtchaSpace.md),
                AtchaPressable(
                  onPressed: () => context.push(Routes.answer(r.itemId)),
                  semanticLabel: r.prompt.resolve(lang),
                  semanticHint: l10n.timelineOpenAnswersHint,
                  excludeChildSemantics: true,
                  borderRadius: AtchaRadius.smAll,
                  builder: (context, state) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        r.prompt.resolve(lang),
                        style: type.callout.copyWith(color: context.ink),
                      ),
                      const SizedBox(height: AtchaSpace.xs),
                      Row(
                        children: [
                          Icon(
                            r.source == LearnedSource.prediction
                                ? AtchaIcons.predict
                                : AtchaIcons.didntKnow,
                            size: AtchaIcons.scaled(context, 14),
                            color: context.inkTertiary,
                          ),
                          const SizedBox(width: AtchaSpace.xs),
                          Text(
                            r.source == LearnedSource.prediction
                                ? l10n.insightsLearnedFromPrediction
                                : l10n.insightsLearnedFromReaction,
                            style: type.caption.copyWith(
                              color: context.inkTertiary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// The question it all began with, as a pull-quote.
class _FirstAnswer extends StatelessWidget {
  const _FirstAnswer({required this.first});

  final FirstAnswer first;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final prompt = first.prompt.resolve(lang);
    final date = DateFormat.yMMMMd(locale).format(first.day ?? first.at);
    return AtchaPressable(
      onPressed: first.itemId.isEmpty
          ? null
          : () => context.push(Routes.answer(first.itemId)),
      semanticLabel: '${l10n.insightsFirstTitle}. $prompt. $date',
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.lgAll,
      builder: (context, state) => GlassSurface(
        tint: colors.champagne.withValues(alpha: 0.08),
        padding: const EdgeInsets.all(AtchaSpace.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Eyebrow(
                    l10n.insightsFirstTitle,
                    color: colors.champagne,
                  ),
                ),
                ObjectGlyph(
                  AtchaObject.seedling,
                  size: 40,
                  color: colors.champagne,
                ),
              ],
            ),
            const SizedBox(height: AtchaSpace.sm),
            Text(
              l10n.quoted(prompt),
              style: type.quote.copyWith(
                color: colors.textPrimary,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: AtchaSpace.sm),
            Text(
              date,
              style: type.caption.copyWith(color: colors.textTertiary),
            ),
          ],
        ),
      ),
    );
  }
}

/// Not enough yet: an honest count, a seedling, and the way to more.
class _Sparse extends StatelessWidget {
  const _Sparse({required this.overview});

  final InsightsOverview overview;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PaperCard(
          child: Builder(
            builder: (context) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AtchaStateMotif(
                  AtchaStateKind.noInsights,
                  size: AtchaStateMotifSize.hero,
                ),
                const SizedBox(height: AtchaSpace.md),
                Text(
                  l10n.insightsSparseTitle,
                  style: context.type.title2.copyWith(color: context.ink),
                ),
                const SizedBox(height: AtchaSpace.sm),
                Text(
                  l10n.insightsSparseBody(overview.totals.answeredTogether),
                  style: context.type.callout.copyWith(
                    color: context.inkSecondary,
                  ),
                ),
                const SizedBox(height: AtchaSpace.xl),
                AtchaButton.primary(
                  label: l10n.insightsSparseAction,
                  onPressed: () => context.go(Routes.today),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: atchaSectionGap),
        SectionHeader(title: l10n.insightsMonthTitle),
        const SizedBox(height: AtchaSpace.md),
        _MonthDays(month: overview.thisMonth),
        if (overview.firstAnswer case final first?) ...[
          const SizedBox(height: atchaSectionGap),
          _FirstAnswer(first: first),
        ],
      ],
    );
  }
}
