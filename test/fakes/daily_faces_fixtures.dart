import 'package:atcha/features/question/domain/activity_item.dart';

import 'showcase_fixtures.dart';

/// One real daily item per Round 4 presentation (copied from
/// `supabase/seed.sql`), with Selin's and Emre's answers, for the Today
/// heroes and the answer screen. Item rows are shaped like `get_today`.
abstract final class DailyFaces {
  static const question = 'question';
  static const wouldYouRather = 'would_you_rather';
  static const checkIn = 'check_in';
  static const prediction = 'prediction';
  static const tinyChallenge = 'tiny_challenge';
  static const memoryPrompt = 'memory_prompt';
  static const conversation = 'conversation';

  static const all = [
    question,
    wouldYouRather,
    checkIn,
    prediction,
    tinyChallenge,
    memoryPrompt,
    conversation,
  ];

  static Map<String, Object?> _t(String tr, String en) => {'tr': tr, 'en': en};

  static Map<String, Object?> _o(String id, String tr, String en) => {
    'id': id,
    'label': _t(tr, en),
  };

  /// The seed row behind each presentation.
  static final Map<String, Map<String, Object?>> _rows = {
    question: {
      'qid': 'd_013',
      'format': 'text',
      'tone': 'light',
      'prompt': _t(
        'Bizim bir şarkımız olsa hangisi olurdu?',
        'If we had a song, which one would it be?',
      ),
      'allow_prediction': true,
    },
    wouldYouRather: {
      'qid': 'd_078',
      'format': 'binary',
      'tone': 'light',
      'prompt': _t(
        'Doğum gününde: kalabalık bir sürpriz parti mi, baş başa sakin bir '
            'akşam mı?',
        'On your birthday: a big surprise party, or a quiet evening just '
            'the two of us?',
      ),
      'options': [
        _o('a', 'Kalabalık bir sürpriz parti', 'A big surprise party'),
        _o('b', 'Baş başa bir akşam', 'An evening for two'),
      ],
    },
    checkIn: {
      'qid': 'd_082',
      'format': 'scale',
      'tone': 'light',
      'prompt': _t(
        'Bugün kendini nasıl hissediyorsun?',
        'How are you feeling today?',
      ),
      'scale_labels': {
        'min': _t('Biraz yorgun ve dağınık', 'A bit tired and scattered'),
        'max': _t('Hafif ve keyifli', 'Light and happy'),
      },
    },
    prediction: {
      'qid': 'd_092',
      'format': 'choice',
      'tone': 'light',
      'allow_prediction': true,
      'prompt': _t(
        'Stresli bir günün sonunda en çok neye ihtiyaç duyarsın?',
        'At the end of a stressful day, what do you need most?',
      ),
      'options': [
        _o('a', 'Sessizlik ve biraz yalnızlık', 'Quiet and some time alone'),
        _o('b', 'Sarılmak', 'A hug'),
        _o('c', 'Her şeyi anlatmak', 'Talking it all through'),
        _o('d', 'Kafamı dağıtacak bir şey', 'Something to take my mind off it'),
      ],
    },
    tinyChallenge: {
      'qid': 'd_111',
      'format': 'text',
      'tone': 'light',
      'prompt': _t(
        'Bugün aynı şarkıyı aynı anda açın ve başka hiçbir şey yapmadan '
            'sonuna kadar dinleyin; yan yana da olur, uzaktan da. Sonra yaz: '
            'hangi şarkıydı, sana neyi hatırlattı?',
        'Today, play the same song at the same time and listen to the end '
            'doing nothing else, side by side or apart. Then write: which '
            'song was it, and what did it remind you of?',
      ),
    },
    memoryPrompt: {
      'qid': 'd_023',
      'format': 'text',
      'tone': 'light',
      'prompt': _t(
        'İlk buluşmamızdan aklında kalan bir ayrıntı ne?',
        "What's one detail you remember from our first date?",
      ),
    },
    conversation: {
      'qid': 'd_017',
      'format': 'text',
      'tone': 'deep',
      'prompt': _t(
        'Çocukken olmak istediğin kişiyle bugünkü hâlin arasındaki en büyük '
            'fark ne?',
        "What's the biggest difference between who you wanted to be as a "
            'kid and who you are now?',
      ),
      'follow_up': _t(
        'O çocuktan bugün hâlâ yanında taşıdığın bir şey var mı?',
        'Is there something of that kid you still carry with you today?',
      ),
    },
  };

  /// Selin's and Emre's answers (and guesses on prediction days).
  static final Map<String, (Map<String, Object?>, Map<String, Object?>)>
  _answers = {
    question: (
      {'text': Showcase.myAnswer},
      {'text': Showcase.partnerAnswer},
    ),
    wouldYouRather: ({'choice': 'b'}, {'choice': 'b'}),
    checkIn: ({'scale': 4}, {'scale': 2}),
    prediction: ({'choice': 'b'}, {'choice': 'c'}),
    tinyChallenge: (
      {
        'text':
            'Sezen Aksu, “Gülümse”. Kadıköy’de yağmurda yürüdüğümüz o '
            'akşamı hatırlattı.',
      },
      {'text': 'Aynı şarkı! Ben de vapurdaki akşamı düşündüm, inanamıyorum.'},
    ),
    memoryPrompt: (
      {'text': 'Ceketinin cebinden çıkan iki vapur jetonu ve utanman.'},
      {'text': 'Gülerken çayını üstüne döktüğün an. O an karar verdim.'},
    ),
    conversation: (
      {
        'text':
            'Çocukken astronot olmak istiyordum; şimdi gökyüzüne bakmak '
            'yetiyor. Daha az kahraman, daha çok huzur.',
      },
      {
        'text':
            'Herkesi memnun etmeye çalışan bir çocuktum. Artık hayır '
            'diyebiliyorum, bunu sana borçluyum.',
      },
    ),
  };

  static final Map<String, (Map<String, Object?>, Map<String, Object?>)>
  _guesses = {
    prediction: ({'choice': 'c'}, {'choice': 'b'}),
  };

  static String itemId(String face) => 'item-face-$face';

  /// The item row for [face] in the given state. The follow-up is sent
  /// only once both answered, like the server does.
  static Map<String, Object?> itemJson(
    String face, {
    String? id,
    bool my = false,
    bool partner = false,
    bool revealed = false,
    bool myOpened = false,
    bool partnerOpened = false,
  }) {
    final row = _rows[face]!;
    final itemId = id ?? DailyFaces.itemId(face);
    final open = revealed || (my && partner);
    return {
      'id': itemId,
      'activity_id': 'act-$itemId',
      'position': 0,
      'format': row['format'],
      'mode': 'match',
      'allow_prediction': row['allow_prediction'] ?? false,
      'prompt': row['prompt'],
      'options': row['options'],
      'scale_labels': row['scale_labels'],
      'tone': row['tone'],
      'pack_id': 'gunluk',
      'presentation': face,
      'day': Showcase.day,
      'my_answered': my,
      'partner_answered': partner,
      'revealed': revealed,
      'my_opened': myOpened,
      'partner_opened': partnerOpened,
      'revealed_at': revealed ? '2026-10-24T17:20:00Z' : null,
      if (open && row['follow_up'] != null) 'follow_up': row['follow_up'],
    };
  }

  static ActivityItem item(
    String face, {
    bool my = false,
    bool partner = false,
    bool revealed = false,
    bool myOpened = false,
  }) => ActivityItem.fromJson(
    itemJson(
      face,
      my: my,
      partner: partner,
      revealed: revealed,
      myOpened: myOpened,
    ),
  );

  static Map<String, Object?> myAnswerJson(String face, {String? itemId}) =>
      Showcase.answerJson(
        itemId ?? DailyFaces.itemId(face),
        Showcase.me,
        _answers[face]!.$1,
        prediction: _guesses[face]?.$1,
      );

  static Map<String, Object?> partnerAnswerJson(
    String face, {
    String? itemId,
  }) => Showcase.answerJson(
    itemId ?? DailyFaces.itemId(face),
    Showcase.partnerId,
    _answers[face]!.$2,
    prediction: _guesses[face]?.$2,
  );

  /// The follow-up of [face], if it has one.
  static LocalizedText? followUp(String face) {
    final f = _rows[face]!['follow_up'];
    return f == null ? null : LocalizedText.fromJson(f);
  }
}
