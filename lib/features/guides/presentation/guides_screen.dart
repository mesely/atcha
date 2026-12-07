import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/supabase/failure.dart';
import '../../../design/design.dart';
import '../../play/presentation/hub/atolye_looks.dart';
import '../../play/presentation/hub/explore_header.dart'
    show ExploreSectionHeader;
import '../../play/presentation/hub/paper_bits.dart';
import '../../play/presentation/hub/play_visuals.dart';
import '../../play/presentation/play_format.dart';
import '../domain/guide.dart';
import 'guide_providers.dart';
import 'journey_bits.dart';
import 'journey_meta.dart';

/// Yolculuklar: every journey, calm and in the board's language. The title and
/// a plain line on what a journey is, then one featured (or the one you are in
/// the middle of) on a taped paper, then the rest by category as rows on the
/// canvas. Thoughtful content, not worksheets.
class GuidesScreen extends ConsumerWidget {
  const GuidesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final at = context.at;
    final async = ref.watch(guideCatalogProvider);
    final data = async.value;
    final progress = ref.watch(guideProgressProvider);

    final List<Widget> content;
    var sections = <(GuideCategory?, List<GuideSummary>)>[];
    if (data == null) {
      content = [
        const SizedBox(height: 28),
        if (async.hasError && !async.isLoading)
          ErrorState(
            title: l10n.guidesLoadErrorTitle,
            message: mapError(async.error!).message(l10n),
            onRetry: () => ref.invalidate(guideCatalogProvider),
          )
        else
          // The shape of what is coming: a featured paper, then rows with a
          // rounded cover and two lines.
          Skeleton(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SkeletonBox(
                  height: 380,
                  radius: BorderRadius.all(Radius.circular(22)),
                ),
                const SizedBox(height: 32),
                const SkeletonBox(width: 120, height: 22),
                const SizedBox(height: 14),
                for (var i = 0; i < 3; i++)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: [
                        SkeletonBox(
                          width: 64,
                          height: 64,
                          radius: BorderRadius.all(Radius.circular(16)),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SkeletonBox(width: 150, height: 16),
                              SizedBox(height: 8),
                              SkeletonBox(width: 190, height: 12),
                              SizedBox(height: 8),
                              SkeletonBox(width: 110, height: 12),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
      ];
    } else if (data.guides.isEmpty) {
      content = [
        JourneyNote(
          title: l10n.guidesEmptyTitle,
          message: l10n.guidesEmptyMessage,
        ),
      ];
    } else {
      final featured = _featured(data);
      content = [
        // The sticker on the paper's corner reaches above it.
        const SizedBox(height: 30),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: _FeaturedGuide(
              guide: featured,
              progress: progress[featured.id],
              onPressed: () => _open(context, featured),
            ),
          ),
        ),
      ];
      final finished = [
        for (final g in data.guides)
          if (_finished(g) && g.id != featured.id) g,
      ];
      sections = [
        for (final category in GuideCategory.values)
          if (_inCategory(data, category, featured) case final guides
              when guides.isNotEmpty)
            (category, guides),
        // What you finished together is not offered again among the rest: it
        // waits at the end, with its check.
        if (finished.isNotEmpty) (null, finished),
      ];
    }

    // The long list dissolves into the canvas 32 pt above the screen's edge
    // instead of running flush into it.
    final edge = MediaQuery.paddingOf(context).bottom + 32;
    final page = AtPage(
      maxWidth: AtchaSpace.hub,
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
            // The title may grow with large text (a fixed-height row would
            // cut it).
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Semantics(
                  header: true,
                  child: Text(
                    l10n.guidesTitle,
                    style: AtType.h1.copyWith(
                      fontSize: 38,
                      height: 44 / 38,
                      color: at.ivory,
                    ),
                    textScaler: AtchaType.displayScaler(context),
                  ),
                ),
              ),
            ),
            ...content,
          ],
        ),
        if (sections.isNotEmpty)
          SliverLayoutBuilder(
            builder: (context, constraints) {
              final columns = AtchaLayout.columnsFor(
                constraints.crossAxisExtent,
                minTileWidth: 340,
                spacing: 32,
                maxColumns: 2,
              );
              final rows = <Object>[
                for (final (category, guides) in sections) ...[
                  category ?? const _DoneHeader(),
                  for (var i = 0; i < guides.length; i += columns)
                    (
                      guides.sublist(i, math.min(i + columns, guides.length)),
                      i + columns >= guides.length,
                    ),
                ],
              ];
              return SliverList.builder(
                itemCount: rows.length,
                itemBuilder: (context, i) => switch (rows[i]) {
                  final GuideCategory c => _SectionHeader(
                    title: guideCategoryLabel(l10n, c),
                    plus: sections.any(
                      (s) => s.$1 == c && s.$2.any(_lockedRow),
                    ),
                  ),
                  _DoneHeader() => ExploreSectionHeader(
                    l10n.guidesDoneSection,
                    top: 30,
                    bottom: 4,
                  ),
                  (final List<GuideSummary> row, final bool last) => Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var c = 0; c < columns; c++) ...[
                        if (c > 0) const SizedBox(width: 32),
                        Expanded(
                          child: c < row.length
                              ? GuideRow(
                                  guide: row[c],
                                  progress: progress[row[c].id],
                                  last: last,
                                  onPressed: () => _open(context, row[c]),
                                )
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ],
                  ),
                  _ => const SizedBox.shrink(),
                },
              );
            },
          ),
      ],
    );
    return Stack(
      children: [
        Positioned.fill(child: page),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: edge,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [at.wine0.withValues(alpha: 0), at.wine0],
                  stops: [0, math.min(1, 32 / edge)],
                ),
              ),
            ),
          ),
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

  /// Atcha+ and not started: the row opens the offer, not the journey.
  static bool _lockedRow(GuideSummary g) =>
      g.locked && g.activeSessionId == null;

  /// Done together, and not open again right now.
  static bool _finished(GuideSummary g) =>
      g.activeSessionId == null && g.completedCount > 0;

  static List<GuideSummary> _inCategory(
    GuideCatalog data,
    GuideCategory category,
    GuideSummary featured,
  ) => [
    for (final g in data.inCategory(category))
      if (g.id != featured.id && !_finished(g)) g,
  ];
}

/// The header of the finished journeys' section (a marker in the row list).
class _DoneHeader {
  const _DoneHeader();
}

/// A section's name, and one Atcha+ tag at its right when some of its
/// journeys come with Atcha+ (each of those rows then carries only a quiet
/// key where the chevron would be).
class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.plus});

  final String title;
  final bool plus;

  @override
  Widget build(BuildContext context) {
    final header = ExploreSectionHeader(title, top: 30, bottom: 4);
    if (!plus) return header;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(child: header),
        const SizedBox(width: 12),
        const Padding(padding: EdgeInsets.only(bottom: 6), child: _PlusTag()),
      ],
    );
  }
}

/// "Atcha+" with its key, a small saffron pill.
class _PlusTag extends StatelessWidget {
  const _PlusTag();

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final tone = at.hue(AtHue.saffron);
    const ink = Color(0xFF2B0B17);
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 4, 10, 4),
      decoration: ShapeDecoration(
        color: tone.ink,
        shape: const StadiumBorder(),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const AtIcon(AtIcons.key, size: 13, color: ink),
          const SizedBox(width: 5),
          Text(
            context.l10n.atchaPlus,
            style: AtType.cap.copyWith(color: ink, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

/// The featured journey on a taped paper: its cover, the title and the intro,
/// set like the first page of a short essay; under it where you are
/// ([JourneyMeta]) and the way in. A paper-cut object is stuck on its corner.
class _FeaturedGuide extends StatelessWidget {
  const _FeaturedGuide({
    required this.guide,
    required this.onPressed,
    this.progress,
  });

  final GuideSummary guide;
  final VoidCallback onPressed;
  final JourneyProgress? progress;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    final continuing = guide.activeSessionId != null;
    final title = localized(context, guide.title);
    final (object, hue) = journeyLook(guide.category);
    final meta = JourneyMeta.of(
      guide,
      progress: progress,
      wide: true,
      showBar: true,
      onPaper: true,
    );
    final action = continuing ? l10n.guideContinue : l10n.guideStart;
    return AtPaper(
      onPressed: onPressed,
      semanticLabel: [title, ?meta.semanticLabel(l10n), action].join(', '),
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
      tapes: [AtTapeSpec(hue, left: 28, top: -11, tilt: -4, width: 76)],
      over: [
        Positioned(
          right: -8,
          top: -22,
          child: AtSticker(tilt: 5, child: AtObject(object, hue, size: 68)),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          JourneyCover(
            guideId: guide.id,
            category: guide.category,
            art: guide.art,
            height: 152,
          ),
          const SizedBox(height: 16),
          AtEyebrow(
            continuing
                ? l10n.guidesContinueEyebrow
                : l10n.guidesFeaturedEyebrow,
            onPaper: true,
          ),
          const SizedBox(height: 6),
          Text(
            title,
            style: AtType.h3.copyWith(color: at.ink),
            textScaler: AtchaType.displayScaler(context),
          ),
          const SizedBox(height: 8),
          // Four lines are kept for the intro, so a short one does not make
          // a smaller paper.
          ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: MediaQuery.textScalerOf(context).scale(20) * 4,
            ),
            child: Text(
              curlyQuotes(localized(context, guide.intro)),
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: AtType.small.copyWith(color: at.ink2),
            ),
          ),
          if (meta.visible) ...[const SizedBox(height: 16), meta],
          const SizedBox(height: 18),
          // The whole paper is the button; this is how it says so.
          ExcludeSemantics(
            child: IgnorePointer(
              child: AtButton(label: action, onPressed: () {}),
            ),
          ),
        ],
      ),
    );
  }
}

/// A journey as a row on the canvas (the board's `row()`): its cover, the
/// title, why, and where you are, a dashed rule under it.
class GuideRow extends StatelessWidget {
  const GuideRow({
    super.key,
    required this.guide,
    required this.onPressed,
    this.progress,
    this.last = false,
  });

  final GuideSummary guide;
  final VoidCallback onPressed;
  final JourneyProgress? progress;

  /// The last row of its group has no rule under it.
  final bool last;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    final title = localized(context, guide.title);
    final meta = JourneyMeta.of(guide, progress: progress);
    // Atcha+ is one tag on the section's header; the row keeps only a quiet
    // key in the chevron's place, so the title keeps the row's whole width.
    final locked = guide.locked && guide.activeSessionId == null;
    final body = Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 64,
            height: 64,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                JourneyCover(
                  guideId: guide.id,
                  category: guide.category,
                  art: guide.art,
                  height: 64,
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Where you are rides beside the title, so every row keeps
                // the same rhythm whatever its state.
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: AtType.rowTitle.copyWith(color: at.ivory),
                      ),
                    ),
                    if (meta.visible && !locked) ...[
                      const SizedBox(width: 8),
                      meta,
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  curlyQuotes(localized(context, guide.subtitle)),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AtType.small.copyWith(
                    color: at.ivory.withValues(alpha: .75),
                  ),
                ),
              ],
            ),
          ),
          // A gutter of its own for the chevron or key, the same width on
          // every row: a long subtitle stops short of it.
          const SizedBox(width: 12),
          SizedBox(
            width: 20,
            height: 64,
            child: Center(
              child: AtIcon(
                locked ? AtIcons.key : AtIcons.chevR,
                size: locked ? 16 : 20,
                color: at.ivory3,
              ),
            ),
          ),
        ],
      ),
    );
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: [title, ?meta.semanticLabel(l10n)].join(', '),
      excludeChildSemantics: true,
      scaleOnPress: false,
      builder: (context, state) => last
          ? body
          : DashedRuleBelow(
              color: at.ivory.withValues(alpha: .12),
              child: body,
            ),
    );
  }
}
