import '../../features/dates/domain/date_idea.dart';
import '../../features/guides/domain/guide.dart';
import 'atcha_artwork.dart';

/// The canonical date facets and catalog art keys, never translated titles.
AtchaArtwork dateIdeaArtwork(DateIdea idea) {
  final tags = idea.tags;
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
  return AtchaArtwork.forGuideArt(art);
}
