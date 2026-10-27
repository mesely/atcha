import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/supabase/failure.dart';
import '../../../core/time/clock.dart';
import '../../../design/art/art.dart' show dateSeasonRank;
import '../../../design/design.dart';
import '../../personalization/couple_context.dart';
import '../../play/presentation/hub/atolye_looks.dart';
import '../../play/presentation/hub/explore_header.dart';
import '../../play/presentation/hub/hub_sections.dart';
import '../../play/presentation/play_format.dart';
import '../../play/presentation/play_providers.dart';
import '../../premium/data/entitlement_repository.dart';
import '../domain/date_idea.dart';
import 'ideas/date_ideas_controller.dart';
import 'ideas/idea_cards.dart';
import 'ideas/idea_sheet.dart';
import 'plans/plan_editor.dart';
import 'widgets/date_bits.dart';

export 'ideas/date_ideas_controller.dart'
    show DateIdeasController, dateIdeasProvider, ideaTagLabel;

/// The page's side gutter (the board's 24 pt).
const _side = 24.0;

/// Date discovery in the board's language: one featured idea, the ones you
/// kept, a "kısa ve keyifli" shelf and the whole catalogue as plates. Facet
/// chips narrow it; tapping an idea opens it on a paper sheet. Ideas are
/// activities, never venues.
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
    final at = context.at;
    final async = ref.watch(dateIdeasProvider);
    final locked = ref.watch(playCatalogProvider).value?.dateIdeasLocked ?? 0;
    final data = async.value;

    // Every state is explicit: a skeleton while loading, the error with a
    // way back, the catalogue, or an honest empty state. Never a blank page.
    final List<Widget> content;
    if (data == null) {
      content = [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(_side, 24, _side, 0),
            child: async.hasError && !async.isLoading
                ? ErrorState(
                    title: l10n.ideasLoadErrorTitle,
                    message: mapError(async.error!).message(l10n),
                    onRetry: () => ref.invalidate(dateIdeasProvider),
                  )
                : const _IdeasSkeleton(),
          ),
        ),
      ];
    } else if (data.ideas.isEmpty) {
      content = [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(_side, 24, _side, 0),
            child: DateEmptyNote(
              object: 'sunset',
              hue: AtHue.cini,
              title: l10n.ideasNoneTitle,
              message: l10n.ideasNoneMessage,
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
    return AtPage(
      notice: _notice,
      maxWidth: AtchaSpace.hub,
      // The shelves run to the edges of the screen: each block pads itself.
      padding: const EdgeInsets.only(bottom: 40),
      onRefresh: _refresh,
      slivers: [
        SliverList.list(
          children: [
            _pad(
              Semantics(
                header: true,
                child: Text(
                  l10n.ideasTitle,
                  style: AtType.h1.copyWith(
                    fontSize: 38,
                    height: 44 / 38,
                    color: at.ivory,
                  ),
                  textScaler: AtchaType.displayScaler(context),
                ),
              ),
            ),
            const SizedBox(height: 4),
            _pad(
              Text(
                l10n.ideasLead,
                style: AtType.small.copyWith(color: at.ivory2),
              ),
            ),
            // The chips are 48 pt to touch and 30 to see: the 9 pt of air
            // above and below each row stands for the board's gaps.
            const SizedBox(height: 9),
            _pad(
              Wrap(
                spacing: 8,
                children: [
                  AtChip(
                    l10n.ideasPlaceAll,
                    hue: AtHue.cini,
                    on: _view == _View.all,
                    onPressed: () => setState(() => _view = _View.all),
                  ),
                  AtChip(
                    l10n.ideasSavedFilter,
                    hue: AtHue.cini,
                    icon: savedCount > 0 ? AtIcons.bookmark : null,
                    on: _view == _View.saved,
                    onPressed: () => setState(() => _view = _View.saved),
                  ),
                ],
              ),
            ),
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

  /// The page's content column on the gutter.
  static Widget _pad(Widget child) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: _side),
    child: child,
  );

  /// The page below the filters, as slivers: the long catalogue is built
  /// row by row as it scrolls in.
  List<Widget> _content(BuildContext context, DateIdeasData raw, int locked) {
    final l10n = context.l10n;
    // In season first (GMT+3, Mediterranean); a long-distance couple sees
    // their "at the same time" ideas first. Stable: otherwise catalogue order.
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

    Widget mosaic(List<DateIdea> ideas, {int lockedAt = -1}) => _IdeaMosaic(
      ideas: ideas,
      saved: data.saved,
      onToggle: _toggle,
      onOpen: _open,
      locked: lockedAt >= 0 ? locked : 0,
      lockedAt: lockedAt,
    );

    if (_view == _View.saved && data.saved.isEmpty) {
      return [
        SliverList.list(
          children: [
            const SizedBox(height: 24),
            _pad(
              DateEmptyNote(
                object: 'star',
                hue: AtHue.saffron,
                title: l10n.ideasSavedEmptyTitle,
                message: l10n.ideasSavedEmptyMessage,
                actionLabel: l10n.ideasPlaceAll,
                onAction: () => setState(() => _view = _View.all),
              ),
            ),
          ],
        ),
      ];
    }

    if (filtering || _view == _View.saved) {
      return [
        SliverList.list(
          children: [
            const SizedBox(height: 6),
            _pad(
              _ResultLine(
                count: shown.length,
                onClear: filtering ? () => setState(_filters.clear) : null,
              ),
            ),
            const SizedBox(height: 14),
            if (shown.isEmpty)
              _pad(
                DateEmptyNote(
                  object: 'mug',
                  hue: AtHue.saffron,
                  title: l10n.ideasEmptyTitle,
                  message: l10n.ideasEmptyMessage,
                  actionLabel: l10n.ideasClearFilters,
                  onAction: _clear,
                ),
              ),
          ],
        ),
        if (shown.isNotEmpty) mosaic(shown),
      ];
    }

    // The browsing view: a featured idea, your plans, the ones you kept,
    // short ones, then everything.
    final featured = data.ideas.first;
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
    Widget shelf(List<DateIdea> ideas, {required bool allSaved}) => ShelfOrGrid(
      side: _side,
      itemWidth: 170,
      minTileWidth: 170,
      children: [
        for (final i in ideas.take(_shelfMax))
          IdeaTile(
            idea: i,
            saved: allSaved || data.saved.contains(i.id),
            onToggle: () => _toggle(i.id),
            onOpen: () => _open(i),
          ),
      ],
    );
    return [
      SliverList.list(
        children: [
          if (planned.isNotEmpty) ...[
            _pad(ExploreSectionHeader(l10n.planShelfTitle, top: 18)),
            // The stickers on the cards' corners reach above them.
            const SizedBox(height: 16),
            ShelfOrGrid(
              side: _side,
              itemWidth: 236,
              minTileWidth: 240,
              maxGridItems: 6,
              equalHeight: true,
              children: [
                for (final (idea, plan) in planned)
                  _PlanCard(
                    idea: idea,
                    plan: plan,
                    onPressed: () => context.push(Routes.plan(plan.planId)),
                  ),
              ],
            ),
            const SizedBox(height: 26),
          ] else
            const SizedBox(height: 14),
          _pad(
            IdeaFeatureCard(
              idea: featured,
              saved: data.saved.contains(featured.id),
              onToggle: () => _toggle(featured.id),
              onOpen: () => _open(featured),
            ),
          ),
          if (savedIdeas.isNotEmpty) ...[
            _pad(
              ExploreSectionHeader(
                l10n.ideasSavedShelf,
                meta: l10n.commonSeeAll,
                onMeta: () => setState(() => _view = _View.saved),
              ),
            ),
            shelf(savedIdeas, allSaved: true),
          ],
          if (short.length >= 3) ...[
            _pad(
              ExploreSectionHeader(
                l10n.ideasShortShelf,
                meta: l10n.ideasShortShelfSubtitle,
              ),
            ),
            shelf(short, allSaved: false),
          ],
          _pad(
            ExploreSectionHeader(
              l10n.ideasAllTitle,
              meta: l10n.ideasResultCount(data.ideas.length),
              bottom: 16,
            ),
          ),
        ],
      ),
      mosaic(rest, lockedAt: 4),
    ];
  }
}

/// A shelf shows at most this many plates; "Tümü" opens the rest.
const _shelfMax = 12;

/// One of your plans: a paper with the idea's object on its corner, when (or
/// "Planınız"), the idea and the place.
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
    final at = context.at;
    final title = localized(context, idea.title);
    final when = planWhenLine(context, plan);
    final (object, hue) = ideaLook(idea.id, idea.art);
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: [title, ?when, ?plan.venue].join(', '),
      excludeChildSemantics: true,
      borderRadius: BorderRadius.circular(22),
      pressScale: context.motion.pressScaleSubtle,
      builder: (context, state) => AtPaper(
        color: state.pressed ? at.paper2 : null,
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
        over: [
          Positioned(
            right: -6,
            top: -18,
            child: ExcludeSemantics(child: AtObject(object, hue, size: 54)),
          ),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(right: 44),
              child: Text(
                atEyebrow(when ?? context.l10n.planEyebrow),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AtType.eyebrow.copyWith(color: at.ink2),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AtType.lead.copyWith(
                fontSize: 21,
                height: 26 / 21,
                color: at.ink,
              ),
              textScaler: AtchaType.displayScaler(context),
            ),
            if (plan.venue != null) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  AtIcon(AtIcons.map, size: 16, color: at.ink2),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      plan.venue!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AtType.cap.copyWith(color: at.ink2),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The facet chips: a row you scroll sideways on a phone (the first chip
/// starts on the gutter and the last runs off the page), a wrap on wide
/// screens.
class _FacetBar extends StatelessWidget {
  const _FacetBar({required this.selected, required this.onToggle});

  final Set<IdeaTag> selected;
  final ValueChanged<IdeaTag> onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final chips = [
      for (final t in ideaFacets)
        AtChip(
          ideaTagLabel(l10n, t),
          hue: AtHue.cini,
          on: selected.contains(t),
          onPressed: () => onToggle(t),
        ),
    ];
    return Semantics(
      container: true,
      label: l10n.ideasFiltersLabel,
      child: context.breakpoint.isWide
          ? Padding(
              padding: const EdgeInsets.symmetric(horizontal: _side),
              child: Wrap(spacing: 8, children: chips),
            )
          : SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: _side),
              child: Row(
                children: [
                  for (final (i, c) in chips.indexed) ...[
                    if (i > 0) const SizedBox(width: 8),
                    c,
                  ],
                ],
              ),
            ),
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
    final at = context.at;
    return Row(
      children: [
        Expanded(
          child: Semantics(
            liveRegion: true,
            child: Text(
              l10n.ideasResultCount(count),
              style: AtType.lead.copyWith(color: at.ivory),
              textScaler: AtchaType.displayScaler(context),
            ),
          ),
        ),
        if (onClear != null) AtLink(l10n.ideasClearFilters, onPressed: onClear),
      ],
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

/// The catalogue as plates, built lazily row by row: on phones, two-up rows
/// broken every few rows by one wide plate; on wide screens a growing grid.
/// [locked] premium ideas appear once, as an invitation after [lockedAt]
/// plates.
class _IdeaMosaic extends StatelessWidget {
  const _IdeaMosaic({
    required this.ideas,
    required this.saved,
    required this.onToggle,
    required this.onOpen,
    this.locked = 0,
    this.lockedAt = -1,
  });

  final List<DateIdea> ideas;
  final Set<String> saved;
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
                constraints.crossAxisExtent - 2 * _side,
                minTileWidth: 200,
              )
            : 2;
        final rows = _plan<DateIdea>(
          ideas,
          columns: columns,
          phone: !wide,
          lockedAt: locked > 0 ? lockedAt : -1,
        );
        return SliverList.separated(
          itemCount: rows.length,
          separatorBuilder: (_, _) => const SizedBox(height: 24),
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
    // The invitation and its plates run to the edges like a shelf.
    _LockedRow() => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: _side),
          child: LockedIdeasCard(
            count: locked,
            onPressed: () => context.push(Routes.premium(source: 'ideas')),
          ),
        ),
        LockedIdeasShelf(
          onPressed: () => context.push(Routes.premium(source: 'ideas')),
        ),
      ],
    ),
    _WideRow(item: final idea, :final mirrored) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: _side),
      child: _WideIdea(
        idea: idea,
        mirrored: mirrored,
        saved: saved.contains(idea.id),
        onToggle: () => onToggle(idea.id),
        onOpen: () => onOpen(idea),
      ),
    ),
    _TilesRow(items: final ideas, :final columns) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: _side),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var c = 0; c < columns; c++) ...[
              if (c > 0) const SizedBox(width: 12),
              Expanded(
                child: c < ideas.length ? _tile(ideas[c]) : const SizedBox(),
              ),
            ],
          ],
        ),
      ),
    ),
  };
}

/// A wide idea for the phone mosaic: its plate on one side, the idea and its
/// first lines on the other.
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
    final at = context.at;
    final title = localized(context, idea.title);
    final meta = ideaMetaLine(context, idea, place: true);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        AtchaPressable(
          onPressed: onOpen,
          semanticLabel: [title, meta].join(', '),
          excludeChildSemantics: true,
          borderRadius: BorderRadius.circular(22),
          pressScale: context.motion.pressScaleSubtle,
          builder: (context, state) => Row(
            textDirection: mirrored
                ? (Directionality.of(context) == TextDirection.ltr
                      ? TextDirection.rtl
                      : TextDirection.ltr)
                : null,
            children: [
              SizedBox(
                width: 128,
                child: IdeaPlate(idea: idea, height: 128, objectSize: 80),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AtType.lead.copyWith(
                        fontSize: 19,
                        height: 24 / 19,
                        color: at.ivory,
                      ),
                      textScaler: AtchaType.displayScaler(context),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      localized(context, idea.body),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AtType.small.copyWith(color: at.ivory2),
                    ),
                    const SizedBox(height: 6),
                    Text(meta, style: AtType.cap.copyWith(color: at.ivory3)),
                  ],
                ),
              ),
            ],
          ),
        ),
        // On the plate's upper outer corner, whichever side the plate is on.
        if (mirrored)
          PositionedDirectional(
            end: 0,
            top: 0,
            child: IdeaSaveButton(
              saved: saved,
              title: title,
              onPressed: onToggle,
            ),
          )
        else
          PositionedDirectional(
            start: 128 - 48,
            top: 0,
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
    return Skeleton(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SkeletonBox(
            height: 176,
            radius: BorderRadius.all(Radius.circular(22)),
          ),
          const SizedBox(height: 24),
          for (var r = 0; r < 2; r++) ...[
            const Row(
              children: [
                Expanded(
                  child: SkeletonBox(
                    height: 130,
                    radius: BorderRadius.all(Radius.circular(22)),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: SkeletonBox(
                    height: 130,
                    radius: BorderRadius.all(Radius.circular(22)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
          ],
        ],
      ),
    );
  }
}
