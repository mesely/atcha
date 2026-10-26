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
    stand => (556, 640),
    share => (681, 560),
    frame => (699, 640),
    play => (622, 520),
  };
}

/// The two characters as profile pictures: a head-and-shoulders portrait of
/// each, ready to be uploaded as someone's avatar (Ayarlar > Profil).
enum AtchaCharacter {
  hilo('Hilo'),
  selo('Selo');

  const AtchaCharacter(this.displayName);

  final String displayName;

  String get asset => 'assets/atcha/avatars/$name.jpg';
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

/// The topics that have a medallion of their own
/// (`assets/atcha/cast/medal_<id>.webp`), each in the hue of what it is
/// about. A topic the server adds later takes one of the six by position.
const _topicMedals = <String, AtchaHue>{
  'gunluk': AtchaHue.daily,
  'derin': AtchaHue.deep,
  'eglenceli': AtchaHue.play,
  'flortoz': AtchaHue.talk,
  'romantik': AtchaHue.shared,
  'iletisim': AtchaHue.journey,
  'anilar': AtchaHue.memories,
  'birlikte_yasam': AtchaHue.daily,
  'sosyal_hayat': AtchaHue.play,
  'uzak_mesafe': AtchaHue.talk,
  'gelecek': AtchaHue.journey,
  'para': AtchaHue.deep,
  'aile': AtchaHue.shared,
  'kariyer': AtchaHue.journey,
  'evlilik': AtchaHue.shared,
  'kiskanclik': AtchaHue.deep,
  'kayin_aile': AtchaHue.daily,
  'sinirlar': AtchaHue.deep,
  'bizim_evde': AtchaHue.daily,
  'dugun_nisan': AtchaHue.shared,
  'gelenek_degerler': AtchaHue.memories,
  'para_hayat': AtchaHue.deep,
  'onarim_baglanma': AtchaHue.journey,
  'takdir_minnet': AtchaHue.shared,
  'iyi_haber': AtchaHue.play,
  'yakinlik': AtchaHue.talk,
};

/// The medallion asset and hue for the topic [id]. A topic without its own
/// takes one of the six, the same one every time.
(String, AtchaHue) topicMedal(String id) {
  final hue = _topicMedals[id];
  if (hue != null) return ('assets/atcha/cast/medal_$id.webp', hue);
  final c = AtchaCategoryArt.forPack(id, id.codeUnits.fold(0, (a, b) => a + b));
  return (c.asset, c.hue);
}

/// A round medallion of the pair for a topic, with a thin ring in its hue.
/// [selected] thickens the ring and fills it solid.
class TopicMedal extends StatelessWidget {
  const TopicMedal(
    this.packId, {
    super.key,
    this.size = 76,
    this.selected = false,
  });

  final String packId;
  final double size;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final (asset, hue) = topicMedal(packId);
    return _Medal(asset: asset, hue: hue, size: size, selected: selected);
  }
}

/// The pair beside a link row or a heading: the time capsule, the calendar,
/// Atcha+, the notifications.
enum AtchaLinkMedal {
  kapsul(AtchaHue.memories),
  takvim(AtchaHue.shared),
  plus(AtchaHue.shared),
  bildirim(AtchaHue.talk);

  const AtchaLinkMedal(this.hue);

  final AtchaHue hue;

  String get asset => 'assets/atcha/cast/medal_$name.webp';
}

/// A round medallion of the pair for a link row, in its own hue.
class LinkMedal extends StatelessWidget {
  const LinkMedal(this.medal, {super.key, this.size = 56});

  final AtchaLinkMedal medal;
  final double size;

  @override
  Widget build(BuildContext context) =>
      _Medal(asset: medal.asset, hue: medal.hue, size: size);
}

/// A round medallion of the pair for one of the six topics.
class CategoryMedal extends StatelessWidget {
  const CategoryMedal(this.category, {super.key, this.size = 76});

  final AtchaCategoryArt category;
  final double size;

  @override
  Widget build(BuildContext context) =>
      _Medal(asset: category.asset, hue: category.hue, size: size);
}

class _Medal extends StatelessWidget {
  const _Medal({
    required this.asset,
    required this.hue,
    required this.size,
    this.selected = false,
  });

  final String asset;
  final AtchaHue hue;
  final double size;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final tone = context.colors.hue(hue);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? tone.ink : tone.ink.withValues(alpha: 0.6),
            width: selected ? 3 : 1.5,
          ),
        ),
        padding: const EdgeInsets.all(2.5),
        child: ClipOval(
          child: Image.asset(asset, fit: BoxFit.cover, gaplessPlayback: true),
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
    for (final id in _topicMedals.keys.take(6))
      'assets/atcha/cast/medal_$id.webp',
    for (final m in AtchaLinkMedal.values) m.asset,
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
