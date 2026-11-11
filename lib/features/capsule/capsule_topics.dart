/// Zaman kapsülü konuları (Neşter IV): what to write about, each with one
/// sentence that makes you want to start. Every line passed the 8-persona
/// jury (tool/v120/q4/scores/capsule.tsv); the writer can always choose their
/// own topic instead.
///
/// Generated from tool/v120/q4/capsule.txt by tool/v120/build_q4.py.
const capsuleTopicsTr = <(String, String)>[
  (
    'Bu dönemimizin başlığı',
    'Hikâyemizin bu dönemine bir başlık atsam, sanırım şöyle olurdu…',
  ),
  (
    'Bahse girdiğim şey',
    'Bu kapsül açıldığında hâlâ birlikte yapıyor olacağımıza bahse girdiğim şey…',
  ),
  (
    'Sıradan bir günümüz',
    'Bu aralar sıradan bir günümüz aşağı yukarı şöyle geçiyor, açınca gülümseyelim diye yazıyorum…',
  ),
  (
    'Açıldığı gün yapalım',
    'Bu kapsülü açtığımız gün birlikte yapalım istediğim küçük bir şey…',
  ),
  (
    'Gelecekteki bize sorularım',
    'Kapsülü açacak ikimize, cevabını şimdiden çok merak ettiğim birkaç soru…',
  ),
  (
    'Açılınca öğreneceğin',
    'Bu kapsül açılana kadar sana söylemeyeceğim küçük, tatlı bir itiraf…',
  ),
  (
    'Bizim usulümüzün tarifi',
    'Bir şeyi tam bizim usulümüzle nasıl yaptığımızın tarifi; açınca "aynen böyleydi" diyelim…',
  ),
  (
    'Emin olduğum üç şey',
    'Bu aralar ikimiz hakkında emin olduğum üç şey; açınca hâlâ doğru mu, bakarız…',
  ),
  (
    'Açınca güleceğin hâlim',
    'Bu aralar benim öyle bir hâlim var ki açınca ikimiz de gülmeden okuyamayacağız…',
  ),
  (
    'Senin için umduğum',
    'Bu kapsül açıldığında senin hayatında olmasını umduğum küçük, güzel bir şey…',
  ),
  (
    'Biz deyince gözümün önüne gelen',
    'Bu aralar "biz" deyince gözümün önüne ilk gelen görüntü…',
  ),
  (
    'Bu aralar favorilerimiz',
    'Bu aralar ikimizin favorileri: bir yemek, bir yer, ağzımızdan düşmeyen bir laf…',
  ),
  (
    'Açtığın gün bil ki',
    'Bu kapsülü açtığın gün ne yapıyor olursan ol, bil ki…',
  ),
  (
    'Buna mı takmışım',
    'Bu aralar kafama taktığım küçük bir şey; açınca "buna mı takmışım" diye güleceğiz…',
  ),
  (
    'Aynı şehirde ilk sabah',
    'Mesafe bittiğinde aynı şehirde uyandığımız ilk sabah şöyle başlasın istiyorum…',
  ),
  (
    'Seni yeni yeni tanırken',
    'Seni yeni yeni tanıyorum; bu aralar senin hakkında öğrendiğim en tatlı şey…',
  ),
  (
    'Sormadan bildiğim',
    'Artık sana sormadan bildiğim küçük şeylerden biri; açınca bir tane daha ekleriz…',
  ),
  (
    'Bana senden bulaşan',
    'Bunca yılda bana senden bulaşan, kendimde görünce güldüğüm bir huy…',
  ),
  (
    'Evimizin şakadan kuralı',
    'Evimizin şakadan ama bence şart olan ilk kuralı şu…',
  ),
  (
    'Yakında değişecek bir şeyimiz',
    'Bunu açtığımızda büyük ihtimalle değişmiş olacak, şu sıralar bize özgü küçük bir şey…',
  ),
  (
    'Şimdiden "bizim" dediğim',
    'Henüz tam bizim değil ama içimden şimdiden "bizim" dediğim bir şey…',
  ),
  (
    'Ayrı evlerin tatlı yanı',
    'Ayrı evlerde olmanın bile şu sıralar tatlı bir yanı var, o da…',
  ),
  (
    'Gece telefonda en sevdiğim an',
    'Gece evlerimize dağıldıktan sonra telefonda konuşurken en sevdiğim an…',
  ),
  (
    'Sana gelirken yolda',
    'Sana gelirken yolun son yarım saatinde içimden geçenler…',
  ),
  (
    'Uzaktan gizli alışkanlığım',
    'Uzak olduğumuz için edindiğim, sana hiç söylemediğim küçük bir alışkanlık…',
  ),
  (
    'Telefonumdaki adın',
    'Telefonumda şu an hangi adla kayıtlısın, söyleyeyim; açtığımızda belki değişmiştir…',
  ),
  (
    'İlk başta sanmıştım ki',
    'Seni ilk tanıdığımda senin için bir şey sanmıştım, meğer…',
  ),
];

/// The relationship stage a topic is written for (`couple_context` stages:
/// long_distance, discovering, established, committed); null for everyone.
const capsuleTopicStage = <String?>[
  null,
  null,
  null,
  null,
  null,
  null,
  null,
  null,
  null,
  null,
  null,
  null,
  null,
  null,
  'long_distance',
  'discovering',
  'established',
  'established',
  'committed',
  'committed',
  'committed',
  'lives_apart',
  'lives_apart',
  'long_distance',
  'long_distance',
  'discovering',
  'discovering',
];

/// The topics a couple is offered: everyone's, and those of their stages.
List<int> capsuleTopicsFor(Iterable<String> stages) => [
  for (var i = 0; i < capsuleTopicsTr.length; i++)
    if (capsuleTopicStage[i] == null || stages.contains(capsuleTopicStage[i]))
      i,
];

/// The topic suggested for a moment: the same within a day, another the
/// next day (no randomness in a widget's build); a stage topic every other day.
int capsuleTopicFor(
  DateTime day, {
  int offset = 0,
  Iterable<String> stages = const [],
}) {
  final n = day.difference(DateTime(2026)).inDays + offset;
  final mine = capsuleTopicsFor(stages);
  final staged = [
    for (final i in mine)
      if (capsuleTopicStage[i] != null) i,
  ];
  if (staged.isNotEmpty && n.isEven) return staged[(n ~/ 2) % staged.length];
  return mine[n % mine.length];
}
