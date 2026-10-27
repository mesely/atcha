import 'package:flutter/material.dart';

import '../theme.dart';
import '../tokens.dart';

/// The shape rule of the app, in one place.
///
/// * A **primary category** (a topic) is a round medallion (`TopicMedal`).
/// * A **content collection** (a game, a journey, an idea, a link to a
///   feature) is a rounded editorial rectangle: [EditorialTile].
/// * A **deep experience** (the next step, the featured journey, the week's
///   game) is a larger scene card on paper (`PaperCard`).
///
/// So a round thing is always "a place to go" and a rectangle is "a thing to
/// do", and a screen reads as one deliberate grid even when its pictures
/// differ. Tiles in one run share one size, and a picture that is small by
/// nature (a strip of hearts) sits in the same frame as a big one, so the
/// weight on the left of a row stays even.
enum AtchaShape {
  /// A round medallion.
  medallion,

  /// A rounded rectangle.
  tile,

  /// A paper scene card.
  scene,
}

/// A rounded editorial rectangle that frames the picture of a content row: a
/// quiet ground in the section's hue, the picture centred and contained.
///
/// Decorative by default (the row carries the words); never draws text.
class EditorialTile extends StatelessWidget {
  const EditorialTile({
    super.key,
    required this.child,
    this.hue = AtchaHue.play,
    this.width = 80,
    this.height = 60,
    this.padding = const EdgeInsets.all(AtchaSpace.sm - 2),
    this.paper = false,
  });

  /// The one tile size of a row of links or games.
  static const Size rowSize = Size(80, 60);

  /// The picture, laid out in the tile minus [padding].
  final Widget child;

  /// The section hue the ground is taken from.
  final AtchaHue hue;
  final double width;
  final double height;
  final EdgeInsetsGeometry padding;

  /// The pale editorial ground of the hue instead of its quiet canvas tint
  /// (for pictures drawn on light, such as an icon).
  final bool paper;

  /// The corner radius every row tile wears.
  static const BorderRadius radius = AtchaRadius.mdAll;

  @override
  Widget build(BuildContext context) {
    final tone = context.colors.hue(hue);
    return ExcludeSemantics(
      child: SizedBox(
        width: width,
        height: height,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            color: paper ? tone.paper : tone.tint,
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: Padding(
              padding: padding,
              child: Center(child: child),
            ),
          ),
        ),
      ),
    );
  }
}
