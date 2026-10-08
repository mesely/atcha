import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/supabase/failure.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../play/presentation/hub/play_visuals.dart';
import '../../play/presentation/play_format.dart';
import '../../play/presentation/play_providers.dart';
import '../domain/date_idea.dart';
import 'ideas/date_ideas_controller.dart';
import 'ideas/idea_cards.dart';
import 'ideas/idea_sheet.dart';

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

  void _open(DateIdea idea) =>
      showIdeaSheet(context, idea: idea, onToggle: () => _toggle(idea.id));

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

    final List<Widget> content;
    if (data == null) {
      content = [
        if (async.hasError && !async.isLoading)
          ErrorState(
            title: l10n.ideasLoadErrorTitle,
            message: mapError(async.error!).message(l10n),
            onRetry: () => ref.invalidate(dateIdeasProvider),
          )
        else
          const _IdeasSkeleton(),
      ];
    } else {
      content = _content(context, data, locked);
    }

    final savedCount = data?.saved.length ?? 0;
    return AtchaPage(
      notice: _notice,
      maxWidth: AtchaSpace.hub,
      onRefresh: _refresh,
      children: [
        const AtchaHeroArt(
          AtchaArtwork.ideasHero,
          heightFraction: 0.2,
          maxHeight: 160,
        ),
        AtchaPageTitle(title: l10n.ideasTitle, lead: l10n.ideasLead),
        const SizedBox(height: AtchaSpace.xl),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AtchaSpace.readable),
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
            if (!_filters.remove(t)) _filters.add(t);
          }),
        ),
        ...content,
      ],
    );
  }

  List<Widget> _content(BuildContext context, DateIdeasData data, int locked) {
    final l10n = context.l10n;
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
      ];
    }

    if (filtering || _view == _View.saved) {
      return [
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
          )
        else
          mosaic(shown),
      ];
    }

    // The browsing view: a featured idea, your saved shelf, short ones,
    // then everything.
    final featured = data.ideas.isEmpty ? null : data.ideas.first;
    final rest = [
      for (final i in data.ideas)
        if (i.id != featured?.id) i,
    ];
    final savedIdeas = [
      for (final i in data.ideas)
        if (data.saved.contains(i.id)) i,
    ];
    final short = [
      for (final i in rest)
        if (ideaIsShort(i)) i,
    ];
    final growth = textGrowth(context);
    return [
      if (featured != null) ...[
        const SizedBox(height: AtchaSpace.xl),
        IdeaFeatureCard(
          idea: featured,
          saved: data.saved.contains(featured.id),
          onToggle: () => _toggle(featured.id),
          onOpen: () => _open(featured),
        ),
      ],
      if (savedIdeas.isNotEmpty) ...[
        const SizedBox(height: atchaSectionGap),
        SectionHeader(
          title: l10n.ideasSavedShelf,
          actionLabel: l10n.commonSeeAll,
          onAction: () => setState(() => _view = _View.saved),
        ),
        const SizedBox(height: AtchaSpace.md),
        _BleedShelf(
          height: 140 + 84 * growth,
          itemWidth: 168,
          children: [
            for (final i in savedIdeas)
              IdeaTile(
                idea: i,
                saved: true,
                panelHeight: 120,
                onToggle: () => _toggle(i.id),
                onOpen: () => _open(i),
              ),
          ],
        ),
      ],
      if (short.length >= 3) ...[
        const SizedBox(height: atchaSectionGap),
        SectionHeader(
          title: l10n.ideasShortShelf,
          subtitle: l10n.ideasShortShelfSubtitle,
        ),
        const SizedBox(height: AtchaSpace.md),
        _BleedShelf(
          height: 140 + 84 * growth,
          itemWidth: 168,
          children: [
            for (final i in short)
              IdeaTile(
                idea: i,
                saved: data.saved.contains(i.id),
                panelHeight: 120,
                onToggle: () => _toggle(i.id),
                onOpen: () => _open(i),
              ),
          ],
        ),
      ],
      const SizedBox(height: atchaSectionGap),
      SectionHeader(
        title: l10n.ideasAllTitle,
        subtitle: l10n.ideasResultCount(data.ideas.length),
      ),
      const SizedBox(height: AtchaSpace.lg),
      mosaic(rest, lockedAt: 4),
    ];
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
/// screen edges.
class _BleedShelf extends StatelessWidget {
  const _BleedShelf({
    required this.children,
    required this.height,
    required this.itemWidth,
  }) : row = false;

  const _BleedShelf.wrapRow({required this.children})
    : height = 0,
      itemWidth = 0,
      row = true;

  final List<Widget> children;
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
        : AtchaShelf.children(
            itemWidth: itemWidth,
            height: height,
            children: children,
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

/// The catalog as a mosaic: on phones, two-up rows broken every few rows
/// by one wide card; on wide screens a growing grid. [locked] premium
/// ideas appear once, as an invitation after [lockedAt] tiles.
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
    Widget tile(DateIdea i) => IdeaTile(
      idea: i,
      saved: saved.contains(i.id),
      onToggle: () => onToggle(i.id),
      onOpen: () => onOpen(i),
    );
    final lockedCard = locked > 0
        ? LockedIdeasCard(
            count: locked,
            onPressed: () => context.push(Routes.premium(source: 'ideas')),
          )
        : null;

    if (context.breakpoint.isWide) {
      final before = lockedAt < 0 ? ideas : ideas.take(lockedAt).toList();
      final after = lockedAt < 0 ? <DateIdea>[] : ideas.skip(lockedAt).toList();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AtchaGrid(
            minTileWidth: 200,
            runSpacing: AtchaSpace.xl,
            children: [for (final i in before) tile(i)],
          ),
          if (lockedCard != null) ...[
            const SizedBox(height: AtchaSpace.xl),
            lockedCard,
          ],
          if (after.isNotEmpty) ...[
            const SizedBox(height: AtchaSpace.xl),
            AtchaGrid(
              minTileWidth: 200,
              runSpacing: AtchaSpace.xl,
              children: [for (final i in after) tile(i)],
            ),
          ],
        ],
      );
    }

    // Phones: pair, pair, wide, repeat.
    final rows = <Widget>[];
    var i = 0;
    var pattern = 0;
    var placedLocked = lockedCard == null;
    while (i < ideas.length) {
      if (!placedLocked && i >= lockedAt) {
        rows.add(lockedCard!);
        placedLocked = true;
        continue;
      }
      if (pattern == 2) {
        rows.add(
          _WideIdea(
            idea: ideas[i],
            saved: saved.contains(ideas[i].id),
            onToggle: () => onToggle(ideas[i].id),
            onOpen: () => onOpen(ideas[i]),
          ),
        );
        i += 1;
      } else {
        final a = ideas[i];
        final b = i + 1 < ideas.length ? ideas[i + 1] : null;
        rows.add(
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: tile(a)),
                const SizedBox(width: AtchaSpace.md),
                Expanded(child: b == null ? const SizedBox() : tile(b)),
              ],
            ),
          ),
        );
        i += b == null ? 1 : 2;
      }
      pattern = (pattern + 1) % 3;
    }
    if (!placedLocked) rows.add(lockedCard!);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (n, r) in rows.indexed) ...[
          if (n > 0) const SizedBox(height: AtchaSpace.xl),
          r,
        ],
      ],
    );
  }
}

/// A wide idea for the phone mosaic: the panel on the left, the idea and
/// its first lines on the right.
class _WideIdea extends StatelessWidget {
  const _WideIdea({
    required this.idea,
    required this.saved,
    required this.onToggle,
    required this.onOpen,
  });

  final DateIdea idea;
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
              children: [
                SizedBox(
                  width: 128,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 128),
                    child: ArtPanel(
                      object: AtchaObject.forArtKey(idea.art),
                      glyph: true,
                      world: panelWorld(context, idea.art ?? idea.id),
                      objectSize: 120,
                    ),
                  ),
                ),
                const SizedBox(width: AtchaSpace.lg),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(
                      top: AtchaSpace.xs,
                      right: AtchaSpace.x2l,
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
