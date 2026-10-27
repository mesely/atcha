import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../art/art_tone.dart';
import '../icons.dart';
import '../responsive.dart';
import '../theme.dart';
import '../tokens.dart';
import '../typography.dart';
import 'feedback.dart';
import 'pressable.dart';
import 'surfaces.dart';

/// A typographic section header: a title (with an optional glyph and a
/// quiet subtitle) and an optional "Tümü" action at the trailing edge.
/// Sections are a header plus a shelf or a grid, never a stack of boxes.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
    this.icon,
    this.subtitle,
    this.hue,
  });

  final String title;

  /// A tab-root section: the title is set in the serif and a short rule in
  /// [hue] stands above it (the section's colour, never the only cue).
  final AtchaHue? hue;

  /// Usually `context.l10n.commonSeeAll` ("Tümü").
  final String? actionLabel;
  final VoidCallback? onAction;

  /// A glyph before the title (regular; rarely needed).
  final IconData? icon;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final action = actionLabel != null && onAction != null
        ? AtchaPressable(
            onPressed: onAction,
            semanticLabel: actionLabel,
            excludeChildSemantics: true,
            borderRadius: AtchaRadius.pillAll,
            builder: (context, state) {
              final fg = state.highlighted ? context.ink : context.inkSecondary;
              return Padding(
                padding: const EdgeInsetsDirectional.only(start: AtchaSpace.sm),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      actionLabel!,
                      style: type.subhead.copyWith(
                        color: fg,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: AtchaSpace.xxs),
                    Icon(
                      AtchaIcons.chevron,
                      size: AtchaIcons.scaled(context, 14),
                      color: fg,
                    ),
                  ],
                ),
              );
            },
          )
        : null;
    final stackAction =
        action != null && MediaQuery.textScalerOf(context).scale(1) >= 1.5;
    final titleRow = Row(
      children: [
        if (icon != null) ...[
          Icon(
            icon,
            size: AtchaIcons.scaled(context, 20),
            color: context.inkSecondary,
          ),
          const SizedBox(width: AtchaSpace.sm),
        ],
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: (hue == null ? type.title3 : type.sectionTitle).copyWith(
                color: context.ink,
              ),
              textScaler: hue == null ? null : AtchaType.displayScaler(context),
            ),
          ),
        ),
        if (!stackAction) ?action,
      ],
    );
    final tone = hue == null ? null : context.colors.hue(hue!);
    final heading = stackAction
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              titleRow,
              Align(alignment: AlignmentDirectional.centerEnd, child: action),
            ],
          )
        : titleRow;
    final rule = tone == null
        ? null
        : Padding(
            padding: const EdgeInsets.only(bottom: AtchaSpace.sm),
            child: ExcludeSemantics(
              child: Container(
                width: 28,
                height: 3,
                decoration: BoxDecoration(
                  color: tone.ink,
                  borderRadius: AtchaRadius.pillAll,
                ),
              ),
            ),
          );
    if (subtitle == null && rule == null) return heading;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        ?rule,
        heading,
        if (subtitle != null) ...[
          // The 48 dp action target already adds air under the title.
          SizedBox(height: action == null ? AtchaSpace.xxs : 0),
          Text(
            subtitle!,
            style: type.subhead.copyWith(color: context.inkTertiary),
          ),
        ],
      ],
    );
  }
}

/// A horizontal shelf of cards that snaps item by item, bleeding to the
/// screen edges with the gutter as its inset. On wide screens it shows
/// more items, never wider ones.
class AtchaShelf extends StatelessWidget {
  const AtchaShelf({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.itemWidth = 260,
    this.height = 200,
    this.spacing = AtchaSpace.md,
    this.padding = const EdgeInsets.symmetric(horizontal: AtchaSpace.gutter),
    this.snap = true,
    this.semanticLabel,
  });

  /// A shelf of ready widgets.
  AtchaShelf.children({
    super.key,
    required List<Widget> children,
    this.itemWidth = 260,
    this.height = 200,
    this.spacing = AtchaSpace.md,
    this.padding = const EdgeInsets.symmetric(horizontal: AtchaSpace.gutter),
    this.snap = true,
    this.semanticLabel,
  }) : itemCount = children.length,
       itemBuilder = ((context, i) => children[i]);

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;

  /// Width of each item.
  final double itemWidth;

  /// The shelf's height; null sizes it to its tallest item (for cards
  /// whose words decide their height, e.g. at large text).
  final double? height;
  final double spacing;
  final EdgeInsets padding;

  /// Snap to item starts after a fling.
  final bool snap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      container: semanticLabel != null,
      child: height == null
          ? _intrinsic()
          : SizedBox(
              height: height,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                padding: padding,
                physics: snap
                    ? AtchaSnapPhysics(extent: itemWidth + spacing)
                    : const BouncingScrollPhysics(),
                itemCount: itemCount,
                separatorBuilder: (_, _) => SizedBox(width: spacing),
                itemBuilder: (context, i) =>
                    SizedBox(width: itemWidth, child: itemBuilder(context, i)),
              ),
            ),
    );
  }

  /// Every item laid out once and stretched to the tallest, so a card's
  /// height follows its words. Shelves are short (a handful of items).
  Widget _intrinsic() => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    clipBehavior: Clip.none,
    padding: padding,
    physics: snap
        ? AtchaSnapPhysics(extent: itemWidth + spacing)
        : const BouncingScrollPhysics(),
    child: IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < itemCount; i++) ...[
            if (i > 0) SizedBox(width: spacing),
            SizedBox(
              width: itemWidth,
              child: Builder(builder: (context) => itemBuilder(context, i)),
            ),
          ],
        ],
      ),
    ),
  );
}

/// Scroll physics that settle on multiples of [extent] (one shelf item),
/// with iOS-like bounce at the ends.
class AtchaSnapPhysics extends ScrollPhysics {
  const AtchaSnapPhysics({required this.extent, super.parent});

  final double extent;

  @override
  AtchaSnapPhysics applyTo(ScrollPhysics? ancestor) => AtchaSnapPhysics(
    extent: extent,
    parent: buildParent(const BouncingScrollPhysics().applyTo(ancestor)),
  );

  double _target(ScrollMetrics position, double velocity) {
    final t = toleranceFor(position);
    var page = position.pixels / extent;
    if (velocity < -t.velocity) {
      page -= 0.5;
    } else if (velocity > t.velocity) {
      page += 0.5;
    }
    return (page.roundToDouble() * extent).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
  }

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    if ((velocity <= 0 && position.pixels <= position.minScrollExtent) ||
        (velocity >= 0 && position.pixels >= position.maxScrollExtent)) {
      return super.createBallisticSimulation(position, velocity);
    }
    final target = _target(position, velocity);
    if ((target - position.pixels).abs() < toleranceFor(position).distance) {
      return null;
    }
    return ScrollSpringSimulation(
      SpringDescription.withDampingRatio(mass: 1, stiffness: 220),
      position.pixels,
      target,
      velocity,
      tolerance: toleranceFor(position),
    );
  }

  @override
  bool get allowImplicitScrolling => false;
}

/// A responsive grid that grows columns with the width (each tile at least
/// [minTileWidth]) instead of stretching tiles. Not scrollable itself: put
/// it in a page's scroll view. For options and categories that must not end
/// on a half-empty row, use [BalancedGrid] instead.
class AtchaGrid extends StatelessWidget {
  const AtchaGrid({
    super.key,
    required this.children,
    this.minTileWidth = 160,
    this.spacing = AtchaSpace.md,
    this.runSpacing,
    this.maxColumns = 6,
    this.aspectRatio,
    this.fillLastRow = false,
    this.tones,
    this.swaps = const [],
  }) : assert(tones == null || tones.length == children.length);

  final List<Widget> children;
  final double minTileWidth;

  /// Each child's artwork weight (0 light, 1 dark). When given, the tiles
  /// are arranged so dark and light art alternate and the columns balance.
  final List<double>? tones;

  /// Pairs of child keys to exchange after balancing (a hand-set
  /// arrangement on top of the automatic one).
  final List<(Key, Key)> swaps;

  final double spacing;
  final double? runSpacing;
  final int maxColumns;

  /// Width / height of each tile; null lets tiles size their own height
  /// (rows align to the tallest tile).
  final double? aspectRatio;

  /// An incomplete last row shares the full width between its tiles (an odd
  /// third family spans both columns, see [AtchaGridSpan]) instead of
  /// leaving a hole. Off by default so a grid of equal tiles keeps one tile
  /// width; a grid that must never end on a half-empty row uses
  /// [BalancedGrid], which does this (and evens the rows) by itself.
  final bool fillLastRow;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = AtchaLayout.columnsFor(
          constraints.maxWidth,
          minTileWidth: minTileWidth,
          spacing: spacing,
          maxColumns: maxColumns,
        );
        final tones = this.tones;
        var children = tones == null
            ? this.children
            : [
                for (final i in balancedOrder(
                  List<int>.generate(this.children.length, (i) => i),
                  (i) => tones[i],
                  columns: columns,
                ))
                  this.children[i],
              ];
        final arranged = [...children];
        for (final (a, b) in swaps) {
          final i = arranged.indexWhere((w) => w.key == a);
          final j = arranged.indexWhere((w) => w.key == b);
          if (i < 0 || j < 0) continue;
          final t = arranged[i];
          arranged[i] = arranged[j];
          arranged[j] = t;
        }
        children = arranged;
        final rows = (children.length / columns).ceil();
        final lastCount = children.length - (rows - 1) * columns;
        Widget tile(int r, int i) {
          final child = children[i];
          final spans = fillLastRow && r == rows - 1 && lastCount < columns;
          return spans ? AtchaGridSpan(child: child) : child;
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var r = 0; r < rows; r++) ...[
              if (r > 0) SizedBox(height: runSpacing ?? spacing),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (
                      var c = 0;
                      c <
                          (fillLastRow && r == rows - 1
                              ? children.length - r * columns
                              : columns);
                      c++
                    ) ...[
                      if (c > 0) SizedBox(width: spacing),
                      Expanded(
                        child: r * columns + c < children.length
                            ? (aspectRatio == null
                                  ? tile(r, r * columns + c)
                                  : AspectRatio(
                                      aspectRatio: aspectRatio!,
                                      child: tile(r, r * columns + c),
                                    ))
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

/// A feature tile for hubs and grids (a game, a theme, a guide): a family
/// world's tinted surface, a duotone glyph or an art slot, a title and one
/// line of meta. [locked] adds a quiet lock (premium), never a blocker.
class FeatureTile extends StatelessWidget {
  const FeatureTile({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.art,
    this.world,
    this.onPressed,
    this.locked = false,
    this.badge,
    this.height = 168,
  });

  final String title;
  final String? subtitle;

  /// Drawn duotone in the world's ink when there is no [art].
  final IconData? icon;

  /// An illustration slot (top-right, may bleed off the edge).
  final Widget? art;

  /// The family world (tint and ink); null: a quiet wine tile.
  final AtchaFamilyWorld? world;
  final VoidCallback? onPressed;
  final bool locked;

  /// A small label in the top-left (e.g. "Yeni").
  final String? badge;
  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final ink = world?.ink ?? colors.rose;

    Widget tile(bool highlighted) => AnimatedContainer(
      duration: context.motion.fast,
      height: height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: AtchaRadius.lgAll,
        gradient:
            world?.tileGradient ??
            LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: colors.raisedGradient.colors,
            ),
        border: Border.all(
          color: highlighted
              ? ink.withValues(alpha: 0.4)
              : ink.withValues(alpha: 0.16),
        ),
      ),
      child: Stack(
        children: [
          // A soft glow of the world's ink in the corner the art lives in.
          Positioned(
            right: -height * 0.35,
            top: -height * 0.35,
            child: Container(
              width: height,
              height: height,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    ink.withValues(alpha: 0.22),
                    ink.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          if (art != null)
            Positioned(right: -8, top: -4, child: ExcludeSemantics(child: art!))
          else if (icon != null)
            Positioned(
              right: AtchaSpace.lg,
              top: AtchaSpace.lg,
              child: AtchaIcon(
                icon!,
                variant: AtchaIconVariant.duotone,
                color: ink,
                size: 34,
              ),
            ),
          Positioned(
            left: AtchaSpace.lg,
            right: AtchaSpace.lg,
            bottom: AtchaSpace.lg,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: type.headline.copyWith(color: colors.textPrimary),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: AtchaSpace.xxs),
                  Row(
                    children: [
                      if (locked) ...[
                        Icon(
                          AtchaIcons.lock,
                          size: 13,
                          color: colors.champagne,
                        ),
                        const SizedBox(width: AtchaSpace.xs),
                      ],
                      Flexible(
                        child: Text(
                          subtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: type.footnote.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (badge != null)
            Positioned(
              left: AtchaSpace.md,
              top: AtchaSpace.md,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AtchaSpace.sm,
                  vertical: AtchaSpace.xxs,
                ),
                decoration: BoxDecoration(
                  color: colors.selectedFill,
                  borderRadius: AtchaRadius.pillAll,
                ),
                child: Text(
                  badge!,
                  style: type.caption.copyWith(
                    color: colors.onSelected,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      ),
    );

    if (onPressed == null) return MergeSemantics(child: tile(false));
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: [title, ?subtitle].join(', '),
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.lgAll,
      pressScale: context.motion.pressScaleSubtle,
      builder: (context, state) => tile(state.highlighted),
    );
  }
}

/// Space between page sections (a header + its shelf, the next header).
const double atchaSectionGap = AtchaSpace.x2l + AtchaSpace.sm;

/// Clamped item width for shelves: a fraction of the screen on phones,
/// fixed on wide screens so more items show instead of wider ones.
double atchaShelfItemWidth(
  BuildContext context, {
  double fraction = 0.72,
  double max = 300,
}) => math.min(max, MediaQuery.sizeOf(context).width * fraction);

/// Marks a tile that [AtchaGrid] stretched over more than one column, so it
/// can lay itself out wide (text beside its art) instead of tall.
class AtchaGridSpan extends InheritedWidget {
  const AtchaGridSpan({super.key, required super.child});

  /// Whether the tile at [context] spans more than one column.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AtchaGridSpan>() != null;

  @override
  bool updateShouldNotify(AtchaGridSpan oldWidget) => false;
}
