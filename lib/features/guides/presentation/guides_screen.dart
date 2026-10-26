import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/supabase/failure.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../play/presentation/hub/play_visuals.dart';
import '../../play/presentation/play_format.dart';
import '../domain/guide.dart';
import 'guide_providers.dart';

/// Every guide, editorial and calm: one featured (or the one you're in
/// the middle of) on paper, then the rest by category as quiet rows.
/// Thoughtful content, not worksheets.
class GuidesScreen extends ConsumerWidget {
  const GuidesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(guideCatalogProvider);
    final data = async.value;

    final List<Widget> content;
    var sections = <(GuideCategory, List<GuideSummary>)>[];
    if (data == null) {
      content = [
        const SizedBox(height: AtchaSpace.xl),
        if (async.hasError && !async.isLoading)
          ErrorState(
            title: l10n.guidesLoadErrorTitle,
            message: mapError(async.error!).message(l10n),
            onRetry: () => ref.invalidate(guideCatalogProvider),
          )
        else
          Skeleton(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SkeletonBox(height: 280, radius: AtchaRadius.lgAll),
                const SizedBox(height: AtchaSpace.x2l),
                for (var i = 0; i < 3; i++) ...[
                  SkeletonBox.lines(3),
                  const SizedBox(height: AtchaSpace.xl),
                ],
              ],
            ),
          ),
      ];
    } else if (data.guides.isEmpty) {
      content = [
        const SizedBox(height: AtchaSpace.xl),
        EmptyState(
          title: l10n.guidesEmptyTitle,
          message: l10n.guidesEmptyMessage,
          icon: AtchaIcons.guides,
        ),
      ];
    } else {
      final featured = _featured(data);
      content = [
        const SizedBox(height: AtchaSpace.xl),
        _FeaturedGuide(
          guide: featured,
          onPressed: () => context.push(
            featured.locked && featured.activeSessionId == null
                ? Routes.premium(source: 'guides')
                : featured.activeSessionId != null
                ? Routes.guideSession(featured.activeSessionId!)
                : Routes.guide(featured.id),
          ),
        ),
      ];
      sections = [
        for (final category in GuideCategory.values)
          if (_inCategory(data, category, featured) case final guides
              when guides.isNotEmpty)
            (
              category,
              // White and coloured covers alternate down the list.
              balancedOrder(
                guides,
                (g) => guideTone(g.id, context.colors.variant),
                columns: 1,
              ),
            ),
      ];
    }

    return AtchaPage(
      maxWidth: AtchaSpace.hub,
      backdropTint: guidesWorld(context).ink,
      onRefresh: () async {
        ref.invalidate(guideCatalogProvider);
        await ref
            .read(guideCatalogProvider.future)
            .catchError((Object _) => GuideCatalog.empty);
      },
      // The 40+ journeys are built as they near the screen (their covers
      // decode only then), not all at once on open.
      slivers: [
        SliverList.list(
          children: [
            AtchaPageTitle(title: l10n.guidesTitle, lead: l10n.guidesLead),
            ...content,
          ],
        ),
        if (sections.isNotEmpty)
          SliverLayoutBuilder(
            builder: (context, constraints) {
              final columns = AtchaLayout.columnsFor(
                constraints.crossAxisExtent,
                minTileWidth: 340,
                spacing: AtchaSpace.xl,
                maxColumns: 2,
              );
              final rows = <Object>[
                for (final (category, guides) in sections) ...[
                  category,
                  for (var i = 0; i < guides.length; i += columns)
                    guides.sublist(i, math.min(i + columns, guides.length)),
                ],
              ];
              return SliverList.builder(
                itemCount: rows.length,
                itemBuilder: (context, i) => switch (rows[i]) {
                  final GuideCategory c => Padding(
                    padding: const EdgeInsets.only(
                      top: atchaSectionGap,
                      bottom: AtchaSpace.sm,
                    ),
                    child: SectionHeader(
                      hue: AtchaHue.journey,
                      title: guideCategoryLabel(l10n, c),
                    ),
                  ),
                  final List<GuideSummary> row => Padding(
                    padding: const EdgeInsets.only(bottom: AtchaSpace.xs),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (var c = 0; c < columns; c++) ...[
                          if (c > 0) const SizedBox(width: AtchaSpace.xl),
                          Expanded(
                            child: c < row.length
                                ? GuideRow(
                                    guide: row[c],
                                    onPressed: () => _open(context, row[c]),
                                  )
                                : const SizedBox.shrink(),
                          ),
                        ],
                      ],
                    ),
                  ),
                  _ => const SizedBox.shrink(),
                },
              );
            },
          ),
      ],
    );
  }

  static void _open(BuildContext context, GuideSummary g) => unawaited(
    context.push(
      g.activeSessionId != null
          ? Routes.guideSession(g.activeSessionId!)
          : g.locked
          ? Routes.premium(source: 'guides')
          : Routes.guide(g.id),
    ),
  );

  /// The one you're in the middle of, else the first open one you haven't
  /// done, else the first.
  static GuideSummary _featured(GuideCatalog data) {
    for (final g in data.guides) {
      if (g.activeSessionId != null) return g;
    }
    for (final g in data.guides) {
      if (!g.locked && g.completedCount == 0) return g;
    }
    return data.guides.first;
  }

  static List<GuideSummary> _inCategory(
    GuideCatalog data,
    GuideCategory category,
    GuideSummary featured,
  ) => [
    for (final g in data.inCategory(category))
      if (g.id != featured.id) g,
  ];
}

/// The featured guide on paper: the object, the title and the intro,
/// set like the first page of a short essay.
class _FeaturedGuide extends StatelessWidget {
  const _FeaturedGuide({required this.guide, required this.onPressed});

  final GuideSummary guide;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final continuing = guide.activeSessionId != null;
    final title = localized(context, guide.title);
    return PaperCard(
      stack: 1,
      onPressed: onPressed,
      semanticLabel: title,
      padding: const EdgeInsets.fromLTRB(
        AtchaSpace.xl,
        AtchaSpace.lg,
        AtchaSpace.xl,
        AtchaSpace.xl,
      ),
      child: Builder(
        builder: (context) {
          final type = context.type;
          final colors = context.colors;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: AtchaSpace.sm),
                      child: Eyebrow(
                        continuing
                            ? l10n.guidesContinueEyebrow
                            : l10n.guidesFeaturedEyebrow,
                        color: colors.roseDeep,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AtchaSpace.sm),
              ClipRRect(
                borderRadius: AtchaRadius.lgAll,
                child: GuideArt(
                  guide.id,
                  guide.category,
                  guide.art,
                  maxHeight: 176,
                ),
              ),
              const SizedBox(height: AtchaSpace.md),
              Text(
                title,
                style: type.title1.copyWith(color: context.ink),
                textScaler: AtchaType.displayScaler(context),
              ),
              const SizedBox(height: AtchaSpace.sm),
              Text(
                localized(context, guide.intro),
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: type.body.copyWith(color: context.inkSecondary),
              ),
              const SizedBox(height: AtchaSpace.lg),
              Row(
                children: [
                  Expanded(
                    child: MetaRow(
                      items: [
                        (AtchaIcons.waiting, l10n.guideMinutes(guide.minutes)),
                        (
                          AtchaIcons.steps,
                          l10n.guideStepCount(guide.stepCount),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    continuing ? l10n.guideContinue : l10n.guideStart,
                    style: type.subhead.copyWith(
                      color: colors.roseDeep,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: AtchaSpace.xs),
                  Icon(
                    AtchaIcons.forward,
                    size: AtchaIcons.scaled(context, 16),
                    color: colors.roseDeep,
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

/// A guide as a quiet editorial row on wine: object, title, promise,
/// minutes and steps. No box.
class GuideRow extends StatelessWidget {
  const GuideRow({super.key, required this.guide, required this.onPressed});

  final GuideSummary guide;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final type = context.type;
    final colors = context.colors;
    final title = localized(context, guide.title);
    final minutes = l10n.guideMinutes(guide.minutes);
    final steps = l10n.guideStepCount(guide.stepCount);
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: [
        title,
        minutes,
        steps,
        if (guide.locked) l10n.playLockedPremium,
      ].join(', '),
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.lgAll,
      builder: (context, state) => AnimatedContainer(
        duration: context.motion.fast,
        padding: const EdgeInsets.symmetric(vertical: AtchaSpace.sm),
        decoration: BoxDecoration(
          color: state.highlighted ? colors.pressOverlay : null,
          borderRadius: AtchaRadius.lgAll,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Opacity(
              opacity: 1,
              child: Padding(
                padding: const EdgeInsets.only(top: AtchaSpace.xs),
                child: ClipRRect(
                  borderRadius: AtchaRadius.smAll,
                  child: SizedBox(
                    width: 96,
                    height: 64,
                    child: GuideArt(guide.id, guide.category, guide.art),
                  ),
                ),
              ),
            ),
            const SizedBox(width: AtchaSpace.md),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: AtchaSpace.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: type.headline.copyWith(color: colors.textPrimary),
                    ),
                    const SizedBox(height: AtchaSpace.xxs),
                    Text(
                      localized(context, guide.subtitle),
                      style: type.subhead.copyWith(color: colors.textSecondary),
                    ),
                    const SizedBox(height: AtchaSpace.sm),
                    Row(
                      children: [
                        Flexible(
                          child: MetaRow(
                            items: [
                              (AtchaIcons.waiting, minutes),
                              (AtchaIcons.steps, steps),
                            ],
                          ),
                        ),
                        if (guide.locked) ...[
                          const SizedBox(width: AtchaSpace.md),
                          LockBadge(size: 22, label: l10n.playLockedPremium),
                        ] else if (guide.activeSessionId != null) ...[
                          const SizedBox(width: AtchaSpace.md),
                          Text(
                            l10n.guideInProgressBadge,
                            style: type.footnote.copyWith(color: colors.rose),
                          ),
                        ] else if (guide.completedCount > 0) ...[
                          const SizedBox(width: AtchaSpace.md),
                          Icon(
                            AtchaIcons.successFill,
                            size: AtchaIcons.scaled(context, 14),
                            color: colors.sage,
                          ),
                          const SizedBox(width: AtchaSpace.xs),
                          Text(
                            l10n.guideCompletedBadge,
                            style: type.footnote.copyWith(color: colors.sage),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
