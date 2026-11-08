import 'package:flutter/widgets.dart';

import '../../../../design/art/art.dart';
import '../../../../design/design.dart';
import '../../../guides/domain/guide.dart';

/// How a topic is cut out of paper on Keşfet: the shapes of the board's
/// topic tiles (`_topic_tile`), which only the corners tell apart.
enum TopicShape {
  arch,
  rounded,
  tab,
  pill;

  /// The tile's corners (the board's `rr`, `arch`, `tab` and `pill`).
  BorderRadius get radius => switch (this) {
    TopicShape.rounded => BorderRadius.circular(22),
    TopicShape.arch => const BorderRadius.only(
      topLeft: Radius.circular(999),
      topRight: Radius.circular(999),
      bottomLeft: Radius.circular(22),
      bottomRight: Radius.circular(22),
    ),
    TopicShape.tab => const BorderRadius.only(
      topLeft: Radius.circular(22),
      topRight: Radius.circular(22),
      bottomRight: Radius.circular(22),
      bottomLeft: Radius.circular(8),
    ),
    // An oval: the corners are as round as the tile allows.
    TopicShape.pill => BorderRadius.circular(999),
  };
}

/// A topic's look: its hue, its tile's shape and the scene of the pair that
/// stands in its place on the topic page and the "Sıradaki adım" card.
@immutable
class TopicLook {
  const TopicLook(this.hue, this.shape, this.scene);

  final AtHue hue;
  final TopicShape shape;
  final AtchaLove scene;
}

const _arch = TopicShape.arch;
const _round = TopicShape.rounded;
const _tab = TopicShape.tab;
const _pill = TopicShape.pill;

/// The standing scenes (the pair on its feet) a topic's stage can hold.
const _topicLooks = <String, TopicLook>{
  'gunluk': TopicLook(AtHue.saffron, _arch, AtchaLove.pinky),
  'anilar': TopicLook(AtHue.kraft, _round, AtchaLove.gaze),
  'takdir_minnet': TopicLook(AtHue.rose, _tab, AtchaLove.hairstroke),
  'para': TopicLook(AtHue.sage, _pill, AtchaLove.think),
  'aile': TopicLook(AtHue.cini, _round, AtchaLove.piggy),
  'onarim_baglanma': TopicLook(AtHue.nar, _pill, AtchaLove.forehead),
  'gelecek': TopicLook(AtHue.lav, _arch, AtchaLove.point),
  'derin': TopicLook(AtHue.lav, _tab, AtchaLove.think),
  'eglenceli': TopicLook(AtHue.coral, _pill, AtchaLove.chase),
  'flortoz': TopicLook(AtHue.nar, _arch, AtchaLove.whisper),
  'romantik': TopicLook(AtHue.rose, _round, AtchaLove.lipkiss),
  'iletisim': TopicLook(AtHue.cini, _tab, AtchaLove.earwhisper),
  'birlikte_yasam': TopicLook(AtHue.saffron, _pill, AtchaLove.dance),
  'sosyal_hayat': TopicLook(AtHue.coral, _arch, AtchaLove.cheers),
  'uzak_mesafe': TopicLook(AtHue.lav, _round, AtchaLove.earbuds),
  'kariyer': TopicLook(AtHue.kraft, _tab, AtchaLove.lift),
  'evlilik': TopicLook(AtHue.rose, _arch, AtchaLove.embrace),
  'kiskanclik': TopicLook(AtHue.nar, _round, AtchaLove.hairtug),
  'kayin_aile': TopicLook(AtHue.cini, _arch, AtchaLove.kitchen),
  'sinirlar': TopicLook(AtHue.lav, _pill, AtchaLove.forehead),
  'bizim_evde': TopicLook(AtHue.saffron, _round, AtchaLove.dance),
  'dugun_nisan': TopicLook(AtHue.rose, _pill, AtchaLove.kiss),
  'gelenek_degerler': TopicLook(AtHue.kraft, _arch, AtchaLove.walk),
  'para_hayat': TopicLook(AtHue.sage, _tab, AtchaLove.think),
  'iyi_haber': TopicLook(AtHue.coral, _round, AtchaLove.cheers),
  'yanimda': TopicLook(AtHue.sage, _round, AtchaLove.hugtight),
  'yakinlik': TopicLook(AtHue.nar, _tab, AtchaLove.backhug),
  'arzu': TopicLook(AtHue.nar, _arch, AtchaLove.earwhisper),
  'cesur_gece': TopicLook(AtHue.lav, _round, AtchaLove.kiss),
  'dokunus': TopicLook(AtHue.rose, _pill, AtchaLove.hairstroke),
  'huzur': TopicLook(AtHue.sage, _arch, AtchaLove.umbrella),
  'ilk_ev': TopicLook(AtHue.saffron, _tab, AtchaLove.dance),
  'hafta_sonu': TopicLook(AtHue.coral, _arch, AtchaLove.walk),
  'evde_yemek': TopicLook(AtHue.saffron, _round, AtchaLove.kitchen),
  'oyun': TopicLook(AtHue.coral, _tab, AtchaLove.chase),
  'tatil': TopicLook(AtHue.cini, _pill, AtchaLove.umbrella),
  'yemek': TopicLook(AtHue.saffron, _pill, AtchaLove.kitchen),
};

const _standing = [
  AtchaLove.pinky,
  AtchaLove.embrace,
  AtchaLove.forehead,
  AtchaLove.kiss,
  AtchaLove.dance,
  AtchaLove.cheers,
  AtchaLove.heart,
  AtchaLove.walk,
  AtchaLove.gaze,
  AtchaLove.hairstroke,
];

const _hues = AtHue.values;
const _shapes = TopicShape.values;

/// The look of the topic [packId]. A topic the server adds later gets one
/// from its id, the same one every time.
TopicLook topicLook(String packId) {
  final known = _topicLooks[packId];
  if (known != null) return known;
  final h = packId.codeUnits.fold<int>(7, (a, b) => (a * 31 + b) & 0x7fffffff);
  return TopicLook(
    _hues[h % _hues.length],
    _shapes[(h ~/ 7) % _shapes.length],
    _standing[(h ~/ 13) % _standing.length],
  );
}

/// What stands on the left of a row of a game family: a paper-cut object or a
/// thread-line icon, on the family's hue (the board's `row()` tiles).
@immutable
class TileLook {
  const TileLook(this.hue, {this.object, this.icon})
    : assert(object != null || icon != null);

  final AtHue hue;
  final String? object;
  final String? icon;
}

/// The tile of a game family by its catalogue id.
TileLook gameLook(String gameId) => switch (gameId) {
  'predict' => const TileLook(AtHue.coral, object: 'cards'),
  'who_more' => const TileLook(AtHue.lav, icon: AtIcons.puzzle),
  'this_or_that' => const TileLook(AtHue.sage, object: 'flags'),
  'would_you_rather' => const TileLook(AtHue.cini, icon: AtIcons.shuffle),
  'hizli_tur' => const TileLook(AtHue.saffron, icon: AtIcons.hourglass),
  'kac_kalp' => const TileLook(AtHue.nar, icon: AtIcons.heart),
  'what_would_you_do' => const TileLook(AtHue.rose, icon: AtIcons.talk),
  'red_green' => const TileLook(AtHue.nar, object: 'flags'),
  'sirala' => const TileLook(AtHue.kraft, icon: AtIcons.ribbon),
  'bize_gore' => const TileLook(AtHue.cini, icon: AtIcons.talk),
  'fark_ettim' => const TileLook(AtHue.rose, icon: AtIcons.heart),
  'merdiven' => const TileLook(AtHue.lav, icon: AtIcons.ribbon),
  'bizim_quiz' => const TileLook(AtHue.kraft, icon: AtIcons.book),
  'duel' => const TileLook(AtHue.coral, icon: AtIcons.flag),
  'auction' => const TileLook(AtHue.saffron, object: 'piggy'),
  _ => const TileLook(AtHue.saffron, object: 'star'),
};

/// A journey's corner sticker and hue by what it is about.
(String, AtHue) journeyLook(GuideCategory c) => switch (c) {
  GuideCategory.appreciation => ('sprout', AtHue.sage),
  GuideCategory.ritual => ('moon', AtHue.lav),
  GuideCategory.conversation => ('mug', AtHue.saffron),
  GuideCategory.communication => ('letter', AtHue.rose),
  GuideCategory.trust => ('key', AtHue.cini),
  GuideCategory.repair => ('mend', AtHue.nar),
};

const _ideaObjects = <String, (String, AtHue)>{
  'breakfast': ('mug', AtHue.saffron),
  'coffee': ('mug', AtHue.saffron),
  'sunset': ('sunset', AtHue.cini),
  'film': ('clapper', AtHue.nar),
  'cooking': ('cake', AtHue.coral),
  'camera': ('camera', AtHue.kraft),
  'letter': ('letter', AtHue.rose),
  'walk': ('tree', AtHue.sage),
  'picnic': ('balloons', AtHue.coral),
  'stars': ('moon', AtHue.lav),
  'museum': ('key', AtHue.kraft),
  'music': ('headphones', AtHue.lav),
  'dance': ('balloons', AtHue.rose),
  'boardgame': ('cards', AtHue.coral),
  'bike': ('flags', AtHue.sage),
  'market': ('piggy', AtHue.saffron),
  'videocall': ('camera', AtHue.cini),
  'palette': ('balloons', AtHue.nar),
  'map': ('flags', AtHue.cini),
  'book': ('letter', AtHue.kraft),
  'tent': ('moon', AtHue.saffron),
  'wine': ('ring', AtHue.nar),
};

const _ideaFallback = [
  'mug',
  'camera',
  'sunset',
  'clapper',
  'balloons',
  'tree',
  'star',
  'cake',
];

/// A date idea's plate: a paper-cut object and its hue, from the idea's art
/// key (or, when the key is new, from its id).
(String, AtHue) ideaLook(String id, String? art) {
  final known = art == null ? null : _ideaObjects[art];
  if (known != null) return known;
  final h = id.codeUnits.fold<int>(7, (a, b) => (a * 31 + b) & 0x7fffffff);
  return (
    _ideaFallback[h % _ideaFallback.length],
    _hues[(h ~/ 7) % _hues.length],
  );
}
