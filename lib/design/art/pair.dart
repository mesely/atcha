import 'package:flutter/material.dart';

import '../theme.dart';
import '../tokens.dart';
import 'love.dart';

// Hilo and Selo: the one pair that is Atcha's face everywhere (see
// docs/design/ATCHA_ART_BIBLE.md). Handcrafted stop-motion puppets, shot in
// one small studio; never a different character, never a stock person.
// Their cut-out scenes live in love.dart; here are the medallions and the
// two profile portraits.

/// The two characters as profile pictures: a head-and-shoulders portrait of
/// each, ready to be uploaded as someone's avatar (Ayarlar > Profil).
enum AtchaCharacter {
  hilo('Hilo'),
  selo('Selo');

  const AtchaCharacter(this.displayName);

  final String displayName;

  String get asset => 'assets/atcha/avatars/$name.jpg';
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
  'yanimda': AtchaHue.journey,
  'yakinlik': AtchaHue.talk,
  'arzu': AtchaHue.talk,
  'cesur_gece': AtchaHue.deep,
  // 1.1 extras.
  'dokunus': AtchaHue.talk,
  'huzur': AtchaHue.journey,
  'ilk_ev': AtchaHue.daily,
  'hafta_sonu': AtchaHue.play,
  'evde_yemek': AtchaHue.daily,
  'oyun': AtchaHue.play,
  'tatil': AtchaHue.journey,
  'yemek': AtchaHue.daily,
};

/// Topics that share another topic's medallion until they get their own
/// ("Dokunuş" wears the hands-in-a-heart of "Yakınlık").
const _medalAlias = <String, String>{
  'dokunus': 'yakinlik',
  'yanimda': 'yemek',
};

/// The medallion asset and hue for the topic [id]. A topic without its own
/// takes one of the six, the same one every time.
(String, AtchaHue) topicMedal(String id) {
  final hue = _topicMedals[id];
  if (hue != null) {
    return ('assets/atcha/cast/medal_${_medalAlias[id] ?? id}.webp', hue);
  }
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
    // The 1.1 medallions carry their own cream rim and pastel ground (a
    // transparent circle), so the widget only adds a ring when selected.
    return ExcludeSemantics(
      child: SizedBox(
        width: size,
        height: size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: selected ? Border.all(color: tone.ink, width: 3) : null,
          ),
          child: Padding(
            padding: EdgeInsets.all(selected ? 2.5 : 0),
            child: Image.asset(asset, fit: BoxFit.cover, gaplessPlayback: true),
          ),
        ),
      ),
    );
  }
}

/// The six faces Hilo and Selo make (1.1): reactions, small states, a smile in
/// the corner of a row. Head-and-shoulders cut-outs, transparent.
enum PairMood { laugh, surprise, wink, love, sleepy, think }

/// One face of the pair: [PairFace] draws it at [height] (the width follows).
class PairFace extends StatelessWidget {
  const PairFace(this.who, this.mood, {super.key, this.height = 64});

  final AtchaCharacter who;
  final PairMood mood;
  final double height;

  String get asset => 'assets/atcha/cast/face_${who.name}_${mood.name}.webp';

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Image.asset(
      asset,
      height: height,
      fit: BoxFit.contain,
      gaplessPlayback: true,
    ),
  );
}

/// A bust of Hilo or Selo, to peek over the edge of a card. [alt] is the
/// second outfit (so repeated placements do not wear the same clothes).
class PairBust extends StatelessWidget {
  const PairBust(this.who, {super.key, this.height = 120, this.alt = false});

  final AtchaCharacter who;
  final double height;
  final bool alt;

  String get asset =>
      'assets/atcha/cast/bust_${who.name}${alt ? '_b' : ''}.webp';

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Image.asset(
      asset,
      height: height,
      fit: BoxFit.contain,
      gaplessPlayback: true,
    ),
  );
}

/// The round chip of a character: a small face for a row or a message
/// (a transparent circle with its own pastel ground).
class PairChip extends StatelessWidget {
  const PairChip(this.who, {super.key, this.size = 36});

  final AtchaCharacter who;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Image.asset(
      'assets/atcha/cast/avatar_${who.name}.webp',
      width: size,
      height: size,
      fit: BoxFit.cover,
      gaplessPlayback: true,
    ),
  );
}

/// Decodes the pair's art ahead of the first screen that shows it, so the
/// first opening of Keşfet or Konuş does not stall on image decoding. (The
/// files are small and shown unresized, so what is decoded here is exactly
/// what the widgets draw.)
Future<void> precachePairArt(BuildContext context) async {
  final now = loveClock();
  final assets = [
    // The scenes above the fold of Keşfet, Bugün and Biz.
    pickLove(LoveSpot.explore, now).asset,
    pickLove(LoveSpot.today, now).asset,
    pickLove(LoveSpot.us, now).asset,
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
