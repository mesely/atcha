import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme.dart';
import 'atcha_artwork.dart';

/// One flag from the Red/Green family artwork of the current theme (the
/// muted glass pair: red or honey on the left, sage on the right). The round
/// picks with it and the results show the pick as it, instead of the words
/// "Kırmızı bayrak" / "Yeşil bayrak".
class FlagArt extends StatelessWidget {
  const FlagArt({
    super.key,
    required this.green,
    required this.height,
    this.tilt = 0,
  });

  final bool green;
  final double height;
  final double tilt;

  @override
  Widget build(BuildContext context) {
    const artwork = AtchaArtwork.gameRedGreen;
    final variant = context.colors.variant;
    final fullWidth = height * artwork.aspectFor(variant);
    final image = Image(
      image: atchaArtworkImage(
        artwork,
        variant,
        physicalWidth: fullWidth * MediaQuery.devicePixelRatioOf(context),
      ),
      width: fullWidth,
      height: height,
      fit: BoxFit.contain,
      excludeFromSemantics: true,
      gaplessPlayback: true,
    );
    return ExcludeSemantics(
      child: Transform.rotate(
        angle: tilt * math.pi / 180,
        child: SizedBox(
          width: fullWidth / 2,
          height: height,
          child: ClipRect(
            child: OverflowBox(
              minWidth: fullWidth,
              maxWidth: fullWidth,
              alignment: green ? Alignment.centerRight : Alignment.centerLeft,
              child: image,
            ),
          ),
        ),
      ),
    );
  }
}
