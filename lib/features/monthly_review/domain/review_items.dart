import 'package:flutter/foundation.dart';

/// How an item is answered. Hearts are never the whole review: most items
/// are words, a few are a choice, and the conversation itself happens off the
/// phone.
enum ReviewModality {
  /// Five stops from "Hiç" to "Hemen hep" (frequency of a felt experience).
  heart,

  /// One of a few options.
  choice,

  /// A sentence or two.
  open,

  /// A single word.
  word,

  /// A small wish or offer, written after the conversation.
  request,
}

/// Whether an item is answered before the conversation (alone, sealed) or
/// written after it.
enum ReviewPhaseOfItem { before, after }

/// What an item is about. Fourteen constructs; each can say, truthfully,
/// why it is asked ("Neden bunu soruyoruz?").
enum ReviewConstruct {
  understanding(
    'Anlaşılmak',
    'Araştırmalar, anlaşıldığını hissetmenin ilişkideki memnuniyetle yakından '
        'bağlantılı olduğunu gösteriyor.',
  ),
  appreciation(
    'Takdir',
    'Küçük şeyler için söylenen teşekkürün ve fark edilmenin ilişkiye iyi '
        'geldiği görülüyor.',
  ),
  time(
    'Birlikte zaman',
    'Birlikte geçirilen zamanın miktarından çok niteliği önemli görünüyor.',
  ),
  support(
    'Destek',
    'Stresli zamanlarda hissedilen destek, günlük hayatla ilişki arasındaki en '
        'güçlü bağlardan biri.',
  ),
  repair(
    'Barışmak',
    'Önemli olan tartışmanın hiç olmaması değil, sonrasında barışabilmek '
        'gibi görünüyor.',
  ),
  closeness(
    'Yakınlık',
    'Sarılma ve dokunma gibi gündelik yakınlık, ilişkiden memnuniyetle birlikte '
        'anılıyor.',
  ),
  autonomy(
    'Birlikte ve ayrı',
    'Hem birlikte olmaya hem kendin olmaya yer bulmak, dengeli ilişkilerin bir '
        'parçası.',
  ),
  load(
    'Ortak yük',
    'Ortak işlerin adil hissedilmesi, harcanan saatlerden daha çok önemli '
        'görünüyor.',
  ),
  outside(
    'Dışarıdan gelenler',
    'İş, aile ve para gibi baskılar ilişkiye yansır; adını koymak birbirinizi '
        'suçlamadan konuşmayı kolaylaştırır.',
  ),
  digital(
    'Telefon ve ekranlar',
    'Birlikteyken telefonun araya girmesi, memnuniyetle ilişkili olduğu '
        'görülen bir etken.',
  ),
  future(
    'Ortak gelecek',
    'Ortak geleceği konuşmak, ilişkide bilinçli ilerlemenin işaretlerinden '
        'biri sayılıyor.',
  ),
  play(
    'Gülmek',
    'Birlikte gülmek ve oynamak, ilişkideki memnuniyetle birlikte görülüyor.',
  ),
  reflection(
    'Bu ay',
    'Bir ayı kendi sözcüklerinizle anlatmak, sonradan hatırlamaktan daha '
        'doğru bir kayıt bırakır.',
  ),
  context(
    'Bu dönem',
    'Her çift farklı bir dönemde; bu soru sizin dönemin gerçeğine yakın '
        'kalmak için.',
  );

  const ReviewConstruct(this.label, this.why);

  /// A short name for the eyebrow above the question.
  final String label;

  /// One honest sentence on why this is asked.
  final String why;
}

/// What the couple may say to each other about an item, as a question. The
/// four kinds of the bank (`val`, `cap`, `act`, `cur`).
enum ReviewFollowUp {
  val('Bunu duymak iyi geldi. Seni nasıl etkiledi?'),
  cap('Bunu bir daha nasıl yaşayabiliriz?'),
  act('Önümüzdeki ay bunun için küçük bir adım ne olabilir?'),
  cur('Bunu biraz anlatır mısın?');

  const ReviewFollowUp(this.text);

  final String text;
}

/// When an item is served. Mirrors the bank's "cadence".
enum ReviewCadence {
  /// The three fixed hearts, every month.
  anchor,

  /// Every month in its block (the word, the best moment, the promises).
  fixed,

  /// Comes back after at least four months.
  rotation,

  /// Months 3, 6, 9, 12 of the relationship.
  quarterly,

  /// Long-distance couples only.
  longDistance,

  /// The first two months of a relationship only.
  newCouple,

  /// Engaged or married couples (not served until that is known).
  settled,

  /// Only when both partners opted in (not served until that exists).
  optIn,
}

/// One item of the monthly review's canonical pool. The Dart list is the
/// source; `supabase/migrations/20261028004000_v110_monthly_review.sql`
/// mirrors its keys, kinds and option counts (a unit test compares them).
@immutable
class ReviewItem {
  const ReviewItem({
    required this.key,
    required this.modality,
    required this.construct,
    required this.prompt,
    required this.topic,
    required this.medal,
    required this.followUp,
    required this.cadence,
    this.short,
    this.options = const [],
    this.depth = 2,
    this.phase = ReviewPhaseOfItem.before,
    this.maxChars = 500,
  });

  /// `rsp_02`: three letters for the construct, two digits.
  final String key;
  final ReviewModality modality;
  final ReviewConstruct construct;

  /// The sentence as the person answering reads it (first person, no name).
  final String prompt;

  /// The prompt, short, for the reveal and the summary. Defaults to [prompt].
  final String? short;

  /// What it is called when it is a topic to talk about.
  final String topic;

  /// Pack id of the round medallion shown for the topic.
  final String medal;
  final ReviewFollowUp followUp;
  final ReviewCadence cadence;

  /// The choices of a [ReviewModality.choice] item.
  final List<String> options;

  /// 1 (light) … 4 (heavy), as in the bank.
  final int depth;
  final ReviewPhaseOfItem phase;

  /// The longest text, in characters (the server enforces the same).
  final int maxChars;

  String get shortPrompt => short ?? prompt;

  bool get isHeart => modality == ReviewModality.heart;
  bool get isChoice => modality == ReviewModality.choice;
  bool get isText =>
      modality == ReviewModality.open ||
      modality == ReviewModality.word ||
      modality == ReviewModality.request;

  /// Something to stand somewhere on (a heart or a choice), as opposed to
  /// words: these are the items a topic is suggested from.
  bool get isPosition => isHeart || isChoice;

  /// The server's kind for this item.
  String get wireKind => switch (modality) {
    ReviewModality.heart => 'heart',
    ReviewModality.choice => 'choice',
    _ => 'text',
  };
}

/// The five words of a heart, from the bank's frequency anchors. A heart is
/// "one person's appraisal of one named construct this month", shown as a
/// word, never as a number.
const List<String> heartWords = [
  'Hiç',
  'Nadiren',
  'Ara sıra',
  'Sık sık',
  'Hemen hep',
];

/// The 37 items of the canonical pool, by key.
///
/// 18 hearts, 7 choices, 9 open questions, 1 single word, 2 requests.
const Map<String, ReviewItem> reviewItems = {
  // ── Felt understanding ────────────────────────────────────────────────
  'rsp_02': ReviewItem(
    key: 'rsp_02',
    modality: ReviewModality.heart,
    construct: ReviewConstruct.understanding,
    prompt: 'Bu ay anlaşıldığımı hissettim.',
    short: 'Anlaşıldığımı hissettim',
    topic: 'Anlaşıldığınızı hissetmek',
    medal: 'iletisim',
    followUp: ReviewFollowUp.val,
    cadence: ReviewCadence.anchor,
  ),
  'rsp_04': ReviewItem(
    key: 'rsp_04',
    modality: ReviewModality.heart,
    construct: ReviewConstruct.understanding,
    prompt: 'Zor bir gün geçirdiğimde yanımda olduğunu hissettim.',
    short: 'Zor günümde yanımda olduğunu hissettim',
    topic: 'Zor günlerde yanında olmak',
    medal: 'huzur',
    followUp: ReviewFollowUp.val,
    cadence: ReviewCadence.rotation,
    depth: 3,
  ),
  'rsp_08': ReviewItem(
    key: 'rsp_08',
    modality: ReviewModality.choice,
    construct: ReviewConstruct.understanding,
    prompt: 'Bu ay kendimi en çok ne zaman duyulmuş hissettim?',
    short: 'En çok duyulmuş hissettiğim an',
    topic: 'Duyulmuş hissetmek',
    medal: 'iletisim',
    followUp: ReviewFollowUp.cap,
    cadence: ReviewCadence.rotation,
    options: [
      'Bir mesajda',
      'Yüz yüze konuşurken',
      'Telefonda',
      'Sessizce yanımda otururken',
      'Pek hissetmedim',
    ],
  ),
  // ── Appreciation ──────────────────────────────────────────────────────
  'apr_01': ReviewItem(
    key: 'apr_01',
    modality: ReviewModality.heart,
    construct: ReviewConstruct.appreciation,
    prompt: 'Bu ay yaptığım bir şeyin fark edilip takdir edildiğini hissettim.',
    short: 'Yaptığım şeyin fark edildiğini hissettim',
    topic: 'Fark edilmek',
    medal: 'takdir_minnet',
    followUp: ReviewFollowUp.cap,
    cadence: ReviewCadence.rotation,
  ),
  'apr_03': ReviewItem(
    key: 'apr_03',
    modality: ReviewModality.open,
    construct: ReviewConstruct.appreciation,
    prompt: 'Bu ay onun yaptığı hangi küçük şey gününü kolaylaştırdı?',
    short: 'Gününü kolaylaştıran küçük şey',
    topic: 'Küçük kolaylıklar',
    medal: 'takdir_minnet',
    followUp: ReviewFollowUp.cap,
    cadence: ReviewCadence.rotation,
  ),
  'apr_04': ReviewItem(
    key: 'apr_04',
    modality: ReviewModality.open,
    construct: ReviewConstruct.appreciation,
    prompt: 'Bu ay fark ettiğin ama ona hiç söylemediğin güzel bir şey ne?',
    short: 'Fark edip hiç söylemediğin güzel şey',
    topic: 'Söylenmemiş güzel şeyler',
    medal: 'takdir_minnet',
    followUp: ReviewFollowUp.cap,
    cadence: ReviewCadence.rotation,
    depth: 3,
  ),
  // ── Shared time ───────────────────────────────────────────────────────
  'tme_01': ReviewItem(
    key: 'tme_01',
    modality: ReviewModality.heart,
    construct: ReviewConstruct.time,
    prompt:
        'Bu ay birlikte geçirdiğimiz zaman kaliteliydi '
        '(sadece yan yana değil, gerçekten birlikteydik).',
    short: 'Birlikte geçirdiğimiz zaman kaliteliydi',
    topic: 'Birlikte geçirdiğimiz zaman',
    medal: 'hafta_sonu',
    followUp: ReviewFollowUp.val,
    cadence: ReviewCadence.anchor,
  ),
  'tme_02': ReviewItem(
    key: 'tme_02',
    modality: ReviewModality.heart,
    construct: ReviewConstruct.time,
    prompt: 'Bu ay birlikte yeni bir şey denedik.',
    short: 'Birlikte yeni bir şey denedik',
    topic: 'Birlikte yeni bir şey',
    medal: 'tatil',
    followUp: ReviewFollowUp.act,
    cadence: ReviewCadence.rotation,
    depth: 1,
  ),
  'tme_03': ReviewItem(
    key: 'tme_03',
    modality: ReviewModality.open,
    construct: ReviewConstruct.time,
    prompt: 'Bu ay birlikte yaptığımız en güzel şey neydi?',
    short: 'Birlikte yaptığımız en güzel şey',
    topic: 'Birlikte yaptığınız güzel şeyler',
    medal: 'anilar',
    followUp: ReviewFollowUp.cap,
    cadence: ReviewCadence.rotation,
    depth: 1,
  ),
  'tme_04': ReviewItem(
    key: 'tme_04',
    modality: ReviewModality.choice,
    construct: ReviewConstruct.time,
    prompt: 'Bu ay birlikte geçirdiğimiz zaman sana nasıl geldi?',
    short: 'Birlikte geçirdiğimiz zaman bana nasıl geldi',
    topic: 'Birlikte zamanın tadı',
    medal: 'hafta_sonu',
    followUp: ReviewFollowUp.cur,
    cadence: ReviewCadence.rotation,
    options: [
      'Az geldi',
      'Tam kararında',
      'Fazla yoğundu',
      'Yan yanaydık ama birlikte değildik',
    ],
  ),
  // ── Support ───────────────────────────────────────────────────────────
  'sup_01': ReviewItem(
    key: 'sup_01',
    modality: ReviewModality.heart,
    construct: ReviewConstruct.support,
    prompt: 'Bu ay stresli olduğumda desteklendiğimi hissettim.',
    short: 'Stresliyken desteklendiğimi hissettim',
    topic: 'Destek',
    medal: 'huzur',
    followUp: ReviewFollowUp.val,
    cadence: ReviewCadence.anchor,
    depth: 3,
  ),
  'sup_03': ReviewItem(
    key: 'sup_03',
    modality: ReviewModality.choice,
    construct: ReviewConstruct.support,
    prompt: 'Zor zamanda en çok hangisi iyi gelir?',
    short: 'Zor zamanda en çok iyi gelen',
    topic: 'Zor zamanda ne iyi gelir',
    medal: 'huzur',
    followUp: ReviewFollowUp.act,
    cadence: ReviewCadence.rotation,
    options: [
      'Sadece dinlemesi',
      'Çözüm önermesi',
      'Sarılması',
      'Beni yalnız bırakması',
      'Dikkatimi dağıtması',
    ],
  ),
  'sup_04': ReviewItem(
    key: 'sup_04',
    modality: ReviewModality.open,
    construct: ReviewConstruct.support,
    prompt: 'Bu ay seni en çok yoran şey neydi? Bunu bilmesini ister miydin?',
    short: 'Beni en çok yoran şey',
    topic: 'Sizi yoran şeyler',
    medal: 'huzur',
    followUp: ReviewFollowUp.val,
    cadence: ReviewCadence.rotation,
    depth: 3,
  ),
  // ── Conflict and repair ───────────────────────────────────────────────
  'rep_01': ReviewItem(
    key: 'rep_01',
    modality: ReviewModality.heart,
    construct: ReviewConstruct.repair,
    prompt:
        'Bu ay bir anlaşmazlık yaşadıysak sonrasında barışabildik. '
        '(Yaşamadıysak atlayabilirsin.)',
    short: 'Bir anlaşmazlıktan sonra barışabildik',
    topic: 'Barışmak',
    medal: 'onarim_baglanma',
    followUp: ReviewFollowUp.val,
    cadence: ReviewCadence.rotation,
    depth: 3,
  ),
  'rep_05': ReviewItem(
    key: 'rep_05',
    modality: ReviewModality.heart,
    construct: ReviewConstruct.repair,
    prompt: 'Bu ay konuşurken birbirimize nazik kalabildik.',
    short: 'Konuşurken birbirimize nazik kalabildik',
    topic: 'Nazik kalmak',
    medal: 'onarim_baglanma',
    followUp: ReviewFollowUp.val,
    cadence: ReviewCadence.rotation,
  ),
  'rep_09': ReviewItem(
    key: 'rep_09',
    modality: ReviewModality.open,
    construct: ReviewConstruct.repair,
    prompt: 'Bu ay çözülmeden kalan ama konuşmak istediğin bir şey var mı?',
    short: 'Çözülmeden kalan, konuşmak istediğim şey',
    topic: 'Konuşmak istediğiniz bir şey',
    medal: 'onarim_baglanma',
    followUp: ReviewFollowUp.act,
    cadence: ReviewCadence.rotation,
    depth: 3,
  ),
  // ── Affection and closeness ───────────────────────────────────────────
  'aff_01': ReviewItem(
    key: 'aff_01',
    modality: ReviewModality.heart,
    construct: ReviewConstruct.closeness,
    prompt:
        'Bu ay fiziksel olarak yakın hissettim '
        '(sarılma, dokunma, yan yana uzanma).',
    short: 'Fiziksel olarak yakın hissettim',
    topic: 'Fiziksel yakınlık',
    medal: 'yakinlik',
    followUp: ReviewFollowUp.val,
    cadence: ReviewCadence.rotation,
  ),
  'aff_03': ReviewItem(
    key: 'aff_03',
    modality: ReviewModality.choice,
    construct: ReviewConstruct.closeness,
    prompt: 'Bu ay bana en iyi gelen yakınlık şekli hangisiydi?',
    short: 'Bana en iyi gelen yakınlık',
    topic: 'Size iyi gelen yakınlık',
    medal: 'yakinlik',
    followUp: ReviewFollowUp.cap,
    cadence: ReviewCadence.rotation,
    options: [
      'Uzun bir sarılma',
      'Elimi tutması',
      'Birlikte film',
      'Başımı dizine koymak',
      'Sevgi sözcükleri',
    ],
  ),
  // ── Autonomy and togetherness ─────────────────────────────────────────
  'aut_01': ReviewItem(
    key: 'aut_01',
    modality: ReviewModality.heart,
    construct: ReviewConstruct.autonomy,
    prompt:
        'Bu ay hem birlikte olmak hem kendimiz olmak için '
        'yeterli alanımız vardı.',
    short: 'Birlikte olmaya da kendimiz olmaya da yer vardı',
    topic: 'Birlikte ve ayrı alan',
    medal: 'sinirlar',
    followUp: ReviewFollowUp.val,
    cadence: ReviewCadence.rotation,
  ),
  'aut_02': ReviewItem(
    key: 'aut_02',
    modality: ReviewModality.choice,
    construct: ReviewConstruct.autonomy,
    prompt: 'Bu ay bana ne daha çok lazımdı?',
    short: 'Bana daha çok lazım olan',
    topic: 'Birlikte mi, ayrı mı',
    medal: 'sinirlar',
    followUp: ReviewFollowUp.act,
    cadence: ReviewCadence.rotation,
    options: [
      'Daha çok birlikte zaman',
      'Daha çok kendime zaman',
      'İkisi dengeliydi',
    ],
  ),
  // ── Load and fairness ─────────────────────────────────────────────────
  'lod_01': ReviewItem(
    key: 'lod_01',
    modality: ReviewModality.heart,
    construct: ReviewConstruct.load,
    prompt:
        'Bu ay ortak sorumlulukların (ev, hesaplar, planlar) '
        'adil dağıldığını hissettim.',
    short: 'Ortak sorumluluklar adil dağıldı',
    topic: 'Ortak sorumluluklar',
    medal: 'bizim_evde',
    followUp: ReviewFollowUp.act,
    cadence: ReviewCadence.rotation,
    depth: 3,
  ),
  // ── Family, money and work ────────────────────────────────────────────
  'ext_02': ReviewItem(
    key: 'ext_02',
    modality: ReviewModality.choice,
    construct: ReviewConstruct.outside,
    prompt: 'Bu ay aramıza en çok ne girdi?',
    short: 'Aramıza en çok giren şey',
    topic: 'Araya giren şeyler',
    medal: 'sosyal_hayat',
    followUp: ReviewFollowUp.cur,
    cadence: ReviewCadence.rotation,
    options: [
      'İş / okul',
      'Aile',
      'Para',
      'Sağlık',
      'Telefon / sosyal medya',
      'Hiçbiri',
    ],
  ),
  'ext_03': ReviewItem(
    key: 'ext_03',
    modality: ReviewModality.heart,
    construct: ReviewConstruct.outside,
    prompt: 'Bu ay para konusunu rahat konuşabildik.',
    short: 'Parayı rahat konuşabildik',
    topic: 'Para konuşmaları',
    medal: 'para',
    followUp: ReviewFollowUp.val,
    cadence: ReviewCadence.optIn,
    depth: 3,
  ),
  'ext_07': ReviewItem(
    key: 'ext_07',
    modality: ReviewModality.heart,
    construct: ReviewConstruct.outside,
    prompt:
        'Bu ay ailemin beklentileriyle bizim isteklerimiz arasında '
        'sıkışmış hissettim.',
    short: 'Ailelerin beklentileri arasında sıkışmış hissettim',
    topic: 'Aile beklentileri',
    medal: 'kayin_aile',
    followUp: ReviewFollowUp.val,
    cadence: ReviewCadence.optIn,
    depth: 3,
  ),
  // ── Digital presence ──────────────────────────────────────────────────
  'dig_01': ReviewItem(
    key: 'dig_01',
    modality: ReviewModality.heart,
    construct: ReviewConstruct.digital,
    prompt: 'Bu ay birlikteyken telefonlar bizi bölmedi.',
    short: 'Birlikteyken telefonlar bizi bölmedi',
    topic: 'Telefonlar ve ekranlar',
    medal: 'oyun',
    followUp: ReviewFollowUp.val,
    cadence: ReviewCadence.rotation,
  ),
  // ── Meaning and shared plans ──────────────────────────────────────────
  'fut_01': ReviewItem(
    key: 'fut_01',
    modality: ReviewModality.heart,
    construct: ReviewConstruct.future,
    prompt: 'Bu ay geleceğe dair ortak bir hayal ya da plan konuştuk.',
    short: 'Ortak bir hayal ya da plan konuştuk',
    topic: 'Ortak hayaller',
    medal: 'gelecek',
    followUp: ReviewFollowUp.cap,
    cadence: ReviewCadence.rotation,
  ),
  'fut_04': ReviewItem(
    key: 'fut_04',
    modality: ReviewModality.choice,
    construct: ReviewConstruct.future,
    prompt: 'Şu an ilişkimizde en çok neye ihtiyaç var?',
    short: 'İlişkimizin şu an en çok ihtiyacı',
    topic: 'İlişkinizin ihtiyacı',
    medal: 'gelecek',
    followUp: ReviewFollowUp.act,
    cadence: ReviewCadence.rotation,
    depth: 3,
    options: [
      'Daha çok netlik',
      'Daha çok eğlence',
      'Daha çok sakinlik',
      'Daha çok cesaret',
      'Şu an iyi',
    ],
  ),
  'fut_07': ReviewItem(
    key: 'fut_07',
    modality: ReviewModality.open,
    construct: ReviewConstruct.future,
    prompt: 'Üç ay önceki halimizle şimdiki halimiz arasında ne değişti?',
    short: 'Üç ay önce ve şimdi arasında değişen',
    topic: 'Üç ay önce ve şimdi',
    medal: 'gelecek',
    followUp: ReviewFollowUp.cur,
    cadence: ReviewCadence.quarterly,
    depth: 4,
  ),
  // ── Play ──────────────────────────────────────────────────────────────
  'ply_02': ReviewItem(
    key: 'ply_02',
    modality: ReviewModality.open,
    construct: ReviewConstruct.play,
    prompt: 'Bu ay bizi en çok güldüren şey neydi?',
    short: 'Bizi en çok güldüren şey',
    topic: 'Güldüğünüz şeyler',
    medal: 'eglenceli',
    followUp: ReviewFollowUp.cap,
    cadence: ReviewCadence.rotation,
    depth: 1,
  ),
  // ── Open reflection and closure ───────────────────────────────────────
  'opn_01': ReviewItem(
    key: 'opn_01',
    modality: ReviewModality.word,
    construct: ReviewConstruct.reflection,
    prompt: 'Bu ayı tek bir kelimeyle nasıl anlatırsın?',
    short: 'Ayın kelimesi',
    topic: 'Ayın kelimesi',
    medal: 'anilar',
    followUp: ReviewFollowUp.cur,
    cadence: ReviewCadence.fixed,
    maxChars: 40,
  ),
  'opn_02': ReviewItem(
    key: 'opn_02',
    modality: ReviewModality.open,
    construct: ReviewConstruct.reflection,
    prompt: 'Bu ayın en güzel anı neydi?',
    short: 'Ayın en güzel anı',
    topic: 'Ayın en güzel anı',
    medal: 'anilar',
    followUp: ReviewFollowUp.cap,
    cadence: ReviewCadence.fixed,
    depth: 1,
  ),
  'opn_04': ReviewItem(
    key: 'opn_04',
    modality: ReviewModality.open,
    construct: ReviewConstruct.reflection,
    prompt: 'Bu ay hakkımızda öğrendiğin yeni bir şey var mı?',
    short: 'Hakkımızda öğrendiğim yeni bir şey',
    topic: 'Yeni öğrendikleriniz',
    medal: 'anilar',
    followUp: ReviewFollowUp.cur,
    cadence: ReviewCadence.rotation,
  ),
  'opn_12': ReviewItem(
    key: 'opn_12',
    modality: ReviewModality.request,
    construct: ReviewConstruct.reflection,
    prompt: 'Önümüzdeki ay ondan küçük bir isteğim:',
    short: 'Küçük bir istek',
    topic: 'Küçük bir istek',
    medal: 'anilar',
    followUp: ReviewFollowUp.act,
    cadence: ReviewCadence.fixed,
    depth: 3,
    phase: ReviewPhaseOfItem.after,
    maxChars: 160,
  ),
  'opn_13': ReviewItem(
    key: 'opn_13',
    modality: ReviewModality.request,
    construct: ReviewConstruct.reflection,
    prompt: 'Önümüzdeki ay onun için yapmak istediğim küçük bir şey:',
    short: 'Yapmak istediğim küçük bir şey',
    topic: 'Küçük bir niyet',
    medal: 'anilar',
    followUp: ReviewFollowUp.act,
    cadence: ReviewCadence.fixed,
    phase: ReviewPhaseOfItem.after,
    maxChars: 160,
  ),
  // ── Stage and context ─────────────────────────────────────────────────
  'ctx_01': ReviewItem(
    key: 'ctx_01',
    modality: ReviewModality.heart,
    construct: ReviewConstruct.context,
    prompt: 'Bu ay uzakta olsak da yakın hissettim.',
    short: 'Uzakta olsak da yakın hissettim',
    topic: 'Uzaktayken yakınlık',
    medal: 'uzak_mesafe',
    followUp: ReviewFollowUp.val,
    cadence: ReviewCadence.longDistance,
  ),
  'ctx_04': ReviewItem(
    key: 'ctx_04',
    modality: ReviewModality.heart,
    construct: ReviewConstruct.context,
    prompt: 'Bu ay seni daha iyi tanıdığımı hissettim.',
    short: 'Seni daha iyi tanıdığımı hissettim',
    topic: 'Birbirinizi tanımak',
    medal: 'yakinlik',
    followUp: ReviewFollowUp.cap,
    cadence: ReviewCadence.newCouple,
    depth: 1,
  ),
  'ctx_07': ReviewItem(
    key: 'ctx_07',
    modality: ReviewModality.heart,
    construct: ReviewConstruct.context,
    prompt:
        'Bu ay düğün / ev / aile hazırlıkları bizi birbirimize yaklaştırdı.',
    short: 'Hazırlıklar bizi birbirimize yaklaştırdı',
    topic: 'Ortak hazırlıklar',
    medal: 'dugun_nisan',
    followUp: ReviewFollowUp.val,
    cadence: ReviewCadence.settled,
    depth: 3,
  ),
};

/// The item for [key], or null for a key this build does not know (a newer
/// server's plan): such a step is skipped, never shown.
ReviewItem? reviewItemOf(String key) => reviewItems[key];

/// The items answered before the conversation, in the pool's own order.
Iterable<ReviewItem> get itemsBefore =>
    reviewItems.values.where((i) => i.phase == ReviewPhaseOfItem.before);

/// The two items written after the conversation: a wish, then an offer.
const List<String> afterItemKeys = ['opn_12', 'opn_13'];
