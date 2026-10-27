import 'package:flutter/material.dart';

import '../../../../design/art/art.dart';
import '../../../../design/design.dart';
import '../../../dates/domain/date_idea.dart';
import '../../../premium/presentation/widgets/atcha_plus_pill.dart';
import '../play_format.dart';

/// A small image-led idea for the Play tab's teaser shelf.
class IdeaTeaserCard extends StatelessWidget {
  const IdeaTeaserCard({
    super.key,
    required this.idea,
    required this.onPressed,
    this.panelHeight = 116,
    this.locked = false,
  });

  final DateIdea idea;
  final VoidCallback onPressed;
  final double panelHeight;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final title = localized(context, idea.title);
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: locked
          ? '$title, ${context.l10n.playLockedPremium}'
          : title,
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.lgAll,
      pressScale: context.motion.pressScaleSubtle,
      builder: (context, state) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: panelHeight,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ClipRRect(
                  borderRadius: AtchaRadius.lgAll,
                  child: DateIdeaArt(idea, maxHeight: panelHeight),
                ),
                if (locked)
                  const Positioned(
                    top: AtchaSpace.sm,
                    right: AtchaSpace.sm,
                    child: AtchaPlusPill(dense: true, onPaper: true),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AtchaSpace.sm),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: context.type.subhead.copyWith(
              color: context.colors.textPrimary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

/// The last tile of the ideas teaser: how many more wait.
class MoreIdeasCard extends StatelessWidget {
  const MoreIdeasCard({
    super.key,
    required this.label,
    required this.onPressed,
    this.panelHeight = 116,
  });

  final String label;
  final VoidCallback onPressed;
  final double panelHeight;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: label,
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.lgAll,
      builder: (context, state) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: panelHeight,
            decoration: BoxDecoration(
              borderRadius: AtchaRadius.lgAll,
              border: Border.all(color: colors.borderSubtle),
              color: state.highlighted ? colors.pressOverlay : null,
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    AtchaIcons.forward,
                    color: colors.textSecondary,
                    size: AtchaIcons.sizeLarge,
                  ),
                  const SizedBox(height: AtchaSpace.sm),
                  Text(
                    label,
                    style: context.type.subhead.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A shelf on phones, a grid on wide screens (at most [maxGridItems]).
class ShelfOrGrid extends StatelessWidget {
  const ShelfOrGrid({
    super.key,
    required this.children,
    required this.itemWidth,
    this.height,
    required this.side,
    this.minTileWidth,
    this.maxGridItems = 12,
    this.spacing = AtchaSpace.md,
    this.runSpacing = AtchaSpace.xl,
  });

  final List<Widget> children;
  final double itemWidth;

  /// Shelf height on phones; null sizes the shelf to its tallest card.
  final double? height;
  final double side;
  final double? minTileWidth;
  final int maxGridItems;
  final double spacing;
  final double runSpacing;

  @override
  Widget build(BuildContext context) {
    if (context.breakpoint.isWide) {
      // Balanced: six journeys on a wide window are 3 + 3, not 4 + 2.
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: side),
        child: BalancedGrid(
          columns: 6,
          minTileWidth: minTileWidth ?? itemWidth,
          spacing: spacing,
          runSpacing: runSpacing,
          evenRows: true,
          children: children.take(maxGridItems).toList(),
        ),
      );
    }
    return AtchaShelf.children(
      itemWidth: itemWidth,
      height: height,
      spacing: spacing,
      padding: EdgeInsets.symmetric(horizontal: side),
      children: children,
    );
  }
}
