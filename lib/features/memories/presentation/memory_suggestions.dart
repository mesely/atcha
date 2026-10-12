/// "Belki…": what to add to Geçmiş next. A varied pool (romantic, funny,
/// nostalgic, spontaneous, everyday, trips, firsts, quietly meaningful),
/// one per hour, so the line feels alive without nagging.
const memorySuggestionsTr = [
  'Belki yağmura yakalandığınız o gün?',
  'Belki sabaha kadar konuştuğunuz o gece?',
  'Belki ilk kez el ele yürüdüğünüz sokak?',
  'Belki birlikte en çok güldüğünüz akşam?',
  'Belki yanlış otobüse binip kaybolduğunuz gün?',
  'Belki market alışverişinde çıkan o saçma tartışma?',
  'Belki ilk birlikte çektiğiniz fotoğraf?',
  'Belki birinizin hasta olup öbürünün çorba yaptığı gün?',
  'Belki planlamadan çıktığınız o kısa kaçamak?',
  'Belki bir şarkının artık sizin şarkınız olduğu an?',
  'Belki ilk ortak tatilinizin en kötü ama en komik anı?',
  'Belki birlikte pişirip yakmayı başardığınız ilk yemek?',
  'Belki gece yarısı aniden dondurma almaya çıktığınız an?',
  'Belki ilk kez ailesiyle tanıştığın gün?',
  'Belki sıradan bir salı akşamı ama nedense hiç unutmadığın?',
  'Belki birbirinize ilk “seni seviyorum” dediğiniz an?',
  'Belki kavga edip sonra güldüğünüz o gün?',
  'Belki birlikte izleyip ağladığınız film?',
  'Belki ilk mesajlaştığınız günün ekran görüntüsü?',
  'Belki bir konserde sesiniz kısılana kadar bağırdığınız gece?',
  'Belki küçük bir sürprizin günü kurtardığı an?',
  'Belki birlikte bir şeyi başardığınız gün: taşınma, sınav, yeni iş?',
  'Belki deniz kenarında hiçbir şey yapmadan geçen bir saat?',
  'Belki ilk evinize girdiğiniz an?',
  'Belki birinizin diğerini havaalanında karşıladığı gün?',
  'Belki kahvaltıda başlayıp akşama kadar süren bir sohbet?',
  'Belki yolda bulduğunuz en saçma hatıra eşyası?',
  'Belki sadece ikinizin anladığı bir şaka nasıl doğdu?',
  'Belki karda, yağmurda ya da sıcakta yürüdüğünüz bir gün?',
  'Belki bayramda iki aileyi birden gezdiğiniz o maraton?',
  'Belki “iyi ki bu insan” dediğin küçük bir an?',
  'Belki ilk kez birlikte yeni bir şehre gittiğiniz gün?',
];

const memorySuggestionsEn = [
  'Maybe the day you got caught in the rain?',
  'Maybe the night you talked until morning?',
  'Maybe the evening you laughed the most?',
  'Maybe the day you took the wrong bus and got lost?',
  'Maybe your first photo together?',
  'Maybe a short trip you never planned?',
  'Maybe the moment a song became yours?',
  'Maybe the first meal you cooked, and burnt, together?',
  'Maybe an ordinary Tuesday you somehow never forgot?',
  'Maybe a small moment you thought “glad it’s you”?',
];

/// The suggestion for this hour.
String memorySuggestion(String lang, DateTime now) {
  final pool = lang == 'en' ? memorySuggestionsEn : memorySuggestionsTr;
  final hours = now.millisecondsSinceEpoch ~/ Duration.millisecondsPerHour;
  return pool[hours % pool.length];
}
