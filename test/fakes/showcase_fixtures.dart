import 'package:atcha/features/dates/domain/date_idea.dart';
import 'package:atcha/features/dates/domain/important_date.dart';
import 'package:atcha/features/memories/domain/memory.dart';
import 'package:atcha/features/play/domain/game_session.dart';
import 'package:atcha/features/play/domain/play_catalog.dart';
import 'package:atcha/features/question/domain/activity_item.dart';
import 'package:atcha/features/session/domain/session_snapshot.dart';
import 'package:atcha/features/today/domain/today_payload.dart';

import 'fake_session_repository.dart';
import 'fake_us_repository.dart';
import 'seed_content.dart';

/// One believable couple, Selin (you) and Emre, for screen renders: every
/// surface tells the same story on the same frozen evening, with the real
/// seed corpus (`SeedContent`) for questions, games and date ideas.
///
/// Ids reuse [TestSessions] so fakes that assume them keep working; only
/// the names differ. Everything is built from JSON shaped like the RPCs
/// return it, so new optional fields in the models never break a fixture.
abstract final class Showcase {
  static const me = TestSessions.me;
  static const partnerId = TestSessions.partnerId;
  static const myName = 'Selin';
  static const partnerName = 'Emre';
  static const coupleId = 'c-1';

  /// The frozen clock: Saturday 24 October 2026, 20:40, Istanbul.
  static final now = DateTime(2026, 10, 24, 20, 40);
  static const day = '2026-10-24';

  /// Together since 12 Nov 2023; in ATCHA since 19 Apr 2025 (the dates
  /// [UsFixtures.richHistory] is built around).
  static final relationshipStart = DateTime(2023, 11, 12);
  static final connectedAt = DateTime(2025, 4, 19, 21, 5);

  // ── Sessions ────────────────────────────────────────────────────────────

  static SessionSnapshot connected({
    bool allowFlirty = false,
    bool flirtyEnabled = false,
    bool longDistance = false,
    DateTime? relationshipStart,
    DateTime? connectedAt,
    bool keepStart = true,
  }) => SessionSnapshot.fromJson({
    'user_id': me,
    'display_name': myName,
    'onboarded': true,
    'allow_flirty': allowFlirty,
    'couple': {
      'id': coupleId,
      'status': 'active',
      'timezone': 'Europe/Istanbul',
      'relationship_start': keepStart
          ? _iso(relationshipStart ?? Showcase.relationshipStart)
          : null,
      'connected_at': (connectedAt ?? Showcase.connectedAt).toIso8601String(),
      'long_distance': longDistance,
      'flirty_enabled': flirtyEnabled,
    },
    'partner': const {'id': partnerId, 'display_name': partnerName},
  });

  /// Onboarded, no partner yet; [invite] adds a pending invite code.
  static SessionSnapshot solo({bool invite = true}) =>
      SessionSnapshot.fromJson({
        'user_id': me,
        'display_name': myName,
        'onboarded': true,
        'allow_flirty': false,
        'couple': const {
          'id': 'c-solo',
          'status': 'solo',
          'timezone': 'Europe/Istanbul',
        },
        if (invite)
          'pending_invite': {
            'code': 'K7QM2XAB',
            'expires_at': now.add(const Duration(days: 7)).toIso8601String(),
          },
      });

  /// Signed in, onboarding not finished.
  static SessionSnapshot fresh() => SessionSnapshot.fromJson(const {
    'user_id': me,
    'display_name': '',
    'onboarded': false,
    'allow_flirty': false,
  });

  /// Emre joined two minutes ago.
  static SessionSnapshot justConnected() =>
      connected(connectedAt: now.subtract(const Duration(minutes: 2)));

  /// Linked this morning, no start date given.
  static SessionSnapshot newCouple() =>
      connected(keepStart: false, connectedAt: DateTime(2026, 10, 24, 9, 12));

  /// Together since March, linked at the end of August.
  static SessionSnapshot earlyCouple() => connected(
    relationshipStart: DateTime(2026, 3),
    connectedAt: DateTime(2026, 8, 30),
  );

  // ── Questions ───────────────────────────────────────────────────────────

  /// A seed question as an item row, in the given state.
  static Map<String, Object?> itemJson(
    String questionId, {
    String? id,
    String? activityId,
    String? mode,
    int position = 0,
    String? day = Showcase.day,
    bool my = false,
    bool partner = false,
    bool revealed = false,
    bool myOpened = false,
    bool partnerOpened = false,
  }) {
    final q = SeedContent.questions[questionId]!;
    final gameType = q['game_type_id'] as String?;
    final itemMode = mode ?? _modeOf(gameType, q['format']! as String);
    final itemId = id ?? 'item-$questionId';
    return {
      'id': itemId,
      'activity_id': activityId ?? 'act-$itemId',
      'position': position,
      'format': q['format'],
      'mode': itemMode,
      'allow_prediction':
          itemMode == 'predict' || (gameType == null && q['format'] == 'text'),
      'prompt': q['prompt'],
      'options': q['options'],
      'scale_labels': q['scale_labels'],
      'tone': q['tone'],
      'pack_id': q['pack_id'],
      'day': day,
      'my_answered': my,
      'partner_answered': partner,
      'revealed': revealed,
      'my_opened': myOpened,
      'partner_opened': partnerOpened,
      'revealed_at': revealed ? '2026-10-24T17:20:00Z' : null,
    };
  }

  static String _modeOf(String? gameType, String format) {
    if (format == 'who') return 'who';
    for (final g in SeedContent.catalogGames) {
      if (g['id'] == gameType) return g['mode']! as String;
    }
    return 'match';
  }

  static ActivityItem item(
    String questionId, {
    String? id,
    bool my = false,
    bool partner = false,
    bool revealed = false,
    bool myOpened = false,
    bool partnerOpened = false,
    String? day = Showcase.day,
  }) => ActivityItem.fromJson(
    itemJson(
      questionId,
      id: id,
      my: my,
      partner: partner,
      revealed: revealed,
      myOpened: myOpened,
      partnerOpened: partnerOpened,
      day: day,
    ),
  );

  static Map<String, Object?> answerJson(
    String itemId,
    String userId,
    Map<String, Object?> value, {
    Map<String, Object?>? prediction,
  }) => {
    'item_id': itemId,
    'user_id': userId,
    'value': value,
    'prediction': prediction,
    'updated_at': '2026-10-24T16:05:00Z',
  };

  static AnswerRecord answer(
    String itemId,
    String userId,
    Map<String, Object?> value, {
    Map<String, Object?>? prediction,
  }) => AnswerRecord.fromJson(
    answerJson(itemId, userId, value, prediction: prediction),
  );

  static ReactionRecord reaction(
    String itemId,
    String userId, {
    String? kind,
    String? note,
  }) => ReactionRecord.fromJson({
    'item_id': itemId,
    'user_id': userId,
    'kind': kind,
    'note': note,
  });

  // ── Today ───────────────────────────────────────────────────────────────

  /// Today's question: "Bizim bir şarkımız olsa hangisi olurdu?"
  static const dailyQuestion = 'd_013';
  static const dailyItemId = 'item-today';

  static const myAnswer =
      'Kadıköy vapurunda radyoda çalan o eski Sezen Aksu şarkısı. Sen '
      'sözlerini yanlış söylemiştin, ben hiç düzeltmedim.';
  static const partnerAnswer =
      'İlk yaz Bozcaada yolunda arabada durmadan dinlediğimiz şarkı. Hâlâ '
      'duyunca camı açıp sesi sonuna kadar açıyorum.';
  static const myGuess = 'Bozcaada yolunda dinlediğimiz şarkı derdi bence.';
  static const partnerGuess = 'Vapurdaki o şarkı, kesin.';
  static const partnerNote =
      'Bu pazar vapura binip o şarkıyı yeniden dinleyelim mi?';

  static Map<String, Object?> dailyItemJson({
    bool my = false,
    bool partner = false,
    bool revealed = false,
    bool myOpened = false,
    bool partnerOpened = false,
  }) => itemJson(
    dailyQuestion,
    id: dailyItemId,
    my: my,
    partner: partner,
    revealed: revealed,
    myOpened: myOpened,
    partnerOpened: partnerOpened,
  );

  static ActivityItem dailyItem({
    bool my = false,
    bool partner = false,
    bool revealed = false,
    bool myOpened = false,
    bool partnerOpened = false,
  }) => ActivityItem.fromJson(
    dailyItemJson(
      my: my,
      partner: partner,
      revealed: revealed,
      myOpened: myOpened,
      partnerOpened: partnerOpened,
    ),
  );

  static Map<String, Object?> myDailyAnswerJson({bool guess = true}) =>
      answerJson(dailyItemId, me, {
        'text': myAnswer,
      }, prediction: guess ? {'text': myGuess} : null);

  static Map<String, Object?> partnerDailyAnswerJson() => answerJson(
    dailyItemId,
    partnerId,
    {'text': partnerAnswer},
    prediction: {'text': partnerGuess},
  );

  /// A `get_today` payload as the server and RLS return it.
  static TodayPayload todayPayload({
    Map<String, Object?>? item,
    bool noItem = false,
    bool solo = false,
    int openCount = 0,
    List<Map<String, Object?>> answers = const [],
    List<Map<String, Object?>> reactions = const [],
  }) => TodayPayload.fromJson(
    TodayPayload.document(
      today: {
        'couple': {
          'id': solo ? 'c-solo' : coupleId,
          'status': solo ? 'solo' : 'active',
          'timezone': 'Europe/Istanbul',
          'day': day,
        },
        'me': {'id': me, 'display_name': myName},
        'partner': solo ? null : {'id': partnerId, 'display_name': partnerName},
        'item': noItem ? null : (item ?? dailyItemJson()),
        'open_count': openCount,
      },
      answers: answers,
      reactions: reactions,
    ),
  );

  /// Unrevealed daily questions of the last weeks (`open_items`).
  static List<ActivityItem> openItems() => [
    ActivityItem.fromJson(
      itemJson('d_002', id: 'open-1', day: '2026-10-22', partner: true),
    ),
    ActivityItem.fromJson(
      itemJson('d_009', id: 'open-2', day: '2026-10-19', my: true),
    ),
    ActivityItem.fromJson(itemJson('d_005', id: 'open-3', day: '2026-10-13')),
    ActivityItem.fromJson(
      itemJson('d_012', id: 'open-4', day: '2026-10-06', partner: true),
    ),
  ];

  // ── Answer composer, one item per format ────────────────────────────────

  static const composerText = 'd_001';
  static const composerChoice = 'd_003';
  static const composerScale = 'd_006';
  static const composerBinary = 'wyr_romantik_03';
  static const composerWho = 'who_romantik_02';

  static const draftText = 'Meraklı, sabırlı ve biraz dağınık.';

  // ── Play ────────────────────────────────────────────────────────────────

  /// `play_catalog` for this couple, from the seed: premium packs locked
  /// unless [premium], flirty packs only when both opted in.
  static PlayCatalog catalog({bool premium = false, bool flirty = false}) {
    const ideas = SeedContent.dateIdeas;
    final premiumIdeas = ideas.where((i) => i['is_premium'] == true).length;
    return PlayCatalog.fromJson({
      'is_premium': premium,
      'free_games_per_day': 2,
      'date_ideas': {
        'available': premium ? ideas.length : ideas.length - premiumIdeas,
        'locked': premium ? 0 : premiumIdeas,
      },
      'games': [
        for (final g in SeedContent.catalogGames)
          {
            ...g,
            'packs': [
              for (final p
                  in (g['packs']! as List<Object?>)
                      .cast<Map<String, Object?>>())
                if (flirty || p['tone'] != 'flirty')
                  {...p, 'locked': p['is_premium'] == true && !premium},
            ],
          },
      ],
    });
  }

  /// Rounds on the Play tab: one waiting for you, one waiting for Emre.
  static List<SessionSummary> summaries() => [
    SessionSummary.fromJson({
      'id': roundId('predict'),
      'game_type_id': 'predict',
      'pack_id': 'romantik',
      'total': 5,
      'my_answered': 2,
      'partner_answered': 5,
      'created_at': '2026-10-24T17:10:00Z',
      'created_by_me': false,
    }),
    SessionSummary.fromJson({
      'id': roundId('who_more'),
      'game_type_id': 'who_more',
      'pack_id': 'romantik',
      'total': 5,
      'my_answered': 5,
      'partner_answered': 1,
      'created_at': '2026-10-23T19:30:00Z',
      'created_by_me': true,
    }),
  ];

  /// The seven game families of the seed.
  static const gameFamilies = [
    'predict',
    'who_more',
    'would_you_rather',
    'this_or_that',
    'what_would_you_do',
    'red_green',
    'guess',
  ];

  static String roundId(String family) => 'act-$family';

  /// A round of [family] where you answered [mine] items and Emre
  /// [partner]; [revealed] opens everything with outcomes.
  static GameSession round(
    String family, {
    int mine = 0,
    int partner = 0,
    bool revealed = false,
  }) {
    final script = _rounds[family]!;
    final id = roundId(family);
    return GameSession.fromJson({
      'id': id,
      'game_type_id': family,
      'pack_id': script.pack,
      'created_at': '2026-10-24T17:10:00Z',
      'completed_at': revealed ? '2026-10-24T19:45:00Z' : null,
      'created_by_me': true,
      'items': [
        for (final (i, line) in script.lines.indexed)
          {
            ...itemJson(
              line.question,
              id: '$id-$i',
              activityId: id,
              position: i,
              day: null,
              my: revealed || i < mine,
              partner: revealed || i < partner,
              revealed: revealed,
            ),
            'outcome': revealed ? line.outcome : null,
          },
      ],
    });
  }

  /// The answers a revealed [round] reads back (both partners).
  static List<AnswerRecord> roundAnswers(String family, {int? mineOnly}) {
    final script = _rounds[family]!;
    final id = roundId(family);
    return [
      for (final (i, line) in script.lines.indexed) ...[
        if (mineOnly == null || i < mineOnly)
          answer('$id-$i', me, line.mine, prediction: line.myGuess),
        if (mineOnly == null)
          answer(
            '$id-$i',
            partnerId,
            line.partner,
            prediction: line.partnerGuess,
          ),
      ],
    ];
  }

  /// The prompt of the item a fresh round of [family] opens on, and the
  /// label of its first option (to pick it in a render).
  static String firstOptionLabel(String family) {
    final q = SeedContent.questions[_rounds[family]!.lines.first.question]!;
    final options = q['options']! as List<Object?>;
    final label = (options.first! as Map)['label']! as Map;
    return label['tr']! as String;
  }

  static final Map<String, _RoundScript> _rounds = {
    'predict': _RoundScript('romantik', [
      _Line(
        'pr_romantik_01',
        mine: _c('b'),
        myGuess: _c('c'),
        partner: _c('c'),
        partnerGuess: _c('b'),
        outcome: _o(same: false, my: 'hit', partner: 'hit'),
      ),
      _Line(
        'pr_romantik_03',
        mine: _s(2),
        myGuess: _s(4),
        partner: _s(5),
        partnerGuess: _s(3),
        outcome: _o(same: false, my: 'close', partner: 'close'),
      ),
      _Line(
        'pr_romantik_02',
        mine: _t('Haber vermeden, küçük bir otelde iki gece.'),
        myGuess: _t('Bir konser bileti.'),
        partner: _t('Evde, ikimizin pişirdiği uzun bir akşam yemeği.'),
        partnerGuess: _t('Bir hafta sonu kaçamağı.'),
        outcome: {
          'same': null,
          'my_prediction': 'miss',
          'partner_prediction': 'pending',
          'my_prediction_similarity': 0.12,
          'partner_prediction_similarity': 0.46,
        },
      ),
      _Line(
        'pr_romantik_04',
        mine: _c('d'),
        myGuess: _c('a'),
        partner: _c('a'),
        partnerGuess: _c('b'),
        outcome: _o(same: false, my: 'hit', partner: 'miss'),
      ),
      _Line(
        'pr_romantik_05',
        mine: _t('Kavga ettiğimizde bile beni güldürebilmen.'),
        myGuess: _t('Ne kadar sabırlı olduğum derdi.'),
        partner: _t('Sabahları benden önce kalkıp kahve yapman.'),
        partnerGuess: _t('Beni güldürebilmesi.'),
        outcome: _o(my: 'miss', partner: 'hit'),
      ),
    ]),
    'who_more': _RoundScript('romantik', [
      _Line(
        'who_romantik_01',
        mine: _w('partner'),
        partner: _w('me'),
        outcome: _o(same: true),
      ),
      _Line(
        'who_romantik_02',
        mine: _w('me'),
        partner: _w('partner'),
        outcome: _o(same: true),
      ),
      _Line(
        'who_romantik_03',
        mine: _w('me'),
        partner: _w('me'),
        outcome: _o(same: false),
      ),
      _Line(
        'who_romantik_04',
        mine: _w('partner'),
        partner: _w('me'),
        outcome: _o(same: true),
      ),
      _Line(
        'who_romantik_05',
        mine: _w('partner'),
        partner: _w('partner'),
        outcome: _o(same: false),
      ),
    ]),
    'would_you_rather': _RoundScript('romantik', [
      for (final (q, a, b) in const [
        ('wyr_romantik_01', 'a', 'b'),
        ('wyr_romantik_02', 'a', 'a'),
        ('wyr_romantik_03', 'b', 'b'),
        ('wyr_romantik_04', 'a', 'b'),
        ('wyr_romantik_05', 'b', 'b'),
      ])
        _Line(
          q,
          mine: _c(a),
          partner: _c(b),
          outcome: _o(same: a == b),
        ),
    ]),
    'this_or_that': _RoundScript('eglenceli', [
      for (final (q, a, b) in const [
        ('tot_eglenceli_01', 'a', 'b'),
        ('tot_eglenceli_02', 'b', 'b'),
        ('tot_eglenceli_03', 'a', 'a'),
        ('tot_eglenceli_04', 'a', 'b'),
        ('tot_eglenceli_05', 'a', 'a'),
        ('tot_eglenceli_06', 'b', 'a'),
        ('tot_eglenceli_07', 'a', 'a'),
        ('tot_eglenceli_08', 'b', 'b'),
      ])
        _Line(
          q,
          mine: _c(a),
          partner: _c(b),
          outcome: _o(same: a == b),
        ),
    ]),
    'what_would_you_do': _RoundScript('eglenceli', [
      for (final (q, a, ag, b, bg) in const [
        ('wwyd_eglenceli_01', 'a', 'd', 'd', 'a'),
        ('wwyd_eglenceli_02', 'b', 'a', 'a', 'd'),
        ('wwyd_eglenceli_03', 'd', 'b', 'b', 'a'),
        ('wwyd_eglenceli_04', 'a', 'c', 'c', 'a'),
        ('wwyd_eglenceli_05', 'c', 'b', 'a', 'c'),
      ])
        _Line(
          q,
          mine: _c(a),
          myGuess: _c(ag),
          partner: _c(b),
          partnerGuess: _c(bg),
          outcome: _o(
            same: a == b,
            my: ag == b ? 'hit' : 'miss',
            partner: bg == a ? 'hit' : 'miss',
          ),
        ),
    ]),
    'red_green': _RoundScript('romantik', [
      for (final (q, a, b) in const [
        ('rg_romantik_01', 'red', 'red'),
        ('rg_romantik_02', 'green', 'red'),
        ('rg_romantik_03', 'green', 'green'),
        ('rg_romantik_04', 'green', 'red'),
        ('rg_romantik_05', 'red', 'green'),
      ])
        _Line(
          q,
          mine: _c(a),
          partner: _c(b),
          outcome: _o(same: a == b),
        ),
    ]),
    'guess': _RoundScript('romantik', [
      _Line(
        'gs_romantik_03',
        mine: _c('c'),
        myGuess: _c('b'),
        partner: _c('b'),
        partnerGuess: _c('c'),
        outcome: _o(same: false, my: 'hit', partner: 'hit'),
      ),
      _Line(
        'gs_romantik_01',
        mine: _s(5),
        myGuess: _s(3),
        partner: _s(4),
        partnerGuess: _s(5),
        outcome: _o(same: false, my: 'close', partner: 'hit'),
      ),
      _Line(
        'gs_romantik_02',
        mine: _t('Kahve fincanı, başka ne olabilir.'),
        myGuess: _t('Gülen surat.'),
        partner: _t('Kedi.'),
        partnerGuess: _t('Kahve fincanı.'),
        outcome: _o(my: 'miss', partner: 'hit'),
      ),
      _Line(
        'gs_romantik_04',
        mine: _t('Bozcaada’da feribotu kaçırdığımız akşam.'),
        myGuess: _t('İlk kahvemizde.'),
        partner: _t('Seni ilk gördüğüm doğum günü partisinde.'),
        partnerGuess: _t('Feribot akşamı.'),
        outcome: _o(my: 'miss', partner: 'hit'),
      ),
      _Line(
        'gs_romantik_05',
        mine: _c('b'),
        myGuess: _c('d'),
        partner: _c('d'),
        partnerGuess: _c('c'),
        outcome: _o(same: false, my: 'hit', partner: 'miss'),
      ),
    ]),
  };

  static Map<String, Object?> _c(String id) => {'choice': id};
  static Map<String, Object?> _s(int v) => {'scale': v};
  static Map<String, Object?> _t(String text) => {'text': text};
  static Map<String, Object?> _w(String who) => {'who': who};
  static Map<String, Object?> _o({bool? same, String? my, String? partner}) => {
    'same': same,
    'my_prediction': my,
    'partner_prediction': partner,
  };

  // ── Date ideas ──────────────────────────────────────────────────────────

  /// The ideas this couple can read (premium ones only when premium).
  static List<DateIdea> dateIdeas({bool premium = false}) => [
    for (final i in SeedContent.dateIdeas)
      if (premium || i['is_premium'] != true) DateIdea.fromJson(i),
  ];

  static const savedIdeas = {
    'di_gun_batimi_yuruyusu',
    'di_yildiz_izleme',
    'di_mutfakta_dans',
  };

  // ── Biz ─────────────────────────────────────────────────────────────────

  /// About 18 months of history ending today, plus three memories
  /// ([UsFixtures.richHistory]; it is built around the same dates).
  static List<Map<String, Object?>> richHistory() => UsFixtures.richHistory();

  static Map<String, Object?> insights() => UsFixtures.insights();

  // ── Memories ────────────────────────────────────────────────────────────

  /// The memories behind the timeline rows, with photos (storage paths the
  /// screenshot harness maps to fixture images).
  static Map<String, Memory> memories() => {
    'm1': Memory.fromJson({
      'id': 'm1',
      'title': 'Kaş, ekim sonu.',
      'body':
          'Denize son kez girdik. Akşam limanda balık, dönüşte yağmur. Emre '
          'şemsiyeyi otelde unuttu, ikimiz de sırılsıklam güldük.',
      'happened_on': '2026-10-18',
      'location_label': 'Kaş',
      'category': 'trip',
      'created_by': partnerId,
      'memory_media': [
        for (final (i, (w, h)) in const [
          (1200, 900),
          (1200, 900),
          (1200, 800),
          (1200, 900),
          (900, 1200),
          (1000, 872),
        ].indexed)
          {
            'id': 'm1-p$i',
            'storage_path': '$coupleId/m1/photo$i.jpg',
            'width': w,
            'height': h,
            'position': i,
          },
      ],
    }),
    'm2': Memory.fromJson(const {
      'id': 'm2',
      'title': 'Yeni evin anahtarı',
      'body': 'Boş salonda yere oturup pizza yedik.',
      'happened_on': '2026-09-07',
      'category': 'home',
      'created_by': me,
      'memory_media': <Object?>[],
    }),
    'm3': Memory.fromJson(const {
      'id': 'm3',
      'title': 'Yılbaşı, sadece ikimiz',
      'happened_on': '2025-12-31',
      'location_label': 'Moda',
      'category': 'moment',
      'created_by': partnerId,
      'memory_media': [
        {
          'id': 'm3-p0',
          'storage_path': '$coupleId/m3/photo0.jpg',
          'width': 1200,
          'height': 900,
          'position': 0,
        },
      ],
    }),
  };

  /// Which fixture image each stored photo shows (`screens_test/fixtures/
  /// photos/`); anything else falls back to a stable pick.
  static const photoFiles = {
    '$coupleId/m1/cover0001.jpg': 'sunset_sea.jpg',
    '$coupleId/m1/photo0.jpg': 'sunset_sea.jpg',
    '$coupleId/m1/photo1.jpg': 'beach.jpg',
    '$coupleId/m1/photo2.jpg': 'coffee.jpg',
    '$coupleId/m1/photo3.jpg': 'city_lights.jpg',
    '$coupleId/m1/photo4.jpg': 'mountains.jpg',
    '$coupleId/m1/photo5.jpg': 'stars.jpg',
    '$coupleId/m3/photo0.jpg': 'city_lights.jpg',
  };

  // ── Important dates ─────────────────────────────────────────────────────

  static List<ImportantDate> importantDates() => [
    for (final row in const [
      {
        'id': 'd1',
        'title': 'Emre’nin doğum günü',
        'date': '1996-11-03',
        'kind': 'birthday',
        'recurring': true,
      },
      {
        'id': 'd2',
        'title': 'İlk buluşma',
        'date': '2023-11-12',
        'kind': 'anniversary',
        'recurring': true,
      },
      {
        'id': 'd3',
        'title': 'Ankara’ya taşınma',
        'date': '2026-12-12',
        'kind': 'custom',
        'recurring': false,
      },
      {
        'id': 'd4',
        'title': 'Selin’in doğum günü',
        'date': '1997-03-08',
        'kind': 'birthday',
        'recurring': true,
      },
      {
        'id': 'd5',
        'title': 'Annemlerin evlilik yıl dönümü',
        'date': '1994-06-18',
        'kind': 'custom',
        'recurring': true,
      },
    ])
      ImportantDate.fromJson(row),
  ];

  static String _iso(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}

class _RoundScript {
  const _RoundScript(this.pack, this.lines);

  final String pack;
  final List<_Line> lines;
}

class _Line {
  const _Line(
    this.question, {
    required this.mine,
    required this.partner,
    required this.outcome,
    this.myGuess,
    this.partnerGuess,
  });

  final String question;
  final Map<String, Object?> mine;
  final Map<String, Object?>? myGuess;
  final Map<String, Object?> partner;
  final Map<String, Object?>? partnerGuess;
  final Map<String, Object?> outcome;
}
