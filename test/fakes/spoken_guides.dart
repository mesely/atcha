import 'package:atcha/features/guides/domain/guide.dart';

import 'play_showcase.dart';

/// Journeys in the spoken format (1.4): a setup, a part the two of you do out
/// loud with the phone put down, then a short reflection on what the other
/// one said, opened side by side. Shapes exactly as `guide_catalog`,
/// `get_guide` and `get_session` return them. The ids reuse journeys that
/// have their own cover art.
abstract final class SpokenGuides {
  /// Imitating each other: a short one (Bugün's), hearts and words.
  static const mirror = 'g_yavas_bir_aksam';

  /// Saying what you think of the other among friends: a short one, a pick.
  static const friends = 'g_arkadas_zamani';

  /// A silly scenario, each telling what they would do: a full journey.
  static const chocolate = 'g_bir_gun_mutlaka';

  static Map<String, Object?> _t(String tr) => {'tr': tr};

  static final List<Map<String, Object?>> json = [
    {
      'id': mirror,
      'pack_id': 'eglenceli',
      'category': 'conversation',
      'title': _t('Aynada sen'),
      'subtitle': _t('Birbirinizi taklit edip kendinizi onun gözünden görmek.'),
      'intro': _t(
        'Kimse sizi sevgiliniz kadar iyi tanımıyor; taklidinizi de kimse '
        'onun kadar iyi yapamaz.',
      ),
      'tone': 'light',
      'is_premium': false,
      'is_bit': true,
      'art': 'clapper',
      'steps': [
        {
          'position': 0,
          'kind': 'read',
          'title': _t('Hangi hâli oynayacaksınız?'),
          'body': _t(
            'Birbirinizin en tanıdık hâllerinden birini düşünün: alarm '
            'çaldığındaki yüz, acıktığındaki ses, annesiyle telefondaki '
            'konuşma. Abartmak serbest, yeter ki ikiniz de gülün.',
          ),
        },
        {
          'position': 1,
          'kind': 'together',
          'title': _t('Sesli canlandırın'),
          'body': _t(
            'Konuşan, ötekini sesiyle, sözleriyle, el kol hareketleriyle '
            'oynasın; seyreden hangi an olduğunu tahmin etsin.',
          ),
        },
        {
          'position': 2,
          'kind': 'answer',
          'prompt': _t('Seni ne kadar iyi oynadı?'),
          'format': 'scale',
          'scale_labels': {
            'kind': 'hearts',
            'min': _t('Hiç benzemedi'),
            'max': _t('Ayna gibi'),
          },
        },
        {
          'position': 3,
          'kind': 'answer',
          'prompt': _t('Onun taklidinde kendinle ilgili ne fark ettin?'),
          'format': 'text',
        },
      ],
    },
    {
      'id': friends,
      'pack_id': 'iletisim',
      'category': 'communication',
      'title': _t('Arkadaşların yanında'),
      'subtitle': _t('Kalabalıktaki hâlini ona anlatmak, onunkini dinlemek.'),
      'intro': _t(
        'Kalabalıkta herkes biraz başka biri olur. Sevgilin seni orada nasıl '
        'görüyor, hiç sordun mu?',
      ),
      'tone': 'light',
      'is_premium': false,
      'is_bit': true,
      'art': 'mug',
      'steps': [
        {
          'position': 0,
          'kind': 'read',
          'body': _t(
            'Son arkadaş buluşmanızı hatırlayın. Kim çok konuştu, kim köşede '
            'telefona baktı, kim herkese çay taşıdı?',
          ),
        },
        {
          'position': 1,
          'kind': 'together',
          'title': _t('Sesli anlatın'),
          'body': _t(
            'Biriniz, ötekinin arkadaşlar arasındaki hâlini anlatsın: en '
            'sevdiği anı, en komik huyu. Dinleyen araya girmesin; sonra yer '
            'değiştirin.',
          ),
        },
        {
          'position': 2,
          'kind': 'answer',
          'prompt': _t('Anlattıklarında kendini buldun mu?'),
          'format': 'choice',
          'options': [
            {'id': 'a', 'label': _t('Tam da beni anlattı')},
            {'id': 'b', 'label': _t('Yarı yarıya')},
            {'id': 'c', 'label': _t('Bu ben miyim?')},
          ],
        },
      ],
    },
    {
      'id': chocolate,
      'pack_id': 'eglenceli',
      'category': 'trust',
      'title': _t('Çikolata kapı kolları'),
      'subtitle': _t(
        'Garip bir sabah, iki plan ve birbirinizin planına bakış.',
      ),
      'intro': _t(
        'Bir insanı bazen en iyi, saçma bir soruya verdiği cevaptan '
        'tanırsınız.',
      ),
      'tone': 'light',
      'is_premium': false,
      'is_bit': false,
      'art': 'cake',
      'steps': [
        {
          'position': 0,
          'kind': 'read',
          'title': _t('Garip bir sabah'),
          'body': _t(
            'Uyandınız ve evdeki bütün kapı kolları çikolatadan. Dışarı '
            'çıkmanız gerek, buzdolabı boş, kollar da yavaş yavaş eriyor.',
          ),
        },
        {
          'position': 1,
          'kind': 'together',
          'title': _t('Sırayla anlatın'),
          'body': _t(
            'Önce en çok acıkan anlatsın: ilk ne yapardı, kimi arardı, '
            'kollara dokunur muydu? Diğeri dinlesin, sonra kendi planını '
            'anlatsın.',
          ),
        },
        {
          'position': 2,
          'kind': 'together',
          'title': _t('İki plan bir olsun'),
          'body': _t(
            'Birbirinizin planından birer parça ödünç alıp tek bir plan '
            'kurun ve onu birlikte sesli söyleyin.',
          ),
        },
        {
          'position': 3,
          'kind': 'answer',
          'prompt': _t('Onun planıyla bu sabahı atlatır mıydın?'),
          'format': 'binary',
          'options': [
            {'id': 'yes', 'label': _t('Kesinlikle')},
            {'id': 'no', 'label': _t('Pek sanmam')},
          ],
        },
        {
          'position': 4,
          'kind': 'answer',
          'prompt': _t('Planında seni en çok ne güldürdü?'),
          'format': 'text',
        },
      ],
    },
  ];

  static Map<String, Object?> of(String id) =>
      json.firstWhere((g) => g['id'] == id);

  static List<Map<String, Object?>> _steps(Map<String, Object?> g) =>
      (g['steps']! as List).cast<Map<String, Object?>>();

  /// `guide_catalog`: [active] maps a guide id to its unfinished session,
  /// [completed] to how often the couple finished it.
  static GuideCatalog catalog({
    Map<String, String> active = const {},
    Map<String, int> completed = const {},
  }) => GuideCatalog.fromJson({
    'is_premium': true,
    'guides': [
      for (final g in json)
        {
          for (final e in g.entries)
            if (e.key != 'steps') e.key: e.value,
          'locked': false,
          'step_count': _steps(g).length,
          'answer_count': _steps(g).where((s) => s['kind'] == 'answer').length,
          'active_session': active[g['id']],
          'completed_count': completed[g['id']] ?? 0,
        },
    ],
  });

  /// `get_guide` for every spoken journey, keyed by id.
  static Map<String, Guide> guides() => {
    for (final g in json) g['id']! as String: Guide.fromJson(g),
  };

  /// `get_session` of a started spoken journey (see
  /// [PlayShowcase.guideSession]).
  static GuideSession session(
    String id, {
    String activityId = 'guide-act-1',
    Set<int> mine = const {},
    Set<int> partner = const {},
    Set<int> opened = const {},
    String? dailySlot,
  }) => PlayShowcase.guideSession(
    id,
    activityId: activityId,
    mine: mine,
    partner: partner,
    opened: opened,
    json: of(id),
    dailySlot: dailySlot,
  );
}
