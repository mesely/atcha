import 'package:flutter/material.dart';

import 'at_tokens.dart';

/// One of the two of you as a round photo (the board's `.av`): the profile
/// photo when there is one, else the cast's own avatar (Hilo for you, Selo for
/// your partner). It wears a ring in the colour of what it sits on, so it
/// reads on the canvas and on paper alike.
///
/// Faces are decoration next to a name; they carry no semantics unless
/// [semanticLabel] is given.
class AtFace extends StatelessWidget {
  const AtFace({
    super.key,
    this.image,
    this.partner = false,
    this.size = 28,
    this.onPaper = false,
    this.dim = false,
    this.semanticLabel,
  });

  /// The profile photo; null shows the cast avatar of [partner].
  final ImageProvider? image;

  /// Whose face the fallback shows: yours (Hilo) or your partner's (Selo).
  final bool partner;
  final double size;

  /// The ring is the paper's colour (on a card) or the canvas's.
  final bool onPaper;

  /// Not here yet: the face is faint.
  final bool dim;
  final String? semanticLabel;

  static ImageProvider fallback({required bool partner}) => AssetImage(
    partner
        ? 'assets/atcha/cast/avatar_selo.webp'
        : 'assets/atcha/cast/avatar_hilo.webp',
  );

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    Widget face = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: at.felt,
        border: Border.all(
          color: onPaper ? at.paper : at.wine1,
          width: size >= 60 ? 3 : 2,
        ),
        image: DecorationImage(
          image: image ?? fallback(partner: partner),
          fit: BoxFit.cover,
        ),
      ),
    );
    if (dim) face = Opacity(opacity: .35, child: face);
    return Semantics(
      label: semanticLabel,
      image: semanticLabel != null,
      excludeSemantics: true,
      child: face,
    );
  }
}
