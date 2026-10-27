import 'package:flutter/widgets.dart';

import '../tokens.dart';

/// Where the illustration of an [IllustratedPanel] sits.
enum PanelArtSide { start, end }

/// A card region where artwork and text share space without ever colliding.
///
/// Every illustrated card has three regions: the **art** region, the
/// **text-safe** region (what [child] draws in; art never enters it) and the
/// **CTA-safe** region (the bottom of the text column, full width of it, kept
/// clear of the art). Content readability beats character art: the layout is
/// disjoint by construction, so no title or button is ever drawn across a
/// face, and no scrim has to rescue it.
///
/// Wide enough: art and text sit side by side, the art taking at most
/// [artFraction] of the width but never leaving the text less than
/// [minTextWidth]. Too narrow (compact phones, large text): the art gives
/// way, first shrinking to [minArtWidth], then stacking above the text at
/// [compactArtHeight], and with [hideArtWhenCompact] disappearing.
class IllustratedPanel extends StatelessWidget {
  const IllustratedPanel({
    super.key,
    required this.art,
    required this.child,
    this.cta,
    this.artSide = PanelArtSide.end,
    this.artFraction = 0.36,
    this.minTextWidth = 190,
    this.minArtWidth = 72,
    this.compactArtHeight = 96,
    this.hideArtWhenCompact = false,
    this.artAlignment,
    this.padding = EdgeInsets.zero,
    this.gap = AtchaSpace.md,
  });

  /// The illustration. It is laid out in a box of the region's size and
  /// should scale itself (`BoxFit.contain`).
  final Widget art;

  /// The text-safe content (title, subtitle, metadata).
  final Widget child;

  /// The call to action, drawn under [child] in the text column.
  final Widget? cta;

  final PanelArtSide artSide;
  final double artFraction;
  final double minTextWidth;
  final double minArtWidth;
  final double compactArtHeight;
  final bool hideArtWhenCompact;
  final Alignment? artAlignment;
  final EdgeInsetsGeometry padding;
  final double gap;

  /// The width given to the art for a panel [width] wide, or 0 when the art
  /// stacks above the text. Pure, for tests and for layouts that need it.
  static double artWidthFor(
    double width, {
    double artFraction = 0.36,
    double minTextWidth = 190,
    double minArtWidth = 72,
    double gap = AtchaSpace.md,
  }) {
    final room = width - minTextWidth - gap;
    if (room < minArtWidth) return 0;
    final want = width * artFraction;
    return want > room ? room : want;
  }

  @override
  Widget build(BuildContext context) {
    final resolved = padding.resolve(Directionality.of(context));
    return LayoutBuilder(
      builder: (context, constraints) {
        final inner = constraints.maxWidth - resolved.horizontal;
        final artWidth = artWidthFor(
          inner,
          artFraction: artFraction,
          minTextWidth: minTextWidth,
          minArtWidth: minArtWidth,
          gap: gap,
        );
        final column = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            child,
            if (cta != null) ...[SizedBox(height: gap), cta!],
          ],
        );
        final align =
            artAlignment ??
            (artSide == PanelArtSide.end
                ? Alignment.bottomRight
                : Alignment.bottomLeft);
        if (artWidth == 0) {
          // Compact: the art yields. Above the text, small, or gone.
          return Padding(
            padding: padding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!hideArtWhenCompact) ...[
                  SizedBox(
                    height: compactArtHeight,
                    child: Align(child: art),
                  ),
                  SizedBox(height: gap),
                ],
                column,
              ],
            ),
          );
        }
        final artBox = SizedBox(
          width: artWidth,
          child: Align(alignment: align, child: art),
        );
        return Padding(
          padding: padding,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (artSide == PanelArtSide.start) ...[
                artBox,
                SizedBox(width: gap),
              ],
              Expanded(child: column),
              if (artSide == PanelArtSide.end) ...[
                SizedBox(width: gap),
                artBox,
              ],
            ],
          ),
        );
      },
    );
  }
}
