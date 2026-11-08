import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../design/art/love.dart';
import '../../../../design/design.dart';

/// The two of you looking over the top edge of the day's card, as one of the
/// scenes of the decorations' dice: a standing couple shows from the waist up,
/// a couple on a sofa or a rug sits on the edge. Which scene changes every
/// time you come back to Bugün (see [pickLove], [loveReroll]).
///
/// Put it in [AtPaper.under]; it positions itself over the whole card, to the
/// right of the tape and clear of the sticker on the corner.
class TodayPeek extends StatelessWidget {
  const TodayPeek({
    super.key,
    required this.love,
    this.stickerOnCorner = false,
  });

  final AtchaLove love;

  /// A sticker stands on the card's top right corner (the invitation): the
  /// scene keeps to its left.
  final bool stickerOnCorner;

  /// Height of a standing scene (half of it shows above the card) and of a
  /// resting one (it shows whole, on the edge).
  static const _standing = 176.0;
  static const _resting = 104.0;

  /// How far a resting scene sinks into the card, so it sits on its edge.
  static const _sink = 6.0;

  static double _height(AtchaLove love) => love.rests ? _resting : _standing;

  /// How much of the scene shows above the card.
  static double above(AtchaLove love) =>
      love.rests ? _resting - _sink : _standing * 0.5;

  /// How much room the card needs above it for [love]: what shows, and air
  /// between the words above and the heads.
  static double reserve(AtchaLove love) => above(love) + 18;

  @override
  Widget build(BuildContext context) {
    final height = _height(love);
    final width = height * love.aspect;
    final inset = stickerOnCorner ? 76.0 : 16.0;
    return Positioned.fill(
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: LayoutBuilder(
            builder: (context, box) {
              final left = math.max(
                // (the tape, which leans out of the top left corner)
                96.0,
                box.maxWidth - inset - width,
              );
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: math.min(left, math.max(0, box.maxWidth - width)),
                    top: love.rests ? -(height - _sink) : -above(love),
                    child: LoveFigure(
                      love,
                      height: height,
                      settle: false,
                      alignment: love.rests
                          ? Alignment.bottomCenter
                          : Alignment.topCenter,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
