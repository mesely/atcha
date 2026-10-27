import '../../../design/art/love.dart';

/// One scene of the pair per calendar month, chosen by the server when the
/// card is made (and kept with the card). Mirrors `monthly_review_scene` in
/// the migration; unknown names fall back to the month's own.
const List<AtchaLove> monthScenes = [
  AtchaLove.blanket, // Ocak
  AtchaLove.forehead, // Şubat
  AtchaLove.kitchen, // Mart
  AtchaLove.chase, // Nisan
  AtchaLove.earbuds, // Mayıs
  AtchaLove.dance, // Haziran
  AtchaLove.stars, // Temmuz
  AtchaLove.walk, // Ağustos
  AtchaLove.picnic, // Eylül
  AtchaLove.lying, // Ekim
  AtchaLove.umbrella, // Kasım
  AtchaLove.spoon, // Aralık
];

/// The scene for [name] (as the server stored it) or, when this build does
/// not know it, the month's own.
AtchaLove sceneFor(String name, DateTime month) {
  for (final s in AtchaLove.values) {
    if (s.name == name) return s;
  }
  return monthScenes[(month.month - 1) % 12];
}
