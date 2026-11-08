/// 3D objects (Microsoft Fluent Emoji, MIT) used as *objects*, not as
/// emoji-in-text: a coffee cup on a date idea, a flag on Red/Green, a cake
/// on a birthday. See `docs/assets.md` for every file's source.
library;

/// Every 3D object in `assets/art/objects/`.
///
/// Prefer the mapping helpers ([forArtKey], [forPack], [forGameType],
/// [forDateKind], [forGuideCategory], [forDailyKind], [forReaction]) over
/// picking a value by hand, so the same thing always gets the same object.
enum AtchaObject {
  // Date-idea art keys.
  hotBeverage('hot_beverage'),
  teacup('teacup'),
  croissant('croissant'),
  cooking('cooking'),
  pizza('pizza'),
  shortcake('shortcake'),
  wineGlass('wine_glass'),
  basket('basket'),
  sunrise('sunrise'),
  telescope('telescope'),
  crescentMoon('crescent_moon'),
  beachUmbrella('beach_umbrella'),
  mountain('mountain'),
  evergreenTree('evergreen_tree'),
  bicycle('bicycle'),
  hikingBoot('hiking_boot'),
  locomotive('locomotive'),
  automobile('automobile'),
  worldMap('world_map'),
  classicalBuilding('classical_building'),
  performingArts('performing_arts'),
  popcorn('popcorn'),
  headphone('headphone'),
  mirrorBall('mirror_ball'),
  openBook('open_book'),
  loveLetter('love_letter'),
  camera('camera'),
  pottedPlant('potted_plant'),
  candle('candle'),
  gameDie('game_die'),
  puzzlePiece('puzzle_piece'),
  tennis('tennis'),
  bathtub('bathtub'),
  laptop('laptop'),
  wrappedGift('wrapped_gift'),
  balloon('balloon'),
  sparkles('sparkles'),
  houseWithGarden('house_with_garden'),
  tent('tent'),
  tulip('tulip'),
  artistPalette('artist_palette'),
  shoppingBags('shopping_bags'),

  // Game families.
  crystalBall('crystal_ball'),
  peopleHugging('people_hugging'),
  balanceScale('balance_scale'),
  highVoltage('high_voltage'),
  compass('compass'),
  redFlag('red_flag'),

  /// Derived from Fluent's triangular flag (hue-shifted to green).
  greenFlag('green_flag'),
  magnifyingGlass('magnifying_glass'),

  // Content packs.
  sun('sun'),
  partyPopper('party_popper'),
  rose('rose'),
  framedPicture('framed_picture'),
  waterWave('water_wave'),
  speechBalloon('speech_balloon'),
  oldKey('old_key'),
  clinkingGlasses('clinking_glasses'),
  airplane('airplane'),
  seedling('seedling'),
  coin('coin'),
  teapot('teapot'),
  briefcase('briefcase'),
  ring('ring'),
  eyes('eyes'),
  kissMark('kiss_mark'),

  // Guide categories.
  couchAndLamp('couch_and_lamp'),
  bouquet('bouquet'),
  anchor('anchor'),
  sewingNeedle('sewing_needle'),

  // Important dates.
  birthdayCake('birthday_cake'),
  heartWithRibbon('heart_with_ribbon'),
  heartWithArrow('heart_with_arrow'),
  package('package'),
  spiralCalendar('spiral_calendar'),

  // Reactions.
  redHeart('red_heart'),
  raisingHands('raising_hands'),
  faceWithOpenMouth('face_with_open_mouth'),

  // Daily formats.
  thoughtBalloon('thought_balloon'),
  sunBehindCloud('sun_behind_cloud'),
  bullseye('bullseye'),

  // Premium, states and moments.
  crown('crown'),
  gemStone('gem_stone'),
  envelope('envelope'),
  bookmark('bookmark'),
  glowingStar('glowing_star'),
  hourglass('hourglass'),
  locked('locked'),
  lockedWithKey('locked_with_key'),
  link('link'),
  bottleWithPoppingCork('bottle_with_popping_cork'),
  lightBulb('light_bulb'),
  satelliteAntenna('satellite_antenna'),

  /// Derived from Fluent's check mark (hue-shifted to sage).
  checkMark('check_mark'),

  // Static stand-ins for the animated emoji (see AtchaAnimation.fallback).
  smilingFaceWithHearts('smiling_face_with_hearts'),
  thinkingFace('thinking_face'),
  huggingFace('hugging_face'),
  clappingHands('clapping_hands'),
  fire('fire');

  const AtchaObject(this.file);

  /// File stem in `assets/art/objects/`.
  final String file;

  String get assetPath => 'assets/art/objects/$file.png';

  /// Source pixel size of every object PNG.
  static const double sourceSize = 256;

  // ── semantic mappings ────────────────────────────────────────────────────

  /// Object for a date idea's `art` key (the shared art-key vocabulary).
  /// Unknown or missing keys fall back to [sparkles].
  static AtchaObject forArtKey(String? key) =>
      _index(_artKeys)[_norm(key)] ?? sparkles;

  /// Object for a content pack id (`gunluk`, `romantik`, …). Falls back to
  /// [thoughtBalloon].
  static AtchaObject forPack(String? packId) =>
      _index(_packs)[_norm(packId)] ?? thoughtBalloon;

  /// Object for a game family id (`predict`, `who_more`, …). Falls back to
  /// [gameDie].
  static AtchaObject forGameType(String? id) =>
      _index(_games)[_norm(id)] ?? gameDie;

  /// Object for an important date kind. Accepts the Dart enum (its `name`)
  /// or the SQL value: `birthday`, `anniversary`, `first_date`, `moving`,
  /// `custom`. Falls back to [spiralCalendar].
  static AtchaObject forDateKind(Object? kind) =>
      _index(_dateKinds)[_norm(kind is Enum ? kind.name : kind?.toString())] ??
      spiralCalendar;

  /// Object for a guide category (`conversation`, `appreciation`,
  /// `communication`, `trust`, `repair`, `ritual`). Falls back to
  /// [speechBalloon].
  static AtchaObject forGuideCategory(String? category) =>
      _index(_guides)[_norm(category)] ?? speechBalloon;

  /// Object for a daily format (`question`, `prediction`,
  /// `would_you_rather`, `check_in`, `memory_prompt`, `tiny_challenge`,
  /// `conversation_prompt`). Falls back to [thoughtBalloon].
  static AtchaObject forDailyKind(String? kind) =>
      _index(_daily)[_norm(kind)] ?? thoughtBalloon;

  /// Object for a reaction kind (`heart`, `me_too`, `didnt_know`,
  /// `lets_talk`). Falls back to [redHeart].
  static AtchaObject forReaction(String? kind) =>
      _index(_reactions)[_norm(kind)] ?? redHeart;
}

/// Lower-case, without `_`, `-` or spaces, so `first_date`, `firstDate` and
/// `first-date` all match.
String _norm(String? s) =>
    (s ?? '').toLowerCase().replaceAll(RegExp(r'[\s_\-]'), '');

final _indexes = Expando<Map<String, AtchaObject>>();

/// The table keyed by normalized ids, built once per table.
Map<String, AtchaObject> _index(Map<String, AtchaObject> table) =>
    _indexes[table] ??= {for (final e in table.entries) _norm(e.key): e.value};

const _artKeys = <String, AtchaObject>{
  'coffee': AtchaObject.hotBeverage,
  'tea': AtchaObject.teacup,
  'breakfast': AtchaObject.croissant,
  'cooking': AtchaObject.cooking,
  'pizza': AtchaObject.pizza,
  'dessert': AtchaObject.shortcake,
  'wine': AtchaObject.wineGlass,
  'picnic': AtchaObject.basket,
  'sunset': AtchaObject.sunrise,
  'stars': AtchaObject.telescope,
  'moon': AtchaObject.crescentMoon,
  'beach': AtchaObject.beachUmbrella,
  'mountain': AtchaObject.mountain,
  'forest': AtchaObject.evergreenTree,
  'bike': AtchaObject.bicycle,
  'walk': AtchaObject.hikingBoot,
  'train': AtchaObject.locomotive,
  'car': AtchaObject.automobile,
  'map': AtchaObject.worldMap,
  'museum': AtchaObject.classicalBuilding,
  'theatre': AtchaObject.performingArts,
  'theater': AtchaObject.performingArts,
  'film': AtchaObject.popcorn,
  'music': AtchaObject.headphone,
  'dance': AtchaObject.mirrorBall,
  'book': AtchaObject.openBook,
  'letter': AtchaObject.loveLetter,
  'camera': AtchaObject.camera,
  'plant': AtchaObject.pottedPlant,
  'candle': AtchaObject.candle,
  'boardgame': AtchaObject.gameDie,
  'puzzle': AtchaObject.puzzlePiece,
  'sport': AtchaObject.tennis,
  'bath': AtchaObject.bathtub,
  'videocall': AtchaObject.laptop,
  'gift': AtchaObject.wrappedGift,
  'balloon': AtchaObject.balloon,
  'sparkles': AtchaObject.sparkles,
  'home': AtchaObject.houseWithGarden,
  'tent': AtchaObject.tent,
  'flower': AtchaObject.tulip,
  'palette': AtchaObject.artistPalette,
  'market': AtchaObject.shoppingBags,
};

const _packs = <String, AtchaObject>{
  'gunluk': AtchaObject.sun,
  'eglenceli': AtchaObject.partyPopper,
  'romantik': AtchaObject.rose,
  'anilar': AtchaObject.framedPicture,
  'derin': AtchaObject.waterWave,
  'iletisim': AtchaObject.speechBalloon,
  'birlikte_yasam': AtchaObject.oldKey,
  'sosyal_hayat': AtchaObject.clinkingGlasses,
  'uzak_mesafe': AtchaObject.airplane,
  'gelecek': AtchaObject.seedling,
  'para': AtchaObject.coin,
  'aile': AtchaObject.teapot,
  'kariyer': AtchaObject.briefcase,
  'evlilik': AtchaObject.ring,
  'kiskanclik': AtchaObject.eyes,
  'flortoz': AtchaObject.kissMark,
  // Türk kültürü paketi (20261009000400_kultur_paketi.sql).
  'kayin_aile': AtchaObject.houseWithGarden,
  'sinirlar': AtchaObject.lockedWithKey,
  'bizim_evde': AtchaObject.couchAndLamp,
  'dugun_nisan': AtchaObject.bouquet,
  'gelenek_degerler': AtchaObject.candle,
  'para_hayat': AtchaObject.shoppingBags,
};

const _games = <String, AtchaObject>{
  'predict': AtchaObject.crystalBall,
  'who_more': AtchaObject.peopleHugging,
  'would_you_rather': AtchaObject.balanceScale,
  'this_or_that': AtchaObject.highVoltage,
  'what_would_you_do': AtchaObject.compass,
  'red_green': AtchaObject.redFlag,
  'guess': AtchaObject.magnifyingGlass,
  'kac_kalp': AtchaObject.heartWithRibbon,
  'hizli_tur': AtchaObject.highVoltage,
  'sirala': AtchaObject.compass,
  'bizim_quiz': AtchaObject.magnifyingGlass,
  'bize_gore': AtchaObject.balanceScale,
  'fark_ettim': AtchaObject.bouquet,
  'merdiven': AtchaObject.compass,
};

const _dateKinds = <String, AtchaObject>{
  'birthday': AtchaObject.birthdayCake,
  'anniversary': AtchaObject.heartWithRibbon,
  'first_date': AtchaObject.heartWithArrow,
  'moving': AtchaObject.package,
  'move': AtchaObject.package,
  'moving_day': AtchaObject.package,
  'custom': AtchaObject.spiralCalendar,
};

const _guides = <String, AtchaObject>{
  'conversation': AtchaObject.couchAndLamp,
  'appreciation': AtchaObject.bouquet,
  'communication': AtchaObject.speechBalloon,
  'trust': AtchaObject.anchor,
  'repair': AtchaObject.sewingNeedle,
  'ritual': AtchaObject.candle,
};

const _daily = <String, AtchaObject>{
  'question': AtchaObject.thoughtBalloon,
  'prediction': AtchaObject.crystalBall,
  'predict': AtchaObject.crystalBall,
  'would_you_rather': AtchaObject.balanceScale,
  'wyr': AtchaObject.balanceScale,
  'check_in': AtchaObject.sunBehindCloud,
  'memory': AtchaObject.framedPicture,
  'memory_prompt': AtchaObject.framedPicture,
  'challenge': AtchaObject.bullseye,
  'tiny_challenge': AtchaObject.bullseye,
  'conversation': AtchaObject.couchAndLamp,
  'conversation_prompt': AtchaObject.couchAndLamp,
};

const _reactions = <String, AtchaObject>{
  'heart': AtchaObject.redHeart,
  'me_too': AtchaObject.raisingHands,
  'didnt_know': AtchaObject.faceWithOpenMouth,
  'lets_talk': AtchaObject.speechBalloon,
};
