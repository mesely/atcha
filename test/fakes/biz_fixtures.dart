import 'package:atcha/features/insights/domain/insights_overview.dart';
import 'package:atcha/features/saved/domain/saved_item.dart';

Map<String, Object?> _t(String tr, String en) => {'tr': tr, 'en': en};

/// Biz, insights and saved answers for an 18-month couple (the Selin &
/// Emre showcase), in the exact RPC shapes.
abstract final class BizFixtures {
  /// `insights_overview()` after about 18 months together.
  static Map<String, Object?> richOverviewJson() => {
    'first_answer': {
      'item_id': 'q0',
      'prompt': _t(
        'Beni üç kelimeyle anlatsan hangi üç kelimeyi seçerdin?',
        'If you had to describe me in three words, which would you pick?',
      ),
      'at': '2025-04-19T20:00:00Z',
      'day': '2025-04-19',
    },
    'totals': {
      'answered_together': 642,
      'daily': 398,
      'custom': 9,
      'games': 31,
      'guides': 6,
      'memories': 24,
      'photos': 87,
      'saved': 12,
    },
    'this_month': {
      'month': '2026-10-01',
      'answered_together': 41,
      'together_days': [
        for (final d in const [1, 2, 3, 5, 6, 8, 9, 10, 12, 13, 14, 15, 17])
          '2026-10-${d.toString().padLeft(2, '0')}',
        for (final d in const [18, 19, 20, 21, 22, 23, 24]) '2026-10-$d',
      ],
      'games': 3,
      'guides': 1,
      'memories': 2,
    },
    'packs': [
      {
        'pack_id': 'gelecek',
        'title': _t('Gelecek', 'Future'),
        'art': 'map',
        'items_revealed': 128,
        'same': {'same': 31, 'total': 40},
        'predictions': {'hit': 18, 'close': 6, 'miss': 9},
      },
      {
        'pack_id': 'romantik',
        'title': _t('Romantik', 'Romantic'),
        'art': 'candle',
        'items_revealed': 96,
        'same': {'same': 14, 'total': 28},
        'predictions': {'hit': 9, 'close': 4, 'miss': 7},
      },
      {
        'pack_id': 'eglenceli',
        'title': _t('Eğlenceli', 'Fun'),
        'art': 'balloon',
        'items_revealed': 81,
        'same': {'same': 9, 'total': 30},
        'predictions': {'hit': 5, 'close': 2, 'miss': 11},
      },
      {
        'pack_id': 'gunluk',
        'title': _t('Günlük', 'Daily'),
        'art': 'coffee',
        'items_revealed': 337,
        'same': {'same': 2, 'total': 3},
        'predictions': {'hit': 0, 'close': 0, 'miss': 0},
      },
    ],
    'themes': {
      'this_month': [
        {'pack_id': 'gelecek', 'title': _t('Gelecek', 'Future'), 'count': 14},
        {
          'pack_id': 'romantik',
          'title': _t('Romantik', 'Romantic'),
          'count': 9,
        },
        {'pack_id': 'eglenceli', 'title': _t('Eğlenceli', 'Fun'), 'count': 5},
      ],
      'overall': [
        {'pack_id': 'gelecek', 'title': _t('Gelecek', 'Future'), 'count': 128},
        {
          'pack_id': 'romantik',
          'title': _t('Romantik', 'Romantic'),
          'count': 96,
        },
        {'pack_id': 'eglenceli', 'title': _t('Eğlenceli', 'Fun'), 'count': 81},
      ],
    },
    'learned': {
      'count': 37,
      'prediction_misses': 27,
      'didnt_know': 14,
      'recent': [
        {
          'item_id': 'l1',
          'prompt': _t(
            'Stresli bir günün sonunda en çok neye ihtiyaç duyarsın?',
            'At the end of a stressful day, what do you need most?',
          ),
          'at': '2026-10-21T20:00:00Z',
          'source': 'prediction',
        },
        {
          'item_id': 'l2',
          'prompt': _t(
            'Çocukluğundan kalan, hâlâ vazgeçemediğin bir lezzet hangisi?',
            'Which childhood taste can you still not give up?',
          ),
          'at': '2026-10-16T20:00:00Z',
          'source': 'reaction',
        },
        {
          'item_id': 'l3',
          'prompt': _t(
            'Hep ertelediğin ama aslında çok yapmak istediğin bir şey var mı?',
            'Is there something you keep postponing but really want to do?',
          ),
          'at': '2026-10-04T20:00:00Z',
          'source': 'prediction',
        },
      ],
    },
  };

  static InsightsOverview richOverview() =>
      InsightsOverview.fromJson(richOverviewJson());

  /// Two weeks in: a handful of answers, nothing per theme yet.
  static InsightsOverview sparseOverview() => InsightsOverview.fromJson({
    'first_answer': {
      'item_id': 'e0',
      'prompt': _t(
        'Beni üç kelimeyle anlatsan hangi üç kelimeyi seçerdin?',
        'If you had to describe me in three words, which would you pick?',
      ),
      'at': '2026-10-12T20:00:00Z',
      'day': '2026-10-12',
    },
    'totals': const {
      'answered_together': 3,
      'daily': 3,
      'custom': 0,
      'games': 0,
      'guides': 0,
      'memories': 0,
      'photos': 0,
      'saved': 0,
    },
    'this_month': const {
      'month': '2026-10-01',
      'answered_together': 3,
      'together_days': ['2026-10-12', '2026-10-15', '2026-10-21'],
      'games': 0,
      'guides': 0,
      'memories': 0,
    },
    'packs': const <Object?>[],
    'themes': const {'this_month': <Object?>[], 'overall': <Object?>[]},
    'learned': const {
      'count': 0,
      'prediction_misses': 0,
      'didnt_know': 0,
      'recent': <Object?>[],
    },
  });

  static Map<String, Object?> _saved({
    required String id,
    required String itemId,
    required String savedAt,
    required String kind,
    required String format,
    required Map<String, Object?> prompt,
    required Map<String, Object?> mine,
    required Map<String, Object?> partner,
    String? day,
    bool savedByMe = true,
    List<Object?>? options,
  }) => {
    'id': id,
    'item_id': itemId,
    'activity_id': 'a-$itemId',
    'kind': kind,
    'day': day,
    'game_type_id': kind == 'game' ? 'would_you_rather' : null,
    'guide_id': kind == 'guide' ? 'g_uc_guzel_sey' : null,
    'pack_id': 'gunluk',
    'presentation': kind == 'daily' ? 'question' : null,
    'format': format,
    'mode': 'match',
    'prompt': prompt,
    'options': options,
    'scale_labels': null,
    'tone': 'light',
    'revealed_at': savedAt,
    'saved_at': savedAt,
    'saved_by_me': savedByMe,
    'mine': {'value': mine, 'prediction': null},
    'partner': {'value': partner, 'prediction': null},
    'outcome': null,
  };

  /// Saved reveals, newest first: written answers, a pick, a guide step.
  static List<SavedItem> savedItems() => [
    for (final json in [
      _saved(
        id: 's1',
        itemId: 'q-kept-1',
        savedAt: '2026-10-22T21:10:00Z',
        day: '2026-10-22',
        kind: 'daily',
        format: 'text',
        savedByMe: false,
        prompt: _t(
          'Beni ilk gördüğünde aklından ne geçmişti?',
          'What went through your mind when you first saw me?',
        ),
        mine: {
          'text':
              'Kafede kitabını unutup geri dönmüştün. “Bu kız kesin geri '
              'gelir” dedim kendi kendime.',
        },
        partner: {
          'text':
              'Gülüşü çok tanıdık geldi. Sanki yıllardır biliyormuşum gibi.',
        },
      ),
      _saved(
        id: 's2',
        itemId: 'g-kept-2',
        savedAt: '2026-10-05T19:40:00Z',
        kind: 'game',
        format: 'binary',
        prompt: _t(
          'Ömür boyu yalnızca biri olsa: kahvaltı mı, akşam yemeği mi?',
          'If you could only ever have one: breakfast or dinner?',
        ),
        options: [
          {'id': 'a', 'label': _t('Kahvaltı', 'Breakfast')},
          {'id': 'b', 'label': _t('Akşam yemeği', 'Dinner')},
        ],
        mine: {'choice': 'a'},
        partner: {'choice': 'a'},
      ),
      _saved(
        id: 's3',
        itemId: 'gd-kept-3',
        savedAt: '2026-09-14T22:00:00Z',
        kind: 'guide',
        format: 'text',
        prompt: _t(
          'Bu hafta sana iyi gelen küçük bir şey neydi?',
          'What small thing did you good this week?',
        ),
        mine: {'text': 'Pazar sabahı telefonsuz kahvaltımız.'},
        partner: {'text': 'Akşam yürüyüşünde elimi hiç bırakmaman.'},
      ),
    ])
      SavedItem.fromJson(json),
  ];
}
