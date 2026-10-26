import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/supabase/failure.dart';
import '../../../core/time/clock.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../personalization/couple_context.dart';
import '../../play/presentation/hub/play_visuals.dart';
import '../../play/presentation/play_format.dart';
import '../../play/presentation/play_providers.dart';
import '../../premium/data/entitlement_repository.dart';
import '../domain/date_idea.dart';
import 'ideas/date_ideas_controller.dart';
import 'ideas/idea_cards.dart';
import 'ideas/idea_sheet.dart';
import 'plans/plan_editor.dart';

export 'ideas/date_ideas_controller.dart'
    show DateIdeasController, dateIdeasProvider, ideaTagLabel;

/// Date discovery that makes you want to browse: one featured idea, the
/// ones you kept, a "kısa ve tatlı" shelf and the whole catalog as an
/// image-led mosaic. Facet chips narrow it; tapping an idea opens it
/// close up. Ideas are activities, never venues.
class DateIdeasScreen extends ConsumerStatefulWidget {
  const DateIdeasScreen({super.key});

  @override
  ConsumerState<DateIdeasScreen> createState() => _DateIdeasScreenState();
}

enum _View { all, saved }

class _DateIdeasScreenState extends ConsumerState<DateIdeasScreen> {
  final Set<IdeaTag> _filters = {};
  _View _view = _View.all;
  String? _notice;

  Future<void> _toggle(String id) async {
    setState(() => _notice = null);
    try {
      await ref.read(dateIdeasProvider.notifier).toggle(id);
    } on Object catch (e) {
      if (mounted) setState(() => _notice = mapError(e).message(context.l10n));
    }
  }

  void _open(DateIdea idea) {
    final saved =
        ref.read(dateIdeasProvider).value?.saved.contains(idea.id) ?? false;
    if (ref.read(exploreLockedProvider) && !saved) {
      context.push(Routes.premium(source: 'date_idea'));
    } else {
      showIdeaSheet(context, idea: idea, onToggle: () => _toggle(idea.id));
    }
  }

  void _clear() => setState(() {
    _filters.clear();
    _view = _View.all;
  });

  Future<void> _refresh() async {
    ref.invalidate(dateIdeasProvider);
    await ref
        .read(dateIdeasProvider.future)
        .catchError((Object _) => const DateIdeasData(ideas: [], saved: {}));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final async = ref.watch(dateIdeasProvider);
    final locked = ref.watch(playCatalogProvider).value?.dateIdeasLocked ?? 0;
    final data = async.value;

    // Every state is explicit: a skeleton while loading, the error with a
    // way back, the catalog, or an honest empty state. Never a blank page.
    final List<Widget> content;
    if (data == null) {
      content = [
        SliverToBoxAdapter(
          child: async.hasError && !async.isLoading
              ? Padding(
                  padding: const EdgeInsets.only(top: AtchaSpace.x2l),
                  child: ErrorState(
                    title: l10n.ideasLoadErrorTitle,
                    message: mapError(async.error!).message(l10n),
                    onRetry: () => ref.invalidate(dateIdeasProvider),
                  ),
                )
              : const _IdeasSkeleton(),
        ),
      ];
    } else if (data.ideas.isEmpty) {
      content = [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: AtchaSpace.x2l),
            child: EmptyState(
              title: l10n.ideasNoneTitle,
              message: l10n.ideasNoneMessage,
              motif: AtchaStateKind.missing,
              actionLabel: l10n.commonRetry,
              onAction: _refresh,
            ),
          ),
        ),
      ];
    } else {
      content = _content(context, data, locked);
    }

    final savedCount = data?.saved.length ?? 0;
    return AtchaPage(
      notice: _notice,
      maxWidth: AtchaSpace.hub,
      onRefresh: _refresh,
      slivers: [
        SliverList.list(
          children: [
            // Title left, a small scene right: the Anılar / Konuş header.
            Row(
              children: [
                Expanded(
                  child: AtchaPageTitle(
                    title: l10n.ideasTitle,
                    lead: l10n.ideasLead,
                  ),
                ),
                if (MediaQuery.textScalerOf(context).scale(13) <= 19.5) ...[
                  const SizedBox(width: AtchaSpace.md),
                  const ExcludeSemantics(
                    child: SizedBox(
                      width: 88,
                      height: 80,
                      child: AtchaArt(AtchaArtwork.ideasHero, maxHeight: 80),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: AtchaSpace.xl),
            Align(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: double.infinity),
                child: SegmentedControl<_View>(
                  segments: [
                    Segment(value: _View.all, label: l10n.ideasPlaceAll),
                    Segment(
                      value: _View.saved,
                      label: l10n.ideasSavedFilter,
                      icon: savedCount > 0 ? AtchaIcons.saved : AtchaIcons.save,
                    ),
                  ],
                  selected: _view,
                  onChanged: (v) => setState(() => _view = v),
                ),
              ),
            ),
            const SizedBox(height: AtchaSpace.lg),
            _FacetBar(
              selected: _filters,
              onToggle: (t) => setState(() {
                final next = toggleIdeaFacet(_filters, t);
                _filters
                  ..clear()
                  ..addAll(next);
              }),
            ),
          ],
        ),
        ...content,
      ],
    );
  }

  /// The page below the filters, as slivers: the long catalog is built
  /// row by row as it scrolls in.
  List<Widget> _content(BuildContext context, DateIdeasData raw, int locked) {
    final l10n = context.l10n;
    // In season first (GMT+3, Mediterranean); a long-distance couple sees
    // their "at the same time" ideas first. Stable: otherwise catalog order.
    final today = ref.read(clockProvider)();
    final far = ref.watch(coupleContextProvider).value?.longDistance ?? false;
    int rank(DateIdea i) =>
        dateSeasonRank(i, today) * 2 +
        (far && !i.tags.contains(IdeaTag.uzakMesafe) ? 1 : 0);
    final sorted = [...raw.ideas.indexed]
      ..sort((a, b) {
        final r = rank(a.$2).compareTo(rank(b.$2));
        return r != 0 ? r : a.$1.compareTo(b.$1);
      });
    final data = DateIdeasData(
      ideas: [for (final (_, i) in sorted) i],
      saved: raw.saved,
      plans: raw.plans,
    );
    final filtering = _filters.isNotEmpty;
    final pool = [
      for (final idea in data.ideas)
        if (_view == _View.all || data.saved.contains(idea.id)) idea,
    ];
    final shown = [
      for (final idea in pool)
        if (ideaMatches(idea, _filters)) idea,
    ];

    Widget mosaic(
      List<DateIdea> ideas, {
      int lockedAt = -1,
      int heavyFirst = 0,
    }) => _IdeaMosaic(
      ideas: ideas,
      saved: data.saved,
      onToggle: _toggle,
      onOpen: _open,
      locked: lockedAt >= 0 ? locked : 0,
      lockedAt: lockedAt,
      heavyFirst: heavyFirst,
    );

    if (_view == _View.saved && data.saved.isEmpty) {
      return [
        SliverList.list(
          children: [
            const SizedBox(height: AtchaSpace.x2l),
            EmptyState(
              title: l10n.ideasSavedEmptyTitle,
              message: l10n.ideasSavedEmptyMessage,
              art: const AtchaEmptyStateArt(
                AtchaArtwork.savedEmpty,
                maxHeight: 120,
                fallback: AtchaStateMotif(
                  AtchaStateKind.saved,
                  size: AtchaStateMotifSize.state,
                ),
              ),
              actionLabel: l10n.ideasPlaceAll,
              onAction: () => setState(() => _view = _View.all),
            ),
          ],
        ),
      ];
    }

    if (filtering || _view == _View.saved) {
      return [
        SliverList.list(
          children: [
            const SizedBox(height: AtchaSpace.lg),
            _ResultLine(
              count: shown.length,
              onClear: filtering ? () => setState(_filters.clear) : null,
            ),
            const SizedBox(height: AtchaSpace.lg),
            if (shown.isEmpty)
              EmptyState(
                title: l10n.ideasEmptyTitle,
                message: l10n.ideasEmptyMessage,
                icon: AtchaIcons.filter,
                actionLabel: l10n.ideasClearFilters,
                onAction: _clear,
              ),
          ],
        ),
        if (shown.isNotEmpty) mosaic(shown, heavyFirst: 4),
      ];
    }

    // The browsing view: a featured idea, your saved shelf, short ones,
    // then everything.
    // The featured idea opens the page: coloured art, never a white card.
    final variant = context.colors.variant;
    final tones = [for (final i in data.ideas) dateIdeaTone(i, variant)];
    final mid =
        (tones.reduce((a, b) => a < b ? a : b) +
            tones.reduce((a, b) => a > b ? a : b)) /
        2;
    final featured =
        [
          for (final i in data.ideas)
            if (dateIdeaTone(i, variant) >= mid) i,
        ].firstOrNull ??
        data.ideas.first;
    final rest = [
      for (final i in data.ideas)
        if (i.id != featured.id) i,
    ];
    final savedIdeas = [
      for (final i in data.ideas)
        if (data.saved.contains(i.id)) i,
    ];
    final short = [
      for (final i in rest)
        if (ideaIsShort(i)) i,
    ];
    final planned = [
      for (final i in data.ideas)
        if (data.plans[i.id] case final p? when !p.isBare) (i, p),
    ];
    final growth = textGrowth(context);
    Widget shelf(List<DateIdea> ideas, {required bool allSaved}) => _BleedShelf(
      height: 140 + 84 * growth,
      itemWidth: 168,
      itemCount: ideas.length,
      itemBuilder: (context, n) {
        final i = ideas[n];
        return IdeaTile(
          idea: i,
          saved: allSaved || data.saved.contains(i.id),
          panelHeight: 120,
          onToggle: () => _toggle(i.id),
          onOpen: () => _open(i),
        );
      },
    );
    return [
      SliverList.list(
        children: [
          if (planned.isNotEmpty) ...[
            const SizedBox(height: AtchaSpace.xl),
            SectionHeader(hue: AtchaHue.shared, title: l10n.planShelfTitle),
            const SizedBox(height: AtchaSpace.md),
            _BleedShelf(
              height: 112 + 60 * growth,
              itemWidth: 236,
              itemCount: planned.length,
              itemBuilder: (context, n) {
                final (idea, plan) = planned[n];
                return _PlanCard(
                  idea: idea,
                  plan: plan,
                  onPressed: () => context.push(Routes.plan(plan.planId)),
                );
              },
            ),
          ],
          const SizedBox(height: AtchaSpace.xl),
          IdeaFeatureCard(
            idea: featured,
            saved: data.saved.contains(featured.id),
            onToggle: () => _toggle(featured.id),
            onOpen: () => _open(featured),
          ),
          if (savedIdeas.isNotEmpty) ...[
            const SizedBox(height: atchaSectionGap),
            SectionHeader(
              hue: AtchaHue.shared,
              title: l10n.ideasSavedShelf,
              actionLabel: l10n.commonSeeAll,
              onAction: () => setState(() => _view = _View.saved),
            ),
            const SizedBox(height: AtchaSpace.md),
            shelf(savedIdeas, allSaved: true),
          ],
          if (short.length >= 3) ...[
            const SizedBox(height: atchaSectionGap),
            SectionHeader(
              hue: AtchaHue.shared,
              title: l10n.ideasShortShelf,
              subtitle: l10n.ideasShortShelfSubtitle,
            ),
            const SizedBox(height: AtchaSpace.md),
            shelf(short, allSaved: false),
          ],
          const SizedBox(height: atchaSectionGap),
          SectionHeader(
            hue: AtchaHue.shared,
            title: l10n.ideasAllTitle,
            subtitle: l10n.ideasResultCount(data.ideas.length),
          ),
          const SizedBox(height: AtchaSpace.lg),
        ],
      ),
      mosaic(rest, lockedAt: 4, heavyFirst: 4),
    ];
  }
}

/// One of your plans: when (or "Planınız"), the idea, the place.
class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.idea,
    required this.plan,
    required this.onPressed,
  });

  final DateIdea idea;
  final DatePlan plan;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final title = localized(context, idea.title);
    final when = planWhenLine(context, plan);
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: [title, ?when, ?plan.venue].join(', '),
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.lgAll,
      builder: (context, state) => PaperCard(
        padding: const EdgeInsets.all(AtchaSpace.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  AtchaIcons.calendar,
                  size: AtchaIcons.scaled(context, 14),
                  color: context.inkSecondary,
                ),
                const SizedBox(width: AtchaSpace.xs),
                Expanded(
                  child: Text(
                    when ?? context.l10n.planEyebrow,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.type.footnote.copyWith(
                      color: context.inkSecondary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AtchaSpace.sm),
            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: context.type.headline.copyWith(color: context.ink),
            ),
            if (plan.venue != null) ...[
              const Spacer(),
              Text(
                plan.venue!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.type.subhead.copyWith(
                  color: context.inkSecondary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The facet chips: a scrolling row on phones, a wrap on wide screens.
class _FacetBar extends StatelessWidget {
  const _FacetBar({required this.selected, required this.onToggle});

  final Set<IdeaTag> selected;
  final ValueChanged<IdeaTag> onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final chips = [
      for (final t in ideaFacets)
        AtchaChip(
          label: ideaTagLabel(l10n, t),
          icon: ideaTagIcon(t),
          selected: selected.contains(t),
          onPressed: () => onToggle(t),
        ),
    ];
    return Semantics(
      container: true,
      label: l10n.ideasFiltersLabel,
      child: context.breakpoint.isWide
          ? Wrap(
              spacing: AtchaSpace.sm,
              runSpacing: AtchaSpace.sm,
              children: chips,
            )
          : _BleedShelf.wrapRow(children: chips),
    );
  }
}

class _ResultLine extends StatelessWidget {
  const _ResultLine({required this.count, this.onClear});

  final int count;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        Expanded(
          child: Semantics(
            liveRegion: true,
            child: Text(
              l10n.ideasResultCount(count),
              style: context.type.headline.copyWith(
                color: context.colors.textPrimary,
              ),
            ),
          ),
        ),
        if (onClear != null)
          AtchaButton.tertiary(
            label: l10n.ideasClearFilters,
            icon: AtchaIcons.close,
            compact: true,
            onPressed: onClear,
          ),
      ],
    );
  }
}

/// A horizontal shelf that bleeds past the page's side padding to the
/// screen edges. Item shelves build their cards as they scroll in.
class _BleedShelf extends StatelessWidget {
  const _BleedShelf({
    required this.itemCount,
    required this.itemBuilder,
    required this.height,
    required this.itemWidth,
  }) : children = const [],
       row = false;

  const _BleedShelf.wrapRow({required this.children})
    : height = 0,
      itemWidth = 0,
      itemCount = 0,
      itemBuilder = null,
      row = true;

  final List<Widget> children;
  final int itemCount;
  final IndexedWidgetBuilder? itemBuilder;
  final double height;
  final double itemWidth;
  final bool row;

  @override
  Widget build(BuildContext context) {
    // The page column is inset by the gutter; reach back to the edges.
    const inset = AtchaSpace.gutter;
    final Widget list = row
        ? SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: inset),
            child: Row(
              children: [
                for (final (i, c) in children.indexed) ...[
                  if (i > 0) const SizedBox(width: AtchaSpace.sm),
                  c,
                ],
              ],
            ),
          )
        : AtchaShelf(
            itemWidth: itemWidth,
            height: height,
            itemCount: itemCount,
            itemBuilder: itemBuilder!,
          );
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth + 2 * inset;
        return SizedBox(
          height: row ? AtchaSpace.minTarget * textGrowth(context) : height,
          child: OverflowBox(minWidth: width, maxWidth: width, child: list),
        );
      },
    );
  }
}

/// One row of the mosaic, decided before anything is built.
sealed class _MosaicRow<T> {
  const _MosaicRow();
}

/// Up to [columns] ideas side by side ([items] may be shorter on the last
/// row; empty slots stay empty).
class _TilesRow<T> extends _MosaicRow<T> {
  const _TilesRow(this.items, this.columns);
  final List<T> items;
  final int columns;
}

class _WideRow<T> extends _MosaicRow<T> {
  const _WideRow(this.item, {this.mirrored = false});
  final T item;

  /// Art on the right: wide cards alternate sides so the page stays even.
  final bool mirrored;
}

class _LockedRow<T> extends _MosaicRow<T> {
  const _LockedRow();
}

/// The mosaic's rows for [count] ideas, in a testable form: a list of
/// indices for a tiles row, `wide:<index>` for a wide card and `locked`
/// for the premium invitation.
@visibleForTesting
List<Object> ideaMosaicPlan(
  int count, {
  required int columns,
  required bool phone,
  int lockedAt = -1,
}) => [
  for (final r in _plan(
    List<int>.generate(count, (i) => i),
    columns: columns,
    phone: phone,
    lockedAt: lockedAt,
  ))
    switch (r) {
      _TilesRow(:final items) => items,
      _WideRow(:final item) => 'wide:$item',
      _LockedRow() => 'locked',
    },
];

/// The phone pattern is pair, pair, wide, repeat; wide screens use rows of
/// [columns]. A non-negative [lockedAt] places the premium invitation once,
/// after that many ideas.
List<_MosaicRow<T>> _plan<T>(
  List<T> items, {
  required int columns,
  required bool phone,
  required int lockedAt,
}) {
  final rows = <_MosaicRow<T>>[];
  final rest = [...items];
  final take = phone ? 2 : columns;
  var placed = 0;
  var pattern = 0;
  var wide = 0;
  var placedLocked = lockedAt < 0;
  while (rest.isNotEmpty) {
    if (!placedLocked && placed >= lockedAt) {
      rows.add(_LockedRow<T>());
      placedLocked = true;
      continue;
    }
    if (phone && pattern == 2) {
      rows.add(_WideRow<T>(rest.removeAt(0), mirrored: wide.isOdd));
      wide += 1;
      placed += 1;
    } else {
      var n = math.min(take, rest.length);
      // A row stops at the invitation, so it lands after exactly lockedAt.
      if (!placedLocked && lockedAt > placed && lockedAt < placed + n) {
        n = lockedAt - placed;
      }
      final row = [for (var k = 0; k < n; k++) rest.removeAt(0)];
      rows.add(_TilesRow<T>(row, take));
      placed += n;
    }
    pattern = (pattern + 1) % 3;
  }
  if (!placedLocked) rows.add(_LockedRow<T>());
  return rows;
}

/// The catalog as a mosaic, built lazily row by row: on phones, two-up rows
/// broken every few rows by one wide card; on wide screens a growing grid.
/// [locked] premium ideas appear once, as an invitation after [lockedAt]
/// tiles.
class _IdeaMosaic extends StatelessWidget {
  const _IdeaMosaic({
    required this.ideas,
    required this.saved,
    required this.onToggle,
    required this.onOpen,
    this.locked = 0,
    this.lockedAt = -1,
    this.heavyFirst = 0,
  });

  final List<DateIdea> ideas;
  final Set<String> saved;

  /// Leading cells that should show coloured (not white) art.
  final int heavyFirst;
  final ValueChanged<String> onToggle;
  final ValueChanged<DateIdea> onOpen;
  final int locked;
  final int lockedAt;

  @override
  Widget build(BuildContext context) {
    final wide = context.breakpoint.isWide;
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final columns = wide
            ? AtchaLayout.columnsFor(
                constraints.crossAxisExtent,
                minTileWidth: 200,
              )
            : 2;
        final variant = context.colors.variant;
        // Dark and light art diagonal from each other, the rarer tone
        // spread over the whole list; the first rows (the first screen)
        // keep white-background art further down.
        final rows = _plan<DateIdea>(
          balancedOrder(
            ideas,
            (i) => dateIdeaTone(i, variant),
            columns: wide ? columns : 2,
            heavyFirst: heavyFirst,
          ),
          columns: columns,
          phone: !wide,
          lockedAt: locked > 0 ? lockedAt : -1,
        );
        return SliverList.separated(
          itemCount: rows.length,
          separatorBuilder: (_, _) => const SizedBox(height: AtchaSpace.xl),
          itemBuilder: (context, n) => _row(context, rows[n]),
        );
      },
    );
  }

  Widget _tile(DateIdea i) => IdeaTile(
    idea: i,
    saved: saved.contains(i.id),
    onToggle: () => onToggle(i.id),
    onOpen: () => onOpen(i),
  );

  Widget _row(BuildContext context, _MosaicRow<DateIdea> row) => switch (row) {
    _LockedRow() => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LockedIdeasCard(
          count: locked,
          onPressed: () => context.push(Routes.premium(source: 'ideas')),
        ),
        LockedIdeasShelf(
          onPressed: () => context.push(Routes.premium(source: 'ideas')),
        ),
      ],
    ),
    _WideRow(item: final idea, :final mirrored) => _WideIdea(
      idea: idea,
      mirrored: mirrored,
      saved: saved.contains(idea.id),
      onToggle: () => onToggle(idea.id),
      onOpen: () => onOpen(idea),
    ),
    _TilesRow(items: final ideas, :final columns) => IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var c = 0; c < columns; c++) ...[
            if (c > 0) const SizedBox(width: AtchaSpace.md),
            Expanded(
              child: c < ideas.length ? _tile(ideas[c]) : const SizedBox(),
            ),
          ],
        ],
      ),
    ),
  };
}

/// A wide idea for the phone mosaic: the panel on the left, the idea and
/// its first lines on the right.
class _WideIdea extends StatelessWidget {
  const _WideIdea({
    required this.idea,
    required this.saved,
    required this.onToggle,
    required this.onOpen,
    this.mirrored = false,
  });

  final DateIdea idea;
  final bool mirrored;
  final bool saved;
  final VoidCallback onToggle;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final type = context.type;
    final colors = context.colors;
    final title = localized(context, idea.title);
    return Stack(
      children: [
        AtchaPressable(
          onPressed: onOpen,
          semanticLabel: title,
          excludeChildSemantics: true,
          borderRadius: AtchaRadius.lgAll,
          pressScale: context.motion.pressScaleSubtle,
          builder: (context, state) => IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              textDirection: mirrored
                  ? (Directionality.of(context) == TextDirection.ltr
                        ? TextDirection.rtl
                        : TextDirection.ltr)
                  : null,
              children: [
                SizedBox(
                  width: 128,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 128),
                    child: DateIdeaArt(idea, maxHeight: 128),
                  ),
                ),
                const SizedBox(width: AtchaSpace.lg),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      top: AtchaSpace.xs,
                      right: mirrored ? 0 : AtchaSpace.x2l,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          title,
                          style: type.headline.copyWith(
                            color: colors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: AtchaSpace.xs),
                        Text(
                          localized(context, idea.body),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: type.footnote.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: AtchaSpace.sm),
                        MetaRow(items: ideaMeta(l10n, idea)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          top: -AtchaSpace.sm,
          right: -AtchaSpace.sm,
          child: IdeaSaveButton(
            saved: saved,
            title: title,
            onPressed: onToggle,
          ),
        ),
      ],
    );
  }
}

class _IdeasSkeleton extends StatelessWidget {
  const _IdeasSkeleton();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AtchaSpace.xl),
      child: Skeleton(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SkeletonBox(height: 300, radius: AtchaRadius.xlAll),
            const SizedBox(height: AtchaSpace.x2l),
            for (var r = 0; r < 2; r++) ...[
              const Row(
                children: [
                  Expanded(
                    child: SkeletonBox(height: 148, radius: AtchaRadius.lgAll),
                  ),
                  SizedBox(width: AtchaSpace.md),
                  Expanded(
                    child: SkeletonBox(height: 148, radius: AtchaRadius.lgAll),
                  ),
                ],
              ),
              const SizedBox(height: AtchaSpace.xl),
            ],
          ],
        ),
      ),
    );
  }
}
