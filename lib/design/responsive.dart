import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'tokens.dart';

/// Width classes. Phones first (360–430); tablets and the web grow columns
/// and center content, never stretch it.
enum AtchaBreakpoint {
  /// < 600: phones.
  compact,

  /// 600–1023: large phones in landscape, small tablets.
  medium,

  /// ≥ 1024: tablets, desktop web.
  expanded;

  static const double mediumFrom = 600;
  static const double expandedFrom = 1024;

  static AtchaBreakpoint forWidth(double width) => width >= expandedFrom
      ? expanded
      : width >= mediumFrom
      ? medium
      : compact;

  static AtchaBreakpoint of(BuildContext context) =>
      forWidth(MediaQuery.sizeOf(context).width);

  bool get isCompact => this == compact;
  bool get isWide => this != compact;
}

/// Layout helpers shared by pages and shelves.
abstract final class AtchaLayout {
  /// Horizontal inset that keeps a column of [maxWidth] centred: the gutter
  /// on phones, more on wide screens.
  static double sideInset(
    BuildContext context, {
    double maxWidth = AtchaSpace.readable,
  }) => math.max(
    AtchaSpace.gutter,
    (MediaQuery.sizeOf(context).width - maxWidth) / 2,
  );

  /// Columns for a responsive grid of tiles at least [minTileWidth] wide.
  static int columnsFor(
    double width, {
    double minTileWidth = 160,
    double spacing = AtchaSpace.md,
    int maxColumns = 6,
  }) => ((width + spacing) / (minTileWidth + spacing)).floor().clamp(
    1,
    maxColumns,
  );
}

/// Centres [child] in a column no wider than [maxWidth] (a reading column
/// by default; [AtchaSpace.hub] for galleries and shelves), with the screen
/// gutter on either side.
class AtchaCenteredColumn extends StatelessWidget {
  const AtchaCenteredColumn({
    super.key,
    required this.child,
    this.maxWidth = AtchaSpace.readable,
    this.padding = const EdgeInsets.symmetric(horizontal: AtchaSpace.gutter),
  });

  /// A hub-width column (galleries, shelves, grids).
  const AtchaCenteredColumn.hub({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: AtchaSpace.gutter),
  }) : maxWidth = AtchaSpace.hub;

  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Padding(
    padding: padding,
    child: Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        // Fill the column (up to maxWidth) instead of shrink-wrapping.
        child: SizedBox(width: double.infinity, child: child),
      ),
    ),
  );
}
