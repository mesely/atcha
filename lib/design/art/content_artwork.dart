import '../../features/dates/domain/date_idea.dart';
import '../../features/guides/domain/guide.dart';
import 'atcha_artwork.dart';

/// The canonical date facets and catalog art keys, never translated titles.
AtchaArtwork dateIdeaArtwork(DateIdea idea) {
  final tags = idea.tags;
  if (const {'tennis', 'sport', 'bicycle'}.contains(idea.art)) {
    return tags.contains(IdeaTag.evde)
        ? AtchaArtwork.dateEvde
        : AtchaArtwork.dateDisarida;
  }
  if (const {'dice', 'puzzle', 'game', 'cards'}.contains(idea.art)) {
    return AtchaArtwork.dateOyun;
  }
  if (const {'music', 'headphones', 'headphone', 'dance'}.contains(idea.art)) {
    return AtchaArtwork.dateMuzik;
  }
  if (const {'palette', 'craft', 'cooking_art'}.contains(idea.art)) {
    return AtchaArtwork.dateUretmek;
  }
  if (const {'book', 'library'}.contains(idea.art)) {
    return AtchaArtwork.dateKitap;
  }
  if (const {'spa', 'bath', 'bathtub'}.contains(idea.art)) {
    return AtchaArtwork.dateDinlenmek;
  }
  if (tags.contains(IdeaTag.uzakMesafe)) return AtchaArtwork.dateUzakMesafe;
  if (const {
    'mountain',
    'picnic',
    'plant',
    'tent',
    'beach',
    'sunset',
    'stars',
  }.contains(idea.art)) {
    return AtchaArtwork.dateDoga;
  }
  if (tags.contains(IdeaTag.yemek)) return AtchaArtwork.dateYemek;
  if (tags.contains(IdeaTag.kultur) ||
      const {'museum', 'theatre', 'palette'}.contains(idea.art)) {
    return AtchaArtwork.dateKulturSanat;
  }
  if (tags.contains(IdeaTag.romantik)) return AtchaArtwork.dateRomantik;
  if (tags.contains(IdeaTag.ucretsiz)) return AtchaArtwork.dateUcretsizBasit;
  if (tags.contains(IdeaTag.evde)) return AtchaArtwork.dateEvde;
  if (tags.contains(IdeaTag.disarida)) return AtchaArtwork.dateDisarida;
  return AtchaArtwork.ideasHero;
}

/// Covers only matching canonical guides. Other catalog guides retain their
/// existing Atcha artwork, including future unknown guides.
AtchaArtwork guideArtwork(String id, GuideCategory category, String? art) {
  if (const {
    'g_bes_yil_sonra',
    'g_bir_gun_mutlaka',
    'g_gelecek_degisebilir',
  }.contains(id)) {
    return AtchaArtwork.guideHayallerGelecek;
  }
  if (const {
    'g_gunun_sonunda',
    'g_yavas_bir_aksam',
    'g_uyku_duzeni',
  }.contains(id)) {
    return AtchaArtwork.guideAksamRitueli;
  }
  if (category == GuideCategory.repair) return AtchaArtwork.guideOnarim;
  if (const {
    'g_kesintisiz_dinleme',
    'g_v103_once_anla',
    'g_yogun_hafta',
    'g_v103_iyi_haber',
    'g_arama_enerjisi',
  }.contains(id)) {
    return AtchaArtwork.guideSohbet;
  }
  return category == GuideCategory.ritual
      ? AtchaArtwork.guideAksamRitueli
      : AtchaArtwork.guideSohbet;
}

/// Topic art names follow the catalog's stable semantic ids.
AtchaArtwork topicArtwork(String id) => switch (id) {
  'gunluk' => AtchaArtwork.topicGunluk,
  'eglenceli' || 'bizim_evde' => AtchaArtwork.gameThisOrThat,
  'yakinlik' || 'arzu' || 'cesur_gece' => AtchaArtwork.topicIntimacy,
  'romantik' || 'flortoz' => AtchaArtwork.dateRomantik,
  'anilar' => AtchaArtwork.memoriesHero,
  'gelecek' || 'kariyer' => AtchaArtwork.guideHayallerGelecek,
  'para' => AtchaArtwork.topicPara,
  'aile' || 'kayin_aile' || 'evlilik' => AtchaArtwork.topicAile,
  'birlikte_yasam' => AtchaArtwork.dateEvde,
  'uzak_mesafe' => AtchaArtwork.dateUzakMesafe,
  'takdir_minnet' => AtchaArtwork.sharedHistory,
  'yanimda' => AtchaArtwork.guideOnarim,
  'onarim_baglanma' || 'kiskanclik' || 'sinirlar' => AtchaArtwork.guideOnarim,
  _ => AtchaArtwork.guideSohbet,
};
