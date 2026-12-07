import 'package:atcha/features/dates/domain/date_idea.dart';
import 'package:atcha/features/guides/domain/guide.dart';
import 'package:atcha/features/play/domain/pack_catalog.dart';
import 'package:atcha/features/question/domain/activity_item.dart';

import 'fake_session_repository.dart';
import 'seed_content.dart';
import 'seed_play_content.dart';

/// Oyna's catalogs built from the seed, in the exact RPC shapes: every
/// theme (`pack_catalog`), every guide (`guide_catalog`, `get_guide`,
/// `get_session`) and the date ideas with their art.
abstract final class PlayShowcase {
  static const _dailyOnly = 'gunluk';

  static bool _visible(Map<String, Object?> row, {required bool flirty}) =>
      flirty || row['tone'] != 'flirty';

  /// `pack_catalog` for a couple: the daily pool left out, flirty only when
  /// both opted in, premium themes locked only when [premium] is false (the server no
  /// longer locks anything: every couple has everything).
  static Map<String, Object?> packCatalogJson({
    bool premium = true,
    bool flirty = false,
  }) => {
    'is_premium': premium,
    'packs': [
      for (final p in SeedPlayContent.packs)
        if (p['id'] != _dailyOnly && _visible(p, flirty: flirty))
          _packJson(p, premium: premium, flirty: flirty),
    ],
  };

  static Map<String, Object?> _packJson(
    Map<String, Object?> p, {
    required bool premium,
    required bool flirty,
  }) {
    final games = <Map<String, Object?>>[];
    var questions = 0;
    for (final g in SeedContent.catalogGames) {
      for (final gp in (g['packs']! as List).cast<Map<String, Object?>>()) {
        if (gp['id'] != p['id']) continue;
        final count = gp['question_count']! as int;
        questions += count;
        games.add({
          'id': g['id'],
          'title': g['title'],
          'mode': g['mode'],
          'round_size': g['round_size'],
          'question_count': count,
          'full_round': count >= (g['round_size']! as int),
        });
      }
    }
    final guides = SeedPlayContent.guides.where(
      (g) => g['pack_id'] == p['id'] && _visible(g, flirty: flirty),
    );
    return {
      'id': p['id'],
      'title': p['title'],
      'description': p['description'],
      'tone': p['tone'],
      'is_premium': p['is_premium'],
      'locked': p['is_premium'] == true && !premium,
      'art': p['art'],
      'question_count': questions,
      'guide_count': guides.length,
      'games': games,
    };
  }

  static PackCatalog packCatalog({bool premium = true, bool flirty = false}) =>
      PackCatalog.fromJson(packCatalogJson(premium: premium, flirty: flirty));

  static List<Map<String, Object?>> _steps(Map<String, Object?> g) =>
      (g['steps']! as List).cast<Map<String, Object?>>();

  /// `guide_catalog`: [active] maps a guide id to its unfinished session,
  /// [completed] to how often the couple finished it.
  static GuideCatalog guideCatalog({
    bool premium = true,
    bool flirty = false,
    Map<String, String> active = const {},
    Map<String, int> completed = const {},
  }) => GuideCatalog.fromJson({
    'is_premium': premium,
    'guides': [
      for (final g in SeedPlayContent.guides)
        if (_visible(g, flirty: flirty))
          {
            for (final e in g.entries)
              if (e.key != 'steps') e.key: e.value,
            'locked': g['is_premium'] == true && !premium,
            'step_count': _steps(g).length,
            'answer_count': _steps(g)
                .where((s) => s['kind'] == 'answer')
                .length,
            'active_session': active[g['id']],
            'completed_count': completed[g['id']] ?? 0,
          },
    ],
  });

  /// `get_guide` for every guide, keyed by id.
  static Map<String, Guide> guides() => {
    for (final g in SeedPlayContent.guides)
      g['id']! as String: Guide.fromJson(g),
  };

  static Map<String, Object?> guideJson(String guideId) =>
      SeedPlayContent.guides.firstWhere((g) => g['id'] == guideId);

  /// Item id of the answer step at [position] in session [activityId].
  static String itemId(String activityId, int position) =>
      '$activityId-$position';

  /// The item rows of a started guide's answer steps. Positions in [mine] /
  /// [partner] are answered by you / your partner; both = revealed.
  /// [json] is the guide's own row when it is not one of the seed's.
  static List<Map<String, Object?>> guideItemsJson(
    String guideId, {
    required String activityId,
    Set<int> mine = const {},
    Set<int> partner = const {},
    Set<int> opened = const {},
    Map<String, Object?>? json,
  }) {
    final g = json ?? guideJson(guideId);
    return [
      for (final s in _steps(g))
        if (s['kind'] == 'answer')
          {
            'id': itemId(activityId, s['position']! as int),
            'activity_id': activityId,
            'position': s['position'],
            'format': s['format'],
            'mode': 'match',
            'allow_prediction': false,
            'prompt': s['prompt'],
            'options': s['options'],
            'scale_labels': s['scale_labels'],
            'tone': g['tone'],
            'pack_id': g['pack_id'],
            'presentation': null,
            'outcome': null,
            'my_answered': mine.contains(s['position']),
            'partner_answered': partner.contains(s['position']),
            'revealed':
                mine.contains(s['position']) && partner.contains(s['position']),
            'my_opened': opened.contains(s['position']),
            'revealed_at':
                mine.contains(s['position']) && partner.contains(s['position'])
                ? '2026-10-24T19:20:00Z'
                : null,
          },
    ];
  }

  /// `get_session` of a started guide; [json] as in [guideItemsJson].
  static GuideSession guideSession(
    String guideId, {
    String activityId = 'guide-act-1',
    Set<int> mine = const {},
    Set<int> partner = const {},
    Set<int> opened = const {},
    Map<String, Object?>? json,
    String? dailySlot,
  }) {
    final g = json ?? guideJson(guideId);
    final items = guideItemsJson(
      guideId,
      activityId: activityId,
      mine: mine,
      partner: partner,
      opened: opened,
      json: g,
    );
    final complete = items.every((i) => i['revealed'] == true);
    return GuideSession.fromJson({
      'id': activityId,
      'kind': 'guide',
      'guide_id': guideId,
      'pack_id': g['pack_id'],
      'created_at': '2026-10-24T19:00:00Z',
      'completed_at': complete ? '2026-10-24T19:30:00Z' : null,
      'created_by_me': true,
      'daily_slot': dailySlot,
      'guide': {
        for (final k in [
          'id',
          'title',
          'subtitle',
          'category',
          'minutes',
          'tone',
          'art',
        ])
          k: g[k],
      },
      'steps': [
        for (final s in _steps(g))
          {
            ...s,
            if (s['kind'] == 'answer')
              'item_id': itemId(activityId, s['position']! as int),
          },
      ],
      'items': items,
    });
  }

  /// The items of [session] as the answer repository serves them.
  static List<ActivityItem> itemsOf(GuideSession session) =>
      session.session.items;

  /// A `list_sessions(p_kind: 'guide')` row.
  static GuideSessionSummary guideSummary(
    String guideId, {
    String activityId = 'guide-act-1',
    int myAnswered = 0,
    int partnerAnswered = 0,
  }) {
    final g = guideJson(guideId);
    final total = _steps(g).where((s) => s['kind'] == 'answer').length;
    return GuideSessionSummary.fromJson({
      'id': activityId,
      'guide_id': guideId,
      'created_at': '2026-10-24T19:00:00Z',
      'completed_at': null,
      'created_by_me': false,
      'total': total,
      'my_answered': myAnswered,
      'partner_answered': partnerAnswered,
      'guide': {
        'title': g['title'],
        'art': g['art'],
        'category': g['category'],
        'minutes': g['minutes'],
      },
    });
  }

  /// The date ideas a couple can read, with art and duration.
  static List<DateIdea> dateIdeas({bool premium = true}) => [
    for (final i in SeedContent.dateIdeas)
      if (premium || i['is_premium'] != true)
        DateIdea.fromJson({...i, ...?SeedPlayContent.ideaArt[i['id']]}),
  ];

  /// Your user id and your partner's, for answer rows.
  static const me = TestSessions.me;
  static const partner = TestSessions.partnerId;
}
