import 'package:flutter/material.dart';

import '../theme.dart';
import '../tokens.dart';

/// Hilo and Selo: the one pair that is Atcha's face everywhere (see
/// docs/design/ATCHA_ART_BIBLE.md). Handcrafted stop-motion puppets, shot in
/// one small studio; never a different character, never a stock person.
enum AtchaPairArt {
  /// Standing close, his arm round her: the welcome, the hero.
  stand,

  /// On one blanket, laughing at a phone: conversation.
  share,

  /// Holding an empty frame: memories.
  frame,

  /// Kneeling over a game, she triumphant, he in mock shock: play.
  play;

  String get asset => 'assets/atcha/cast/pair_$name.webp';

  /// Pixel size of the shipped cut-out (width, height).
  (int, int) get size => switch (this) {
    stand => (462, 640),
    share => (528, 560),
    frame => (452, 600),
    play => (462, 520),
  };
}

/// A cut-out of the pair, sized by height.
class PairArt extends StatelessWidget {
  const PairArt(
    this.art, {
    super.key,
    required this.height,
    this.alignment = Alignment.bottomCenter,
  });

  final AtchaPairArt art;
  final double height;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final (w, h) = art.size;
    return ExcludeSemantics(
      child: SizedBox(
        height: height,
        width: height * w / h,
        child: Image.asset(
          art.asset,
          fit: BoxFit.contain,
          alignment: alignment,
          gaplessPlayback: true,
        ),
      ),
    );
  }
}

/// The six topics, as the pair does them: a morning coffee, a candle, a die,
/// a rose, a heart, two speech bubbles.
enum AtchaCategoryArt {
  gunluk,
  derin,
  eglenceli,
  flortoz,
  romantik,
  iletisim;

  String get asset => 'assets/atcha/cast/medal_$name.webp';

  /// The topic a pack id stands for; the rest cycle through the six.
  static AtchaCategoryArt forPack(String id, int index) =>
      values.where((c) => c.name == id).firstOrNull ??
      values[index % values.length];

  /// The semantic hue of the category.
  AtchaHue get hue => switch (this) {
    gunluk => AtchaHue.daily,
    derin => AtchaHue.deep,
    eglenceli => AtchaHue.play,
    flortoz => AtchaHue.talk,
    romantik => AtchaHue.shared,
    iletisim => AtchaHue.journey,
  };
}

/// A round medallion of the pair for a topic, with a thin ring in its hue.
class CategoryMedal extends StatelessWidget {
  const CategoryMedal(this.category, {super.key, this.size = 76});

  final AtchaCategoryArt category;
  final double size;

  @override
  Widget build(BuildContext context) {
    final tone = context.colors.hue(category.hue);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: tone.ink.withValues(alpha: 0.6),
            width: 1.5,
          ),
        ),
        padding: const EdgeInsets.all(2.5),
        child: ClipOval(
          child: Image.asset(
            category.asset,
            fit: BoxFit.cover,
            gaplessPlayback: true,
          ),
        ),
      ),
    );
  }
}

/// Decodes the pair's art ahead of the first screen that shows it, so the
/// first opening of Keşfet or Konuş does not stall on image decoding. (The
/// files are small and shown unresized, so what is decoded here is exactly
/// what the widgets draw.)
Future<void> precachePairArt(BuildContext context) async {
  final assets = [
    AtchaPairArt.stand.asset,
    AtchaPairArt.share.asset,
    AtchaPairArt.frame.asset,
    for (final c in AtchaCategoryArt.values) c.asset,
  ];
  for (final a in assets) {
    if (!context.mounted) return;
    try {
      await precacheImage(AssetImage(a), context);
    } on Object {
      // A missing image only shows later; never a failure.
    }
  }
}
